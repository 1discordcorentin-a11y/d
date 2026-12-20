-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/dna_kit/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel				= "models/props_c17/briefcase001a.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/props_c17/briefcase001a.mdl"	-- Weapon world model
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.PrintName 		            = "DNA Kit"

SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false


SWEP.HoldType 				= "normal"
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

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
    self:SetHoldType(self.HoldType)
end
