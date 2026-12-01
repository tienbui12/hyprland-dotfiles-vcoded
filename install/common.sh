#!/usr/bin/env bash
# Shared helpers for Furina's Fantasia install scripts. Safe + idempotent.
set -euo pipefail

# Resolve repo root (parent of install/).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Target locations (respect XDG).
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BACKUP_ROOT="${FURINA_BACKUP_ROOT:-$HOME/.local/share/furinas-fantasia/backups}"
STATE_FILE="${FURINA_STATE_FILE:-$HOME/.local/share/furinas-fantasia/installed.list}"

DRY_RUN=0

log()  { printf '%s\n' "$*"; }
info() { printf '  \033[36m•\033[0m %s\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
err()  { printf '  \033[31m✗\033[0m %s\n' "$*" >&2; }
run()  { if [ "$DRY_RUN" = "1" ]; then printf '  \033[35m[dry-run]\033[0m %s\n' "$*"; else eval "$@"; fi; }

have() { command -v "$1" >/dev/null 2>&1; }

# record_install <path-installed>
record_install() {
  mkdir -p "$(dirname "$STATE_FILE")"
  grep -qxF "$1" "$STATE_FILE" 2>/dev/null || echo "$1" >> "$STATE_FILE"
}

# backup_item <dest>: back up <dest> preserving its path relative to HOME,
# and append it to the backup manifest. Echoes the backup dir.
backup_item() {
  local dest="$1"
  local stamp rel bk
  stamp="$(date +%Y%m%d-%H%M%S)"
  rel="${dest#"$HOME"/}"
  bk="$BACKUP_ROOT/$stamp"
  mkdir -p "$bk/$(dirname "$rel")"
  if [ "$DRY_RUN" = "1" ]; then
    printf '  \033[35m[dry-run]\033[0m backup %s -> %s\n' "$dest" "$bk/$rel"
  else
    cp -a "$dest" "$bk/$rel"
    echo "$rel" >> "$bk/manifest"
    echo "$bk" > "$BACKUP_ROOT/latest"
  fi
  echo "$bk"
}

# safe_link <src> <dest>: create/replace a symlink, backing up any real file.
safe_link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ]; then
    run "rm -f '$dest'"
  elif [ -e "$dest" ]; then
    backup_item "$dest" >/dev/null
    warn "backed up existing $dest"
    run "rm -rf '$dest'"
  fi
  run "ln -s '$src' '$dest'"
  record_install "$dest"
  ok "linked $dest -> $src"
}

# safe_copy <src> <dest>
safe_copy() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    backup_item "$dest" >/dev/null
    warn "backed up existing $dest"
  fi
  run "cp -a '$src' '$dest'"
  record_install "$dest"
  ok "installed $dest"
}

confirm() {
  [ "$DRY_RUN" = "1" ] && return 0
  [ "${ASSUME_YES:-0}" = "1" ] && return 0
  printf '%s [y/N] ' "$1"
  read -r ans
  case "$ans" in y|Y|yes|YES) return 0;; *) return 1;; esac
}
