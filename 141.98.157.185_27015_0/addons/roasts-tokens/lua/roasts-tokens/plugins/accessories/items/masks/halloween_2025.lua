-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/halloween_2025.lua
local other = {
	["rope_bag_2025"] = { // store
		name = "Rope Bag [2025]",
		offpos=Vector(2.5,0,2),
		offang=Angle(0,3,5),
		scale=1.1,
		model = "models/gtav_halloween_mask_pack/berd009/halloween_berd009_c.mdl",
		price = 120,
		category = "Halloween",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["alien_bug_2025"] = { // store
		name = "Alien Bug [2025]",
		offpos=Vector(3.5,0,3),
		offang=Angle(0,0,5),
		scale=1,
		model = "models/gtav_halloween_mask_pack/berd006/halloween_berd006_c.mdl",
		price = 120,
		category = "Halloween",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["brute_2025"] = { // giftshop / pumpkin 
		name = "Brute [2025]",
		offpos=Vector(3.5,0,3.4),
		offang=Angle(0,3,5),
		scale=1,
		model = "models/gtav_halloween_mask_pack/berd007/halloween_berd007_a.mdl",
		price = 120,
		category = "Halloween",
		save = true,
		hidden = true,
		canSell = false,
		slot = "mask"
	},
	["toxic_sick_2025"] = { // pumpkin / store / stay after
		name = "Toxic Sick [2025]",
		offpos=Vector(3,0,1),
		offang=Angle(0,3,5),
		scale=1.1,
		model = "models/gtav_halloween_mask_pack/berd003/halloween_berd003_b.mdl",
		price = 150,
		only_rp_cash = true,
		category = "Halloween",
		save = true,
		canSell = true,
		slot = "mask"
	},
}
table.Merge(Tokens.Accessories.Masks, other)
