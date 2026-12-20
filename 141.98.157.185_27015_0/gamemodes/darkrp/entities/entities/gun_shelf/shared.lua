-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gun_shelf/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gun Shelf"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsGunShelf = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Entity", 1, "Slot1")
    self:NetworkVar("Entity", 2, "Slot2")
    self:NetworkVar("Entity", 3, "Slot3")
    self:NetworkVar("Entity", 4, "Slot4")
    self:NetworkVar("Int", 1, "Price1")
    self:NetworkVar("Int", 2, "Price2")
    self:NetworkVar("Int", 3, "Price3")
    self:NetworkVar("Int", 4, "Price4")
end
