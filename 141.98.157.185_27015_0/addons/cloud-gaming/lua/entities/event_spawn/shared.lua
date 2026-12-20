-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/event_spawn/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Event Spawn"
ENT.Purpose = ""
ENT.Category = "Roast"
ENT.Instructions = "N/A"

ENT.Spawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Who")
end
