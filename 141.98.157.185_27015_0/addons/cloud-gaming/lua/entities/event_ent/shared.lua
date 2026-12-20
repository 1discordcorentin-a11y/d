-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/event_ent/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Event Ent"
ENT.Purpose = ""
ENT.Category = "Roast"
ENT.Instructions = "N/A"

ENT.Spawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ID")
end
