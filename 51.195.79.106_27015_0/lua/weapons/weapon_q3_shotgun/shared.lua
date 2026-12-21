-- oink.industries
-- lua source: lua/weapons/weapon_q3_shotgun/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Shotgun"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 1
	SWEP.SlotPos			= 1
	SWEP.Q3Slot				= 3
	SWEP.Q3Icon				= "vgui/q3icons/iconw_shotgun"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("weapon_q3_shotgun", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
	self:MuzzleQuake()
	self:WeaponSound(self.Primary.Sound)
	self:ShootBullet(cvars.Number("q3_damage_sg", self.Primary.Damage), self.Primary.NumShots, self.Primary.Cone, 0)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:TakeAmmo()
	self:DisableHolster(.5)
end

if SERVER then

	function SWEP:GetNPCBulletSpread()
		return 9
	end

	function SWEP:GetNPCBurstSettings()
		return 1, 1, self.Primary.Delay
	end

	function SWEP:GetNPCRestTimes()
		return self.Primary.Delay, self.Primary.Delay * 1.5
	end
	
end

SWEP.HoldType			= "shotgun"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_shotgun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_shotgun.mdl"

SWEP.Primary.Sound			= Sound("weapons/shotgun/sshotf1b.wav")
SWEP.Primary.Damage			= 5
SWEP.Primary.NumShots		= 20
SWEP.Primary.Cone			= 0.12
SWEP.Primary.Delay			= 1
SWEP.Primary.Ammo			= "Buckshot"

SWEP.MuzzleName				= "q3mflash_shotgun"
SWEP.MuzzleRight			= 6
SWEP.MuzzleUp				= -21

SWEP.EntityPickup			= "q3_pickup_shotgun"
