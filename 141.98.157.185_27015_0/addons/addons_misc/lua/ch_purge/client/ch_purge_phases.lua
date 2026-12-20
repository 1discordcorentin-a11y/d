-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_phases.lua
--[[
	0 = No purge active
	1 = Countdown
	2 = Active purge
--]]
CH_Purge.CurrentPhase = 0
CH_Purge.PhaseTimer = 0

net.Receive( "CH_Purge_Net_UpdatePhase", function()
	local phase = net.ReadUInt( 2 )
	local time = net.ReadUInt( 32 )
	
	CH_Purge.CurrentPhase = phase
	CH_Purge.PhaseTimer = time
end )
