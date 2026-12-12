import runpy
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

SCRIPTS = Path(__file__).resolve().parents[1] / 'scripts'
sample = runpy.run_path(str(SCRIPTS / 'di-gpu.py'))['sample']


class SystemTest(unittest.TestCase):
    def test_hybrid(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for i, vendor in enumerate(('0x1002', '0x10de', '0x10de', '0x8086')):
                device = root / f'bus/pci/devices/0000:0{i}:00.0'
                device.mkdir(parents=True)
                (device / 'vendor').write_text(vendor)
                (device / 'class').write_text('0x030000')
                (device / 'product_name').write_text(f'card{i}')
                card = root / f'class/drm/card{i}'
                card.mkdir(parents=True)
                (card / 'device').symlink_to(device)
                if i == 0:
                    (device / 'gpu_busy_percent').write_text('0')
                if i == 2:
                    (device / 'power').mkdir()
                    (device / 'power/runtime_status').write_text('suspended')
            with patch.dict(sample.__globals__, query=lambda *args: self.nvidia(*args)):
                rows, _ = sample({}, root, root / 'proc')
            self.assertEqual([r['util'] for r in rows], [0, 42, None, None])
            self.assertEqual(rows[1]['name'], 'RTX')

    def nvidia(self, tool, flag, bus, *args):
        self.assertEqual((tool, flag, bus), ('nvidia-smi', '-i', '0000:01:00.0'))
        return 'RTX, 42'

    def test_intel(self):
        busiest = sample.__globals__['busiest']
        old = {'1': {'cycles-rcs': [10, 100, 1], 'cycles-vcs': [5, 100, 1]}}
        new = {'1': {'cycles-rcs': [40, 200, 1], 'cycles-vcs': [25, 200, 1]}}
        self.assertIsNone(busiest(new, {}))
        self.assertIsNone(busiest(old, new))
        self.assertEqual(busiest(new, old), 30)

    def test_cpu_intervals(self):
        script = (SCRIPTS / 'di-v13-collector.sh').read_text().split('# Prime CPU counters')[0]
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'collector.sh'
            path.write_text(script.replace('/proc/stat', 'stat') + '''
GPU_NEXT=99999
SYS_JSON=sys.json
write_json() { echo "$CPU_PERCENT"; }
for counters in '10 90' '30 170' '110 190'; do
    read -r busy idle <<< "$counters"
    echo "cpu $busy 0 0 $idle 0 0 0 0 0 0" > stat
    collect_sys
done
''')
            out = subprocess.check_output(['bash', path], cwd=tmp, text=True)
            self.assertEqual(out.splitlines(), ['10.0', '20.0', '80.0'])
