-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/food/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Food"
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 1, "owning_ent")
end
