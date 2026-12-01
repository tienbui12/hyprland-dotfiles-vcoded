-- Keyboard, mouse and touchpad input.
local h = dofile((...):gsub("input$", "helpers.lua"))

h.cfgtbl("input", {
  kb_layout     = "us",
  kb_variant    = "",
  kb_model      = "",
  kb_options    = "caps:escape",   -- caps acts as Esc; remove if unwanted
  kb_rules      = "",
  numlock_by_default = true,

  follow_mouse  = 1,
  sensitivity   = 0,
  accel_profile = "flat",

  touchpad = {
    natural_scroll = true,
    disable_while_typing = true,
    tap_to_click = true,
  },
})

h.cfg("input:touchpad:scroll_factor", 1.0)

-- Per-device overrides (example):
-- h.cfg("device[my-mouse]:sensitivity", -0.2)
