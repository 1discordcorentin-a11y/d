-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_leaderboard.lua
FFA = FFA or {}
FFA.Leaderboard = FFA.Leaderboard or {}
FFA.Leaderboard.Data = {}
FFA.Leaderboard.CurrentTab = "kills"

local col_text = DankUI.TextColor
local col_panel = DankUI.Panel
local col_line = DankUI.Outline
local col_surface = Color(38, 38, 38)
local col_hover = Color(55, 55, 55, 110)
local col_dim = Color(150, 150, 150)
local col_accent = DankUI.CloudBlue
local col_selected = DankUI.CloudBlue

function FFA.Leaderboard.RequestData(sortType)
    net.Start("FFA.RequestLeaderboard")
        net.WriteString(sortType or "kills")
    net.SendToServer()
end

net.Receive("FFA.SendLeaderboard", function()
    local sortType = net.ReadString()
    local count = net.ReadUInt(8)

    local entries = {}
    for i = 1, count do
        table.insert(entries, {
            name = net.ReadString(),
            level = net.ReadUInt(8),
            kills = net.ReadUInt(32),
            deaths = net.ReadUInt(32),
            isOnline = net.ReadBool(),
        })
    end

    FFA.Leaderboard.Data = entries
    FFA.Leaderboard.CurrentTab = sortType

    if IsValid(FFA.Leaderboard.ListPanel) then
        FFA.Leaderboard.PopulateList()
    end
end)

local function ColumnPositions(w)
    return {
        rank = 34,
        name = 58,
        level = w * 0.52,
        kills = w * 0.65,
        deaths = w * 0.78,
        kd = w * 0.92,
    }
end

function FFA.Leaderboard.PopulateList()
    local scroll = FFA.Leaderboard.ListPanel
    if not IsValid(scroll) then return end

    scroll:Reset()

    local data = FFA.Leaderboard.Data
    if not data or #data == 0 then
        local empty = vgui.Create("DPanel", scroll)
        empty:SetTall(60)
        empty.Paint = function(_, pw, ph)
            draw.SimpleText("No leaderboard data available.", "dank_ui.small", pw / 2, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        scroll:AddItem(empty)
        return
    end

    local header = vgui.Create("DPanel", scroll)
    header:SetTall(28)
    header.Paint = function(_, pw, ph)
        local col = ColumnPositions(pw)
        draw.SimpleText("#", "dank_ui.small", col.rank, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Player", "dank_ui.small", col.name, ph / 2, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Level", "dank_ui.small", col.level, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Kills", "dank_ui.small", col.kills, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Deaths", "dank_ui.small", col.deaths, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("K/D", "dank_ui.small", col.kd, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(col_line)
        surface.DrawRect(0, ph - 1, pw, 1)
    end
    scroll:AddItem(header)

    local localName = IsValid(LocalPlayer()) and LocalPlayer():Nick() or ""

    for i, entry in ipairs(data) do
        local row = vgui.Create("DPanel", scroll)
        row:SetTall(34)
        row.Paint = function(_, pw, ph)
            local isLocal = entry.name == localName
            draw.RoundedBox(0, 0, 0, pw, ph, isLocal and col_panel or col_surface)

            local col = ColumnPositions(pw)
            local nameCol = isLocal and col_selected or col_text

            draw.SimpleText(i, "dank_ui.small", col.rank, ph / 2, i <= 3 and col_accent or col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if entry.isOnline then
                draw.RoundedBox(0, col.name - 12, ph / 2 - 3, 6, 6, col_selected)
            end

            local nameW = col.level - col.name - 30
            draw.SimpleText(FFA.FitText(entry.name or "Unknown", "dank_ui.small", nameW), "dank_ui.small", col.name, ph / 2, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(entry.level, "dank_ui.small", col.level, ph / 2, col_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(entry.kills, "dank_ui.small", col.kills, ph / 2, col_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(entry.deaths, "dank_ui.small", col.deaths, ph / 2, col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local kd = entry.deaths > 0 and math.Round(entry.kills / entry.deaths, 2) or entry.kills
            draw.SimpleText(kd, "dank_ui.small", col.kd, ph / 2, col_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            surface.SetDrawColor(col_line)
            surface.DrawOutlinedRect(0, 0, pw, ph)
        end
        scroll:AddItem(row)
    end
end

function FFA.Leaderboard.OpenMenu()
    if not LocalPlayer():InFFA() then return end
    if IsValid(FFA.Leaderboard.Frame) then FFA.Leaderboard.Frame:Remove() end

    local w, h = 760, 580
    local pad = 12

    FFA.Leaderboard.Frame = vgui.Create("dank_ui.frame")
    FFA.Leaderboard.Frame:SetSize(w, h)
    FFA.Leaderboard.Frame:Center()
    FFA.Leaderboard.Frame:SetTitle("FFA Leaderboard")
    FFA.Leaderboard.Frame:MakePopup()

    local activeTab = FFA.Leaderboard.CurrentTab or "kills"
    local tabs = {
        { name = "kills", label = "Top Kills" },
        { name = "level", label = "Top Level" },
    }

    local tabX = pad
    for _, tab in ipairs(tabs) do
        local btn = vgui.Create("DButton", FFA.Leaderboard.Frame)
        btn:SetPos(tabX, 40)
        btn:SetSize(120, 30)
        btn:SetText("")
        btn:SetCursor("hand")
        btn.Paint = function(s, bw, bh)
            local isActive = FFA.Leaderboard.CurrentTab == tab.name
            draw.RoundedBox(0, 0, 0, bw, bh, isActive and col_panel or (s:IsHovered() and col_hover or col_surface))
            draw.SimpleText(tab.label, "dank_ui.small", bw / 2, bh / 2, isActive and col_text or col_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if isActive then
                draw.RoundedBox(0, 0, bh - 2, bw, 2, col_accent)
            end
            surface.SetDrawColor(col_line)
            surface.DrawOutlinedRect(0, 0, bw, bh)
        end
        btn.DoClick = function()
            surface.PlaySound("buttons/button14.wav")
            FFA.Leaderboard.CurrentTab = tab.name
            FFA.Leaderboard.RequestData(tab.name)
        end
        tabX = tabX + 126
    end

    local scroll = vgui.Create("dank_ui.scroll", FFA.Leaderboard.Frame)
    scroll:SetPos(pad, 80)
    scroll:SetSize(w - pad * 2, h - 80 - pad)
    scroll:SetSpacing(2)
    scroll:SetPadding(0)

    FFA.Leaderboard.ListPanel = scroll

    FFA.Leaderboard.RequestData(activeTab)

    if FFA.Leaderboard.Data and #FFA.Leaderboard.Data > 0 then
        FFA.Leaderboard.PopulateList()
    end
end

concommand.Add("ffa_leaderboard", function()
    FFA.Leaderboard.OpenMenu()
end)


