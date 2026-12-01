# Customization

## Palette

All colors live in one place per layer:

- Hyprland: [`config/colors.lua`](../config/colors.lua)
- Quickshell: [`shell/themes/FurinaTheme.qml`](../shell/themes/FurinaTheme.qml)
- Wallpapers: [`scripts/lib/palette.py`](../scripts/lib/palette.py)

Change a value once in each file to keep the theme consistent. The palette is:

| Token | Hex | Use |
|-------|-----|-----|
| `deep_ocean` | `#14243B` | dark background |
| `midnight` | `#192C49` | panels / surfaces |
| `furina_blue` | `#74B9E8` | primary accent |
| `sky_blue` | `#A9D8F5` | highlights |
| `soft_cyan` | `#B9F0F4` | glow / accents |
| `pearl_white` | `#F5F6FA` | text |
| `champagne` | `#DCC18A` | gold accent (sparingly) |
| `lavender` | `#C8B9E8` | secondary accent |
| `soft_pink` | `#F0C9D8` | warm accent |

## Performance profile

Set before starting Hyprland:

```bash
export HYPRLAND_FURINA_PROFILE=lite   # or: beautiful
```

Profiles are defined in [`config/settings.lua`](../config/settings.lua). The
shell reads the same value via `Quickshell.env("FURINA_PROFILE")`.

## Monitors

Edit [`config/monitors.lua`](../config/monitors.lua). Default is auto-detect
(`,preferred,auto,1`). To pin outputs:

```lua
h.monitor("eDP-1,1920x1080@60,0x0,1")
h.monitor("HDMI-A-1,2560x1440@144,1920x0,1")
```

The panel adapts to width; on narrow screens the center clock hides.

## Fonts

Edit `shell/themes/FurinaTheme.qml` (`uiFont`, `fancyFont`, `monoFont`) and
`themes/fontconfig/fonts.conf` for fallback order (Inter → Noto Sans → Noto
Sans CJK/Vietnamese → DejaVu). This ensures **Vietnamese diacritics** and CJK
glyphs render correctly.

## Wallpaper

Generate the bundled art or drop in your own (see [ASSETS.md](ASSETS.md)):

```bash
python3 scripts/generate-wallpapers.py --out wallpapers
```

## Lock screen

`hypr/hyprlock.conf` mirrors the palette. Adjust `input-field`, `label`, and
`background` blocks. Authentication is handled by PAM and is never disabled.
