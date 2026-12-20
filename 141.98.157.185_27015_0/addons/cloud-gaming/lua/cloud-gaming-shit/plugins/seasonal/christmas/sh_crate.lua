-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/sh_crate.lua
Christmas = Christmas || {}

Christmas.Crate = {
	chances = {
		yellow = 1,
		red = 4,
		pink = 10,
		purple = 25,
		blue = 60,
	},
	contents = {
		blue = {"santa_hat_2026", "elf_hat_2026", "present_hat"},
		purple = {"antlers_2026", "santa_beard_2026", "snowman"},
		pink = {"m9k_spas12_candy_cane", "m9k_ak47_candy_cane"},
		red = {"m9k_m4a1_candy_cane"},
		yellow = {"weapon_lightsaber_candy_cane"},
	},
	refund = 1000,
}

