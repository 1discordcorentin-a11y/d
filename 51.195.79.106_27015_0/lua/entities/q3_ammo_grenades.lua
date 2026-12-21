-- oink.industries
-- lua source: lua/entities/q3_ammo_grenades.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Grenades"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Grenade Launcher\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_grenade_ammo", "q3_ammo_grenades")

if CLIENT then return end

ENT.AmmoType = "Grenade"
ENT.AmmoAmount = 5
ENT.MaxAmmo = 50
ENT.ModelSkin = 2
