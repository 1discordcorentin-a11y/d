-- oink.industries
-- lua source: lua/weapons/weapon_q3_rocketlauncher/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Rocket Launcher"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 2
	SWEP.SlotPos			= 1
	SWEP.Q3Slot				= 5
	SWEP.Q3Icon				= "vgui/q3icons/iconw_rocket"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("q3_rocket", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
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
		pos = pos + ang:Forward() * 5
		local ent = ents.Create("q3_rocket")
		ent:SetAngles(ang)
		ent:SetPos(pos)
		ent:SetOwner(self.Owner)
		ent:SetDamage(cvars.Number("q3_damage_rl", 100), self)
		ent:Spawn()
		ent:Activate()
		ent:SetLagCompensated(true)
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ang:Forward() *1500)
		end
	end
	self:DisableHolster(.4)
end

if SERVER then

	function SWEP:GetNPCBulletSpread()
		return 4
	end

	function SWEP:GetNPCBurstSettings()
		return 1, 1, self.Primary.Delay
	end

	function SWEP:GetNPCRestTimes()
		return self.Primary.Delay, self.Primary.Delay * 3
	end
	
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_rocketl.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_rocketlauncher.mdl"

SWEP.Primary.Sound			= Sound( "weapons/rocket/rocklf1a.wav" )
SWEP.Primary.Delay			= 0.8
SWEP.Primary.Ammo			= "RPG_Round"

SWEP.MuzzleName				= "q3mflash_rocketl"
SWEP.MuzzleRight			= 10
SWEP.MuzzleUp				= -15

SWEP.EntityPickup			= "q3_pickup_rocketlauncher"

SWEP.NPCMinDist				= 25000 --160
