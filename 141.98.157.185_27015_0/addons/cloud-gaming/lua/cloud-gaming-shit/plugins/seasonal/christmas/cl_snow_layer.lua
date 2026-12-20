-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_snow_layer.lua
local LAYER = {
	[Cloud.MapName] = {
		{"c0_0_0", Vector(-6272, -11568, -208), Vector(-4556, -11196, -208), Vector(-2165, -7460, 168)},
		{"c0_0_1", Vector(-6272, -7472, -251), Vector(-6268, -7468, -252), Vector(-2168, -4036, 236)},
		{"c0_0_2", Vector(-6272, -3376, -284), Vector(-5020, -3324, -285), Vector(-2168, 728, 256)},
		{"c0_0_3", Vector(-6272, 720, -261), Vector(-5628, 728, -262), Vector(-2168, 4188, 272)},
		{"c0_1_0", Vector(-2176, -11568, -204), Vector(-2168, -10620, -205), Vector(1928, -7464, 191)},
		{"c0_1_1", Vector(-2176, -7472, -204), Vector(-2168, -7464, -205), Vector(1928, -4132, 200)},
		{"c0_1_2", Vector(-2176, -3376, -204), Vector(-2168, -3324, -205), Vector(1928, 728, 388)},
		{"c0_1_3", Vector(-2176, 720, -220), Vector(-2168, 728, -221), Vector(1928, 4396, 256)},
		{"c0_1_4", Vector(-2176, 4816, -204), Vector(-284, 5172, -205), Vector(1928, 8396, 324)},
		{"c0_2_0", Vector(1920, -11568, -1255), Vector(1928, -11100, -1096), Vector(6028, -7460, 172)},
		{"c0_2_1", Vector(1920, -7472, -345), Vector(1925, -7468, -346), Vector(6024, -3368, 368)},
		{"c0_2_2", Vector(1920, -3376, -333), Vector(1928, -3372, -334), Vector(6024, 732, 76)},
		{"c0_2_3", Vector(1920, 720, -242), Vector(1928, 724, -222), Vector(6024, 4556, 232)},
		{"c0_2_4", Vector(1920, 4816, -204), Vector(1928, 5172, -205), Vector(3484, 8396, 324)},
		{"c0_3_0", Vector(6016, -11568, -333), Vector(6020, -10876, -334), Vector(8187, -7460, 290)},
		{"c0_3_1", Vector(6016, -7472, -333), Vector(6024, -7464, -334), Vector(10120, -3364, 278)},
		{"c0_3_2", Vector(6016, -3376, -333), Vector(6024, -3371, -334), Vector(10120, 728, 282)},
		{"c0_3_3", Vector(6016, 720, -222), Vector(6024, 728, -215), Vector(6332, 2428, -161)},
		{"c0_4_0", Vector(10112, -11568, -333), Vector(11332, -10428, -334), Vector(14060, -7460, 36)},
		{"c0_4_1", Vector(10112, -7472, -333), Vector(10120, -7464, -334), Vector(13691, -3368, 36)},
		{"c0_4_2", Vector(10112, -3376, -333), Vector(10120, -3368, -334), Vector(13692, -2180, 36)},
		{"c1_0_0", Vector(-8496, -8320, 5386), Vector(-8492, -8316, 5385), Vector(-4392, -4216, 5858)},
		{"c1_0_1", Vector(-8496, -4224, 5386), Vector(-8492, -4216, 5385), Vector(-4392, -516, 5858)},
		{"c1_1_0", Vector(-4400, -8320, 5386), Vector(-4392, -8316, 5385), Vector(-296, -4216, 5858)},
		{"c1_1_1", Vector(-4400, -4224, 5386), Vector(-4392, -4216, 5385), Vector(-296, -516, 5858)},
		{"c1_2_0", Vector(-304, -8320, 5386), Vector(-296, -8316, 5385), Vector(1228, -4216, 5395)},
		{"c1_2_1", Vector(-304, -4224, 5386), Vector(-296, -4216, 5385), Vector(1228, -516, 5395)},
		{"c3_0_0", Vector(-8192, -8192, 12192), Vector(-8188, -8188, 12191), Vector(-4088, -4088, 12200)},
		{"c3_0_1", Vector(-8192, -4096, 12192), Vector(-8188, -4088, 12191), Vector(-4088, 8, 12200)},
		{"c3_0_2", Vector(-8192, 0, 12192), Vector(-8188, 8, 12191), Vector(-4088, 4104, 12200)},
		{"c3_0_3", Vector(-8192, 4096, 12192), Vector(-8188, 4104, 12191), Vector(-4088, 8188, 12200)},
		{"c3_1_0", Vector(-4096, -8192, 12192), Vector(-4088, -8188, 12191), Vector(8, -4088, 12200)},
		{"c3_1_1", Vector(-4096, -4096, 12192), Vector(-4088, -4088, 12200), Vector(8, 8, 12200)},
		{"c3_1_2", Vector(-4096, 0, 12192), Vector(-4088, 8, 12200), Vector(8, 4104, 12200)},
		{"c3_1_3", Vector(-4096, 4096, 12192), Vector(-4088, 4104, 12191), Vector(8, 8188, 12200)},
		{"c3_2_0", Vector(0, -8192, 12192), Vector(8, -8188, 12191), Vector(4104, -4088, 12200)},
		{"c3_2_1", Vector(0, -4096, 12192), Vector(8, -4088, 12200), Vector(4104, 8, 12200)},
		{"c3_2_2", Vector(0, 0, 12192), Vector(8, 8, 12200), Vector(4104, 4104, 12200)},
		{"c3_2_3", Vector(0, 4096, 12192), Vector(8, 4104, 12191), Vector(4104, 8188, 12200)},
		{"c3_3_0", Vector(4096, -8192, 12192), Vector(4104, -8188, 12191), Vector(8188, -4088, 12200)},
		{"c3_3_1", Vector(4096, -4096, 12192), Vector(4104, -4088, 12191), Vector(8188, 8, 12200)},
		{"c3_3_2", Vector(4096, 0, 12192), Vector(4104, 8, 12191), Vector(8188, 4104, 12200)},
		{"c3_3_3", Vector(4096, 4096, 12192), Vector(4104, 4104, 12191), Vector(8188, 8188, 12200)},
	},
}

