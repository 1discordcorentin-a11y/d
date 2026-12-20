-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_hud.lua
FFA = FFA or {}
FFA.HUD = FFA.HUD or {}
FFA.HUD.ScoreboardVisible = false

local COLOR_BG_DARK = Color(38, 42, 46)
local COLOR_BG_LIGHT = Color(47, 52, 57)
local COLOR_TRACK = Color(20, 20, 20, 200)
local COLOR_HEALTH = Color(160, 50, 50)
local COLOR_ARMOR = Color(20, 80, 207)
local COLOR_ACCENT = DankUI.CloudBlue
local COLOR_WHITE = Color(240, 240, 240)
local COLOR_TEXT = Color(215, 215, 215)
local COLOR_GREEN = Color(0, 255, 0)
local COLOR_SPEED = Color(20, 80, 207)

local ksColor = Color(COLOR_ACCENT.r, COLOR_ACCENT.g, COLOR_ACCENT.b, 255)
local ksFill = Color(COLOR_ACCENT.r, COLOR_ACCENT.g, COLOR_ACCENT.b, 40)
local speedColor = Color(COLOR_SPEED.r, COLOR_SPEED.g, COLOR_SPEED.b, 255)

local COLOR_CHAT_PREFIX = DankUI.CloudBlue
local COLOR_CHAT_TEXT = Color(255, 255, 255)

local SCOREBOARD_PANEL = Color(38, 38, 38, 249)
local SCOREBOARD_ROW = Color(32, 32, 32, 200)
local SCOREBOARD_OUTLINE = DankUI.Outline
local SCOREBOARD_WHITE = Color(250, 250, 250)
local SCOREBOARD_PING_GOOD = Color(50, 200, 50, 255)
local SCOREBOARD_PING_BAD = Color(150, 80, 50, 255)

