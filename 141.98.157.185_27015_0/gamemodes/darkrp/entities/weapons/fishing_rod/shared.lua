-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/fishing_rod/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel				= "models/oldprops/fishing_rod.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/oldprops/fishing_rod.mdl"	-- Weapon world model
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.PrintName 		            = "Fishing Rod"
SWEP.Base = "weapon_base"
SWEP.Instructions = "Left click to cast / strike\nRight click to reel in\nReload to clear line\nEquip the rod, then Use a fish from inventory as bait (another fish swaps bait)\nG to open Targetting"

SWEP.Delay = 4
SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false


SWEP.HoldType 				= "melee2"
SWEP.AdminSpawnable             = false
SWEP.BreakChance = 15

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
