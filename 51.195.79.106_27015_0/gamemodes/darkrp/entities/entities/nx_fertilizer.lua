-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_fertilizer.lua
AddCSLuaFile()

ENT.Base = "nx_plant_supply"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/grinchfox/rp/fertbag.mdl"
if SERVER then
	function ENT:ApplySupply(ent)
		if ent.Fertilize and ent:Fertilize(self:WorldSpaceCenter()) then self:ConsumeSupply(1) end
	end
end

