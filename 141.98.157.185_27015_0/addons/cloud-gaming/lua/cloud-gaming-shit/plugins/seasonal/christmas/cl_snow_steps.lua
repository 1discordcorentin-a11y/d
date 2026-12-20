-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_snow_steps.lua
local TRACE_UP = 8
local TRACE_DOWN = 24
local SKY_TRACE = 16384
local FLAT = 0.7
local CRUNCH_SOUNDS = {
	"player/footsteps/snow1.wav",
	"player/footsteps/snow2.wav",
	"player/footsteps/snow3.wav",
	"player/footsteps/snow4.wav",
	"player/footsteps/snow5.wav",
	"player/footsteps/snow6.wav",
}

local function OnSnow(tr)
	if Christmas.Snowed(tr.HitTexture) then return true end
	if !Christmas.SnowLayerFloor(tr.HitTexture) then return false end

	return util.TraceLine({start = tr.HitPos + Vector(0, 0, TRACE_UP), endpos = tr.HitPos + Vector(0, 0, SKY_TRACE), mask = MASK_SOLID_BRUSHONLY}).HitSky
end

hook.Add("PlayerFootstep", "Christmas.SnowSteps", function(ply, pos, foot, sound, volume)
	if ply == LocalPlayer() && !IsFirstTimePredicted() then return end

	local start = pos + Vector(0, 0, TRACE_UP)
	local tr = util.TraceLine({start = start, endpos = start - Vector(0, 0, TRACE_UP + TRACE_DOWN), mask = MASK_SOLID_BRUSHONLY})
	if !tr.Hit || tr.StartSolid || tr.HitNormal.z < FLAT || !OnSnow(tr) then return end

	ply:EmitSound(CRUNCH_SOUNDS[math.random(#CRUNCH_SOUNDS)], 75, math.random(95, 105), volume)
	Christmas.SnowPrint(tr.HitPos, tr.HitNormal, ply:EyeAngles().y, foot)
	return true
end)