local OPEN_AIR = {
	[Cloud.MapName] = {
		["cs_assault/pavement001a_1007_-926_-136"] = true,
		["cs_assault/pavement001a_2656_3245_-136"] = true,
		["cs_assault/pavement001a_2706_-1563_-136"] = true,
		["cs_assault/pavement001a_1152_7040_32"] = true,
		["concrete/concretefloor028c_-2831_-1408_-125"] = true,
		["concrete/concretewall001a"] = true,
		["cs_havana/ceiling01"] = true,
		["concrete/concretefloor038a"] = true,
		["cloudsquare/court_paving"] = true,
		["cloudsquare/court_granite"] = true,
		["wood/woodfloor005a"] = true,
		["ajacks/ajacks_road7"] = true,
		["concrete/concretefloor011a"] = true,
		["concrete/parking"] = true,
		["cs_italy/pwood1"] = true,
		["agency/concrete/concretewall01_276_-6314_-89"] = true,
		["cs_assault/pavement001a_-2053_703_120"] = true,
		["plaster/plaster_ceiling_01"] = true,
		["unioncity3/floors/dirtyfloor4"] = true,
		["unioncity3/floors/parkingfloor"] = true,
	},
}

local SNOW_BRIGHTNESS = 4
local DARKEST_STYLE = string.byte("a")
local NORMAL_STYLE = string.byte("m")
local NIGHT_STYLE = 101
local DAY_STYLE = 105
local BELOW = 2048
local ABOVE = 4500
local CONE_SIN = math.sin(math.rad(80))
local CONE_COS = math.cos(math.rad(80))
local SKY_DISTANCE = 0.95
local SKY_SIZE = 12
local SKY_BIT = 1
local SNOW_BIT = 2
local PRINT_MATERIAL = Material("cg/christmas/footprint")
local DETAIL_PRIMER = CreateMaterial("christmas_snow_detail_primer", "VertexLitGeneric", {})
local PRINT_MAX = 300
local PRINT_LIFE = 90
local PRINT_STORM_LIFE = 20
local PRINT_FADE = 10
local PRINT_RANGE = 1500 * 1500
local PRINT_WIDTH = 7
local PRINT_LENGTH = 14
local PRINT_SPACING = 4
local PRINT_HEIGHT = 8.5
local PRINT_ALPHA = 170

local rows = LAYER[game.GetMap()] || {}
local openAir = OPEN_AIR[game.GetMap()] || {}
local chunks = {}
local prints = {}
local nextPrint = 1
local printColor = Color(0, 0, 0, PRINT_ALPHA)
local serverStyleReceived = false

local function ModelPath(name)
	return "models/cg/snowlayer/" .. name .. ".mdl"
end

for _, row in ipairs(rows) do
	util.PrecacheModel(ModelPath(row[1]))
end

local function SetLight(style)
	local brightness = SNOW_BRIGHTNESS * (style - DARKEST_STYLE) / (NORMAL_STYLE - DARKEST_STYLE)
	local tint = Vector(brightness, brightness, brightness)
	for _, row in ipairs(rows) do
		Material("cg/snowlayer/" .. row[1]):SetVector("$color2", tint)
	end
end

local function RemoveChunks()
	for _, chunk in ipairs(chunks) do
		if IsValid(chunk.ent) then
			chunk.ent:Remove()
		end
	end
	chunks = {}
end

