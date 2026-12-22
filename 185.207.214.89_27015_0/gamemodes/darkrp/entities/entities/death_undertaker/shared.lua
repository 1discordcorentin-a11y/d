-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/death_undertaker/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"


ENT.PrintName = "Надгробие"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.Author = "Mrcadres"
ENT.Category = "DarkRP Under"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Status")
end
