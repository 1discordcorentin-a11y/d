-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/deployable_shipment/shared.lua
ENT.Type = "anim"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "ItemID")
	self:NetworkVar("Bool", 0, "PackedCrop")
end

function ENT:GetItem()
	return DarkRPEntities[self:GetItemID()]
end

function ENT:CanPocket()
	if self.territoryStorage then return false end
	local item = self:GetItem()
	return not self.used and item ~= nil and item.deployable_pocketable == true and not self:GetPackedCrop()
end

