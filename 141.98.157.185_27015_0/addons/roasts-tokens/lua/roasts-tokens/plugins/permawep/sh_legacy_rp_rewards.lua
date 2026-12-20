-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/permawep/sh_legacy_rp_rewards.lua
--[[
  Hidden token permaweapons for DarkRP legacy rewards store (gamemodes/darkrp/.../rewards_store/sh_cfg.lua).
  Item id must match RewardsStore.RPItems[].id so the store can grant via ply:GiveItem(Tokens.GetItem(id)).
]]

Tokens.Permaweps.LegacyRPRewardItems = {
	Tokens.Permaweps.Create({
		id = "legacy_magic_sword_diamond",
		name = "Magic Sword Diamond Sword",
		category = "Weapons",
		price = 1,
		hidden = true,
		noSale = true,
		canSell = false,
		model = "models/weapons/w_diamond_mc_sword.mdl",
		swep = "mc_sword_diamond_perma",
		description = "Legacy rewards store (hidden). Not sold in the token shop.",
	}),
	Tokens.Permaweps.Create({
		id = "legacy_bo1_compound_bow",
		name = "BO1 Compound Bow",
		category = "Weapons",
		price = 1,
		hidden = true,
		noSale = true,
		canSell = false,
		model = "models/weapons/w_bo1_crossbow.mdl",
		swep = "robotnik_bo1_cb",
		description = "Legacy rewards store (hidden). Not sold in the token shop.",
	}),
	Tokens.Permaweps.Create({
		id = "legacy_bo1_ballistic_knives",
		name = "BO1 Ballistic Knives",
		category = "Weapons",
		price = 1,
		hidden = true,
		noSale = true,
		canSell = false,
		model = "models/weapons/w_bo1_ballisticknife.mdl",
		swep = "robotnik_bo1_bk",
		description = "Legacy rewards store (hidden). Not sold in the token shop.",
	}),
	Tokens.Permaweps.Create({
		id = "legacy_bo1_gun",
		name = "BO1 Commando",
		category = "Weapons",
		price = 1,
		hidden = true,
		noSale = true,
		canSell = false,
		model = "models/weapons/w_bo1_commando.mdl",
		swep = "robotnik_bo1_com",
		description = "Legacy rewards store (hidden). Not sold in the token shop.",
	}),
}

