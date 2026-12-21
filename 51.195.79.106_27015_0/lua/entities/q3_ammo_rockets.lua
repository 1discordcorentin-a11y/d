-- oink.industries
-- lua source: lua/entities/q3_ammo_rockets.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Rockets"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Rocket Launcher\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_rocket_ammo", "q3_ammo_rockets")

if CLIENT then return end

ENT.AmmoType = "RPG_Round"
ENT.AmmoAmount = 5
ENT.MaxAmmo = 50
ENT.ModelSkin = 3
