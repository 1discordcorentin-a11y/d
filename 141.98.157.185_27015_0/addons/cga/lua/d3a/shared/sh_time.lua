-- oink.industries
-- lua source: addons/cga/lua/d3a/shared/sh_time.lua
D3A.Time = D3A.Time or {}

function D3A.Time.FormatTime(pl, global)
	local time = Cloud.PlayerData.Get(pl, "time")
	if (!time || !time["timePlayed"] || !time["joinTime"]) then return "N/A" end
	local t = time["timePlayed"] + (CurTime() - time["joinTime"])
		
	local hours = math.floor(t / 3600)
	local minutes = math.floor((t % 3600) / 60)
	local seconds = math.floor(t - (hours * 3600) - (minutes * 60))
		
	if (minutes < 10) then minutes = "0" .. minutes end
	if (seconds < 10) then seconds = "0" .. seconds end
		
	return (hours .. ":" .. minutes .. ":" .. seconds)
end

function D3A.Time.FormatTimeGiven(t)
	local hours = math.floor(t / 3600)
	local minutes = math.floor((t % 3600) / 60)
	local seconds = math.floor(t - (hours * 3600) - (minutes * 60))
		
	if (minutes < 10) then minutes = "0" .. minutes end
	if (seconds < 10) then seconds = "0" .. seconds end
		
	return (hours .. ":" .. minutes .. ":" .. seconds)
end
