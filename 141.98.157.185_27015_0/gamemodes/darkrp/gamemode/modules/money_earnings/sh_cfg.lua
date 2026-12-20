-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/money_earnings/sh_cfg.lua
--[[
	Money earnings: ply:addMoney(amount, "method_key") queues rows; server flushes to MySQL table money_earnings_ledger
	(steamid64, method_key, category_key, amount, created_at). Reporting lives off-game (e.g. website); this module only writes.

	Rollup category_key values (see MethodCategory): weed, cocaine, meth, moonshine, deliveries, printer, mayor, marketplace,
	challenges, fishing, store, gun, npc_buyer, mining, rewards, ztm, cf, bitminer, other
	(Untagged spawned_money pickups are not recorded; set ENT.money_earnings_method or pass createMoneyBag 4th arg.)
	(Player /give, player /dropmoney pickups, and job salary paydays are not recorded.)
]]

MoneyEarnings = MoneyEarnings or {}

MoneyEarnings.Enabled = true

--[[
	Granular method_key (code / addMoney second arg) -> rollup category_key on insert.
]]
MoneyEarnings.MethodCategory = {
	-- Weed economy (pharmacy + street + sell flows)
	weed_sell = "weed",
	npc_collector_weed = "weed",
	pharmacy_dispensary_loose = "weed",
	pharmacy_dispensary_packed = "weed",
	pharmacy_collector_loose = "weed",
	pharmacy_collector_bag = "weed",
	pharmacy_collector_brick = "weed",
	-- Cocaine
	cocaine_collector_npc = "cocaine",
	cp_seize_cocaine_pack = "cocaine",
	cp_seize_cocaine_box = "cocaine",
	-- Meth
	meth_sell = "meth",
	-- Moonshine (cloud-gaming bottlemaker)
	moonshine_withdraw = "moonshine",
	-- Deliveries
	deliveries_complete = "deliveries",
	deliveries_cp_arrest = "deliveries",
	deliveries_cp_kill = "deliveries",
	-- Printers / rack / boost
	printer_income = "printer",
	printr_boost = "printer",
	printer_rack_insurance = "printer",
	printer_rack_banker_hack = "printer",
	printer_rack_banker_interest = "printer",
	printer_automated = "printer",
	-- Mayor / gov
	mayor_mission_cp = "mayor",
	-- Commerce
	marketplace_sale = "marketplace",
	store_sale = "store",
	gun_shelf = "gun",
	npc_buyer = "npc_buyer",
	-- Jobs / misc income
	challenges = "challenges",
	fishing = "fishing",
	mining = "mining",
	rewards_store = "rewards",
	-- Third-party addons (already tagged)
	ztm_buyer = "ztm",
	ztm_burner = "ztm",
	cf_delivery_box_sell = "cf",
	cf_export_van_sell = "cf",
	ch_bitminer_withdraw = "bitminer",
	ch_bitminer_resell = "bitminer",
}

MoneyEarnings.KnownCategories = {}
for _, cat in pairs(MoneyEarnings.MethodCategory) do
	MoneyEarnings.KnownCategories[cat] = true
end
MoneyEarnings.KnownCategories.other = true

function MoneyEarnings.GetCategory(method_key)
	if !isstring(method_key) or method_key == "" then return "other" end
	return MoneyEarnings.MethodCategory[method_key] or "other"
end

function MoneyEarnings.IsCategoryKey(s)
	return isstring(s) and MoneyEarnings.KnownCategories[s] == true
end

MoneyEarnings.CategoryLabels = {
	weed = "Weed (pharmacy + collectors + street sell)",
	cocaine = "Cocaine (collector + CP seize rewards)",
	meth = "Meth",
	moonshine = "Moonshine brewer (withdraw)",
	deliveries = "Delivery job (all CP / complete paths)",
	printer = "Money printers and rack / boost",
	mayor = "Mayor / CP missions",
	marketplace = "Marketplace sales",
	store = "Player-owned inventory store",
	gun = "Gun shelf owner cut",
	npc_buyer = "NPC buyer sells",
	challenges = "Challenges money bonus",
	fishing = "Fishing payouts",
	mining = "Mining refund / payout",
	rewards = "Rewards store money",
	ztm = "Trashman (buyer + burner bags)",
	cf = "Cigarette factory",
	bitminer = "Bitminers withdraw + resell",
	other = "Uncategorized or legacy rows",
}

MoneyEarnings.MethodLabels = {
	marketplace_sale = "Marketplace (seller online)",
	pharmacy_dispensary_loose = "Pharmacy dispensary (loose oz)",
	pharmacy_dispensary_packed = "Pharmacy dispensary (packed or brick oz)",
	pharmacy_collector_loose = "Pharmacy collector (loose)",
	pharmacy_collector_bag = "Pharmacy collector (bags)",
	pharmacy_collector_brick = "Pharmacy collector (bricks)",
	npc_collector_weed = "Street collector (weed sell loop)",
	cocaine_collector_npc = "Street collector (cocaine)",
	weed_sell = "Weed sell NPC (non-collector flow)",
	meth_sell = "Meth sell",
	moonshine_withdraw = "Moonshine brewer (stored payout withdraw)",
	deliveries_complete = "Delivery job (completed dropoff)",
	deliveries_cp_arrest = "Delivery (CP arrest smuggler)",
	deliveries_cp_kill = "Delivery (CP killed smuggler)",
	mayor_mission_cp = "Mayor CP patrol mission payout",
	challenges = "Challenges segment bonus",
	fishing = "Fishing targets complete",
	store_sale = "Player inventory store (you are owner)",
	gun_shelf = "Gun shelf (owner cut)",
	cp_seize_cocaine_pack = "CP seize cocaine pack reward",
	cp_seize_cocaine_box = "CP seize cocaine box reward",
	npc_buyer = "Generic NPC buyer sell",
	mining = "Mining ores refund/payout",
	printer_income = "Money printer withdraw",
	printr_boost = "Boost printer withdraw",
	printer_rack_insurance = "Printer rack destroyed (insurance)",
	printer_rack_banker_hack = "Printer rack banker pot (hacker split)",
	printer_rack_banker_interest = "Printer rack banker pot (withdraw)",
	printer_automated = "Automated printer periodic payout",
	rewards_store = "Rewards store money grant",
	ztm_buyer = "Trashman recycler buyer (money bag pickup)",
	ztm_burner = "Trashman trash burner (money bag pickup)",
	cf_delivery_box_sell = "Cigarette factory delivery box instant sell",
	cf_export_van_sell = "Cigarette factory export van sell",
	ch_bitminer_withdraw = "Bitminers bitcoin withdraw to wallet",
	ch_bitminer_resell = "Bitminers sell entity refund",
}

MoneyEarnings.IgnoredMethodKeys = {
	player_give = true, -- legacy rows; /give no longer tags earnings
	salary = true, -- job payday every player; volume not useful for this ledger
	money_pickup = true, -- legacy rows; untagged bags no longer use this key
}

