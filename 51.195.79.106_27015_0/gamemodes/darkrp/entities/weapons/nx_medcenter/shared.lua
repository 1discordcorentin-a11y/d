-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_medcenter/shared.lua
game.AddAmmoType{
	name = "energy",
	dmgtype = DMG_SHOCK,
	force = 100,
	maxcarry = 1000,
	plydmg = 5,
	npcdmg = 5
}

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.PrintName = DarkRP.getPhrase("nx_medcenter")
SWEP.Author = "grinchfox"
SWEP.Slot = 1
SWEP.SlotPos = nil
SWEP.HoldType = "duel"
SWEP.UseHands = true
SWEP.ViewModel = "models/grinchfox/weapons/c_medcenter.mdl"
SWEP.WorldModel = "models/grinchfox/weapons/w_medcenter.mdl"
SWEP.Category = "Blue (Utility)"

SWEP.Primary = {
	ClipSize = 1000, -- 1k mA
	DefaultClip = 1000,
	Automatic = true,
	Ammo = "energy"
}

SWEP.Secondary = {
	ClipSize = -1,
	DefaultClip = -1,
	Automatic = false,
	Ammo = "none"
}

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModelFOV = 65

SWEP.primaryAttackDelay = 1.5
SWEP.primaryAttackDown = 5

SWEP.target_radius = 256
SWEP.target_detect_radius = 512

SWEP.bone_detection_time = 3
SWEP.bone_detection_time_jitter = 0

SWEP.bone_repair_cost = 5
SWEP.bone_repair_amt = 10

SWEP.bone_names = {
--	["ValveBiped.Bip01_L_Quadricep"] = "stat_bone_left_quadricep",
--	["ValveBiped.Bip01_R_Quadricep"] = "stat_bone_right_quadricep",
	["ValveBiped.Bip01_L_Calf"] = "stat_bone_left_knee",
	["ValveBiped.Bip01_R_Calf"] = "stat_bone_right_knee",
--	["ValveBiped.Bip01_L_Shin"] = "stat_bone_left_shin",
--	["ValveBiped.Bip01_R_Shin"] = "stat_bone_right_shin",
--	["ValveBiped.Bip01_L_Ankle"] = "stat_bone_left_ankle",
--	["ValveBiped.Bip01_R_Ankle"] = "stat_bone_right_ankle",
	["ValveBiped.Bip01_L_Foot"] = "stat_bone_left_foot",
	["ValveBiped.Bip01_R_Foot"] = "stat_bone_right_foot",
	["ValveBiped.Bip01_L_Toe0"] = "stat_bone_left_toe",
	["ValveBiped.Bip01_R_Toe0"] = "stat_bone_right_toe"
}

SWEP.modes = {
	"medcenter_mode_heal",
	"medcenter_mode_bones"
	--"medcenter_mode_desease"
}

function SWEP:SetupDataTables()
	self:NetworkVar( "Int", 0, "HealMode" )
	self:NetworkVar( "Int", 1, "EnergyLevel" )
	self:NetworkVar( "Float", 0, "BoneDetectStart" )
	self:NetworkVar( "Float", 1, "BoneDetectEnd" )
end

