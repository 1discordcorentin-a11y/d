-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/deployable_spawning/shared.lua
ENT.Type = "anim"
ENT.CanUse = false

ENT.Duration = 6

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "ItemID")
	self:NetworkVar("Bool", 0, "Reverse")
end

function ENT:GetItem()
	return DarkRPEntities[self:GetItemID()]
end
