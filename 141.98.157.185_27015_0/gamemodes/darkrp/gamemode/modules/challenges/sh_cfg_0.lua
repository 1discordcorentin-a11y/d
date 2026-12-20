-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/challenges/sh_cfg.lua
Challenges = Challenges or {}

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("Challenges", Color(120, 200, 255))
end

-- How many quests are shown at once per segment (each SCHEDULE row must list this many def ids).
Challenges.ACTIVE_PER_SEGMENT = 3

Challenges.SEGMENTS = {
	daily = {
		label = "Daily",
		periodKey = function()
			-- Server timezone is Europe/London; os.date uses server local time.
			return os.date("%Y-%m-%d")
		end,
	},
	weekly = {
		label = "Weekly",
		periodKey = function()
			-- ISO week number (01-53). Using server local time.
			return os.date("%G-W%V")
		end,
	},
	monthly = {
		label = "Monthly",
		periodKey = function()
			return os.date("%Y-%m")
		end,
	},
}

--[[
	Scheduled active quests (replaces random shuffle for normal play; QA mode still shuffles).

	daily.slots: N rows. Row index = floor(Unix day for that calendar date) % N + 1.
	Covers N distinct calendar days before the same row repeats. Daily lists every Challenges.DEFS_DEFAULT id at least once (ores_mined appears twice so rows stay length 3).

	weekly.slots: N rows. Row index = (ISO year * 54 + ISO week number) % N + 1.
	Covers N ISO weeks before the same row repeats.

	monthly.slots: N rows. Row index = (calendar year * 12 + month) % N + 1.
	Covers N calendar months before the same row repeats.

	Each row must list exactly Challenges.ACTIVE_PER_SEGMENT ids that exist in Challenges.DEFS_DEFAULT.
	Third slot is a concrete `craft_recipe_<recipe_id>` (see sh_craft_defs.lua). Recipe keys follow the same
	sort order as `EnsureCraftRecipeChallengeDefs` (Lua `table.sort` on recipe ids).

	Pairing: avoid two `fish_*` quests in one row (two fishing goals at once is rare). Most rows pair one
	fish challenge with economy / crime / ore / job content, or two non-fish challenges.

	When you add `Crafting.RegisterRecipe` entries, add matching `craft_recipe_<id>` ids to these rows
	(use the same sort order as in `EnsureCraftRecipeChallengeDefs`: Lua `table.sort` on recipe keys).
]]

