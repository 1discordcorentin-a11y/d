-- oink.industries
-- lua source: lua/entities/q3_pickup_grenadelauncher.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Grenade Launcher"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Contact = ""
ENT.Purpose = ""
ENT.Instructions = ""
ENT.Spawnable = true
ENT.AdminOnly = true

if CLIENT then return end

ENT.WeapName = "weapon_q3_grenadelauncher"
ENT.AmmoType = "Grenade"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 50
ENT.model = "models/weapons/w_q3_grenadelauncher.mdl"
