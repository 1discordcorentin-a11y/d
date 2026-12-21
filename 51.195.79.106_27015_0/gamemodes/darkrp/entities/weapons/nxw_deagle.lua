-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_deagle.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "IMI Desert Eagle"
SWEP.Slot = 2

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/pistols/deagle_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_deserteagle.mdl")

SWEP.SupportedAttachments = {"tritiumsights"}
SWEP.AttachmentBGs = {["tritiumsights"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_DEAGLE")
SWEP.FireSound_Suppressed = Sound("FAS2_DEAGLE")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "pistol"
SWEP.PassiveHoldType = "normal"

SWEP.Primary.Damage = 35
SWEP.Primary.DamageMin = 28
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 6/16

SWEP.FalloffBegin = 656
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 10.0
SWEP.HorizRecoil = {-1.75, 1.75}
SWEP.FirstShotRecoilMul = 1

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.007
SWEP.ConeMoveHip = 0.03
SWEP.ConeMoveAim = 0.02
SWEP.ConeIncrease = 0.01
SWEP.ConeRecoverySpeed = 0.075

SWEP.Primary.ClipSize = 7
SWEP.Primary.DefaultClip = 7
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_pistol_deagle"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0


SWEP.IronSightsPos = Vector(-2.42, -0.755, 0.715)
SWEP.IronSightsAng = Vector(0.7, 0, 0)

SWEP.RunSightsPos = Vector(1, -7, -4.69)
SWEP.RunSightsAng = Vector(58.433, 0, 0)

local fpos = Vector(1, -3, -0.5)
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

