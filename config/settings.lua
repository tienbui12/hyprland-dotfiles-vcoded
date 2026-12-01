-- Furina's Fantasia · global settings, palette & performance profiles.
local colors = dofile((...):gsub("settings$", "colors.lua"))

local M = {}

M.palette = colors.hex

-- Active performance profile: "beautiful" | "lite"
-- Override with:  HYPRLAND_FURINA_PROFILE=lite  (env) before starting Hyprland.
local function getenv(n, d)
  local v = os.getenv(n)
  return (v ~= nil and v ~= "") and v or d
end
M.profile = getenv("HYPRLAND_FURINA_PROFILE", "beautiful")

M.profiles = {
  beautiful = {
    blur        = true,
    blur_size   = 6,
    blur_passes = 2,
    shadow      = true,
    animations  = true,
    anim_speed  = 1.0,
    animated_wp = false, -- opt-in even on beautiful
    border_size = 2,
    gaps_in     = 5,
    gaps_out    = 10,
    rounding    = 12,
    poll_ms     = 2000, -- widget/sysmon refresh
  },
  lite = {
    blur        = false,
    blur_size   = 3,
    blur_passes = 1,
    shadow      = false,
    animations  = true,  -- keep *short* animations for usability
    anim_speed  = 2.5,   -- higher = faster
    animated_wp = false,
    border_size = 1,
    gaps_in     = 3,
    gaps_out    = 6,
    rounding    = 8,
    poll_ms     = 5000,
  },
}

function M.cur()
  return M.profiles[M.profile] or M.profiles.beautiful
end

-- Fonts (elegant UI + readable mono, with Vietnamese/CJK fallback in fontconfig).
M.fonts = {
  ui        = "Inter",
  ui_fancy  = "Playfair Display",   -- theatrical headings
  mono      = "JetBrains Mono",
  fallback  = "Noto Sans", "Noto Sans CJK", "Noto Sans Vietnamese",
  icon      = "Symbols Nerd Font",
}

-- Default applications.
M.apps = {
  terminal    = "kitty",
  launcher    = "rofi -show drun",
  filemanager = "thunar",
  browser     = "firefox",
  editor      = "kitty nvim",
  lockscreen  = "hyprlock",
  screenshot  = "hyprshot -m region",
  screenshot_full = "hyprshot -m output",
}

return M
