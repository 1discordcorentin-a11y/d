-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_ammo_big.lua
AddCSLuaFile()

ENT.Type                     = "anim"
ENT.Base                     = "arc9_ammo"

ENT.PrintName                = "Caisse de munitions"
ENT.Category                 = "ARC9 - Munitions"

ENT.Spawnable                = true
ENT.Model                    = "models/items/arc9/ammo_middle_box.mdl"
ENT.ModelOptions = nil

ENT.InfiniteUse = false
ENT.OpeningAnim = false
ENT.NextUse = 0
ENT.Open = false

ENT.Supply = 6

