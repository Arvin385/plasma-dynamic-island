# Plasma Dynamic Island

A Dynamic Island for the **KDE Plasma 6** panel. One small widget sits in your bar and shows whatever is happening right now — a download, a song, a local AI model, your system load. Hover it to open a stack of cards. Click a card to jump straight to that thing.

> Works on Wayland, built and tested on Arch / Manjaro with Plasma 6.

## At a glance

<table>
  <tr>
    <td align="center" width="50%">
      <img width="320" alt="Idle pill showing a greeting" src="https://github.com/user-attachments/assets/5e370a0f-db6c-4c1d-bd86-57cfbc6eb04b" />
      <br /><sub>Idle — a greeting in your bar</sub>
    </td>
    <td align="center" width="50%">
      <img width="320" alt="Media pill showing the current track" src="https://github.com/user-attachments/assets/f2643de7-3e7a-440e-8e78-95d111641664" />
      <br /><sub>Media — track and output device</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img width="320" alt="Packages pill showing install progress" src="https://github.com/user-attachments/assets/becc30f1-4749-4399-a52d-4dfa72e30ba4" />
      <br /><sub>Packages — live install progress</sub>
    </td>
    <td align="center" width="50%">
      <img width="320" alt="Local LLM pill showing model and state" src="https://github.com/user-attachments/assets/f18d8d3c-8fc2-48d2-b21a-d04453ae608c" />
      <br /><sub>Local LLM — model and state</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img width="440" alt="Hovering the widget expands it into four cards: System, Media, Local LLM and Packages" src="https://github.com/user-attachments/assets/c8366da9-6a4e-4c1e-8d81-0069441a804f" />
  <br /><sub>Hover to expand — System, Media, Local LLM and Packages at a glance</sub>
</p>

---

## The idea

The widget is a compact label in your panel that changes with what you're doing:


| You're...                        | It shows                              |
| -------------------------------- | ------------------------------------- |
| Installing or removing a package | Package name + a progress bar         |
| Playing music or video           | Track, source, and output device      |
| Running a local model            | Model name and live generation speed  |
| Doing nothing special            | A greeting; hover for CPU / RAM / GPU |


Hover and it expands into four cards — **System**, **Media**, **Local LLM**, **Packages** — always all four, so you get the full picture at a glance.

---

## Get it running

**1. Install**

```bash
git clone https://github.com/Arvin385/plasma-dynamic-island.git
cd plasma-dynamic-island
make install
```

**2. Add it to your panel**

- Right-click the panel → **Add Widgets**
- Search **Dynamic Island**
- Drag it onto the panel

That's it. If it doesn't show up in the list immediately, run `make plasma` or log out and back in.

