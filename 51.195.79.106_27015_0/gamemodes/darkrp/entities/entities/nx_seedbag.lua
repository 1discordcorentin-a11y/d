-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_seedbag.lua
AddCSLuaFile()

ENT.Base = "nx_plant_supply"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/grinchfox/rp/seedbag.mdl"

function ENT:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar("String", 0, "SeedType")
end

if SERVER then
	function ENT:SetSeed( plant )
		local cp = nxpot.plants[ plant ]
		if cp then
			self.current_plant = cp
			self:SetSeedType( plant )
			self.Model = cp.seedbag_model or self.Model
			self.Skin = cp.seedbag_skin or self.Skin
		end
	end

	function ENT:ApplySupply(ent)
		if not ent.Plant or not nxpot.plants[self:GetSeedType()] then return end

		local planted, soil = ent:Plant(self:GetSeedType(), self:WorldSpaceCenter())
		if planted then
			self:ConsumeSupply(1)

			if self:GetSeedType() == "weed" then
				local pl = self.LastPickup and self.LastPickup.ent
				if not (pl and pl:IsValid()) then return end

				pl:Activity("weed"):Start()
				pl:Activity("weed"):AddBeacon(ent)
				if not self.SpawnedFromRestartstuff then pl:Activity("weed"):AddExpense(500, "seedbag") end
				local item = ent.DarkRPItem or DarkRPEntities[ent.itemid]
				pl:Activity("weed"):ExpenseHelper(ent, item and item.price or 200, "pot")

				soil = soil or ent
				if soil.unaccountedFertilizer then
					pl:Activity("weed"):AddExpense(200, "fertilizer")
					soil.unaccountedFertilizer = nil
				end
			end
		end
	end
end

