-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_repair/shared.lua
SWEP.Spawnable = true

SWEP.ViewModel = Model("models/vc-mod/v_wrench.mdl")
SWEP.WorldModel = Model("models/vcmod/vcmod_wrench.mdl")
SWEP.ViewModelFOV = 55
SWEP.UseHands = false -- The viewmodel includes its own hand mesh.

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Check(ent)
	if not IsValid(ent) or not (ent:IsCar() or ent:GetClass() == "helicopter") or not ent:IsDarkRPCar() then return false end
	if ent:GetClass() == "helicopter" and ent:GetNWBool("HelicopterDestroyed") then return false end

	return ent:GetIntegrity() < 100 and not ent:IsOnFire()
end

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "RepairTarget")
end

function SWEP:TraceRepairTarget(pl)
	local pos = pl:GetShootPos()
	return util.TraceLine{start = pos, endpos = pos + pl:GetAimVector() * 70, filter = {pl, self}}.Entity
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .8)
	if SERVER then self:RepairTick() end
end

function SWEP:SecondaryAttack() end

function SWEP:Holster()
	if SERVER then self:StopRepair() end
	return true
end

function SWEP:Deploy()
	if SERVER then
		self:SendWeaponAnim(ACT_VM_DRAW)
		self.idleAt = CurTime() + self:GetOwner():GetViewModel():SequenceDuration()
	end

	return true
end

