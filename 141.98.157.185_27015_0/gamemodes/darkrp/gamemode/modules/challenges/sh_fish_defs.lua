-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/challenges/sh_fish_defs.lua
-- Per-species fish (class keys match Fishing.AllFish in fishing/sh_cfg.lua).
local _CH_GF_COMMON = { daily = 15, weekly = 50, monthly = 150 }
local _CH_GF_UNCOMMON = { daily = 10, weekly = 35, monthly = 100 }
local _CH_GF_RARE = { daily = 5, weekly = 20, monthly = 60 }
local _CH_GF_EPIC = { daily = 2, weekly = 8, monthly = 25 }

Challenges.DEFS_DEFAULT["fish_caught_river_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch River Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "river_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_river_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell River Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "river_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_piranha_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Piranha Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "piranha_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_piranha_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Piranha Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "piranha_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_cat_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Cat Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "cat_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_cat_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Cat Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "cat_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_lung_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Lung Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "lung_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_lung_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Lung Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "lung_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_COMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_gold_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Gold Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "gold_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_gold_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Gold Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "gold_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_surgeon_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Surgeon Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "surgeon_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_surgeon_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Surgeon Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "surgeon_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_tiger_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Tiger Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "tiger_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_tiger_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Tiger Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "tiger_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_trout_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Trout Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "trout_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_trout_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Trout Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "trout_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_pike_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Pike Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "pike_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_pike_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Pike Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "pike_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_gar_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Aligator Gar",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "gar_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_sold_gar_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Aligator Gar",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "gar_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_UNCOMMON,
}

Challenges.DEFS_DEFAULT["fish_caught_cod_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Cod Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "cod_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_cod_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Cod Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "cod_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_angler_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Angler Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "angler_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_angler_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Angler Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "angler_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_parrot_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Parrot Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "parrot_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_parrot_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Parrot Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "parrot_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_barracuda_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Barracuda Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "barracuda_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_barracuda_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Barracuda Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "barracuda_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_snapper_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Snapper Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "snapper_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_snapper_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Snapper Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "snapper_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_tuna_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Tuna Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "tuna_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_tuna_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Tuna Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "tuna_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_arapaima_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Arapaima",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "arapaima_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_sold_arapaima_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Arapaima",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "arapaima_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_RARE,
}

Challenges.DEFS_DEFAULT["fish_caught_grouper_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Grouper Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "grouper_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_grouper_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Grouper Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "grouper_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_caught_minnow_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Minnow Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "minnow_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_minnow_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Minnow Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "minnow_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_caught_marlin_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Blue Marlin",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "marlin_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_marlin_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Blue Marlin",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "marlin_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_caught_salmon_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Salmon Fish",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "salmon_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_salmon_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Salmon Fish",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "salmon_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_caught_hammerhead_fish"] = {
	hook = "Fishing.Caught",
	title = "Catch Hammerhead Shark",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "hammerhead_fish"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_hammerhead_fish"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Hammerhead Shark",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "hammerhead_fish"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_caught_great_white"] = {
	hook = "Fishing.Caught",
	title = "Catch Great White Shark",
	customCheck = function(ply, lootEnt)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		if not IsValid(lootEnt) or not lootEnt.Item then return false end
		local it = lootEnt.Item
		local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
		if tostring(entKey or "") ~= "fish" then return false end
		return tostring(it.Class or "") == "great_white"
	end,
	customProgress = function()
		return 1
	end,
	goal = _CH_GF_EPIC,
}

Challenges.DEFS_DEFAULT["fish_sold_great_white"] = {
	hook = "Cloud.BuyerSold",
	title = "Sell Great White Shark",
	customCheck = function(ply, _npcName, tag, class)
		return IsValid(ply) and ply:IsPlayer() and tostring(tag or "") == "fish" and tostring(class or "") == "great_white"
	end,
	customProgress = function(_ply, _npcName, _tag, _class, amount)
		return math.max(0, tonumber(amount) or 0)
	end,
	goal = _CH_GF_EPIC,
}


