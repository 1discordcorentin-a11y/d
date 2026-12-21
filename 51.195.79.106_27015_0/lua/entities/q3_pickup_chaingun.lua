-- oink.industries
-- lua source: lua/entities/q3_pickup_chaingun.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Chaingun"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Information = "Quake III Team Arena respawnable pickup item"
ENT.Spawnable = true
ENT.AdminOnly = true

if CLIENT then return end

ENT.WeapName = "weapon_q3_chaingun"
ENT.AmmoType = "q3_chaingun"
ENT.AmmoAmount = 100
ENT.MaxAmmo = 200
ENT.model = "models/weapons/w_q3_vulcan.mdl"
