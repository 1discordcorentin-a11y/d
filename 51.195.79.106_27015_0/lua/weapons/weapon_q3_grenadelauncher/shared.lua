-- oink.industries
-- lua source: lua/weapons/weapon_q3_grenadelauncher/shared.lua
if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Grenade Launcher"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 2
	SWEP.SlotPos			= 0
	SWEP.Q3Slot				= 4
	SWEP.Q3Icon				= "vgui/q3icons/iconw_grenade"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("q3_grenade", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

function SWEP:Grenadel()	
	if SERVER then
		local pos = self.Owner:GetShootPos()
		local ang = self.Owner:GetAimVector():Angle()
		pos = pos +ang:Forward() *10 +ang:Up() *-8
		local ent = ents.Create("q3_grenade")
		ent:SetPos(pos)
		ent:SetAngles(ang)
		ent:SetOwner(self.Owner)
		ent:SetExplodeDelay(2.5)
		ent:SetDamage(cvars.Number("q3_damage_gl", 100), self)
		ent:Spawn()
		ent:Activate()		
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ang:Up() *100 +ang:Forward() *800)
		end
	end	
end

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	self:SetNextPrimaryFire(CurTime() + self:GetNextAttackDelay())
	self:MuzzleQuake()
	self:WeaponSound(self.Primary.Sound)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:Grenadel()
	self:TakeAmmo()
	self:DisableHolster(.3)
end

if SERVER then

	function SWEP:GetNPCBulletSpread()
		return 15
	end

	function SWEP:GetNPCBurstSettings()
		return 1, 1, self.Primary.Delay * 1.25
	end

	function SWEP:GetNPCRestTimes()
		return self.Primary.Delay, self.Primary.Delay * 3
	end
	
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_grenadel.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_grenadelauncher.mdl"

SWEP.Primary.Sound			= Sound( "weapons/grenade/grenlf1a.wav" )
SWEP.Primary.Delay			= 0.8
SWEP.Primary.Ammo			= "Grenade"

SWEP.MuzzleName				= "q3mflash_grenadel"
SWEP.MuzzleRight			= 11
SWEP.MuzzleUp				= -14

SWEP.EntityPickup			= "q3_pickup_grenadelauncher"

SWEP.NPCMinDist				= 40000 --200
