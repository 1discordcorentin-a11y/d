-- oink.industries
-- lua source: lua/entities/q3_ammo_nails.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Nails"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Nailgun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

if CLIENT then return end

ENT.AmmoType = "q3_nails"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 25
ENT.ModelSkin = 8
