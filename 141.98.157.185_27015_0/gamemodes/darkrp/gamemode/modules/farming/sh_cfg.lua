-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/farming/sh_cfg.lua
Farming = Farming or {} 

local mdl = "models/props_foliage/mall_bigleaves_plant03_dirt.mdl"
local mdl_berry = "models/props/de_inferno/largebush01.mdl"
Farming.Plants = {
	["wheat_plant"] = {model=mdl, scale=0.4, name="Wheat Plant", color=Inventory.RarityColors[Loot.COMMON], price=800, rarity=Loot.COMMON},
	["potato_plant"] = {model=mdl, scale=0.4, name="Potato Plant", color=Inventory.RarityColors[Loot.COMMON], price=950, rarity=Loot.COMMON},
	["rice_plant"] = {model=mdl, scale=0.4, name="Rice Plant", color=Inventory.RarityColors[Loot.UNCOMMON], price=1300, rarity=Loot.UNCOMMON},
	["sugar_plant"] = {model=mdl, scale=0.4, name="Sugar Cane", color=Inventory.RarityColors[Loot.RARE], price=2300, rarity=Loot.UNCOMMON},
	["cranberries"] = {model=mdl_berry, name="Cranberries", color=Color(128, 0, 128), price=4200, rarity=Loot.RARE},
	["raspberries"] = {model=mdl_berry, name="Raspberries", color=Color(128, 0, 128), price=6000, rarity=Loot.RARE},
	["goji_berries"] = {model=mdl_berry, name="Goji Berries", color=Inventory.RarityColors[Loot.EPIC], price=19500, rarity=Loot.EPIC},
	["acai_berries"] = {model=mdl_berry, name="Acai Berries", color=Color(0, 255, 0), price=20000, rarity=Loot.EPIC},

	//Area
	["mutated_plant"] = {model=mdl, scale=0.4, name="Mutated Plant", color=Color(255, 145, 055), price=16000, rarity=Loot.RARE, limited_area=true},
}

// slugs? biproducts etc
// different areas, sail to get spices
// mutated plants in sewer
// underwater plants

/*
DONE:
- spawn plants in diff areas
- farming swep
- add buyer
- add potion item + swep
- block usage while using swep
- skills and challenges
- skill to auto collect mining/farming items
- add brews
- add crafting recipes
- buff crypto router

TODO:
- increase crafting cost since less items required now

*/

local item = { 
	Name = "Plant",
	Description = "Plant",
	Class = "plant",
	Model = mdl,
	Stackable = true,
	MaxStack = 30,
	Entity = "plant", 
	CanUse = false,
	Tag = "plant",
	Base = "base_commodity",
	Variations = Farming.Plants,
	ShouldSave = true 
}
Inventory.RegisterItem(item)

local slug = { 
	Name = "Mutated Slug",
	Description = "Mutated ugly ass slug",
	Class = "slug",
	Model = "models/weapons/w_bugbait.mdl",
	Stackable = true,
	MaxStack = 5,
	Entity = "slug", 
	Rarity = Loot.UNCOMMON,
	CanUse = false,
	Tag = "slug",
	Base = "base_commodity",
	ShouldSave = true 
}
Inventory.RegisterItem(slug)

local skull = { 
	Name = "Skull",
	Description = "Seems fresh...",
	Class = "skull",
	Model = "models/Gibs/HGIBS.mdl",
	Stackable = false,
	Entity = "skull", 
	CanUse = false,
	Rarity = Loot.RARE,
	Tag = "skull",
	Base = "base_commodity",
	ShouldSave = true 
}
Inventory.RegisterItem(skull)

local spine = { 
	Name = "Spine",
	Description = "Broken back open crack",
	Class = "spine",
	Model = "models/Gibs/HGIBS_spine.mdl",
	Stackable = false,
	Entity = "spine", 
	Rarity = Loot.EPIC,
	CanUse = false,
	Tag = "spine",
	Base = "base_commodity",
	ShouldSave = true 
}
Inventory.RegisterItem(spine)

Farming.LootTable = {
	[Loot.COMMON] = {
		{entity="wood_chip"},
	},
	[Loot.UNCOMMON] = {
		{entity="slug"},
	},
	[Loot.RARE] = {
		{entity="skull"},
	},
	[Loot.EPIC] = {
		{entity="weed"},
		{entity="spine"},
	}
}

for class, v in pairs(Farming.Plants) do
	if v.limited_area then continue end
	table.insert(Farming.LootTable[v.rarity], {entity=item.Entity, class=class})
end

local mutant_head = { 
	Name = "Mutant Brain",
	Description = "Minimal brain cells",
	Class = "mutant_brain",
	Model = "models/Gibs/Antlion_gib_Large_2.mdl",
	Stackable = false,
	Entity = "mutant_brain", 
	Rarity = Loot.EPIC,
	CanUse = false,
	Tag = "mutant_brain",
	Base = "base_commodity",
	ShouldSave = true 
}
Inventory.RegisterItem(mutant_head)

Farming.LootTableUnderground = table.Copy(Farming.LootTable)
table.insert(Farming.LootTableUnderground[Loot.EPIC], {entity="mutant_brain"})
table.insert(Farming.LootTableUnderground[Loot.EPIC], {entity="plant", class="mutated_plant"})

local url = "https://cloud-gaming.co.uk/darkrp/skills/"
local SHARED = true
local skills = {
    ["farming_rarity"] = {
        title = "Farming Luck",
        desc = "Increases chance of farming more rare items.",
        price = 75,
        icon = url .. "411" .. ".png",
        category = "farming",
        hook = "Loot.ChanceOffset",
		shouldReturn = true,
        hookFunc = function(ply, type, num) 
			if type == 'plant' then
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
	["double_plant"] = {
        title = "Double Plant",
        desc = "Adds a chance to get double plants.",
        price = 75,
        icon = url .. "505" .. ".png",
        category = "farming",
        hook = "Loot.Amount",
        hookFunc = function(ply, type, num) 
			if type == 'plant' && math.random(1, num) == 1 then 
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
	["plant_auto_collect"] = {
        title = "Auto Collect Plants",
        desc = "Auto collect plants into inventory when farming.",
        price = 125,
        icon = url .. "311" .. ".png",
        category = "farming",
        hook = "Loot.AutoCollect",
        hookFunc = function(ply, type) 
			if type == 'plant' then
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
	["harvest_150_plants"] = {
        hook = "Loot.Complete",
        name = "Harvest %s plants.",
        reward = 10,
        tiers = {
            [1] = 150,
            [2] = 300,
            [3] = 750,
            [4] = 1000,
            [5] = 1500
        },
		customCheck = function(ply, item, type) return type == 'plant' end,
		category = "Farming",
        goal = 150
    },
	["harvest_rare_plants"] = {
        hook = "Loot.Complete",
        name = "Harvest %s epic plants.",
        reward = 30,
		tiers = {
            [1] = 50,
            [2] = 150,
            [3] = 300,
        },
		customCheck = function(ply, item, type) return type == 'plant' && item.Rarity == Loot.EPIC end,
		category = "Farming",
        goal = 100
    },
}
for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
