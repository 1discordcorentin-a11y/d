-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/sh_playtime.lua
Christmas = Christmas || {}
Christmas.Playtime = Christmas.Playtime || {}
Christmas.Playtime.Year = 2026

local Reward = Christmas.Advent.Reward

Christmas.Playtime.Tiers = {
	{hours = 10, reward = Reward.Points(1000)},
	{hours = 20, reward = Reward.Item("Santa Hat", "Santa Hat", "santa_hat_2026", 3500, "models/cg/christmas/santa_hat.mdl")},
	{hours = 35, reward = Reward.Points(2500)},
	{hours = 50, reward = Reward.Item("Snowball Thrower", "Snowball Thrower", "snowball_2026", 3500, "models/cg/snowball/snowball.mdl")},
	{hours = 75, reward = Reward.Tokens(50)},
	{hours = 100, reward = Reward.Points(5000)},
	{hours = 130, reward = Reward.Points(7500)},
	{hours = 160, reward = Reward.Item("Frosted Santa Hat", "Frosted Santa Hat", "frosted_santa_hat_2026", 5000, "models/cg/christmas/santa_hat_frost.mdl")},
}

