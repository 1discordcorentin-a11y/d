-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_points.lua
net.Receive( "CH_Purge_Net_NetworkPoints", function()
	-- Setup their inventory clientside
	local points = net.ReadUInt( 32 )
	
	LocalPlayer().CH_Purge_Points = points
end )
