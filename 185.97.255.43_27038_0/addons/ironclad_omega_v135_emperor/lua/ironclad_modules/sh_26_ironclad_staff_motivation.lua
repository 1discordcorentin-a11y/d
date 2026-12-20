-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_26_ironclad_staff_motivation.lua
-- ============================================================================
-- IRONCLAD OMEGA V135 EMPEROR - STAFF MOTIVATION, QUESTS & GRATITUDE SYSTEM
-- Делает администрирование живым, тёплым и осмысленным (без пафоса и накрутки)
-- Команды: !админквесты / !staff (для админов), !спасибо <ник> / !thx (для всех)
-- ============================================================================

AddCSLuaFile()

_G.Ironclad = _G.Ironclad or {}
Ironclad.Staff = Ironclad.Staff or {}

Ironclad.Staff.Statuses = {
    { rep = 0,   name = "Помощник",         col = Color(145, 190, 230) },
    { rep = 25,  name = "Наставник",        col = Color(0, 220, 255)   },
    { rep = 75,  name = "Хранитель Порядка",col = Color(55, 230, 150)  },
    { rep = 160, name = "Опора Сервера",    col = Color(190, 110, 255) },
    { rep = 300, name = "Легенда Команды",  col = Color(255, 212, 75)  },
}

Ironclad.Staff.DailyQuests = {
    { id = "sq_help",  name = "Помощь в деле",       desc = "Откликнись на помощь игрокам (К нему / Ко мне) 3 раза", goal = 3,  rewardPts = 80,  rewardRep = 8  },
    { id = "sq_order", name = "Спокойный порядок",   desc = "Урегулируй ситуацию (Фриз / Мут / Окаяние / Кик) 2 раза", goal = 2, rewardPts = 70, rewardRep = 7  },
    { id = "sq_event", name = "Живой ивент",         desc = "Проведи опрос (!опрос) или мероприятие для игроков",    goal = 1,  rewardPts = 120, rewardRep = 12 },
    { id = "sq_thx",   name = "Народное спасибо",    desc = "Получи благодарность от игрока командой !спасибо",      goal = 1,  rewardPts = 100, rewardRep = 15 },
    { id = "sq_duty",  name = "Норма смены: 3 часа в день", desc = "Отыграй минимум 3 часа (180 мин) на сервере за сегодня", goal = 180, rewardPts = 220, rewardRep = 20 },
}

function Ironclad.Staff.GetStatus(rep)
    local r = tonumber(rep) or 0
    local cur = Ironclad.Staff.Statuses[1]
    local nxt = Ironclad.Staff.Statuses[2]
    for i = 1, #Ironclad.Staff.Statuses do
        if r >= Ironclad.Staff.Statuses[i].rep then
            cur = Ironclad.Staff.Statuses[i]
            nxt = Ironclad.Staff.Statuses[i + 1]
        end
    end
    return cur, nxt
end

