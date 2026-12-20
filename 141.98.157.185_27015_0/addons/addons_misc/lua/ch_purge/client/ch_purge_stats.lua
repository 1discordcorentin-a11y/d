-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_stats.lua
net.Receive( "CH_Purge_Net_PlayerStats", function()
	-- Setup their stats clientside

	LocalPlayer().CH_Purge_Stats = {
		["Kills"] = net.ReadUInt( 32 ),
		["Deaths"] = net.ReadUInt( 32 ),
		["TimeAlive"] = net.ReadUInt( 32 ),
	}
end )
