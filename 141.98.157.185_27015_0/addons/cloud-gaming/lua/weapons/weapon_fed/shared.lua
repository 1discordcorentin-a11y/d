-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_fed/shared.lua
SWEP.Author              = "Wilton"
SWEP.Contact             = ""
SWEP.Purpose             = "Smoking on fed."
SWEP.Instructions        = "Fed pack."
SWEP.Category = "Roast's SWEPs"

SWEP.Spawnable                  = true
SWEP.AdminSpawnable             = false

SWEP.ViewModel                  = ""
SWEP.HoldType                   = "normal"

SWEP.Primary.ClipSize           = 1
SWEP.Primary.DefaultClip        = 1
SWEP.Primary.Automatic          = false
SWEP.Primary.Ammo               = "none"

SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Ammo             = "none"

function SWEP:GetPower()
	return self.Owner && self.Owner:GetNetVar("SwepPower") || 0
end

function SWEP:SetPower(val)
	val = math.Clamp(val, 0, 100)
	return self.Owner && self.Owner:SetNetVar("SwepPower", val)
end

function SWEP:CanHop( ent )
	if ( !ent:KeyDown( IN_JUMP ) ) then return false end
	if ( LocalPlayer():IsOnGround() ) then return false end
	if ( LocalPlayer():InVehicle() ) then return false end
	if ( LocalPlayer():GetMoveType() == MOVETYPE_NOCLIP ) then return false end
	if ( LocalPlayer():WaterLevel() >= 2 ) then return false end
	return true
end
