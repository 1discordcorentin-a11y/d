-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/sh_notify.lua
Cloud.Message = Cloud.Message or {}
local types = {}

function Cloud.Message.Register(color, name)
	return table.insert(types, {color, name})
end

if SERVER then
	util.AddNetworkString("Cloud.Notify")
	function Cloud.Notify(ply, msg)
		net.Start("Cloud.Notify")
			net.WriteString(msg)
		net.Send(ply)
	end

	util.AddNetworkString("Cloud.Message")
	function Cloud.Message.Send(ply, msg, id)
		net.Start("Cloud.Message")
			net.WriteUInt(id, 5)
			net.WriteString(msg)
		net.Send(ply)
	end

	function Cloud.Message.SendAll(msg, id)
		net.Start("Cloud.Message")
			net.WriteUInt(id, 5)
			net.WriteString(msg)
		net.Broadcast()
	end
elseif CLIENT then
	net.Receive("Cloud.Notify", function()
		chat.AddText(Color(176,224,230), "Cloud | ", color_white, net.ReadString())
	end)

	function Cloud.Message.Show(id, msg)
		local color, name = unpack(types[id])
		chat.AddText(color, name .. " | ", color_white, msg)
	end

	function Cloud.Notify(msg)
		chat.AddText(Color(176,224,230), "Cloud | ", color_white, msg)
	end

	net.Receive("Cloud.Message", function()
		Cloud.Message.Show(net.ReadUInt(5), net.ReadString())
	end)
end
