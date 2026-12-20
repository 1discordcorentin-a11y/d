-- oink.industries
-- lua source: addons/pulse_casino_sign/lua/entities/pulse_casino_sign/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Enseigne Casino"
ENT.Author = "PULSE"
ENT.Category = "PULSE Casino"
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "SignText")
    self:NetworkVar("String", 1, "SubText")
end

