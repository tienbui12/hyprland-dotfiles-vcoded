#!/usr/bin/env bash
# Furina's Fantasia · uninstaller. Removes only files this installer created
# (tracked in the state file) and restores the most recent backup.
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=install/common.sh
source install/common.sh

for arg in "$@"; do
  case "$arg" in
    --yes|-y) ASSUME_YES=1 ;;
    --dry-run|-n) DRY_RUN=1 ;;
    --restore) RESTORE=1 ;;
    --help|-h) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  esac
done

log "==> Furina's Fantasia uninstaller (dry-run=$DRY_RUN)"

if [ ! -f "$STATE_FILE" ]; then
  warn "No install state found at $STATE_FILE. Nothing to remove."
else
  confirm "Remove installed symlinks/files listed in state?" || exit 0
  while IFS= read -r path; do
    [ -z "$path" ] && continue
    if [ -L "$path" ]; then
      run "rm -f '$path'"
      ok "removed symlink $path"
    elif [ -e "$path" ]; then
      run "rm -rf '$path'"
      ok "removed $path"
    fi
  done < "$STATE_FILE"
  run "rm -f '$STATE_FILE'"
fi

if [ "${RESTORE:-0}" = "1" ]; then
  latest="$(cat "$BACKUP_ROOT/latest" 2>/dev/null || true)"
  if [ -n "$latest" ] && [ -d "$latest" ] && [ -f "$latest/manifest" ]; then
    confirm "Restore most recent backup from $latest?" || exit 0
    while IFS= read -r rel; do
      [ -z "$rel" ] && continue
      if [ "$DRY_RUN" = "1" ]; then
        printf '  \033[35m[dry-run]\033[0m restore %s -> %s\n' "$latest/$rel" "$HOME/$rel"
      else
        mkdir -p "$HOME/$(dirname "$rel")"
        cp -a "$latest/$rel" "$HOME/$rel"
        ok "restored $rel"
      fi
    done < "$latest/manifest"
  else
    warn "No backup found to restore."
  fi
fi

ok "Uninstall complete."