if SERVER then
    util.AddNetworkString("IC_Staff_Open")
    util.AddNetworkString("IC_Staff_Sync")

    local sql_Query  = sql.Query
    local sql_SQLStr = sql.SQLStr
    local os_date    = os.date
    local IsValid    = IsValid

    sql_Query("ALTER TABLE ironclad_v135_staff ADD COLUMN sq_order INTEGER NOT NULL DEFAULT 0")
    sql_Query("ALTER TABLE ironclad_v135_staff ADD COLUMN sq_duty INTEGER NOT NULL DEFAULT 0")
    sql_Query([[
        CREATE TABLE IF NOT EXISTS ironclad_v135_staff (
            steamid64 TEXT PRIMARY KEY,
            nick TEXT NOT NULL DEFAULT '',
            rep INTEGER NOT NULL DEFAULT 0,
            thanks_total INTEGER NOT NULL DEFAULT 0,
            q_day TEXT NOT NULL DEFAULT '',
            sq_help INTEGER NOT NULL DEFAULT 0,
            sq_event INTEGER NOT NULL DEFAULT 0,
            sq_thx INTEGER NOT NULL DEFAULT 0,
            sq_order INTEGER NOT NULL DEFAULT 0,
            sq_duty INTEGER NOT NULL DEFAULT 0,
            q_done TEXT NOT NULL DEFAULT ''
        )
    ]])

    local function GetRow(ply)
        local sid64 = ply:SteamID64()
        local today = os_date("%Y-%m-%d")
        local r = sql_Query("SELECT * FROM ironclad_v135_staff WHERE steamid64 = " .. sql_SQLStr(sid64) .. " LIMIT 1")
        local d
        if istable(r) and r[1] then
            local x = r[1]
            d = {
                nick = ply:Nick(),
                rep = tonumber(x.rep) or 0,
                thanks_total = tonumber(x.thanks_total) or 0,
                q_day = tostring(x.q_day or ""),
                sq_help = tonumber(x.sq_help) or 0,
                sq_event = tonumber(x.sq_event) or 0,
                sq_thx = tonumber(x.sq_thx) or 0,
                sq_order = tonumber(x.sq_order) or 0,
                sq_duty = tonumber(x.sq_duty) or 0,
                q_done = tostring(x.q_done or ""),
            }
        else
            d = { nick = ply:Nick(), rep = 0, thanks_total = 0, q_day = today, sq_help = 0, sq_event = 0, sq_thx = 0, sq_order = 0, sq_duty = 0, q_done = "" }
        end
        if d.q_day ~= today then
            d.q_day = today
            d.sq_help, d.sq_event, d.sq_thx, d.sq_order, d.sq_duty, d.q_done = 0, 0, 0, 0, 0, ""
        end
        return d
    end

    local function SaveRow(ply, d)
        sql_Query(string.format(
            "REPLACE INTO ironclad_v135_staff (steamid64, nick, rep, thanks_total, q_day, sq_help, sq_event, sq_thx, sq_order, sq_duty, q_done) VALUES (%s, %s, %d, %d, %s, %d, %d, %d, %d, %d, %s)",
            sql_SQLStr(ply:SteamID64()), sql_SQLStr(ply:Nick()), d.rep, d.thanks_total,
            sql_SQLStr(d.q_day), d.sq_help, d.sq_event, d.sq_thx, d.sq_order or 0, d.sq_duty or 0, sql_SQLStr(d.q_done)
        ))
    end

    function Ironclad.Staff.AddQuestProgress(ply, qField, delta)
        if not IsValid(ply) or not Ironclad.IsAdmin(ply) then return end
        local d = GetRow(ply)
        if string.find(d.q_done, qField, 1, true) then
            SaveRow(ply, d)
            return
        end
        d[qField] = (d[qField] or 0) + (delta or 1)
        for i = 1, #Ironclad.Staff.DailyQuests do
            local q = Ironclad.Staff.DailyQuests[i]
            if q.id == qField and d[qField] >= q.goal then
                d[qField] = q.goal
                d.q_done = d.q_done .. qField .. ","
                d.rep = d.rep + q.rewardRep
                local pts = math.floor(q.rewardPts * Ironclad.GetEconomyMultiplier())
                Ironclad.Money.Add(ply, pts, "Админ-цель " .. q.name)
                Ironclad.SendNotify(ply, "Цель команды выполнена [" .. q.name .. "]: +" .. Ironclad.Money.FormatWithName(pts) .. " и +" .. q.rewardRep .. " к отзывчивости!", "prestige", 6)
                break
            end
        end
        SaveRow(ply, d)
    end

    local function SendStaffMenu(ply)
        if not IsValid(ply) or not Ironclad.IsAdmin(ply) then return end
        local d = GetRow(ply)
        local topRows = sql_Query("SELECT nick, rep, thanks_total, q_day, sq_duty FROM ironclad_v135_staff ORDER BY rep DESC LIMIT 20")
        local top = {}
        if istable(topRows) then
            for i = 1, #topRows do
                local isToday = (tostring(topRows[i].q_day or "") == os_date("%Y-%m-%d"))
                top[i] = { nick = tostring(topRows[i].nick or ""), rep = tonumber(topRows[i].rep) or 0, thx = tonumber(topRows[i].thanks_total) or 0, duty = isToday and (tonumber(topRows[i].sq_duty) or 0) or 0 }
            end
        end
        local json = util.TableToJSON({ me = d, top = top, cur = Ironclad.GetCurrencyName(), mult = Ironclad.GetEconomyMultiplier() })
        if not json then return end
        local comp = util.Compress(json)
        net.Start("IC_Staff_Sync")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    -- Отслеживание помощи и ивентов от админов
    hook.Add("ULibCommandCalled", "Ironclad_V135_StaffTrack", function(ply, cmd)
        if not IsValid(ply) or not Ironclad.IsAdmin(ply) then return end
        local c = string.lower(tostring(cmd or ""))
        if c == "ulx goto" or c == "ulx bring" or c == "ulx return" or c == "ulx unfreeze" then
            Ironclad.Staff.AddQuestProgress(ply, "sq_help", 1)
        end
    end)

    -- Чат-команды: !спасибо <ник> (от любого игрока) и !админквесты / !staff (для админов)
    hook.Add("PlayerSay", "Ironclad_V135_StaffChat", function(ply, text)
        if not IsValid(ply) then return end
        local raw = string.Trim(text or "")
        local low = string.lower(raw)

        if low == "!админквесты" or low == "!staff" or low == "!админцели" then
            if not Ironclad.IsAdmin(ply) then
                Ironclad.SendNotify(ply, "Этот раздел доступен команде сервера. Чтобы поблагодарить админа, напишите: !спасибо <ник>", "info", 5)
                return ""
            end
            SendStaffMenu(ply)
            return ""
        end

        if low == "!опрос" or low == "/опрос" then
            if Ironclad.IsAdmin(ply) then
                Ironclad.Staff.AddQuestProgress(ply, "sq_event", 1)
            end
            return -- не блокируем сам модуль опросов!
        end

        local arg = string.match(raw, "^![Сс][Пп][Аа][Сс][Ии][Бб][Оо]%s+(.+)$") or string.match(raw, "^![Tt][Hh][Xx]%s+(.+)$")
        if arg then
            local now = CurTime()
            if (ply._icThxCD or 0) > now then
                local mins = math.ceil((ply._icThxCD - now) / 60)
                Ironclad.SendNotify(ply, "Поблагодарить снова можно через " .. mins .. " мин.", "warn", 4)
                return ""
            end
            local q = string.lower(string.Trim(arg))
            local target = nil
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p ~= ply and string.find(string.lower(p:Nick()), q, 1, true) then
                    target = p
                    break
                end
            end
            if not IsValid(target) then
                Ironclad.SendNotify(ply, "Игрок с таким именем не найден на сервере.", "error", 4)
                return ""
            end
            if not Ironclad.IsAdmin(target) then
                Ironclad.SendNotify(ply, "Команда !спасибо отмечает отзывчивость администраторов сервера.", "info", 4)
                return ""
            end
            ply._icThxCD = now + 900 -- 15 минут кд от накрутки
            local d = GetRow(target)
            d.rep = d.rep + 5
            d.thanks_total = d.thanks_total + 1
            SaveRow(target, d)
            Ironclad.Staff.AddQuestProgress(target, "sq_thx", 1)

            local smallBonus = math.floor(35 * Ironclad.GetEconomyMultiplier())
            Ironclad.Money.Add(target, smallBonus, "Благодарность от игрока")
            Ironclad.SendNotify(ply, "Вы поблагодарили " .. target:Nick() .. "! Спасибо за добрую атмосферу на сервере.", "success", 5)
            Ironclad.SendNotify(target, "Игрок " .. ply:Nick() .. " поблагодарил вас за помощь! (+5 к отзывчивости, +" .. Ironclad.Money.FormatWithName(smallBonus) .. ")", "prestige", 7)
            return ""
        end
    end)

    timer.Create("Ironclad_V138_StaffDuty", 60, 0, function()
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and not p:IsBot() and Ironclad.IsAdmin(p) then
                Ironclad.Staff.AddQuestProgress(p, "sq_duty", 1)
            end
        end
    end)

    net.Receive("IC_Staff_Open", function(_, ply)
        if IsValid(ply) and Ironclad.IsAdmin(ply) then SendStaffMenu(ply) end
    end)
    return
