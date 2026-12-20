-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_farming.lua
AddCSLuaFile()
ENT.PrintName = "NPC Farming"
ENT.Author = "roast"
ENT.Base = "npc_buyer_base"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Name = "Farming"
ENT.Model = "models/Humans/Group01/male_03.mdl"
ENT.Tag = "plant"
ENT.SWEP = {
	name = "Farming Hoe",
	class = "hoe",
	price = 1500
}

function ENT:GetSellItems()
	return Farming.Plants || {}
end

if SERVER then
	Cloud.NPC.Register("farming", Vector(6283.093750, 2249, -205.593750), Angle(0, -87.473, 0), 'Above Ground')
end
