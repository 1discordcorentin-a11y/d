-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_m1911.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "M1911"
SWEP.Slot = 2

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/pistols/m1911_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_1911.mdl")

SWEP.SupportedAttachments = {"suppressor"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_M1911")
SWEP.FireSound_Suppressed = Sound("FAS2_M1911_S")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "pistol"
SWEP.PassiveHoldType = "normal"

SWEP.Primary.Damage = 15
SWEP.Primary.DamageMin = 8
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 629
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 3.5
SWEP.HorizRecoil = {-0.5, 0.5}
SWEP.FirstShotRecoilMul = 1.0

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.01
SWEP.ConeMoveHip = 0.03
SWEP.ConeMoveAim = 0.01
SWEP.ConeIncrease = 0.004
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 7
SWEP.Primary.DefaultClip = 14
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_pistol"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0

SWEP.IronSightsPos = Vector(-1.862, -1.555, 1.034)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(1.735, -6.5, -4.69)
SWEP.RunSightsAng = Vector(58.433, 0, 0)

local fpos = Vector(1, -3, -0.3)
local fang = Vector(0, 180, 180)
SWEP.Offset = {
	Pos = {
		Up = fpos.z,
		Right = fpos.x,
		Forward = -fpos.y,
	},
	Ang = {
		Up = fang.y,
		Right = fang.x,
		Forward = fang.z,
	},
	Scale = 1
}