end

-- ============================================================================
-- CLIENT: НЕОНОВОЕ ОКНО ЦЕЛЕЙ И РЕПУТАЦИИ КОМАНДЫ СЕРВЕРА
-- ============================================================================
local staffFrame = nil

local function OpenStaffUI(data)
    if IsValid(staffFrame) then staffFrame:Close() end
    local fr = Ironclad.UI.CreateFrame(740, 560, "КОМАНДА СЕРВЕРА - ЦЕЛИ И ОТЗЫВЧИВОСТЬ", "Помогайте игрокам, проводите ивенты и развивайте живое комьюнити")
    staffFrame = fr
    if _G.IronHub_AddBackButton then local bb = _G.IronHub_AddBackButton(fr); if IsValid(bb) then bb:SetPos(fr:GetWide() - 186, 16) end end

    local sc = vgui.Create("DScrollPanel", fr)
    sc:Dock(FILL)
    sc:DockMargin(18, 72, 18, 16)
    Ironclad.UI.StyleScroll(sc)

    local me = data.me or {}
    local rep = tonumber(me.rep) or 0
    local st, nxt = Ironclad.Staff.GetStatus(rep)

    local card = vgui.Create("DPanel", sc)
    card:Dock(TOP) card:DockMargin(0, 0, 6, 12) card:SetTall(98)
    card.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        local R = Ironclad.UI.R or 10
        draw.RoundedBox(R, 0, 0, w, h, C.card)
        draw.RoundedBox(2, 0, 10, 4, h - 20, st.col)
        draw.SimpleText("ВАШ СТАТУС В КОМАНДЕ", "IC_UI_Small", 18, 12, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(st.name, "IC_UI_Hero", 18, 30, st.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local nxtTxt = nxt and ("До следующего статуса (" .. nxt.name .. "): " .. math.max(0, nxt.rep - rep) .. " очк.") or "Высший статус команды достигнут!"
        draw.SimpleText("Индекс отзывчивости: " .. rep .. "  |  Благодарностей (!спасибо): " .. tostring(me.thanks_total or 0) .. "  |  " .. nxtTxt, "IC_UI_Small", 18, 68, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local h1 = vgui.Create("DLabel", sc)
    h1:Dock(TOP) h1:DockMargin(4, 2, 0, 8) h1:SetTall(24) h1:SetFont("IC_UI_Sub") h1:SetTextColor(Ironclad.UI.C.accent)
    h1:SetText("ЕЖЕДНЕВНЫЕ ЦЕЛИ ПОМОЩИ ИГРОКАМ")

    local done = tostring(me.q_done or "")
    local mult = tonumber(data.mult) or 1.0
    local curName = tostring(data.cur or "поинтов")
    for i = 1, #Ironclad.Staff.DailyQuests do
        local q = Ironclad.Staff.DailyQuests[i]
        local cur = tonumber(me[q.id]) or 0
        local isDone = string.find(done, q.id, 1, true) ~= nil or cur >= q.goal
        local qc = vgui.Create("DPanel", sc)
        qc:Dock(TOP) qc:DockMargin(0, 0, 6, 8) qc:SetTall(62)
        qc.Paint = function(_, w, h)
            local C = Ironclad.UI.C
            draw.RoundedBox(8, 0, 0, w, h, C.card)
            draw.RoundedBox(2, 0, 8, 3, h - 16, isDone and C.green or C.accent)
            draw.SimpleText(q.name, "IC_UI_Sub", 16, 10, isDone and C.green or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(q.desc, "IC_UI_Small", 16, 32, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local progStr = (q.id == "sq_duty") and string.format("%dч %02dм / 3ч 00м", math.floor(cur / 60), cur % 60) or (cur .. " / " .. q.goal)
            draw.SimpleText(isDone and "ВЫПОЛНЕНО" or progStr, "IC_UI_Sub", w - 16, 12, isDone and C.green or C.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText("+" .. math.floor(q.rewardPts * mult) .. " " .. curName .. " | +" .. q.rewardRep .. " отз.", "IC_UI_Micro", w - 16, 36, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    local h2 = vgui.Create("DLabel", sc)
    h2:Dock(TOP) h2:DockMargin(4, 10, 0, 8) h2:SetTall(24) h2:SetFont("IC_UI_Sub") h2:SetTextColor(Ironclad.UI.C.gold)
    h2:SetText("РЕЙТИНГ И КОНТРОЛЬ НОРМЫ 3 ЧАСА/ДЕНЬ АДМИНИСТРАЦИИ")

    local top = data.top or {}
    for i = 1, #top do
        local t = top[i]
        local ts = Ironclad.Staff.GetStatus(t.rep)
        local row = vgui.Create("DPanel", sc)
        row:Dock(TOP) row:DockMargin(0, 0, 6, 5) row:SetTall(38)
        row.Paint = function(_, w, h)
            local C = Ironclad.UI.C
            draw.RoundedBox(7, 0, 0, w, h, C.card)
            draw.SimpleText("#" .. i .. "  " .. t.nick .. "  [" .. ts.name .. "]", "IC_UI_Small", 14, h * 0.5, ts.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local dm = tonumber(t.duty) or 0
            local dOk = dm >= 180
            local dStr = string.format("Сегодня: %dч %02dм / 3ч %s  |  Отз: %d  |  Спасибо: %d", math.floor(dm / 60), dm % 60, dOk and "[НОРМА OK]" or "", t.rep, t.thx)
            draw.SimpleText(dStr, "IC_UI_Small", w - 14, h * 0.5, dOk and C.green or C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

net.Receive("IC_Staff_Sync", function()
    local len = net.ReadUInt(16)
    if not len or len == 0 or len > 60000 then return end
    local comp = net.ReadData(len)
    local json = util.Decompress(comp)
    local d = json and util.JSONToTable(json)
    if istable(d) then OpenStaffUI(d) end
end)

