-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_robwepmar/shared.lua
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.ViewModel 		= "models/weapons/v_hands.mdl"
SWEP.WorldModel 	= ""
SWEP.ViewModelFOV	= 75
SWEP.UseHands		= true

SWEP.Primary.Clipsize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Clipsize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.SwimDelay 		= 1
SWEP.PlaySprintAnim = false
SWEP.PlayJumpAnim = false

SWEP.Slot               = 1
SWEP.SlotPos 			= 10
SWEP.DrawAmmo           = false
SWEP.DrawCrosshair      = false

 
SWEP.ViewModel = Model("models/weapons/v_hands.mdl") 
SWEP.WorldModel = "models/props/cs_assault/Money.mdl"
 
function SWEP:Reload()
end
 
function SWEP:Think()
return false
end
