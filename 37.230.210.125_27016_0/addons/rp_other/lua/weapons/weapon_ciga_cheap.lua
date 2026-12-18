-- oink.industries
-- lua source: addons/rp_other/lua/weapons/weapon_ciga_cheap.lua

-- Cigarette SWEP by Mordestein (based on Vape SWEP by Swamp Onions)

if CLIENT then
	include('weapon_ciga/cl_init.lua')
else
	include('weapon_ciga/shared.lua')
end

SWEP.PrintName = "Belomorkanal"

SWEP.Instructions = "LMB: deshevo kurit"

SWEP.cigaID = 3

SWEP.cigaAccentColor = Vector(1,1,1.1)