hook.Add("HUDPaint", "FFA.DrawHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:InFFA() then return end
    if not ply:Alive() then

        local scrW, scrH = ScrW(), ScrH()
        draw.RoundedBox(6, scrW / 2 - 120, scrH / 2 - 25, 240, 50, COLOR_BG_DARK)
        draw.SimpleText("Respawning...", "cg.font.24", scrW / 2, scrH / 2, COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    if ply:GetNetVar("ffaInAirstrike") then return end

    local scrW, scrH = ScrW(), ScrH()

    local hpBarX = 20
    local nextY = scrH - 180

    local killstreak = ply:GetFFAKillstreak()
    local ksBoxW, ksBoxH = 200, 25

    local pulse = math.abs(math.sin(CurTime() * 3)) * 30
    ksColor.a = 180 + pulse

    draw.RoundedBox(6, hpBarX - 2, nextY - 2, ksBoxW + 4, ksBoxH + 4, COLOR_BG_DARK)

    local ksText
    local nextKS = FFA.Config and FFA.Config.Killstreaks
    if nextKS then
        local nextStreak = nil
        for threshold, _ in SortedPairs(nextKS) do
            if killstreak < threshold then
                nextStreak = threshold
                break
            end
        end
        if nextStreak then
            ksText = "Streak: " .. killstreak .. " / " .. nextStreak
        else
            ksText = "STREAK: " .. killstreak .. " - READY"
        end
    else
        if killstreak > 0 then
            ksText = "Killstreak: " .. killstreak
        else
            ksText = "Killstreak: 0"
        end
    end

    draw.RoundedBox(6, hpBarX, nextY, ksBoxW, ksBoxH, ksFill)
    draw.SimpleText(ksText, "cg.font.14", hpBarX + ksBoxW / 2, nextY + ksBoxH / 2, ksColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local level = ply:GetFFALevel()
    local xpProgress = ply:GetFFAXPProgress()
    local rankName = ply:GetFFARank()
    local rankColor = ply:GetFFARankColor()

    local lvlX, lvlY = 20, 10
    local lvlW, lvlH = 220, 55

    draw.RoundedBox(6, lvlX, lvlY, lvlW, lvlH, COLOR_BG_DARK)

    draw.SimpleText(rankName, "cg.font.14", lvlX + 10, lvlY + 8, rankColor or COLOR_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Level " .. level, "cg.font.20", lvlX + lvlW - 10, lvlY + 6, COLOR_ACCENT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    local xpBarX = lvlX + 5
    local xpBarY = lvlY + 34
    local xpBarW = lvlW - 10
    local xpBarH = 14

    draw.RoundedBox(6, xpBarX, xpBarY, xpBarW, xpBarH, COLOR_TRACK)
    local xpFrac = math.Clamp(xpProgress / 100, 0, 1)
    if xpFrac > 0 then
        draw.RoundedBox(6, xpBarX, xpBarY, xpBarW * xpFrac, xpBarH, COLOR_ACCENT)
    end
    draw.SimpleText(math.floor(xpProgress) .. "%", "cg.font.12", lvlX + lvlW / 2, xpBarY + xpBarH / 2, COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local kills = ply:GetFFAMatchKills()
    local deaths = ply:GetFFAMatchDeaths()

    local kdW, kdH = 240, 74
    local kdX = scrW / 2 - kdW / 2
    local kdY = 10

    draw.RoundedBox(6, kdX, kdY, kdW, kdH, COLOR_BG_DARK)
    draw.RoundedBox(6, kdX, kdY, kdW, 20, COLOR_BG_LIGHT)

    local roundText = "Round " .. (FFA.HUD.CurrentRound or 1) .. " / " .. (FFA.HUD.MaxRounds or 10)
    draw.SimpleText(roundText, "cg.font.12", kdX + kdW / 2, kdY + 10, COLOR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText("KILLS", "cg.font.12", kdX + 16, kdY + 28, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(kills, "cg.font.24", kdX + 16, kdY + 40, COLOR_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    draw.SimpleText("DEATHS", "cg.font.12", kdX + kdW - 16, kdY + 28, COLOR_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(deaths, "cg.font.24", kdX + kdW - 16, kdY + 40, COLOR_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    if killstreak > 0 then
        draw.SimpleText("STREAK", "cg.font.12", kdX + kdW / 2, kdY + 28, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(killstreak, "cg.font.24", kdX + kdW / 2, kdY + 40, COLOR_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    if ply:GetNetVar("ffaSpeedBoost") then
        local speedX = scrW / 2
        local speedY = scrH - 120
        local pulse2 = math.abs(math.sin(CurTime() * 4)) * 50
        speedColor.a = 200 + pulse2
        draw.SimpleText("SPEED BOOST", "cg.font.20", speedX, speedY, speedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

hook.Add("ScoreboardShow", "FFA.ShowScoreboard", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InFFA() then return end

    if IsValid(CGRPLawPanel) then
        CGRPLawPanel:SetVisible(false)
    end

    FFA.HUD.ScoreboardVisible = true
    return true
end)

hook.Add("ScoreboardHide", "FFA.HideScoreboard", function()
    FFA.HUD.ScoreboardVisible = false

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InFFA() then return end

    if IsValid(CGRPLawPanel) then
        CGRPLawPanel:SetVisible(false)
    end

    return true
end)

hook.Add("HUDPaint", "FFA.DrawScoreboard", function()
    if not FFA.HUD.ScoreboardVisible then return end

    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InFFA() then return end

    local scrW, scrH = ScrW(), ScrH()

    local sbW, sbH = 620, 500
    local sbX = scrW / 2 - sbW / 2
    local sbY = scrH / 2 - sbH / 2

    draw.RoundedBox(0, sbX, sbY, sbW, sbH, SCOREBOARD_PANEL)
    surface.SetDrawColor(SCOREBOARD_OUTLINE)
    surface.DrawOutlinedRect(sbX, sbY, sbW, sbH)

    local roundInfo = "Round " .. (FFA.HUD.CurrentRound or 1) .. " / " .. (FFA.HUD.MaxRounds or 10)
    draw.SimpleText("Free For All", "scoreboard.header", sbX + 16, sbY + 16, SCOREBOARD_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(roundInfo, "scoreboard.header", sbX + sbW - 16, sbY + 16, SCOREBOARD_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    local headerY = sbY + 46
    local colPlayer = sbX + 16
    local colLevel = sbX + 300
    local colKills = sbX + 370
    local colDeaths = sbX + 440
    local colStreak = sbX + 510
    local colPing = sbX + 580

    draw.SimpleText("Player", "scoreboard.header", colPlayer, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Level", "scoreboard.header", colLevel, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Kills", "scoreboard.header", colKills, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Deaths", "scoreboard.header", colDeaths, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Streak", "scoreboard.header", colStreak, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Ping", "scoreboard.header", colPing, headerY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    if not FFA.HUD.ScoreboardPlayers or (FFA.HUD.ScoreboardNextRebuild or 0) < CurTime() then
        local ffaList = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:InFFA() then
                table.insert(ffaList, p)
            end
        end
        table.sort(ffaList, function(a, b)
            return (a:GetFFAMatchKills()) > (b:GetFFAMatchKills())
        end)
        FFA.HUD.ScoreboardPlayers = ffaList
        FFA.HUD.ScoreboardNextRebuild = CurTime() + 0.5
    end
    local ffaPlayers = FFA.HUD.ScoreboardPlayers

    local rowY = headerY + 26
    local rowH = 30

    for i, p in ipairs(ffaPlayers) do
        if not IsValid(p) then continue end
        if rowY + rowH > sbY + sbH - 10 then break end

        draw.RoundedBox(0, sbX + 8, rowY, sbW - 16, rowH - 2, SCOREBOARD_ROW)
        surface.SetDrawColor(SCOREBOARD_OUTLINE)
        surface.DrawOutlinedRect(sbX + 8, rowY, sbW - 16, rowH - 2)

        local isLocal = p == ply
        local nameColor = isLocal and DankUI.CloudBlue or SCOREBOARD_WHITE
        local playerName = p:Nick()
        if #playerName > 26 then playerName = string.sub(playerName, 1, 26) .. ".." end

        local textY = rowY + (rowH - 2) / 2

        draw.SimpleText(playerName, "scoreboard.header", colPlayer, textY, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(p:GetFFALevel(), "scoreboard.header", colLevel, textY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(p:GetFFAMatchKills(), "scoreboard.header", colKills, textY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(p:GetFFAMatchDeaths(), "scoreboard.header", colDeaths, textY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(p:GetFFAKillstreak(), "scoreboard.header", colStreak, textY, SCOREBOARD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local ping = p:Ping()
        draw.SimpleText(ping, "scoreboard.header", colPing, textY, ping < 320 and SCOREBOARD_PING_GOOD or SCOREBOARD_PING_BAD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        rowY = rowY + rowH
    end
end)

hook.Add("HUDDrawDeathNotice", "FFA.NoDeathNotice", function()
    local ply = LocalPlayer()
    if IsValid(ply) and ply.InFFA and ply:InFFA() then return true end
end)

net.Receive("FFA.LevelUp", function()
    local level = net.ReadUInt(8)
    local levelsGained = net.ReadUInt(8)

    surface.PlaySound("garrysmod/ui_click.wav")

    chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_ACCENT, "You reached Level " .. level .. "!")
end)

net.Receive("FFA.MatchEnd", function()
    local winner = net.ReadEntity()
    local winnerName = net.ReadString()
    local winnerKills = net.ReadUInt(16)

    local ply = LocalPlayer()

    chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_WHITE, "Match Over! ")
    chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_ACCENT, winnerName, COLOR_WHITE, " wins with ", COLOR_GREEN, tostring(winnerKills), COLOR_WHITE, " kills!")

    if IsValid(winner) and winner == ply then
        chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_ACCENT, "You won the match! +1000 XP")
        surface.PlaySound("garrysmod/ui_click.wav")
    end

    surface.PlaySound("buttons/button15.wav")
end)

net.Receive("FFA.MatchStart", function()
    chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_GREEN, "New match started! Get fragging!")
    surface.PlaySound("buttons/button17.wav")
end)

net.Receive("FFA.RoundUpdate", function()
    local round = net.ReadUInt(8)
    local maxRounds = net.ReadUInt(8)

    FFA.HUD.CurrentRound = round
    FFA.HUD.MaxRounds = maxRounds

    chat.AddText(COLOR_CHAT_PREFIX, "FFA | ", COLOR_WHITE, "Round ", COLOR_ACCENT, tostring(round), COLOR_WHITE, " of ", COLOR_ACCENT, tostring(maxRounds))
end)

FFA.Hitmarker = FFA.Hitmarker or {}
FFA.Hitmarker.LastHit = 0
FFA.Hitmarker.IsCritical = false
FFA.Hitmarker.Duration = 0.2

local hitmarkerColor = Color(255, 255, 255, 255)

net.Receive("FFA.HitmarkerHit", function()
    local isCritical = net.ReadBool()
    net.ReadUInt(8)

    FFA.Hitmarker.LastHit = CurTime()
    FFA.Hitmarker.IsCritical = isCritical

    if isCritical then
        surface.PlaySound("buttons/button15.wav")
    else
        surface.PlaySound("buttons/button14.wav")
    end
end)

hook.Add("HUDPaint", "FFA.DrawHitmarker", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InFFA() then return end

    local elapsed = CurTime() - FFA.Hitmarker.LastHit
    if elapsed > FFA.Hitmarker.Duration then return end

    local alpha = math.Clamp(255 * (1 - elapsed / FFA.Hitmarker.Duration), 0, 255)

    if FFA.Hitmarker.IsCritical then
        hitmarkerColor.r, hitmarkerColor.g, hitmarkerColor.b = 255, 50, 50
    else
        hitmarkerColor.r, hitmarkerColor.g, hitmarkerColor.b = 255, 255, 255
    end
    hitmarkerColor.a = alpha

    local cx = ScrW() / 2
    local cy = ScrH() / 2
    local size = 10
    local gap = 3
    local thickness = 2

    surface.SetDrawColor(hitmarkerColor)

    surface.DrawRect(cx - size - gap, cy - size - gap, thickness, size)
    surface.DrawRect(cx - size - gap, cy - size - gap, size, thickness)

    surface.DrawRect(cx + gap, cy - size - gap, thickness, size)
    surface.DrawRect(cx + gap, cy - size - gap, size, thickness)

    surface.DrawRect(cx - size - gap, cy + gap, thickness, size)
    surface.DrawRect(cx - size - gap, cy + gap + size - thickness, size, thickness)

    surface.DrawRect(cx + gap, cy + gap, thickness, size)
    surface.DrawRect(cx + gap, cy + gap + size - thickness, size, thickness)
end)


