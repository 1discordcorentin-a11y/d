-- oink.industries
-- lua source: lua/entities/q3_ammo_belt.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Chaingun Belt"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Chaingun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_chaingun_ammo", "q3_ammo_belt")

if CLIENT then return end

ENT.AmmoType = "q3_chaingun"
ENT.AmmoAmount = 100
ENT.MaxAmmo = 200
ENT.ModelSkin = 10
