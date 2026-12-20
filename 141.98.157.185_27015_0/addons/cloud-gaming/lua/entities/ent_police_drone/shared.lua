-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_police_drone/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Police Drone"
ENT.Author = "CG"
ENT.Spawnable = false
ENT.Model = "models/dronesrewrite/racerdr/racerdr.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Pilot")
	self:NetworkVar("Bool", 0, "Flying")
end

