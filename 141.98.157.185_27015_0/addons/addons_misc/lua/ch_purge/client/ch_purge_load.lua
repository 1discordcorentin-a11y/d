-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_load.lua
--[[
	This is a method of ensuring that the player is loaded in, so we can network stuff to them (PlayerInitialSpawn is unreliable)
	-- 76561197970789347
--]]
function CH_Purge.IsPlayerLoadedIn()
	if IsValid( LocalPlayer() ) then
		net.Start( "CH_Purge_Net_HUDPaintLoad" )
		net.SendToServer()
		
		hook.Remove( "HUDPaint", "CH_Purge.IsPlayerLoadedIn" )
	end
end
hook.Add( "HUDPaint", "CH_Purge.IsPlayerLoadedIn", CH_Purge.IsPlayerLoadedIn )
