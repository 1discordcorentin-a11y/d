-- oink.industries
-- lua source: lua/weapons/weapon_q3_bfg10k/shared.lua
if SERVER then

	AddCSLuaFile("shared.lua")
	
else

	SWEP.PrintName			= "BFG10K"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 4
	SWEP.SlotPos			= 1
	SWEP.Q3Slot				= 9
	SWEP.Q3Icon				= "vgui/q3icons/iconw_bfg"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("q3_bfg", SWEP.Q3Icon, Color(255, 255, 255, 255))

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
		local ent = ents.Create("q3_bfg")
		ent:SetAngles(ang)
		ent:SetPos(pos)
		ent:SetOwner(self.Owner)
		ent:SetDamage(cvars.Number("q3_damage_bfg", 100), self)
		ent:Spawn()
		ent:Activate()
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetVelocity(ang:Forward() *3000)
		end	
	end
	self:DisableHolster(.4)
end

if SERVER then

	function SWEP:GetNPCBulletSpread()
		return 8
	end

	function SWEP:GetNPCBurstSettings()
		return 1, 4, .4
	end

	function SWEP:GetNPCRestTimes()
		return .5, 2
	end
	
end

SWEP.HoldType			= "ar2"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_bfg10k.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_bfg10k.mdl"

SWEP.Primary.Sound			= Sound("weapons/bfg/bfg_fire.wav")
SWEP.Primary.Delay			= .25
SWEP.Primary.Ammo			= "CombineCannon"

SWEP.EnableHS				= true
SWEP.HumSnd					= Sound("weapons/bfg/bfg_hum.wav")

SWEP.MuzzleName				= "q3mflash_bfg"
SWEP.MuzzleRight			= 8
SWEP.MuzzleUp				= -16
SWEP.MuzzleLight			= "q3muzzlelight_bfg"

SWEP.EntityPickup			= "q3_pickup_bfg"

SWEP.NPCMinDist				= 29000 --170
