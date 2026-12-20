-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/base_inventory_ent/shared.lua
ENT.Type = "anim" 
ENT.PrintName= "Base Inventory Item"
ENT.Category= "Roast"
ENT.Spawnable = true

ENT.Name = "Base"
ENT.Model = "models/props/cs_militia/fishriver01.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Int",0,"Amount")
end
