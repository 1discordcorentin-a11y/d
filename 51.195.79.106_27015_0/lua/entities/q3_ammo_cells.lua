-- oink.industries
-- lua source: lua/entities/q3_ammo_cells.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "Cells"
ENT.Base = "q3_pickup_ammo_base"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Plasmagun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_plasma_ammo", "q3_ammo_cells")

if CLIENT then return end

ENT.AmmoType = "AR2"
ENT.AmmoAmount = 30
ENT.MaxAmmo = 200
ENT.ModelSkin = 6
