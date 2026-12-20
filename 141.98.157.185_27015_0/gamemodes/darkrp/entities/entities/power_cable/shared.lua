-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/power_cable/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Power Cable"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/craphead_scripts/bitminers/utility/plug.mdl"
ENT.CountClass = "power_cable"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
end

