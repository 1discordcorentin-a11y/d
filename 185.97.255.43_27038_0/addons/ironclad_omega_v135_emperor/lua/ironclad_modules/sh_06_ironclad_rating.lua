-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_06_ironclad_rating.lua
--[[
================================================================================
  IRONCLAD GLOBAL RATING HUB V6.0 - NEON EDITION (ЗАЛ СЛАВЫ)
  Сервер: «Дедушка|Песочница» | Совместимость: Ironclad V100.0 + PointShop 1 + ULX
  Путь установки: garrysmod/lua/autorun/sh_ironclad_rating.lua
================================================================================
  Возможности V6.0:
  - Перетаскиваемая неоновая кнопка сбоку вверху экрана (drag-and-drop + автосохранение
    позиции в cookie, клик открывает Зал Славы; дублируется клавишей F8 и !топ / !рейтинг)
  - Универсальный хаб ВСЕХ рейтингов сервера (адаптивная лента вкладок, 0 наложений):
    * Общий Зал Славы (Суммарный индекс влияния)
    * Топ Дуэлянтов (авто-синхронизация с duel_elite_stats: ELO, победы)
    * Топ Кланов (авто-синхронизация с базой кланов: казна/уровень/войны)
    * Топ Богачей (PointShop 1 поинты)
    * Топ по Времени (часы на сервере)
    * Топ Бойцов (PvP убийства / K/D с анти-фармом)
    * Топ Строителей (активность созидания с анти-спамом)
    * Любые кастомные темы рейтингов, созданные Дедушкой в Панели Дедушки!
  - Публичное API IronRating.RegisterCategory(def) для автоматического подключения
    любых будущих модулей (рыбалка, AirDrop, ивенты, контракты и т.д.)
  - Психология вовлечения: Подиум ТОП-3 (Золото/Серебро/Бронза), персональная
    карточка «Сколько осталось до обгона соперника выше», лиги и призовой фонд сезона
  - Панель Дедушки (superadmin / OwnerSteamIDs): создание/удаление категорий,
    начисление/снятие/установка очков, настройки наград, выдача призов ТОП-3
  - Стандарт Ironclad: RAM-кэш (0 SQL при открытии меню), Zero-Trust net, сжатый JSON,
    0 аллокаций в Paint/HUDPaint, 0 эмодзи
================================================================================
]]

if SERVER then AddCSLuaFile() end

IronRating = IronRating or {}
IronRating.Version = "6.0.0 IRONCLAD NEON"

-- ============================================================================
-- 1. ОБЩИЕ НАСТРОЙКИ, ЛИГИ И УТИЛИТЫ (SHARED)
-- ============================================================================

IronRating.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

IronRating.DefaultConfig = {
    Enabled           = true,
    ShowFloatingBtn   = true,
    HubTitle          = "ЗАЛ СЛАВЫ - ДЕДУШКА | ПЕСОЧНИЦА",
    SeasonName        = "СЕЗОН #1: БИТВА ЛЕГЕНД",
    SeasonPrizeText   = "Призы лучшим: 1 место - 50 000 pts | 2 место - 25 000 pts | 3 место - 10 000 pts",
    PrizeTop1         = 50000,
    PrizeTop2         = 25000,
    PrizeTop3         = 10000,
    EnableOverall     = true,
    EnableDuels       = true,
    EnableClans       = true,
    EnableRich        = true,
    EnablePlaytime    = true,
    EnablePvP         = true,
    EnableBuilders    = true,
}

IronRating.Config = IronRating.Config or table.Copy(IronRating.DefaultConfig)

IronRating.Leagues = {
    { min = 1,  max = 1,   name = "ЧЕМПИОН #1",  col = "gold" },
    { min = 2,  max = 3,   name = "ЭЛИТА ТОП-3", col = "purple" },
    { min = 4,  max = 10,  name = "ТОП-10",      col = "cyan" },
    { min = 11, max = 25,  name = "ВЕТЕРАН",     col = "green" },
    { min = 26, max = 999, name = "УЧАСТНИК",    col = "muted" },
}

function IronRating.GetLeagueByPlace(place)
    local p = tonumber(place) or 999
    for i = 1, #IronRating.Leagues do
        local l = IronRating.Leagues[i]
        if p >= l.min and p <= l.max then return l.name, l.col end
    end
    return "УЧАСТНИК", "muted"
end

function IronRating.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronRating.OwnerSteamIDs[ply:SteamID()] then return true end
    if ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function IronRating.SafeNum(val, minV, maxV, fallback)
    local n = tonumber(val)
    if not n or n ~= n or n == math.huge or n == -math.huge then return fallback or 0 end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

function IronRating.FormatNum(num)
    local n = math.floor(IronRating.SafeNum(num, -999999999, 999999999, 0))
    local sign = n < 0 and "-" or ""
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    if string.sub(out, 1, 1) == " " then out = string.sub(out, 2) end
    return sign .. out
end

function IronRating.FormatHours(minutes)
    local m = math.max(0, math.floor(tonumber(minutes) or 0))
    local h = math.floor(m / 60)
    local rem = m % 60
    if h >= 1 then
        return string.format("%d ч %d м", h, rem)
    end
    return string.format("%d мин", rem)
end

local RU_UP = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

function IronRating.LowerRU(str)
    if not isstring(str) then return "" end
    local s = string.lower(str)
    for u, l in pairs(RU_UP) do s = string.gsub(s, u, l) end
    return s
end

