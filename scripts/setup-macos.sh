#!/usr/bin/env bash
set -euo pipefail

# One-click macOS setup for win-mac-lan-desk (Deskflow + SyncClipboard)
# Strict safety: NEVER modifies macOS proxy, VPN, TUN, or DNS settings.

SERVER_IP=""
PORT="5033"
USER_NAME=""
PASSWORD=""
MAX_FILE_MB="100"
SKIP_INSTALL=0

usage() {
  cat <<'EOF'
Usage:
  ./scripts/setup-macos.sh --server-ip <WINDOWS_LAN_IP> --user <USER> --password <PASS> [options]

Options:
  --server-ip <ip>    Windows LAN IPv4 address (required)
  --port <port>       SyncClipboard server port (default: 5033)
  --user <user>       SyncClipboard username (required)
  --password <pass>   SyncClipboard password (required)
  --max-mb <mb>       Max synced file size in MB (default: 100)
  --skip-install      Skip downloading/installing Deskflow & SyncClipboard
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --server-ip) SERVER_IP="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    --user) USER_NAME="$2"; shift 2 ;;
    --password) PASSWORD="$2"; shift 2 ;;
    --max-mb) MAX_FILE_MB="$2"; shift 2 ;;
    --skip-install) SKIP_INSTALL=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$SERVER_IP" || -z "$USER_NAME" || -z "$PASSWORD" ]]; then
  echo "ERROR: --server-ip, --user, and --password are required." >&2
  usage
  exit 1
fi

ARCH="$(uname -m)"
echo "=== win-mac-lan-desk macOS Setup (arch: $ARCH) ==="

# 1. Check direct LAN connectivity without touching proxies
echo "[1/4] Testing direct LAN connectivity to ${SERVER_IP}:${PORT} (bypassing proxies)..."
if ! curl -fsS --max-time 6 --noproxy '*' -u "${USER_NAME}:${PASSWORD}" "http://${SERVER_IP}:${PORT}/SyncClipboard.json" >/dev/null; then
  echo "ERROR: Cannot reach http://${SERVER_IP}:${PORT}/SyncClipboard.json directly." >&2
  echo "Check that Windows SyncClipboard is running and TCP ${PORT} is allowed for LocalSubnet." >&2
  echo "Do NOT disable your Mac proxy/VPN to test this." >&2
  exit 1
fi
echo "  OK: Windows SyncClipboard server reachable directly over LAN."

install_dmg() {
  local url="$1"
  local app_name="$2"
  local tmp_dmg
  tmp_dmg="$(mktemp -t lan_desk_XXXXXX).dmg"
  local mount_dir
  mount_dir="$(mktemp -d -t lan_desk_mnt_XXXXXX)"

  echo "  Downloading ${url}..."
  curl -fL --progress-bar -o "$tmp_dmg" "$url"
  hdiutil attach "$tmp_dmg" -nobrowse -quiet -mountpoint "$mount_dir"
  cp -R "${mount_dir}/${app_name}" "/Applications/${app_name}"
  hdiutil detach "$mount_dir" -quiet || true
  rm -f "$tmp_dmg"
  rmdir "$mount_dir" 2>/dev/null || true
  xattr -cr "/Applications/${app_name}"
}

# 2. Install Deskflow and SyncClipboard
if [[ "$SKIP_INSTALL" -eq 0 ]]; then
  echo "[2/4] Checking/installing Deskflow and SyncClipboard..."
  if [[ ! -d "/Applications/Deskflow.app" ]]; then
    if [[ "$ARCH" == "arm64" ]]; then
      DF_ASSET="macos-arm64.dmg"
    else
      DF_ASSET="macos-x86_64.dmg"
    fi
    DF_URL="$(curl -fsSL https://api.github.com/repos/deskflow/deskflow/releases/latest | python3 -c "import sys,json; assets=json.load(sys.stdin)['assets']; print(next(a['browser_download_url'] for a in assets if a['name'].endswith('${DF_ASSET}')))")"
    install_dmg "$DF_URL" "Deskflow.app"
  else
    echo "  Deskflow.app already installed."
  fi

  if [[ ! -d "/Applications/SyncClipboard.app" ]]; then
    if [[ "$ARCH" == "arm64" ]]; then
      SC_ASSET="macos_arm64.dmg"
    else
      SC_ASSET="macos_x64.dmg"
    fi
    SC_URL="$(curl -fsSL https://api.github.com/repos/Jeric-X/SyncClipboard/releases/latest | python3 -c "import sys,json; assets=json.load(sys.stdin)['assets']; print(next(a['browser_download_url'] for a in assets if a['name'].endswith('${SC_ASSET}')))")"
    install_dmg "$SC_URL" "SyncClipboard.app"
  else
    echo "  SyncClipboard.app already installed."
  fi
