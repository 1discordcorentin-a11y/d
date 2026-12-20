-- oink.industries
-- lua source: addons/addons_misc/lua/ch_bitminers_2/client/cl_nets.lua
--[[
	NET MSG
--]]
net.Receive( "CH_Bitminers_Net_UpdateBitcoinRates", function( length, ply )
	if ply then
		if not ply:IsSuperAdmin() then
			return
		end
	end
	
	local rate = net.ReadUInt( 20 )
	CH_Bitminers.Config.BitcoinRate = math.Clamp( rate, CH_Bitminers.Config.MinBitcoinRate, CH_Bitminers.Config.MaxBitcoinRate )
	
	-- Notify everyone in chat if the config is enabled
	if CH_Bitminers.Config.NotifyPlayersChatRateUpdate then
		chat.AddText( CH_Bitminers.Colors.GMSBlue, "Crypto | ", color_white, CH_Bitminers.LangString( "The bitcoin exchange rate has just updated." ) )
		chat.AddText( CH_Bitminers.Colors.GMSBlue, "Crypto | ", color_white, CH_Bitminers.LangString( "One bitcoin exchanges for" ) .." ".. DarkRP.formatMoney( CH_Bitminers.Config.BitcoinRate ) )
	end
end )

CreateClientConVar( "cg_rtg_sounds", 1, true, false )

net.Receive( "CH_Bitminers_Net_EmitRTGSound", function( length, ply )
	local rtg = net.ReadEntity()
	local geiger_sound = net.ReadString()

	if not GetConVar( "cg_rtg_sounds" ):GetBool() or not IsValid( rtg ) then
		return
	end

	rtg:EmitSound( geiger_sound, 75, 100, 1, CHAN_AUTO )
end )
