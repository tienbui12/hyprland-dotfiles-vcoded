-- Session environment variables.
local h = dofile((...):gsub("environment$", "helpers.lua"))

-- Wayland / Qt / GTK
h.env("XDG_SESSION_TYPE", "wayland")
h.env("XDG_CURRENT_DESKTOP", "Hyprland")
h.env("XDG_SESSION_DESKTOP", "Hyprland")
h.env("QT_QPA_PLATFORM", "wayland;xcb")
h.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
h.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
h.env("GDK_BACKEND", "wayland,x11")
h.env("SDL_VIDEODRIVER", "wayland")
h.env("CLUTTER_BACKEND", "wayland")
h.env("MOZ_ENABLE_WAYLAND", "1")
h.env("XCURSOR_SIZE", "24")
h.env("HYPRCURSOR_SIZE", "24")
h.env("XCURSOR_THEME", "Bibata-Modern-Ice")

-- Font / locale hints for proper Vietnamese & CJK rendering.
h.env("GTK_IM_MODULE", "ibus")
h.env("QT_IM_MODULE", "ibus")
h.env("XMODIFIERS", "@im=ibus")

-- Hardware cursors on Nvidia can be problematic; leave software cursor off by
-- default but keep it easy to enable:
-- h.env("WLR_NO_HARDWARE_CURSORS", "1")
-- h.env("LIBVA_DRIVER_NAME", "nvidia")
