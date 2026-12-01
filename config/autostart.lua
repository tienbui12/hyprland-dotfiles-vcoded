-- Autostart services. Safe: each command is guarded by `command -v` where the
-- helper supports it, so missing apps don't break startup.
local dir = (...):gsub("autostart$", "")
local h = dofile(dir .. "helpers.lua")
local settings = dofile(dir .. "settings.lua")

local function run(cmd)
  -- Guard: only start if the binary exists (first token).
  local bin = cmd:match("^%S+")
  h.exec_once(string.format("sh -c 'command -v %s >/dev/null 2>&1 && exec %s'", bin, cmd))
end

-- Core session services
run("hyprpaper")                                   -- wallpaper
run("qs -c furinas-fantasia")                      -- panel / dashboard / widgets
run("swaync")                                      -- notifications
run("hypridle")                                    -- idle management -> hyprlock
run("nm-applet --indicator")                       -- network tray
run("blueman-applet")                              -- bluetooth tray
run("wl-paste --watch cliphist store")             -- clipboard history
run("ibus-daemon -drx")                            -- input method (Vietnamese/CJK)
run("systemctl --user start pipewire wireplumber") -- audio

-- Optional animated wallpaper (profile-gated). Disabled by default.
if settings.cur().animated_wp then
  run("mpvpaper -o 'loop' '*' ~/Videos/furina-wallpaper.mp4")
end
