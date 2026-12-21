-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/match_boundary.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Event Boundary"
ENT.Spawnable = false
ENT.CanUse = false
ENT.PhysgunDisabled = true
ENT.PhysgunPickup = false
ENT.ToolgunDisabled = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "EdgeEnd")
	self:NetworkVar("Vector", 1, "Outward")
	self:NetworkVar("Vector", 2, "Corner")
	self:NetworkVar("Vector", 3, "Anchor")
	self:NetworkVar("Float", 0, "WallHeight")
	self:NetworkVar("Float", 1, "TextureOffset")
	self:NetworkVar("Bool", 0, "Triangular")
	self:NetworkVar("Bool", 1, "DrawCap")
	self:NetworkVar("Bool", 2, "Ceiling")
end

function ENT:BuildWall()
	local edgeEnd, outward, corner = self:GetEdgeEnd(), self:GetOutward(), self:GetCorner()
	local height = self:GetWallHeight()
	if height <= 0 or edgeEnd:LengthSqr() == 0 or outward:LengthSqr() == 0 then return false end

	local footprint = {Vector(), edgeEnd, edgeEnd + outward, outward}

	if self:GetTriangular() then
		footprint = {Vector(), edgeEnd, outward}
	elseif corner:LengthSqr() > 0 then
		table.insert(footprint, corner)
	end

	local vertices = {}
	for _, pos in ipairs(footprint) do
		table.insert(vertices, pos + self:GetAnchor())
		table.insert(vertices, pos + self:GetAnchor() + Vector(0, 0, height))
	end

	self:SetSolid(SOLID_VPHYSICS)
	if not self:PhysicsInitConvex(vertices) then return false end
	self:EnableCustomCollisions(true)
	self:SetMoveType(MOVETYPE_NONE)
	local physics = self:GetPhysicsObject()
	if not IsValid(physics) then return false end
	physics:EnableMotion(false)
	if CLIENT then
		local anchor = self:GetAnchor()
		local capEdge = self:GetTriangular() and outward or Vector()
		self:SetRenderMode(RENDERMODE_TRANSCOLOR)
		self:SetRenderBounds(anchor + Vector(math.min(0, edgeEnd.x, capEdge.x) - 1, math.min(0, edgeEnd.y, capEdge.y) - 1, -1),
			anchor + Vector(math.max(0, edgeEnd.x, capEdge.x) + 1, math.max(0, edgeEnd.y, capEdge.y) + 1, height + 1))
	end

	self.wallReady = true
	return true
end

function ENT:Initialize()
	self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
	self:DrawShadow(false)
	if SERVER and not self:BuildWall() then self:Remove() end
end

if SERVER then
	function ENT:UpdateTransmitState()
		-- Long walls can be visible far outside the PVS of their center.
		return self:GetTriangular() and not self:GetDrawCap() and TRANSMIT_PVS or TRANSMIT_ALWAYS
	end

	return
end

local fine, coarse = Material("pubg_barrier/shards_fine"), Material("pubg_barrier/shards_coarse")
local fineMatrix, coarseMatrix = Matrix(), Matrix()
local scroll = Vector()
local fade, cell, tile = 1500, 240, 420
coarseMatrix:SetScale(Vector(tile / 1150, tile / 1150, 1))

