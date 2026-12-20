-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/sh_notify.lua
local types = {
	[1] = {col = Color(225, 20, 20), name = "RP"}
}

local name_to_id = {
	["RP"] = 1
}

function DarkRP.AddNotifyType(name, col)
	if name_to_id[name] then
		return
	end
	local id = table.insert(types, {col=col, name=name})
	name_to_id[name] = id
end

if SERVER then
	util.AddNetworkString("DarkRP.NotifyWithID")
	function DarkRP.NotifyWithID(ply, msg, name)
		net.Start("DarkRP.NotifyWithID")
			net.WriteString(msg)
			net.WriteString(name || "RP")
		net.Send(ply)
	end
	function DarkRP.NotifyAllWithID(msg, name)
		net.Start("DarkRP.NotifyWithID")
			net.WriteString(msg)
			net.WriteString(name || "RP")
		net.Broadcast()
	end

	function DarkRP.NotifySelfSupply(ply)
		if !IsValid(ply) then return end
		if ply.NextSelfSupplyNotify && ply.NextSelfSupplyNotify > CurTime() then return end
		ply.NextSelfSupplyNotify = CurTime() + 1
		DarkRP.notify(ply, 1, 4, "You cannot self supply.")
	end
elseif CLIENT then
	function DarkRP.NotifyWithName(msg, name)
		local typ = types[name_to_id[name]]
		chat.AddText(typ.col, typ.name .. " | ", color_white, msg)
	end

	function DarkRP.NotifyWithID(msg, id)
		if !id then id=1 end
		local typ = types[id] or types[1]
		if not typ then return end
		chat.AddText(typ.col, typ.name .. " | ", color_white, msg)
	end
	net.Receive("DarkRP.NotifyWithID", function()
		local msg = net.ReadString()
		DarkRP.NotifyWithID(msg, name_to_id[net.ReadString()])
	end)

	hook.Add("OnPlayerChangedTeam", "DarkRP.JobInfo", function(ply, old, new)
		local t = RPExtraTeams[new]
		if t && t.info then
			chat.AddText(t.color, t.name .. " | ", color_white, RPExtraTeams[new].info)
		end
	end)
end

