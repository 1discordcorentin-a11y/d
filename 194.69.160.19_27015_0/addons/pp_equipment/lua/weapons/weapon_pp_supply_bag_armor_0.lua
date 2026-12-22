-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_supply_bag_armor.lua
if SERVER then
	AddCSLuaFile()
end

SWEP.Base = "weapon_pp_supply_bag_base"
SWEP.Category = "Projet Patate"
SWEP.PrintName = "Sac de ravitaillement - Armure"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SupplyKind = "armor"
SWEP.WorldModel = "models/vj_base/duffle_bag.mdl"
if CLIENT then
	SWEP.SupplyPose = {
		scale = 0.56,
		hand = Vector(3, -1.7, 0),
		toOrigin = Vector(-0.3, -0.5, -12.6),
		yaw = 15,
	}
end
if CLIENT and file.Exists("materials/entities/pp_cards/weapon_pp_supply_bag_armor.png", "GAME") then
	SWEP.IconOverride = "entities/pp_cards/weapon_pp_supply_bag_armor.png"
end

