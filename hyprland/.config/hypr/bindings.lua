-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- Note: the pre-quattro ~/.config/hypr/bindings.conf had ~20 app-launch binds
-- (browser, webapps, Signal, Obsidian, etc.) but those were just an old
-- capture of Omarchy's own default bindings, not real customizations —
-- Omarchy's current default bindings/applications.lua already covers all of
-- them, so they were intentionally left out here. Only the binds below were
-- genuinely yours.

local home = os.getenv("HOME")

-- Cycle through the configured keyboard layouts (us,tr,il — see input.lua).
o.bind("SUPER + BACKSLASH", "Cycle keyboard layout", home .. "/.local/bin/hypr-cycle-layouts")
o.bind("SUPER + SHIFT + BACKSLASH", "Cycle keyboard layout (prev)", home .. "/.local/bin/hypr-cycle-layouts --prev")

-- Pin workspaces 1-5 to specific monitors, on top of Omarchy's per-monitor
-- workspace blocks (default/hypr/monitor-workspaces.lua): 1, 4, 5 live on the
-- external monitor, 2, 3 on the laptop panel. The monitor is chosen when the
-- key is pressed, so any dock/display works; with no external monitor every
-- key falls back to the laptop's slot of the same number. Keys 6-0 stay as
-- Omarchy's defaults (slot on the focused monitor).
--
-- Only public Omarchy API is used (o.rebind, o.workspaces.focus/workspace_id).
-- After an Omarchy update, if these break, re-read monitor-workspaces.lua.
local external_slots = { [1] = true, [4] = true, [5] = true }

local function pinned_monitor(slot)
  local internal, external
  for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.name:match("^eDP") or monitor.name:match("^LVDS") or monitor.name:match("^DSI") then
      internal = internal or monitor
    else
      external = external or monitor
    end
  end
  if external_slots[slot] and external then
    return external
  end
  return internal or external
end

for slot = 1, 5 do
  local key = "code:" .. tostring(slot + 9)

  o.rebind("SUPER + " .. key, "Switch to workspace " .. slot, function()
    local monitor = pinned_monitor(slot)
    if monitor then
      o.workspaces.focus(slot, monitor.name)()
    end
  end)

  for _, follow in ipairs({ true, false }) do
    local keys = follow and ("SUPER + SHIFT + " .. key) or ("SUPER + SHIFT + ALT + " .. key)
    local label = follow and "Move window to workspace " or "Move window silently to workspace "
    o.rebind(keys, label .. slot, function()
      local window = hl.get_active_window()
      local monitor = pinned_monitor(slot)
      if not window or not monitor then
        return
      end
      hl.dispatch(hl.dsp.window.move({
        workspace = tostring(o.workspaces.workspace_id(monitor, slot)),
        follow = follow,
        window = "address:" .. window.address,
      }))
    end)
  end
end
