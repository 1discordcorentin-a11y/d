-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_ragingbull.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "Raging Bull"
SWEP.Slot = 2
SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 2.400039
SWEP.ViewModel = Model("models/weapons/view/pistols/ragingbull_nxw.mdl")
SWEP.ViewModelFOV    = 57
SWEP.WorldModel = Model("models/weapons/w_357.mdl") --Model("models/weapons/nxw_view/pistols/w_ragingbull.mdl")

SWEP.FireSound = Sound("FAS2_RAGINGBULL")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "revolver"
SWEP.PassiveHoldType = "normal"

SWEP.SupportedAttachments = {"compm4", "leupold"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 2, sbg = 1},
	["leupold"] = {bg = 2, sbg = 2}}

SWEP.Primary.ClipSize = 5
SWEP.Primary.DefaultClip = 5
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "pistolammo"

SWEP.Primary.Damage = 34
SWEP.Primary.DamageMin = 17
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 3/16

SWEP.FalloffBegin = 629
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 13.0
SWEP.HorizRecoil = {-3.0, 3.0}
SWEP.FirstShotRecoilMul = 1

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.006
SWEP.ConeMoveHip = 0.04 * 2
SWEP.ConeMoveAim = 0.006 * 2
SWEP.ConeIncrease = 0.006 * 6
SWEP.ConeRecoverySpeed = 0.075 * 0.8

SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0
SWEP.MuzzleFlashEffect = "muzzleflash_pistol_rbull"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true


SWEP.IronSightsPos = Vector(-1.219, 1, 0.7)
SWEP.IronSightsAng = Vector(0.37, 0, 0)

SWEP.CompM4Pos = Vector(-1.222, -2, 0.17)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.LeupoldPos = Vector(-1.216, -3, 0.285)
SWEP.LeupoldAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(1.735, -4.87, -4.69)
SWEP.RunSightsAng = Vector(58.433, 0, 0)

SWEP.Offset = {
	Pos = {
		Up = -3,
		Right = 0.8,
		Forward = 8
	},
	Ang = {
		Up = 3,
		Right = 0,
		Forward = 178
	},
	Scale = 0.9
}

