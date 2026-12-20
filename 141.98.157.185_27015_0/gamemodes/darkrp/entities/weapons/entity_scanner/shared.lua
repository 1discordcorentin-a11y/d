-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/entity_scanner/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel				= "models/weapons/binos.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/props_lab/reciever01b.mdl"	-- Weapon world model
SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.PrintName 		            = "Entity Scanner"
SWEP.Instructions = "Left click on player to scan entities in view\nReload to clear"

SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false


SWEP.HoldType 				= "camera"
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
    self:SetHoldType("camera")
end
