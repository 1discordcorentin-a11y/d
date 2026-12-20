-- oink.industries
-- lua source: addons/darkrp_poleemploi/lua/entities/ent_polemploi/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "PNJ Pôle Emploi"
ENT.Author = "LCS"
ENT.Category = "Pôle Emploi"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.IsPolEmploi = true
ENT.DefaultType = "general"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "JobType")
end

