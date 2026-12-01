# Screenshots

Real desktop screenshots require a running Hyprland session, which was **not
available in the offline build sandbox** (see [../docs/TESTING.md](../docs/TESTING.md)).
They were therefore **not fabricated**.

To populate this directory on real hardware, capture:

- `desktop-overview.png` — full desktop with panel + wallpaper
- `launcher.png` — application launcher open
- `dashboard.png` — control-center dashboard open
- `quick-settings.png` — quick settings popover
- `notification.png` — a notification popup
- `lock-screen.png` — hyprlock

Then reference them from the top-level [../README.md](../README.md).

For a preview of the generated wallpaper art (what the desktop background looks
like), regenerate and inspect:

```bash
python3 scripts/generate-wallpapers.py --res 1920x1080 --out wallpapers
python3 scripts/lib/downscale.py wallpapers/furina-1920x1080.ppm /tmp/preview.png
```
