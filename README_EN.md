<div align="center">

# win-mac-lan-desk

**One-click Windows + macOS pure-LAN desk sharing kit: seamless mouse/keyboard switching + universal clipboard for screenshots, WeChat images, and files (up to 100 MB), with zero proxy/VPN interference.**

[简体中文](README.md) · [English](README_EN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20%7C%20macOS%20(Intel%20%26%20Apple%20Silicon)-informational)](#quick-start)
[![Upstream: Deskflow](https://img.shields.io/badge/KVM-Deskflow%20(GPL--2.0)-brightgreen)](https://github.com/deskflow/deskflow)
[![Upstream: SyncClipboard](https://img.shields.io/badge/Clipboard-SyncClipboard%20(MIT)-orange)](https://github.com/Jeric-X/SyncClipboard)

</div>

Looking for a **free, open-source alternative to Synergy / Barrier / Input Leap / ShareMouse** or **Apple Universal Control for Windows + Mac** that actually handles **high-DPI screenshots, chat app images, and large file copy-paste** — without touching your macOS proxy, VPN, TUN, or DNS?

This repository wires together two battle-tested open-source tools cleanly:

- **[Deskflow](https://github.com/deskflow/deskflow)** (GPL-2.0): seamless TLS-encrypted mouse & keyboard switching across screen edges (with optional `Ctrl ↔ Command` swap).
- **[SyncClipboard](https://github.com/Jeric-X/SyncClipboard)** (MIT): fast LAN clipboard sync for text, Retina/HiDPI screenshots, single files, and multi-file selections (default limit: 100 MB).

> ⚠️ **Notice**: This repo does **not** redistribute Deskflow or SyncClipboard binaries or source code. It provides MIT-licensed automation scripts, sanitized configuration templates, AI-agent setup prompts, and real-world troubleshooting notes.

---

## Why This Combo?

| Feature / Pain Point | Deskflow Alone | Mouse without Borders | Deskflow + SyncClipboard (This Kit) |
| --- | --- | --- | --- |
| Windows ↔ macOS support | ✅ Active & stable | ❌ Windows only | ✅ Handled by Deskflow |
| Seamless mouse/keyboard edge switching | ✅ TLS encrypted | ✅ | ✅ |
| High-DPI / Retina screenshot copy-paste | ❌ Default 3 MB cap drops large images | ❌ | ✅ Reliable (100 MB default) |
| File & multi-file `Ctrl+C / Ctrl+V` | ❌ Not supported | ❌ | ✅ Supported |
| Zero macOS proxy / VPN / TUN interference | ✅ LAN only | — | ✅ Forces `Proxy.Type = None`, disables update checks |
| Open source & free | ✅ | Freeware | ✅ |

---

## Quick Start

### 1. Windows (Server)

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\setup-windows.ps1
```

This script:
- Installs Deskflow & SyncClipboard from GitHub Releases (skip with `-SkipInstall`).
- Generates a random local password for SyncClipboard's built-in LAN server (port `5033`).
- Writes `SyncClipboard.json` with `Proxy.Type = "None"`, `CheckUpdateOnStartUp = false`, and `100 MB` file limit.
- Creates a LAN-only (`LocalSubnet`) Windows Firewall inbound rule for TCP `5033`.
- Disables Deskflow's built-in clipboard sharing to prevent dual-clipboard conflicts.
- Launches SyncClipboard detached via `explorer.exe` so it stays running after the shell exits.

### 2. macOS (Client)

```bash
chmod +x ./scripts/setup-macos.sh
./scripts/setup-macos.sh \
  --server-ip <WINDOWS_LAN_IP> \
  --port 5033 \
  --user <USERNAME> \
  --password <PASSWORD>
```

Automatically detects `arm64` (Apple Silicon) vs `x86_64` (Intel), removes quarantine attributes (`xattr -cr`), verifies direct LAN connectivity with `--noproxy '*'`, and writes a proxy-free config (`chmod 600`).

### 3. Final Permissions

1. **macOS Accessibility**: System Settings → Privacy & Security → **Accessibility** → enable `Deskflow`.
2. **macOS Local Network**: click **Allow** when prompted.
3. **Deskflow layout & TLS**: select Client on Mac, connect to `<WINDOWS_LAN_IP>`, trust the TLS fingerprint on both sides, and drag the Mac display adjacent to Windows in **Configure Server**.
4. **Optional (recommended)**: press `Cmd + Shift + 5` → Options → Save to: **Clipboard** for instant cross-OS screenshot pasting.

---

## Security & Network Boundary

- Pure LAN traffic only (`TCP 24800` TLS for Deskflow, `TCP 5033` `LocalSubnet`-only for SyncClipboard).
- No virtual network adapters, no MagicDNS, no Tailscale routing conflicts, no proxy/VPN changes.
- SyncClipboard LAN HTTP uses Basic auth — use only on trusted home/office networks and never commit your generated `SyncClipboard.json`.

---

## Documentation

- [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) — Fixing 80 ms Wi-Fi jitter (AWDL/battery mode), firewall `LocalSubnet` issues, and `Ctrl+C` vs `Win+C` in macOS terminals.
- [prompts/](prompts/) — Ready-to-paste prompts for Mac-side AI agents.

## Upstream Credits

- [Deskflow](https://github.com/deskflow/deskflow) (GPL-2.0)
- [SyncClipboard](https://github.com/Jeric-X/SyncClipboard) (MIT)

If this saved you setup time, consider leaving a ⭐ Star so others searching for a clean Windows + macOS LAN setup can find it too.

---

## More Open-Source Productivity & AI Tools (`jkdodin2003`)

- **[`codex-session-finder`](https://github.com/jkdodin2003/codex-session-finder)** — Local SQLite FTS5 full-text search & CLI resume for OpenAI Codex and Google Antigravity (Gemini) sessions on Windows
- **[`ai-ics-guide`](https://github.com/jkdodin2003/ai-ics-guide)** — Desktop AI Playbook & Launcher for Industrial Automation (PLC / HMI / EPLAN / AutoCAD MCPs & Skills)

**Keywords**: `Windows macOS Keyboard Mouse Sharing`, `Universal Clipboard Windows Mac`, `Deskflow SyncClipboard`, `Barrier Input Leap Synergy Alternative`, `Software KVM LAN`, `Zero VPN Interference`.
