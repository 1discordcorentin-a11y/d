-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_19_ironclad_progression.lua
-- ============================================================================
-- IRONCLAD OMEGA V130 ULTIMATE - PLAYER PROGRESSION, DAILY STREAK & QUESTS
-- Психология вовлечения и удержания уровня AAA-игры (без "донатной помойки")
-- Команды: !прогресс, !квесты, !награды, !streak, !quests
-- ============================================================================

AddCSLuaFile()

_G.Ironclad = _G.Ironclad or {}
Ironclad.Prog = Ironclad.Prog or {}

Ironclad.Prog.Ranks = {
    { lv = 1, xp = 0,     title = "Новичок",           col = Color(165, 185, 210) },
    { lv = 2, xp = 150,   title = "Исследователь",     col = Color(0, 210, 255)   },
    { lv = 3, xp = 450,   title = "Свой Человек",      col = Color(60, 230, 145)  },
    { lv = 4, xp = 950,   title = "Мастер Песочницы",  col = Color(140, 120, 255) },
    { lv = 5, xp = 1700,  title = "Ветеран",           col = Color(255, 175, 55)  },
    { lv = 6, xp = 2800,  title = "Архитектор",        col = Color(255, 90, 140)  },
    { lv = 7, xp = 4500,  title = "Легенда Сервера",   col = Color(255, 215, 70)  },
    { lv = 8, xp = 7000,  title = "Хранитель Империи", col = Color(0, 255, 210)   },
}

Ironclad.Prog.StreakRewards = { 40, 70, 110, 160, 220, 300, 500 }

Ironclad.Prog.DailyQuests = {
    { id = "q_time",  name = "Свой ритм",       desc = "Проведи 20 минут на сервере за сегодня",        goal = 20, rewardPts = 90, rewardXP = 60 },
    { id = "q_act",   name = "Творец и Боец",   desc = "Построй 15 пропов или одержи 3 победы/убийства", goal = 15, rewardPts = 75, rewardXP = 50 },
    { id = "q_chat",  name = "Живое общение",   desc = "Напиши 5 сообщений в чат сервера",              goal = 5,  rewardPts = 60, rewardXP = 40 },
}

function Ironclad.Prog.GetRankByXP(xp)
    local x = tonumber(xp) or 0
    local cur = Ironclad.Prog.Ranks[1]
    local nxt = Ironclad.Prog.Ranks[2]
    for i = 1, #Ironclad.Prog.Ranks do
        if x >= Ironclad.Prog.Ranks[i].xp then
            cur = Ironclad.Prog.Ranks[i]
            nxt = Ironclad.Prog.Ranks[i + 1]
        end
    end
    return cur, nxt
end

