-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_dodgeball/shared.lua
SWEP.PrintName = "Dodgeball Reflect"
SWEP.Author = "Cloud"
SWEP.Instructions = "Right click near the ball while aiming at it to return it. It flies on your aim line briefly, then homes on who you were looking at."
SWEP.Category = "Cloud Gaming"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HoldType = "normal"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + Dodgeball.REFLECT_COOLDOWN)
	if CLIENT then return end
	Dodgeball.TryReflect(self:GetOwner())
end

function SWEP:Deploy()
	if CLIENT then return end
	self:SetNextSecondaryFire(CurTime())
	return true
end

