-- Window rules (windowrulev2). Application-specific behaviour.
local h = dofile((...):gsub("windowrules$", "helpers.lua"))

local rules = {
  -- Scratchpads
  "float, class:^(scratch_term)$",
  "size 70% 70%, class:^(scratch_term)$",
  "center, class:^(scratch_term)$",
  "float, class:^(scratch_files)$",
  "size 75% 75%, class:^(scratch_files)$",
  "center, class:^(scratch_files)$",
  "float, class:^(scratch_music)$",
  "size 60% 65%, class:^(scratch_music)$",
  "center, class:^(scratch_music)$",

  -- Float common dialogs
  "float, class:^(pavucontrol)$",
  "float, class:^(blueman-manager)$",
  "float, class:^(nm-connection-editor)$",
  "float, title:^(Picture-in-Picture)$",
  "pin,  title:^(Picture-in-Picture)$",
  "float, class:^(org.pulseaudio.pavucontrol)$",
  "float, class:^(.*)([Dd]ialog)(.*)$",

  -- Idle inhibit for media / fullscreen
  "idleinhibit fullscreen, class:^(.*)$",
  "idleinhibit focus, class:^(mpv|vlc|firefox)$, title:^(.*)(YouTube|Netflix)(.*)$",

  -- Workspace assignment examples
  "workspace 2 silent, class:^(firefox)$",
  "workspace 3 silent, class:^(Code)$",
}
for _, r in ipairs(rules) do
  h.windowrule(r)
end