local function makePatch(vertices, primitive, stride)
	if #vertices == 0 then return end

	local patch = Mesh(fine)
	mesh.Begin(patch, primitive, #vertices / stride)
	for _, vertex in ipairs(vertices) do
		mesh.Position(vertex.pos)
		mesh.TexCoord(0, vertex.u, vertex.v)
		mesh.Color(190, 230, 255, vertex.alpha)
		mesh.AdvanceVertex()
	end
	mesh.End()
	return patch
end

local function pointAlpha(pos, eye)
	local alpha = math.max(0, 1 - pos:Distance(eye) / fade)
	return alpha * alpha * 255
end

local function buildPatch(bottom, direction, length, height, offset, eye, first, last)
	local low, high = math.max(bottom.z, eye.z - 800), math.min(bottom.z + height, eye.z + 1300)
	if low >= high then return end

	local vertices = {}
	local function point(distance, z)
		local pos = bottom + direction * distance
		pos.z = z
		return {pos = pos, u = (offset + distance) / tile, v = -z / tile, alpha = pointAlpha(pos, eye)}
	end

	-- Snap the patch to the contour and world-height grid so it does not swim with the view.
	for column = math.floor((offset + first) / cell), math.ceil((offset + last) / cell) - 1 do
		local left = math.max(0, column * cell - offset)
		local right = math.min(length, (column + 1) * cell - offset)
		for row = math.floor(low / cell), math.ceil(high / cell) - 1 do
			local z0, z1 = math.max(bottom.z, row * cell), math.min(bottom.z + height, (row + 1) * cell)
			local a, b, c, d = point(left, z0), point(right, z0), point(right, z1), point(left, z1)
			if a.alpha > 0 or b.alpha > 0 or c.alpha > 0 or d.alpha > 0 then
				vertices[#vertices + 1] = a
				vertices[#vertices + 1] = b
				vertices[#vertices + 1] = c
				vertices[#vertices + 1] = d
			end
		end
	end
	return makePatch(vertices, MATERIAL_QUADS, 4)
end

local function buildCapPatch(a, b, c, eye)
	local radiusSquared = fade * fade - (a.z - eye.z) ^ 2
	if radiusSquared <= 0 then return end

	local vertices = {}
	local function subdivide(a, b, c)
		local x = math.Clamp(eye.x, math.min(a.x, b.x, c.x), math.max(a.x, b.x, c.x))
		local y = math.Clamp(eye.y, math.min(a.y, b.y, c.y), math.max(a.y, b.y, c.y))
		if (x - eye.x) ^ 2 + (y - eye.y) ^ 2 >= radiusSquared then return end

		local ab, bc, ca = a:DistToSqr(b), b:DistToSqr(c), c:DistToSqr(a)
		if math.max(ab, bc, ca) > cell * cell then
			-- Bisect the longest edge so large caps only tessellate near the viewer.
			if bc > ab and bc >= ca then a, b, c = b, c, a
			elseif ca > ab then a, b, c = c, a, b end
			local center = (a + b) * .5
			subdivide(a, center, c)
			subdivide(center, b, c)
			return
		end

		local alphaA, alphaB, alphaC = pointAlpha(a, eye), pointAlpha(b, eye), pointAlpha(c, eye)
		if alphaA == 0 and alphaB == 0 and alphaC == 0 then return end

		vertices[#vertices + 1] = {pos = a, u = a.x / tile, v = -a.y / tile, alpha = alphaA}
		vertices[#vertices + 1] = {pos = b, u = b.x / tile, v = -b.y / tile, alpha = alphaB}
		vertices[#vertices + 1] = {pos = c, u = c.x / tile, v = -c.y / tile, alpha = alphaC}
	end

	subdivide(a, b, c)
	return makePatch(vertices, MATERIAL_TRIANGLES, 3)
end

function ENT:Think()
	local physics = self:GetPhysicsObject()
	if not self.wallReady or not IsValid(physics) then
		if not self:BuildWall() then return end
		physics = self:GetPhysicsObject()
		self.wallPos, self.wallAngles = nil, nil
	end

	local pos, angles = self:GetPos(), self:GetAngles()
	if self.wallPos ~= pos or self.wallAngles ~= angles then
		physics:SetPos(pos)
		physics:SetAngles(angles)
		self.wallPos, self.wallAngles = pos, angles
		self.patchEye = nil
	end

	self:SetNextClientThink(CurTime() + .25)
	return true
end

local function clearPatch(ent)
	if ent.boundaryPatch then ent.boundaryPatch:Destroy() end
	ent.boundaryPatch, ent.nextPatch, ent.patchEye = nil, nil, nil
end

function ENT:OnRemove()
	clearPatch(self)
	self.wallReady = nil
end

function ENT:Draw()
end

function ENT:DrawTranslucent(flags)
	if not self.wallReady then return end
	if bit.band(flags, STUDIO_SHADOWDEPTHTEXTURE + STUDIO_SSAODEPTHTEXTURE) ~= 0 then return end
	local triangular = self:GetTriangular()
	if triangular and not self:GetDrawCap() then
		if self.patchEye or self.boundaryPatch then clearPatch(self) end
		return
	end

	local eye, now = EyePos(), CurTime()
	if not self.patchEye or (now >= self.nextPatch and self.patchEye:DistToSqr(eye) >= 32 * 32) then
		local height, edge = self:GetWallHeight(), self:GetEdgeEnd()
		local bottom = self:GetPos() + self:GetAnchor()
		clearPatch(self)
		if triangular then
			-- Draw at the arena-facing plane, not at the far side of the collision slab.
			if not self:GetCeiling() then bottom.z = bottom.z + height end
			self.boundaryPatch = buildCapPatch(bottom, bottom + edge, bottom + self:GetOutward(), eye)
		else
			self.boundaryPatch = self:BuildWallPatch(bottom, edge, height, eye)
		end

		self.patchEye, self.nextPatch = eye, now + .05
	end

	local patch = self.boundaryPatch
	if not patch then return end

	scroll:SetUnpacked(now * -.004, now * -.007, 0)
	coarseMatrix:SetTranslation(scroll)
	coarse:SetMatrix("$basetexturetransform", coarseMatrix)
	render.SetMaterial(coarse)
	patch:Draw()
	scroll:SetUnpacked(now * .006, now * .02, 0)
	fineMatrix:SetTranslation(scroll)
	fine:SetMatrix("$basetexturetransform", fineMatrix)
	render.SetMaterial(fine)
	patch:Draw()
end

function ENT:BuildWallPatch(bottom, edge, height, eye)
	local length = edge:Length()
	local direction = edge * (1 / length)
	local delta = eye - bottom
	local along = delta:Dot(direction)
	local perpendicular = delta.x * direction.y - delta.y * direction.x
	local nearest = bottom + direction * math.Clamp(along, 0, length)
	nearest.z = math.Clamp(eye.z, bottom.z, bottom.z + height)
	if nearest:DistToSqr(eye) >= fade * fade then return end

	local half = math.sqrt(math.max(0, fade * fade - perpendicular * perpendicular))
	return buildPatch(bottom, direction, length, height, self:GetTextureOffset(), eye,
		math.max(0, along - half), math.min(length, along + half))
end

