-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gold_bars/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Gold Bars"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Purpose = "Get rich"
ENT.Instructions = "N/A"

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.DoNoDuplicate = true

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Stage")
end

