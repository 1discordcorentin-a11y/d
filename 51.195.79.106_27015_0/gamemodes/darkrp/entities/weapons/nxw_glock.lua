-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_glock.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "Glock-20"
SWEP.Slot = 2

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/pistols/glock20_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_glock20.mdl")

SWEP.SupportedAttachments = {"suppressor", "tritiumsights"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 2, sbg = 1},
["tritiumsights"] = {bg = 3, sbg = 1}}

SWEP.FireSound = Sound("FAS2_GLOCK20")
SWEP.FireSound_Suppressed = Sound("FAS2_GLOCK20_S")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "pistol"
SWEP.PassiveHoldType = "normal"

SWEP.Primary.Damage = 13
SWEP.Primary.DamageMin = 10
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 419
SWEP.FalloffEnd = 2099
SWEP.TerminationDistance = 8192

SWEP.Recoil = 3.5
SWEP.HorizRecoil = {-0.5, 0.5}
SWEP.FirstShotRecoilMul = 1.0

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.01
SWEP.ConeMoveHip = 0.03
SWEP.ConeMoveAim = 0.01
SWEP.ConeIncrease = 0.004
SWEP.ConeRecoverySpeed = 0.075

SWEP.Primary.ClipSize = 15
SWEP.Primary.DefaultClip = 30
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_pistol"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0


SWEP.IronSightsPos = Vector(-1.43, -0.755, 0.54)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(1.735, -7, -4.69)
SWEP.RunSightsAng = Vector(58.433, 0, 0)

local fpos = Vector(1.5, -3.5, 0)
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

