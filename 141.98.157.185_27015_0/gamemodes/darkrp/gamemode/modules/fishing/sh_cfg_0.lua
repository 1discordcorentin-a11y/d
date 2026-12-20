-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/sh_cfg.lua
Fishing = Fishing || {}

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("Fishing", Color(100, 180, 255))
	DarkRP.AddNotifyType("Power", Color(235, 200, 90))
end

Fishing.Levels = {
	MaxLevel = 100,
	BaseXP = 150,
	CatchXP = {
		[Loot.COMMON] = 8,
		[Loot.UNCOMMON] = 14,
		[Loot.RARE] = 24,
		[Loot.EPIC] = 45,
		Default = 5,
	},
	AutoNetLevel = 25,
	MaxAutoNets = 1,
	TargetAtLevel1 = {
		[Loot.COMMON] = 25,
		[Loot.UNCOMMON] = 22,
		[Loot.RARE] = 18,
		[Loot.EPIC] = 14,
		[Loot.LEGENDARY] = 10,
	},
	TargetAtMaxLevel = {
		[Loot.COMMON] = 95,
		[Loot.UNCOMMON] = 90,
		[Loot.RARE] = 80,
		[Loot.EPIC] = 75,
		[Loot.LEGENDARY] = 70,
	},
	IgnoreSlotsBase = 1,
	TargetSlotsBase = 1,
	IgnoreSlotsMax = 12,
	TargetSlotsMax = 6,
	StrengthReductionMax = 12,
	CastMultiplierMax = 1.75,
	ReelMultiplierMax = 2,
	AutoNetInterval = 25,
}

function Fishing.GetXPForLevel(level)
	level = math.Clamp(math.floor(tonumber(level) || 1), 1, Fishing.Levels.MaxLevel)
	return math.floor(((level - 1) ^ 2) * Fishing.Levels.BaseXP)
end

function Fishing.GetLevelFromXP(xp)
	xp = math.max(0, math.floor(tonumber(xp) || 0))

	local level = 1
	for i = 2, Fishing.Levels.MaxLevel do
		if xp < Fishing.GetXPForLevel(i) then break end
		level = i
	end

	return level
end

function Fishing.GetLevelProgress(xp)
	local level = Fishing.GetLevelFromXP(xp)
	local current = Fishing.GetXPForLevel(level)
	local nextLevel = math.min(level + 1, Fishing.Levels.MaxLevel)
	local nextXP = Fishing.GetXPForLevel(nextLevel)

	return level, current, nextXP
end

function Fishing.GetStatsFromXP(xp)
	local level = Fishing.GetLevelFromXP(xp)
	local efficiency = math.Clamp(level, 1, Fishing.Levels.MaxLevel)

	return {
		level = level,
		efficiency = efficiency,
		strengthReduction = math.min(Fishing.Levels.StrengthReductionMax, math.floor(level * 0.12)),
		castMultiplier = math.min(Fishing.Levels.CastMultiplierMax, 1 + (level * 0.0075)),
		reelMultiplier = math.min(Fishing.Levels.ReelMultiplierMax, 1 + (level * 0.01)),
		ignoreChance = math.min(95, 35 + efficiency),
		ignoreSlots = math.min(Fishing.Levels.IgnoreSlotsMax, Fishing.Levels.IgnoreSlotsBase + math.floor(level / 10)),
		targetSlots = math.min(Fishing.Levels.TargetSlotsMax, Fishing.Levels.TargetSlotsBase + math.floor(level / 20)),
	}
end

function Fishing.GetTargetChance(level, rarity)
	level = math.Clamp(math.floor(tonumber(level) or 1), 1, Fishing.Levels.MaxLevel)
	rarity = math.Clamp(math.floor(tonumber(rarity) or Loot.COMMON), Loot.COMMON, Loot.LEGENDARY)

	local chanceAtLevel1 = Fishing.Levels.TargetAtLevel1[rarity] or 10
	local chanceAtMaxLevel = Fishing.Levels.TargetAtMaxLevel[rarity] or chanceAtLevel1
	local levelProgress = (level - 1) / math.max(1, Fishing.Levels.MaxLevel - 1)

	return math.Clamp(math.Round(chanceAtLevel1 + (chanceAtMaxLevel - chanceAtLevel1) * levelProgress), 1, 95)
end

