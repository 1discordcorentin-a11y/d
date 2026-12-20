-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_storm.lua
local OUTDOOR_CHECK = 0.2
local OUTDOOR_FADE = 1.5
local NIGHT_FADE = 6
local SKY_OFFSETS = {
	Vector(0, 0, 0),
	Vector(100, 0, 0),
	Vector(-100, 0, 0),
	Vector(0, 100, 0),
	Vector(0, -100, 0),
}

local FOG_START = 0
local FOG_END = 350
local FOG_GUST_END = 150
local FOG_CALM_END = 4000
local FOG_DENSITY = 1
local FOG_DAY = Vector(206, 212, 220)
local FOG_NIGHT = Vector(38, 44, 56)

local COLD_COLOUR = 0.35
local COLD_CONTRAST = 0.1
local COLD_BRIGHTNESS = 0.04
local COLD_BLUE = 0.03

local FROST_SIZE = 0.22
local FROST_ALPHA = 190
local FROST_GROW = 12
local FROST_MELT = 3
local FROST_COLOR = Color(215, 232, 255)
local FROST_LEFT = Material("vgui/gradient-l")
local FROST_RIGHT = Material("vgui/gradient-r")
local FROST_TOP = Material("vgui/gradient-u")
local FROST_BOTTOM = Material("vgui/gradient-d")

local WIND_SOUND = "ambient/wind/wasteland_wind.wav"
local WIND_VOLUME = 0.9
local WIND_INDOOR_VOLUME = 0.25
local WIND_INDOOR_PITCH = 80
local GUST_SOUNDS = {
	"ambient/wind/windgust_strong.wav",
	"ambient/wind/windgust.wav",
	"ambient/wind/wind_gust_2.wav",
	"ambient/wind/wind_gust_8.wav",
	"ambient/wind/wind_gust_10.wav",
	"ambient/wind/wind_moan1.wav",
	"ambient/wind/wind_moan2.wav",
	"ambient/wind/wind_moan4.wav",
}
local GUST_CALM = 12
local GUST_PEAK = 4
local GUST_HOLD = 0.8
local GUST_RISE = 0.5
local GUST_FALL = 1.5

local WHIP_RATE = 150
local WHIP_MAX_PER_FRAME = 8
local WHIP_SPEED = 750
local WHIP_LIFE = 1.5

local SHEET_CALM = 7
local SHEET_PEAK = 1.5
local SHEET_PUFFS = 7
local SHEET_DISTANCE = 600
local SHEET_WIDTH = 500
local SHEET_SPREAD = 300
local SHEET_SPEED = 750
local SHEET_LIFE = 2.5
local SHEET_ALPHA = 70
local SHEET_DAY = Vector(235, 240, 248)
local SHEET_NIGHT = Vector(70, 78, 96)

local colourModify = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}

local TUNNELS = {
	[Cloud.MapName] = {
		{Vector(-5528, 1126, -220), Vector(-5018, 1561, 2)},
		{Vector(-4470, -9396, -220), Vector(-4032, -7577, 15)},
		{Vector(-4470, -7577, -220), Vector(-4096, -7168, 23)},
		{Vector(-4096, -7577, -220), Vector(-4032, -7226, 15)},
		{Vector(-3876, 4187, -220), Vector(-3357, 5551, 10)},
		{Vector(-3357, 4950, -220), Vector(-3072, 5120, -36)},
		{Vector(-3357, 5120, -220), Vector(-3285, 5213, -36)},
		{Vector(-3285, 5120, -220), Vector(-2080, 5552, 24)},
		{Vector(-3285, 5552, -220), Vector(-1528, 6010, 24)},
		{Vector(-2046, 6010, -220), Vector(-1528, 6573, 24)},
		{Vector(-3072, 4950, -220), Vector(-2080, 5120, 24)},
		{Vector(-2873, -4343, -220), Vector(-2435, -2432, 5)},
		{Vector(-2873, -784, -220), Vector(-2516, 1126, 21)},
		{Vector(-2080, 4950, -220), Vector(-2048, 5552, 24)},
		{Vector(-2048, 4950, -220), Vector(-1878, 5558, 24)},
		{Vector(-120, -4343, -220), Vector(0, -2091, -1)},
		{Vector(0, -4342, -220), Vector(275, -2056, 2)},
		{Vector(64, 1975, -220), Vector(416, 2641, 12)},
		{Vector(64, 4160, -220), Vector(416, 5921, 12)},
		{Vector(536, -6144, -220), Vector(937, -6064, -1)},
		{Vector(535, -6480, -220), Vector(937, -6144, 23)},
		{Vector(938, -6480, -220), Vector(1520, -6064, -1)},
		{Vector(927, 488, -220), Vector(1984, 872, 12)},
		{Vector(1340, -1058, -220), Vector(2054, -694, -1)},
		{Vector(1527, 4096, -220), Vector(2095, 4160, 15)},
		{Vector(1526, 3779, -220), Vector(2094, 4096, 23)},
		{Vector(2144, 4160, -220), Vector(2496, 5921, 12)},
		{Vector(2472, -646, -220), Vector(2874, 183, 1)},
		{Vector(3254, -8464, -220), Vector(3656, -7380, 1)},
		{Vector(3664, 1472, -220), Vector(4114, 1856, 15)},
		{Vector(4617, 3778, -220), Vector(5632, 4160, 28)},
	},
}

