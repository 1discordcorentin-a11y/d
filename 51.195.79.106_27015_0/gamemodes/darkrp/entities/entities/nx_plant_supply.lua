-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_plant_supply.lua
AddCSLuaFile()

ENT.Base = "nx_item"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.SupplyLimit = 30

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "count")
end

if not SERVER then return end

function ENT:PreInitialize()
	self:Setcount(math.Clamp(self:Getcount(), 1, self.SupplyLimit))
	if self.SetSeed and self.DarkRPItem then self:SetSeed(self.DarkRPItem.seedtype) end
end

function ENT:PostInitialize()
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end

function ENT:ConsumeSupply(amount)
	local remaining = self:Getcount() - amount
	self:Setcount(remaining)

	if remaining == 0 then
		self.USED = true
		self:Remove()
	elseif self.shopRFID then
		table.remove(self.shopRFID.units)
		DarkRP.Shops.SetRFID(self, self.shopRFID)
	end
end

local function locked(ent)
	return ent.USED or ent:IsMarkedForDeletion() or ent.territoryStorage or ent.shopRFIDReturning or ent.frozen_cashdesk
end

function ENT:StartTouch(ent)
	if locked(self) or ent.territoryStorage then return end

	if ent:GetClass() ~= self:GetClass() then
		if self.ApplySupply then self:ApplySupply(ent) end
		return
	end

	if locked(ent) or self.shopRFID or ent.shopRFID then return end
	if self.GetSeedType and self:GetSeedType() ~= ent:GetSeedType() then return end

	local count, other = self:Getcount(), ent:Getcount()
	if count >= self.SupplyLimit or other >= self.SupplyLimit then return end

	local moved = math.min(self.SupplyLimit - count, other)
	self:Setcount(count + moved)
	ent:ConsumeSupply(moved)
end

