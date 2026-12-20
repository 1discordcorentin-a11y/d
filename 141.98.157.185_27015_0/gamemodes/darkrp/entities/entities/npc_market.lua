-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_market.lua
AddCSLuaFile()
ENT.PrintName = "NPC Market"
ENT.Author = "roast"
ENT.Base = "npc_buyer_base"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Name = "Market"
ENT.Model = "models/monk.mdl"
ENT.Tag = "resource"

local items = {
	["copper_wire"] = {model="models/props/de_prodigy/spoolwire.mdl", name="Copper Wire", price=3200, rarity=Loot.UNCOMMON},
	["tinned_tuna"] = {model="models/props_junk/garbage_metalcan001a.mdl", name="Tinned Tuna", price=20000, rarity=Loot.RARE},
	["golden_shark"] = {model="models/tsbb/fishes/great_white_shark.mdl", name="Golden Shark", price=525000, rarity=Loot.EPIC},
}

function ENT:GetSellItems()
	return items
end

if SERVER then
	local SPOTS = {
		[Cloud.MapName] = {Vector(1470, -1196, -195), Angle(0, 270, 0)},
	}
	local spot = SPOTS[game.GetMap()]
	if spot then
		Cloud.NPC.Register("market", spot[1], spot[2])
	end
end
