-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed/shared.lua
ENT.Type = 'anim'

ENT.PrintName = "Weed"
ENT.Purpose = "Strongest shit going"
ENT.Category = "Roast"
ENT.Instructions = "N/A"

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.DoNoDuplicate = true
ENT.SeizeReward = 10000
ENT.SmallEnt = true
ENT.NoOwner = true
ENT.IsWeed = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 0, "Amount")
end
