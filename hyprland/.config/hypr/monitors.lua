-- Scale, resolution and arrangement are set from the monitor panel in the top
-- bar, as are refresh rate and rotation, and saved for each monitor in
-- ~/.local/state/omarchy/monitors/settings. This file is for what the panel
-- doesn't cover, and it loads after Omarchy's defaults. A choice made in the
-- panel still wins for that monitor, unless the panel's choices are switched
-- off below.
--
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Ignore the monitor panel's saved choices, so this file alone sets every
-- monitor, such as to keep the same setup in your dotfiles across machines.
-- The panel's changes then last only until Hyprland reloads. With the panel
-- off, match a monitor by its description rather than the port it's in:
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto", scale = 1.5 })
-- omarchy_monitor_panel_settings = false

-- Scale every monitor without a choice of its own (Omarchy picks "auto").
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })

-- GTK and XWayland scale, a whole number (Omarchy sets 2 until a scale is
-- chosen in the panel, then follows the lowest monitor scale).
-- hl.env("GDK_SCALE", "1")

-- Keep a monitor off, such as the phantom output an Apple 6K XDR can show.
-- hl.monitor({ output = "DP-3", disabled = true })

-- Run a mode the panel doesn't offer: a resolution below 1080p or of another
-- shape, a fast rate at a resolution other than the current one, or a scale
-- outside its presets.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "auto", scale = 1.5 })

-- 10-bit color.
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, bitdepth = 10 })

-- Variable refresh rate (0 = off, 1 = always, 2 = fullscreen only, 3 = fullscreen games/video).
-- hl.config({ misc = { vrr = 2 } })

-- Kept from your earlier monitors.lua, which is saved as monitors.lua.bak.1796657826.
local omarchy_gdk_scale = 1
local omarchy_monitor_scale = 1

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- "auto" positioning placed monitors in connection order, which put the
-- laptop panel on the left — backwards from the physical desk layout (Dell
-- U2421E on the left, laptop on the right). Pin explicit positions instead:
-- the Dell anchors the layout at 0x0, and eDP-1 sits to its right, starting
-- where the Dell's logical width (1920px at scale 1) ends.
--
-- Matched by "desc:" (EDID make+model), not a DP-N port name: DP-N is
-- assigned by DRM connector enumeration order, which can silently renumber
-- across a reboot, driver update, or Omarchy update -- this broke once
-- already (rule pinned to DP-1, monitor came back as DP-2, rule stopped
-- matching, layout fell through to the auto-position catch-all below and
-- reversed). desc: keys off the monitor's own EDID instead, so it survives
-- that. Get the exact string from `hyprctl monitors` -> description.
hl.monitor({ output = "desc:Dell Inc. DELL U2421E", mode = "1920x1200@59.95", position = "0x0", scale = 1 })

-- Pre-quattro ~/.config/hypr/monitors.conf pinned the laptop panel to a 1.2
-- fractional scale. This explicit eDP-1 rule (rather than editing
-- omarchy_monitor_scale above) is deliberate: quattro's own
-- omarchy-hyprland-monitor-clamshell / -scaling scripts look for an
-- hl.monitor rule keyed on the laptop's output name and keep it in sync
-- (e.g. Super+scroll scaling adjustments get written back here), while the
-- generic catch-all above stays free to apply to any external monitor.
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "1920x0", scale = 1.2 })

-- XWayland apps may render blurry at a fractional scale like 1.2. The old
-- config paired this with xwayland.force_zero_scaling = false — left out for
-- now; add it back if XWayland apps actually look off:
-- hl.config({ xwayland = { force_zero_scaling = false } })
