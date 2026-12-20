-- oink.industries
-- lua source: addons/m9k/lua/weapons/tfa_shrinkray/shared.lua
SWEP.Gun = ("tfa_shrinkray")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

game.AddAmmoType({
	name = "Gravity",
	dmgtype = DMG_BULLET,
	tracer = TRACER_LINE
})
if CLIENT then
	language.Add("Gravity_ammo", "Gravity")
end

SWEP.Category				= "TFA Wonder Weapons"
SWEP.Author				= "Deika, Hidden, Moon & Hoff"
SWEP.Contact				= ""
SWEP.Purpose				= "Makes the undead toddler-sized... so you can kick them into the distance!"
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1"
SWEP.ShellEjectAttachment			= "2"
SWEP.PrintName				= "31-79 JGb215"
SWEP.Slot				= 3
SWEP.SlotPos				= 3
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox			= false
SWEP.BounceWeaponIcon   		= false
SWEP.DrawCrosshair			= true
SWEP.Weight				= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.Type				= "Wonder Weapon"
SWEP.HoldType 				= "ar2"
SWEP.SelectiveFire		= true

SWEP.ViewModelFOV			= 65
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/black_ops_1/shrinkray/c_shrinkray.mdl"
SWEP.WorldModel				= "models/weapons/black_ops_1/shrinkray/w_shrinkray.mdl"
SWEP.UseHands				= true
SWEP.Base 				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("Weapon_Shrink.Shoot")
SWEP.Primary.TickDelay			= 2
SWEP.Primary.ClipSize			= 30
SWEP.Primary.DefaultClip		= 30
SWEP.Primary.KickUp				= 0.4
SWEP.Primary.KickDown			= 0.4
SWEP.Primary.KickHorizontal		= 0.1
SWEP.Primary.Automatic			= true
SWEP.Primary.Ammo			= "ar2"

SWEP.Secondary.IronFOV			= 65

SWEP.data 				= {}
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 35
SWEP.Primary.Spread		= 0.015
SWEP.Primary.IronAccuracy = 0.015

SWEP.IronSightsPos = Vector(-3.92, -8.5, -0.32)
SWEP.IronSightsAng = Vector(-0.7, 0, 0)
SWEP.SightsPos = Vector(-3.92, -8.5, -0.32)
SWEP.SightsAng = Vector(-0.7, 0, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

SWEP.NZWonderWeapon = true
SWEP.NZPaPName = "The Fractalizer"
SWEP.NZPreventBox = false
SWEP.NZTotalBlackList = false
SWEP.nzPaPCamo = "models/weapons/black_ops_1/camos/camo_packapunch.vmt"
SWEP.Primary.MaxAmmo = 25
SWEP.Ispackapunched = false

function SWEP:NZMaxAmmo()
	local ammo_type = self:GetPrimaryAmmoType() or self.Primary.Ammo
	if SERVER then
		self.Owner:SetAmmo(self.Primary.MaxAmmo, ammo_type)
		self:SetClip1(self.Primary.ClipSize)
	end
end

function SWEP:OnPaP()
	self.Ispackapunched = true
	self.Primary.ClipSize = 8
	self.Primary.MaxAmmo = 40
	return true
end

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
	if CLIENT then
		self:RenderParticleEffects()
	end
end

function SWEP:RenderParticleEffects()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if CurTime() < (self.NextBabygunParticle or 0) then return end
	self.NextBabygunParticle = CurTime() + 0.4
	local muzzle = self.Ispackapunched and "babygun_muzzle_pap" or "babygun_muzzle"
	local vm = owner:GetViewModel()
	if owner == LocalPlayer() and IsValid(vm) and not owner:ShouldDrawLocalPlayer() then
		local att = vm:GetAttachment(1)
		if att then
			ParticleEffect(muzzle, att.Pos, att.Ang, vm)
		end
		return
	end
	local fxpos = owner:GetShootPos() + owner:GetForward() * 58 + owner:GetUp() * -16 + owner:GetRight() * 8
	ParticleEffect(muzzle, fxpos, owner:GetAngles(), owner)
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

