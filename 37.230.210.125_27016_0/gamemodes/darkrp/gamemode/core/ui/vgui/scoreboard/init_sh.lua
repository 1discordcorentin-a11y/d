-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/scoreboard/init_sh.lua
function PLAYER:GetPlayTimeRank()
	local lastRank = ''
	for k, v in ipairs(rp.cfg.PlayTimeRanks) do
		if (self:GetPlayTime() > v[2]) then
			lastRank = v[1]
		else
			return lastRank
		end
	end
	return lastRank
end
