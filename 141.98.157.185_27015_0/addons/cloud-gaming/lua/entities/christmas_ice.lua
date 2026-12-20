-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/christmas_ice.lua
AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Christmas Ice"
ENT.Category = "Cloud"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

local ICE_TILE = 256
local NIGHT_LEVEL = 0.35
local FADE_TIME = 6

local function Hulls(slabs)
	local hulls = {}
	local mins, maxs = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	for _, slab in ipairs(slabs) do
		local points, hull = slab[1], {}
		for i = 1, #points, 3 do
			local point = Vector(points[i], points[i + 1], points[i + 2])
			hull[#hull + 1] = point
			mins = Vector(math.min(mins.x, point.x), math.min(mins.y, point.y), math.min(mins.z, point.z))
			maxs = Vector(math.max(maxs.x, point.x), math.max(maxs.y, point.y), math.max(maxs.z, point.z))
		end
		hulls[#hulls + 1] = hull
	end
	return hulls, mins, maxs
end

function ENT:Initialize()
	local slabs = Christmas && Christmas.Ice && Christmas.Ice[game.GetMap()]
	if !slabs then
		if SERVER then
			self:Remove()
		end
		return
	end

	local hulls, mins, maxs = Hulls(slabs)
	self:PhysicsInitMultiConvex(hulls, "ice")
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	self:SetCollisionBounds(mins, maxs)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:EnableMotion(false)
	end

	if CLIENT then
		self:BuildIce(slabs, hulls)
		self:SetRenderBounds(mins, maxs)
	end
end

if SERVER then
	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end
end

if CLIENT then
	local iceMaterial = CreateMaterial("christmas_ice", "UnlitGeneric", {
		["$basetexture"] = "realworldtextures2/ground/ice_03",
		["$nocull"] = "1",
	})

	local function Corner(pos, normal)
		if math.abs(normal.z) > 0.7 then
			return {pos = pos, u = pos.x / ICE_TILE, v = pos.y / ICE_TILE}
		end
		if math.abs(normal.x) > math.abs(normal.y) then
			return {pos = pos, u = pos.y / ICE_TILE, v = pos.z / ICE_TILE}
		end
		return {pos = pos, u = pos.x / ICE_TILE, v = pos.z / ICE_TILE}
	end

	function ENT:BuildIce(slabs, hulls)
		local triangles = {}
		for n, slab in ipairs(slabs) do
			local hull = hulls[n]
			for _, face in ipairs(slab[2]) do
				local first = hull[face[1]]
				local normal = (hull[face[2]] - first):Cross(hull[face[3]] - first):GetNormalized()
				for k = 2, #face - 1 do
					triangles[#triangles + 1] = Corner(first, normal)
					triangles[#triangles + 1] = Corner(hull[face[k]], normal)
					triangles[#triangles + 1] = Corner(hull[face[k + 1]], normal)
				end
			end
		end

		self.IceMesh = Mesh()
		self.IceMesh:BuildFromTriangles(triangles)
	end

	local level, lastUpdate = 1, RealTime()

	function ENT:Draw()
		if !self.IceMesh then return end

		local now = RealTime()
		level = math.Approach(level, GetGlobal2Bool("DayNight.Night") && NIGHT_LEVEL || 1, (now - lastUpdate) / FADE_TIME)
		lastUpdate = now

		iceMaterial:SetVector("$color", Vector(level, level, level))
		render.SetMaterial(iceMaterial)
		self.IceMesh:Draw()
	end

	function ENT:OnRemove(fullUpdate)
		if self.IceMesh && !fullUpdate then
			self.IceMesh:Destroy()
		end
	end
end

