-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_brick_ent/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Weed brick"
ENT.Category = "Roast"
ENT.Spawnable = false
ENT.IsWeed = false
ENT.SmallEnt = true
ENT.NoOwner = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
end

