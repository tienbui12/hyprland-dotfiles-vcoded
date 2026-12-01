-- Window appearance: rounding, borders, opacity, blur, shadows.
local dir = (...):gsub("decoration$", "")
local h = dofile(dir .. "helpers.lua")
local colors = dofile(dir .. "colors.lua")
local settings = dofile(dir .. "settings.lua")
local c = settings.palette
local p = settings.cur()

h.cfgtbl("general", {
  gaps_in  = p.gaps_in,
  gaps_out = p.gaps_out,
  border_size = p.border_size,
  ["col.active_border"]   = colors.gradient_active,
  ["col.inactive_border"] = colors.border_inactive,
  layout = "dwindle",
  allow_tearing = false,
})

h.cfgtbl("decoration", {
  rounding = p.rounding,

  blur = {
    enabled   = p.blur,
    size      = p.blur_size,
    passes    = p.blur_passes,
    new_optimizations = true,
    ignore_opacity = true,
    xray      = false,
    noise     = 0.0117,
    contrast  = 0.9,
    brightness = 0.85,
  },

  drop_shadow = p.shadow,
  shadow_range = 12,
  shadow_render_power = 3,
  ["col.shadow"] = tonumber("0xB3" .. c.deep_ocean, 16),

  active_opacity   = 0.97,
  inactive_opacity = 0.92,
  fullscreen_opacity = 1.0,

  dim_inactive = false,
})

h.cfgtbl("dwindle", {
  pseudotile = true,
  preserve_split = true,
  smart_split = false,
})

h.cfgtbl("master", {
  new_status = "master",
})

h.cfgtbl("misc", {
  disable_hyprland_logo = true,
  disable_splash_rendering = true,
  force_default_wallpaper = 0,
  vfr = true,
  mouse_move_enables_dpms = true,
  key_press_enables_dpms = true,
})

return settings
