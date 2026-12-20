-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/store_shelf/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Store Shelf"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.IsStoreShelf = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
end
