-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_supply_bag_ammo.lua
if SERVER then
	AddCSLuaFile()
end

SWEP.Base = "weapon_pp_supply_bag_base"
SWEP.Category = "Projet Patate"
SWEP.PrintName = "Sac de ravitaillement - Munitions"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.SupplyKind = "ammo"
SWEP.WorldModel = "models/items/arc9/ammo_middle_box.mdl"
if CLIENT then
	SWEP.SupplyPose = {
		scale = 0.62,
		hand = Vector(3, -1.5, 0),
		toOrigin = Vector(0, 0, -5.6),
		yaw = 12,
	}
end
if CLIENT and file.Exists("materials/entities/pp_cards/weapon_pp_supply_bag_ammo.png", "GAME") then
	SWEP.IconOverride = "entities/pp_cards/weapon_pp_supply_bag_ammo.png"
end

