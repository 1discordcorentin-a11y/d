-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_mining.lua
AddCSLuaFile()
ENT.PrintName = "NPC Mining"
ENT.Author = "roast"
ENT.Base = "npc_buyer_base"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Name = "Mining"
ENT.Model = "models/Humans/Group01/male_03.mdl"
ENT.Tag = "ore"

ENT.SWEP = {
	name = "Pickaxe",
	class = "pickaxe",
	price = 1000
}

function ENT:GetSellItems()
	return Mining.OreItems || {}
end

if SERVER then
	function ENT:AcceptInput(name, activator, caller)
		if name ~= "Use" or not IsValid(caller) or not caller:IsPlayer() then return end
		if caller.NPCNextUse and caller.NPCNextUse > CurTime() then return end
		caller.NPCNextUse = CurTime() + 1
		Mining.Levels.SendMenu(caller, self)
	end

	Cloud.NPC.Register("mining", Vector(3758, 1151, -515), Angle(0, 90, 0))

	local SPOTS = {
		[Cloud.MapName] = {Vector(-5150, -5985, -195), Angle(0, 225, 0)},
	}

	local spot = SPOTS[game.GetMap()]
	if spot then
		Cloud.NPC.Register("mining", spot[1], spot[2])
	end
end
