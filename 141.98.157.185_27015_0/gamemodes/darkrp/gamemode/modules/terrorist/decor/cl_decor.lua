-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/decor/cl_decor.lua
local base = Terrorist.Decor[game.GetMap()]
if !base then return end

local LIGHT_INDEX = 22000
local GAMMA = 1 / 2.2
local IN_BASE_CHECK_INTERVAL = 0.5

local BULB_MODEL = "models/maxofs2d/light_tubular.mdl"
local BULB_ANGLE = Angle(180, 0, 0)
local BULB_TOP = Vector(0, 0, 8.9)
local BULB_LIGHT_DROP = Vector(0, 0, 12)
local BULB_COLOR = Color(255, 214, 160)
local BULB_GLOW = 26

local LAMP_COLOR = Color(255, 200, 140)
local LAMP_GLOW = 20

local FLICKER_ON = {6, 20}
local FLICKER_BURST = {0.4, 1.5}
local FLICKER_DEAD = {4, 9}
local FLICKER_DEAD_CHANCE = 0.3

local SCREEN_ANGLE = Angle(0, 90, 90)
local LAPTOP_MODEL = "models/craphead_scripts/ch_bitminers_2/dannio/laptop.mdl"
local LAPTOP_OPEN_SEQUENCE = "open"
local LAPTOP_TINT = Color(90, 255, 150)
local BOARD_MODEL = "models/props_lab/corkboard001.mdl"
local BOARD_CORNER = Vector(1.75, -58, 35)
local BOARD_SIZE = {116, 58}

local SCREEN_MODEL = "models/props/cs_office/tv_plasma.mdl"
local SCREEN_ANGLE_WALL = Angle(0, 180, 0)
local SCREEN_CORNER = Vector(6.9, -28, 36)
local FEED_HEIGHT = 311 / 1024
local FEED_STEP = 320 / 1024
local FEED_TINT = Color(200, 225, 205)
local RECORDING_COLOR = Color(230, 30, 30)

local CLOCK_MODEL = "models/props/de_nuke/clock.mdl"
local CLOCK_FACE = Vector(2.1, 0, 0)
local CLOCK_RADIUS = 284
local CLOCK_DIAL = Color(228, 224, 212)
local CLOCK_HAND = Color(25, 25, 25)
local CLOCK_SECOND = Color(190, 30, 30)

local FAN_MODEL = "models/props/de_inferno/ceiling_fan_blade.mdl"
local FAN_SPEED = 140

local PIN_COLOR = Color(200, 30, 30)
local PINS = {{0.06, 0.06}, {0.94, 0.06}, {0.06, 0.94}, {0.94, 0.94}}

local CORD_WIDTH = 0.6
local CABLE_WIDTH = 0.8
local CORD_COLOR = Color(35, 35, 35)

local cityMap = Material("cg/terrorist_base/city_map")
local targetBoard = Material("cg/terrorist_base/target_board")
local cctvFeeds = Material("cg/terrorist_base/cctv_feeds")
local cordMaterial = Material("cable/cable2")
local glowMaterial = CreateMaterial("terrorist_decor_glow", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow03",
	["$additive"] = "1",
	["$vertexcolor"] = "1",
	["$vertexalpha"] = "1",
})

local props = {}
local fanBlades
local playerInBase = false
local flicker = {mode = "on", untilTime = 0, lit = true}

