-- oink.industries
-- lua source: addons/vapes/lua/weapons/weapon_vape_cheetos.lua
-- weapon_vape_golden.lua
-- Defines a vape with gold accent and shaded tank

-- Vape SWEP by Swamp Onions - http://steamcommunity.com/id/swamponions/

if CLIENT then
	include('weapon_vape/cl_init.lua')
else
	include('weapon_vape/shared.lua')
end

SWEP.PrintName = "Cheetos Vape"
SWEP.VapeID = 21

SWEP.Instructions = "LMB: Rip Fat Clouds\n (Hold and release)\nRMB & Reload: Play Sounds\n\nAn elegant, golden vape for the classy cloud chaser."

SWEP.VapeAccentColor = Vector(0.5,0.5,0.5)
SWEP.VapeTankColor = Vector(0.1,0.1,0.1)
