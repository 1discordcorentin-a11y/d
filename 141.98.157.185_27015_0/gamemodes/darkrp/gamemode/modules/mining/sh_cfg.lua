-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/sh_cfg.lua
Mining = Mining or {}

Mining.Ores = {
    Bronze = 0,
    Silver = 1,
    Gold = 2,
    Platinum = 3
}

Mining.Prices = {
    [Mining.Ores.Bronze] = 500,
    [Mining.Ores.Silver] = 900,
    [Mining.Ores.Gold] = 1900,
    [Mining.Ores.Platinum] = 8500
}

Mining.Translations = {
    [Mining.Ores.Bronze] = "bronze",
    [Mining.Ores.Silver] = "silver",
    [Mining.Ores.Gold] = "gold",
    [Mining.Ores.Platinum] = "platinum"
}

Mining.MessageID = Cloud.Message.Register(Color(0, 150, 255), "Mining")
DarkRP.AddNotifyType("Mining", Color(0, 150, 255))

local pricePerLevel = 100000
function Mining.GetLevelPrice(level)
    return level == 0 and pricePerLevel or pricePerLevel * level
end

function Mining.MeetsOreRequirements(ores, requirements)
    for i=0, 3 do
        if ores[i] < requirements[i] then
            return false
        end
    end
    return true 
end

local mdl = "models/cg/mine_shaft/ore_chunk.mdl"
Mining.OreItems = {
	["bronze_ore"] = {model="models/cg/mine_shaft/item_bronze_ore.mdl", name="Bronze Ore", price=500, rarity=Loot.COMMON},
	["copper_ore"] = {model="models/cg/mine_shaft/item_copper_ore.mdl", name="Copper Ore", price=750, rarity=Loot.COMMON},
	["coal_ore"] = {model="models/cg/mine_shaft/item_coal_ore.mdl", name="Coal", price=600, rarity=Loot.COMMON},
	["silver_ore"] = {model="models/cg/mine_shaft/item_silver_ore.mdl", name="Silver Ore", price=1000, rarity=Loot.UNCOMMON},
	["gold_ore"] = {model="models/cg/mine_shaft/item_gold_ore.mdl", name="Gold Ore", price=2800, rarity=Loot.RARE},
	["mythril_ore"] = {model="models/cg/mine_shaft/item_mythril_ore.mdl", name="Mythril Ore", price=3600, rarity=Loot.RARE},
	["platinum_ore"] = {model="models/cg/mine_shaft/item_platinum_ore.mdl", name="Platinum Ore", price=13000, rarity=Loot.EPIC},
	["emerald_ore"] = {model="models/cg/mine_shaft/item_emerald_ore.mdl", name="Emerald Ore", price=16000, rarity=Loot.EPIC},
}

local item = { 
	Name = "Ore",
	Description = "Ore",
	Class = "ore",
	Model = mdl,
	Stackable = true,
	MaxStack = 60,
	Entity = "ore", 
	CanUse = false,
	Tag = "ore",
	Base = "base_commodity",
	Variations = Mining.OreItems,
	ShouldSave = true 
}
Inventory.RegisterItem(item)

Mining.LootTable = table.Copy(Loot.EmptyTable)
for class, v in pairs(Mining.OreItems) do
	table.insert(Mining.LootTable[v.rarity], {entity=item.Entity, class=class})
end

local url = "https://cloud-gaming.co.uk/darkrp/skills/"
local SHARED = true
local skills = {
    ["mining_rarity"] = {
        title = "Mining Luck",
        desc = "Increases chance of mining more rare items.",
        price = 75,
        icon = url .. "507" .. ".png",
        category = "mining",
        hook = "Loot.ChanceOffset",
		shouldReturn = true,
        hookFunc = function(ply, type, num) 
			if type == 'ore' then
				return num
			end
        end,
        increment = 5,
        tiers = {
            [1] = 5,
            [2] = 10,
            [3] = 15 
        },
        realm = SERVER
    },
	["double_ore"] = {
        title = "Double Ore",
        desc = "Adds a chance to get double ores.",
        price = 75,
        icon = url .. "514" .. ".png",
        category = "mining",
        hook = "Loot.Amount",
        hookFunc = function(ply, type, num) 
			if type == 'ore' && math.random(1, num) == 1 then 
				return 2
			end 
		end,
        increment = 25,
		shouldReturn = true,
        tiers = {
            [1] = 4,
            [2] = 3,
            [3] = 2,
            [4] = 1 
        },
        realm = SERVER
    },
	["ore_auto_collect"] = {
        title = "Auto Collect Ores",
        desc = "Auto collect ores into inventory when mining.",
        price = 125,
        icon = url .. "311" .. ".png",
        category = "mining",
        hook = "Loot.AutoCollect",
        hookFunc = function(ply, type) 
			if type == 'ore' then
				return true
			end
		end,
		shouldReturn = true,
        realm = SERVER
    },
}
for id, tbl in pairs(skills) do
	Cloud.Skills.Register(id, tbl)
end

local challenges = {
	["mine_150_ores"] = {
        hook = "Loot.Complete",
        name = "Mine %s ores.",
        reward = 10,
        tiers = {
            [1] = 150,
            [2] = 300,
            [3] = 750,
            [4] = 1000,
            [5] = 1500
        },
		customCheck = function(ply, item, type) return type == 'ore' end,
		category = "Mining",
        goal = 150
    },
	["mine_rare_ores"] = {
        hook = "Loot.Complete",
        name = "Mine %s epic ores.",
        reward = 30,
		tiers = {
            [1] = 50,
            [2] = 150,
            [3] = 300,
        },
		customCheck = function(ply, item, type) return type == 'ore' && item.Rarity == Loot.EPIC end,
		category = "Mining",
        goal = 100
    },
}
for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 

Crafting.RegisterRecipe("weapon_emp", {
    ["junk"] = 5,
    ["carbon"] = 1,
    ["microchip"] = 5,
    ["bronze_ore"] = 10,
    ["silver_ore"] = 10,
    ["emerald_ore"] = 3,
    ["platinum_ore"] = 5,
}, "EMP Nade", "A grenade that breaks multiple fading doors.", "spawned_weapon", "weapon_emp", "models/weapons/W_grenade.mdl", "Weapons")

Crafting.RegisterRecipe("bb_css_c4", {
    ["junk"] = 10,
    ["plastic"] = 5,
    ["microchip"] = 3,
    ["silver_ore"] = 15,
    ["emerald_ore"] = 7,
    ["platinum_ore"] = 10,
    ["arapaima_fish"] = 1,
}, "C4", "Goes boom BOOM.", "spawned_weapon", "bb_css_c4", "models/weapons/w_c4.mdl", "Weapons")

Crafting.RegisterRecipe("m9k_nitro", {
    ["junk"] = 7,
    ["plastic"] = 7,
    ["nitric_acid"] = 3,
    ["silver_ore"] = 10,
    ["emerald_ore"] = 3,
}, "Nitroglycerin", "Serious explosion on impact.", "spawned_weapon", "m9k_nitro", "models/weapons/w_nitro.mdl", "Weapons")

Crafting.RegisterRecipe("m9k_rpg7", {
    ["junk"] = 20,
    ["plastic"] = 5,
    ["copper_ore"] = 15,
    ["gold_ore"] = 15,
    ["mythril_ore"] = 15,
    ["platinum_ore"] = 10,
    ["emerald_ore"] = 8,
}, "RPG-7", "Fires rockets.", "spawned_weapon", "m9k_rpg7", "models/weapons/w_rl7.mdl", "Weapons")
