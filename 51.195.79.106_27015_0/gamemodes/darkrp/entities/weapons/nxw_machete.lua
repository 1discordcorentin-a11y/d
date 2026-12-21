-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_machete.lua
AddCSLuaFile()

SWEP.Base = "nxw_base_melee"
SWEP.PrintName = "Machete"
SWEP.Slot = 0
SWEP.Category  = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.080016
SWEP.ViewModel = Model("models/weapons/view/misc/machete_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_machete.mdl")
SWEP.ViewModelFOV = 55

SWEP.Offset = { --Procedural world model animation, defaulted for CS:S purposes.
	Pos = {
		Up = -0.5,
		Right = 1.4,
		Forward = 2.5,
	},
	Ang = {
		Up = 180,
		Right = 0,
		Forward = 180
	},
	Scale = 2
}

SWEP.PrimarySequences = {"slash1", "slash2"}
SWEP.PrimaryDamage = {30, 35}
SWEP.SecondarySequences = {"overhead"}
SWEP.SecondaryDamage = {40, 45}

