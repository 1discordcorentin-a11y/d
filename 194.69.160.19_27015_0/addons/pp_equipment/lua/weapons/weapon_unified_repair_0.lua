-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_unified_repair.lua
if SERVER then
    AddCSLuaFile()
end

SWEP.Category               = "Projet Patate"
SWEP.PrintName              = "Outil multifonction"
SWEP.Author                 = "Projet Patate"
SWEP.Purpose                = "Réparer les véhicules LVS, Glide et l'armure des joueurs."
SWEP.Instructions           = "Maintenir le tir primaire pour réparer. Répare les PV et les modules LVS simultanément."

SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true
SWEP.AdminOnly              = true

local LVS_VIEW_MODEL        = "models/weapons/c_repairlvs.mdl"
local LVS_WORLD_MODEL       = "models/weapons/w_repairlvs.mdl"
local FALLBACK_VIEW_MODEL   = "models/weapons/c_stunstick.mdl"
local FALLBACK_WORLD_MODEL  = "models/weapons/w_stunbaton.mdl"
local REPAIR_LOOP_SOUND     = file.Exists("sound/lvs/weldingtorch_loop.wav", "GAME") and "lvs/weldingtorch_loop.wav" or "ambient/energy/electric_loop.wav"

SWEP.ViewModel              = util.IsValidModel(LVS_VIEW_MODEL) and LVS_VIEW_MODEL or FALLBACK_VIEW_MODEL
SWEP.WorldModel             = util.IsValidModel(LVS_WORLD_MODEL) and LVS_WORLD_MODEL or FALLBACK_WORLD_MODEL
SWEP.UseHands               = true
SWEP.HoldType               = "slam"

SWEP.Primary.ClipSize       = -1
SWEP.Primary.DefaultClip    = -1
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "none"

SWEP.Secondary.ClipSize     = -1
SWEP.Secondary.DefaultClip  = -1
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = "none"

SWEP.MaxRange               = 150

local USE_TIME_TO_OVERHEAT      = 20
local COOLDOWN_TIME_FROM_MAX    = 60
local POST_OVERHEAT_LOCKOUT     = 10
local CRITICAL_OVERHEAT_USE     = 3
local EXPLOSION_DELAY           = 2
local EXPLOSION_DAMAGE          = 20

local REPAIR = {
    PLAYER_ARMOR_MIN = 1,
    PLAYER_ARMOR_MAX = 2,

    GLIDE_CHASSIS    = 3,
    GLIDE_ENGINE     = 0.004,
    LVS_HP           = 4,
    MAX_HEAT_MULTIPLIER = 3,
}

local TARGET_NONE   = 0
local TARGET_PLAYER = 1
local TARGET_GLIDE  = 2
local TARGET_LVS    = 3

local function HasThermalMastery(ply)
    return IsValid(ply) and PP and PP.PassiveSkills
        and isfunction(PP.PassiveSkills.HasSkill)
        and PP.PassiveSkills.HasSkill(ply, "thermal_mastery") == true
end
if SERVER then AddCSLuaFile("pp/equipment/modules/repair/sh_targets.lua") end
local SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress=include("pp/equipment/modules/repair/sh_targets.lua")(TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS)
if SERVER then AddCSLuaFile("pp/equipment/modules/repair/sh_heat.lua") end
include("pp/equipment/modules/repair/sh_heat.lua")(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
if SERVER then AddCSLuaFile("pp/equipment/modules/repair/sh_repair.lua") end
include("pp/equipment/modules/repair/sh_repair.lua")(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
if SERVER then AddCSLuaFile("pp/equipment/modules/repair/sh_weapon.lua") end
include("pp/equipment/modules/repair/sh_weapon.lua")(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress)
if SERVER then AddCSLuaFile("pp/equipment/modules/repair/cl_hud.lua") end
if CLIENT then include("pp/equipment/modules/repair/cl_hud.lua")(SWEP,REPAIR_LOOP_SOUND,USE_TIME_TO_OVERHEAT,COOLDOWN_TIME_FROM_MAX,POST_OVERHEAT_LOCKOUT,CRITICAL_OVERHEAT_USE,EXPLOSION_DELAY,EXPLOSION_DAMAGE,REPAIR,HasThermalMastery,TARGET_NONE,TARGET_PLAYER,TARGET_GLIDE,TARGET_LVS,SafeNumber,SafeCall,SafeSet,IsGlideVehicle,IsLVSEntity,GetBaseLVSEntity,GetPlayerMaxArmor,GetGlideMaxChassis,GetTargetKind,GetEntityNiceName,ReadNWStringSafe,GetPlayerDisplayName,GetTargetDisplayName,GetTargetProgress) end

