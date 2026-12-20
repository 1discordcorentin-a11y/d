-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/health_charger.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "recharger"
ENT.PrintName = "Health Recharger"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Spawnable = true

ENT.Name = "Health"
ENT.Color = Color(82, 0, 0)
ENT.BarColor = Color(255, 0, 0)
ENT.SetFunction = function(amount) return function(ply) ply:SetHealth(ply:Health() + amount) end end
ENT.GetFunction = function() return function(ply) return ply:Health() end end
