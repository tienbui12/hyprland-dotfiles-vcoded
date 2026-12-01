#!/usr/bin/env bash
# Furina's Fantasia · manual backup of current Hyprland-related config.
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=install/common.sh
source install/common.sh

log "==> Backing up config (manifest under $BACKUP_ROOT)"
for item in \
  "$XDG_CONFIG_HOME/hypr" \
  "$XDG_CONFIG_HOME/quickshell" \
  "$XDG_CONFIG_HOME/gtk-3.0" \
  "$XDG_CONFIG_HOME/gtk-4.0" \
  "$XDG_CONFIG_HOME/fontconfig" \
  "$XDG_CONFIG_HOME/swaync" \
  "$XDG_CONFIG_HOME/kitty" \
  "$XDG_CONFIG_HOME/rofi"; do
  if [ -e "$item" ]; then
    backup_item "$item" >/dev/null
    ok "backed up $item"
  fi
done
ok "Backup complete (latest: $(cat "$BACKUP_ROOT/latest" 2>/dev/null))"
