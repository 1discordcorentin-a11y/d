-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_ore_bin.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Ore Bin"
ENT.Category = "Roast"
ENT.Spawnable = false
ENT.Model = "models/cg/mine_shaft/mine_bin.mdl"

if CLIENT then
	local PILE_DRAW_DISTANCE = 1200 * 1200
	local pileColumns = {-13.5, -4.5, 4.5, 13.5}
	local pileRows = {-6.5, 0, 6.5}
	local pileLayers = {3.5, 8, 12.5}

	local pileSlots = {}
	for layer, z in ipairs(pileLayers) do
		for row, y in ipairs(pileRows) do
			for column, x in ipairs(pileColumns) do
				local slot = #pileSlots + 1
				table.insert(pileSlots, {
					pos = Vector(x + math.sin(slot * 12.9898) * 1.5, y + math.cos(slot * 78.233) * 1.2, z + (layer > 1 and math.sin(slot * 3.7) or 0)),
					ang = Angle(math.sin(slot * 5.1) * 15, (slot * 137) % 360, math.cos(slot * 2.3) * 15),
				})
			end
		end
	end

	function ENT:GetOreModel(class)
		self.OreModels = self.OreModels or {}
		local model = self.OreModels[class]
		if IsValid(model) then return model end

		model = ClientsideModel(Mining.OreItems[class].model)
		if not IsValid(model) then return end
		model:SetNoDraw(true)
		model:SetModelScale(Mining.Shaft.BinPieceScale)
		self.OreModels[class] = model
		return model
	end

	function ENT:GetPile()
		local contents = self:GetNW2String(Mining.Shaft.BinContentsVar, "")
		if self.PileContents ~= contents then
			self.PileContents = contents
			self.Pile = Mining.Shaft.GetBinPieces(Mining.Shaft.DecodeContents(contents))
		end
		return self.Pile
	end

	function ENT:DrawPile()
		for slot, class in ipairs(self:GetPile()) do
			local model = self:GetOreModel(class)
			local spot = pileSlots[slot]
			if IsValid(model) and spot then
				model:SetPos(self:LocalToWorld(spot.pos))
				model:SetAngles(self:LocalToWorldAngles(spot.ang))
				model:SetupBones()
				model:DrawModel()
			end
		end
	end

	function ENT:Draw()
		self:DrawModel()
		if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > PILE_DRAW_DISTANCE then return end
		self:DrawPile()
		render.RenderFlashlights(function()
			self:DrawPile()
		end)
	end

	function ENT:OnRemove()
		for _, model in pairs(self.OreModels or {}) do
			if IsValid(model) then
				model:Remove()
			end
		end
	end

	return
end

function ENT:Initialize()
	self:SetModel(self.Model)
	self:SetSolid(SOLID_OBB)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self:SetUseType(SIMPLE_USE)
end

function ENT:Use(activator, caller)
	local shaft = self:GetParent()
	if IsValid(shaft) then
		shaft:Use(activator, caller)
	end
end

function ENT:Lockpick(ply)
	local shaft = self:GetParent()
	if IsValid(shaft) then
		shaft:Lockpick(ply)
	end
end