-- Covers 29 calendar days. Third slot: fixed craft_recipe_* per row (cycles sorted recipe ids).
Challenges.SCHEDULE = {
	daily = {
		slots = {
			{ "bank_robberies_started", "bhop_races_completed", "craft_recipe_10_armor" },
			{ "cp_playtime_seconds", "cp_wanted_arrests", "craft_recipe_10_health" },
			{ "drugs_confiscated_as_cp", "drugs_sold_total", "craft_recipe_10_speed" },
			{ "gold_sold", "cocaine_value_sold", "craft_recipe_adrenaline_tree" },
			{ "marketplace_buys", "mutant_kills", "craft_recipe_ammo_box" },
			{ "players_mugged", "printer_charged", "craft_recipe_bb_css_c4" },
			{ "start_lotteries_as_mayor", "terrorist_missions_completed", "craft_recipe_copper_wire" },
			{ "weed_bricks_sold", "bronze_ore_sold", "craft_recipe_ch_bitminer_hacking_usb" },
			{ "copper_ore_sold", "copper_ore_mined", "craft_recipe_door_ram" },
			{ "silver_ore_mined", "gold_ore_sold", "craft_recipe_golden_shark" },
			{ "mythril_ore_sold", "mythril_ore_mined", "craft_recipe_guinness" },
			{ "platinum_ore_mined", "emerald_ore_sold", "craft_recipe_hackphone_cooldown" },
			{ "ores_mined", "fish_caught_river_fish", "craft_recipe_jail_pass" },
			{ "bank_robberies_started", "fish_caught_angler_fish", "craft_recipe_m9k_mining_explosive" },
			{ "bhop_races_completed", "fish_caught_arapaima_fish", "craft_recipe_m9k_nitro" },
			{ "cp_playtime_seconds", "fish_caught_barracuda_fish", "craft_recipe_m9k_rpg7" },
			{ "cp_wanted_arrests", "fish_caught_cat_fish", "craft_recipe_mac_bo2_crssbw_f" },
			{ "drugs_confiscated_as_cp", "fish_caught_cod_fish", "craft_recipe_op_fishing_rod" },
			{ "fish_caught_gar_fish", "fish_caught_gold_fish", "craft_recipe_pd_keys" },
			{ "gold_sold", "fish_caught_great_white", "craft_recipe_printr_automated" },
			{ "cocaine_value_sold", "fish_caught_grouper_fish", "craft_recipe_printr_gold_cpu" },
			{ "marketplace_buys", "fish_caught_hammerhead_fish", "craft_recipe_start_turf" },
			{ "mutant_kills", "fish_caught_lung_fish", "craft_recipe_thc_lean" },
			{ "players_mugged", "fish_caught_marlin_fish", "craft_recipe_tinned_tuna" },
			{ "printer_charged", "fish_caught_minnow_fish", "craft_recipe_weapon_emp" },
			{ "start_lotteries_as_mayor", "fish_caught_parrot_fish", "craft_recipe_weapon_jackhammer_sd" },
			{ "terrorist_missions_completed", "fish_caught_pike_fish", "craft_recipe_weed_plant_automated" },
			{ "weed_bricks_sold", "fish_caught_piranha_fish", "craft_recipe_10_armor" },
			{ "meth_value_sold", "fish_caught_salmon_fish", "craft_recipe_10_health" },

		},
	},
	-- Covers 30 ISO weeks. Third slot: fixed craft_recipe_* (offset in sorted recipe list from daily).
	weekly = {
		slots = {
			{ "bhop_races_completed", "fish_caught_snapper_fish", "craft_recipe_golden_shark" },
			{ "cp_playtime_seconds", "fish_caught_surgeon_fish", "craft_recipe_guinness" },
			{ "cp_wanted_arrests", "fish_caught_tiger_fish", "craft_recipe_hackphone_cooldown" },
			{ "drugs_confiscated_as_cp", "fish_caught_trout_fish", "craft_recipe_jail_pass" },
			{ "drugs_sold_total", "fish_caught_tuna_fish", "craft_recipe_m9k_mining_explosive" },
			{ "gold_sold", "fish_sold_angler_fish", "craft_recipe_m9k_nitro" },
			{ "cocaine_value_sold", "fish_sold_arapaima_fish", "craft_recipe_m9k_rpg7" },
			{ "marketplace_buys", "fish_sold_barracuda_fish", "craft_recipe_mac_bo2_crssbw_f" },
			{ "mutant_kills", "fish_sold_cat_fish", "craft_recipe_op_fishing_rod" },
			{ "players_mugged", "fish_sold_cod_fish", "craft_recipe_pd_keys" },
			{ "printer_charged", "fish_sold_gar_fish", "craft_recipe_printr_automated" },
			{ "fish_sold_gold_fish", "fish_sold_great_white", "craft_recipe_printr_gold_cpu" },
			{ "terrorist_missions_completed", "fish_sold_grouper_fish", "craft_recipe_start_turf" },
			{ "weed_bricks_sold", "fish_sold_hammerhead_fish", "craft_recipe_thc_lean" },
			{ "meth_value_sold", "fish_sold_lung_fish", "craft_recipe_tinned_tuna" },
			{ "gold_sold_to_mason", "fish_sold_marlin_fish", "craft_recipe_weapon_emp" },
			{ "bhop_races_completed", "cp_playtime_seconds", "craft_recipe_weapon_jackhammer_sd" },
			{ "cp_wanted_arrests", "drugs_confiscated_as_cp", "craft_recipe_weed_plant_automated" },
			{ "drugs_sold_total", "gold_sold", "craft_recipe_10_armor" },
			{ "cocaine_value_sold", "marketplace_buys", "craft_recipe_10_health" },
			{ "mutant_kills", "players_mugged", "craft_recipe_10_speed" },
			{ "printer_charged", "start_lotteries_as_mayor", "craft_recipe_adrenaline_tree" },
			{ "terrorist_missions_completed", "weed_bricks_sold", "craft_recipe_ammo_box" },
			{ "meth_value_sold", "gold_sold_to_mason", "craft_recipe_bb_css_c4" },
			{ "bronze_ore_sold", "copper_ore_sold", "craft_recipe_copper_wire" },
			{ "copper_ore_mined", "silver_ore_mined", "craft_recipe_ch_bitminer_hacking_usb" },
			{ "gold_ore_sold", "mythril_ore_sold", "craft_recipe_door_ram" },
			{ "mythril_ore_mined", "platinum_ore_mined", "craft_recipe_golden_shark" },
			{ "emerald_ore_sold", "ores_mined", "craft_recipe_guinness" },
			{ "complete_hits", "robberies_stopped_as_cp", "craft_recipe_hackphone_cooldown" },

		},
	},
	-- Covers 25 calendar months. Third slot: fixed craft_recipe_* (further offset in sorted recipe list).
	monthly = {
		slots = {
			{ "drugs_confiscated_as_cp", "fish_sold_minnow_fish", "craft_recipe_pd_keys" },
			{ "drugs_sold_total", "fish_sold_parrot_fish", "craft_recipe_printr_automated" },
			{ "gold_sold", "fish_sold_pike_fish", "craft_recipe_printr_gold_cpu" },
			{ "cocaine_value_sold", "fish_sold_piranha_fish", "craft_recipe_start_turf" },
			{ "fish_sold_river_fish", "fish_sold_salmon_fish", "craft_recipe_thc_lean" },
			{ "mutant_kills", "fish_sold_snapper_fish", "craft_recipe_tinned_tuna" },
			{ "players_mugged", "fish_sold_surgeon_fish", "craft_recipe_weapon_emp" },
			{ "printer_charged", "fish_sold_tiger_fish", "craft_recipe_weapon_jackhammer_sd" },
			{ "start_lotteries_as_mayor", "fish_sold_trout_fish", "craft_recipe_weed_plant_automated" },
			{ "terrorist_missions_completed", "fish_sold_tuna_fish", "craft_recipe_10_armor" },
			{ "weed_bricks_sold", "fish_fished", "craft_recipe_10_health" },
			{ "ores_mined", "complete_hits", "craft_recipe_10_speed" },
			{ "robberies_stopped_as_cp", "guns_sold_to_players", "craft_recipe_adrenaline_tree" },
			{ "deliveries_completed", "turf_war_kills", "craft_recipe_ammo_box" },
			{ "bank_robberies_started", "bhop_races_completed", "craft_recipe_bb_css_c4" },
			{ "cp_playtime_seconds", "cp_wanted_arrests", "craft_recipe_copper_wire" },
			{ "drugs_confiscated_as_cp", "drugs_sold_total", "craft_recipe_ch_bitminer_hacking_usb" },
			{ "gold_sold", "cocaine_value_sold", "craft_recipe_door_ram" },
			{ "marketplace_buys", "mutant_kills", "craft_recipe_golden_shark" },
			{ "players_mugged", "printer_charged", "craft_recipe_guinness" },
			{ "start_lotteries_as_mayor", "terrorist_missions_completed", "craft_recipe_hackphone_cooldown" },
			{ "weed_bricks_sold", "meth_value_sold", "craft_recipe_jail_pass" },
			{ "gold_sold_to_mason", "bronze_ore_sold", "craft_recipe_m9k_mining_explosive" },
			{ "copper_ore_sold", "copper_ore_mined", "craft_recipe_m9k_nitro" },
			{ "silver_ore_mined", "gold_ore_sold", "craft_recipe_m9k_rpg7" },

		},
	},
}

