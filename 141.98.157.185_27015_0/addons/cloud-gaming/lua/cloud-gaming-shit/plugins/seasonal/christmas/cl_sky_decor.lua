-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_sky_decor.lua
local RADIUS = 150
local MOON = Vector(0, -0.797, 0.604):GetNormalized()

local SLEIGH_EVERY = Cloud.TestMode && {20, 40} || {120, 240}
local SLEIGH_TIME = 18
local SLEIGH_SWEEP = 60
local SLEIGH_SIZE = {16, 8}
local SLEIGH_MOON_CHANCE = 0.4
local SLEIGH_MOON_OFFSET = 0.8
local SLEIGH_ELEVATION = {22, 50}
local SLEIGH_CLIMB = 4
local SLEIGH_GALLOP = 14

local FRAMES = {1, 2, 3, 4, 5, 6, 7, 8}

local function Materials(prefix, count)
	local list = {}
	for i = 1, count do
		list[i] = Material(prefix .. i)
	end
	return list
end

local sleighMaterials = Materials("cg/christmas/santa_sleigh", 8)
local ready = !sleighMaterials[1]:IsError()

local drawColor = Color(255, 255, 255, 255)
local sleigh
local nextSleigh = RealTime() + math.Rand(SLEIGH_EVERY[1], SLEIGH_EVERY[2])

local function Units(degrees)
	return 2 * RADIUS * math.tan(math.rad(degrees / 2))
end

local function Tangent(dir, vec)
	local tangent = vec - dir * dir:Dot(vec)
	tangent:Normalize()
	return tangent
end

local function DrawSprite(material, dir, heading, width, height, alpha)
	local right = Tangent(dir, heading)
	local up = Tangent(dir, vector_up)
	up = up - right * right:Dot(up)
	up:Normalize()

	local center = dir * RADIUS
	right = right * (width / 2)
	up = up * (height / 2)

	drawColor.a = alpha
	render.SetMaterial(material)
	render.DrawQuad(center - right + up, center + right + up, center + right - up, center - right - up, drawColor)
end

local function PlanFlight(acrossMoon)
	local elevation, yaw, climb

	if acrossMoon then
		elevation = math.deg(math.asin(MOON.z)) + math.Rand(-SLEIGH_MOON_OFFSET, SLEIGH_MOON_OFFSET)
		yaw = math.deg(math.atan2(MOON.y, MOON.x))
		climb = 0
	else
		elevation = math.Rand(SLEIGH_ELEVATION[1], SLEIGH_ELEVATION[2])
		yaw = math.Rand(0, 360)
		climb = math.Rand(-SLEIGH_CLIMB, SLEIGH_CLIMB)
	end

	return {elevation = elevation, yaw = yaw, climb = climb, side = math.random() < 0.5 && -1 || 1, start = RealTime(), duration = SLEIGH_TIME}
end

local function FlightPoint(flight, frac)
	local elevation = flight.elevation + flight.climb * (frac * 2 - 1)
	local yaw = flight.yaw + flight.side * (frac * 2 - 1) * SLEIGH_SWEEP / math.cos(math.rad(elevation))
	return Angle(-elevation, yaw, 0):Forward(), Angle(0, yaw + 90 * flight.side, 0):Forward()
end

local function Fade(frac)
	return math.Clamp(math.min(frac, 1 - frac) / 0.1, 0, 1) * 255
end

local function DrawSleigh(now)
	local frac = (now - sleigh.start) / sleigh.duration
	if frac >= 1 then
		sleigh = nil
		return
	end

	local dir, heading = FlightPoint(sleigh, frac)
	local frame = FRAMES[(math.floor(now * SLEIGH_GALLOP) % #FRAMES) + 1]
	DrawSprite(sleighMaterials[frame], dir, heading, Units(SLEIGH_SIZE[1]), Units(SLEIGH_SIZE[2]), Fade(frac))
end

hook.Add("DayNight.PostDrawSky", "Christmas.SkyDecor", function()
	if !ready || !GetGlobal2Bool("DayNight.Night") then return end

	local now = RealTime()

	if !sleigh && now >= nextSleigh then
		nextSleigh = now + SLEIGH_TIME + math.Rand(SLEIGH_EVERY[1], SLEIGH_EVERY[2])
		sleigh = PlanFlight(math.random() < SLEIGH_MOON_CHANCE)
	end

	if sleigh then
		DrawSleigh(now)
	end
end)

if Cloud.TestMode then
	local function FlyAcrossMoon()
		sleigh = PlanFlight(true)
	end

	concommand.Add("christmas_sky_test", FlyAcrossMoon)
	net.Receive("Christmas.SkySleigh", FlyAcrossMoon)
end

