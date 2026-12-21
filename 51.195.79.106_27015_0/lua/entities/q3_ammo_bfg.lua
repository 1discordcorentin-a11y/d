-- oink.industries
-- lua source: lua/entities/q3_ammo_bfg.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Bfg Ammo"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for BFG10K\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_bfg_ammo", "q3_ammo_bfg")

if CLIENT then return end

ENT.AmmoType = "CombineCannon"
ENT.AmmoAmount = 5
ENT.MaxAmmo = 50
ENT.ModelSkin = 7
