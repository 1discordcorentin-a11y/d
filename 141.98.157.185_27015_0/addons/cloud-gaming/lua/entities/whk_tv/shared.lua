-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/whk_tv/shared.lua
ENT.Type = "anim"
ENT.Base = "base_sleepable"
ENT.PrintName = "TV"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true 

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Float", 1, "CurrentTime")
	self:NetworkVar("String", 2, "URL")
	self:NetworkVar("Bool", 3, "Locked")
end