-- ============================================================================
-- SERVER: SQLITE, СЕРИЯ ДНЕЙ, XP, АВТО-ЗАЧЁТ МИКРО-КВЕСТОВ
-- ============================================================================
if SERVER then
    util.AddNetworkString("IC_Prog_Open")
    util.AddNetworkString("IC_Prog_Sync")

    local sql_Query  = sql.Query
    local sql_SQLStr = sql.SQLStr
    local os_date    = os.date
    local IsValid    = IsValid

    sql_Query([[
        CREATE TABLE IF NOT EXISTS ironclad_v130_progression (
            steamid64 TEXT PRIMARY KEY,
            xp INTEGER NOT NULL DEFAULT 0,
            streak INTEGER NOT NULL DEFAULT 1,
            last_day TEXT NOT NULL DEFAULT '',
            q_day TEXT NOT NULL DEFAULT '',
            q_time INTEGER NOT NULL DEFAULT 0,
            q_act INTEGER NOT NULL DEFAULT 0,
            q_chat INTEGER NOT NULL DEFAULT 0,
            q_done TEXT NOT NULL DEFAULT ''
        )
    ]])

    local cache = {}

    local function IsEliteBonus(ply)
        if not IsValid(ply) then return false end
        local g = string.lower(tostring(ply:GetUserGroup() or ""))
        return g == "vip" or g == "premium" or g == "superadmin" or g == "admin" or Ironclad.IsMasterOwner(ply)
    end

    local function SavePlayerProg(sid64)
        local d = cache[sid64]
        if not d then return end
        sql_Query(string.format(
            "REPLACE INTO ironclad_v130_progression (steamid64, xp, streak, last_day, q_day, q_time, q_act, q_chat, q_done) VALUES (%s, %d, %d, %s, %s, %d, %d, %d, %s)",
            sql_SQLStr(sid64), d.xp, d.streak, sql_SQLStr(d.last_day), sql_SQLStr(d.q_day), d.q_time, d.q_act, d.q_chat, sql_SQLStr(d.q_done)
        ))
    end

    local function SyncNW(ply, d)
        if not IsValid(ply) or not d then return end
        local r = Ironclad.Prog.GetRankByXP(d.xp)
        ply:SetNWInt("IC_Prog_XP", d.xp)
        ply:SetNWInt("IC_Prog_Level", r.lv)
        ply:SetNWString("IC_Prog_Title", r.title)
        ply:SetNWInt("IC_Prog_Streak", d.streak)
    end

    local function GiveXP(ply, amount, reason)
        if not IsValid(ply) or not (Ironclad and Ironclad.Settings and Ironclad.Settings.psyche_enabled) then return end
        local sid64 = ply:SteamID64()
        local d = cache[sid64]
        if not d then return end

        local mult = IsEliteBonus(ply) and 1.35 or 1.0
        local gain = math.max(1, math.floor(amount * mult))
        local oldRank = Ironclad.Prog.GetRankByXP(d.xp)
        d.xp = d.xp + gain
        local newRank = Ironclad.Prog.GetRankByXP(d.xp)
        SyncNW(ply, d)
        SavePlayerProg(sid64)

        if newRank.lv > oldRank.lv then
            local bonusPts = math.floor(newRank.lv * 250 * Ironclad.GetEconomyMultiplier())
            Ironclad.Money.Add(ply, bonusPts, "Новый ранг " .. newRank.title)
            Ironclad.SendNotify(ply, "НОВЫЙ РАНГ: " .. newRank.title .. "! Награда: +" .. Ironclad.Money.FormatWithName(bonusPts), "prestige", 7)
        end
    end

    local function CheckQuest(ply, qField, delta)
        if not IsValid(ply) or not (Ironclad and Ironclad.Settings and Ironclad.Settings.psyche_enabled) then return end
        local sid64 = ply:SteamID64()
        local d = cache[sid64]
        if not d then return end

        local today = os_date("%Y-%m-%d")
        if d.q_day ~= today then
            d.q_day = today
            d.q_time, d.q_act, d.q_chat, d.q_done = 0, 0, 0, ""
        end

        if string.find(d.q_done, qField, 1, true) then return end
        d[qField] = (d[qField] or 0) + delta

        for i = 1, #Ironclad.Prog.DailyQuests do
            local q = Ironclad.Prog.DailyQuests[i]
            if q.id == qField and d[qField] >= q.goal then
                d[qField] = q.goal
                d.q_done = d.q_done .. qField .. ","
                local pts = math.floor(q.rewardPts * Ironclad.GetEconomyMultiplier())
                Ironclad.Money.Add(ply, pts, "Квест " .. q.name)
                GiveXP(ply, q.rewardXP, q.name)
                Ironclad.SendNotify(ply, "Цель выполнена [" .. q.name .. "]: +" .. pts .. " " .. Ironclad.GetCurrencyName() .. " и +" .. q.rewardXP .. " XP!", "success", 6)
                SavePlayerProg(sid64)
                break
            end
        end
    end

    local function SendProgMenu(ply)
        if not IsValid(ply) then return end
        local d = cache[ply:SteamID64()]
        if not d then return end
        local json = util.TableToJSON({
            xp = d.xp, streak = d.streak,
            q_time = d.q_time, q_act = d.q_act, q_chat = d.q_chat, q_done = d.q_done,
            elite = IsEliteBonus(ply),
            mult = tonumber(Ironclad.Settings.reward_mult) or 1.0
        })
        if not json then return end
        local comp = util.Compress(json)
        net.Start("IC_Prog_Sync")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    hook.Add("PlayerInitialSpawn", "Ironclad_V130_ProgJoin", function(ply)
        if not IsValid(ply) then return end
        local sid64 = ply:SteamID64()
        local today = os_date("%Y-%m-%d")
        local yesterday = os_date("%Y-%m-%d", os.time() - 86400)

        local row = sql_Query("SELECT * FROM ironclad_v130_progression WHERE steamid64 = " .. sql_SQLStr(sid64) .. " LIMIT 1")
        local d
        if istable(row) and row[1] then
            local r = row[1]
            d = {
                xp       = tonumber(r.xp) or 0,
                streak   = tonumber(r.streak) or 1,
                last_day = tostring(r.last_day or ""),
                q_day    = tostring(r.q_day or ""),
                q_time   = tonumber(r.q_time) or 0,
                q_act    = tonumber(r.q_act) or 0,
                q_chat   = tonumber(r.q_chat) or 0,
                q_done   = tostring(r.q_done or ""),
            }
        else
            d = { xp = 0, streak = 1, last_day = "", q_day = today, q_time = 0, q_act = 0, q_chat = 0, q_done = "" }
        end

        if d.q_day ~= today then
            d.q_day = today
            d.q_time, d.q_act, d.q_chat, d.q_done = 0, 0, 0, ""
        end

        local rewardToday = false
        if d.last_day ~= today then
            if d.last_day == yesterday then
                d.streak = (d.streak % 7) + 1
            else
                d.streak = 1
            end
            d.last_day = today
            rewardToday = true
        end

        cache[sid64] = d
        SyncNW(ply, d)
        SavePlayerProg(sid64)

        if rewardToday and Ironclad.Settings.psyche_enabled then
            timer.Simple(6.5, function()
                if not IsValid(ply) then return end
                local basePts = Ironclad.Prog.StreakRewards[math.Clamp(d.streak, 1, 7)] or 150
                local pts = math.floor(basePts * Ironclad.GetEconomyMultiplier())
                Ironclad.Money.Add(ply, pts, "Ежедневная серия День " .. d.streak)
                GiveXP(ply, 35, "Вход на сервер")
                Ironclad.SendNotify(ply, "День " .. d.streak .. " подряд на сервере! Награда: +" .. Ironclad.Money.FormatWithName(pts) .. " (!прогресс)", "prestige", 7)
            end)
        end
    end)

    hook.Add("PlayerDisconnected", "Ironclad_V130_ProgLeave", function(ply)
        if not IsValid(ply) then return end
        local sid64 = ply:SteamID64()
        if cache[sid64] then
            SavePlayerProg(sid64)
            cache[sid64] = nil
        end
    end)

    -- Начисление минуты активности и XP раз в 60 сек
    timer.Create("Ironclad_V130_ProgMinute", 60, 0, function()
        if not (Ironclad and Ironclad.Settings and Ironclad.Settings.psyche_enabled) then return end
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and not ply:IsBot() then
                CheckQuest(ply, "q_time", 1)
                GiveXP(ply, 3, "Активность")
            end
        end
    end)

    hook.Add("PlayerSpawnedProp", "Ironclad_V130_ProgProp", function(ply)
        CheckQuest(ply, "q_act", 1)
    end)

    hook.Add("PlayerDeath", "Ironclad_V130_ProgKill", function(victim, _, attacker)
        if IsValid(attacker) and attacker:IsPlayer() and attacker ~= victim then
            CheckQuest(attacker, "q_act", 5)
            GiveXP(attacker, 10, "Победа в бою")
        end
    end)

    hook.Add("PlayerSay", "Ironclad_V130_ProgChat", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!прогресс" or low == "!квесты" or low == "!награды" or low == "!progress" or low == "!quests" or low == "!streak" then
            SendProgMenu(ply)
            return ""
        end
        if string.sub(low, 1, 1) ~= "!" and string.sub(low, 1, 1) ~= "/" then
            CheckQuest(ply, "q_chat", 1)
        end
    end)

    net.Receive("IC_Prog_Open", function(_, ply)
        if IsValid(ply) then SendProgMenu(ply) end
    end)
    return
