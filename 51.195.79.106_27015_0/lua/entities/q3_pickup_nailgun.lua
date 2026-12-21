-- oink.industries
-- lua source: lua/entities/q3_pickup_nailgun.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Nailgun"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Information = "Quake III Team Arena respawnable pickup item"
ENT.Spawnable = true
ENT.AdminOnly = true

if CLIENT then return end

ENT.WeapName = "weapon_q3_nailgun"
ENT.AmmoType = "q3_nails"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 25
ENT.model = "models/weapons/w_q3_nailgun.mdl"
