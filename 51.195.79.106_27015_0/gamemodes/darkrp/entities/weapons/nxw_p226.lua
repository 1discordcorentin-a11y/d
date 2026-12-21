-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_p226.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "P226"
SWEP.Slot = 2

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/pistols/p226_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_pist_p228.mdl")

SWEP.SupportedAttachments = {"suppressor"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_P226")
SWEP.FireSound_Suppressed = Sound("FAS2_P226_S")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "pistol"
SWEP.PassiveHoldType = "normal"

SWEP.Primary.Damage = 13
SWEP.Primary.DamageMin = 6
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 524
SWEP.FalloffEnd = 2887
SWEP.TerminationDistance = 8192

SWEP.Recoil = 2.0
SWEP.HorizRecoil = {-2.0, 1.0}
SWEP.FirstShotRecoilMul = 1.0

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.01
SWEP.ConeMoveHip = 0.03
SWEP.ConeMoveAim = 0.01
SWEP.ConeIncrease = 0.004
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 13
SWEP.Primary.DefaultClip = 13
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_pistol"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0

SWEP.IronSightsPos = Vector(-1.899, -0.78, 0.915)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(1, -7, -4.69)
SWEP.RunSightsAng = Vector(58.433, 0, 0)

local fpos = Vector()
local fang = Vector()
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

