# Performance

The desktop is designed to stay responsive, including on low-end Intel
integrated graphics.

## Profiles

Two profiles are provided in [`config/settings.lua`](../config/settings.lua).
Select with `export HYPRLAND_FURINA_PROFILE=<profile>` before starting Hyprland.

| Setting | `beautiful` (default) | `lite` |
|---------|----------------------|--------|
| Blur | on (size 6, 2 passes) | off |
| Shadows | on | off |
| Animations | on (normal speed) | on (2.5× faster) |
| Animated wallpaper | off (opt-in) | off |
| Widget poll interval | 2 s | 5 s |
| Border size | 2 px | 1 px |
| Gaps in / out | 5 / 10 | 3 / 6 |

## Design rules honoured

- **No continuous expensive animations.** The chibi companion uses a gentle
  1.4 s `NumberAnimation`; everything else animates only on state change.
- **Low-frequency polling.** System stats read `/proc`/`/sys` every 2 s
  (beautiful) or 5 s (lite); network every 5 s; weather every 15 min. No
  sub-second polling.
- **Native Wayland / QML only.** No Electron apps are required.
- **Blur is off by default on the lite profile** and uses `new_optimizations`
  on the beautiful profile.

## Measuring on your hardware

This repository intentionally does **not** invent benchmark numbers. To measure
on your machine:

```bash
# CPU/RAM of the shell + compositor
pidof quickshell && ps -o pid,rss,%cpu,%mem -p "$(pidof quickshell)"
pidof Hyprland && ps -o pid,rss,%cpu,%mem -p "$(pidof Hyprland)"

# Frame timing / GPU
hyprctl version
WAYLAND_DEBUG=1 Hyprland 2>&1 | head    # verbose frame info
```

Record your results and adjust the profile or `blur_size`/`blur_passes` in
`config/settings.lua` accordingly.
