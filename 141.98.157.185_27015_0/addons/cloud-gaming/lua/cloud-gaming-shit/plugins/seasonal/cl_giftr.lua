-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/cl_giftr.lua
GiftR = GiftR or {}

net.Receive("GiftRChat", function()
	local message = net.ReadString()
	local color = Color(200, 200, 200)
	if string.EndsWith(message, "rare!") then
		color = Color(248, 178, 4)
	elseif string.EndsWith(message, "epic!") then
		color = Color(187, 37, 40)
	elseif string.EndsWith(message, "ultra!") then
		color = Color(255, 28, 236)
	end
	chat.AddText(Cloud.Seasons[Cloud.Season].color, Cloud.Seasons[Cloud.Season].tag .. " | ", color, message)
end)
