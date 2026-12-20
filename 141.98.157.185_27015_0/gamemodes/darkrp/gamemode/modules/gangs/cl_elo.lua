-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/cl_elo.lua
net.Receive("Gangs.EloReset", function()
	local gang = LocalPlayer():GetGang()
	if gang then
		Gangs.Cache.SetElo(gang, 1000)
	end
end)
