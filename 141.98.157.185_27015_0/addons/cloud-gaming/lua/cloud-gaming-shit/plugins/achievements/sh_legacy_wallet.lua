-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/sh_legacy_wallet.lua
-- One-time achievements from legacy snapshot wallet (darkrp_player_old.wallet via RewardsStore.DB.rp_player).
-- Granted when the server first loads the legacy snapshot into cache (see gamemode rewards_store sv_rewards_store.lua loadRewardsStoreSnapshot). Thresholds must stay in sync with that check.

Achievements.LegacyWalletThresholds = {
	{ id = "legacy_og_baller", min_wallet = 1000000000 },
	{ id = "legacy_og_money", min_wallet = 100000000 },
}

Achievements.Add(
	"legacy_og_money",
	"OG Money",
	"£100M Pre Reset",
	1,
	"icon16/money.png"
)

Achievements.Add(
	"legacy_og_baller",
	"OG Baller",
	"£1B Pre Reset",
	1,
	"icon16/star.png"
)

