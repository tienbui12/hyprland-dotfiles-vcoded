# Tests

Offline checks that run in the build sandbox (no Hyprland/Wayland available).
Run everything with:

```bash
bash tests/run_all.sh
```

| Test | What it verifies |
|------|------------------|
| `lua_syntax.py` | Balanced delimiters/blocks and resolvable `dofile()` targets for every Lua file. |
| `qml_syntax.py` | Balanced delimiters, resolvable imports, and `qmldir` singleton declarations for every QML file. |
| `shellcheck.sh` | `bash -n` syntax check on all shell scripts. |
| `run_all.sh` (wallpaper) | The wallpaper generator produces a valid PNG. |
| `run_all.sh` (install) | `install.sh`/`uninstall.sh` round-trip preserves pre-existing user config in an isolated HOME. |

## Not covered here (requires real hardware)

These are documented in [../docs/TESTING.md](../docs/TESTING.md) and need a
running Hyprland 0.57.2 session:

- Booting the desktop and capturing screenshots.
- Validating the exact Hyprland 0.57.2 Lua API against the compositor.
- Real GPU/CPU performance measurement.

The Lua/QML checks are **static safety nets**, not full parsers or a substitute
for running the desktop.
