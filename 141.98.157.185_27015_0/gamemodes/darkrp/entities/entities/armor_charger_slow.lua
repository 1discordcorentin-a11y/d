-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/armor_charger_slow.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "recharger"
ENT.PrintName = "Armor Recharger Slow"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true

ENT.Name = "Armor"
ENT.Color = Color(40, 40, 120)
ENT.BarColor = Color(0, 47, 255)
ENT.Cooldown = 0.5
ENT.SetFunction = function(amount) return function(ply) ply:SetArmor(ply:Armor() + amount) end end
ENT.GetFunction = function() return function(ply) return ply:Armor() end end
