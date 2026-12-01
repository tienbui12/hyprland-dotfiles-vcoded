-- ============================================================================
-- Furina's Fantasia · Hyprland 0.57.2 native Lua configuration (entry point)
--
-- Place/symlink at ~/.config/hypr/hyprland.lua
--
-- IMPORTANT (see docs/HYPRLAND_0.57.md):
--   Hyprland's Lua config for 0.57.x could not be verified against an installed
--   binary in the offline build environment. The API is therefore accessed
--   through a small compatibility shim in config/helpers.lua that prefers
--   `hl.*` and falls back to legacy global names. If Hyprland's final Lua API
--   differs, only that one file needs adjusting.
-- ============================================================================

local dir = (arg and arg[0] and arg[0]:match("^(.*)/[^/]*$")) or "."
-- When loaded by Hyprland, chunk path is the script path; make `...` style
-- requires work regardless of CWD.
local function loadmod(name)
  return dofile(dir .. "/config/" .. name .. ".lua")
end

-- Order matters: settings/colors first, then providers register options.
local settings = loadmod("settings")
_G.FURINA = settings   -- expose palette/profile to modules & external tooling

loadmod("environment")
loadmod("monitors")
loadmod("input")
loadmod("decoration")
loadmod("animations")
loadmod("workspaces")
loadmod("windowrules")
loadmod("keybinds")
loadmod("autostart")

-- Compositor behaviour
local h = dofile(dir .. "/config/helpers.lua")
h.cfgtbl("dwindle", {
  pseudotile = true,
  preserve_split = true,
  force_split = 2,
})
h.cfgtbl("master", { new_status = "master" })
h.cfgtbl("misc", {
  disable_hyprland_logo = true,
  disable_splash_rendering = true,
  force_default_wallpaper = 0,
  vfr = true,
})
h.cfgtbl("general", { layout = "dwindle" })
