#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
app="$HOME/Applications/Agent Beacon.app"
data="$HOME/Library/Application Support/Agent Beacon"
if [[ "$(uname -s)" != Darwin ]]; then echo "macOS required"; exit 1; fi
command -v swiftc >/dev/null
command -v python3 >/dev/null
mkdir -p "$app/Contents/MacOS" "$data"
chmod 700 "$data"
swiftc -O "$root/macos/Status.swift" -o "$app/Contents/MacOS/AgentBeacon"
cp "$root/macos/Info.plist" "$app/Contents/Info.plist"
codesign --force --sign - "$app"
python3 "$root/scripts/beacon.py" complete "Ready for you"
open -g "$app"
echo "Installed: $app"
