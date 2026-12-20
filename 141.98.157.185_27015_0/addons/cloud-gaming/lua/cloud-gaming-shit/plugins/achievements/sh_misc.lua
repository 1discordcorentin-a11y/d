-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/achievements/sh_misc.lua
local function playtimeHours(ply)
	local time = Cloud.PlayerData.Get(ply, "time")
	if !istable(time) then return 0 end
	local t = tonumber(time["timePlayed"]) || 0
	return math.floor(t / 3600) || 0
end

Achievements.Add('1000_hours', 'Dedicated', 'Play 1000 hours', 1000, 'icon16/star.png', 'Cloud.PlayerDataLoaded', function(ply)
	return playtimeHours(ply)
end)

Achievements.Add('10000_hours', 'Cloud Gamer', 'Play 10000 hours', 10000, 'icon16/star.png', 'Cloud.PlayerDataLoaded', function(ply)
	return playtimeHours(ply)
end)

Achievements.Add('bought_merch_2017', 'IRL Swagger', 'Bought 2017 Merch', 1, 'icon16/star.png')
