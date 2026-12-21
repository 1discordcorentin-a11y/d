-- oink.industries
-- lua source: lua/weapons/weapon_vape/shared.lua

--VAPE SWEP \//\

-- http://steamcommunity.com/id/swamponions/
SWEP.Author = "Swamp Onions"

SWEP.Instructions = "LMB: Rip Fat Clouds\n (Hold down and release)\nRMB & Reload: Play Sounds"

SWEP.IconLetter	= "V"
SWEP.Category = "Vape"

SWEP.ViewModel = "models/swamponions/vape.mdl"
SWEP.WorldModel = "models/swamponions/vape.mdl"
SWEP.Spawnable			= true
SWEP.AdminOnly			= false

SWEP.Primary.Clipsize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Clipsize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.Slot				= 1
SWEP.SlotPos			= 1
SWEP.HoldType 			= "slam"

function SWEP:Deploy()
	self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
	if SERVER then
		VapeUpdate(self.Owner)
	end
	self.Weapon:SetNextPrimaryFire(CurTime() + 0.1)
end

function SWEP:SecondaryAttack()
	self:EmitSound("vapegogreen.wav", 80, math.random(90,110))
end

function SWEP:Reload()
	if self.reloading then return end
	self.reloading=true
	timer.Simple(0.5,function() self.reloading=false end)
	self:EmitSound("vapenaysh.wav", 80, math.random(90,110))
end
