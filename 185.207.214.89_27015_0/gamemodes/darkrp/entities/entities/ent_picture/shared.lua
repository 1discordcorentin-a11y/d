-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_picture/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Picture"
ENT.Author = "Omni"
ENT.Base = "base_anim"
ENT.Category = "[RP] Stuff"
ENT.Spawnable = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 1, "URL")
end