function Challenges.ScheduleSlotIndex(segment, periodKey)
	segment = tostring(segment or "")
	periodKey = tostring(periodKey or "")
	local sched = Challenges.SCHEDULE and Challenges.SCHEDULE[segment]
	local slots = sched and sched.slots
	if not istable(slots) or #slots <= 0 then return nil end
	local n = #slots

	if segment == "daily" then
		local y, mo, d = periodKey:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
		y, mo, d = tonumber(y), tonumber(mo), tonumber(d)
		if not y then return 1 end
		local t = os.time({ year = y, month = mo, day = d, hour = 12, min = 0, sec = 0 })
		if not t or t < 0 then return 1 end
		return (math.floor(t / 86400) % n) + 1
	elseif segment == "weekly" then
		local gy, w = periodKey:match("^(%d%d%d%d)%-W(%d+)$")
		gy, w = tonumber(gy), tonumber(w)
		if not gy then return 1 end
		w = tonumber(w) or 0
		return ((gy * 54 + w) % n) + 1
	elseif segment == "monthly" then
		local y, mo = periodKey:match("^(%d%d%d%d)%-(%d%d)$")
		y, mo = tonumber(y), tonumber(mo)
		if not y then return 1 end
		mo = tonumber(mo) or 1
		return ((y * 12 + mo) % n) + 1
	end

	return 1
