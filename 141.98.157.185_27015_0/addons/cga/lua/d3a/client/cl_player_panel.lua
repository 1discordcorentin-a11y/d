-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_player_panel.lua
local fr
local spacing = 5
local info_labels = {}
local ply 

local steamid_buttons = {
    ["SteamID"] = function(steamid) return steamid end,
    ["SteamID64"] = function(steamid) return util.SteamIDTo64(steamid) end,
}
local function SteamIDPanel(pnl, steamid)
	local avatar = vgui.Create("AvatarImage", pnl)
	if ply then
		avatar:SetPlayer(ply, 64)
	end
	avatar:SetSize(64, 64)
	avatar:SetPos(spacing, pnl:GetTall() / 2- avatar:GetTall() / 2)
    local count, next_x = table.Count(steamid_buttons), avatar:GetWide() + avatar.x + spacing
    for name, getText in pairs(steamid_buttons) do
        local btn = vgui.Create("DButton", pnl)
        btn:SetSize(((pnl:GetWide() - avatar:GetWide()) / count) - (spacing * count), pnl:GetTall() - (spacing * 2))
        btn:SetPos(next_x, spacing)
        btn:SetText("Copy " .. name)
        btn.DoClick = function() 
            SetClipboardText(getText(steamid))
        end
        next_x = btn.x + btn:GetWide() + spacing
    end
end

local history_buttons = {
    [1] = "Bans",
    [2] = "Jails",
    [3] = "Mutes"
}

local BANS, JAILS, MUTES = 1, 2, 3
local translations = {
    [BANS] = "ban count",
    [JAILS] = "jail count",
    [MUTES] = "mute count"
}
local function AddData(id, data)
    for k, ban in SortedPairsByMemberValue(data, "Time", true) do
        local date = id == BANS and os.date( "%d/%m/%Y" , ban.Time) or ban.Time
        fr.data:AddLine(date, ban.A_SteamID, ban.Length / 60 .. " minutes", ban.Reason)
    end 
    local translation = translations[id]
    info_labels[translation]:SetText(table.Count(data))
    info_labels[translation]:SizeToContents()
    local lbl = info_labels[translation]
    info_labels[translation]:SetPos(lbl:GetParent():GetWide() / 2 - lbl:GetWide() / 2, lbl.y)
    fr.data:SetVisible(true)
end

net.Receive("CGA.PlayerData", function()
    AddData(net.ReadUInt(4), net.ReadTable())
end)

local function RequestData(steamid, id)
    net.Start("CGA.PlayerData")
        net.WriteUInt(id, 4)
        net.WriteString(steamid)
    net.SendToServer()
end

local function HistoryPanel(pnl, steamid)
    local count, next_x = table.Count(history_buttons), spacing
    for id, name in pairs(history_buttons) do
        local btn = vgui.Create("DButton", pnl)
        btn:SetSize((pnl:GetWide() / count) - (spacing + spacing / count), pnl:GetTall() - (spacing * 2))
        btn:SetPos(next_x, spacing)
        btn:SetText("View " .. name)
        btn.DoClick = function() 
            fr.data:Clear()
            RequestData(steamid, id)
        end
        next_x = btn.x + btn:GetWide() + spacing
    end
end

local function InfoPanel(pnl, steamid, infos)
    local count, next_x, next_y = table.Count(infos), spacing, spacing
    for name, value in pairs(infos) do
        local info_pnl = vgui.Create("DPanel", pnl)
        info_pnl:SetSize((pnl:GetWide() / count) - (spacing + spacing / count), pnl:GetTall() - (spacing * 2))
        info_pnl:SetPos(next_x, spacing)
        local title = DankUI.CreateLabel(info_pnl, name, "dank_ui.small")
        title:SetPos(info_pnl:GetWide() / 2 - title:GetWide() / 2, info_pnl:GetTall() / 2 - (title:GetTall() / 2 * 2))
        local info = DankUI.CreateLabel(info_pnl, value, "dank_ui.small")
        info:SetPos(info_pnl:GetWide() / 2 - info:GetWide() / 2, title.y + title:GetTall())
        info_labels[name] = info
        next_x = info_pnl.x + info_pnl:GetWide() + spacing
    end
end

local panels = {
    [1] = SteamIDPanel,
    [2] = HistoryPanel,
    [3] = InfoPanel
}

function D3A.OpenPlayerMenu(name, steamid, rank, info)
    fr = Cloud.CreateFrame(650, 600, name .. " ~ " .. rank)
    local next_y = 29
    for k, v in SortedPairs(panels) do
        local pnl = vgui.Create("DPanel", fr)
        pnl:SetSize(fr:GetWide(), 64 + (spacing * 2))
        pnl:SetPos(0, next_y)
        v(pnl, steamid, info)
        next_y = next_y + pnl:GetTall() - 1
    end
    local message = DankUI.CreateLabel(fr, "Press any view to show data here.", "dank_ui.medium")
    message:SetPos(fr:GetWide() / 2 - message:GetWide() / 2, (next_y + (fr:GetTall() - next_y) - 30) - message:GetWide() / 2)
    fr.data = vgui.Create( "DListView", fr)
    fr.data:SetSize(fr:GetWide(), fr:GetTall() - next_y)
    fr.data:SetPos(0, next_y)
    fr.data:SetMultiSelect( false )
    fr.data:AddColumn("Date")
    fr.data:AddColumn("Admin")
    fr.data:AddColumn("Length")
    fr.data:AddColumn("Reason")
    for i=0, 50 do
        fr.data:AddLine("today", "bob", "1 year", "pooed pants")
    end
    fr.data:SetVisible(false)
end

net.Receive("CGA.PlayerMenu", function()
	ply = nil
	local name, steamid, rank
	if net.ReadBit() == 1 then
		ply = net.ReadPlayer()
		name = Cloud.NameAndSteamID(ply)
		steamid = ply:SteamID()
		rank = ply:GetUserGroup()
	else
		name = net.ReadString() .. " (%s)"
		steamid = net.ReadString()
		name = string.format(name, steamid)
		rank = net.ReadString()
	end
    D3A.OpenPlayerMenu(name, steamid, rank, net.ReadTable())
end)
