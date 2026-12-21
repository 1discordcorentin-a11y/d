-- oink.industries
-- lua source: lua/entities/q3_pickup_plasmagun.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "q3_pickup_base"
ENT.PrintName = "Plasma Gun"
ENT.Category = "Quake 3 Weapons"
ENT.Author = "Upset"
ENT.Contact = ""
ENT.Purpose = ""
ENT.Instructions = ""
ENT.Spawnable = true
ENT.AdminOnly = true

if CLIENT then return end

ENT.WeapName = "weapon_q3_plasmagun"
ENT.AmmoType = "AR2"
ENT.AmmoAmount = 50
ENT.MaxAmmo = 200
ENT.model = "models/weapons/w_q3_plasmagun.mdl"
