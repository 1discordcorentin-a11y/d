-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_leaderboards.lua
CH_Purge.Leaderboards = CH_Purge.Leaderboards or {}

net.Receive( "CH_Purge_Net_Leaderboards", function()
	-- Start by emptying and/or creating the tables
	CH_Purge.Leaderboards[ "Kills" ] = {}
	CH_Purge.Leaderboards[ "Deaths" ] = {}
	CH_Purge.Leaderboards[ "TimeAlive" ] = {}
	
	-- Get amount of iterations (max 30 )
	local iterations = net.ReadUInt( 5 )
	
	-- Run the loop and write the data to the tables.
	for i = 1, iterations do
		table.insert( CH_Purge.Leaderboards[ net.ReadString() ], {
			Name = net.ReadString(),
			Amount = net.ReadDouble(),
		} )
	end
end )