else
  echo "[2/4] Skipped installation (--skip-install)."
fi

# 3. Write SyncClipboard config (no proxy, no auto-update)
echo "[3/4] Writing SyncClipboard configuration (Proxy=None, CheckUpdateOnStartUp=false)..."
CONFIG_DIR="${HOME}/Library/Application Support/SyncClipboard"
mkdir -p "$CONFIG_DIR"
MAX_BYTES=$((MAX_FILE_MB * 1024 * 1024))

SERVER_IP="$SERVER_IP" PORT="$PORT" USER_NAME="$USER_NAME" PASSWORD="$PASSWORD" MAX_BYTES="$MAX_BYTES" \
python3 - <<'PY'
import json, os, pathlib

cfg_path = pathlib.Path.home() / "Library" / "Application Support" / "SyncClipboard" / "SyncClipboard.json"
cfg = {
    "ConfigVersion": 3,
    "Account": {
        "AccountId": "1",
        "AccountType": "SyncClipboard",
    },
    "SavedAccounts": {
        "SyncClipboard": {
            "1": {
                "RemoteURL": f"http://{os.environ['SERVER_IP']}:{os.environ['PORT']}/",
                "UserName": os.environ["USER_NAME"],
                "Password": os.environ["PASSWORD"],
                "DeletePreviousFilesOnPush": True,
                "CustomName": "Windows-LAN-Server",
            }
        }
    },
    "SyncService": {
        "SyncSwitchOn": True,
        "PullSwitchOn": True,
        "PushSwitchOn": True,
        "EnableUploadText": True,
        "EnableUploadImage": True,
        "EnableUploadSingleFile": True,
        "EnableUploadMultiFile": True,
        "NotifyOnDownloaded": False,
        "NotifyFileSyncProgress": True,
        "MaxFileByte": int(os.environ["MAX_BYTES"]),
        "IntervalTime": 1,
        "RetryTimes": 3,
        "TimeOut": 100,
    },
    "Proxy": {
        "Type": "None",
        "Address": "",
    },
    "Program": {
        "CheckUpdateOnStartUp": False,
        "CheckUpdateForBeta": False,
        "AutoDownloadUpdate": False,
        "HideWindowOnStartup": False,
    },
}
cfg_path.write_text(json.dumps(cfg, indent=2, ensure_ascii=False), encoding="utf-8")
os.chmod(cfg_path, 0o600)
print(f"  Wrote {cfg_path} (chmod 600)")
PY

# 4. Launch apps and open Accessibility settings for Deskflow
echo "[4/4] Launching SyncClipboard and Deskflow..."
open -a SyncClipboard || true
open -a Deskflow || true
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility" || true

echo ""
echo "=== Final Manual Steps ==="
echo "1. Enable Deskflow in System Settings -> Privacy & Security -> Accessibility."
echo "2. Allow 'Find devices on local network' if macOS prompts."
echo "3. In Deskflow, choose Client, enter ${SERVER_IP}, click Start, and accept the TLS fingerprint."
echo "4. Recommended: Press Cmd+Shift+5 -> Options -> Save to: Clipboard (for instant Mac screenshots)."
echo "5. Your Deskflow screen name on this Mac is likely: $(scutil --get LocalHostName 2>/dev/null || hostname -s)"
