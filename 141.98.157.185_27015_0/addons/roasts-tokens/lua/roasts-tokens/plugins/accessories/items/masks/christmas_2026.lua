-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/masks/christmas_2026.lua
local christmas = {
	["santa_beard_2026"] = {
		name = "Santa Beard",
		scale = 1,
		offpos = Vector(-0.13, -0.4, 0.6),
		offang = Angle(0, 0, 0),
		model = "models/cg/christmas/santa_beard.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_santa_mask_2026"] = {
		name = "Santa Face Mask",
		scale = 1.1,
		offpos = Vector(3.6, -0.6, 0.2),
		offang = Angle(0, 18.35, 0),
		model = "models/gtav_xmas_mask_pack/berd003/berd003.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_tree_mask_2026"] = {
		name = "Christmas Tree Mask",
		scale = 1.1,
		offpos = Vector(2.4, -0.4, 3.72),
		offang = Angle(0, 5.55, 0),
		model = "models/gtav_xmas_mask_pack/berd004/berd004.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_grandpa_mask_2026"] = {
		name = "Grumpy Grandpa Mask",
		scale = 1.1,
		offpos = Vector(4.1, 0, 2.31),
		offang = Angle(5.42, 10.35, -0.19),
		model = "models/gtav_xmas_mask_pack/berd014/berd014.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_yeti_mask_2026"] = {
		name = "Yeti Mask",
		scale = 1.1,
		offpos = Vector(3.1, 0, 2.1),
		offang = Angle(0, 0, 0),
		model = "models/gtav_xmas_mask_pack/berd011/berd011.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_mrs_claus_mask_2026"] = {
		name = "Mrs. Claus Mask",
		scale = 1.1,
		offpos = Vector(3.84, -0.78, 4.11),
		offang = Angle(0, 1.83, 2.64),
		model = "models/gtav_xmas_mask_pack/berd013/berd013.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
	["xmas_mrs_claus_glasses_2026"] = {
		name = "Mrs. Claus Glasses Mask",
		scale = 1.1,
		offpos = Vector(3.59, -0.89, 4.6),
		offang = Angle(0, 6.05, 0),
		model = "models/gtav_xmas_mask_pack/berd015/berd015.mdl",
		price = 90,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "mask"
	},
}
table.Merge(Tokens.Accessories.Masks, christmas)

