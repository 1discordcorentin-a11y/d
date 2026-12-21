-- oink.industries
-- lua source: lua/entities/q3_ammo_mines.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Proximity Mines"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Prox Launcher\nRespawn time: 40 seconds"
ENT.Spawnable = false
ENT.AdminOnly = true

if CLIENT then return end

ENT.AmmoType = "q3_mines"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 50
ENT.ModelSkin = 11
