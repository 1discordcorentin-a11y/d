-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_supply_bag_health.lua
if SERVER then
	AddCSLuaFile()
end

SWEP.Base = "weapon_pp_supply_bag_base"
SWEP.Category = "Projet Patate"
SWEP.PrintName = "Sac de ravitaillement - Vie"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SupplyKind = "health"
SWEP.WorldModel = "models/simon_lsdqd/trauma_bag.mdl"
if CLIENT then
	SWEP.SupplyPose = {
		scale = 0.60,
		hand = Vector(3, -1.5, 0),
		toOrigin = Vector(0.9, -0.3, -8.6),
		yaw = 6,
	}
end
if CLIENT and file.Exists("materials/entities/pp_cards/weapon_pp_supply_bag_health.png", "GAME") then
	SWEP.IconOverride = "entities/pp_cards/weapon_pp_supply_bag_health.png"
end

