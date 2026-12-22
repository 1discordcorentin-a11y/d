-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/sh_timeline.lua
local E = {
	ID = "pp/event-1200s/passage",
	STATE = "pp/event-1200s/state",
	READY = "pp/event-1200s/ready",
	OUT = 1,
	BACK = 2,
	FINAL_BRAKE = 109.8,
	FREEZE = 118.35,
	TITLE = 120,
	AUDIO_END = 140,
	HOLD = 30,
}

E.END_TIME = E.TITLE + E.HOLD

function E.Ramp(t, from, to)
	local p = math.Clamp((t - from) / (to - from), 0, 1)

	return p * p * (3 - 2 * p)
end

local function blockInput(ply, cmd)
	if CLIENT and ply ~= LocalPlayer() then return end
	cmd:ClearButtons()
	cmd:ClearMovement()
	cmd:SetImpulse(0)
	cmd:SetViewAngles(ply:EyeAngles())
end

-- Ne pas toucher à FL_FROZEN, également utilisé par SAM et par le choix du personnage.
local function holdPosition(ply)
	if SERVER or ply == LocalPlayer() then return true end
end

function E.Lock(enabled)
	E.TimeStopped = enabled
	if enabled then
		hook.Add("StartCommand", E.ID, blockInput)
		hook.Add("Move", E.ID, holdPosition)
	else
		hook.Remove("StartCommand", E.ID)
		hook.Remove("Move", E.ID)
	end
end

return E

