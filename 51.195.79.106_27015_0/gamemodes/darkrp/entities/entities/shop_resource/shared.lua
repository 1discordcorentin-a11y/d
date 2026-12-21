-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/shop_resource/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Shop Resource"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end