-- ============================================================================
-- 2. СЕРВЕРНАЯ ЧАСТЬ (SERVER - SQLITE, RAM-КЭШ, АВТО-СИНК, API ДЛЯ МОДУЛЕЙ)
-- ============================================================================
if SERVER then

    local util_Compress    = util.Compress
    local util_Decompress  = util.Decompress
    local util_TableToJSON = util.TableToJSON
    local util_JSONToTable = util.JSONToTable
    local net_Start        = net.Start
    local net_WriteUInt    = net.WriteUInt
    local net_WriteData    = net.WriteData
    local net_ReadUInt     = net.ReadUInt
    local net_ReadData     = net.ReadData
    local net_Send         = net.Send
    local net_Broadcast    = net.Broadcast
    local sql_Query        = sql.Query
    local sql_SQLStr       = sql.SQLStr
    local sql_TableExists  = sql.TableExists
    local player_GetHumans = player.GetHumans
    local player_GetBySteamID = player.GetBySteamID
    local CurTime          = CurTime
    local os_time          = os.time
    local math_floor       = math.floor
    local math_max         = math.max

    local NET_CHANNELS = {
        "IronRating_Open",
        "IronRating_Action",
        "IronRating_SyncBtn",
        "IronRating_Notify",
    }

    for i = 1, #NET_CHANNELS do
        util.AddNetworkString(NET_CHANNELS[i])
    end

    IronRating.RateLimits       = IronRating.RateLimits or {}
    IronRating.PropThrottle     = IronRating.PropThrottle or {}
    IronRating.ExternalCats     = IronRating.ExternalCats or {}
    IronRating.CustomCats       = IronRating.CustomCats or {}
    IronRating.Cache            = IronRating.Cache or {
        categories = {}, -- ordered list of category metas
        boards     = {}, -- [catId] = sorted list of rows (top 50)
        lastBuild  = 0,
        dirty      = true,
    }

    -- ------------------------------------------------------------------------
    -- 2.1. Интеграция с Ironclad Omega V100.0 Puzzle Bus
    -- ------------------------------------------------------------------------
    local function RegisterWithIronclad()
        if not _G.Ironclad then return end
        if isfunction(_G.Ironclad.RegisterModule) then
            pcall(_G.Ironclad.RegisterModule, {
                id       = "ironclad_rating_v6",
                name     = "Зал Славы и Рейтинги V6.0",
                version  = IronRating.Version,
                author   = "Дедушка|Песочница",
                commands = { "!топ", "!рейтинг", "!top", "!rating", "F7" },
            })
        end
        if isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #NET_CHANNELS do
                pcall(_G.Ironclad.RegisterNetChannel, NET_CHANNELS[i], "ironclad_rating_v6")
            end
        end
    end

    hook.Add("Ironclad_CoreReady", "IronRating_IroncladRegister", RegisterWithIronclad)
    timer.Simple(1, RegisterWithIronclad)

    -- ------------------------------------------------------------------------
    -- 2.2. Публичное API для подключения будущих модулей (Рыбалка, Ивенты и др.)
    -- ------------------------------------------------------------------------
    -- Пример использования в любом другом аддоне:
    -- IronRating.RegisterCategory({
    --     id = "fishing", name = "РЫБАКИ", unit = "кг", accent = "cyan",
    --     desc = "Лучшие рыбаки сервера",
    --     fetch = function() return { { id="STEAM_...", name="Nick", score=150, extra="Улов: 150 кг" } } end
    -- })
    function IronRating.RegisterCategory(def)
        if not istable(def) or not isstring(def.id) or def.id == "" then return false end
        IronRating.ExternalCats[def.id] = {
            id     = def.id,
            name   = tostring(def.name or def.id),
            unit   = tostring(def.unit or "очк."),
            accent = tostring(def.accent or "cyan"),
            desc   = tostring(def.desc or ""),
            icon   = tostring(def.icon or "trophy"),
            fetch  = isfunction(def.fetch) and def.fetch or nil,
        }
        IronRating.Cache.dirty = true
        return true
    end

    -- ------------------------------------------------------------------------
    -- 2.3. Сетевой транспорт и PointShop 1
    -- ------------------------------------------------------------------------
    local function SendCompressed(channel, tbl, target)
        local json = util_TableToJSON(tbl or {})
        if not json then return end
        local comp = util_Compress(json)
        if not comp or #comp > 60000 then return end
        net_Start(channel)
        net_WriteUInt(#comp, 16)
        net_WriteData(comp, #comp)
        if target then net_Send(target) else net_Broadcast() end
    end

    local function ReadCompressed()
        local len = net_ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net_ReadData(len)
        if not raw then return nil end
        local json = util_Decompress(raw)
        if not json then return nil end
        return util_JSONToTable(json)
    end

    local function NotifyPlayer(ply, msg, isErr)
        SendCompressed("IronRating_Notify", { text = tostring(msg or ""), err = isErr == true }, ply)
    end

    local function CheckRateLimit(ply, cd)
        if not IsValid(ply) then return false end
        local sid = ply:SteamID()
        local now = CurTime()
        if now - (IronRating.RateLimits[sid] or 0) < (cd or 0.25) then return false end
        IronRating.RateLimits[sid] = now
        return true
    end

    local function GetPSPoints(ply)
        if not IsValid(ply) then return 0 end
        if isfunction(ply.PS_GetPoints) then
            local ok, pts = pcall(ply.PS_GetPoints, ply)
            if ok and isnumber(pts) then return math_floor(pts) end
        end
        return 0
    end

    local function GivePSPoints(ply, amt)
        amt = math_floor(IronRating.SafeNum(amt, 0, 100000000, 0))
        if amt <= 0 or not IsValid(ply) then return false end
        if isfunction(ply.PS_GivePoints) then
            local ok = pcall(ply.PS_GivePoints, ply, amt)
            return ok
        end
        return false
    end

    -- ------------------------------------------------------------------------
    -- 2.4. База данных SQLite (Игроки, Конфиг, Кастомные категории и очки)
    -- ------------------------------------------------------------------------
    local function InitDatabase()
        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironrating_config (
                cfg_key TEXT PRIMARY KEY,
                cfg_val TEXT NOT NULL
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironrating_players (
                steamid TEXT PRIMARY KEY,
                nick TEXT NOT NULL DEFAULT 'Игрок',
                playtime_min INTEGER NOT NULL DEFAULT 0,
                pvp_kills INTEGER NOT NULL DEFAULT 0,
                pvp_deaths INTEGER NOT NULL DEFAULT 0,
                props_built INTEGER NOT NULL DEFAULT 0,
                ps_points INTEGER NOT NULL DEFAULT 0,
                bonus_power INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironrating_categories (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                unit TEXT NOT NULL DEFAULT 'очк.',
                accent TEXT NOT NULL DEFAULT 'cyan',
                descr TEXT NOT NULL DEFAULT '',
                sort_order INTEGER NOT NULL DEFAULT 50
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironrating_scores (
                cat_id TEXT NOT NULL,
                steamid TEXT NOT NULL,
                nick TEXT NOT NULL DEFAULT 'Игрок',
                score INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0,
                PRIMARY KEY (cat_id, steamid)
            )
        ]])
    end

    local function LoadConfigFromDB()
        IronRating.Config = table.Copy(IronRating.DefaultConfig)
        local rows = sql_Query("SELECT cfg_key, cfg_val FROM ironrating_config")
        if istable(rows) then
            for i = 1, #rows do
                local k, v = rows[i].cfg_key, rows[i].cfg_val
                local def = IronRating.DefaultConfig[k]
                if def ~= nil then
                    if isbool(def) then IronRating.Config[k] = (v == "1" or v == "true")
                    elseif isnumber(def) then IronRating.Config[k] = IronRating.SafeNum(v, nil, nil, def)
                    else IronRating.Config[k] = tostring(v) end
                end
            end
        end
    end

    local function SaveConfigToDB()
        for k, def in pairs(IronRating.DefaultConfig) do
            local val = IronRating.Config[k]
            if val == nil then val = def end
            local strVal = isbool(val) and (val and "1" or "0") or tostring(val)
            sql_Query("REPLACE INTO ironrating_config (cfg_key, cfg_val) VALUES (" .. sql_SQLStr(k) .. ", " .. sql_SQLStr(strVal) .. ")")
        end
    end

    local function LoadCustomCategories()
        IronRating.CustomCats = {}
        local rows = sql_Query("SELECT * FROM ironrating_categories ORDER BY sort_order ASC")
        if istable(rows) then
            for i = 1, #rows do
                local r = rows[i]
                IronRating.CustomCats[#IronRating.CustomCats + 1] = {
                    id     = r.id,
                    name   = r.name,
                    unit   = r.unit or "очк.",
                    accent = r.accent or "cyan",
                    desc   = r.descr or "",
                    custom = true,
                }
            end
        end
    end

    local function EnsurePlayerRow(ply)
        if not IsValid(ply) or ply:IsBot() then return end
        local sid = ply:SteamID()
        local nick = ply:Nick()
        local pts = GetPSPoints(ply)
        sql_Query(string.format(
            "INSERT OR IGNORE INTO ironrating_players (steamid, nick, ps_points, updated_at) VALUES (%s, %s, %d, %d)",
            sql_SQLStr(sid), sql_SQLStr(nick), pts, os_time()
        ))
        sql_Query(string.format(
            "UPDATE ironrating_players SET nick = %s, ps_points = %d, updated_at = %d WHERE steamid = %s",
            sql_SQLStr(nick), pts, os_time(), sql_SQLStr(sid)
        ))
    end

    -- API для добавления очков в любую кастомную категорию из других скриптов
    function IronRating.AddCustomScore(catId, steamid, nick, delta)
        if not catId or not steamid then return end
        delta = math_floor(IronRating.SafeNum(delta, -10000000, 10000000, 0))
        local rows = sql_Query(string.format(
            "SELECT score FROM ironrating_scores WHERE cat_id = %s AND steamid = %s",
            sql_SQLStr(catId), sql_SQLStr(steamid)
        ))
        local cur = (istable(rows) and rows[1]) and (tonumber(rows[1].score) or 0) or 0
        local nxt = math_max(0, cur + delta)
        sql_Query(string.format(
            "REPLACE INTO ironrating_scores (cat_id, steamid, nick, score, updated_at) VALUES (%s, %s, %s, %d, %d)",
            sql_SQLStr(catId), sql_SQLStr(steamid), sql_SQLStr(nick or "Игрок"), nxt, os_time()
        ))
        IronRating.Cache.dirty = true
    end

    function IronRating.SetCustomScore(catId, steamid, nick, newVal)
        if not catId or not steamid then return end
        local val = math_max(0, math_floor(IronRating.SafeNum(newVal, 0, 100000000, 0)))
        sql_Query(string.format(
            "REPLACE INTO ironrating_scores (cat_id, steamid, nick, score, updated_at) VALUES (%s, %s, %s, %d, %d)",
            sql_SQLStr(catId), sql_SQLStr(steamid), sql_SQLStr(nick or "Игрок"), val, os_time()
        ))
        IronRating.Cache.dirty = true
    end

    -- ------------------------------------------------------------------------
    -- 2.5. Сборка RAM-кэша ВСЕХ рейтингов (0 SQL-запросов при открытии меню!)
    -- ------------------------------------------------------------------------
    local function RebuildRatingCache()
        LoadCustomCategories()
        local cfg = IronRating.Config
        local cats = {}
        local boards = {}

        -- 1. Собираем базовые данные игроков + авто-подтягиваем Дуэли
        local duelMap = {}
        if sql_TableExists("duel_elite_stats") then
            local dRows = sql_Query("SELECT steamid, nick, elo, wins, losses, best_streak, total_won FROM duel_elite_stats ORDER BY elo DESC, wins DESC LIMIT 50")
            if istable(dRows) then
                local dBoard = {}
                for i = 1, #dRows do
                    local r = dRows[i]
                    local elo = tonumber(r.elo) or 1000
                    local w = tonumber(r.wins) or 0
                    local l = tonumber(r.losses) or 0
                    duelMap[r.steamid] = { elo = elo, wins = w }
                    dBoard[#dBoard + 1] = {
                        id    = r.steamid,
                        name  = r.nick or "Игрок",
                        score = elo,
                        extra = string.format("Побед: %d / Пораж: %d | Серия: %d", w, l, tonumber(r.best_streak) or 0),
                    }
                end
                if cfg.EnableDuels then
                    cats[#cats + 1] = { id = "duels", name = "ДУЭЛЯНТЫ", unit = "ELO", accent = "crimson", desc = "Лучшие гладиаторы Арены Дуэлей по рейтингу ELO", icon = "sword" }
                    boards["duels"] = dBoard
                end
            end
        end

        -- 2. Авто-подтягиваем Кланы (поддержка clans_elite / clans)
        if cfg.EnableClans then
            local clanTbl = sql_TableExists("clans_elite") and "clans_elite" or (sql_TableExists("clans") and "clans" or nil)
            if clanTbl then
                local cRows = sql_Query("SELECT * FROM " .. clanTbl .. " LIMIT 50")
                if istable(cRows) and #cRows > 0 then
                    local cBoard = {}
                    for i = 1, #cRows do
                        local r = cRows[i]
                        local lvl = tonumber(r.level) or 1
                        local xp  = tonumber(r.xp) or 0
                        local bank = tonumber(r.bank or r.treasury) or 0
                        local wins = tonumber(r.war_wins or r.wins) or 0
                        local power = (lvl * 1000) + (wins * 350) + math_floor(bank / 100) + math_floor(xp / 10)
                        local tag = r.tag and ("[" .. r.tag .. "] ") or ""
                        cBoard[#cBoard + 1] = {
                            id    = tostring(r.id or r.name or i),
                            name  = tag .. tostring(r.name or "Клан"),
                            score = power,
                            extra = string.format("Ур. %d | Побед: %d | Казна: %s pts", lvl, wins, IronRating.FormatNum(bank)),
                        }
                    end
                    table.sort(cBoard, function(a, b) return a.score > b.score end)
                    cats[#cats + 1] = { id = "clans", name = "КЛАНЫ", unit = "силы", accent = "purple", desc = "Могущественнейшие кланы сервера по уровню, войнам и казне", icon = "shield" }
                    boards["clans"] = cBoard
                end
            end
        end

        -- 3. Загружаем всех игроков из ironrating_players
        local pRows = sql_Query("SELECT * FROM ironrating_players") or {}
        local overallList, richList, timeList, pvpList, buildList = {}, {}, {}, {}, {}

        for i = 1, #pRows do
            local r = pRows[i]
            local sid  = r.steamid
            local nick = r.nick or "Игрок"
            local pt   = tonumber(r.playtime_min) or 0
            local k    = tonumber(r.pvp_kills) or 0
            local dt   = tonumber(r.pvp_deaths) or 0
            local pr   = tonumber(r.props_built) or 0
            local pts  = tonumber(r.ps_points) or 0
            local bon  = tonumber(r.bonus_power) or 0
            local dInf = duelMap[sid]
            local dBonus = dInf and (math_max(0, dInf.elo - 1000) + dInf.wins * 40) or 0

            -- Индекс Влияния (Общий Зал Славы)
            local influence = math_floor(pt * 2 + k * 25 + pr * 0.5 + math_floor(pts / 250) + dBonus + bon)
            overallList[#overallList + 1] = {
                id    = sid,
                name  = nick,
                score = influence,
                extra = string.format("Время: %s | Уб: %d | Баланс: %s pts", IronRating.FormatHours(pt), k, IronRating.FormatNum(pts)),
            }

            richList[#richList + 1] = {
                id    = sid,
                name  = nick,
                score = pts,
                extra = "Время на сервере: " .. IronRating.FormatHours(pt),
            }

            timeList[#timeList + 1] = {
                id    = sid,
                name  = nick,
                score = pt,
                extra = IronRating.FormatHours(pt) .. " | Индекс: " .. IronRating.FormatNum(influence),
            }

            local kd = dt > 0 and math.Round(k / dt, 2) or k
            pvpList[#pvpList + 1] = {
                id    = sid,
                name  = nick,
                score = k,
                extra = string.format("Смертей: %d | K/D: %.2f", dt, kd),
            }

            buildList[#buildList + 1] = {
                id    = sid,
                name  = nick,
                score = pr,
                extra = "Время на сервере: " .. IronRating.FormatHours(pt),
            }
        end

        local function TrimTop50(tbl)
            table.sort(tbl, function(a, b) return (a.score or 0) > (b.score or 0) end)
            while #tbl > 50 do tbl[#tbl] = nil end
            return tbl
        end

        -- Ставим «ОБЩИЙ ТОП» всегда первым!
        if cfg.EnableOverall then
            table.insert(cats, 1, { id = "overall", name = "ЗАЛ СЛАВЫ", unit = "очк.", accent = "gold", desc = "Общий рейтинг влияния на сервере (онлайн + PvP + стройка + дуэли + богатство)", icon = "trophy" })
            boards["overall"] = TrimTop50(overallList)
        end
        if cfg.EnableRich then
            cats[#cats + 1] = { id = "rich", name = "БОГАЧИ", unit = "pts", accent = "gold", desc = "Самые состоятельные игроки по балансу PointShop 1", icon = "coins" }
            boards["rich"] = TrimTop50(richList)
        end
        if cfg.EnablePlaytime then
            cats[#cats + 1] = { id = "playtime", name = "ЛЕГЕНДЫ ВРЕМЕНИ", unit = "мин", accent = "cyan", desc = "Самые преданные игроки по времени на сервере", icon = "clock" }
            boards["playtime"] = TrimTop50(timeList)
        end
        if cfg.EnablePvP then
            cats[#cats + 1] = { id = "pvp", name = "БОЙЦЫ PVP", unit = "уб.", accent = "crimson", desc = "Лучшие стрелки и бойцы сервера (с защитой от накрутки)", icon = "fire" }
            boards["pvp"] = TrimTop50(pvpList)
        end
        if cfg.EnableBuilders then
            cats[#cats + 1] = { id = "builders", name = "СТРОИТЕЛИ", unit = "проп.", accent = "green", desc = "Главные архитекторы и созидатели песочницы", icon = "brick" }
            boards["builders"] = TrimTop50(buildList)
        end

        -- 4. Кастомные категории от Дедушки из SQLite
        for i = 1, #IronRating.CustomCats do
            local cc = IronRating.CustomCats[i]
            cats[#cats + 1] = {
                id     = cc.id,
                name   = cc.name,
                unit   = cc.unit,
                accent = cc.accent,
                desc   = cc.desc,
                icon   = "star",
                custom = true,
            }
            local sRows = sql_Query("SELECT steamid, nick, score FROM ironrating_scores WHERE cat_id = " .. sql_SQLStr(cc.id) .. " ORDER BY score DESC LIMIT 50") or {}
            local cList = {}
            for j = 1, #sRows do
                local sr = sRows[j]
                cList[#cList + 1] = {
                    id    = sr.steamid,
                    name  = sr.nick or "Игрок",
                    score = tonumber(sr.score) or 0,
                    extra = "Категория: " .. cc.name,
                }
            end
            boards[cc.id] = cList
        end

        -- 5. Внешние категории, подключенные через IronRating.RegisterCategory(...)
        for id, ext in pairs(IronRating.ExternalCats) do
            cats[#cats + 1] = {
                id     = ext.id,
                name   = ext.name,
                unit   = ext.unit,
                accent = ext.accent,
                desc   = ext.desc,
                icon   = ext.icon or "star",
                external = true,
            }
            local eBoard = {}
            if isfunction(ext.fetch) then
                local ok, res = pcall(ext.fetch)
                if ok and istable(res) then eBoard = TrimTop50(res) end
            end
            boards[id] = eBoard
        end

        IronRating.Cache.categories = cats
        IronRating.Cache.boards = boards
        IronRating.Cache.lastBuild = CurTime()
        IronRating.Cache.dirty = false
    end

    InitDatabase()
    LoadConfigFromDB()
    RebuildRatingCache()

    -- ------------------------------------------------------------------------
    -- 2.6. Пассивные трекеры активности (0 нагрузки на тикрейт!)
    -- ------------------------------------------------------------------------
    hook.Add("PlayerInitialSpawn", "IronRating_JoinSync", function(ply)
        timer.Simple(2, function()
            if not IsValid(ply) then return end
            EnsurePlayerRow(ply)
            SendCompressed("IronRating_SyncBtn", {
                show = IronRating.Config.Enabled and IronRating.Config.ShowFloatingBtn,
            }, ply)
        end)
    end)

    hook.Add("PlayerDisconnected", "IronRating_Cleanup", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        IronRating.RateLimits[sid] = nil
        IronRating.PropThrottle[sid] = nil
    end)

    -- Раз в 60 секунд: +1 минута времени + обновление баланса PointShop 1
    timer.Create("IronRating_MinuteTicker", 60, 0, function()
        if not IronRating.Config.Enabled then return end
        local humans = player_GetHumans()
        if #humans == 0 then return end
        for i = 1, #humans do
            local p = humans[i]
            if IsValid(p) then
                local sid = p:SteamID()
                local pts = GetPSPoints(p)
                sql_Query(string.format(
                    "INSERT OR IGNORE INTO ironrating_players (steamid, nick, ps_points, updated_at) VALUES (%s, %s, %d, %d)",
                    sql_SQLStr(sid), sql_SQLStr(p:Nick()), pts, os_time()
                ))
                sql_Query(string.format(
                    "UPDATE ironrating_players SET nick = %s, playtime_min = playtime_min + 1, ps_points = %d, updated_at = %d WHERE steamid = %s",
                    sql_SQLStr(p:Nick()), pts, os_time(), sql_SQLStr(sid)
                ))
            end
        end
        IronRating.Cache.dirty = true
    end)

    -- Учет PvP-убийств (без ботов и суицидов)
    hook.Add("PlayerDeath", "IronRating_PvPTracker", function(victim, _, attacker)
        if not IronRating.Config.Enabled then return end
        if not IsValid(victim) or not victim:IsPlayer() or victim:IsBot() then return end
        if not IsValid(attacker) or not attacker:IsPlayer() or attacker:IsBot() or attacker == victim then return end

        local vSID = victim:SteamID()
        local aSID = attacker:SteamID()
        sql_Query("UPDATE ironrating_players SET pvp_deaths = pvp_deaths + 1 WHERE steamid = " .. sql_SQLStr(vSID))
        sql_Query("UPDATE ironrating_players SET pvp_kills = pvp_kills + 1 WHERE steamid = " .. sql_SQLStr(aSID))
        IronRating.Cache.dirty = true
    end)

    -- Учет строительства (троттлинг 1 проп в 2 сек для защиты от спам-фарма)
    hook.Add("PlayerSpawnedProp", "IronRating_PropTracker", function(ply)
        if not IronRating.Config.Enabled then return end
        if not IsValid(ply) or ply:IsBot() then return end
        local sid = ply:SteamID()
        local now = CurTime()
        if now - (IronRating.PropThrottle[sid] or 0) < 2.0 then return end
        IronRating.PropThrottle[sid] = now
        sql_Query("UPDATE ironrating_players SET props_built = props_built + 1 WHERE steamid = " .. sql_SQLStr(sid))
        IronRating.Cache.dirty = true
    end)

    -- ------------------------------------------------------------------------
    -- 2.7. Отправка Зала Славы игроку (из RAM-кэша!)
    -- ------------------------------------------------------------------------
    local function OpenHubForPlayer(ply, catId)
        if not IsValid(ply) then return end
        if not IronRating.Config.Enabled and not IronRating.IsDedushka(ply) then
            NotifyPlayer(ply, "Система рейтинга временно отключена Дедушкой.", true)
            return
        end
        if IronRating.Cache.dirty or (CurTime() - IronRating.Cache.lastBuild > 25) then
            RebuildRatingCache()
        end

        local cats = IronRating.Cache.categories
        local activeCat = catId or (cats[1] and cats[1].id) or "overall"
        if activeCat ~= "__dedushka__" and not IronRating.Cache.boards[activeCat] and cats[1] then
            activeCat = cats[1].id
        end

        local onlineList = {}
        if IronRating.IsDedushka(ply) then
            local humans = player_GetHumans()
            for i = 1, #humans do
                if IsValid(humans[i]) then
                    onlineList[#onlineList + 1] = { sid = humans[i]:SteamID(), nick = humans[i]:Nick() }
                end
            end
        end

        SendCompressed("IronRating_Open", {
            activeCat   = activeCat,
            isDedushka  = IronRating.IsDedushka(ply),
            mySID       = ply:SteamID(),
            myNick      = ply:Nick(),
            config      = IronRating.Config,
            categories  = cats,
            board       = IronRating.Cache.boards[activeCat] or {},
            onlinePlys  = onlineList,
            customCats  = IronRating.CustomCats,
        }, ply)
    end

    -- ------------------------------------------------------------------------
    -- 2.8. Единый защищенный обработчик действий (Zero-Trust)
    -- ------------------------------------------------------------------------
    net.Receive("IronRating_Action", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not CheckRateLimit(ply, 0.25) then return end

        local data = ReadCompressed()
        if not istable(data) or not isstring(data.act) then return end
        local act = data.act

        if act == "open" or act == "select_cat" then
            OpenHubForPlayer(ply, tostring(data.catId or "overall"))
            return
        end

        -- Админ-действия строго для Дедушки!
        if string.sub(act, 1, 4) == "ded_" then
            if not IronRating.IsDedushka(ply) then
                NotifyPlayer(ply, "Доступ разрешен только Дедушке (SuperAdmin)!", true)
                return
            end

            if act == "ded_save_config" and istable(data.cfg) then
                local c = data.cfg
                local bKeys = { "Enabled", "ShowFloatingBtn", "EnableOverall", "EnableDuels", "EnableClans", "EnableRich", "EnablePlaytime", "EnablePvP", "EnableBuilders" }
                for i = 1, #bKeys do
                    if c[bKeys[i]] ~= nil then IronRating.Config[bKeys[i]] = tobool(c[bKeys[i]]) end
                end
                if isstring(c.HubTitle) and #c.HubTitle > 0 then IronRating.Config.HubTitle = string.sub(c.HubTitle, 1, 80) end
                if isstring(c.SeasonName) then IronRating.Config.SeasonName = string.sub(c.SeasonName, 1, 80) end
                if isstring(c.SeasonPrizeText) then IronRating.Config.SeasonPrizeText = string.sub(c.SeasonPrizeText, 1, 180) end
                if c.PrizeTop1 ~= nil then IronRating.Config.PrizeTop1 = math_floor(IronRating.SafeNum(c.PrizeTop1, 0, 100000000, 50000)) end
                if c.PrizeTop2 ~= nil then IronRating.Config.PrizeTop2 = math_floor(IronRating.SafeNum(c.PrizeTop2, 0, 100000000, 25000)) end
                if c.PrizeTop3 ~= nil then IronRating.Config.PrizeTop3 = math_floor(IronRating.SafeNum(c.PrizeTop3, 0, 100000000, 10000)) end

                SaveConfigToDB()
                RebuildRatingCache()
                SendCompressed("IronRating_SyncBtn", { show = IronRating.Config.Enabled and IronRating.Config.ShowFloatingBtn }, nil)
                NotifyPlayer(ply, "Настройки Зала Славы сохранены в SQLite!", false)
                OpenHubForPlayer(ply, "__dedushka__")
                return
            end

            if act == "ded_create_cat" and istable(data.cat) then
                local c = data.cat
                local name = string.sub(string.Trim(tostring(c.name or "")), 1, 24)
                local unit = string.sub(string.Trim(tostring(c.unit or "очк.")), 1, 12)
                local desc = string.sub(string.Trim(tostring(c.desc or "")), 1, 160)
                local accent = tostring(c.accent or "cyan")
                if accent ~= "cyan" and accent ~= "gold" and accent ~= "green" and accent ~= "purple" and accent ~= "crimson" then
                    accent = "cyan"
                end
                if name == "" then
                    NotifyPlayer(ply, "Введи название новой категории рейтинга!", true)
                    return
                end
                local id = "custom_" .. os_time() .. "_" .. math.random(100, 999)
                sql_Query(string.format(
                    "REPLACE INTO ironrating_categories (id, name, unit, accent, descr, sort_order) VALUES (%s, %s, %s, %s, %s, %d)",
                    sql_SQLStr(id), sql_SQLStr(name), sql_SQLStr(unit), sql_SQLStr(accent), sql_SQLStr(desc), 50 + #IronRating.CustomCats
                ))
                RebuildRatingCache()
                NotifyPlayer(ply, "Новая категория «" .. name .. "» добавлена в Зал Славы!", false)
                OpenHubForPlayer(ply, "__dedushka__")
                return
            end

            if act == "ded_delete_cat" then
                local id = string.Trim(tostring(data.id or ""))
                if string.sub(id, 1, 7) == "custom_" then
                    sql_Query("DELETE FROM ironrating_categories WHERE id = " .. sql_SQLStr(id))
                    sql_Query("DELETE FROM ironrating_scores WHERE cat_id = " .. sql_SQLStr(id))
                    RebuildRatingCache()
                    NotifyPlayer(ply, "Категория удалена.", false)
                    OpenHubForPlayer(ply, "__dedushka__")
                end
                return
            end

            if act == "ded_edit_score" then
                local catId = string.Trim(tostring(data.catId or ""))
                local sid   = string.Trim(tostring(data.sid or ""))
                local mode  = tostring(data.mode or "add")
                local amt   = math_floor(IronRating.SafeNum(data.amount, -10000000, 10000000, 0))
                if sid == "" then NotifyPlayer(ply, "Выбери игрока или введи SteamID!", true) return end

                local target = player_GetBySteamID(sid)
                local nick = IsValid(target) and target:Nick() or tostring(data.nick or "Игрок")

                if catId == "overall" then
                    sql_Query(string.format("INSERT OR IGNORE INTO ironrating_players (steamid, nick, updated_at) VALUES (%s, %s, %d)", sql_SQLStr(sid), sql_SQLStr(nick), os_time()))
                    if mode == "set" then
                        sql_Query(string.format("UPDATE ironrating_players SET bonus_power = %d WHERE steamid = %s", amt, sql_SQLStr(sid)))
                    elseif mode == "sub" then
                        sql_Query(string.format("UPDATE ironrating_players SET bonus_power = bonus_power - %d WHERE steamid = %s", math.abs(amt), sql_SQLStr(sid)))
                    else
                        sql_Query(string.format("UPDATE ironrating_players SET bonus_power = bonus_power + %d WHERE steamid = %s", amt, sql_SQLStr(sid)))
                    end
                elseif string.sub(catId, 1, 7) == "custom_" then
                    if mode == "set" then
                        IronRating.SetCustomScore(catId, sid, nick, amt)
                    elseif mode == "sub" then
                        IronRating.AddCustomScore(catId, sid, nick, -math.abs(amt))
                    else
                        IronRating.AddCustomScore(catId, sid, nick, amt)
                    end
                end
                RebuildRatingCache()
                NotifyPlayer(ply, "Очки игрока " .. nick .. " обновлены!", false)
                OpenHubForPlayer(ply, "__dedushka__")
                return
            end

            if act == "ded_reward_top3" then
                local catId = tostring(data.catId or "overall")
                RebuildRatingCache()
                local board = IronRating.Cache.boards[catId] or {}
                local prizes = { IronRating.Config.PrizeTop1, IronRating.Config.PrizeTop2, IronRating.Config.PrizeTop3 }
                local awarded = 0
                for place = 1, 3 do
                    local row = board[place]
                    local pr = prizes[place] or 0
                    if row and pr > 0 then
                        local target = player_GetBySteamID(row.id)
                        if IsValid(target) then
                            GivePSPoints(target, pr)
                            awarded = awarded + 1
                            NotifyPlayer(target, "Поздравляем! Дедушка наградил тебя за #" .. place .. " место: +" .. IronRating.FormatNum(pr) .. " поинтов!", false)
                        end
                    end
                end
                NotifyPlayer(ply, "Награды выданы онлайн-призерам ТОП-3 (получили: " .. awarded .. " из 3).", false)
                return
            end
        end
    end)

    -- Чат-команды
    hook.Add("PlayerSay", "IronRating_ChatCmds", function(ply, text)
        if not IsValid(ply) then return end
        local cmd = string.Trim(IronRating.LowerRU(text))
        if cmd == "!топ" or cmd == "/топ" or cmd == "!рейтинг" or cmd == "/рейтинг" or cmd == "!top" or cmd == "!rating" then
            OpenHubForPlayer(ply, "overall")
            return ""
        elseif cmd == "!топдед" or cmd == "!рейтингдед" then
            if IronRating.IsDedushka(ply) then OpenHubForPlayer(ply, "__dedushka__") end
            return ""
        end
    end)

end

-- ============================================================================
-- 3. КЛИЕНТСКАЯ ЧАСТЬ (CLIENT - DRAGGABLE BUTTON, PODIUM, HUB & DEDUSHKA)
-- ============================================================================
if CLIENT then

    local surface_CreateFont       = surface.CreateFont
    local surface_SetDrawColor     = surface.SetDrawColor
    local surface_DrawRect         = surface.DrawRect
    local surface_SetMaterial      = surface.SetMaterial
    local surface_DrawTexturedRect = surface.DrawTexturedRect
    local surface_PlaySound        = surface.PlaySound
    local draw_RoundedBox          = draw.RoundedBox
    local draw_RoundedBoxEx        = draw.RoundedBoxEx
    local draw_SimpleText          = draw.SimpleText
    local math_Clamp               = math.Clamp
    local math_floor               = math.floor
    local math_max                 = math.max
    local math_abs                 = math.abs
    local math_Approach            = math.Approach
    local CurTime                  = CurTime
    local FrameTime                = FrameTime
    local ScrW                     = ScrW
    local ScrH                     = ScrH

    -- ------------------------------------------------------------------------
    -- 3.1. Шрифты (крупные, читаемые, 100% кириллица)
    -- ------------------------------------------------------------------------
    local function CreateFont(name, size, weight)
        surface_CreateFont(name, {
            font      = "Roboto",
            size      = size,
            weight    = weight or 600,
            extended  = true,
            antialias = true,
        })
    end

    CreateFont("IRat_Title",   24, 800)
    CreateFont("IRat_Podium",  19, 800)
    CreateFont("IRat_Section", 17, 700)
    CreateFont("IRat_Tab",     14, 700)
    CreateFont("IRat_Bold",    15, 700)
    CreateFont("IRat_Text",    15, 500)
    CreateFont("IRat_Small",   13, 500)
    CreateFont("IRat_Btn",     14, 800)

    -- ------------------------------------------------------------------------
    -- 3.2. Палитра Ironclad Neon (предкэширована, 0 аллокаций в Paint)
    -- ------------------------------------------------------------------------
    local C = {
        bg          = Color(9, 13, 22, 248),
        bgHeader    = Color(14, 20, 34, 255),
        bgCard      = Color(17, 24, 40, 242),
        bgCardHover = Color(24, 34, 56, 252),
        bgInput     = Color(11, 16, 27, 255),
        bgTabBar    = Color(12, 17, 29, 255),
        border      = Color(42, 58, 92, 195),
        text        = Color(238, 244, 255, 255),
        textMuted   = Color(150, 168, 200, 255),
        white       = Color(255, 255, 255, 255),
        cyan        = Color(0, 215, 255, 255),
        cyanSoft    = Color(0, 215, 255, 38),
        green       = Color(40, 225, 130, 255),
        greenSoft   = Color(40, 225, 130, 38),
        gold        = Color(255, 196, 48, 255),
        goldSoft    = Color(255, 196, 48, 42),
        purple      = Color(185, 105, 255, 255),
        crimson     = Color(255, 68, 96, 255),
        silver      = Color(205, 218, 235, 255),
        bronze      = Color(218, 140, 78, 255),
        floatBg     = Color(12, 18, 32, 232),
        floatHover  = Color(20, 30, 52, 248),
    }

    local ACCENTS = {
        cyan    = C.cyan,
        green   = C.green,
        gold    = C.gold,
        purple  = C.purple,
        crimson = C.crimson,
        muted   = C.textMuted,
    }

    local ICO = {
        trophy  = Material("icon16/award_star_gold_3.png", "smooth"),
        silver  = Material("icon16/award_star_silver_3.png", "smooth"),
        bronze  = Material("icon16/award_star_bronze_3.png", "smooth"),
        sword   = Material("icon16/sport_raquet.png", "smooth"),
        shield  = Material("icon16/shield.png", "smooth"),
        coins   = Material("icon16/coins.png", "smooth"),
        clock   = Material("icon16/clock.png", "smooth"),
        fire    = Material("icon16/lightning.png", "smooth"),
        brick   = Material("icon16/bricks.png", "smooth"),
        star    = Material("icon16/star.png", "smooth"),
        cog     = Material("icon16/cog.png", "smooth"),
        accept  = Material("icon16/tick.png", "smooth"),
        cancel  = Material("icon16/cross.png", "smooth"),
        add     = Material("icon16/add.png", "smooth"),
        refresh = Material("icon16/arrow_refresh.png", "smooth"),
        user    = Material("icon16/user.png", "smooth"),
    }

    local CL = {
        frame     = nil,
        floatBtn  = nil,
        activeCat = "overall",
        lastF8    = 0,
        searchQ   = "",
    }

    -- ------------------------------------------------------------------------
    -- 3.3. Сетевой транспорт и клавиша F8
    -- ------------------------------------------------------------------------
    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start("IronRating_Action")
        net.WriteUInt(#comp, 16)
        net.WriteData(comp, #comp)
        net.SendToServer()
    end

    local function ReadCompressed()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net.ReadData(len)
        if not raw then return nil end
        local json = util.Decompress(raw)
        if not json then return nil end
        return util.JSONToTable(json)
    end

    concommand.Add("ironclad_rating", function()
        SendAction({ act = "open", catId = CL.activeCat or "overall" })
    end)

    -- Хоткей F8 отключен: единое меню на F7 и кнопка РЕЙТИНГ

    -- ------------------------------------------------------------------------
    -- 3.4. Перетаскиваемая неоновая кнопка сбоку вверху экрана (Drag & Drop)
    -- ------------------------------------------------------------------------
    local function DrawIcon(mat, x, y, sz)
        if not mat then return end
        surface_SetDrawColor(255, 255, 255, 255)
        surface_SetMaterial(mat)
        surface_DrawTexturedRect(x, y, sz, sz)
    end

    local function CreateOrUpdateFloatingButton(visible)
        if not visible then
            if IsValid(CL.floatBtn) then CL.floatBtn:Remove() end
            return
        end
        if IsValid(CL.floatBtn) then return end

        local bw, bh = 152, 42
        local defX = ScrW() - bw - 18
        local defY = 18
        local savedX = tonumber(cookie.GetString("IronRating_BtnX", "")) or defX
        local savedY = tonumber(cookie.GetString("IronRating_BtnY", "")) or defY
        savedX = math_Clamp(savedX, 6, math_max(6, ScrW() - bw - 6))
        savedY = math_Clamp(savedY, 6, math_max(6, ScrH() - bh - 6))

        local btn = vgui.Create("DButton")
        btn:SetSize(bw, bh)
        btn:SetPos(savedX, savedY)
        btn:SetText("")
        btn:SetCursor("hand")
        btn:SetTooltip("Зал Славы и Рейтинги (F7 / !топ) - зажми ЛКМ чтобы перетащить")
        CL.floatBtn = btn

        btn._dragging = false
        btn._moved = false
        btn._offX = 0
        btn._offY = 0
        btn._startMX = 0
        btn._startMY = 0

        btn.OnMousePressed = function(self, mcode)
            if mcode ~= MOUSE_LEFT then return end
            self._dragging = true
            self._moved = false
            local mx, my = gui.MousePos()
            local px, py = self:GetPos()
            self._startMX = mx
            self._startMY = my
            self._offX = mx - px
            self._offY = my - py
            self:MouseCapture(true)
        end

        btn.OnCursorMoved = function(self)
            if not self._dragging then return end
            local mx, my = gui.MousePos()
            if not self._moved then
                if math_abs(mx - self._startMX) > 6 or math_abs(my - self._startMY) > 6 then
                    self._moved = true
                end
            end
            if self._moved then
                local nx = math_Clamp(mx - self._offX, 6, ScrW() - self:GetWide() - 6)
                local ny = math_Clamp(my - self._offY, 6, ScrH() - self:GetTall() - 6)
                self:SetPos(nx, ny)
            end
        end

        btn.OnMouseReleased = function(self, mcode)
            if mcode ~= MOUSE_LEFT then return end
            self._dragging = false
            self:MouseCapture(false)
            if self._moved then
                local px, py = self:GetPos()
                cookie.Set("IronRating_BtnX", tostring(math_floor(px)))
                cookie.Set("IronRating_BtnY", tostring(math_floor(py)))
            else
                surface_PlaySound("UI/buttonclick.wav")
                SendAction({ act = "open", catId = CL.activeCat or "overall" })
            end
        end

        btn.Paint = function(self, w, h)
            local hov = self:IsHovered() or self._dragging
            draw_RoundedBox(11, 0, 0, w, h, hov and C.floatHover or C.floatBg)
            draw_RoundedBoxEx(11, 0, h - 3, w, 3, C.gold, false, false, true, true)
            surface_SetDrawColor(hov and C.gold or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.trophy, 12, math_floor((h - 16) * 0.5) - 1, 16)
            draw_SimpleText("РЕЙТИНГ", "IRat_Btn", 36, h * 0.5 - 6, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Зал Славы [F7]", "IRat_Small", 36, h * 0.5 + 8, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    hook.Add("InitPostEntity", "IronRating_InitFloatBtn", function()
        timer.Simple(3, function()
            CreateOrUpdateFloatingButton(true)
        end)
    end)

    -- ------------------------------------------------------------------------
    -- 3.5. Библиотека Zero-Overlap UI компонентов
    -- ------------------------------------------------------------------------
    local function StyleScrollBar(scroll)
        local vbar = scroll:GetVBar()
        if not IsValid(vbar) then return end
        vbar:SetWide(8)
        vbar:SetHideButtons(true)
        vbar.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.bgInput) end
        vbar.btnGrip.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.border) end
    end

    local function CreateNeonButton(parent, label, accentCol, iconMat, onClick, fontName)
        local btn = vgui.Create("DButton", parent)
        btn:SetText("")
        btn:SetCursor("hand")
        local accent = accentCol or C.cyan
        local fnt = fontName or "IRat_Bold"
        local hoverAmt = 0

        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered() and self:IsEnabled()
            hoverAmt = math_Approach(hoverAmt, hovered and 1 or 0, FrameTime() * 8)

            draw_RoundedBox(9, 0, 0, w, h, hovered and C.bgCardHover or C.bgCard)
            draw_RoundedBoxEx(9, 0, h - 3, w, 3, accent, false, false, true, true)

            if hoverAmt > 0.05 then
                surface_SetDrawColor(accent.r, accent.g, accent.b, math_floor(170 * hoverAmt))
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            else
                surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 145)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            if iconMat then
                surface.SetFont(fnt)
                local tw = surface.GetTextSize(label)
                local sx = math_floor((w - (16 + 6 + tw)) * 0.5)
                DrawIcon(iconMat, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(label, fnt, sx + 22, h * 0.5 - 1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw_SimpleText(label, fnt, w * 0.5, h * 0.5 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        btn.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            if onClick then onClick(btn) end
        end
        return btn
    end

    local function CreateFlexRow(parent, height, gap)
        local row = vgui.Create("DPanel", parent)
        row:Dock(TOP)
        row:SetTall(height)
        row:DockMargin(0, 0, 0, 8)
        row.Paint = function() end
        row._items = {}
        row._gap = gap or 8

        function row:AddItem(pnl, weight)
            pnl:SetParent(self)
            self._items[#self._items + 1] = { pnl = pnl, w = weight or 1 }
            self:InvalidateLayout(true)
            return pnl
        end

        row.PerformLayout = function(self, w, h)
            local n = #self._items
            if n == 0 then return end
            local tw = 0
            for i = 1, n do tw = tw + self._items[i].w end
            local availW = w - self._gap * (n - 1)
            local x = 0
            for i = 1, n do
                local it = self._items[i]
                local iw = (i == n) and (w - x) or math_floor(availW * (it.w / tw))
                if IsValid(it.pnl) then
                    it.pnl:SetPos(x, 0)
                    it.pnl:SetSize(iw, h)
                end
                x = x + iw + self._gap
            end
        end
        return row
    end

    local function CreateNeonCard(parent, title, accentCol, iconMat, tall)
        local card = vgui.Create("DPanel", parent)
        card:Dock(TOP)
        if tall then card:SetTall(tall) end
        card:DockMargin(0, 0, 0, 10)
        card:DockPadding(14, 42, 14, 12)
        local accent = accentCol or C.gold

        card.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_RoundedBoxEx(10, 0, 0, w, 34, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 225)
            surface_DrawRect(0, 32, w, 2)
            local tx = 14
            if iconMat then
                DrawIcon(iconMat, 12, 9, 16)
                tx = 34
            end
            draw_SimpleText(title, "IRat_Section", tx, 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return card
    end

    local function CreateNeonInput(parent, label, initVal, isNumeric)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:SetTall(54)
        wrap:DockMargin(0, 0, 0, 6)
        wrap.Paint = function()
            draw_SimpleText(label, "IRat_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local entry = vgui.Create("DTextEntry", wrap)
        entry:SetPos(0, 20)
        entry:SetTall(32)
        entry:SetFont("IRat_Text")
        entry:SetText(tostring(initVal or ""))
        entry:SetNumeric(isNumeric == true)
        entry:SetTextColor(C.text)
        entry:SetCursorColor(C.cyan)
        entry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.cyan or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end
        wrap.PerformLayout = function(_, w) entry:SetWide(w) end
        return wrap, entry
    end

    local function CreateNeonToggle(parent, label, initVal, onChange)
        local pnl = vgui.Create("DButton", parent)
        pnl:SetText("")
        pnl:SetCursor("hand")
        pnl._val = (initVal == true)

        pnl.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgInput)
            draw_SimpleText(label, "IRat_Text", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local sw, sh = 44, 22
            local sx, sy = w - sw - 10, math_floor((h - sh) * 0.5)
            draw_RoundedBox(11, sx, sy, sw, sh, self._val and C.greenSoft or C.bgCard)
            surface_SetDrawColor(self._val and C.green or C.border)
            surface.DrawOutlinedRect(sx, sy, sw, sh, 1)

            local kx = self._val and (sx + sw - 18) or (sx + 4)
            draw_RoundedBox(8, kx, sy + 3, 16, 16, self._val and C.green or C.textMuted)
        end

        pnl.DoClick = function(self)
            self._val = not self._val
            surface_PlaySound("UI/buttonclick.wav")
            if onChange then onChange(self._val) end
        end
        return pnl
    end

    -- ------------------------------------------------------------------------
    -- 3.6. Рендер таблицы категории (Сезон + Подиум ТОП-3 + Мотивация + ТОП-50)
    -- ------------------------------------------------------------------------
    local function BuildCategoryView(container, st, catMeta)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = st.config or IronRating.DefaultConfig
        local board = st.board or {}
        local accent = ACCENTS[catMeta.accent] or C.gold
        local unit = catMeta.unit or "очк."
        local isTime = (catMeta.id == "playtime")

        local function FormatScore(val)
            if isTime then return IronRating.FormatHours(val) end
            return IronRating.FormatNum(val) .. " " .. unit
        end

        -- 1. Баннер Сезона и Призов (Психологический якорь)
        local seasonBar = vgui.Create("DPanel", scroll)
        seasonBar:Dock(TOP)
        seasonBar:SetTall(58)
        seasonBar:DockMargin(0, 0, 6, 10)
        seasonBar.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            surface_SetDrawColor(C.gold)
            surface_DrawRect(0, 0, w, 2)
            DrawIcon(ICO.trophy, 14, 10, 18)
            draw_SimpleText(tostring(cfg.SeasonName or "СЕЗОН #1") .. "  -  " .. tostring(catMeta.desc or ""), "IRat_Bold", 40, 19, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(tostring(cfg.SeasonPrizeText or ""), "IRat_Small", 14, 41, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- 2. Персональная мотивационная карточка («Сколько осталось до обгона»)
        local myPlace, myRow, aboveRow = nil, nil, nil
        for i = 1, #board do
            if board[i].id == st.mySID then
                myPlace = i
                myRow = board[i]
                aboveRow = board[i - 1]
                break
            end
        end

        local motCard = vgui.Create("DPanel", scroll)
        motCard:Dock(TOP)
        motCard:SetTall(64)
        motCard:DockMargin(0, 0, 6, 10)
        motCard.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 160)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            if myPlace and myRow then
                local lName, lColKey = IronRating.GetLeagueByPlace(myPlace)
                local lCol = ACCENTS[lColKey] or C.cyan
                draw_SimpleText("ТВОЯ ПОЗИЦИЯ: #" .. myPlace .. " из " .. #board .. "  [" .. lName .. "]", "IRat_Bold", 14, 21, lCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Твой результат: " .. FormatScore(myRow.score), "IRat_Text", 14, 44, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                if myPlace == 1 then
                    draw_SimpleText("ТЫ ЛИДЕР ЭТОЙ КАТЕГОРИИ! Удерживай трон!", "IRat_Bold", w - 14, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                elseif aboveRow then
                    local diff = math_max(1, (aboveRow.score or 0) - (myRow.score or 0))
                    local diffTxt = isTime and IronRating.FormatHours(diff) or (IronRating.FormatNum(diff) .. " " .. unit)
                    draw_SimpleText("До #" .. (myPlace - 1) .. " (" .. tostring(aboveRow.name) .. "): осталось " .. diffTxt .. "!", "IRat_Bold", w - 14, h * 0.5, C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            else
                draw_SimpleText("Ты еще не в ТОП-50 этой категории", "IRat_Bold", 14, 21, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Проявляй активность на сервере и ворвись в Зал Славы!", "IRat_Small", 14, 44, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        -- 3. Неоновый Подиум ТОП-3 (Серебро | ЗОЛОТО #1 | Бронза)
        if #board >= 1 then
            local podiumRow = CreateFlexRow(scroll, 118, 10)
            podiumRow:DockMargin(0, 0, 6, 10)
            local order = {
                { place = 2, col = C.silver, ico = ICO.silver, title = "#2 СЕРЕБРО" },
                { place = 1, col = C.gold,   ico = ICO.trophy, title = "#1 ЧЕМПИОН" },
                { place = 3, col = C.bronze, ico = ICO.bronze, title = "#3 БРОНЗА" },
            }
            for idx = 1, 3 do
                local od = order[idx]
                local r = board[od.place]
                local pod = vgui.Create("DPanel", podiumRow)
                pod.Paint = function(_, w, h)
                    draw_RoundedBox(12, 0, 0, w, h, C.bgCard)
                    surface_SetDrawColor(od.col)
                    surface_DrawRect(0, 0, w, od.place == 1 and 4 or 2)
                    surface_SetDrawColor(od.col.r, od.col.g, od.col.b, od.place == 1 and 180 or 90)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)

                    DrawIcon(od.ico, 14, 14, 18)
                    draw_SimpleText(od.title, "IRat_Bold", 38, 22, od.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    if r then
                        draw_SimpleText(tostring(r.name or "Игрок"), "IRat_Podium", w * 0.5, 54, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        draw_SimpleText(FormatScore(r.score), "IRat_Bold", w * 0.5, 80, od.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        draw_SimpleText(tostring(r.extra or ""), "IRat_Small", w * 0.5, 102, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    else
                        draw_SimpleText("Место свободно!", "IRat_Text", w * 0.5, 64, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end
                podiumRow:AddItem(pod, od.place == 1 and 1.25 or 1)
            end
        end

        -- 4. Поиск и полный список ТОП-50
        local listCard = CreateNeonCard(scroll, "РЕЙТИНГ: " .. tostring(catMeta.name) .. " (ТОП-" .. #board .. ")", accent, ICO[catMeta.icon] or ICO.trophy)
        listCard:DockMargin(0, 0, 6, 10)

        local searchEntry = vgui.Create("DTextEntry", listCard)
        searchEntry:Dock(TOP)
        searchEntry:SetTall(32)
        searchEntry:DockMargin(0, 0, 0, 8)
        searchEntry:SetFont("IRat_Text")
        searchEntry:SetPlaceholderText("Поиск игрока по нику...")
        searchEntry:SetText(CL.searchQ)
        searchEntry:SetTextColor(C.text)
        searchEntry:SetCursorColor(C.cyan)
        searchEntry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.cyan or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end

        local rowsHolder = vgui.Create("DPanel", listCard)
        rowsHolder:Dock(TOP)
        rowsHolder.Paint = function() end

        local function RenderBoardRows(filter)
            rowsHolder:Clear()
            local q = IronRating.LowerRU(string.Trim(filter or ""))
            local shown = 0
            for i = 1, #board do
                local r = board[i]
                if q == "" or string.find(IronRating.LowerRU(r.name or ""), q, 1, true) then
                    shown = shown + 1
                    local row = vgui.Create("DPanel", rowsHolder)
                    row:Dock(TOP)
                    row:SetTall(40)
                    row:DockMargin(0, 0, 0, 5)
                    local isMe = (r.id == st.mySID)
                    local pCol = (i == 1 and C.gold) or (i == 2 and C.silver) or (i == 3 and C.bronze) or C.textMuted
                    row.Paint = function(_, w, h)
                        draw_RoundedBox(8, 0, 0, w, h, isMe and C.cyanSoft or C.bgInput)
                        if isMe then
                            surface_SetDrawColor(C.cyan.r, C.cyan.g, C.cyan.b, 160)
                            surface.DrawOutlinedRect(0, 0, w, h, 1)
                        end
                        draw_SimpleText("#" .. i, "IRat_Bold", 14, h * 0.5, pCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw_SimpleText(tostring(r.name or "Игрок"), "IRat_Bold", 56, h * 0.5, isMe and C.cyan or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw_SimpleText(tostring(r.extra or ""), "IRat_Small", w * 0.44, h * 0.5, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw_SimpleText(FormatScore(r.score), "IRat_Bold", w - 14, h * 0.5, accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
            end
            if shown == 0 then
                local empty = vgui.Create("DLabel", rowsHolder)
                empty:Dock(TOP); empty:SetTall(36); empty:SetFont("IRat_Text"); empty:SetTextColor(C.textMuted)
                empty:SetText("Пока нет записей в этой категории.")
                shown = 1
            end
            rowsHolder:SetTall(shown * 45 + 6)
            listCard:SetTall(100 + shown * 45)
        end

        searchEntry.OnChange = function(self)
            CL.searchQ = self:GetValue() or ""
            RenderBoardRows(CL.searchQ)
        end
        RenderBoardRows(CL.searchQ)
    end

    -- ------------------------------------------------------------------------
    -- 3.7. Вкладка «ПАНЕЛЬ ДЕДУШКИ» (Конструктор категорий, очков и призов)
    -- ------------------------------------------------------------------------
    local function BuildDedushkaTab(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = table.Copy(st.config or IronRating.DefaultConfig)

        -- Блок 1: Настройки Зала Славы, Сезона и видимости стандартных рейтингов
        local cfgCard = CreateNeonCard(scroll, "1. НАСТРОЙКИ ЗАЛА СЛАВЫ, СЕЗОНА И КАТЕГОРИЙ (SQLITE)", C.crimson, ICO.cog, 430)
        cfgCard:DockMargin(0, 0, 6, 10)

        local t1 = CreateFlexRow(cfgCard, 34, 8)
        t1:AddItem(CreateNeonToggle(t1, "Система рейтинга ВКЛ", cfg.Enabled, function(v) cfg.Enabled = v end), 1)
        t1:AddItem(CreateNeonToggle(t1, "Плавающая кнопка сбоку", cfg.ShowFloatingBtn, function(v) cfg.ShowFloatingBtn = v end), 1)
        t1:AddItem(CreateNeonToggle(t1, "Общий Зал Славы", cfg.EnableOverall, function(v) cfg.EnableOverall = v end), 1)

        local t2 = CreateFlexRow(cfgCard, 34, 8)
        t2:AddItem(CreateNeonToggle(t2, "Топ Дуэлянтов", cfg.EnableDuels, function(v) cfg.EnableDuels = v end), 1)
        t2:AddItem(CreateNeonToggle(t2, "Топ Кланов", cfg.EnableClans, function(v) cfg.EnableClans = v end), 1)
        t2:AddItem(CreateNeonToggle(t2, "Топ Богачей (PS)", cfg.EnableRich, function(v) cfg.EnableRich = v end), 1)

        local t3 = CreateFlexRow(cfgCard, 34, 8)
        t3:AddItem(CreateNeonToggle(t3, "Легенды Времени", cfg.EnablePlaytime, function(v) cfg.EnablePlaytime = v end), 1)
        t3:AddItem(CreateNeonToggle(t3, "Бойцы PvP", cfg.EnablePvP, function(v) cfg.EnablePvP = v end), 1)
        t3:AddItem(CreateNeonToggle(t3, "Строители", cfg.EnableBuilders, function(v) cfg.EnableBuilders = v end), 1)

        local ir1 = CreateFlexRow(cfgCard, 54, 8)
        local wHT, eHT = CreateNeonInput(ir1, "Заголовок окна:", cfg.HubTitle, false)
        local wSN, eSN = CreateNeonInput(ir1, "Название сезона:", cfg.SeasonName, false)
        ir1:AddItem(wHT, 1); ir1:AddItem(wSN, 1)

        local _, eSP = CreateNeonInput(cfgCard, "Текст призового фонда сезона:", cfg.SeasonPrizeText, false)

        local ir2 = CreateFlexRow(cfgCard, 54, 8)
        local wP1, eP1 = CreateNeonInput(ir2, "Приз #1 (pts):", cfg.PrizeTop1, true)
        local wP2, eP2 = CreateNeonInput(ir2, "Приз #2 (pts):", cfg.PrizeTop2, true)
        local wP3, eP3 = CreateNeonInput(ir2, "Приз #3 (pts):", cfg.PrizeTop3, true)
        ir2:AddItem(wP1, 1); ir2:AddItem(wP2, 1); ir2:AddItem(wP3, 1)

        local saveBtn = CreateNeonButton(cfgCard, "СОХРАНИТЬ ВСЕ НАСТРОЙКИ В SQLITE", C.green, ICO.accept, function()
            cfg.HubTitle        = eHT:GetValue()
            cfg.SeasonName      = eSN:GetValue()
            cfg.SeasonPrizeText = eSP:GetValue()
            cfg.PrizeTop1       = tonumber(eP1:GetValue()) or 50000
            cfg.PrizeTop2       = tonumber(eP2:GetValue()) or 25000
            cfg.PrizeTop3       = tonumber(eP3:GetValue()) or 10000
            SendAction({ act = "ded_save_config", cfg = cfg })
        end)
        saveBtn:Dock(TOP); saveBtn:SetTall(40); saveBtn:DockMargin(0, 4, 0, 0)

        -- Блок 2: Конструктор новых категорий рейтинга
        local customCats = st.customCats or {}
        local catCard = CreateNeonCard(scroll, "2. ДОБАВИТЬ НОВУЮ ТЕМУ РЕЙТИНГА (" .. #customCats .. " кастомных)", C.cyan, ICO.add, 224 + #customCats * 40)
        catCard:DockMargin(0, 0, 6, 10)

        local newAccent = "cyan"
        local cr1 = CreateFlexRow(catCard, 54, 8)
        local wCN, eCN = CreateNeonInput(cr1, "Название темы (напр. ИВЕНТЫ / РЫБАКИ):", "", false)
        local wCU, eCU = CreateNeonInput(cr1, "Единица (очк. / рыб / побед):", "очк.", false)
        local cAccWrap = vgui.Create("DPanel", cr1)
        cAccWrap.Paint = function() draw_SimpleText("Цвет:", "IRat_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local cAcc = vgui.Create("DComboBox", cAccWrap)
        cAcc:SetPos(0, 20); cAcc:SetTall(32); cAcc:SetFont("IRat_Bold"); cAcc:SetTextColor(C.text); cAcc:SetSortItems(false)
        cAcc:AddChoice("Голубой", "cyan", true)
        cAcc:AddChoice("Золотой", "gold", false)
        cAcc:AddChoice("Зеленый", "green", false)
        cAcc:AddChoice("Фиолетовый", "purple", false)
        cAcc:AddChoice("Красный", "crimson", false)
        cAcc.OnSelect = function(_, _, _, v) newAccent = v or "cyan" end
        cAcc.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        cAccWrap.PerformLayout = function(_, w) cAcc:SetWide(w) end
        cr1:AddItem(wCN, 1.5); cr1:AddItem(wCU, 0.8); cr1:AddItem(cAccWrap, 0.7)

        local _, eCD = CreateNeonInput(catCard, "Короткое описание темы:", "", false)

        local addCatBtn = CreateNeonButton(catCard, "СОЗДАТЬ НОВУЮ КАТЕГОРИЮ РЕЙТИНГА", C.cyan, ICO.add, function()
            SendAction({
                act = "ded_create_cat",
                cat = { name = eCN:GetValue(), unit = eCU:GetValue(), desc = eCD:GetValue(), accent = newAccent },
            })
        end)
        addCatBtn:Dock(TOP); addCatBtn:SetTall(38); addCatBtn:DockMargin(0, 2, 0, 8)

        for i = 1, #customCats do
            local cc = customCats[i]
            local row = CreateFlexRow(catCard, 34, 8)
            local lbl = vgui.Create("DPanel", row)
            lbl.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(cc.name .. " (" .. cc.unit .. ")  -  " .. tostring(cc.desc or ""), "IRat_Small", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            row:AddItem(lbl, 2.4)
            row:AddItem(CreateNeonButton(row, "УДАЛИТЬ", C.crimson, ICO.cancel, function()
                SendAction({ act = "ded_delete_cat", id = cc.id })
            end, "IRat_Small"), 0.7)
        end

        -- Блок 3: Редактор очков игроков и Выдача наград ТОП-3
        local editCard = CreateNeonCard(scroll, "3. УПРАВЛЕНИЕ ОЧКАМИ ИГРОКОВ И НАГРАЖДЕНИЕ ТОП-3", C.gold, ICO.trophy, 226)
        editCard:DockMargin(0, 0, 6, 10)

        local selCatId = "overall"
        local selSID = ""
        local selNick = ""

        local er1 = CreateFlexRow(editCard, 36, 8)
        local catBox = vgui.Create("DComboBox", er1)
        catBox:SetFont("IRat_Bold"); catBox:SetTextColor(C.text); catBox:SetSortItems(false)
        catBox:AddChoice("Бонус в Общий Зал Славы", "overall", true)
        for i = 1, #customCats do
            catBox:AddChoice("Категория: " .. customCats[i].name, customCats[i].id, false)
        end
        catBox.OnSelect = function(_, _, _, v) selCatId = v or "overall" end
        catBox.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.gold)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local plyBox = vgui.Create("DComboBox", er1)
        plyBox:SetFont("IRat_Bold"); plyBox:SetTextColor(C.text); plyBox:SetSortItems(false)
        plyBox:SetValue("Выбери игрока онлайн...")
        for i = 1, #(st.onlinePlys or {}) do
            local op = st.onlinePlys[i]
            plyBox:AddChoice(op.nick .. " (" .. op.sid .. ")", op, false)
        end
        plyBox.OnSelect = function(_, _, _, op)
            if istable(op) then selSID = op.sid; selNick = op.nick end
        end
        plyBox.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.cyan)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        er1:AddItem(catBox, 1)
        er1:AddItem(plyBox, 1)

        local er2 = CreateFlexRow(editCard, 54, 8)
        local wSID, eSID = CreateNeonInput(er2, "Или впиши SteamID вручную:", "", false)
        local wAmt, eAmt = CreateNeonInput(er2, "Количество очков:", "100", true)
        er2:AddItem(wSID, 1.4); er2:AddItem(wAmt, 0.8)

        local function SubmitScore(mode)
            local sid = string.Trim(eSID:GetValue() or "")
            if sid == "" then sid = selSID end
            SendAction({ act = "ded_edit_score", catId = selCatId, sid = sid, nick = selNick, mode = mode, amount = tonumber(eAmt:GetValue()) or 0 })
        end

        local er3 = CreateFlexRow(editCard, 38, 8)
        er3:AddItem(CreateNeonButton(er3, "+ ДОБАВИТЬ", C.green, ICO.add, function() SubmitScore("add") end, "IRat_Small"), 1)
        er3:AddItem(CreateNeonButton(er3, "- СНЯТЬ", C.crimson, ICO.cancel, function() SubmitScore("sub") end, "IRat_Small"), 1)
        er3:AddItem(CreateNeonButton(er3, "= ЗАДАТЬ", C.cyan, ICO.accept, function() SubmitScore("set") end, "IRat_Small"), 1)
        er3:AddItem(CreateNeonButton(er3, "НАГРАДИТЬ ТОП-3 (PS)", C.gold, ICO.trophy, function()
            SendAction({ act = "ded_reward_top3", catId = selCatId })
        end, "IRat_Small"), 1.3)
    end

    -- ------------------------------------------------------------------------
    -- 3.8. Главное окно Зала Славы (Адаптивная лента вкладок, 0 наложений!)
    -- ------------------------------------------------------------------------
    local function OpenHubWindow(st)
        if IsValid(CL.frame) then CL.frame:Remove() end
        CL.activeCat = st.activeCat or "overall"

        local cfg = st.config or IronRating.DefaultConfig
        local sw, sh = ScrW(), ScrH()
        local fw = math_Clamp(math_floor(sw * 0.80), 920, 1220)
        local fh = math_Clamp(math_floor(sh * 0.84), 620, 820)

        local frame = vgui.Create("DFrame")
        frame:SetSize(fw, fh)
        frame:Center()
        frame:SetTitle("")
        frame:SetDraggable(true)
        frame:ShowCloseButton(false)
        frame:MakePopup()
        if _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(frame) end
        frame:DockPadding(14, 78, 14, 14)
        CL.frame = frame

        frame.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 66, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(C.gold.r, C.gold.g, C.gold.b, 230)
            surface_DrawRect(0, 64, w, 2)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.trophy, 18, 16, 24)
            draw_SimpleText(tostring(cfg.HubTitle or "ЗАЛ СЛАВЫ"), "IRat_Title", 52, 24, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("УНИВЕРСАЛЬНЫЙ РЕЙТИНГ IRONCLAD  -  Меню F7 или !топ", "IRat_Small", 52, 46, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeX = CreateNeonButton(frame, "X", C.crimson, nil, function() frame:Close() end, "IRat_Bold")
        closeX:SetSize(38, 36)
        closeX:SetPos(fw - 52, 15)

        local refBtn = CreateNeonButton(frame, "ОБНОВИТЬ", C.cyan, ICO.refresh, function()
            SendAction({ act = "select_cat", catId = CL.activeCat })
        end, "IRat_Small")
        refBtn:SetSize(116, 36)
        refBtn:SetPos(fw - 176, 15)

        -- Горизонтально прокручиваемая лента вкладок (0 наложений даже при 20 категориях!)
        local scroller = vgui.Create("DHorizontalScroller", frame)
        scroller:Dock(TOP)
        scroller:SetTall(42)
        scroller:DockMargin(0, 0, 0, 8)
        scroller:SetOverlap(-6)

        local cats = st.categories or {}
        local navList = {}
        for i = 1, #cats do navList[#navList + 1] = cats[i] end
        if st.isDedushka then
            navList[#navList + 1] = { id = "__dedushka__", name = "ПАНЕЛЬ ДЕДУШКИ", accent = "crimson", icon = "cog" }
        end

        for i = 1, #navList do
            local cat = navList[i]
            local col = ACCENTS[cat.accent] or C.cyan
            local ico = ICO[cat.icon] or ICO.trophy

            surface.SetFont("IRat_Tab")
            local tw = surface.GetTextSize(cat.name or "")
            local btnW = math_max(128, tw + 46)

            local tb = vgui.Create("DButton", scroller)
            tb:SetSize(btnW, 40)
            tb:SetText("")
            tb:SetCursor("hand")
            tb.Paint = function(self, w, h)
                local active = (CL.activeCat == cat.id)
                draw_RoundedBox(10, 0, 0, w, h, active and C.bgCardHover or (self:IsHovered() and C.bgCard or C.bgTabBar))
                if active then
                    draw_RoundedBoxEx(10, 0, h - 3, w, 3, col, false, false, true, true)
                    surface_SetDrawColor(col.r, col.g, col.b, 190)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                local sx = math_floor((w - (tw + 22)) * 0.5)
                DrawIcon(ico, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(cat.name, "IRat_Tab", sx + 22, h * 0.5 - 1, active and C.white or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            tb.DoClick = function()
                surface_PlaySound("UI/buttonclick.wav")
                if CL.activeCat ~= cat.id then
                    SendAction({ act = "select_cat", catId = cat.id })
                end
            end
            scroller:AddPanel(tb)
        end

        local content = vgui.Create("DPanel", frame)
        content:Dock(FILL)
        content.Paint = function() end

        if CL.activeCat == "__dedushka__" and st.isDedushka then
            BuildDedushkaTab(content, st)
        else
            local foundMeta = cats[1] or { id = "overall", name = "ЗАЛ СЛАВЫ", unit = "очк.", accent = "gold", desc = "", icon = "trophy" }
            for i = 1, #cats do
                if cats[i].id == CL.activeCat then foundMeta = cats[i] break end
            end
            BuildCategoryView(content, st, foundMeta)
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.9. Сетевые приемники клиента
    -- ------------------------------------------------------------------------
    net.Receive("IronRating_Open", function()
        local st = ReadCompressed()
        if istable(st) then OpenHubWindow(st) end
    end)

    net.Receive("IronRating_SyncBtn", function()
        local d = ReadCompressed()
        if istable(d) then CreateOrUpdateFloatingButton(d.show == true) end
    end)

    net.Receive("IronRating_Notify", function()
        local n = ReadCompressed()
        if not istable(n) then return end
        chat.AddText(n.err and C.crimson or C.gold, "[Зал Славы] ", C.text, tostring(n.text or ""))
        surface_PlaySound(n.err and "buttons/button10.wav" or "buttons/button14.wav")
    end)

end

