-- oink.industries
-- lua source: lua/entities/q3_ammo_lightning.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName= "Lightning"
ENT.Base = "q3_pickup_ammo_base"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Lightning Gun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_light_ammo", "q3_ammo_lightning")

if CLIENT then return end

ENT.AmmoType = "GaussEnergy"
ENT.AmmoAmount = 50
ENT.MaxAmmo = 200
ENT.ModelSkin = 4
