-- oink.industries
-- lua source: lua/entities/q3_pickup_lightning.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Lightning Gun"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Contact = ""
ENT.Purpose = ""
ENT.Instructions = ""
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_lightninggun", "q3_pickup_lightning")

if CLIENT then return end

ENT.WeapName = "weapon_q3_lightninggun"
ENT.AmmoType = "GaussEnergy"
ENT.AmmoAmount = 100
ENT.MaxAmmo = 200
ENT.model = "models/weapons/w_q3_lightninggun.mdl"
