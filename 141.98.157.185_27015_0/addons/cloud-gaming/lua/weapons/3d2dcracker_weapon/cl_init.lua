-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/3d2dcracker_weapon/cl_init.lua
include('shared.lua')

SWEP.PrintName = "Keypad Cracker"
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.DownAngle = Angle(-10, 0, 0)
SWEP.LowerPercent = 1
SWEP.SwayScale = 0

function SWEP:DrawHUD()
end