local function SpawnChunk(row)
	local ent = ClientsideModel(ModelPath(row[1]))
	if !IsValid(ent) then return end

	ent:SetPos(row[2])
	ent:SetNoDraw(true)
	chunks[#chunks + 1] = {
		ent = ent,
		center = (row[3] + row[4]) * 0.5,
		radius = row[3]:Distance(row[4]) * 0.5,
		low = row[3].z - BELOW,
		high = row[4].z + ABOVE,
	}
end

local function SetupLayer()
	RemoveChunks()
	for _, row in ipairs(rows) do
		if file.Exists(ModelPath(row[1]), "GAME") then
			SpawnChunk(row)
		end
	end
end

local function Visible(chunk, eye, dir)
	return eye.z > chunk.low && eye.z < chunk.high && IsValid(chunk.ent) && util.IsSphereIntersectingCone(chunk.center, chunk.radius, eye, dir, CONE_SIN, CONE_COS)
end

local function MaskSky(eye, dir)
	local far = render.GetViewSetup().zfar * SKY_DISTANCE
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(SKY_BIT)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideAlphaWriteEnable(true, false)
	render.SetColorMaterial()
	render.DrawQuadEasy(eye + dir * far, -dir, far * SKY_SIZE, far * SKY_SIZE, color_white, 0)
	render.OverrideAlphaWriteEnable(false, false)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilTestMask(SKY_BIT)
	render.SetStencilWriteMask(SNOW_BIT)
	render.SetStencilReferenceValue(SKY_BIT + SNOW_BIT)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
end

local function PrimeDetailBlend(eye, dir)
	render.SetStencilCompareFunction(STENCIL_NEVER)
	render.SetMaterial(DETAIL_PRIMER)
	render.DrawQuadEasy(eye + dir * 16, -dir, 1, 1, color_white, 0)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
end

local function PrintCorners(center, normal, yaw, mirror)
	local forward = Angle(0, yaw, 0):Forward()
	forward = forward - normal * forward:Dot(normal)
	forward:Normalize()

	local left = normal:Cross(forward) * (PRINT_WIDTH / 2 * mirror)
	forward = forward * (PRINT_LENGTH / 2)
	return {center + forward + left, center + forward - left, center - forward - left, center - forward + left}
end

function Christmas.SnowLayerFloor(texture)
	return openAir[Christmas.MaterialKey(texture)] == true
end

function Christmas.SnowPrint(pos, normal, yaw, foot)
	local side = Angle(0, yaw, 0):Right() * (foot == 0 && -PRINT_SPACING || PRINT_SPACING)
	local center = pos + side - normal * side:Dot(normal) + Vector(0, 0, PRINT_HEIGHT)
	prints[nextPrint] = {
		corners = PrintCorners(center, normal, yaw, foot == 0 && 1 || -1),
		center = center,
		die = CurTime() + Lerp(Christmas.StormStrength(), PRINT_LIFE, PRINT_STORM_LIFE),
	}
	nextPrint = nextPrint % PRINT_MAX + 1
end

local function DrawPrints(eye)
	if PRINT_MATERIAL:IsError() then return end

	local now = CurTime()
	render.SetStencilTestMask(SNOW_BIT)
	render.SetStencilReferenceValue(SNOW_BIT)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetMaterial(PRINT_MATERIAL)
	render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	for _, footprint in ipairs(prints) do
		local left = footprint.die - now
		if left > 0 && footprint.center:DistToSqr(eye) < PRINT_RANGE then
			local corners = footprint.corners
			printColor.a = PRINT_ALPHA * math.min(1, left / PRINT_FADE)
			render.DrawQuad(corners[1], corners[2], corners[3], corners[4], printColor)
		end
	end
	render.OverrideBlend(false)
end

local function ResetStencil()
	render.SetStencilEnable(false)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilReferenceValue(0)
end

hook.Add("InitPostEntity", "Christmas.SnowLayer", function()
	if !serverStyleReceived then
		SetLight(GetGlobal2Bool("DayNight.Night") && NIGHT_STYLE || DAY_STYLE)
	end
	SetupLayer()
end)

hook.Add("PostCleanupMap", "Christmas.SnowLayer", SetupLayer)

hook.Add("PreDrawOpaqueRenderables", "Christmas.SnowLayer", function(depth, _, skybox3d)
	if depth || skybox3d || !chunks[1] then return end

	local eye, dir = EyePos(), EyeVector()
	render.OverrideDepthEnable(true, false)
	MaskSky(eye, dir)
	PrimeDetailBlend(eye, dir)
	render.SuppressEngineLighting(true)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	for _, chunk in ipairs(chunks) do
		if Visible(chunk, eye, dir) then
			chunk.ent:DrawModel()
		end
	end
	render.SuppressEngineLighting(false)
	DrawPrints(eye)
	ResetStencil()
	render.OverrideDepthEnable(false, false)
end)

net.Receive("Christmas.SnowLight", function()
	serverStyleReceived = true
	SetLight(net.ReadUInt(8))
end)

