-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rewards_store/sh_cfg.lua
--[[
  Legacy rewards store: balances come from renamed snapshot tables (e.g. darkrp_player_old).
  Do not create *_old tables here; copy/rename at deploy, then keep live tables fresh.

  Spending is stored on the same snapshot rows (added columns on Cloud.MySQL.Connected via ALTER TABLE).
  Original snapshot values (wallet, prestige) are never reduced; only the *_spent columns increase.

  Currency (what the player sees):
  - RP tab: available = wallet - legacy_rewards_spent on darkrp_player_old (1:1 cap on legacy wallet).
  - Gangs tab: available = prestige - legacy_prestige_spent on gangs_old for your owner row in player_gangs_old
    (1 spendable point per prestige in the snapshot).
  Achievements OG Money / OG Baller: granted in the same MySQL callback as the legacy snapshot load (see cloud-gaming achievements sh_legacy_wallet.lua + sv_rewards_store loadRewardsStoreSnapshot).
]]

RewardsStore = RewardsStore or {}

RewardsStore.DB = {
	rp_player = "darkrp_player_old",
	gangs = "gangs_old",
	player_gangs = "player_gangs_old",
}

-- Column names appended to snapshot tables by sv_rewards_store (ALTER TABLE ADD COLUMN).
RewardsStore.Columns = {
	rp_wallet_spent = "legacy_rewards_spent",
	gang_prestige_spent = "legacy_prestige_spent",
}

--[[
  grant.type (RP tab examples below):
  - "money"          -> ply:addMoney(grant.amount)
  - "gang_credits"   -> Gangs.UpdateCredits (Gangs tab)
  - "tokens"         -> Tokens.Give
  - "perma_weapon"   -> hidden token permawep with same id as this row (roasts-tokens permawep/sh_legacy_rp_rewards.lua); roasts_items + GiveItem/Activate. grant.class must match that token item swep.
  - "cloud_vehicle"  -> INSERT into vehicles table; grant.vehicle = key in Cloud.Vehicles.ToBuy (see cloud-gaming vehicles plugin)
  - "legacy_gang_manual" (Gangs tab only) -> no auto grant; legacy prestige is spent; Discord notify staff (Gangs.PrestigeManualStaffWebhook in modules/gangs/sv_prestige_manual_webhook.lua, server only).
    SuperAdmin / Cloud.RootAccess / server console: _rewards_test_gang_manual_discord [item_id] [fake_gang_id] (client or server console; no prestige spent; logs is_test=1 row in rewards_store_manual_gang_log; Discord via SendWebhook). Real purchases also INSERT is_test=0 there after spend.

  SuperAdmin / Cloud.RootAccess (or server console): assign without spending legacy currency:
  - Client or server console: legacy_grant_reward <player> <rp|gang> <item_id>
  - Chat: !legacygrant <player> <rp|gang> <item_id>   Cloud: legacygrant (same args)
]]

if SERVER then
	resource.AddWorkshop("105908087") -- jetski
	resource.AddWorkshop("136555165") -- mc sword
end

RewardsStore.RPItems = {
	{
		id = "legacy_magic_sword_diamond",
		name = "Magic Diamond Sword",
		desc = "Permanent weapon (diamond MC sword + magic abilities).",
		price = 1000000000,
		grant = { type = "perma_weapon", class = "mc_sword_diamond_perma" },
	},
	{
		id = "legacy_jetski",
		name = "Jetski",
		desc = "Adds the Jet Ski to your Cloud vehicles menu (spawn or store like other owned vehicles).",
		price = 500000000,
		grant = { type = "cloud_vehicle", vehicle = "sw_jetski" },
	},
	{
		id = "legacy_bo1_compound_bow",
		name = "BO1 Compound Bow",
		desc = "Permanent weapon.",
		price = 300000000,
		grant = { type = "perma_weapon", class = "robotnik_bo1_cb" },
	},
	{
		id = "legacy_bo1_ballistic_knives",
		name = "BO1 Ballistic Knives",
		desc = "Permanent weapon.",
		price = 750000000,
		grant = { type = "perma_weapon", class = "robotnik_bo1_bk" },
	},
	{
		id = "legacy_bo1_gun",
		name = "BO1 Commando",
		desc = "Permanent weapon.",
		price = 100000000,
		grant = { type = "perma_weapon", class = "robotnik_bo1_com" },
	},
}

RewardsStore.GangItems = {
	{
		id = "legacy_gang_workshop_weapon",
		name = "Custom gun (Workshop)",
		desc = "Manual reward: one custom gun from the Steam Workshop. Staff will contact you. Legacy prestige only.",
		price = 2,
		grant = { type = "legacy_gang_manual" },
	},
	{
		id = "legacy_gang_street_name",
		name = "Street or building named after you",
		desc = "Manual reward: a street or building on the map named after your gang or choice. Staff fulfill after purchase.",
		price = 1,
		grant = { type = "legacy_gang_manual" },
	},
	{
		id = "legacy_gang_billboard",
		name = "Custom billboard",
		desc = "Manual reward: a billboard with an image you choose, placed on the map. Staff fulfill after purchase.",
		price = 2,
		grant = { type = "legacy_gang_manual" },
	},
	{
		id = "legacy_gang_custom_model",
		name = "Custom gang playermodel",
		desc = "Manual reward: a custom playermodel for your gang. Staff fulfill after purchase.",
		price = 4,
		grant = { type = "legacy_gang_manual" },
	},
}

