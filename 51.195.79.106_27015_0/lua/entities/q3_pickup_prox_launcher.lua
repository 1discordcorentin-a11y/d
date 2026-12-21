-- oink.industries
-- lua source: lua/entities/q3_pickup_prox_launcher.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Prox Launcher"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Information = "Quake III Team Arena respawnable pickup item"
ENT.Spawnable = false
ENT.AdminOnly = true

if CLIENT then return end

ENT.WeapName = "weapon_q3_prox_launcher"
ENT.AmmoType = "q3_mines"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 50
ENT.model = "models/weapons/w_q3_prox.mdl"
