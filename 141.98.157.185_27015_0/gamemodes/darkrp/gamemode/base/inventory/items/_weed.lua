-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_weed.lua
Pharmacy = Pharmacy or {}

local PHARMACY_STRAINS = {
	dust_bowl = {name = "Dust Bowl", desc = "Earthy, nutty — beginner strain", tier = 1, color = Color(139, 90, 43), rarity = Loot.UNCOMMON, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	mash_crash = {name = "Mash Crash", desc = "Creamy, heavy — couch-lock", tier = 1, color = Color(210, 180, 140), rarity = Loot.UNCOMMON, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	white_static = {name = "White Static", desc = "Clean, light — fast-growing", tier = 1, color = Color(245, 245, 245), rarity = Loot.UNCOMMON, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	caramel_kush = {name = "Caramel Kush", desc = "Sweet, sticky — high demand", tier = 2, color = Color(210, 105, 30), rarity = Loot.RARE, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	red_bite = {name = "Red Bite", desc = "Sharp, tart — mood booster", tier = 2, color = Color(178, 34, 52), rarity = Loot.RARE, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	pink_riot = {name = "Pink Riot", desc = "Sweet & sour — party strain", tier = 2, color = Color(255, 105, 180), rarity = Loot.RARE, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	glitchleaf = {name = "Glitchleaf", desc = "Unnatural, volatile — random rush", tier = 3, color = Color(0, 255, 127), rarity = Loot.EPIC, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	dragon_vein = {name = "Dragon Vein", desc = "Deep berry spice — premium exotic", tier = 3, color = Color(225, 120, 255), rarity = Loot.EPIC, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
	midnight_pulse = {name = "Midnight Pulse", desc = "Dark berry, smooth — top shelf", tier = 3, color = Color(135, 155, 255), rarity = Loot.EPIC, model = "models/cg/weed_bud/weed_bud.mdl", scale = 1},
}

Pharmacy.StrainVariations = PHARMACY_STRAINS

ITEM.Name = "Weed"
ITEM.Description = "Weed"
ITEM.Model = "models/cg/weed_bud/weed_bud.mdl"
ITEM.Scale = 1
ITEM.Stackable = true
ITEM.Entity = "weed"
ITEM.Class = "weed"
ITEM.CanUse = false
ITEM.Tag = "drug"
ITEM.Base = "base_commodity"
ITEM.ShouldSave = false
ITEM.Rarity = Loot.UNCOMMON
ITEM.MaxStack = 5
ITEM.Variations = PHARMACY_STRAINS

function ITEM:ParseEntAmount(ent)
	return ent:GetAmount()
end

function ITEM:SetEntAmount(ent, num)
	return ent:SetAmount(num)
end