Fishing.AllFish = {
	["river_fish"] = {model="models/props/cs_militia/fishriver01.mdl", name="River Fish", price=600, rarity=Loot.COMMON},
	["piranha_fish"] = {model="models/tsbb/fishes/piranha.mdl", name="Piranha Fish", price=700, rarity=Loot.COMMON},
	["cat_fish"] = {model="models/tsbb/fishes/catfish.mdl", name="Cat Fish", price=700, rarity=Loot.COMMON},
	["lung_fish"] = {model="models/tsbb/fishes/lungfish.mdl", name="Lung Fish", price=700, rarity=Loot.COMMON},

	["gold_fish"] = {model="models/props/de_inferno/goldfish.mdl", name="Gold Fish", price=900, rarity=Loot.UNCOMMON},
	["surgeon_fish"] = {model="models/tsbb/fishes/surgeon_fish.mdl", name="Surgeon Fish", price=1200, rarity=Loot.UNCOMMON},
	["tiger_fish"] = {model="models/tsbb/fishes/siamese_tigerfish.mdl", name="Tiger Fish", price=1000, rarity=Loot.UNCOMMON},
	["trout_fish"] = {model="models/tsbb/fishes/trout.mdl", name="Trout Fish", price=1400, rarity=Loot.UNCOMMON},

	["cod_fish"] = {model="models/tsbb/fishes/cod.mdl", name="Cod Fish", price=1900, rarity=Loot.RARE},
	["angler_fish"] = {model="models/tsbb/fishes/anglerfish.mdl", name="Angler Fish", price=2000, rarity=Loot.RARE},
	["parrot_fish"] = {model="models/tsbb/fishes/parrot_fish.mdl", name="Parrot Fish", price=2400, rarity=Loot.RARE},
	["barracuda_fish"] = {model="models/tsbb/fishes/barracuda.mdl", name="Barracuda Fish", price=3200, rarity=Loot.RARE},
	["snapper_fish"] = {model="models/tsbb/fishes/snapper.mdl", name="Snapper Fish", price=3400, rarity=Loot.RARE},
	["tuna_fish"] = {model="models/tsbb/fishes/tuna.mdl", name="Tuna Fish", price=3500, rarity=Loot.RARE},

	["grouper_fish"] = {model="models/tsbb/fishes/grouper.mdl", name="Grouper Fish", price=18000, rarity=Loot.EPIC},
	["minnow_fish"] = {model="models/tsbb/fishes/minnow.mdl", name="Minnow Fish", price=15000, rarity=Loot.EPIC},
	["marlin_fish"] = {model="models/tsbb/fishes/blue_marlin.mdl", name="Blue Marlin", price=11000, rarity=Loot.EPIC},
	["salmon_fish"] = {model="models/tsbb/fishes/sockeye_salmon2.mdl", name="Salmon Fish", price=22000, rarity=Loot.EPIC},

	// bait needed 
	["pike_fish"] = {model="models/tsbb/fishes/pike.mdl", name="Pike Fish", price=9500, rarity=Loot.UNCOMMON, bait={"cat_fish", "river_fish", "lung_fish"}},
	["gar_fish"] = {model="models/tsbb/fishes/alligator_gar.mdl", name="Aligator Gar", price=6200, rarity=Loot.UNCOMMON, bait={"cat_fish", "river_fish", "lung_fish"}},

	["arapaima_fish"] = {model="models/tsbb/fishes/arapaima.mdl", name="Arapaima", price=124000, rarity=Loot.RARE, bait={"trout_fish", "gold_fish"}},

	["hammerhead_fish"] = {model="models/tsbb/fishes/hammerhead_shark.mdl", name="Hammerhead Shark", price=242000, rarity=Loot.EPIC, bait={"tuna_fish", "snapper_fish", "cod_fish"}},
	["great_white"] = {model="models/tsbb/fishes/great_white_shark.mdl", name="Great White Shark", price=264000, rarity=Loot.EPIC, bait={"tuna_fish", "snapper_fish", "cod_fish"}},
}

Fishing.Baits = {}
function Fishing.IsValidBait(class)
	return Fishing.Baits[class]
end

function Fishing.GetBaitRequirementRows()
	local rows = {}
	for class, def in pairs(Fishing.AllFish or {}) do
		if istable(def.bait) then
			local baitLabels = {}
			for _, baitClass in ipairs(def.bait) do
				local b = Fishing.AllFish[baitClass]
				table.insert(baitLabels, b and b.name or baitClass)
			end
			table.sort(baitLabels)
			table.insert(rows, {
				fishClass = class,
				fishName = def.name or class,
				rarity = def.rarity or Loot.COMMON,
				baitText = table.concat(baitLabels, ", "),
			})
		end
	end
	table.sort(rows, function(a, b)
		if a.rarity != b.rarity then return a.rarity < b.rarity end
		return (a.fishName or "") < (b.fishName or "")
	end)
	return rows
end

