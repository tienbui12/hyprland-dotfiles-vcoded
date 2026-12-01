-- Furina's Fantasia · canonical palette (single source of truth for Hyprland).
-- Keep in sync with shell/themes/FurinaTheme.qml and scripts/lib/palette.py.
local M = {}

-- RRGGBB (used for most Hyprland colour options; Hyprland also accepts 0xAARRGGBB)
M.hex = {
  deep_ocean  = "14243B",
  midnight    = "192C49",
  furina_blue = "74B9E8",
  sky_blue    = "A9D8F5",
  soft_cyan   = "B9F0F4",
  pearl_white = "F5F6FA",
  champagne   = "DCC18A",
  lavender    = "C8B9E8",
  soft_pink   = "F0C9D8",
}

-- Pre-multiplied ARGB helpers (0xAARRGGBB) for borders/gradients.
local function argb(a, hex)
  return tonumber(string.format("%02X%s", a, hex), 16)
end

M.border_active   = argb(0xEE, M.hex.furina_blue)
M.border_inactive = argb(0x66, M.hex.midnight)
M.group_active    = argb(0xEE, M.hex.champagne)
M.group_inactive  = argb(0x55, M.hex.midnight)

-- Gradient endpoints for borders (furina blue -> lavender accent).
M.gradient_active = { argb(0xEE, M.hex.furina_blue), argb(0xEE, M.hex.lavender) }

return M
