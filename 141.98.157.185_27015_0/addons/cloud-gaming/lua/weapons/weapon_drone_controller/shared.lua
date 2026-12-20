-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_drone_controller/shared.lua
SWEP.PrintName = "Drone Controller"
SWEP.Author = "CG"
SWEP.Category = "Government"
SWEP.Slot = 1
SWEP.SlotPos = 8
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Weight = 1
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 80
SWEP.SwayScale = 0.1
SWEP.BobScale = 0.1
SWEP.ViewModel = "models/vondaram/c_tablet.mdl"
SWEP.WorldModel = "models/vondaram/w_tablet.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.BatteryTime = 45
SWEP.CooldownTime = 90

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Drone")
	self:NetworkVar("Bool", 0, "Piloting")
	self:NetworkVar("Float", 0, "BatteryEnd")
	self:NetworkVar("Float", 1, "CooldownEnd")
end