function Fishing.GetSortedValidBaitFish()
	local list = {}
	for class, _ in pairs(Fishing.Baits or {}) do
		local def = Fishing.AllFish[class]
		if def then
			table.insert(list, {
				class = class,
				name = def.name or class,
				rarity = def.rarity or Loot.COMMON,
			})
		end
	end
	table.sort(list, function(a, b)
		if a.rarity != b.rarity then return a.rarity < b.rarity end
		return (a.name or "") < (b.name or "")
	end)
	return list
end

Crafting.RegisterRecipe("tinned_tuna", {
	["tuna_fish"] = 1,
	["junk"] = 1,
}, "Tinned Tuna", "Gives 10 health or can be sold to the market NPC.", "tinned_tuna", "tinned_tuna", "models/props_junk/garbage_metalcan001a.mdl", "Food")

local fish_item = {
	Name = "Fish",
	Description = "A fish caught from the ocean.",
	Class = "base_fish",
	Model = "models/props/cs_militia/fishriver01.mdl",
	Stackable = true,
	MaxStack = 5,
	Entity = "fish", 
	Tag = "fish",
	CanUse = function(self, ply)
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) then return false end
		local hasRod = wep:GetClass() == "fishing_rod" or wep.Base == "fishing_rod"
		if not hasRod then return false end
		if not Fishing.IsValidBait(self:GetClass()) then
			if SERVER then
				DarkRP.NotifyWithID(ply, "That fish cannot be used as bait.", "Fishing")
			elseif CLIENT then
				DarkRP.NotifyWithName("That fish cannot be used as bait.", "Fishing")
			end
			return false
		end
		return true
	end,
	Use = function(self, ply) Fishing.TryApplyBait(self, ply) end,
	Base = "base_commodity",
	Variations = Fishing.AllFish,
	ShouldSave = true 
}
Inventory.RegisterItem(fish_item)

Inventory.RegisterItem({
	Name = "Auto Fishing Net",
	Description = "A deployable net that fishes over time using the active user's fishing stats.",
	Class = "fishing_net",
	Model = "models/props_junk/plasticbucket001a.mdl",
	Stackable = false,
	Entity = "fishing_net",
	Rarity = Loot.EPIC,
	Base = "base_commodity",
	CountClass = "fishing_net",
	BlockRemove = true,
	ShouldSave = true,
	CanDrop = function(self, ply)
		local maxNets = Fishing.Levels.MaxAutoNets or 1
		if SERVER then
			if ply:GetCount("fishing_net") >= maxNets then
				DarkRP.NotifyWithID(ply, "You can only have " .. maxNets .. " auto fishing net deployed.", "Fishing")
				return false
			end
			return true
		end
		for _, ent in ipairs(ents.FindByClass("fishing_net")) do
			if IsValid(ent) and ent.CPPIGetOwner and ent:CPPIGetOwner() == ply then
				return false
			end
		end
		return true
	end,
})

Inventory.RegisterItem({
	Name = "Power Generator",
	Description = "Powers compatible entities when connected with a cable. Press E to open the fuel menu.",
	Class = "power_generator",
	Model = "models/craphead_scripts/bitminers/power/generator.mdl",
	Stackable = false,
	Entity = "power_generator",
	Rarity = Loot.RARE,
	Tag = "power",
	Base = "base_commodity",
	CountClass = "power_generator",
	BlockRemove = true,
	ShouldSave = true,
})

Inventory.RegisterItem({
	Name = "Power Cable",
	Description = "Connects a power generator to a compatible powered entity.",
	Class = "power_cable",
	Model = "models/craphead_scripts/bitminers/utility/plug.mdl",
	Stackable = false,
	Entity = "power_cable",
	Rarity = Loot.UNCOMMON,
	Tag = "power",
	Base = "base_commodity",
	CountClass = "power_cable",
	BlockRemove = true,
	ShouldSave = true,
})

Crafting.RegisterRecipe("fishing_net", {
	["junk"] = 15,
	["plastic"] = 20,
	["copper_ore"] = 10,
	["tuna_fish"] = 2,
	["great_white"] = 1,
}, "Auto Fishing Net", "Automatically fishes over time. Requires Fishing Level " .. Fishing.Levels.AutoNetLevel .. ".", "fishing_net", "fishing_net", "models/props_junk/plasticbucket001a.mdl", "Entities", {
	Text = "Requires Fishing Level " .. Fishing.Levels.AutoNetLevel,
	Message = "You need Fishing Level " .. Fishing.Levels.AutoNetLevel .. " to craft this.",
	CanCraft = function(ply)
		return Fishing.GetStats and Fishing.GetStats(ply).level >= Fishing.Levels.AutoNetLevel
	end,
})

