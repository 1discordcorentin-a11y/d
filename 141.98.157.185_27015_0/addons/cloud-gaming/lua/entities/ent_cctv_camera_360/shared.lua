-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_cctv_camera_360/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "360 CCTV Camera"
ENT.Category = "Government"
ENT.Author = "CG"
ENT.Spawnable = false
ENT.AdminSpawnable = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("String", 0, "CamName")
end

