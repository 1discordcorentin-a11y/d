-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dodgeball_trainer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Dodgeball Trainer"
ENT.Author = "Cloud"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Targeted")
end

