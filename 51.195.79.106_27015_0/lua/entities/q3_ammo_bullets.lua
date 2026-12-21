-- oink.industries
-- lua source: lua/entities/q3_ammo_bullets.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "Bullets"
ENT.Base = "q3_pickup_ammo_base"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Machinegun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_machinegun_ammo", "q3_ammo_bullets")

if CLIENT then return end

ENT.AmmoType = "smg1"
ENT.AmmoAmount = 50
ENT.MaxAmmo = 200
ENT.ModelSkin = 0
