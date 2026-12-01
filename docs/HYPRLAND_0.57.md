# Hyprland 0.57.2 — Configuration & API Notes

## Target compatibility

This project targets **Hyprland 0.57.2** with a **native Lua configuration**
(`hyprland.lua`), per the task's critical compatibility rules.

## Important verification disclaimer

The offline build sandbox used to author this repository **did not have network
access to `wiki.hypr.land` or `github.com/hyprwm/Hyprland`**, and did **not have
Hyprland installed**. Therefore the exact Lua configuration API for 0.57.2 could
**not be verified against the running compositor or the live documentation**.

To keep the config safe and adaptable, all Hyprland API calls go through a small
compatibility shim in [`config/helpers.lua`](../config/helpers.lua). It prefers a
`hl.*` global and falls back to legacy `hypr.*` / bare-global names. If the real
0.57.2 Lua API differs, **only that one file should need to change.**

## About "Lua config in 0.57.2"

Hyprland historically used a `hyprland.conf` (key = value) syntax. The task
states that **0.57.0+ no longer supports the legacy `.conf` provider** and
requires the **Lua configuration API**. If, on a real 0.57.2 install, Lua config
is exposed differently (e.g. a different entry filename or global table), adjust:

- `hyprland.lua` (entry point / module loading)
- `config/helpers.lua` (the `provider()` / `binder()` / `exec_once()` shims)

The per-option names (e.g. `general:gaps_in`, `decoration:blur:enabled`,
`monitor`, `windowrulev2`, `animation`, `bezier`, `env`, `bind`) follow the
long-standing Hyprland config schema, which has been stable across releases.

## Runtime options used (and where they live)

| Concern                | File                     | Key options                                   |
|------------------------|--------------------------|-----------------------------------------------|
| General layout/gaps    | `config/decoration.lua`  | `general:gaps_in/out`, `general:border_size`  |
| Borders/opacity/shadow | `config/decoration.lua`  | `decoration:*`, `col.active_border`           |
| Animations             | `config/animations.lua`  | `animations:enabled`, `bezier`, `animation`   |
| Input                  | `config/input.lua`       | `input:*`                                     |
| Monitors               | `config/monitors.lua`    | `monitor`                                     |
| Workspaces             | `config/workspaces.lua`  | `workspace`                                   |
| Window rules           | `config/windowrules.lua` | `windowrulev2`                                |
| Keybinds               | `config/keybinds.lua`    | `bind`                                        |
| Autostart              | `config/autostart.lua`   | `exec-once`                                   |
| Environment            | `config/environment.lua` | `env`                                         |

## Performance profiles

Two profiles are provided (see `config/settings.lua`):

- **beautiful** — blur on (size 6, 2 passes), shadows, full animations, 2 s polls.
- **lite** — blur off, no shadows, faster/shorter animations, 5 s polls.

Select with `export HYPRLAND_FURINA_PROFILE=lite` before starting Hyprland.

## What to verify on real hardware

1. `hyprland --version` reports **0.57.2**.
2. Lua entry filename expected by your build (`hyprland.lua` vs config dir).
3. `bind`, `monitor`, `windowrulev2`, `animation`, `bezier`, `env`, `exec-once`
   are accepted by the Lua provider (else map them in `config/helpers.lua`).
4. Blur cost on your iGPU; switch to the **lite** profile if it's heavy.
