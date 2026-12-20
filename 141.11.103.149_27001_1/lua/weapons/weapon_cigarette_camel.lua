-- oink.industries
-- lua source: lua/weapons/weapon_cigarette_camel.lua
if CLIENT then
	include('weapon_ciga/cl_init.lua')
else
	include('weapon_ciga/shared.lua')
end

function SWEP:SecondaryAttack()
end

SWEP.PrintName = "Camel"

SWEP.ViewModel = "models/oldcigshib.mdl"
SWEP.WorldModel = "models/oldcigshib.mdl"

SWEP.cigaID = 3

SWEP.cigaAccentColor = Vector(1,1,1.1)
