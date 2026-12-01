-- Monitor configuration. Defaults to auto-detection; edit per your hardware.
-- See docs/CUSTOMIZATION.md. Format: "NAME,RES@HZ,POSITION,SCALE"
local h = dofile((...):gsub("monitors$", "helpers.lua"))

-- Auto-detect preferred mode on all connected monitors.
h.monitor(",preferred,auto,1")

-- Examples (uncomment and adapt to your displays):
-- h.monitor("eDP-1,1920x1080@60,0x0,1")
-- h.monitor("HDMI-A-1,2560x1440@144,1920x0,1")
-- h.monitor("DP-1,3440x1440@100,0x0,1")            -- ultrawide
-- h.monitor("eDP-1,1366x768@60,0x0,1")             -- low-res laptop

-- Named workspaces per monitor (optional):
-- h.cfg("workspace", "1, monitor:eDP-1, default:true")
-- h.cfg("workspace", "2, monitor:HDMI-A-1, default:true")
