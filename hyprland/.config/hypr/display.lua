-- Display / lid management
--
-- Goals:
--   * The internal panel follows the lid and whether an external screen exists,
--     without ever leaving the session with zero usable outputs.
--   * Nothing here suspends the machine. Suspend is explicit only
--     (see systemd/10-lid-no-suspend.conf in this repo).
--
-- States:
--   lid open                -> eDP-1 on  (stacked under the external if present)
--   lid closed + external   -> eDP-1 disabled
--   lid closed + no external-> eDP-1 stays enabled but DPMS off, so opening the
--                              lid (or any keypress) brings it straight back

local M = {}

local INTERNAL = "eDP-1"
local EXTERNAL = "DP-1"
local LID_STATE = "/proc/acpi/button/lid/LID0/state"

-- eDP-1 sits below the external; the external owns the origin (0,0) so every
-- global coordinate stays positive (flameshot & co. misplace UI on negatives)
-- eDP-1 is pinned below DP-1 at all times, docked or not. Parking it at 0x0 when
-- solo would collide with DP-1 the instant the cable goes back in (the external
-- comes up at 0x0 before we get a chance to move the panel) -> "monitors overlap".
-- `disabled = false` is required: a monitor spec alone does NOT clear a previous
-- `disabled = true`, it just reconfigures an output that stays off.
local INTERNAL_ON = { output = INTERNAL, mode = "preferred", position = "0x1440", scale = "1.6", disabled = false }
local EXT_ON = { output = EXTERNAL, mode = "preferred", position = "0x0", scale = "auto", disabled = false }

local function log(msg)
	local f = io.open("/tmp/hypr-display.log", "a")
	if f then
		f:write(os.date("%H:%M:%S "), msg, "\n")
		f:close()
	end
end

---@return boolean
local function lid_closed()
	local f = io.open(LID_STATE, "r")
	if not f then
		return false -- no lid switch exposed: treat as open, never blank blindly
	end
	local state = f:read("*a") or ""
	f:close()
	return state:match("closed") ~= nil
end

--- Real external monitors currently attached. FALLBACK is Hyprland's headless
--- placeholder output, which appears whenever no real output is lit — counting it
--- would look like "still docked" and keep the internal panel off.
---@return string[]
local function externals()
	local found = {}
	for _, m in ipairs(hl.get_monitors() or {}) do
		if m.name ~= INTERNAL and m.name ~= "FALLBACK" then
			table.insert(found, m.name)
		end
	end
	return found
end

--- Event payloads are userdata, not tables: `m.name` may not resolve, but
--- tostring() gives "HL.Monitor(<id>:<name>)".
---@return string|nil
local function monitor_name(m)
	if m == nil then
		return nil
	end
	local ok, n = pcall(function()
		return m.name
	end)
	if ok and type(n) == "string" then
		return n
	end
	return tostring(m):match("HL%.Monitor%(%d+:(.+)%)")
end

--- Hyprland dispatches monitor events before its own monitor list settles, so
--- re-read it a moment later rather than trusting it (or the event payload,
--- whose name field is nil on removal).
local function defer(fn)
	hl.timer(fn, { timeout = 300, type = "oneshot" })
end

-- Enabling or disabling an output makes Hyprland emit monitor.added/removed just
-- as a real hotplug would. Without this guard, Super+F1 disabled the panel, the
-- resulting "removed" event ran apply(), and apply() switched it right back on.
local self_change = false

local function guard()
	self_change = true
	hl.timer(function()
		self_change = false
	end, { timeout = 700, type = "oneshot" })
end

local function dpms(state)
	hl.exec_cmd("hyprctl dispatch dpms " .. state .. " " .. INTERNAL)
end

-- Set by Super+F1 so the panel stays off across later events. Cleared by F2, or
-- automatically when the external goes away (never sit with no usable screen).
M.manual_off = false

--- Bring the internal panel to whatever the current lid/monitor state calls for.
function M.apply()
	local ext = externals()
	local closed = lid_closed()

	if #ext == 0 then
		M.manual_off = false
	end

	guard()

	if closed and #ext > 0 then
		hl.monitor({ output = INTERNAL, disabled = true })
		log("lid closed, external(s) " .. table.concat(ext, ",") .. " -> eDP-1 disabled")
		return
	end

	if M.manual_off then
		log("lid open, " .. #ext .. " external(s) -> eDP-1 left off (Super+F1)")
		return
	end

	hl.monitor(INTERNAL_ON)
	dpms(closed and "off" or "on")
	log(("lid %s, %d external(s) -> eDP-1 enabled, dpms %s")
		:format(closed and "closed" or "open", #ext, closed and "off" or "on"))
end

--- Manual override for the internal panel; refuses to leave you with no screen.
---@param on boolean
function M.set_internal(on)
	local ext = externals()
	M.manual_off = not on
	guard()
	if on then
		hl.monitor(INTERNAL_ON)
		dpms("on")
		log("manual: eDP-1 on (" .. #ext .. " external)")
	elseif #ext > 0 then
		hl.monitor({ output = INTERNAL, disabled = true })
		log("manual: eDP-1 disabled")
	else
		dpms("off") -- only output: blank it, don't disable it
		log("manual: eDP-1 dpms off (only output)")
	end
end

--- Manual override for the external screen; same "never leave zero outputs" rule.
---@param on boolean
function M.set_external(on)
	guard()
	if on then
		hl.monitor(EXT_ON)
		hl.exec_cmd("hyprctl dispatch dpms on " .. EXTERNAL)
		log("manual: " .. EXTERNAL .. " on")
	elseif #hl.get_monitors() > 1 then
		hl.monitor({ output = EXTERNAL, disabled = true })
		log("manual: " .. EXTERNAL .. " disabled")
	else
		hl.exec_cmd("hyprctl dispatch dpms off " .. EXTERNAL)
		log("manual: " .. EXTERNAL .. " dpms off (only output)")
	end
end

function M.setup()
	hl.on("monitor.added", function(m)
		local name = monitor_name(m)
		if self_change then
			log("monitor.added " .. tostring(name) .. " (ours, ignored)")
			return
		end
		log("monitor.added " .. tostring(name))
		-- A `disabled = true` set by Super+F3 outlives the unplug, so a freshly
		-- plugged-in external would come back still switched off. Clear it.
		if name and name ~= INTERNAL and name ~= "FALLBACK" then
			hl.monitor({ output = name, disabled = false })
		end
		defer(M.apply)
	end)

	hl.on("monitor.removed", function()
		if self_change then
			log("monitor.removed (ours, ignored)")
			return
		end
		log("monitor.removed")
		defer(M.apply)
	end)

	hl.bind("switch:on:Lid Switch", function()
		log("lid switch: closed")
		M.apply()
	end, { locked = true })

	hl.bind("switch:off:Lid Switch", function()
		log("lid switch: open")
		M.apply()
	end, { locked = true })

	hl.on("hyprland.start", function()
		M.apply()
	end)

	-- Also settle state on `hyprctl reload`, once outputs have been enumerated
	hl.timer(function()
		M.apply()
	end, { timeout = 1000, type = "oneshot" })
end

return M