> **Before you start**, you need Plasma 6 with `kpackagetool6` and `python3` — both come with a standard Plasma / Manjaro install. See [Requirements](#requirements) for the optional extras.

---

## Using it

Hover to expand. Each card is clickable:


| Card          | Click opens                             |
| ------------- | --------------------------------------- |
| **System**    | A terminal running `htop` (or `top`)    |
| **Media**     | The app that's playing                  |
| **Local LLM** | The active runner — LM Studio or Ollama |
| **Packages**  | The terminal running the install        |


**Pick what the panel shows.** By default the label follows a priority — Packages → Media → LLM → System — so the most active thing wins. Click the green dot on any card to pin it there instead.

---

## Requirements

**Required** — you almost certainly already have these on Plasma:


| Component                      | Package (Arch / Manjaro)              |
| ------------------------------ | ------------------------------------- |
| KDE Plasma 6 + `kpackagetool6` | `plasma-desktop` / `plasma-workspace` |
| Python 3                       | `python`                              |


**Optional** — each one just unlocks more detail; skip any you don't want:


| Component                                                         | Enables                            |
| ----------------------------------------------------------------- | ---------------------------------- |
| `playerctl`                                                       | Media title / artist / source      |
| `lspci` (pciutils)                                                          | GPU model names         |
| `nvidia-smi`                                                      | NVIDIA GPU utilization             |
| `kdotool`                                                         | Stronger click-to-focus on Wayland |
| [LM Studio](https://lmstudio.ai/) / [Ollama](https://ollama.com/) | The Local LLM card                 |


Run `make check` anytime to confirm the required pieces are present.

---

## How it works

Two parts: the widget draws the UI, and a small background script feeds it data (~3 updates/sec) through cache files.

```
com.arvin.dynamicisland          the panel widget + hover cards
        ▲ reads
~/.cache/dynamic-island-{sys,media,install,llm}.json
        ▲ writes
di-v13-collector.sh              runs in the background, also on login
```


| Path                          | Role                                        |
| ----------------------------- | ------------------------------------------- |
| `dynamic-island/`             | The Plasma plasmoid (QML + metadata)        |
| `scripts/di-v13-collector.sh` | Polls system, media, package, and LLM state |
| `scripts/di-gpu.py` | Detects DRM and PCI GPUs and samples active devices |
| `scripts/di-activate-pid.sh`  | Focuses a window by PID (KWin / `kdotool`)  |


`make install` handles all of this — registering the widget, starting the collector, adding a login autostart entry, and reloading Plasma.

---

## Commands


| Command          | What it does                                                            |
| ---------------- | ----------------------------------------------------------------------- |
| `make install`   | Install / upgrade, start the collector, enable autostart, reload Plasma |
| `make uninstall` | Remove the widget, scripts, and autostart entry                         |
| `make plasma`    | Reload `plasmashell`                                                    |
| `make check`     | Verify required tools are installed                                     |


---

## Troubleshooting


| Symptom                     | Check                                                                                    |
| --------------------------- | ---------------------------------------------------------------------------------------- |
| Not in the Add Widgets list | `kpackagetool6 -t Plasma/Applet -l | grep dynamicisland`, then `make plasma` or re-login |
| Cards show no data          | `tail /tmp/di-v13-collector.log`, inspect `~/.cache/dynamic-island-*.json`               |
| No GPU reading              | Check DRM counters (Intel), gpu_busy_percent (AMD), or nvidia-smi                              |
| No tokens/sec               | Only shown while generating, with LM Studio's local server running                       |
| Collector seems dead        | Check the PID in `~/.local/share/plasma-dynamic-island/collector.pid`                    |


---

## License

MIT © Arvin Adeli. See [LICENSE](LICENSE).

### Mode cards and Ambient Intelligence

Settings → General controls card visibility and pill eligibility. The original four
cards default on. Ambient Intelligence defaults off, with no data sources selected.
Enable its card, choose sources on the Ambient Intelligence page and set the
**API base URL** and **Model ID**. The default is `https://api.openai.com/v1`
with `gpt-4o-mini` and `OPENAI_API_KEY` in the Plasma session. For an OpenAI-compatible
server, use its API base (e.g. `http://localhost:11434/v1` for Ollama) or full
`/chat/completions` URL and the exact model ID it serves. HTTPS is required except
on loopback. Redirects are disabled. Leave `DI_AMBIENT_API_KEY` unset for keyless
servers; if set, it is sent to **any custom endpoint you configure**. Never put
secrets in URLs. The optional browser chat URL is separate.

Automatic reviews wait 30 seconds after the widget loads to avoid Plasma startup
spikes. Manual chat remains available during this time. After that, the Python 3
helper sends selected snapshots on activation, source changes and every five minutes
(up to 288 scheduled billable calls per day per active widget). Turning it off
stops new checks; a check already started may finish. Hiding other cards does not
revoke separately granted sharing permissions.

The popup lists up to three findings. Only the highest eligible finding overrides
normal pill priority, including pinned cards. Default threshold: Critical.
An optional HTTPS or localhost agent URL opens on click. For clients that support
query prompts, e.g. `http://localhost:3000/?q={prompt}`, the placeholder sends
findings and a bounded fresh sample in the URL. URLs can be logged, stored in
history or auto-submitted by the client. Omit the placeholder to send nothing.

This is advisory, not a security monitor. No personal baseline is inferred.
Process names use Plasma window PIDs and `/proc`. Per-process CPU measures the
share of total machine capacity over two seconds, not a lifetime average.
Critical, Warning and Info are reserved for noteworthy findings; routine activity
and ordinary pending updates should not generate findings.
Downloads are recent filenames and sizes, not file contents or proven transfers.
Network rates sum non-loopback interfaces. Devices are connected snapshots via
`lsusb`, `bluetoothctl` and `kdeconnect-cli`, not connection attempts, inbound
file events or pings. Update lists use local apt/pacman indexes and Flatpak
remotes. System usage and the System card share the same CPU/RAM/GPU metrics.


### System readings

CPU is averaged across cores since the previous sample (I/O wait counts as idle).
RAM uses MemAvailable. GPU hardware is rediscovered about every three seconds.
AMD and other drivers exposing `gpu_busy_percent` report device busy time;
NVIDIA uses `nvidia-smi` by PCI address. Intel Xe/i915 reports the busiest
engine class from readable DRM client counter deltas, not device-wide load.
Other users and short-lived clients may be missed. No root access is required.
`N/A` means warming up, suspended, or no usable counter; `0%` means measured idle
or activity below display precision. GPU indices follow the expanded card order.
