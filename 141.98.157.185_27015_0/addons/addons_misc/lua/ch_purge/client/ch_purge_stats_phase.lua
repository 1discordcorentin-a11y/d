-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_stats_phase.lua
--[[
	Default variables
--]]
CH_Purge.RoundStats = {
	["Kills"] = {
		Name = "None",
		Amount = 0,
	},
	["Deaths"] = {
		Name = "None",
		Amount = 0,
	},
	["TimeAlive"] = {
		Name = "None",
		Amount = 0,
	},
}

--[[
	Receive the new updated stats for best purge player(s)
--]]
net.Receive( "CH_Purge_Net_PurgeWinners", function( length, ply )
	-- Update table
	CH_Purge.RoundStats = {
		["Kills"] = {
			Name = net.ReadString(),
			Amount = net.ReadUInt( 32 ),
		},
		["Deaths"] = {
			Name = net.ReadString(),
			Amount = net.ReadUInt( 32 ),
		},
		["TimeAlive"] = {
			Name = net.ReadString(),
			Amount = net.ReadUInt( 32 ),
		},
	}
end )
