-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/dodgeball_missile/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Dodgeball Missile"
ENT.Author = "Cloud"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "HomingTarget")
	self:NetworkVar("Float", 0, "BallSpeed")
end

