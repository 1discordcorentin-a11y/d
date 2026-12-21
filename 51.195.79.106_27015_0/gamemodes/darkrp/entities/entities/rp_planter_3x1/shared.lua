-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_planter_3x1/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Model = "models/asummonster/planters/planter_3x1.mdl"
ENT.SlotCount = 3
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	for i = 1, self.SlotCount do
		self:NetworkVar("Vector", i - 1, "Soil" .. i)
	end
end

-- Each slot replicates (soil state, plant age, fruit count) together.
local crops = {[2] = "weed", [3] = "orange"}

function ENT:GetCrop(i)
	return crops[self["GetSoil" .. i](self).x] or ""
end

function ENT:IsSlotFertilized(i)
	return self["GetSoil" .. i](self).x > 0
end

function ENT:GetSlotAge(i)
	return self["GetSoil" .. i](self).y
end

function ENT:GetSlotFruit(i)
	return self["GetSoil" .. i](self).z
end

function ENT:GetProgress(i)
	local age = self:GetSlotAge(i)
	if self:GetCrop(i) == "orange" then return (math.min(age, 1) + math.min(self:GetSlotFruit(i), 1)) * 0.5 end
	return math.min(age, 1)
end

function ENT:GetSlotPos(i)
	self.slotPositions = self.slotPositions or {}
	if self.slotPositions[i] then return self.slotPositions[i] end

	local attachment = self:GetAttachment(self:LookupAttachment("plant" .. i))
	if not attachment then return vector_origin end

	local pos = self:WorldToLocal(attachment.Pos)
	-- The plant markers are at the base of the mesh; the soil is 12 units higher.
	pos.z = pos.z + 12
	self.slotPositions[i] = pos
	return pos
end

function ENT:GetNearestSlot(worldPos, accepts)
	local pos = self:WorldToLocal(worldPos)
	local nearest, distance = nil, math.huge
	for i = 1, self.SlotCount do
		local soil = self:GetSlotPos(i)
		local d = (soil.x - pos.x)^2 + (soil.y - pos.y)^2
		if d < distance and (not accepts or accepts(self.slots[i])) then nearest, distance = i, d end
	end
	return nearest
end

