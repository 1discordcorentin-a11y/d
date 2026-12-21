-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/shop_cargo.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Shop cargo"
ENT.CargoModel = "models/nxserv/supply_pallet.mdl"
ENT.CanUse = false
ENT.CanPocket = false
ENT.DoNotDuplicate = true
ENT.GravGunPunt = false

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "CargoID")
end

if CLIENT then return end

function ENT:Initialize()
	self:SetModel(self.CargoModel)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMass(25) -- Carrying mass, independent of the goods' warehouse weight.
		phys:Wake()
	end
end

function ENT:GetShopCargo()
	local cargo = DarkRP.Shops.Cargo and DarkRP.Shops.Cargo[self:GetCargoID()]
	if cargo and cargo.entity == self then return cargo end
end

-- sv_nocarpunt invokes this property as a plain function, player first.
function ENT.GravGunPickup(pl, ent)
	local cargo = ent:GetShopCargo()
	return cargo ~= nil and IsValid(pl) and pl:IsPlayer() and cargo.sid == pl:AccountID() and cargo.job == pl:getJobTable().command
end

hook.Add("AllowPlayerPickup", "ShopCargoOwner", function(pl, ent)
	if ent:GetClass() == "shop_cargo" then return false end
end)

function ENT:PhysicsCollide(data)
	local shelf = data.HitEntity
	if not IsValid(shelf) or shelf:GetClass() ~= "shop_warehouse" then return end
	-- Receiving removes this physics object; wait until the collision step has finished.
	timer.Simple(0, function()
		if IsValid(self) and IsValid(shelf) then DarkRP.Shops.ReceiveCargo(shelf, self) end
	end)
end

function ENT:OnRemove()
	local cargo = self:GetShopCargo()
	if cargo then cargo.entity = nil end
end