end

function Challenges.GetScheduledDefIds(segment, periodKey)
	local sched = Challenges.SCHEDULE and Challenges.SCHEDULE[tostring(segment or "")]
	local slots = sched and sched.slots
	if not istable(slots) or #slots <= 0 then return nil end
	local idx = Challenges.ScheduleSlotIndex(segment, periodKey)
	if not idx then return nil end
	return slots[idx]
end

-- Per-quest rewards:
-- Fortnite-style: quests mainly give XP, and the segment bonus gives RP cash.
Challenges.REWARDS = {
	daily = {money = 0, tokens = 0},
	weekly = {money = 0, tokens = 0},
	monthly = {money = 0, tokens = 0},
}

-- Season XP / level system (Fortnite-style)
Challenges.SEASON = {
	id = 1,
	name = "Season 2",
}

-- XP earned per completed quest (claim).
Challenges.XP = {
	daily = 10,
	weekly = 20,
	monthly = 40,
}

-- Level curve: XP needed to go from level N to N+1.
-- Default: level * 100 (so Level 7 -> needs 700 XP).
function Challenges.XPNeededForLevel(level)
	level = math.max(1, math.floor(tonumber(level) or 1))
	return level * 100
end

-- Segment completion bonus (paid once per period when you finish all 3).
Challenges.SEGMENT_BONUS = {
	daily = 25000,
	weekly = 75000,
	monthly = 200000,
}

