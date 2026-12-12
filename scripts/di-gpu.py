"""Linux GPU sampler. Keep previous DRM counters in the collector, not on disk."""
import csv
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys
import time

VENDORS = {'0x8086': 'Intel', '0x1002': 'AMD', '0x10de': 'NVIDIA'}


def read(path):
    try:
        return path.read_text(errors='replace').strip()
    except OSError:
        return ''


def query(*args):
    try:
        return subprocess.check_output(args, timeout=1, stderr=subprocess.DEVNULL,
                                       text=True, errors='replace').strip()
    except (OSError, subprocess.SubprocessError):
        return ''


def percent(raw):
    try:
        value = float(raw)
        return value if 0 <= value <= 100 else None
    except (TypeError, ValueError):
        return None


def devices(root):
    # PCI also covers NVIDIA systems without DRM modesetting. Deduplicate render/card nodes.
    found = {}
    for card in sorted((root / 'class/drm').glob('card*')):
        if re.fullmatch(r'card\d+', card.name) and (card / 'device').exists():
            path = (card / 'device').resolve()
            found[path] = card.name
    for path in sorted((root / 'bus/pci/devices').glob('*')):
        if read(path / 'class').startswith('0x03'):
            found.setdefault(path.resolve(), path.name)
    return found


def model(path, fallback):
    product = read(path / 'product_name')
    if product:
        return product
    if re.fullmatch(r'[\da-f]{4}:[\da-f]{2}:[\da-f]{2}\.\d', path.name):
        fields = shlex.split(query('lspci', '-mm', '-s', path.name))
        if len(fields) >= 4:
            labels = re.findall(r'\[([^]]+)\]', fields[3])
            return labels[-1] if labels else fields[3]
    return fallback


def clients(proc, wanted):
    # Inspect only DRM file descriptors; a client may share fds across processes.
    result = {}
    for pid in proc.glob('[0-9]*'):
        try:
            for fd in (pid / 'fd').iterdir():
                try:
                    if not os.readlink(fd).startswith('/dev/dri/'):
                        continue
                except OSError:
                    continue
                info = read(pid / 'fdinfo' / fd.name)
                fields = dict(re.findall(r'^drm-([^:]+):\s*(\S+)', info, re.M))
                bus, client = fields.get('pdev'), fields.get('client-id')
                if bus not in wanted or not client:
                    continue
                group = result.setdefault(bus, {})
                if client in group:
                    continue
                counters = group[client] = {}
                now = time.monotonic_ns()
                for key, value in fields.items():
                    kind, _, engine = key.partition('-')
                    if kind not in ('cycles', 'engine') or not value.isdecimal():
                        continue
                    total = fields.get('total-cycles-' + engine, '') if kind == 'cycles' else str(now)
                    capacity = fields.get('engine-capacity-' + engine, '1')
                    if total.isdecimal() and capacity.isdecimal() and int(capacity):
                        counters[key] = [int(value), int(total), int(capacity)]
        except OSError:
            continue
    return result


def busiest(current, previous):
    totals = {}
    for client, engines in current.items():
        for key, (busy, total, capacity) in engines.items():
            old = previous.get(client, {}).get(key)
            if old and busy >= old[0] and total > old[1]:
                delta = (busy - old[0]) / ((total - old[1]) * capacity)
                totals[key] = totals.get(key, 0) + delta
    if totals:
        return round(min(100, max(totals.values()) * 100), 1)


def sample(previous, root=Path('/sys'), proc=Path('/proc')):
    cards = devices(root)
    active = {p for p in cards if read(p / 'power/runtime_status') in ('', 'active', 'unsupported')}
    intel = {p.name for p in active if read(p / 'vendor') == '0x8086'}
    counters = clients(proc, intel) if intel else {}
    names, rows = {}, []
    for path, card in cards.items():
        vendor = VENDORS.get(read(path / 'vendor'), 'GPU')
        bus = path.name
        key = str(path) + ':' + read(path / 'device')
        name = previous.get('names', {}).get(key) or model(path, vendor + ' ' + card)
        util = None
        if path in active:
            util = percent(read(path / 'gpu_busy_percent'))
            if util is None and vendor == 'NVIDIA':
                data = query('nvidia-smi', '-i', bus, '--query-gpu=name,utilization.gpu',
                             '--format=csv,noheader,nounits')
                row = next(csv.reader(data.splitlines()), [])
                if len(row) == 2:
                    name, util = row[0].strip(), percent(row[1])
            elif util is None and vendor == 'Intel':
                util = busiest(counters.get(bus, {}), previous.get('clients', {}).get(bus, {}))
        names[key] = name
        rows.append({'name': name, 'util': util})
    return rows, {'clients': counters, 'names': names}


if __name__ == '__main__':
    rows, state = sample(json.load(sys.stdin))
    print(json.dumps(rows))
    print(json.dumps(state))
