-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/jail_keys.lua
AddCSLuaFile()

ENT.Base = "nx_item"
ENT.Model = "models/lostcoast/fisherman/keys.mdl"
ENT.PhysicsSounds = true
ENT.InventoryExpiry = "ExpireAt"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "ExpireAt")
end

if CLIENT then
	ENT.PrintName = DarkRP.getPhrase("jail_keys")

	function ENT:UseTooltip()
		return DarkRP.getPhrase("jail_keys")
	end

	return
end

function ENT:PostInitialize()
	-- The original model has no .phy; thicken its thin axis for a stable physics box.
	local mins, maxs = self:GetModelBounds()
	mins.y = math.min(mins.y, -.5)
	maxs.y = math.max(maxs.y, .5)
	self:PhysicsInitBox(mins, maxs)
	self:SetSolid(SOLID_VPHYSICS)
	self:EnableCustomCollisions()
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)

	local phys = self:GetPhysicsObject()
	if not IsValid(phys) then self:Remove() return end

	phys:SetMaterial("grenade")
	phys:SetMass(.15)
	phys:Wake()

	if self:GetExpireAt() == 0 then self:SetExpireAt(CurTime() + 120) end
	self:NextThink(self:GetExpireAt())
end

function ENT:CanPocket()
	return CurTime() < self:GetExpireAt()
end

function ENT:Use(pl, caller)
	if pl ~= caller or not IsValid(pl) or not pl:IsPlayer() or not pl:Alive() then return end
	if pl:IsDisabled(2) or not pl:CouldUse(self) then return end
	if CurTime() >= self:GetExpireAt() then self:Remove() return end

	local allowed, reason = hook.Run("canPocket", pl, self)

	if not allowed then
		if reason then DarkRP.notify(pl, NOTIFY_ERROR, 4, reason) end
		pl:EmitSound("player/suit_denydevice.wav")
		return
	end

	if not pl:inv():addEntity(self, pl) then return end
	pl:EmitSound("physics/metal/weapon_impact_soft1.wav")
end

function ENT:Think()
	if CurTime() >= self:GetExpireAt() then self:Remove() return end

	self:NextThink(self:GetExpireAt())
	return true
end

