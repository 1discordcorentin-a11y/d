-- oink.industries
-- lua source: lua/weapons/weapon_q3_plasmagun/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Plasmagun"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 4
	SWEP.SlotPos			= 0
	SWEP.Q3Slot				= 8
	SWEP.Q3Icon				= "vgui/q3icons/iconw_plasma"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("q3_plasma", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:WeaponSound(self.Primary.Sound)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:TakeAmmo()
	if SERVER then
		local pos = self.Owner:GetShootPos()
		local ang = self.Owner:GetAimVector():Angle()
		local ent = ents.Create("q3_plasma")
		ent:SetAngles(ang)
		ent:SetPos(pos)
		ent:SetOwner(self.Owner)
		ent:SetDamage(cvars.Number("q3_damage_pg", 20), self)
		ent:Spawn()
		ent:Activate()
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ang:Forward() *3500)
		end
	end
end

if SERVER then	
	function SWEP:GetNPCBulletSpread()
		return 2
	end

	function SWEP:GetNPCBurstSettings()
		return 3, 12, self.Primary.Delay
	end

	function SWEP:GetNPCRestTimes()
		return .1, 1
	end
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_plasmagun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_plasmagun.mdl"

SWEP.Primary.Sound			= Sound( "weapons/plasma/hyprbf1a.wav" )
SWEP.Primary.Delay			= .1
SWEP.Primary.Ammo			= "AR2"
SWEP.EquipAmmoAmount		= 50

SWEP.MuzzleName				= "q3mflash_plasmagun"
SWEP.MuzzleRight			= 10
SWEP.MuzzleUp				= -10
SWEP.MuzzleLight			= "q3muzzlelight_plasma"

SWEP.EntityPickup			= "q3_pickup_plasmagun"
