-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_notification.lua
--[[
	Chat notification function
--]]
net.Receive( "CH_Purge_Net_ChatNotify", function()
	local text = net.ReadString()

	chat.AddText( CH_Purge.Colors.Red, "Purge | ", color_white, text )
end )
