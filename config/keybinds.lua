-- Keybinds. Modifier: SUPER (the "Windows" key).
-- All shortcuts documented in docs/KEYBINDS.md and README.md.
local dir = (...):gsub("keybinds$", "")
local h = dofile(dir .. "helpers.lua")
local settings = dofile(dir .. "settings.lua")
local app = settings.apps

local MOD = "SUPER"

local bind = function(mods, key, disp, arg) h.bind(mods, key, disp, arg) end

-- Launchers & core apps
bind({ MOD }, "Return", "exec", app.terminal)
bind({ MOD }, "D", "exec", app.launcher)
bind({ MOD }, "E", "exec", app.filemanager)
bind({ MOD }, "B", "exec", app.browser)
bind({ MOD, "SHIFT" }, "E", "exec", app.editor)

-- Dashboard / quick settings (Quickshell)
bind({ MOD }, "A", "exec", "qs ipc call dashboard toggle")
bind({ MOD }, "N", "exec", "qs ipc call notif toggle")
bind({ MOD }, "S", "exec", "qs ipc call quicksettings toggle")

-- Window management
bind({ MOD }, "Q", "killactive", "")
bind({ MOD, "SHIFT" }, "C", "killactive", "")
bind({ MOD }, "V", "togglefloating", "")
bind({ MOD }, "F", "fullscreen", "0")
bind({ MOD, "SHIFT" }, "F", "fullscreen", "1")
bind({ MOD }, "P", "pseudo", "")
bind({ MOD }, "T", "togglesplit", "")

-- Focus (vim + arrows)
for _, k in ipairs({ { "H", "l" }, { "L", "r" }, { "K", "u" }, { "J", "d" },
                     { "Left", "l" }, { "Right", "r" }, { "Up", "u" }, { "Down", "d" } }) do
  bind({ MOD }, k[1], "movefocus", k[2])
end
-- Move windows
for _, k in ipairs({ { "H", "l" }, { "L", "r" }, { "K", "u" }, { "J", "d" },
                     { "Left", "l" }, { "Right", "r" }, { "Up", "u" }, { "Down", "d" } }) do
  bind({ MOD, "SHIFT" }, k[1], "movewindow", k[2])
end

-- Workspaces 1-10
for i = 1, 10 do
  local key = (i % 10) -- 1..9,0
  bind({ MOD }, tostring(key), "workspace", tostring(i))
  bind({ MOD, "SHIFT" }, tostring(key), "movetoworkspace", tostring(i))
end
bind({ MOD }, "mouse_down", "workspace", "e+1")
bind({ MOD }, "mouse_up", "workspace", "e-1")

-- Scratchpads
bind({ MOD }, "grave", "togglespecialworkspace", "term")
bind({ MOD, "SHIFT" }, "grave", "movetoworkspace", "special:term")
bind({ MOD }, "F1", "togglespecialworkspace", "files")
bind({ MOD }, "F2", "togglespecialworkspace", "music")

-- Screenshots / recording
bind({}, "Print", "exec", app.screenshot)
bind({ MOD }, "Print", "exec", app.screenshot_full)
bind({ MOD, "SHIFT" }, "S", "exec", "hyprshot -m region --clipboard-only")
bind({ MOD, "SHIFT" }, "R", "exec", "wf-recorder -g \"$(slurp)\"")

-- Session
bind({ MOD, "SHIFT" }, "Q", "exec", app.lockscreen)
bind({ MOD, "CTRL" }, "L", "exec", app.lockscreen)
bind({ MOD, "SHIFT" }, "X", "exec", "qs ipc call powermenu toggle")
bind({ MOD, "CTRL", "SHIFT" }, "Q", "exit", "")

-- Media keys
bind({}, "XF86AudioPlay", "exec", "playerctl play-pause")
bind({}, "XF86AudioNext", "exec", "playerctl next")
bind({}, "XF86AudioPrev", "exec", "playerctl previous")
bind({}, "XF86AudioMute", "exec", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
bind({}, "XF86AudioMicMute", "exec", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")

-- Volume / brightness (repeatable)
local function bindl(mods, key, disp, arg) -- locked + repeating
  local b = (type(h.bind) == "function") and h.bind or function() end
  -- use hl.bind with flags if available; fall back to plain bind
  if type(hl) == "table" and type(hl.bind) == "function" then
    hl.bind(table.concat(mods, " "), key, disp, arg, { locked = true, repeating = true })
  else
    b(mods, key, disp, arg)
  end
end
bindl({}, "XF86AudioRaiseVolume", "exec", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
bindl({}, "XF86AudioLowerVolume", "exec", "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-")
bindl({}, "XF86MonBrightnessUp", "exec", "brightnessctl set 5%+")
bindl({}, "XF86MonBrightnessDown", "exec", "brightnessctl set 5%-")
