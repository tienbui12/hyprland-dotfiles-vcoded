#!/usr/bin/env bash
# Furina's Fantasia · restore the most recent backup.
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=install/common.sh
source install/common.sh

latest="$(cat "$BACKUP_ROOT/latest" 2>/dev/null || true)"
if [ -z "$latest" ] || [ ! -d "$latest" ]; then
  err "No backup found under $BACKUP_ROOT"
  exit 1
fi

log "==> Restoring from $latest"
confirm "This will overwrite current config files from the backup. Continue?" || exit 0
run "cp -a '$latest'/.' '$XDG_CONFIG_HOME'/"
ok "Restore complete."
