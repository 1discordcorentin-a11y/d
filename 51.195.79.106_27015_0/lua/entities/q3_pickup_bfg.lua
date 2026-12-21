-- oink.industries
-- lua source: lua/entities/q3_pickup_bfg.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "BFG10K"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Spawnable = true
ENT.AdminOnly = true

scripted_ents.Alias("q3_pickup_bfg10k", "q3_pickup_bfg")

if CLIENT then return end

ENT.WeapName = "weapon_q3_bfg10k"
ENT.AmmoType = "CombineCannon"
ENT.AmmoAmount = 10
ENT.MaxAmmo = 50
ENT.model = "models/weapons/w_q3_bfg10k.mdl"
