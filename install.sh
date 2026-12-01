#!/usr/bin/env bash
# Furina's Fantasia · installer.
#
# Usage:
#   ./install.sh                 Interactive install of all components.
#   ./install.sh --yes           Non-interactive (assume yes).
#   ./install.sh --dry-run       Show what would change, change nothing.
#   ./install.sh --only hypr,shell
#   ./install.sh --skip wallpapers,deps
#
# Components: deps, hypr, shell, wallpaper, theme, hyprlock
# Never overwrites existing dotfiles without backing them up first.
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=install/common.sh
source install/common.sh

ONLY=""
SKIP=""
for arg in "$@"; do
  case "$arg" in
    --yes|-y) ASSUME_YES=1 ;;
    --dry-run|-n) DRY_RUN=1 ;;
    --only=*) ONLY="${arg#*=}" ;;
    --skip=*) SKIP="${arg#*=}" ;;
    --help|-h) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) err "unknown flag: $arg"; exit 2 ;;
  esac
done

want() {
  local c="$1"
  [ -n "$ONLY" ] && { [[ ",$ONLY," == *",$c,"* ]] || return 1; }
  [ -n "$SKIP" ] && { [[ ",$SKIP," == *",$c,"* ]] && return 1; }
  return 0
}

log "==> Furina's Fantasia installer (dry-run=$DRY_RUN)"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$BACKUP_ROOT"

install_deps() {
  info "Checking dependencies (installing only what is missing)…"
  local pkgs=()
  have hyprland   || pkgs+=(hyprland)
  have qs         || pkgs+=(quickshell)
  have hyprpaper  || pkgs+=(hyprpaper)
  have hyprlock   || pkgs+=(hyprlock)
  have hypridle   || pkgs+=(hypridle)
  have swaync     || pkgs+=(swaync)
  have rofi       || pkgs+=(rofi-wayland)
  have kitty      || pkgs+=(kitty)
  have playerctl  || pkgs+=(playerctl)
  have nm-applet  || pkgs+=(network-manager-applet)
  have blueman-applet || pkgs+=(blueman)
  have wl-paste   || pkgs+=(wl-clipboard)
  have hyprshot   || pkgs+=(hyprshot)
  have brightnessctl || pkgs+=(brightnessctl)

  if [ "${#pkgs[@]}" -eq 0 ]; then
    ok "all core dependencies already present"
    return 0
  fi
  warn "missing: ${pkgs[*]}"
  if have pacman; then
    confirm "Install missing packages with pacman?" && \
      run "sudo pacman -S --needed --noconfirm ${pkgs[*]}"
  elif have apt-get; then
    warn "Debian/Ubuntu detected: Hyprland 0.57.2 is NOT in apt."
    warn "Install Hyprland 0.57.2 from source / a community repo, then re-run."
    run "sudo apt-get install -y ${pkgs[*]}" || true
  else
    warn "No supported package manager found. Install manually: ${pkgs[*]}"
  fi
}

install_hypr() {
  info "Linking Hyprland config…"
  safe_link "$REPO_ROOT/hyprland.lua" "$XDG_CONFIG_HOME/hypr/hyprland.lua"
  mkdir -p "$XDG_CONFIG_HOME/hypr"
  safe_link "$REPO_ROOT/config" "$XDG_CONFIG_HOME/hypr/config"
}

install_shell() {
  info "Linking Quickshell shell…"
  safe_link "$REPO_ROOT/shell" "$XDG_CONFIG_HOME/quickshell/furinas-fantasia"
}

install_wallpaper() {
  info "Installing wallpapers + hyprpaper config…"
  safe_link "$REPO_ROOT/wallpapers" "$XDG_CONFIG_HOME/hypr/wallpapers"
  safe_copy "$REPO_ROOT/hypr/hyprpaper.conf" "$XDG_CONFIG_HOME/hypr/hyprpaper.conf"
  if [ ! -f "$XDG_CONFIG_HOME/hypr/wallpapers/furina-1920x1080.png" ]; then
    info "Generating procedural wallpaper set…"
    run "python3 '$REPO_ROOT/scripts/generate-wallpapers.py' --out '$REPO_ROOT/wallpapers'"
  fi
}

install_theme() {
  info "Installing GTK/Qt/font themes…"
  safe_copy "$REPO_ROOT/themes/gtk-3.0/settings.ini" "$XDG_CONFIG_HOME/gtk-3.0/settings.ini"
  safe_copy "$REPO_ROOT/themes/gtk-4.0/settings.ini" "$XDG_CONFIG_HOME/gtk-4.0/settings.ini"
  safe_copy "$REPO_ROOT/themes/fontconfig/fonts.conf" "$XDG_CONFIG_HOME/fontconfig/fonts.conf"
  have fc-cache && run "fc-cache -f >/dev/null 2>&1" || true
}

install_hyprlock() {
  info "Installing hyprlock config…"
  safe_copy "$REPO_ROOT/hypr/hyprlock.conf" "$XDG_CONFIG_HOME/hypr/hyprlock.conf"
  safe_copy "$REPO_ROOT/hypr/hypridle.conf" "$XDG_CONFIG_HOME/hypr/hypridle.conf"
}

want deps      && install_deps
want hypr      && install_hypr
want shell     && install_shell
want wallpaper && install_wallpaper
want theme     && install_theme
want hyprlock  && install_hyprlock

log ""
ok "Done. Log into Hyprland and the Furina's Fantasia session will start."
info "Tip: set performance profile with:  export HYPRLAND_FURINA_PROFILE=lite"
info "To remove:  ./uninstall.sh"
