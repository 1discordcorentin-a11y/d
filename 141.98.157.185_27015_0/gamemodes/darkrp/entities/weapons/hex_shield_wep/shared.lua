-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/hex_shield_wep/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true

SWEP.ViewModelFlip			= false

SWEP.PrintName 		            = "Hex Shield"
SWEP.Instructions = "Left click to create shield"

SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false

SWEP.ViewModel =	Model( "models/weapons/c_hexshield_grenade.mdl" )
SWEP.WorldModel =	Model( "models/weapons/w_hexshield_grenade.mdl" )

SWEP.UseHands =		true

SWEP.ViewModelFOV =	54

SWEP.Primary.ClipSize =	-1
SWEP.Primary.DefaultClip =	-1
SWEP.Primary.Automatic =	true
SWEP.Primary.Ammo =		"none"

SWEP.Secondary.ClipSize =	-1
SWEP.Secondary.DefaultClip =	-1
SWEP.Secondary.Automatic =	true
SWEP.Secondary.Ammo =		"none"