Crafting.RegisterRecipe("power_generator", {
	["junk"] = 10,
	["plastic"] = 10,
	["copper_ore"] = 8,
	["microchip"] = 1,
	["wood_chip"] = 8,
}, "Power Generator", "Powers compatible entities when connected with a cable. Press E to manage fuel and power.", "power_generator", "power_generator", "models/craphead_scripts/bitminers/power/generator.mdl", "Entities")

Crafting.RegisterRecipe("power_cable", {
	["plastic"] = 5,
	["copper_ore"] = 4,
}, "Power Cable", "Connects a power generator to a compatible powered entity.", "power_cable", "power_cable", "models/craphead_scripts/bitminers/utility/plug.mdl", "Entities")

Inventory.RegisterItem({
	Name = "Tinned Tuna",
	Description = "Tinned tuna. High in protein!",
	Class = "tinned_tuna",
	Model = "models/props_junk/garbage_metalcan001a.mdl",
	Stackable = false,
	Entity = "tinned_tuna", 
	Tag = "food",
	Rarity = Loot.RARE,
	CanUse = function(self, ply)
		return ply:Health() + 10 <= 110
	end,
	Use = function(self, ply)
		ply:SetHealth(ply:Health() + 10)
	end,
	Base = "base_commodity",
	ShouldSave = true 
})

local shipwreck_loot = {
	[Loot.UNCOMMON] = {
		{entity="fish", class="cod_fish"},
	},
	[Loot.RARE] = {
		{entity="gold"},
	},
}

local pier_loot = {
	[Loot.UNCOMMON] = {
		{entity="fish", class="trout_fish"},
		{entity="spawned_weapon", class="m9k_honeybadger"},
	},
}

local island_loot = {
	[Loot.COMMON] = {
		{entity="fish", class="trout_fish"},
	},
	[Loot.UNCOMMON] = {
		{entity="spawned_weapon", class="m9k_f2000"},
	},
}

Fishing.LootTable = {
	[Loot.COMMON] = {
		{entity="junk"},
		{entity="plastic"},
		{entity="wood_chip"},
	},
	[Loot.UNCOMMON] = {
		{entity="spawned_weapon", class="m9k_m92beretta"} 
	},
	[Loot.RARE] = {
		{entity="eml_meth"},
	},
	[Loot.EPIC] = {
		{entity="cocaine_pack"},
		{entity="spawned_weapon", class="m9k_nitro"},
		{entity="weed"}
	}
}

Fishing.BaitSpecific = {}
for class, v in pairs(Fishing.AllFish) do
	if v.bait then
		for k, bait_class in pairs(v.bait) do
			if !Fishing.BaitSpecific[bait_class] then
				Fishing.BaitSpecific[bait_class] = table.Copy(Loot.EmptyTable)
			end
			table.insert(Fishing.BaitSpecific[bait_class][v.rarity], {entity="fish", class=class})
			Fishing.Baits[bait_class] = true
		end
	else
		table.insert(Fishing.LootTable[v.rarity], {entity="fish", class=class})
	end
end

function Fishing.GetDropKey(drop)
	if not drop then return nil end
	if drop.class then return drop.class end
	return drop.entity
end

local function humanize(s)
	s = string.gsub(tostring(s), "_", " ")
	s = string.gsub(s, "(%a)(%w*)", function(first, rest) return first:upper() .. rest:lower() end)
	return s
end

local function isUsefulName(name)
	if not name or name == "" then return false end
	if name == "Inventory Item Base" then return false end
	if name == "Weapon" then return false end
	return true
end

function Fishing.GetDropDisplayName(key, drop)
	if Fishing.AllFish[key] then return Fishing.AllFish[key].name end

	if drop and drop.entity == "spawned_weapon" then
		local wep = weapons.GetStored and weapons.GetStored(key) or weapons.Get and weapons.Get(key)
		if wep and isUsefulName(wep.PrintName) then return wep.PrintName end
		return key
	end

	if Inventory and Inventory.GetItem then
		local item = Inventory.GetItem(key)
		if item and isUsefulName(item.Name) then return item.Name end
	end

	if Inventory and Inventory.GetItemByClass then
		local item = Inventory.GetItemByClass(key)
		if item and isUsefulName(item.Name) then return item.Name end
	end

	if scripted_ents and scripted_ents.GetStored then
		local sent = scripted_ents.GetStored(key)
		if sent and sent.t and isUsefulName(sent.t.PrintName) then return sent.t.PrintName end
	end

	return humanize(key)
end

local function lookupCatchableName(key, drop)
	return Fishing.GetDropDisplayName(key, drop)
