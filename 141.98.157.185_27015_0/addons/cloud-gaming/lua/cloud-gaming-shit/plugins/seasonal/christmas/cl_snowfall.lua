-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_snowfall.lua
local SNOW_RADIUS = 1400
local SNOW_RATE = 140
local SNOW_HEIGHT = 450
local SNOW_FALL = 70
local SNOW_SWAY = 6
local SNOW_DRIFT = Vector(6, 3, 0)
local SNOW_MAX_LIFE = 12
local SNOW_MAX_PER_FRAME = 20
local STORM_RADIUS = 900
local STORM_RATE = 1000
local STORM_FALL = 160
local STORM_SWAY = 40
local STORM_WIND = 420
local STORM_MAX_PER_FRAME = 60

local emitter
local pending = 0

local function FlakeLife(pos, velocity)
	if Christmas.Sheltered(pos) then return false end

	local path = util.TraceLine({start = pos, endpos = pos + velocity * SNOW_MAX_LIFE, mask = MASK_SOLID_BRUSHONLY})
	if !path.Hit then return SNOW_MAX_LIFE end
	if Christmas.Sheltered(path.HitPos - velocity:GetNormalized() * 4) then return false end

	return path.Fraction * SNOW_MAX_LIFE
end

local function EmitFlake(eye, storm, wind)
	local angle = math.Rand(0, math.pi * 2)
	local distance = Lerp(storm, SNOW_RADIUS, STORM_RADIUS) * math.sqrt(math.Rand(0, 1))
	local height = math.Rand(SNOW_HEIGHT / 2, SNOW_HEIGHT)
	local fall = math.Rand(0.8, 1.2) * Lerp(storm, SNOW_FALL, STORM_FALL)
	local sway = Lerp(storm, SNOW_SWAY, STORM_SWAY)
	local push = wind * STORM_WIND * storm
	local pos = Vector(eye.x + math.cos(angle) * distance, eye.y + math.sin(angle) * distance, eye.z + height) - push * (height / fall)
	local velocity = Vector(SNOW_DRIFT.x + math.Rand(-sway, sway), SNOW_DRIFT.y + math.Rand(-sway, sway), -fall) + push

	local life = FlakeLife(pos, velocity)
	if !life || life <= 0 then return end

	local flake = emitter:Add("particle/snow", pos)
	if !flake then return end

	local size = math.Rand(1.2, 2.6)
	flake:SetDieTime(life)
	flake:SetVelocity(velocity)
	flake:SetStartAlpha(230)
	flake:SetEndAlpha(230)
	flake:SetStartSize(size)
	flake:SetEndSize(size)
	flake:SetRoll(math.Rand(0, 360))
	flake:SetRollDelta(math.Rand(-1.5, 1.5))
end

hook.Add("Think", "Christmas.Snowfall", function()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local storm = Christmas.StormImmune(ply) && 0 || Christmas.StormStrength()
	pending = pending + FrameTime() * Lerp(storm, SNOW_RATE, STORM_RATE)
	local count = math.floor(pending)
	if count < 1 then return end
	pending = pending - count

	local eye = ply:EyePos()
	local wind = Christmas.StormWind()
	emitter = emitter || ParticleEmitter(eye)
	emitter:SetPos(eye)
	for i = 1, math.min(count, math.floor(Lerp(storm, SNOW_MAX_PER_FRAME, STORM_MAX_PER_FRAME))) do
		EmitFlake(eye, storm, wind)
	end
end)