-- Quest definitions (patterned after `Cloud.Skills.Challenges`).
-- Per-fish and per-ore challenge ids are registered in sh_fish_defs.lua and sh_ore_defs.lua (same folder, loaded after this file).
-- Per-recipe crafting ids are in sh_craft_defs.lua (loaded after this file).
-- Each quest must implement:
-- - hook (string): hook name to listen to
-- - title(segment) -> string
-- - goal(segment) -> number
-- Optional:
-- - plyArgumentIndex (number): which hook arg is the player (default 1)
-- - customCheck(...): return true/false
-- - customProgress(...): return number progress delta
Challenges.DEFS_DEFAULT = {
	["weed_bricks_sold"] = {
		hook = "Cloud.DrugSold",
		title = "Weed bricks sold",
		customCheck = function(ply, _amount, drugType)
			return tostring(drugType or "") == "weed" and IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_ply, _amount, _drugType, _count, drugs)
			local bricks = 0
			for _, it in pairs(drugs or {}) do
				if it and it.GetEntity and tostring(it:GetEntity()) == "weed_brick_ent" then
					bricks = bricks + 1
				end
			end
			return bricks
		end,
		goal = {daily = 2, weekly = 20, monthly = 100},
	},
	["gold_sold"] = {
		hook = "Cloud.DrugSold",
		title = "Gold sold",
		customCheck = function(ply, _amount, drugType)
			return tostring(drugType or "") == "gold" and IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_ply, _amount, _drugType, count)
			return tonumber(count) or 0
		end,
		goal = {daily = 1, weekly = 8, monthly = 25},
	},
	["gold_sold_to_mason"] = {
		hook = "Cloud.DrugSold",
		title = "Sell gold (payout)",
		customCheck = function(ply, _amount, drugType)
			return tostring(drugType or "") == "gold" and IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_ply, amount)
			return math.max(0, tonumber(amount) or 0)
		end,
		goal = {daily = 100000, weekly = 500000, monthly = 2000000},
	},
	["cocaine_value_sold"] = {
		hook = "Cloud.DrugSold",
		title = "Sell cocaine (payout)",
		customCheck = function(ply, _amount, drugType)
			return tostring(drugType or "") == "cocaine" and IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_ply, amount)
			return math.max(0, tonumber(amount) or 0)
		end,
		goal = {daily = 100000, weekly = 500000, monthly = 2000000},
	},
	["meth_value_sold"] = {
		hook = "Cloud.DrugSold",
		title = "Sell meth (payout)",
		customCheck = function(ply, _amount, drugType)
			return tostring(drugType or "") == "meth" and IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_ply, amount)
			return math.max(0, tonumber(amount) or 0)
		end,
		goal = {daily = 100000, weekly = 500000, monthly = 2000000},
	},
	["complete_hits"] = {
		hook = "onHitCompleted",
		title = "Complete hits",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function(_hitman, _target, _customer, _price, _inflictor)
			return 1
		end,
		goal = {daily = 5, weekly = 40, monthly = 200},
	},
	["start_lotteries_as_mayor"] = {
		hook = "lotteryStarted",
		title = "Start lotteries as mayor",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer() and ply.isMayor and ply:isMayor()
		end,
		customProgress = function(_ply, _amount)
			return 1
		end,
		goal = {daily = 10, weekly = 100, monthly = 500},
	},
	["drugs_confiscated_as_cp"] = {
		hook = "Cloud.CPConfiscated",
		title = "Drugs confiscated as CP",
		customCheck = function(cp, _criminal, itemType)
			return IsValid(cp) and cp:IsPlayer() and cp.isCP and cp:isCP() and tostring(itemType or "") == "drug"
		end,
		customProgress = function(_cp, _criminal, _itemType, reward)
			return math.max(0, tonumber(reward) or 0)
		end,
		goal = {daily = 50000, weekly = 500000, monthly = 1000000},
	},
	["robberies_stopped_as_cp"] = {
		hook = "Robbery.Failed",
		title = "Robberies stopped as CP",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer() and ply.isCP and ply:isCP()
		end,
		customProgress = function(_ply)
			return 1
		end,
		goal = {daily = 1, weekly = 10, monthly = 70},
	},
	["mutant_kills"] = {
		hook = "PlayerDeath",
		title = "Kills as mutant",
		plyArgumentIndex = 3,
		customCheck = function(_victim, _inflictor, attacker)
			return IsValid(attacker) and attacker:IsPlayer() and attacker.Team and attacker:Team() == TEAM_MUTANT
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 10, weekly = 50, monthly = 100},
	},
	["guns_sold_to_players"] = {
		hook = "Marketplace.ItemSold",
		title = "Guns sold to players",
		customCheck = function(buyer, item)
			if not IsValid(buyer) or not buyer:IsPlayer() then return false end
			if not istable(item) then return false end
			-- Only count inventory weapons.
			if tonumber(item.item_type) ~= Marketplace.INVENTORY_ITEM then return false end
			local invItem = Inventory.GetItemByClass(item.item_id)
			return invItem and invItem.IsWeapon == true
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 5, weekly = 20, monthly = 50},
	},
	["marketplace_buys"] = {
		hook = "Marketplace.PurchaseComplete",
		title = "Buy marketplace listings",
		customCheck = function(buyer, _item)
			return IsValid(buyer) and buyer:IsPlayer()
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 2, weekly = 8, monthly = 25},
	},
	["players_mugged"] = {
		hook = "Mug.Completed",
		title = "Players mugged",
		customCheck = function(mugger, _victim)
			return IsValid(mugger) and mugger:IsPlayer()
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 3, weekly = 100, monthly = 300},
	},
	["terrorist_missions_completed"] = {
		hook = "Terrorist.MissionReward",
		title = "Terrorist missions completed",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 1, weekly = 7, monthly = 30},
	},
	["fish_fished"] = {
		hook = "Fishing.Caught",
		title = "Catch fish",
		customCheck = function(ply, lootEnt)
			if not IsValid(ply) or not ply:IsPlayer() then return false end
			if not IsValid(lootEnt) or not lootEnt.Item then return false end
			local it = lootEnt.Item
			local entKey = (it.GetEntity and it:GetEntity()) or it.Entity
			return tostring(entKey or "") == "fish"
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 25, weekly = 100, monthly = 400},
	},
	["drugs_sold_total"] = {
		hook = "Cloud.DrugSold",
		title = "Drugs sold",
		customCheck = function(ply, _amount, drugType)
			if not IsValid(ply) or not ply:IsPlayer() then return false end
			drugType = tostring(drugType or "")
			return drugType ~= "" and drugType ~= "gold"
		end,
		customProgress = function(_ply, amount)
			return math.max(0, tonumber(amount) or 0)
		end,
		goal = {daily = 500000, weekly = 2500000, monthly = 10000000},
	},
	["printer_charged"] = {
		hook = "Cloud.PrinterCharged",
		title = "Charge a printer",
		customCheck = function(ply, printer)
			return IsValid(ply) and ply:IsPlayer() and IsValid(printer)
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 20, weekly = 125, monthly = 600},
	},
	["bank_robberies_started"] = {
		hook = "Robbery.Started",
		title = "Rob the bank",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 3, weekly = 15, monthly = 30},
	},
	["turf_war_kills"] = {
		hook = "Turf.PlayerDeath",
		title = "Get kills in turf wars",
		plyArgumentIndex = 2,
		customCheck = function(victim, attacker)
			if not IsValid(victim) or not IsValid(attacker) then return false end
			if not victim:IsPlayer() or not attacker:IsPlayer() then return false end
			if victim == attacker then return false end
			if not victim.GetGang or not attacker.GetGang then return false end
			local vg, ag = victim:GetGang(), attacker:GetGang()
			if not vg or not ag or vg == ag then return false end
			return true
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 15, weekly = 75, monthly = 200},
	},
	["bhop_races_completed"] = {
		hook = "BHopRace.Finished",
		title = "Complete BHOP races",
		customCheck = function(ply)
			return IsValid(ply) and ply:IsPlayer()
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 1, weekly = 7, monthly = 30},
	},
	["cp_wanted_arrests"] = {
		hook = "playerArrested",
		title = "Arrest wanted players as CP",
		plyArgumentIndex = 3,
		customCheck = function(criminal, _time, actor)
			if not IsValid(actor) or not actor:IsPlayer() then return false end
			if not actor.isCP or not actor:isCP() then return false end
			if not IsValid(criminal) or not criminal:IsPlayer() then return false end
			if not criminal.isWanted or not criminal:isWanted() then return false end
			return true
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 5, weekly = 25, monthly = 100},
	},
	["cp_playtime_seconds"] = {
		hook = "CP.PlayTimeAccumulated",
		title = "Play as CP",
		customCheck = function(ply, seconds)
			if not IsValid(ply) or not ply:IsPlayer() then return false end
			return math.max(0, math.floor(tonumber(seconds) or 0)) > 0
		end,
		customProgress = function(_ply, seconds)
			return math.max(0, math.floor(tonumber(seconds) or 0))
		end,
		goal = {daily = 30 * 60, weekly = 3 * 60 * 60, monthly = 10 * 60 * 60},
	},
	["deliveries_completed"] = {
		hook = "Delivery.Ended",
		title = "Complete deliveries",
		customCheck = function(ply, success)
			return IsValid(ply) and ply:IsPlayer() and success == true
		end,
		customProgress = function()
			return 1
		end,
		goal = {daily = 10, weekly = 100, monthly = 500},
	},
}

-- QA-only quests for fast testing.
Challenges.DEFS_QA = {
	["qa_pickup_money"] = {
		hook = "playerPickedUpMoney",
		title = "Pick up money",
		customProgress = function(_ply, amount)
			return math.max(0, tonumber(amount) or 0)
		end,
		goal = {daily = 1000, weekly = 2500, monthly = 5000},
	},
	["qa_die"] = {
		hook = "PlayerDeath",
		title = "Die",
		customProgress = function(_victim, _inflictor, _attacker)
			return 1
		end,
		goal = {daily = 5, weekly = 10, monthly = 15},
	},
	["qa_change_job"] = {
		hook = "OnPlayerChangedTeam",
		title = "Change job",
		customProgress = function(_ply, _before, _after)
			return 1
		end,
		goal = {daily = 5, weekly = 10, monthly = 15},
	},
}

Challenges.DEFS = (Cloud and Cloud.QAMode) and Challenges.DEFS_QA or Challenges.DEFS_DEFAULT

