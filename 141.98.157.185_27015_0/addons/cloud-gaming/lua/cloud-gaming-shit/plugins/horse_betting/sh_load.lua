-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/horse_betting/sh_load.lua
HorseBetting = HorseBetting or {}

HorseBetting.ServerKey = "betfred"
HorseBetting.NPCPosition = Vector(-1925.5, -2770.1875, -195.96875)
HorseBetting.NPCAngle = Angle(0, 137.91137695313, 0)
HorseBetting.MapName = Cloud.MapName
HorseBetting.MinBet = 100
HorseBetting.MaxBet = 10000000
HorseBetting.MinTokenBet = 1
HorseBetting.MaxTokenBet = 10
HorseBetting.Multiplier = 200
HorseBetting.BettingSeconds = 20
HorseBetting.PendingSeconds = 15
HorseBetting.RaceTimeout = 180
HorseBetting.UseDistanceSquared = 12500

HorseBetting.Horses = {
	{name = "Blue", key = "blue", color = Color(50, 180, 255), finish = "blue_track2"},
	{name = "Green", key = "green", color = Color(80, 220, 80), finish = "green_track1"},
	{name = "Purple", key = "purple", color = Color(210, 90, 235), finish = "purple_track1"},
	{name = "Red", key = "red", color = Color(235, 80, 80), finish = "red_track1"},
}

function HorseBetting.FormatAmount(amount, useTokens)
	if useTokens then
		return string.Comma(amount) .. (amount == 1 and " token" or " tokens")
	end
	return DarkRP.formatMoney(amount)
end

function HorseBetting.GetLimits(useTokens)
	if useTokens then return HorseBetting.MinTokenBet, HorseBetting.MaxTokenBet end
	return HorseBetting.MinBet, HorseBetting.MaxBet
end

Cloud.IncludeSV("sv_data.lua")
Cloud.IncludeSV("sv_horse_betting.lua")
Cloud.IncludeSV("sv_map.lua")
Cloud.IncludeCL("cl_horse_betting.lua")

