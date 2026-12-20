-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_terms.lua
local termIDs = {
    ["name_taken"] = {id = 0, msg = "That name is taken!"},
    ["cannot_afford"] = {id = 1, msg = "You cannot afford this."},
    ["leave_current_gang"] = {id = 2, msg = "You must leave your current gang first."},
    ["command_cooldown"] = {id = 3, msg = "You're using commands too fast!"}
}

local termMsgs = {}
for k, v in pairs(termIDs) do
    termMsgs[v.id] = v.msg
end

local function GetTermID(term)
    return termIDs[term].id
end

if SERVER then
    util.AddNetworkString("Gangs.Term")
    util.AddNetworkString("Gangs.GangChat")
    util.AddNetworkString("Gangs.AllyChat")
    function Gangs.Term(ply, term)
        net.Start("Gangs.Term")
            net.WriteUInt(GetTermID(term), 4)
        net.Send(ply)
    end

    util.AddNetworkString("Gangs.Notify")
    function Gangs.Notify(receivers, msg)
        net.Start("Gangs.Notify")
            net.WriteString(msg)
        net.Send(receivers)
    end

	function Gangs.NotifyOnlineMembers(gang, msg)
		net.Start("Gangs.Notify")
			net.WriteString(msg)
		net.Send(Gangs.OnlineMembers(gang))
	end

    function Gangs.NotifyAll(msg)
        net.Start("Gangs.Notify")
            net.WriteString(msg)
        net.Broadcast()
    end

    function Gangs.SendGangChat(receivers, rankStr, col, nick, msg)
        net.Start("Gangs.GangChat")
            net.WriteString(rankStr)
            net.WriteUInt(math.Clamp(col.r, 0, 255), 8)
            net.WriteUInt(math.Clamp(col.g, 0, 255), 8)
            net.WriteUInt(math.Clamp(col.b, 0, 255), 8)
            net.WriteString(nick)
            net.WriteString(msg)
        net.Send(receivers)
    end

    function Gangs.SendAllyChat(receivers, gangName, rankStr, col, nick, msg)
        net.Start("Gangs.AllyChat")
            net.WriteString(gangName)
            net.WriteString(rankStr)
            net.WriteUInt(math.Clamp(col.r, 0, 255), 8)
            net.WriteUInt(math.Clamp(col.g, 0, 255), 8)
            net.WriteUInt(math.Clamp(col.b, 0, 255), 8)
            net.WriteString(nick)
            net.WriteString(msg)
        net.Send(receivers)
    end
elseif CLIENT then
    function Gangs.Notify(term)
        chat.AddText(Color(200, 50, 50), "Gangs | ", Color(250, 250, 250), term)
    end

    function Gangs.Term(term)
        local term_id = GetTermID(term)
        Gangs.Notify(termMsgs[term_id])
    end

    net.Receive("Gangs.Term", function()
        local termID = net.ReadUInt(4)
        Gangs.Notify(termMsgs[termID])
    end)

    net.Receive("Gangs.Notify", function()
        Gangs.Notify(net.ReadString())
    end)

    net.Receive("Gangs.GangChat", function()
        local rankStr = net.ReadString()
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local nick = net.ReadString()
        local msg = net.ReadString()
        chat.AddText(Color(200, 50, 50), "Gangs | ", Color(r, g, b), "[", rankStr, "] ", color_white, nick, ": ", color_white, msg)
    end)

    net.Receive("Gangs.AllyChat", function()
        local gangName = net.ReadString()
        local rankStr = net.ReadString()
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local nick = net.ReadString()
        local msg = net.ReadString()
        chat.AddText(Color(50, 200, 100), "Ally | ", Gangs.GetColor(gangName), "(", gangName, ") ", Color(r, g, b), "[", rankStr, "] ", color_white, nick, ": ", color_white, msg)
    end)
end
