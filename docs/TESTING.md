# Testing & Visual QA

## Environmental limitation (read first)

This repository was authored in an **offline Linux container** with:

- **No Hyprland installed** and **no Wayland/X display** (no compositor).
- **No network access** to `wiki.hypr.land` or `github.com/hyprwm/Hyprland`.
- No `lua`, `qmllint`, `shellcheck`, or Pillow available to install.

Therefore the following could **not** be executed here and are documented rather
than falsely claimed:

- Booting the desktop / capturing real screenshots.
- Validating the exact Hyprland 0.57.2 Lua API against the running compositor.
- Measuring real GPU/CPU performance.

What **was** done here:

- Static validation of every Lua file (`tests/lua_syntax.py`).
- Static validation of every QML file (`tests/qml_syntax.py`).
- `bash -n` syntax check on all shell scripts.
- Dry-run of `install.sh` / `uninstall.sh`.
- Generation + pixel inspection of all four wallpapers.

## Manual QA checklist (run on real hardware)

1. **Start the session.** Log into Hyprland 0.57.2.
2. **Desktop overview.** Panel visible, wallpaper correct, no overlap.
3. **App launcher.** `Super + D` opens launcher; search + launch works.
4. **Dashboard.** `Super + A` opens/closes smoothly; clock/calendar/weather/
   system monitor/music all show live data.
5. **Quick settings.** `Super + S`; volume/brightness/wifi toggles respond.
6. **Notifications.** Trigger one (e.g. `notify-send hi`), confirm popup.
7. **Lock screen.** `Super + Shift + Q`; lock and unlock with password.
8. **Workspaces.** `Super + 1..0` switch; indicator highlights correctly.
9. **Windows.** Open several apps; tiling/floating/fullscreen all behave.
10. **Media.** Play music; MPRIS controls work; artwork shows.
11. **Wallpaper.** Confirm hyprpaper applied the generated image.
12. **Resolutions.** Repeat at 1366×768, 1920×1080, 2560×1440, ultrawide.

After each step, evaluate: visual balance, spacing, typography, contrast,
clipping, alignment, and whether widgets overlap the character.

## Automated checks (run anywhere)

```bash
python3 tests/lua_syntax.py      # Lua structure + dofile targets
python3 tests/qml_syntax.py      # QML structure + imports + qmldir
bash tests/shellcheck.sh         # bash -n on all scripts
bash tests/install_dryrun.sh     # non-destructive install dry-run
```

## Screenshot capture

Screenshots are stored in [`screenshots/`](../screenshots/). Because a live
compositor was unavailable in the build sandbox, real captures must be produced
on hardware. Place them there and reference them from the README.
