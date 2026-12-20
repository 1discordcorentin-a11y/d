-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/items/hats/christmas_2026.lua
local christmas = {
	["santa_hat_2026"] = {
		name = "Santa Hat",
		scale = 1,
		offpos = Vector(1.91, 0, 5),
		offang = Angle(0, 15.13, 0),
		model = "models/cg/christmas/santa_hat.mdl",
		price = 60,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["elf_hat_2026"] = {
		name = "Elf Hat",
		scale = 1,
		offpos = Vector(1.5, 0, 3.89),
		offang = Angle(0, 11.33, 0),
		model = "models/cg/christmas/elf_hat.mdl",
		price = 60,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["antlers_2026"] = {
		name = "Reindeer Antlers",
		scale = 1,
		offpos = Vector(0.5, 0, 5),
		offang = Angle(0, 0, 0),
		model = "models/cg/christmas/antlers.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["tree_hat_2026"] = {
		name = "Christmas Tree Hat [2026]",
		scale = 1,
		offpos = Vector(1, 0, 4.6),
		offang = Angle(0, 0, 0),
		model = "models/cg/christmas/tree_hat.mdl",
		price = 0,
		category = "Christmas",
		save = true,
		hidden = true,
		noSale = true,
		canSell = false,
		slot = "hat"
	},
	["frosted_santa_hat_2026"] = {
		name = "Frosted Santa Hat [2026]",
		scale = 1,
		offpos = Vector(1, 0, 4.6),
		offang = Angle(0, 0, 0),
		model = "models/cg/christmas/santa_hat_frost.mdl",
		price = 0,
		category = "Christmas",
		save = true,
		hidden = true,
		noSale = true,
		canSell = false,
		slot = "hat"
	},
	["christmas_pudding_2026"] = {
		name = "Christmas Pudding",
		scale = 1,
		offpos = Vector(2.1, -0.3, 4.2),
		offang = Angle(0, 16.54, 0),
		model = "models/cg/christmas/christmas_pudding.mdl",
		price = 60,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["snowman_top_hat_2026"] = {
		name = "Snowman Top Hat",
		scale = 1,
		offpos = Vector(1.2, 0, 4.49),
		offang = Angle(0, 12.09, 0),
		model = "models/cg/christmas/snowman_top_hat.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["bobble_hat_2026"] = {
		name = "Christmas Jumper Bobble Hat",
		scale = 1,
		offpos = Vector(1.88, 0, 4.29),
		offang = Angle(0, 8.64, 0),
		model = "models/cg/christmas/jumper_bobble_hat.mdl",
		price = 60,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["nutcracker_hat_2026"] = {
		name = "Nutcracker Hat",
		scale = 1,
		offpos = Vector(1.9, 0, 4.3),
		offang = Angle(7.13, 17.95, 0),
		model = "models/cg/christmas/nutcracker_hat.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["gingerbread_hat_2026"] = {
		name = "Gingerbread House Hat",
		scale = 1,
		offpos = Vector(1.6, 0, 4.99),
		offang = Angle(7.2, 12.33, 0),
		model = "models/cg/christmas/gingerbread_hat.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
	["advent_crown_2026"] = {
		name = "Advent Candle Crown",
		scale = 1,
		offpos = Vector(1.4, 0, 5.1),
		offang = Angle(0, 10.73, 0),
		model = "models/cg/christmas/advent_crown.mdl",
		price = 70,
		category = "Christmas",
		save = true,
		canSell = true,
		slot = "hat"
	},
}
table.Merge(Tokens.Accessories.Hats, christmas)