end

function Fishing.GetStoredItemDisplayName(item)
	if not item then return "Unknown" end
	local entity = item.Entity or (item.GetEntity and item:GetEntity())
	local class = item.Class or (item.GetClass and item:GetClass())
	return Fishing.GetDropDisplayName(class, { entity = entity, class = class })
end

function Fishing.GetStoredItemTypeLabel(item)
	if not item then return end
	local entity = item.Entity or (item.GetEntity and item:GetEntity())
	if entity == "spawned_weapon" or item.IsWeapon then
		local base = Inventory.GetItem and Inventory.GetItem(entity)
		if base and isUsefulName(base.Name) then return base.Name end
		return "Weapon"
	end
end

local function collectFromLoot(out, lootTable)
	if not istable(lootTable) then return end
	for rarity, items in pairs(lootTable) do
		if istable(items) then
			for _, drop in ipairs(items) do
				local key = Fishing.GetDropKey(drop)
				if key and not out[key] then
					out[key] = {
						name = lookupCatchableName(key, drop),
						rarity = rarity,
						entity = drop.entity,
						class = drop.class,
					}
				end
			end
		end
	end
end

local catchablesCache
function Fishing.GetCatchables()
	if catchablesCache then return catchablesCache end
	local out = {}

	collectFromLoot(out, Fishing.LootTable)

	if istable(Fishing.BaitSpecific) then
		for _, tbl in pairs(Fishing.BaitSpecific) do
			collectFromLoot(out, tbl)
		end
	end

	if istable(Fishing.Zones) then
		for _, zone in pairs(Fishing.Zones) do
			if istable(zone) and istable(zone.loot) then
				collectFromLoot(out, zone.loot)
			end
		end
	end

	catchablesCache = out
	return out
end

function Fishing.GetCatchableInfo(key)
	local all = Fishing.GetCatchables()
	return all[key]
end

function Fishing.IsValidCatchable(key)
	return Fishing.GetCatchableInfo(key) ~= nil
end

local shipwreck = {x1 = 13818, x2 = 14838, y1 = -1750, y2 = -836, z1 = -350, z2=500}
local pier = {x1 = 5284, x2 = 6630, y1 = -12002, y2 = -10989, z1 = -350, z2=500}
local island = {x1 = 6688, x2 = 7555, y1 = -4080, y2 = -3631, z1 = -350, z2=500}

local zones = {
    [Cloud.MapName] = {
        [1] =  {zone=shipwreck, name="Sunken Ship", loot=shipwreck_loot},
        [2] =  {zone=pier, name="Pier", loot=pier_loot},
        [3] =  {zone=island, name="Island", loot=island_loot},
    }
}
Fishing.Zones = zones[game.GetMap()]

local url = "https://cloud-gaming.co.uk/darkrp/skills/"
local SHARED = true
local skills = {
    ["fishing_rarity"] = {
        title = "Fishing Luck",
        desc = "Increases chance of catching rare fish.",
        price = 75,
        icon = url .. "606" .. ".png",
        category = "fishing",
        hook = "Fishing.LootChanceOffset",
		shouldReturn = true,
        hookFunc = function(ply, num) 
			return num
        end,
        increment = 5,
        tiers = {
            [1] = 5,
            [2] = 10,
            [3] = 15 
        },
        realm = SERVER
    },
    ["fishing_line"] = {
        title = "Less Breakage",
        desc = "Reduces chance of your fishing line breaking. Default line break chance is 15%.",
        price = 30,
        icon = url .. "109" .. ".png",
        category = "fishing",
        hook = "Fishing.LineBreakChance",
		shouldReturn = true,
        hookFunc = function(ply, num) 
			return num
        end,
        tiers = {
            [1] = 10,
            [2] = 5,
            [3] = 1 
        },
        realm = SERVER
    }
}
for id, tbl in pairs(skills) do
	Cloud.Skills.Register(id, tbl)
end

local challenges = {
	["catch_fish"] = {
        hook = "Fishing.Caught",
        name = "Catch %s items when fishing.",
        reward = 10,
		tiers = {
            [1] = 100,
            [2] = 250,
            [3] = 500,
            [4] = 1000,
            [5] = 2500
        },
		category = "Fishing",
        goal = 100
    },
	["catch_rare_fish"] = {
        hook = "Fishing.Caught",
        name = "Catch %s epic fish when fishing.",
        reward = 30,
		tiers = {
            [1] = 50,
            [2] = 150,
            [3] = 300,
        },
		customCheck = function(ply, ent) return ent.Item.Rarity == Loot.EPIC end,
		category = "Fishing",
        goal = 100
    },
}
for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 