local strength, outdoors, outdoorTarget, night, whiteout, frost, gust = 0, 0, 0, 0, 0, 0, 0
local tunnel, tunnelTarget, fogLevel = 0, 0, 0
local tunnels = TUNNELS[game.GetMap()] || {}
local nextCheck, nextGust, nextSheet, pending, gustUntil = 0, 0, 0, 0, 0
local windSound, emitter

net.Receive("Christmas.Storm", function()
	Christmas.SetStorm(net.ReadFloat(), net.ReadFloat(), net.ReadUInt(9))
end)

local function OutdoorAmount(eye)
	if !Christmas.Sheltered(eye) then return 1 end
	local open = 0
	for _, offset in ipairs(SKY_OFFSETS) do
		if !Christmas.Sheltered(eye + offset) then
			open = open + 1
		end
	end
	return open / #SKY_OFFSETS
end

local function InTunnel(eye)
	for _, box in ipairs(tunnels) do
		if eye:WithinAABox(box[1], box[2]) then return 1 end
	end
	return 0
end

local function UpdateLevels(eye, now, delta)
	if now >= nextCheck then
		nextCheck = now + OUTDOOR_CHECK
		outdoorTarget = OutdoorAmount(eye)
		tunnelTarget = InTunnel(eye)
	end

	local gusting = now < gustUntil
	outdoors = math.Approach(outdoors, outdoorTarget, delta / OUTDOOR_FADE)
	tunnel = math.Approach(tunnel, tunnelTarget, delta / OUTDOOR_FADE)
	night = math.Approach(night, GetGlobal2Bool("DayNight.Night") && 1 || 0, delta / NIGHT_FADE)
	gust = math.Approach(gust, gusting && 1 || 0, delta / (gusting && GUST_RISE || GUST_FALL))
	whiteout = strength * outdoors
	fogLevel = strength * math.min(outdoors + tunnel, 1)
end

local function StopWind()
	if !windSound then return end

	windSound:Stop()
	windSound = nil
end

local function UpdateWind(ply)
	windSound = windSound || CreateSound(ply, WIND_SOUND)
	if !windSound:IsPlaying() then
		windSound:PlayEx(0, 100)
	end

	windSound:ChangeVolume(strength * Lerp(outdoors, WIND_INDOOR_VOLUME, WIND_VOLUME), 0)
	windSound:ChangePitch(Lerp(outdoors, WIND_INDOOR_PITCH, 100), 0)
end

