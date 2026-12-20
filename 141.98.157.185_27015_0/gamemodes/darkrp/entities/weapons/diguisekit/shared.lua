-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/diguisekit/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = "dank disguise"
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel                  = "models/weapons/v_models/v_pda_spy.mdl"
SWEP.WorldModel 				= ""
SWEP.PrintName 		            = "Disguise"

SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false


SWEP.HoldType                   = "pistol"
SWEP.AdminSpawnable             = false

SWEP.Primary.ClipSize           = -1
SWEP.Primary.DefaultClip        = -1
SWEP.Primary.Automatic          = false
SWEP.Primary.Ammo               = "none"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Ammo             = "none"
SWEP.FOV = 20

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
    self:SetHoldType("pistol")
end
