-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_fishing.lua
AddCSLuaFile()
ENT.PrintName = "NPC Fishing"
ENT.Author = "roast"
ENT.Base = "npc_buyer_base"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Name = "Fishing"
ENT.Model = "models/Humans/Group01/male_03.mdl"
ENT.Tag = "fish"
ENT.SWEP = {
	name = "Rod",
	class = "fishing_rod",
	price = 1000
}

function ENT:GetSellItems()
	return Fishing.AllFish || {}
end

if SERVER then
	Cloud.NPC.Register("fishing", Vector(3241.159424, -1936.871948, -198.799622), Angle(0, -180, 0))
end