local dial = {}
for i = 0, 31 do
	local radians = math.rad(i / 32 * 360)
	dial[#dial + 1] = {x = math.sin(radians) * CLOCK_RADIUS, y = -math.cos(radians) * CLOCK_RADIUS}
end

local function InBase(pos)
	return pos:WithinAABox(base.mins, base.maxs)
end

local function SetDynamicLight(index, pos, color, brightness, size)
	local light = DynamicLight(LIGHT_INDEX + index)
	if !light then return end

	light.pos = pos
	light.r = color.r
	light.g = color.g
	light.b = color.b
	light.brightness = brightness
	light.Decay = 1000
	light.Size = size
	light.DieTime = CurTime() + 0.1
end

local function LitColor(pos, normal)
	local light = render.ComputeLighting(pos, normal) + render.ComputeDynamicLighting(pos, normal)
	return math.min(light.x, 1) ^ GAMMA * 255, math.min(light.y, 1) ^ GAMMA * 255, math.min(light.z, 1) ^ GAMMA * 255
end

local function CreateProp(model, pos, ang, scale)
	if !file.Exists(model, "GAME") then return end

	local prop = ClientsideModel(model)
	prop:SetPos(pos)
	prop:SetAngles(ang)
	prop:SetModelScale(scale || 1)
	props[#props + 1] = prop
	return prop
end

local function OpenLaptop(prop)
	if !IsValid(prop) then return end

	prop:SetSequence(prop:LookupSequence(LAPTOP_OPEN_SEQUENCE))
	prop:SetCycle(1)
end

local function RemoveProps()
	for _, prop in ipairs(props) do
		if IsValid(prop) then
			prop:Remove()
		end
	end
	props = {}
end

local function SpawnProps()
	for _, data in ipairs(base.props) do
		CreateProp(data[1], data[2], data[3], data[4])
	end
	for _, pos in ipairs(base.bulbs) do
		CreateProp(BULB_MODEL, pos, BULB_ANGLE)
	end
	for _, laptop in ipairs(base.laptops) do
		OpenLaptop(CreateProp(LAPTOP_MODEL, laptop[1], laptop[2]))
	end
	for _, pos in ipairs(base.screens) do
		CreateProp(SCREEN_MODEL, pos, SCREEN_ANGLE_WALL)
	end
	CreateProp(BOARD_MODEL, base.board[1], base.board[2], base.board[3])
	CreateProp(CLOCK_MODEL, base.clock, SCREEN_ANGLE_WALL)
	fanBlades = CreateProp(FAN_MODEL, base.fanBlades, angle_zero)
end

local function RespawnProps()
	RemoveProps()
	SpawnProps()
end

local function EmitSpark()
	local effect = EffectData()
	effect:SetOrigin(base.spark)
	effect:SetMagnitude(1)
	effect:SetScale(1)
	effect:SetRadius(2)
	util.Effect("Sparks", effect)
end

local function UpdateFlicker(now)
	local burstStarted = false
	if now >= flicker.untilTime then
		if flicker.mode == "on" then
			flicker.mode = "burst"
			flicker.untilTime = now + math.Rand(FLICKER_BURST[1], FLICKER_BURST[2])
			burstStarted = true
		elseif flicker.mode == "burst" && math.random() < FLICKER_DEAD_CHANCE then
			flicker.mode = "off"
			flicker.untilTime = now + math.Rand(FLICKER_DEAD[1], FLICKER_DEAD[2])
		else
			flicker.mode = "on"
			flicker.untilTime = now + math.Rand(FLICKER_ON[1], FLICKER_ON[2])
		end
	end

	if flicker.mode == "burst" then
		flicker.lit = math.sin(now * 55) > -0.2
	else
		flicker.lit = flicker.mode == "on"
	end

	return burstStarted
end

local function BulbLit(index)
	return index != base.flicker || flicker.lit
end

local function UpdateLights()
	for i, pos in ipairs(base.bulbs) do
		if BulbLit(i) then
			SetDynamicLight(i, pos - BULB_LIGHT_DROP, BULB_COLOR, 1.2, 380)
		end
	end

	for i, lamp in ipairs(base.lamps) do
		SetDynamicLight(#base.bulbs + i, lamp[1], LAMP_COLOR, lamp[2], lamp[3])
	end
end

local function SpinFan(now)
	if IsValid(fanBlades) then
		fanBlades:SetAngles(Angle(0, now * FAN_SPEED % 360, 0))
	end
end

local function ThinkInBase()
	local now = RealTime()
	if UpdateFlicker(now) then
		EmitSpark()
	end
	UpdateLights()
	SpinFan(now)
end

local function DrawCityMap()
	if cityMap:IsError() then return end

	local corner, size = base.cityMap[1], base.cityMap[2]
	cam.Start3D2D(corner, angle_zero, 0.1)
		surface.SetMaterial(cityMap)
		surface.SetDrawColor(LitColor(corner + Vector(size / 2, -size / 2, 0), vector_up))
		surface.DrawTexturedRect(0, 0, size * 10, size * 10)
	cam.End3D2D()
end

local function DrawPoster()
	if cityMap:IsError() then return end

	local corner, ang, size = base.poster[1], base.poster[2], base.poster[3]
	local r, g, b = LitColor(corner + (ang:Forward() + ang:Right()) * size / 2, ang:Up())
	cam.Start3D2D(corner, ang, 0.1)
		surface.SetMaterial(cityMap)
		surface.SetDrawColor(r, g, b)
		surface.DrawTexturedRect(0, 0, size * 10, size * 10)
		draw.NoTexture()
		surface.SetDrawColor(PIN_COLOR.r * r / 255, PIN_COLOR.g * g / 255, PIN_COLOR.b * b / 255)
		for _, pin in ipairs(PINS) do
			surface.DrawRect(pin[1] * size * 10 - 8, pin[2] * size * 10 - 8, 16, 16)
		end
	cam.End3D2D()
end

local function DrawBoard()
	if targetBoard:IsError() then return end

	local pos, ang = LocalToWorld(BOARD_CORNER, SCREEN_ANGLE, base.board[1], base.board[2])
	local center = LocalToWorld(BOARD_CORNER + Vector(0, BOARD_SIZE[1] / 2, -BOARD_SIZE[2] / 2), angle_zero, base.board[1], base.board[2])
	cam.Start3D2D(pos, ang, 0.1)
		surface.SetMaterial(targetBoard)
		surface.SetDrawColor(LitColor(center, ang:Up()))
		surface.DrawTexturedRect(0, 0, BOARD_SIZE[1] * 10, BOARD_SIZE[2] * 10)
	cam.End3D2D()
end

local function DrawLaptops()
	if cityMap:IsError() then return end

	for _, laptop in ipairs(base.laptops) do
		local ang = Angle(laptop[2])
		local pos = laptop[1] + ang:Up() * 11.75 + ang:Forward() * -2.02 + ang:Right() * 8.85
		ang:RotateAroundAxis(ang:Forward(), 90)
		ang:RotateAroundAxis(ang:Right(), -90)
		ang:RotateAroundAxis(ang:Forward(), -8.7)

		cam.Start3D2D(pos, ang, 0.0075)
			surface.SetMaterial(cityMap)
			surface.SetDrawColor(LAPTOP_TINT)
			surface.DrawTexturedRectUV(0, 0, 2360, 1290, 0, 0.05, 1, 0.6)
		cam.End3D2D()
	end
end

local function DrawScreens(now)
	if cctvFeeds:IsError() then return end

	for i, screen in ipairs(base.screens) do
		local pos, ang = LocalToWorld(SCREEN_CORNER, SCREEN_ANGLE, screen, SCREEN_ANGLE_WALL)
		local feedTop = (i - 1) * FEED_STEP
		cam.Start3D2D(pos, ang, 0.1)
			surface.SetMaterial(cctvFeeds)
			surface.SetDrawColor(FEED_TINT)
			surface.DrawTexturedRectUV(0, 0, 560, 340, 0, feedTop, 1, feedTop + FEED_HEIGHT)
			draw.NoTexture()
			surface.SetDrawColor(0, 0, 0, 70)
			surface.DrawRect(0, (now * 30 + i * 90) % 318, 560, 22)
			if (now + i * 0.3) % 1.2 < 0.6 then
				surface.SetDrawColor(RECORDING_COLOR)
				surface.DrawRect(525, 14, 18, 18)
			end
		cam.End3D2D()
	end
end

local function DrawHand(degrees, length, width, tail)
	local radians = math.rad(degrees)
	local dirX, dirY = math.sin(radians), -math.cos(radians)
	local sideX, sideY = math.cos(radians) * width / 2, math.sin(radians) * width / 2
	surface.DrawPoly({
		{x = -sideX - dirX * tail, y = -sideY - dirY * tail},
		{x = -sideX + dirX * length, y = -sideY + dirY * length},
		{x = sideX + dirX * length, y = sideY + dirY * length},
		{x = sideX - dirX * tail, y = sideY - dirY * tail},
	})
end

local function DrawClock()
	local pos, ang = LocalToWorld(CLOCK_FACE, SCREEN_ANGLE, base.clock, SCREEN_ANGLE_WALL)
	local r, g, b = LitColor(pos, ang:Up())
	local time = os.date("*t")
	cam.Start3D2D(pos, ang, 0.05)
		draw.NoTexture()
		surface.SetDrawColor(CLOCK_DIAL.r * r / 255, CLOCK_DIAL.g * g / 255, CLOCK_DIAL.b * b / 255)
		surface.DrawPoly(dial)
		surface.SetDrawColor(CLOCK_HAND.r, CLOCK_HAND.g, CLOCK_HAND.b)
		for i = 0, 11 do
			DrawHand(i * 30, CLOCK_RADIUS - 10, i % 3 == 0 && 14 || 7, -(CLOCK_RADIUS - 48))
		end
		DrawHand((time.hour % 12 + time.min / 60) * 30, 150, 16, 20)
		DrawHand((time.min + time.sec / 60) * 6, 230, 10, 24)
		surface.SetDrawColor(CLOCK_SECOND.r * r / 255, CLOCK_SECOND.g * g / 255, CLOCK_SECOND.b * b / 255)
		DrawHand(time.sec * 6, 250, 4, 40)
	cam.End3D2D()
end

local function DrawCords()
	render.SetMaterial(cordMaterial)
	for _, pos in ipairs(base.bulbs) do
		render.DrawBeam(Vector(pos.x, pos.y, base.ceiling), pos + BULB_TOP, CORD_WIDTH, 0, 1, CORD_COLOR)
	end
	for _, pos in ipairs(base.cords) do
		render.DrawBeam(Vector(pos.x, pos.y, base.ceiling), pos, CORD_WIDTH, 0, 1, CORD_COLOR)
	end
	for _, cable in ipairs(base.cables) do
		render.DrawBeam(cable[1], cable[2], CABLE_WIDTH, 0, 1, CORD_COLOR)
	end
end

local function DrawGlows()
	render.SetMaterial(glowMaterial)
	for i, pos in ipairs(base.bulbs) do
		if BulbLit(i) then
			render.DrawSprite(pos, BULB_GLOW, BULB_GLOW, BULB_COLOR)
		end
	end
	for _, lamp in ipairs(base.lamps) do
		render.DrawSprite(lamp[1], LAMP_GLOW, LAMP_GLOW, LAMP_COLOR)
	end
end

local function DrawInBase(depth, skybox)
	if skybox || depth then return end

	local now = RealTime()
	DrawCityMap()
	DrawPoster()
	DrawBoard()
	DrawLaptops()
	DrawScreens(now)
	DrawClock()
	DrawCords()
	DrawGlows()
end

local function EnterBase()
	hook.Add("Think", "Terrorist.UpdateDecor", ThinkInBase)
	hook.Add("PostDrawTranslucentRenderables", "Terrorist.DrawDecor", DrawInBase)
end

local function LeaveBase()
	hook.Remove("Think", "Terrorist.UpdateDecor")
	hook.Remove("PostDrawTranslucentRenderables", "Terrorist.DrawDecor")
end

local function UpdatePlayerInBase()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local inBase = InBase(ply:EyePos())
	if inBase == playerInBase then return end

	playerInBase = inBase
	if playerInBase then
		EnterBase()
	else
		LeaveBase()
	end
end

hook.Add("InitPostEntity", "Terrorist.SpawnDecorProps", SpawnProps)

hook.Add("PostCleanupMap", "Terrorist.RespawnDecorProps", RespawnProps)

timer.Create("Terrorist.CheckDecorInBase", IN_BASE_CHECK_INTERVAL, 0, UpdatePlayerInBase)

