-- oink.industries
-- lua source: addons/pp_access/lua/entities/pp_access_hacker_drop/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "FIMNet Breacher (au sol)"
ENT.Author = "Projet Patate"
ENT.Category = "Projet Patate - FIMNet"
ENT.Spawnable = false
ENT.AdminOnly = false

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Destroyed")
    self:NetworkVar("Bool", 1, "Jammed")
end

