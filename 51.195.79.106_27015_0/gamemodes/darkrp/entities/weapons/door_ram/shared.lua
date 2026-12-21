-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/door_ram/shared.lua
SWEP.ViewModel = Model("models/weapons/custom/v_batram.mdl")
SWEP.WorldModel = Model("models/weapons/custom/w_batram.mdl")
SWEP.AnimPrefix = "rpg"

SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "Blue (Utility)"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.FireDelay = 1.8

function SWEP:Initialize()
	self:SetHoldType("crossbow")
end

function SWEP:Holster()
	self.RamPunchEnd = nil
	return true
end

