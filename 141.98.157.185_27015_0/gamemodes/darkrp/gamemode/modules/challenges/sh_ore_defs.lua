-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/challenges/sh_ore_defs.lua
-- Per-ore sold (Cloud.BuyerSold) and mined (Loot.Complete) quests.
-- Class keys match ore tags/classes used with buyer "ore" and mining loot (see mining/sh_cfg.lua).

local _CH_ORE_BRONZE = { daily = 20, weekly = 100, monthly = 250 }
local _CH_ORE_COPPER = { daily = 15, weekly = 75, monthly = 125 }
local _CH_ORE_SILVER = { daily = 10, weekly = 50, monthly = 100 }
local _CH_ORE_GOLD = { daily = 5, weekly = 25, monthly = 50 }
local _CH_ORE_MYTHRIL = { daily = 3, weekly = 15, monthly = 30 }
local _CH_ORE_PLATINUM = { daily = 2, weekly = 10, monthly = 20 }
local _CH_ORE_EMERALD = { daily = 1, weekly = 5, monthly = 10 }

Challenges.DEFS_DEFAULT["bronze_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Bronze ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "bronze_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_BRONZE,
}

Challenges.DEFS_DEFAULT["copper_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Copper ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "copper_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_COPPER,
}

Challenges.DEFS_DEFAULT["silver_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Silver ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "silver_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_SILVER,
}

Challenges.DEFS_DEFAULT["gold_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Gold ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "gold_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_GOLD,
}

Challenges.DEFS_DEFAULT["mythril_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Mythril ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "mythril_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_MYTHRIL,
}

Challenges.DEFS_DEFAULT["platinum_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Platinum ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "platinum_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_PLATINUM,
}

Challenges.DEFS_DEFAULT["emerald_ore_sold"] = {
	hook = "Cloud.BuyerSold",
	title = "Emerald ore sold",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "ore" and tostring(class or "") == "emerald_ore"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_ORE_EMERALD,
}

Challenges.DEFS_DEFAULT["bronze_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine bronze ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "bronze_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_BRONZE,
}

Challenges.DEFS_DEFAULT["copper_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine copper ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "copper_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_COPPER,
}

Challenges.DEFS_DEFAULT["silver_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine silver ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "silver_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_SILVER,
}

Challenges.DEFS_DEFAULT["gold_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine gold ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "gold_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_GOLD,
}

Challenges.DEFS_DEFAULT["mythril_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine mythril ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "mythril_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_MYTHRIL,
}

Challenges.DEFS_DEFAULT["platinum_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine platinum ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "platinum_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_PLATINUM,
}

Challenges.DEFS_DEFAULT["emerald_ore_mined"] = {
	hook = "Loot.Complete",
	title = "Mine emerald ore",
	customCheck = function(ply, item, lootType)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if tostring(lootType or "") ~= "ore" then return false end
		return istable(item) and tostring(item.Class or "") == "emerald_ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = _CH_ORE_EMERALD,
}

Challenges.DEFS_DEFAULT["ores_mined"] = {
	hook = "Loot.Complete",
	title = "Mine ores",
	customCheck = function(ply, _item, lootType)
		return IsValid(ply) and ply:IsPlayer() and tostring(lootType or "") == "ore"
	end,
	customProgress = function(_ply, item, _lootType)
		if istable(item) and item.Amount then
			return math.max(0, tonumber(item.Amount) or 0)
		end
		return 1
	end,
	goal = { daily = 20, weekly = 100, monthly = 500 },
}

