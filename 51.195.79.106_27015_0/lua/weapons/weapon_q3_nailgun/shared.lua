-- oink.industries
-- lua source: lua/weapons/weapon_q3_nailgun/shared.lua

game.AddAmmoType({name = "q3_nails"})

if SERVER then

	AddCSLuaFile( "shared.lua" )
	
else

	SWEP.PrintName			= "Nailgun"			
	SWEP.Author				= "Upset"
	SWEP.Slot				= 5
	SWEP.SlotPos			= 0
	SWEP.Q3Slot				= 10
	SWEP.Q3Icon				= "vgui/q3icons/iconw_nailgun"
	SWEP.WepSelectIcon		= surface.GetTextureID(SWEP.Q3Icon)
	killicon.Add("weapon_q3_nailgun", SWEP.Q3Icon, Color(255, 255, 255, 255))
	
end

local cvar_ricochet = CreateConVar("q3_g_nail_ricochet", 1, FCVAR_NOTIFY, "Allow nails to ricochet off walls. 0 - Team Arena behaviour, 1 - Quake Live behaviour", 0, 1)
local cvar_hitowner = CreateConVar("q3_g_nail_hitowner", 1, FCVAR_NOTIFY, "Allow nails to damage owner after ricochet. Does nothing if q3_g_nail_ricochet is 0", 0, 1)

function SWEP:PrimaryAttack()
	if !self:CanPrimaryAttack() then return end
	local delay = CurTime() + self:GetNextAttackDelay()
	self:SetNextPrimaryFire(delay)
	self:MuzzleQuake()
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:WeaponSound(self.Primary.Sound)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	self:TakeAmmo()
	if SERVER then
		for i = 1, self.NumNails do
			local aim = self.Owner:GetAimVector()+(VectorRand()*math.Rand(0,0.04))
			local ang = aim:Angle()
			local pos = self.Owner:GetShootPos()
			pos = pos - ang:Up() * 4
			local nail = ents.Create("q3_nail")
			if IsValid(nail) then
				nail:SetAngles(ang)
				nail:SetPos(pos)
				nail:SetOwner(self.Owner)
				nail.AllowRicochet = cvar_ricochet:GetBool()
				nail.AllowHitOwner = cvar_hitowner:GetBool()
				nail:Spawn()
				nail:SetVelocity(ang:Forward() * 1000)
			end
		end
	end
	self:DisableHolster()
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

SWEP.HoldType			= "smg"
SWEP.Base				= "weapon_q3_base"
SWEP.Category			= "Quake 3"
SWEP.Spawnable			= true

SWEP.ViewModel			= "models/weapons/v_q3_nailgun.mdl"
SWEP.WorldModel			= "models/weapons/w_q3_nailgun.mdl"

SWEP.Primary.Sound			= Sound("weapons/nailgun/wnalfire.wav")
SWEP.Primary.Delay			= 1
SWEP.Primary.Ammo			= "q3_nails"

SWEP.MuzzleName				= "q3mflash_nailgun"
SWEP.MuzzleRight			= 7
SWEP.MuzzleUp				= -13

SWEP.NumNails				= 10

SWEP.DeploySpeed			= 1

SWEP.EntityPickup			= "q3_pickup_nailgun"
