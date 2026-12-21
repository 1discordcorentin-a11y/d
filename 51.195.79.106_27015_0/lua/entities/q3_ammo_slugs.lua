-- oink.industries
-- lua source: lua/entities/q3_ammo_slugs.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_ammo_base"
ENT.PrintName = "Slugs"
ENT.Category = "Quake 3 Ammo"
ENT.Author = "Upset"
ENT.Information = "Ammo for Railgun\nRespawn time: 40 seconds"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_railgun_ammo", "q3_ammo_slugs")

if CLIENT then return end

ENT.AmmoType = "StriderMinigun"
ENT.AmmoAmount = 5
ENT.MaxAmmo = 50
ENT.ModelSkin = 5
