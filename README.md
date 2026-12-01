# 🎭 Furina's Fantasia

**A complete, anime-inspired Hyprland desktop environment** themed after
**Furina de Fontaine** from *Genshin Impact* — an elegant, theatrical
Fontaine-opera aesthetic built on a native **Lua** Hyprland config and a
**Quickshell** UI.

> Furina herself would insist her desktop be *this* dramatic. ✨

---

## ✨ Features

- **Native Hyprland 0.57.2 Lua config** — no legacy `.conf` required
- **Custom Quickshell panel** — launcher button, workspaces, clock, system
  metrics, tray
- **Fontaine control-center dashboard** — clock, calendar, weather, system
  monitor, MPRIS music player, quick settings
- **Cute Furina chibi companion** widget with idle animation
- **Beautiful, consistent theme** across GTK, Qt, terminal, lock screen, panel
- **Secure hyprlock lock screen** matching the theme
- **Two performance profiles** — `beautiful` and `lite`
- **Procedural, license-clean wallpapers** generated at install time
- **Safe, reversible installer** with backup/restore and dry-run

## 📸 Screenshots

| Desktop overview | Dashboard | Lock screen |
|------------------|-----------|-------------|
| *(see `screenshots/`)* | *(see `screenshots/`)* | *(see `screenshots/`)* |

> Screenshots require a running Hyprland session. See
> [docs/TESTING.md](docs/TESTING.md) for the capture/inspection checklist and
> the environmental limitation in the build sandbox (no Wayland display).

## 🚀 Quick start

```bash
git clone <this-repo> && cd hyprland-dotfiles-vcoded
./install.sh            # interactive, safe, backs up existing config
# or: ./install.sh --dry-run   to preview changes
```

Then log into a **Hyprland** session. The panel, dashboard and wallpaper start
automatically.

To remove:

```bash
./uninstall.sh --restore
```

## 📦 Dependencies

Core (auto-detected; installed via your package manager where possible):

`hyprland (0.57.2)` · `quickshell` · `hyprpaper` · `hyprlock` · `hypridle` ·
`swaync` · `rofi-wayland` · `kitty` · `playerctl` · `network-manager-applet` ·
`blueman` · `wl-clipboard` · `hyprshot` · `brightnessctl` · a Nerd Font +
Noto fonts.

> **Note:** Hyprland 0.57.2 is not in Debian/Ubuntu apt repos. Build it from
> source or use an Arch-based distribution. See
> [docs/HYPRLAND_0.57.md](docs/HYPRLAND_0.57.md).

## ⌨️ Keybindings

| Binding | Action |
|---------|--------|
| `Super + Return` | Terminal (kitty) |
| `Super + D` | Application launcher |
| `Super + E` | File manager |
| `Super + A` | Dashboard |
| `Super + N` | Notifications |
| `Super + S` | Quick settings |
| `Super + Q` / `Super+Shift+C` | Close window |
| `Super + F` | Fullscreen |
| `Super + V` | Toggle floating |
| `Super + H/J/K/L` | Focus ← ↓ ↑ → |
| `Super+Shift + H/J/K/L` | Move window |
| `Super + 1..0` | Switch workspace |
| `Super+Shift + 1..0` | Move window to workspace |
| `Super + `` ` `` | Scratchpad terminal |
| `Super + F1` / `F2` | Scratchpad files / music |
| `Print` / `Super+Print` | Screenshot (region / full) |
| `Super+Shift + Q` | Lock screen |
| `Super+Shift + X` | Power menu |

Full list: [docs/KEYBINDS.md](docs/KEYBINDS.md)

## 🎨 Customization

- **Palette & profile:** `config/settings.lua` (and `shell/themes/FurinaTheme.qml`)
- **Monitors:** `config/monitors.lua`
- **Keybinds:** `config/keybinds.lua`
- **Window rules:** `config/windowrules.lua`
- **Wallpapers:** `scripts/generate-wallpapers.py` + `hypr/hyprpaper.conf`

See [docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md).

## ⚡ Performance profiles

Set `HYPRLAND_FURINA_PROFILE`:

- `beautiful` (default) — blur, shadows, full animations
- `lite` — reduced blur/animations, slower widget polling, static wallpaper

Details & how it's measured: [docs/PERFORMANCE.md](docs/PERFORMANCE.md).

## 🧪 Testing

See [docs/TESTING.md](docs/TESTING.md) for the full QA checklist (install,
panel, dashboard, lock screen, workspaces, screenshots) and the honest record
of what could and could not be verified in the offline build environment.

## 📜 License & attribution

Original code/config: [MIT](LICENSE). **Furina de Fontaine is © COGNOSPHERE /
HoYoverse** and is *not* covered by this license. Bundled wallpapers are
procedurally generated (license-clean). See [docs/ASSETS.md](docs/ASSETS.md).
