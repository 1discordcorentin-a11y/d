-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_ffa.lua
FFA = FFA or {}
FFA.Menu = FFA.Menu or {}

local col_text = DankUI.TextColor
local col_panel = DankUI.Panel
local col_line = DankUI.Outline
local col_surface = Color(38, 38, 38)
local col_sunken = DankUI.Background
local col_hover = Color(55, 55, 55, 110)
local col_dim = Color(150, 150, 150)
local col_accent = DankUI.CloudBlue
local col_selected = DankUI.CloudBlue
local col_bad = DankUI.Red
local col_chat_prefix = DankUI.CloudBlue
local col_chat_text = Color(255, 255, 255)

function FFA.FitText(text, font, maxW)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxW then return text end

    local trimmed = text
    while #trimmed > 1 and surface.GetTextSize(trimmed .. "..") > maxW do
        trimmed = string.sub(trimmed, 1, #trimmed - 1)
    end
    return trimmed .. ".."
end

function FFA.CloseAllMenus()
    if IsValid(FFA.Menu.Frame) then FFA.Menu.Frame:Remove() end
    if FFA.Weapons and IsValid(FFA.Weapons.Menu) then FFA.Weapons.Menu:Remove() end
    if FFA.Leaderboard and IsValid(FFA.Leaderboard.Frame) then FFA.Leaderboard.Frame:Remove() end
    if FFA.Killstreak then
        if IsValid(FFA.Killstreak.SelectionMenu) then FFA.Killstreak.SelectionMenu:Remove() end
        FFA.Killstreak.ActivatingStreak = nil
        FFA.Killstreak.ActivationStartTime = 0
        FFA.Killstreak.ActivationSent = false
        FFA.Killstreak.SlotSelectionMode = false
    end
    if FFA.Camo and FFA.Camo.CloseMenu then FFA.Camo.CloseMenu() end
    if FFA.HUD then FFA.HUD.ScoreboardVisible = false end
end

net.Receive("FFA.CloseMenus", function()
    FFA.CloseAllMenus()
end)

function FFA.Menu.Open()
    if not LocalPlayer():InFFA() then return end
    if IsValid(FFA.Menu.Frame) then FFA.Menu.Frame:Remove() end

    local w, h = 520, 440

    FFA.Menu.Frame = vgui.Create("dank_ui.frame")
    FFA.Menu.Frame:SetSize(w, h)
    FFA.Menu.Frame:Center()
    FFA.Menu.Frame:SetTitle("Free For All")
    FFA.Menu.Frame:MakePopup()

    FFA.Menu.Frame.OnKeyCodePressed = function(self, key)
        if key == KEY_F4 then
            self:Close()
        end
    end

    local stats = vgui.Create("DPanel", FFA.Menu.Frame)
    stats:Dock(TOP)
    stats:DockMargin(16, 44, 16, 10)
    stats:SetTall(116)
    stats.Paint = function(_, pw, ph)
        draw.RoundedBox(0, 0, 0, pw, ph, col_surface)
        surface.SetDrawColor(col_line)
        surface.DrawOutlinedRect(0, 0, pw, ph)

        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        draw.SimpleText("Level " .. lp:GetFFALevel(), "dank_ui.20", 16, 14, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(lp:GetFFARank(), "dank_ui.small", pw - 16, 18, lp:GetFFARankColor() or col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        local progress = lp:GetFFAXPProgress()
        local barX, barY, barW, barH = 16, 44, pw - 32, 10
        draw.RoundedBox(8, barX, barY, barW, barH, col_sunken)
        local frac = math.Clamp(progress / 100, 0, 1)
        if frac > 0 then
            draw.RoundedBox(8, barX, barY, barW * frac, barH, col_accent)
        end
        draw.SimpleText(math.floor(progress) .. "% to next level", "dank_ui.small", 16, 60, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local statY = 86
        draw.SimpleText("Kills", "dank_ui.small", 16, statY, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(lp:GetFFAKills(), "dank_ui.small", 60, statY, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("Deaths", "dank_ui.small", 120, statY, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(lp:GetFFADeaths(), "dank_ui.small", 180, statY, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("K/D", "dank_ui.small", 240, statY, col_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(lp:GetFFAKDR(), "dank_ui.small", 280, statY, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.SimpleText("Match " .. lp:GetFFAMatchKills() .. " / " .. lp:GetFFAMatchDeaths(), "dank_ui.small", pw - 16, statY, col_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local actions = {
        {
            text = "Change Loadout",
            func = function()
                if FFA.Weapons and FFA.Weapons.OpenMenu then FFA.Weapons.OpenMenu() end
            end,
        },
        {
            text = "Killstreaks",
            func = function()
                if FFA.Killstreak and FFA.Killstreak.OpenSelectionMenu then FFA.Killstreak.OpenSelectionMenu() end
            end,
        },
        {
            text = "Camos",
            func = function()
                if FFA.Camo and FFA.Camo.OpenMenu then FFA.Camo.OpenMenu() end
            end,
        },
        {
            text = "Leaderboard",
            func = function()
                if FFA.Leaderboard and FFA.Leaderboard.OpenMenu then FFA.Leaderboard.OpenMenu() end
            end,
        },
    }

    for _, action in ipairs(actions) do
        local btn = vgui.Create("DButton", FFA.Menu.Frame)
        btn:Dock(TOP)
        btn:DockMargin(16, 0, 16, 6)
        btn:SetTall(38)
        btn:SetText("")
        btn:SetCursor("hand")
        btn.Paint = function(s, bw, bh)
            draw.RoundedBox(0, 0, 0, bw, bh, s:IsHovered() and col_hover or col_panel)
            draw.SimpleText(action.text, "dank_ui.small", 16, bh / 2, col_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if s:IsHovered() then
                draw.RoundedBox(0, bw - 3, 0, 3, bh, col_accent)
            end
            surface.SetDrawColor(s:IsHovered() and col_accent or col_line)
            surface.DrawOutlinedRect(0, 0, bw, bh)
        end
        btn.DoClick = function()
            surface.PlaySound("buttons/button14.wav")
            FFA.Menu.Frame:Remove()
            action.func()
        end
    end

    local leaveBtn = vgui.Create("DButton", FFA.Menu.Frame)
    leaveBtn:Dock(BOTTOM)
    leaveBtn:DockMargin(16, 10, 16, 16)
    leaveBtn:SetTall(40)
    leaveBtn:SetText("")
    leaveBtn:SetCursor("hand")
    leaveBtn.Paint = function(s, bw, bh)
        draw.RoundedBox(0, 0, 0, bw, bh, s:IsHovered() and col_hover or col_panel)
        draw.SimpleText("Leave FFA", "dank_ui.small", bw / 2, bh / 2, col_bad, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(s:IsHovered() and col_bad or col_line)
        surface.DrawOutlinedRect(0, 0, bw, bh)
    end
    leaveBtn.DoClick = function()
        surface.PlaySound("buttons/button10.wav")
        FFA.Menu.Frame:Remove()
        LocalPlayer():ConCommand("ffa_leave")
    end
end

concommand.Add("ffa_menu", function()
    FFA.Menu.Open()
end)

hook.Add("PlayerBindPress", "FFA.BlockSpawnContextMenu", function(ply, bind, pressed)
    if not pressed or ply ~= LocalPlayer() then return end
    if not ply.InFFA or not ply:InFFA() then return end
    local b = string.lower(bind)
    if string.find(b, "+menu_context") then return true end
    if string.find(b, "+menu") and not string.find(b, "context") then return true end
    if string.find(b, "gm_showspare1") then return true end
end)

hook.Add("ShowSpare2", "FFA.BlockF4", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.InFFA or not ply:InFFA() then return end
    FFA.Menu.Open()
    return true
end)

net.Receive("FFA.JoinZone", function()
    if not IsValid(LocalPlayer()) then return end
    chat.AddText(col_chat_prefix, "FFA | ", col_chat_text, "You joined Free For All. Type ", col_accent, "!ffa", col_text, " or ", col_accent, "!leave", col_text, " to exit.")
end)

net.Receive("FFA.LeaveZone", function()
    if not IsValid(LocalPlayer()) then return end

    FFA.CloseAllMenus()

    chat.AddText(col_chat_prefix, "FFA | ", col_chat_text, "You left Free For All.")
end)

net.Receive("FFA.DuelRequest", function()
    net.ReadEntity()
    local challengerName = net.ReadString()

    chat.AddText(col_chat_prefix, "FFA | ", col_chat_text, challengerName .. " challenged you to a duel. Type ", col_accent, "!accept", col_text, " to accept.")
    surface.PlaySound("buttons/button17.wav")
end)

net.Receive("FFA.DuelEnd", function()
    local winner = net.ReadEntity()
    local winnerName = net.ReadString()
    local score1 = net.ReadUInt(8)
    local score2 = net.ReadUInt(8)

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if IsValid(winner) and winner == ply then
        chat.AddText(col_chat_prefix, "FFA | ", col_chat_text, "You won the duel. (" .. score1 .. " - " .. score2 .. ")")
    else
        chat.AddText(col_chat_prefix, "FFA | ", col_chat_text, "Duel over. " .. winnerName .. " wins. (" .. score1 .. " - " .. score2 .. ")")
    end

    surface.PlaySound("buttons/button15.wav")
end)