local function PlayGust(ply, now)
	if now < nextGust then return end

	nextGust = now + Lerp(strength, GUST_CALM, GUST_PEAK) * math.Rand(0.7, 1.3)
	gustUntil = now + GUST_HOLD
	ply:EmitSound(GUST_SOUNDS[math.random(#GUST_SOUNDS)], 75, math.random(90, 110), strength * Lerp(outdoors, WIND_INDOOR_VOLUME, 1))
end

local function PathLife(pos, velocity, maxLife)
	local tr = util.TraceLine({start = pos, endpos = pos + velocity * maxLife, mask = MASK_SOLID_BRUSHONLY})
	return tr.Fraction * maxLife
end

local function EmitWhip(eye, wind, side)
	local pos = eye - wind * math.Rand(150, 450) + side * math.Rand(-300, 300) + Vector(0, 0, math.Rand(-60, 140))
	if Christmas.Sheltered(pos) then return end

	local velocity = wind * math.Rand(WHIP_SPEED * 0.8, WHIP_SPEED * 1.2) + side * math.Rand(-40, 40) + Vector(0, 0, math.Rand(-90, -30))
	local life = PathLife(pos, velocity, WHIP_LIFE)
	if life < 0.1 then return end

	local flake = emitter:Add("particle/snow", pos)
	if !flake then return end

	local size = math.Rand(2, 4.5)
	flake:SetDieTime(life)
	flake:SetVelocity(velocity)
	flake:SetStartAlpha(255)
	flake:SetEndAlpha(255)
	flake:SetStartSize(size)
	flake:SetEndSize(size)
	flake:SetStartLength(size * 4)
	flake:SetEndLength(size * 4)
end

local function EmitSheetPuff(pos, wind, colour, alpha)
	if Christmas.Sheltered(pos) then return end

	local velocity = wind * math.Rand(SHEET_SPEED * 0.8, SHEET_SPEED * 1.2) + Vector(0, 0, math.Rand(-20, 30))
	local life = PathLife(pos, velocity, SHEET_LIFE)
	if life < 0.5 then return end

	local puff = emitter:Add(string.format("particle/smokesprites_%04d", math.random(1, 16)), pos)
	if !puff then return end

	local size = math.Rand(140, 260)
	puff:SetDieTime(life)
	puff:SetVelocity(velocity)
	puff:SetStartAlpha(0)
	puff:SetEndAlpha(alpha * 2)
	puff:SetStartSize(size)
	puff:SetEndSize(size * 1.6)
	puff:SetColor(colour.x, colour.y, colour.z)
	puff:SetRoll(math.Rand(0, 360))
	puff:SetRollDelta(math.Rand(-1, 1))
	puff:SetNextThink(CurTime() + life / 2)
	puff:SetThinkFunction(function(particle)
		particle:SetStartAlpha(alpha * 2)
		particle:SetEndAlpha(0)
	end)
end

local function EmitSheet(eye, wind, side)
	local centre = eye - wind * math.Rand(SHEET_DISTANCE * 0.6, SHEET_DISTANCE) + side * math.Rand(-SHEET_WIDTH, SHEET_WIDTH)
	local ground = util.TraceLine({start = centre, endpos = centre - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY})
	if ground.StartSolid || !ground.Hit then return end

	local colour = LerpVector(night, SHEET_DAY, SHEET_NIGHT)
	for i = 1, SHEET_PUFFS do
		EmitSheetPuff(ground.HitPos + side * math.Rand(-SHEET_SPREAD, SHEET_SPREAD) + Vector(0, 0, math.Rand(30, 140)), wind, colour, SHEET_ALPHA * strength)
	end
end

local function EmitStormSnow(eye, now)
	local wind = Christmas.StormWind()
	local side = Vector(-wind.y, wind.x, 0)
	emitter = emitter || ParticleEmitter(eye)
	emitter:SetPos(eye)

	pending = pending + FrameTime() * WHIP_RATE * whiteout
	local count = math.floor(pending)
	pending = pending - count
	for i = 1, math.min(count, WHIP_MAX_PER_FRAME) do
		EmitWhip(eye, wind, side)
	end

	if now < nextSheet || outdoors < 0.3 then return end

	nextSheet = now + Lerp(strength, SHEET_CALM, SHEET_PEAK) * math.Rand(0.7, 1.3)
	EmitSheet(eye, wind, side)
end

hook.Add("Think", "Christmas.Storm", function()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local now, delta = RealTime(), FrameTime()
	strength = Christmas.StormImmune(ply) && 0 || Christmas.StormStrength()
	if strength > 0 then
		UpdateLevels(ply:EyePos(), now, delta)
	else
		whiteout = 0
		fogLevel = 0
	end
	frost = math.Approach(frost, whiteout, delta / (whiteout > frost && FROST_GROW || FROST_MELT))

	if strength <= 0 then
		StopWind()
		return
	end

	UpdateWind(ply)
	PlayGust(ply, now)
	EmitStormSnow(ply:EyePos(), now)
end)

hook.Add("SetupWorldFog", "Christmas.Storm", function()
	if fogLevel <= 0 then return end

	local colour = LerpVector(night, FOG_DAY, FOG_NIGHT)
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(FOG_START)
	render.FogEnd(Lerp(fogLevel, FOG_CALM_END, Lerp(gust, FOG_END, FOG_GUST_END)))
	render.FogMaxDensity(FOG_DENSITY * fogLevel)
	render.FogColor(colour.x, colour.y, colour.z)
	return true
end)

hook.Add("PostDrawSkyBox", "Christmas.Storm", function()
	if fogLevel <= 0 then return end

	local colour = LerpVector(night, FOG_DAY, FOG_NIGHT)
	render.OverrideDepthEnable(true, false)
	cam.Start2D()
	surface.SetDrawColor(colour.x, colour.y, colour.z, 255 * FOG_DENSITY * fogLevel)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	cam.End2D()
	render.OverrideDepthEnable(false, false)
end)

local function DrawFrost()
	local w, h = ScrW(), ScrH()
	local side, top = w * FROST_SIZE * frost, h * FROST_SIZE * frost

	surface.SetDrawColor(FROST_COLOR.r, FROST_COLOR.g, FROST_COLOR.b, FROST_ALPHA * frost)
	surface.SetMaterial(FROST_LEFT)
	surface.DrawTexturedRect(0, 0, side, h)
	surface.SetMaterial(FROST_RIGHT)
	surface.DrawTexturedRect(w - side, 0, side, h)
	surface.SetMaterial(FROST_TOP)
	surface.DrawTexturedRect(0, 0, w, top)
	surface.SetMaterial(FROST_BOTTOM)
	surface.DrawTexturedRect(0, h - top, w, top)
end

hook.Add("RenderScreenspaceEffects", "Christmas.Storm", function()
	if whiteout > 0 then
		colourModify["$pp_colour_colour"] = 1 - COLD_COLOUR * whiteout
		colourModify["$pp_colour_contrast"] = 1 - COLD_CONTRAST * whiteout
		colourModify["$pp_colour_brightness"] = COLD_BRIGHTNESS * whiteout * (1 - night)
		colourModify["$pp_colour_addb"] = COLD_BLUE * whiteout
		DrawColorModify(colourModify)
	end

	if frost <= 0 then return end

	cam.Start2D()
	DrawFrost()
	cam.End2D()
end)

