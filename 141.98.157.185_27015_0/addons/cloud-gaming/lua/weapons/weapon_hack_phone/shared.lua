-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_hack_phone/shared.lua
local cooldown = 30

SWEP.Author = "Roast"
SWEP.Instructions = "Left click to hack!"
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.ViewModelFOV			= 75
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_buddyfinder.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_camphon2.mdl"	-- Weapon world model
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater 		= true

SWEP.Sound = Sound("weapons/deagle/deagle-1.wav")

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.KeyCrackSound = Sound("buttons/button6.wav")

SWEP.IdleStance = "fist"

function SWEP:Initialize()
	self:SetHoldType(self.IdleStance)
end	
