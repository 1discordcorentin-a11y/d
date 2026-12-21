-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/microwave/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Microwave"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "price")
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "OriginalOwner")
	self:NetworkVar("Float", 0, "Stealing")
end
