-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_flaregun.lua
AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("nx_flaregun") or "Flare Gun"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.UseHands = true
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.SwayScale = 4
SWEP.HoldType = "revolver"
SWEP.ViewModel = Model("models/vj_base/weapons/c_flaregun.mdl")
SWEP.WorldModel = Model("models/vj_base/weapons/w_flaregun.mdl")

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 10
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "nx_flare"
SWEP.Primary.Delay = 0.2
SWEP.Primary.Recoil = 2
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- The viewmodel uses this sound event for its reload animation.
sound.Add({
	name = "VJ.Weapon_FlareGun.Reload",
	channel = CHAN_ITEM,
	volume = 1,
	level = 75,
	pitch = 100,
	sound = "vj_base/weapons/flaregun/reload.wav"
})

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "IdleTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	local drawEnd = CurTime() + self:SequenceDuration()
	self:SetNextPrimaryFire(drawEnd)
	self:SetIdleTime(drawEnd)
	return true
end

function SWEP:PrimaryAttack(shootPos, shootDirection)
	local pl = self:GetOwner()
	if not IsValid(pl) or not (pl:IsPlayer() or pl:IsNPC()) then return end
	if pl:IsPlayer() and not pl:Alive() then return end
	if self:GetNextPrimaryFire() > CurTime() then return end
	if not self:CanPrimaryAttack() then return end

	shootPos = shootPos or pl:GetShootPos()
	shootDirection = shootDirection or pl:GetAimVector()

	if SERVER then
		local projectile = ents.Create("nx_flareround")
		if not IsValid(projectile) then return end

		projectile:SetPos(shootPos)
		projectile:SetAngles(shootDirection:Angle())
		projectile:SetOwner(pl)
		projectile:Spawn()
		projectile:Activate()
		local phys = projectile:GetPhysicsObject()

		if not IsValid(phys) then
			projectile:Remove()
			return
		end

		phys:SetVelocity(shootDirection * 15000)
	end

	self:SetNextPrimaryFire(CurTime() + (pl:IsNPC() and 0.9 or self.Primary.Delay))
	self:TakePrimaryAmmo(1)

	if pl:IsPlayer() then
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
		self:SetIdleTime(CurTime() + self:SequenceDuration())
		pl:SetAnimation(PLAYER_ATTACK1)
	end

	if not IsFirstTimePredicted() then return end

	self:EmitSound("vj_base/weapons/flaregun/single.wav", 80, math.random(95, 105), 1, CHAN_WEAPON)
	if pl:IsPlayer() then pl:ViewPunch(Angle(-self.Primary.Recoil, 0, 0)) end
	pl:MuzzleFlash()
end

function SWEP:GetCapabilities()
	return CAP_WEAPON_RANGE_ATTACK1
end

function SWEP:GetNPCBurstSettings()
	return 1, 1, 0.9
end

function SWEP:GetNPCRestTimes()
	return 0.9, 0.9
end

function SWEP:NPCShoot_Primary(shootPos, shootDirection)
	self:PrimaryAttack(shootPos, shootDirection)
end

function SWEP:Reload()
	if self:GetNextPrimaryFire() > CurTime() then return end
	if not self:DefaultReload(ACT_VM_RELOAD) then return end

	self:SetIdleTime(CurTime() + self:SequenceDuration())
end

function SWEP:Think()
	if self:GetIdleTime() <= 0 or self:GetIdleTime() > CurTime() then return end

	self:SendWeaponAnim(ACT_VM_IDLE)
	self:SetIdleTime(CurTime() + self:SequenceDuration())
end

function SWEP:SecondaryAttack()
end

