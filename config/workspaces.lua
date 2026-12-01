-- Workspaces: numbered + special "scratchpad" workspaces.
local h = dofile((...):gsub("workspaces$", "helpers.lua"))

-- Default workspace rules (persist per monitor; adjust names to your outputs).
-- h.cfg("workspace", "1, monitor:eDP-1, default:true")
-- h.cfg("workspace", "2, monitor:HDMI-A-1, default:true")

-- Special (scratchpad) workspaces used by keybinds:
--   special:term, special:files, special:music
for _, name in ipairs({ "term", "files", "music" }) do
  h.cfg("workspace", "special:" .. name .. ", on-created-empty:true")
end
