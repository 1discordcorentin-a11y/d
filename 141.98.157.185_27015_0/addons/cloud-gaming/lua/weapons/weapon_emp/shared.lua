-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_emp/shared.lua
SWEP.Base				= "weapon_base"

SWEP.ClassName			= "weapon_plasmanade"			
SWEP.Author				= "wilton/Gaur"
SWEP.Category			= "Other"
SWEP.Instructions		= "Left click to throw, right click to toss."
		

SWEP.ViewModelFOV		= 55
SWEP.ViewModelFlip		= false

SWEP.HoldType			= "grenade"

SWEP.Spawnable			= true
SWEP.AdminOnly			= false

SWEP.ViewModel			= "models/weapons/v_Grenade.mdl"
SWEP.WorldModel			= "models/weapons/W_grenade.mdl"

SWEP.Primary.Delay				= 0.75

SWEP.Primary.ClipSize			= 1
SWEP.Primary.DefaultClip		= 1
SWEP.Primary.Automatic			= true
SWEP.Primary.Ammo				= "emp"

SWEP.Secondary.ClipSize			= -1
SWEP.Secondary.DefaultClip		= -1
SWEP.Secondary.Automatic		= true
SWEP.Secondary.Ammo				= "none"

SWEP.NextThrow = CurTime()
SWEP.NextAnimation = CurTime()
SWEP.ThrowVel = 1500

function SWEP:Initialize()
	self:SetWeaponHoldType(self.HoldType)
end

