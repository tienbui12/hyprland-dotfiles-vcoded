-- Animations: smooth but restrained. Disabled-heavy in the lite profile.
local dir = (...):gsub("animations$", "")
local h = dofile(dir .. "helpers.lua")
local settings = dofile(dir .. "settings.lua")
local p = settings.cur()

h.cfgtbl("animations", {
  enabled = p.animations,
})

-- Bezier curves (name, x0, y0, x1, y1)
local beziers = {
  { "easeOutQuint", 0.23, 1.0, 0.32, 1.0 },
  { "easeOutCubic", 0.33, 1.0, 0.68, 1.0 },
  { "easeInOutCubic", 0.65, 0.0, 0.35, 1.0 },
  { "spring", 0.34, 1.56, 0.64, 1.0 },   -- gentle overshoot
}
for _, b in ipairs(beziers) do
  h.cfg("bezier", table.concat(b, ", "))
end

local sp = p.anim_speed
-- animation = name, on/off, speed, curve [, style]
local anims = {
  { "windows", 1, 4.0 * sp, "easeOutQuint", "slide" },
  { "windowsIn", 1, 4.0 * sp, "easeOutQuint", "slide" },
  { "windowsOut", 1, 3.0 * sp, "easeInOutCubic", "slide" },
  { "windowsMove", 1, 3.5 * sp, "easeInOutCubic" },
  { "border", 1, 6.0 * sp, "easeOutCubic" },
  { "borderangle", 1, 4.0 * sp, "easeInOutCubic" },
  { "fade", 1, 4.0 * sp, "easeOutCubic" },
  { "fadeIn", 1, 4.0 * sp, "easeOutCubic" },
  { "fadeOut", 1, 3.0 * sp, "easeInOutCubic" },
  { "workspaces", 1, 4.5 * sp, "easeOutQuint", "slide" },
  { "specialWorkspace", 1, 4.0 * sp, "easeInOutCubic", "slidevert" },
}
if p.animations then
  for _, a in ipairs(anims) do
    h.cfg("animation", table.concat(a, ", "))
  end
end
