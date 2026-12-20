-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/money_box/shared.lua
ENT.Type = "anim"
ENT.Base = "base_destroyable_ent"
ENT.PrintName = "Money Box"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.OnlyForOwner = false
ENT.MaxHealth = 100
ENT.Freeze = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Float", 1, "Money")
end