end

-- ============================================================================
-- CLIENT: НЕОНОВОЕ ОКНО ПРОГРЕССА, СЕРИИ ДНЕЙ И МИКРО-КВЕСТОВ
-- ============================================================================
local progFrame = nil

local function OpenProgressionUI(data)
    if IsValid(progFrame) then progFrame:Close() end
    local fr = Ironclad.UI.CreateFrame(720, 540, "ПРОГРЕСС, СЕРИЯ ДНЕЙ И ЦЕЛИ", "Играй в своё удовольствие - получай титулы, опыт и поинты автоматически")
    progFrame = fr
    if _G.IronHub_AddBackButton then local bb = _G.IronHub_AddBackButton(fr); if IsValid(bb) then bb:SetPos(fr:GetWide() - 186, 16) end end

    local scroll = vgui.Create("DScrollPanel", fr)
    scroll:Dock(FILL)
    scroll:DockMargin(18, 72, 18, 16)
    Ironclad.UI.StyleScroll(scroll)

    local xp = tonumber(data.xp) or 0
    local streak = math.Clamp(tonumber(data.streak) or 1, 1, 7)
    local curR, nxtR = Ironclad.Prog.GetRankByXP(xp)

    -- 1. КАРТОЧКА ТЕКУЩЕГО РАНГА
    local rankCard = vgui.Create("DPanel", scroll)
    rankCard:Dock(TOP)
    rankCard:DockMargin(0, 0, 6, 12)
    rankCard:SetTall(112)
    rankCard.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        draw.RoundedBox(10, 0, 0, w, h, C.card)
        draw.RoundedBox(2, 0, 10, 4, h - 20, curR.col)
        draw.SimpleText("ВАШ ТЕКУЩИЙ ТИТУЛ (УРОВЕНЬ " .. curR.lv .. ")", "IC_UI_Small", 18, 14, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(curR.title, "IC_UI_Hero", 18, 34, curR.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local prog = 1
        local infoTxt = "Максимальный титул достигнут! Опыт: " .. xp .. " XP"
        if nxtR then
            local span = math.max(1, nxtR.xp - curR.xp)
            prog = math.Clamp((xp - curR.xp) / span, 0, 1)
            infoTxt = string.format("Опыт: %d / %d XP  |  Следующий титул: %s", xp, nxtR.xp, nxtR.title)
        end
        draw.SimpleText(infoTxt, "IC_UI_Small", 18, 70, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Прогресс-бар
        draw.RoundedBox(4, 18, 92, w - 36, 8, C.bg)
        draw.RoundedBox(4, 18, 92, math.max(8, math.floor((w - 36) * prog)), 8, curR.col)

        if data.elite then
            draw.SimpleText("БОНУС ЭЛИТЫ: +35% XP АКТИВЕН", "IC_UI_Small", w - 18, 16, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        else
            draw.SimpleText("Со статусом Элиты (!vip): +35% к скорости XP", "IC_UI_Micro", w - 18, 16, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    -- 2. СЕРИЯ ЕЖЕДНЕВНЫХ ЗАХОДОВ (7 ДНЕЙ)
    local streakCard = vgui.Create("DPanel", scroll)
    streakCard:Dock(TOP)
    streakCard:DockMargin(0, 0, 6, 12)
    streakCard:SetTall(120)
    streakCard.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        draw.RoundedBox(10, 0, 0, w, h, C.card)
        draw.SimpleText("ЕЖЕДНЕВНАЯ СЕРИЯ ЗАХОДОВ (ДЕНЬ " .. streak .. " ИЗ 7)", "IC_UI_Sub", 16, 12, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Заходите каждый день - награда растёт с каждым днём!", "IC_UI_Small", 16, 33, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local gap = 8
        local boxW = math.floor((w - 32 - gap * 6) / 7)
        local mult = tonumber(data.mult) or 1.0
        for i = 1, 7 do
            local bx = 16 + (i - 1) * (boxW + gap)
            local by = 56
            local bh = 52
            local active = (i == streak)
            local done = (i < streak)
            local col = active and C.gold or (done and C.green or C.panel)
            draw.RoundedBox(8, bx, by, boxW, bh, active and C.goldSoft or (done and C.greenSoft or C.bg))
            surface.SetDrawColor(col.r, col.g, col.b, active and 220 or 90)
            surface.DrawOutlinedRect(bx, by, boxW, bh, 1)
            draw.SimpleText("ДЕНЬ " .. i, "IC_UI_Micro", bx + boxW * 0.5, by + 14, active and C.gold or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local pts = math.floor((Ironclad.Prog.StreakRewards[i] or 150) * mult)
            draw.SimpleText("+" .. pts, "IC_UI_Btn", bx + boxW * 0.5, by + 35, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- 3. МИКРО-КВЕСТЫ ДНЯ
    local qHeader = vgui.Create("DLabel", scroll)
    qHeader:Dock(TOP)
    qHeader:DockMargin(4, 2, 0, 8)
    qHeader:SetTall(24)
    qHeader:SetFont("IC_UI_Sub")
    qHeader:SetText("ЦЕЛИ НА СЕГОДНЯ (ЗАСЧИТЫВАЮТСЯ АВТОМАТИЧЕСКИ)")
    qHeader:SetTextColor(Ironclad.UI.C.text)

    local qDone = tostring(data.q_done or "")
    for i = 1, #Ironclad.Prog.DailyQuests do
        local q = Ironclad.Prog.DailyQuests[i]
        local cur = tonumber(data[q.id]) or 0
        local isDone = string.find(qDone, q.id, 1, true) ~= nil or cur >= q.goal

        local qc = vgui.Create("DPanel", scroll)
        qc:Dock(TOP)
        qc:DockMargin(0, 0, 6, 8)
        qc:SetTall(66)
        qc.Paint = function(_, w, h)
            local C = Ironclad.UI.C
            draw.RoundedBox(8, 0, 0, w, h, C.card)
            draw.RoundedBox(2, 0, 8, 3, h - 16, isDone and C.green or C.accent)
            draw.SimpleText(q.name, "IC_UI_Sub", 16, 10, isDone and C.green or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(q.desc, "IC_UI_Small", 16, 32, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            local statusTxt = isDone and "ВЫПОЛНЕНО" or (cur .. " / " .. q.goal)
            draw.SimpleText(statusTxt, "IC_UI_Sub", w - 16, 14, isDone and C.green or C.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText("+" .. math.floor((q.rewardPts or 0) * mult) .. " " .. Ironclad.GetCurrencyName() .. " | +" .. q.rewardXP .. " XP", "IC_UI_Small", w - 16, 36, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end
end

net.Receive("IC_Prog_Sync", function()
    local len = net.ReadUInt(16)
    if not len or len == 0 or len > 60000 then return end
    local comp = net.ReadData(len)
    local json = util.Decompress(comp)
    local data = json and util.JSONToTable(json)
    if istable(data) then OpenProgressionUI(data) end
end)

