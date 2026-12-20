-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/sh_notifications.lua
if CLIENT then
	local orange = Color(235, 140, 0)
	local TextColor = Color(240, 240, 240, 245)

	function Tokens.Notify(msg)
		chat.AddText(orange, "[Tokens] ", TextColor, msg)
	end

	net.Receive("TokensNotify", function()
		Tokens.Notify(net.ReadString())
	end)
elseif SERVER then
	util.AddNetworkString("TokensNotify")

	function Tokens.Notify(ply, msg)
		net.Start("TokensNotify")
			net.WriteString(msg)
		net.Send(ply)
	end

	function Tokens.NotifyAll(msg)
		net.Start("TokensNotify")
			net.WriteString(msg)
		net.Broadcast()
	end
end
