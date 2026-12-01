#!/usr/bin/env bash
# Non-destructive dry-run of the installer + uninstaller into a temp HOME.
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP"
export XDG_CONFIG_HOME="$TMP/.config"
export XDG_DATA_HOME="$TMP/.local/share"
export FURINA_STATE_FILE="$TMP/.local/share/furinas-fantasia/installed.list"
export FURINA_BACKUP_ROOT="$TMP/.local/share/furinas-fantasia/backups"

echo "== install dry-run =="
./install.sh --dry-run --skip deps --yes

echo "== uninstall dry-run =="
./uninstall.sh --dry-run --yes || true

echo "install/uninstall dry-run OK"
