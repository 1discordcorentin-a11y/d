-- oink.industries
-- lua source: lua/entities/q3_ammo_shells.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Shells"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Shotgun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_shotgun_ammo", "q3_ammo_shells")

if CLIENT then return end

ENT.AmmoType = "Buckshot"
ENT.AmmoAmount = 5
ENT.MaxAmmo = 50
ENT.ModelSkin = 1
