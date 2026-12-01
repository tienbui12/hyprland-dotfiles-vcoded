# Troubleshooting

## Hyprland won't start / "config provider" error

Hyprland 0.57.2 uses **native Lua config**. If your build expects a different
entry filename or global API, adjust:

- `hyprland.lua` (entry point), and
- `config/helpers.lua` (the `provider()` / `binder()` / `exec_once()` shims).

See [HYPRLAND_0.57.md](HYPRLAND_0.57.md). The per-option names follow the
stable Hyprland schema.

## Panel / dashboard doesn't appear

```bash
qs -c furinas-fantasia        # run manually to see errors
```

Ensure Quickshell is installed and the shell is linked:
`~/.config/quickshell/furinas-fantasia -> <repo>/shell`.

## Wallpaper is blank

```bash
python3 scripts/generate-wallpapers.py --out wallpapers
hyprpaper &
```

Check `hypr/hyprpaper.conf` points at an existing PNG in
`~/.config/hypr/wallpapers/`.

## No weather

Weather uses the key-less `wttr.in` service and requires internet. It fails
gracefully to "Unavailable" when offline. No API key is needed.

## Vietnamese / CJK characters look wrong

Install Noto fonts and a Nerd Font, then run `fc-cache -f`. Fallback order is
in `themes/fontconfig/fonts.conf`.

## Missing dependencies on Ubuntu/Debian

Hyprland 0.57.2 is not in apt. Build from source or use an Arch-based distro.
Other deps: `sudo apt-get install quickshell kitty rofi-wayland swaync …`
(availability varies; some may need building).

## Reverting

```bash
./uninstall.sh --restore     # removes installed links, restores last backup
```
