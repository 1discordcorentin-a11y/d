-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/recharger/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Recharger"
ENT.Category = "Roast"
ENT.Information = ""
ENT.Author = ""
ENT.Spawnable = false 
ENT.AdminSpawnable = false 

ENT.Name = "Armor"
ENT.Cooldown = 0.2

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 1, "Charge")
    self:NetworkVar("Int", 2, "Cost")
    self:NetworkVar("Bool", 0, "PriceChanging")
end

