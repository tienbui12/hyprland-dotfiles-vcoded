-- Shared helpers for the Furina's Fantasia Hyprland config.
local M = {}

local unpack_ = table.unpack or unpack

--- Call a Hyprland config function (hl.config / hypr.config) with the first
--- global that exists. The exact Lua API surface for Hyprland 0.57.x could not
--- be verified offline (see docs/HYPRLAND_0.57.md), so this indirection keeps
--  the config easy to adapt in ONE place.
local function provider()
  if type(hl) == "table" and type(hl.config) == "function" then
    return hl.config, "hl.config"
  elseif type(hypr) == "table" and type(hypr.config) == "function" then
    return hypr.config, "hypr.config"
  elseif type(config) == "function" then
    return config, "config"
  end
  return nil, nil
end

local function binder()
  if type(hl) == "table" and type(hl.bind) == "function" then
    return hl.bind, "hl.bind"
  elseif type(hypr) == "table" and type(hypr.bind) == "function" then
    return hypr.bind, "hypr.bind"
  elseif type(bind) == "function" then
    return bind, "bind"
  end
  return nil, nil
end

--- Set a config value: cfg("general:gaps_in", 4)
function M.cfg(path, value)
  local fn = provider()
  if fn then fn(path, value) end
end

--- Set a nested config table: cfgtbl("decoration:blur", { enabled = true })
function M.cfgtbl(path, tbl)
  local fn = provider()
  if fn then fn(path, tbl) end
end

--- Register a keybind.
--- M.bind({"SUPER"}, "Return", "exec", "kitty")
function M.bind(mods, key, dispatcher, arg)
  local fn = binder()
  if not fn then return end
  -- Support both bind(mods, key, dispatcher, arg) and bind({mods}, key, ...)
  if type(mods) == "table" then
    mods = table.concat(mods, " ")
  end
  fn(mods, key, dispatcher, arg)
end

--- exec-once / autostart.
function M.exec_once(cmd)
  if type(hl) == "table" and type(hl.exec_once) == "function" then
    hl.exec_once(cmd)
  elseif type(hypr) == "table" and type(hypr.exec_once) == "function" then
    hypr.exec_once(cmd)
  elseif type(exec_once) == "function" then
    exec_once(cmd)
  end
end

--- Monitor rule.
function M.monitor(rule)
  local fn = provider()
  if fn then fn("monitor", rule) end
end

--- windowrule / windowrulev2.
function M.windowrule(rule)
  local fn = provider()
  if fn then fn("windowrulev2", rule) end
end

--- Environment variable.
function M.env(name, value)
  local fn = provider()
  if fn then fn("env", name .. "," .. tostring(value)) end
end

return M
