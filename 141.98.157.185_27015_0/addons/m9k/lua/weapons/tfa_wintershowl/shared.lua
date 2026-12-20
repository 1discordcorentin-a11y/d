-- oink.industries
-- lua source: addons/m9k/lua/weapons/tfa_wintershowl/shared.lua
SWEP.Gun = ("tfa_wintershowl")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

game.AddAmmoType({
	name = "Ice",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE
})
if CLIENT then
	language.Add("Ice_ammo", "Ice")
end

SWEP.Category				= "TFA Wonder Weapons"
SWEP.Author				= "Raven"
SWEP.Contact				= ""
SWEP.Purpose				= "Freeze the undead with this cool gun, and yes that was a bad joke."
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1"
SWEP.ShellEjectAttachment			= "2"
SWEP.PrintName				= "Winter's Howl"
SWEP.Slot				= 1
SWEP.SlotPos				= 4
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox			= false
SWEP.BounceWeaponIcon   		= false
SWEP.DrawCrosshair			= true
SWEP.Weight				= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.Type				= "Wonder Weapon"
SWEP.HoldType 				= "shotgun"

SWEP.ViewModelFOV			= 60
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/black_ops_1/freezegun/v_freezegun.mdl"
SWEP.WorldModel				= "models/weapons/black_ops_1/freezegun/w_freezegun.mdl"
SWEP.UseHands				= true
SWEP.Base 				= "bobs_shotty_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound			= Sound("weapons/wintershowl/plr/shot_plr_fnt.ogg")
SWEP.Primary.RPM				= 91
SWEP.Primary.ClipSize			= 6
SWEP.Primary.DefaultClip		= 6
SWEP.Primary.KickUp				= 0.2
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.1
SWEP.Primary.Automatic			= false
SWEP.Primary.Ammo			= "buckshot"

SWEP.Secondary.IronFOV			= 85
SWEP.ShellTime			= 0.35

SWEP.data 				= {}
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 99
SWEP.Primary.Spread		= 0.0001
SWEP.Primary.IronAccuracy = 0.0001

SWEP.IronSightsPos = Vector(-4.65, 2.0, 0.0)
SWEP.IronSightsAng = Vector(1.0, -0.12, 0)
SWEP.SightsPos = Vector(-4.65, 2.0, 0.0)
SWEP.SightsAng = Vector(1.0, -0.12, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

SWEP.NZWonderWeapon = true
SWEP.NZPaPName = "Winter's Fury"
SWEP.NZPreventBox = false
SWEP.NZTotalBlackList = false
SWEP.nzPaPCamo = "models/weapons/black_ops_1/camos/camo_packapunch_large.vmt"
SWEP.Primary.MaxAmmo = 24
SWEP.Ispackapunched = false

function SWEP:PreDrawViewModel(vm)
	if self.Ispackapunched then
		vm:SetSubMaterial(0, self.nzPaPCamo)
	else
		vm:SetSubMaterial(0, nil)
	end
end

DEFINE_BASECLASS(SWEP.Base)

function SWEP:ShootEffects()
	if CLIENT and not IsFirstTimePredicted() then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	owner:MuzzleFlash()
end

function SWEP:ShootBullet(damage, recoil, num_bullets, aimcone)
	BaseClass.ShootBullet(self, damage, recoil, num_bullets, aimcone)
	if not SERVER then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local shootpos = owner:GetShootPos()
	local aimvec = owner:GetAimVector()
	local orb = ents.Create("obj_whowl_proj")
	if not IsValid(orb) then return end
	orb:SetPos(shootpos + aimvec * 32)
	orb:SetAngles(owner:EyeAngles())
	orb:Spawn()
	local phys = orb:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocityInstantaneous(aimvec * 1000)
	end
end

if GetConVar("M9KDefaultClip") == nil then
	print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
	if GetConVar("M9KDefaultClip"):GetInt() != -1 then
		SWEP.Primary.DefaultClip = math.ceil(SWEP.Primary.DefaultClip * GetConVar("M9KDefaultClip"):GetFloat())
	end
end

if GetConVar("M9KUniqueSlots") != nil and not GetConVar("M9KUniqueSlots"):GetBool() then
	SWEP.SlotPos = 2
end

