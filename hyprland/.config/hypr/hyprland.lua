-- Hyprland Lua configuration (Migrated from hyprland.conf)
-- Refer to the wiki for more information: https://wiki.hypr.land/Configuring/Start/

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- DP-1 sits above eDP-1; DP-1 is the origin (0,0) so all global coordinates
-- stay positive — flameshot (and others) misplace their UI on negative coords
hl.monitor({
	output = "eDP-1",
	mode = "preferred",
	position = "0x1440",
	scale = "1.6",
})

hl.monitor({
	output = "DP-1",
	mode = "preferred",
	position = "0x0",
	scale = "auto",
})

-- Auto-manage eDP-1 on monitor hotplug / lid events; never auto-suspends
local display = require("display")
display.setup()

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local fileManager = "nautilus"
local menu = "rofi -show drun"
local browser = "firefox"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	-- hl.exec_cmd("waybar & hyprpaper & swaync")
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("qs")
	hl.exec_cmd("/usr/bin/lxpolkit")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 5,
		border_size = 2,
		col = {
			active_border = { colors = { "rgba(C8C8C8ff)", "rgba(6A6A6Aff)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 10,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
		shadow = {
			enabled = false, -- Matches commented out drop_shadow = true
		},
	},

	-- dwindle = {
	-- 	pseudotile = true,
	-- 	preserve_split = true,
	-- },

	master = {
		new_status = "master",
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
		-- Safety net: any input wakes a DPMS-off panel, so a blanked internal
		-- screen can never lock you out (see display.lua)
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,
	},

	input = {
		kb_layout = "us",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = false,
		},
	},
})

--------------------
---- ANIMATIONS ----
--------------------

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("been", { type = "bezier", points = { { 0.24, 0.9 }, { 0.25, 0.91 } } })
hl.curve("been2", { type = "bezier", points = { { 0, 0.94 }, { 0.5, 0.99 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })
hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.1 }, { 0.1, 1.1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("slow", { type = "bezier", points = { { 0, 0.85 }, { 0.3, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.7, 0.6 }, { 0.1, 1.1 } } })
hl.curve("bounce", { type = "bezier", points = { { 1.1, 1.6 }, { 0.1, 0.85 } } })
hl.curve("sligshot", { type = "bezier", points = { { 1, -1 }, { 0.15, 1.25 } } })
-- hl.curve("nice", { type = "bezier", points = { { 0, 6.9 }, { 0.5, -4.20 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bounce", style = "popin" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "slow", style = "popin" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "been", style = "popin 70%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "overshot" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })

----------------------
---- DEVICE CONFIG ----
----------------------

hl.device({
	name = "epic-mouse-v1",
	sensitivity = -0.5,
})

----------------------
---- WINDOW RULES ----
----------------------

hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Zoom window rules and handlers.

-- Zoom uses transparent XWayland windows for notifications, annotation,
-- presenter controls and screen sharing. Tiling these creates oversized empty
-- surfaces; compositor blur fills their otherwise transparent margins.
hl.window_rule({
	name = "zoom-transparent-surfaces",
	match = { class = "^zoom$" },
	float = true,
	no_blur = true,
	no_shadow = true,
})

-- Keep the normal home and meeting windows in the tiling layout. This rule
-- follows the floating default so only auxiliary Zoom windows stay floating.
-- Bare "Zoom Workplace" is also used by incoming-chat notifications.
hl.window_rule({
	name = "zoom-main-windows",
	match = { class = "^zoom$", title = "^(Zoom Workplace - .*|Meeting)$" },
	tile = true,
})

-- Zoom draws these frames itself; extra borders/rounding clip controls and
-- outline the transparent surface instead of the visible content.
hl.window_rule({
	name = "zoom-floating-decoration",
	match = { class = "^zoom$", float = true },
	border_size = 0,
	rounding = 0,
	no_anim = true,
})

-- The interactive sharing toolbar and preview incorrectly advertise the X11
-- TOOLTIP type. Override its input suppression for these two windows only.
hl.window_rule({
	name = "zoom-sharing-input",
	match = { class = "^zoom$", title = "^as_(toolbar|preview)$" },
	allows_input = true,
	no_focus = false,
	pin = true,
})

----------------------
---- KEYBINDINGS  ----
----------------------

local mainMod = "SUPER"

-- Basic binds
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call controlcenter toggle"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.layout("togglesplit"))

-- Monitor control (display.lua keeps at least one output alive)
hl.bind(mainMod .. " + F1", function()
	display.set_internal(false)
end)
hl.bind(mainMod .. " + F2", function()
	display.set_internal(true)
end)
hl.bind(mainMod .. " + F3", function()
	display.set_external(false)
end)
hl.bind(mainMod .. " + F4", function()
	display.set_external(true)
end)

-- Magnifier
local MAX_ZOOM = 3
local MIN_ZOOM = 1
local ZOOM_TOGGLE_FACTOR = 1.5

---@param offset number
---@return nil
local function zoom(offset)
	local current = hl.get_config("cursor.zoom_factor")
	if offset ~= nil then
		current = current + offset
	elseif current ~= MIN_ZOOM then
		current = MIN_ZOOM
	else
		current = ZOOM_TOGGLE_FACTOR
	end
	current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
	hl.config({ cursor = { zoom_factor = current } })
end

hl.bind(mainMod .. " + SHIFT + minus", function()
	zoom(-0.5)
end)
hl.bind(mainMod .. " + SHIFT + equal", function()
	zoom(0.5)
end)
-- hl.bind(mainMod .. " + SHIFT + minus", function()
-- 	hl.set_config("cursor:zoom_factor", hl.get_config("cursor:zoom_factor") - 0.5)
-- end)
-- hl.bind(mainMod .. " + SHIFT + equal", function()
-- 	hl.set_config("cursor:zoom_factor", hl.get_config("cursor:zoom_factor") + 0.5)
-- end)

hl.bind(mainMod .. " + CTRL + P", hl.dsp.exec_cmd("/usr/local/bin/hyprland.sh"))

-- Hyprshot
hl.bind(mainMod .. " + HOME", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only --freeze"))

-- Focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Resize (relative = true, else x/y are read as an absolute target size)
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }))

-- Move. A bare `direction` moves a tiled window within the layout, but slams a
-- FLOATING one against the monitor edge -- useless for positioning it. So nudge
-- floating windows by x/y instead (the moveactive equivalent).
local MOVE_STEP = 50

local MOVE_DELTAS = {
	left = { x = -MOVE_STEP, y = 0 },
	right = { x = MOVE_STEP, y = 0 },
	up = { x = 0, y = -MOVE_STEP },
	down = { x = 0, y = MOVE_STEP },
}

---@param direction "left"|"right"|"up"|"down"
---@return nil
local function move_window(direction)
	local win = hl.get_active_window()
	if win and win.floating then
		local delta = MOVE_DELTAS[direction]
		hl.dispatch(hl.dsp.window.move({ x = delta.x, y = delta.y, relative = true }))
	else
		hl.dispatch(hl.dsp.window.move({ direction = direction }))
	end
end

hl.bind(mainMod .. " + CTRL + H", function()
	move_window("left")
end)
hl.bind(mainMod .. " + CTRL + L", function()
	move_window("right")
end)
hl.bind(mainMod .. " + CTRL + K", function()
	move_window("up")
end)
hl.bind(mainMod .. " + CTRL + J", function()
	move_window("down")
end)

-- Workspaces
for i = 1, 10 do
	local key = i % 10
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Mouse (drag = true is the bindm equivalent; `mouse` is not a bind option)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio / Brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), { locked = true, repeating = true })

-- Playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
