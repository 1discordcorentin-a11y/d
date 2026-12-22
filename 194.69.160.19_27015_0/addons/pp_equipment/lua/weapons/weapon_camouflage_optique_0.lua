-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_camouflage_optique.lua
if SERVER then AddCSLuaFile() end
if not (PP_Camouflage and PP_Camouflage.Runtime) then include("pp/equipment/modules/camouflage/entries/pp_camouflage.lua")() end
SWEP.Base = "weapon_base"

SWEP.PrintName = "Camouflage Optique"
SWEP.Author = "Projet Patate"
SWEP.Instructions = "Clic gauche pour activer/désactiver le camouflage optique. Le camouflage est interrompu par les dégâts ou par une attaque avec une autre arme."
SWEP.Category = "Projet Patate"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.AdminOnly = true

SWEP.Primary = SWEP.Primary or {}
SWEP.Secondary = SWEP.Secondary or {}

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 1
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false

local Config = include("pp/equipment/modules/camouflage/sh_config.lua")
SWEP.TransitionDuration = Config.TransitionDuration
SWEP.CooldownDuration = Config.CooldownDuration
SWEP.PrimaryDelay = 0.25

include("pp/equipment/modules/camouflage/sh_weapon.lua")(SWEP,unpack(PP_Camouflage.Runtime))

