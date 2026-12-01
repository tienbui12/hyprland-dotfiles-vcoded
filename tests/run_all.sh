#!/usr/bin/env bash
# Run all offline checks for Furina's Fantasia.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== Lua static checks =="
python3 tests/lua_syntax.py

echo "== QML static checks =="
python3 tests/qml_syntax.py

echo "== Shell syntax checks =="
bash tests/shellcheck.sh

echo "== Wallpaper generation (smoke) =="
tmp="$(mktemp -d)"
python3 scripts/generate-wallpapers.py --res 1366x768 --out "$tmp" >/dev/null
python3 - "$tmp" <<'PY'
import sys, struct, os
p = os.path.join(sys.argv[1], "furina-1366x768.png")
d = open(p, "rb").read()
assert d[:8] == b"\x89PNG\r\n\x1a\n", "bad PNG signature"
w, h = struct.unpack(">II", d[16:24])
assert (w, h) == (1366, 768), (w, h)
print("wallpaper PNG OK:", w, "x", h)
PY
rm -rf "$tmp"

echo "== Install/uninstall round-trip (isolated HOME) =="
TH="$(mktemp -d)"
export HOME="$TH" XDG_CONFIG_HOME="$TH/.config" XDG_DATA_HOME="$TH/.local/share" \
  FURINA_STATE_FILE="$TH/.local/share/furinas-fantasia/installed.list" \
  FURINA_BACKUP_ROOT="$TH/.local/share/furinas-fantasia/backups"
mkdir -p "$TH/.config/hypr"
echo "USER EXISTING CONFIG" > "$TH/.config/hypr/hyprland.lua"
bash install.sh --yes --skip=deps >/dev/null
bash uninstall.sh --yes --restore >/dev/null
grep -q "USER EXISTING CONFIG" "$TH/.config/hypr/hyprland.lua" \
  && echo "restore preserved pre-existing config OK" \
  || { echo "RESTORE FAILED"; exit 1; }
rm -rf "$TH"

echo ""
echo "ALL CHECKS PASSED"
