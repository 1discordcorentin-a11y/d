-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_windsock.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Ветроуказатель"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props_c17/signpole001.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
	end

	function ENT:SpawnFunction(pl, trace, className)
		if not trace.Hit then return end
		local ent = ents.Create(className)
		if not IsValid(ent) then return end
		ent:SetPos(trace.HitPos + trace.HitNormal)
		ent:Spawn()
		ent:Activate()
		return ent
	end

	return
end

local cloth = CreateMaterial("nxrp_windsock_fabric", "UnlitGeneric", {
	["$basetexture"] = "models/debug/debugwhite",
	["$vertexcolor"] = "1",
	["$nocull"] = "1"
})
local frameMaterial = Material("cable/cable2")
local orange = Color(235, 85, 25)
local white = Color(235, 230, 215)
local frameColor = Color(160, 165, 170)
local segments, sides = 20, 16
local up = Vector(0, 0, 1)
local clothColors = {}

for stripe, color in ipairs({orange, white}) do
	clothColors[stripe] = {}
	for edge = 1, sides do clothColors[stripe][edge] = Color(color.r, color.g, color.b) end
end

function ENT:Initialize()
	-- The cloth follows world wind even when the stand is tilted with the physgun.
	self:SetRenderBounds(Vector(-96, -96, -96), Vector(96, 96, 208))
end

function ENT:Draw()
	self:DrawModel()
	local origin = self:LocalToWorld(Vector(0, 0, 104))
	if EyePos():DistToSqr(origin) > 6000 * 6000 then return end

	local time = CurTime()
	local parameters = weather.GetParameters(time)
	local strength = math.Clamp(parameters.wind, 0, 1)
	local phase = time * (2 + strength * 6) + self:EntIndex() * 1.7
	local yaw = parameters.windDirection + math.sin(phase * .43) * strength * 4
	local direction = Angle(0, yaw, 0):Forward()
	local side = Vector(-direction.y, direction.x, 0)
	local pitch = math.rad(78 * (1 - math.min(strength / .7, 1)) + 3)
	local extension, sag = math.cos(pitch) * 72, math.sin(pitch) * 72
	local rings = self.sockRings or {}
	self.sockRings = rings

	for segment = 0, segments do
		local fraction = segment / segments
		local wave = math.sin(phase - fraction * 9) * strength * fraction * fraction * 3
		local center = origin + direction * (extension * fraction)
			+ side * wave - up * (sag * fraction ^ 1.4)
		local tangent = direction * extension - up * (sag * 1.4 * fraction ^ .4)
		tangent:Normalize()
		local radialUp = tangent:Cross(side)
		local radius = Lerp(fraction, 12, 3)
		local inflation = 1 - fraction * (1 - strength) * .75
		local ring = rings[segment + 1] or {}
		rings[segment + 1] = ring

		for edge = 0, sides - 1 do
			local angle = edge / sides * math.pi * 2
			local ripple = 1 + math.sin(angle * 4 + phase - fraction * 12)
				* fraction * (.03 + strength * .04)
			local point = center + side * (math.cos(angle) * radius * ripple)
				+ radialUp * (math.sin(angle) * radius * inflation * ripple)
			if ring[edge + 1] then
				ring[edge + 1]:Set(point)
			else
				ring[edge + 1] = point
			end
		end
	end

	local light = render.GetLightColor(origin)

	for stripe, color in ipairs({orange, white}) do
		for edge = 1, sides do
			local shade = .7 + .3 * math.sin((edge - .5) / sides * math.pi * 2)
			local shaded = clothColors[stripe][edge]
			shaded.r = color.r * math.Clamp(light.x, .15, 1) * shade
			shaded.g = color.g * math.Clamp(light.y, .15, 1) * shade
			shaded.b = color.b * math.Clamp(light.z, .15, 1) * shade
		end
	end

	render.SetMaterial(cloth)

	for segment = 1, segments do
		local ring, nextRing = rings[segment], rings[segment + 1]
		local colors = clothColors[math.floor((segment - 1) / 4) % 2 + 1]

		for edge = 1, sides do
			local nextEdge = edge % sides + 1
			render.DrawQuad(ring[edge], ring[nextEdge], nextRing[nextEdge], nextRing[edge], colors[edge])
		end
	end

	render.SetMaterial(frameMaterial)
	local ring = rings[1]

	for edge = 1, sides do
		render.DrawBeam(ring[edge], ring[edge % sides + 1], .65, 0, 1, frameColor)
	end

	render.DrawBeam(self:LocalToWorld(Vector(0, 0, 110)), origin + up * 12, .8, 0, 1, frameColor)
end

