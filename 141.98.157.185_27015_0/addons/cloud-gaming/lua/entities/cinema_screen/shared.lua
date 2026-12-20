-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/cinema_screen/shared.lua
ENT.Type = "anim"
ENT.Base = "base_sleepable"
ENT.PrintName = "Cinema Screen"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true 

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Float", 1, "CurrentTime")
	self:NetworkVar("String", 2, "URL")
end

function ENT:GetLocked(ply)
	return true
end
