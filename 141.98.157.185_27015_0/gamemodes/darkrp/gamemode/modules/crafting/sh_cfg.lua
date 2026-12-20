-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/crafting/sh_cfg.lua
Crafting = Crafting || {Recipes={}}

function Crafting.RegisterRecipe(recipe_id, recipe, name, desc, entity, class, model, category, requirement)
	Crafting.Recipes[recipe_id] = {
		recipe=recipe,
		name=name,
		description=desc,
		entity=entity,
		class=class,
		model=model,
		category=(category || "Other"),
		requirement=requirement,
	}
end

Crafting.PricePerRarity = {
	[Loot.COMMON] = 100,
	[Loot.UNCOMMON] = 500,
	[Loot.RARE] = 1000,
	[Loot.EPIC] = 5000
}

Crafting.BenchRange = 500

Crafting.MaxBulk = 10

Crafting.CraftSeconds = 7

function Crafting.AtBench(ply, bench)
	return IsValid(bench) && bench:GetPos():DistToSqr(ply:GetPos()) <= Crafting.BenchRange ^ 2
end

function Crafting.TakeMaterials(inv, recipe, quantity)
	local take, counts = {}, {}
	for item, amount in pairs(recipe) do
		local needed = amount * quantity
		for slot, v in pairs(inv) do
			if item == v:GetClass() && (counts[item] || 0) < needed then
				local taken = math.min(v:GetAmount(), needed - (counts[item] || 0))
				take[slot] = taken
				counts[item] = (counts[item] || 0) + taken
			end
		end
		if (counts[item] || 0) < needed then return end
	end
	return take
end

function Crafting.FreeSlots(ply, inv, take)
	local free = Inventory.GetLimit(ply)
	for slot = 1, Inventory.GetLimit(ply) do
		if inv[slot] && (!take[slot] || take[slot] < inv[slot]:GetAmount()) then
			free = free - 1
		end
	end
	return free
end

function Crafting.SlotsNeeded(ply, recipe_data, total)
	local item = Inventory.GetItem(recipe_data.entity) || Inventory.GetItemByClass(recipe_data.entity)
	if !item || !item.Stackable || item:GetEntity() == "spawned_weapon" then return total end
	return math.ceil(total / item:GetMaxStack(ply))
end

function Crafting.CanFit(ply, inv, recipe_data, quantity)
	local take = Crafting.TakeMaterials(inv, recipe_data.recipe, quantity)
	return take != nil && Crafting.FreeSlots(ply, inv, take) >= Crafting.SlotsNeeded(ply, recipe_data, quantity)
end

local challenges = {
	["craft_items"] = {
        hook = "Crafting.Complete",
        name = "Craft %s items.",
        reward = 15,
		tiers = {
            [1] = 300,
            [2] = 600,
            [3] = 1000,
        },
		category = "Crafting",
        goal = 100
    },
	["use_gold"] = {
        hook = "Crafting.Complete",
        name = "Use gold %s times when crafting.",
        reward = 30,
		tiers = {
            [1] = 150,
            [2] = 300,
            [3] = 500,
        },
		customCheck = function(ply, recipe, cost) 
			for k, v in pairs(recipe.recipe) do
				if k == "gold" then
					return true
				end
			end
			return false
		end,
		customProgress = function(ply, recipe, cost)
			for k, v in pairs(recipe.recipe) do
				if k == "gold" then
					return v
				end
			end
		end,
		category = "Crafting",
        goal = 100
    },
}
for id, tbl in pairs(challenges) do
	Cloud.Skills.RegisterChallenge(id, tbl) 
end 

local url = "https://cloud-gaming.co.uk/darkrp/skills/"
local SHARED = true
local skills = {
    ["crafting_discount"] = {
        title = "Crafting Discount",
        desc = "Reduces total crafting cost.",
        price = 25,
        icon = url .. "511" .. ".png",
        category = "Crafting",
        hook = "Crafting.Discount",
		shouldReturn = true,
        hookFunc = function(ply, num) 
			return num
        end,
        increment = 5,
        tiers = {
            [1] = 0.2,
            [2] = 0.25,
            [3] = 0.3,
            [4] = 0.35,
            [5] = 0.4,
        }, 
        realm = SERVER
    },
	["crafting_luck"] = {
        title = "Crafting Luck",
        desc = "Gain a chance to receive double the amount of items.",
        price = 60,
        icon = url .. "600" .. ".png",
        category = "Crafting",
        hook = "Crafting.LuckChance",
		shouldReturn = true,
        hookFunc = function(ply, num) 
			return math.random(1, 100) <= num
        end,
        increment = 5,
        tiers = {
            [1] = 5,
            [2] = 10,
            [3] = 15
        },
        realm = SERVER
    }
}
for id, tbl in pairs(skills) do
	Cloud.Skills.Register(id, tbl)
end

Crafting.RegisterRecipe("mac_bo2_crssbw_f", {
    ["bronze_ore"] = 10,
    ["silver_ore"] = 10,
    ["platinum_ore"] = 3,
    ["junk"] = 5,
}, "Crossbow X18", "Only one shot, but guaranteed kill at any range.", "mac_bo2_crssbw_f", "mac_bo2_crssbw_f", "models/weapons/w_bo2_crossbow_f.mdl", "Weapons")

Crafting.RegisterRecipe("m9k_mining_explosive", {
    ["bronze_ore"] = 2,
    ["silver_ore"] = 2,
    ["mythril_ore"] = 1,
    ["microchip"] = 1,
    ["junk"] = 1,
}, "Mining Explosive", "Explodes rocks around it.", "m9k_mining_explosive", "m9k_mining_explosive", "models/weapons/w_grenade.mdl", "Tools")

Crafting.RegisterRecipe("ch_bitminer_hacking_usb", {
    ["microchip"] = 1,
    ["silver_ore"] = 1,
}, "Hacking USB", "Plug into a powered bitminer to hack it.", "ch_bitminer_hacking_usb", "ch_bitminer_hacking_usb", "models/craphead_scripts/bitminers/dlc/usb.mdl", "Tools")
