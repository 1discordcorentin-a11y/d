-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_03_duel_system.lua
--[[
================================================================================
  DUEL SYSTEM ELITE V5.1 - IRONCLAD NEON EDITION (ZERO-LAG + INTERACTIVE UI)
  Сервер: «Дедушка|Песочница» | Совместимость: Ironclad V100.0 + PointShop 1 + ULX
  Путь установки: garrysmod/lua/autorun/sh_duel_system.lua
================================================================================
  Ключевые особенности V5.1:
  - 0 SQL-запросов при открытии меню (полное RAM-кэширование статов, топа и истории)
  - Интерактивные кнопки прямо в уведомлениях (быстрая ставка, реванш в 1 клик, топ)
  - Кнопочное управление без чата (быстрые кнопки в шапке + клавиша F7 -> Дуэли + чат-команды)
  - Глобальный Топ-50 дуэлянтов + Глобальная статистика сервера + 6 фильтров сортировки
  - Подробное Досье каждого игрока по клику (Ранг ELO, K/D, винрейт, серии, прибыль, вызов)
  - 7 режимов оружия, Арена с телепортом под каждую карту, полная изоляция урона
  - Тотализатор с живыми коэффициентами, честными выплатами и 100% возвратом при отмене/ничьей
  - Панель Дедушки (superadmin / OwnerSteamIDs): полный контроль, настройки в SQLite, арена
  - Стандарт Ironclad: Zero-Trust net, сжатый JSON, 0 аллокаций в Paint/HUDPaint, 0 эмодзи
================================================================================
]]

DuelElite = DuelElite or {}
DuelElite.Version = "5.1.0 IRONCLAD NEON"

-- ============================================================================
-- 1. ОБЩИЕ НАСТРОЙКИ, РАНГИ ELO И УТИЛИТЫ (SHARED)
-- ============================================================================

DuelElite.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

DuelElite.DefaultConfig = {
    Enabled             = true,
    AllowBetting        = true,
    AllowWeaponModes    = true,
    AllowArenaTeleport  = true,
    ShowHUDBanners      = true,
    GlobalChatAlerts    = true,
    NoDamageOutsideDuel = true,
    Commission          = 0.05,    -- 5% комиссия сервера
    MinBet              = 1,       -- минимальная ставка
    MaxBet              = 1000000, -- максимальная ставка
    MinTime             = 2,       -- минимум минут
    MaxTime             = 60,      -- максимум минут
    MinKills            = 1,       -- минимум убийств
    MaxKills            = 50,      -- максимум убийств
    InviteCooldown      = 5,       -- кд приглашений (сек)
    InviteLifetime      = 60,      -- время жизни приглашения (сек)
    CountdownSeconds    = 3,       -- отсчет перед боем (сек)
    KillStreakAnnounce  = 3,       -- с какой серии объявлять стрик
    BigBetThreshold     = 5000,    -- порог крупной ставки для оповещения
    RematchTimeout      = 30,      -- время на реванш (сек)
}

DuelElite.Config = DuelElite.Config or table.Copy(DuelElite.DefaultConfig)

DuelElite.WeaponModes = {
    {
        id = "sandbox",
        name = "Свое оружие (Песочница)",
        short = "Свое оружие",
        desc = "Бой на своем текущем вооружении",
        weapons = nil,
    },
    {
        id = "crowbar",
        name = "Только монтировки",
        short = "Монтировки",
        desc = "Классическая рубка в ближнем бою",
        weapons = { { cls = "weapon_crowbar" } },
    },
    {
        id = "revolver",
        name = "Револьверы (.357)",
        short = "Револьверы",
        desc = "Ковбойская дуэль на точность",
        weapons = { { cls = "weapon_357", ammo = "357", count = 60 } },
    },
    {
        id = "shotgun",
        name = "Дробовики",
        short = "Дробовики",
        desc = "Жесткий ближний бой на дробовиках",
        weapons = { { cls = "weapon_shotgun", ammo = "Buckshot", count = 64 } },
    },
    {
        id = "crossbow",
        name = "Арбалеты (Снайперы)",
        short = "Арбалеты",
        desc = "Один точный выстрел решает исход",
        weapons = { { cls = "weapon_crossbow", ammo = "XBowBolt", count = 30 } },
    },
    {
        id = "smg",
        name = "Автоматы (SMG)",
        short = "SMG",
        desc = "Динамичная перестрелка на автоматах",
        weapons = { { cls = "weapon_smg1", ammo = "SMG1", count = 270 } },
    },
    {
        id = "ar2",
        name = "Импульсные винтовки (AR2)",
        short = "AR2",
        desc = "Тяжелая перестрелка на AR2",
        weapons = { { cls = "weapon_ar2", ammo = "AR2", count = 210 } },
    },
}

DuelElite.WeaponModeById = {}
for idx = 1, #DuelElite.WeaponModes do
    local m = DuelElite.WeaponModes[idx]
    DuelElite.WeaponModeById[m.id] = m
end

DuelElite.EloRanks = {
    { min = 1800, title = "Бог Арены",     col = "crimson" },
    { min = 1500, title = "Легенда",       col = "gold" },
    { min = 1300, title = "Мастер Арены",  col = "purple" },
    { min = 1150, title = "Гладиатор",     col = "cyan" },
    { min = 1020, title = "Боец",          col = "green" },
    { min = 0,    title = "Новичок",       col = "muted" },
}

function DuelElite.GetEloRank(elo)
    local n = tonumber(elo) or 1000
    for i = 1, #DuelElite.EloRanks do
        local r = DuelElite.EloRanks[i]
        if n >= r.min then return r.title, r.col end
    end
    return "Новичок", "muted"
end

function DuelElite.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if DuelElite.OwnerSteamIDs[ply:SteamID()] then return true end
    if ply:IsSuperAdmin() then return true end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return grp == "superadmin"
end

function DuelElite.SafeNum(val, minV, maxV, fallback)
    local n = tonumber(val)
    if not n or n ~= n or n == math.huge or n == -math.huge then
        return fallback or 0
    end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

function DuelElite.FormatPoints(num)
    local n = math.floor(DuelElite.SafeNum(num, -999999999, 999999999, 0))
    local sign = n < 0 and "-" or ""
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    if string.sub(out, 1, 1) == " " then out = string.sub(out, 2) end
    return sign .. out
end

function DuelElite.FormatTime(sec)
    local s = math.max(0, math.floor(DuelElite.SafeNum(sec, 0, 86400, 0)))
    local m = math.floor(s / 60)
    local r = s % 60
    return string.format("%02d:%02d", m, r)
end

-- Безопасный нижний регистр для кириллицы и латиницы
local RU_UPPER_TO_LOWER = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

function DuelElite.LowerRU(str)
    if not isstring(str) then return "" end
    local s = string.lower(str)
    for up, lo in pairs(RU_UPPER_TO_LOWER) do
        s = string.gsub(s, up, lo)
    end
    return s
end

-- ============================================================================
-- 2. СЕРВЕРНАЯ ЧАСТЬ (SERVER - ZERO-LAG RAM CACHE + IRONCLAD ZERO-TRUST)
-- ============================================================================
if SERVER then

    local util_AddNetworkString = util.AddNetworkString
    local util_Compress         = util.Compress
    local util_Decompress       = util.Decompress
    local util_TableToJSON      = util.TableToJSON
    local util_JSONToTable      = util.JSONToTable
    local net_Start             = net.Start
    local net_WriteUInt         = net.WriteUInt
    local net_WriteData         = net.WriteData
    local net_WriteString       = net.WriteString
    local net_ReadUInt          = net.ReadUInt
    local net_ReadData          = net.ReadData
    local net_Send              = net.Send
    local net_Broadcast         = net.Broadcast
    local sql_Query             = sql.Query
    local sql_SQLStr            = sql.SQLStr
    local CurTime               = CurTime
    local os_time               = os.time
    local math_floor            = math.floor
    local math_max              = math.max
    local math_ceil             = math.ceil
    local player_GetAll         = player.GetAll
    local player_GetBySteamID   = player.GetBySteamID

    local NET_CHANNELS = {
        "DuelElite_Action",
        "DuelElite_State",
        "DuelElite_HUD",
        "DuelElite_Banner",
        "DuelElite_Chat",
        "DuelElite_Invite",
        "DuelElite_Result",
        "DuelElite_Toast",
        "DuelElite_Sound",
    }

    for i = 1, #NET_CHANNELS do
        util_AddNetworkString(NET_CHANNELS[i])
    end

    -- Состояние и RAM-кэш сервера (0 SQL-запросов при открытии меню)
    DuelElite.ActiveDuels     = DuelElite.ActiveDuels or {}
    DuelElite.PlayerDuel      = DuelElite.PlayerDuel or {}
    DuelElite.PendingInvites  = DuelElite.PendingInvites or {}
    DuelElite.InviteCooldowns = DuelElite.InviteCooldowns or {}
    DuelElite.RematchMemory   = DuelElite.RematchMemory or {}
    DuelElite.RateLimits      = DuelElite.RateLimits or {}
    DuelElite.NextDuelId      = DuelElite.NextDuelId or 1
    DuelElite.ArenaSpawns     = DuelElite.ArenaSpawns or nil

    DuelElite.Cache = DuelElite.Cache or {
        stats       = {}, -- [steamid] = stats table
        leaderboard = {}, -- Top 50
        globalStats = {}, -- Aggregate server totals
        history     = {}, -- Last 30 duels
        dirty       = true,
    }

    -- ------------------------------------------------------------------------
    -- 2.1. Интеграция с Ironclad Omega V100.0 Puzzle Bus
    -- ------------------------------------------------------------------------
    local function RegisterWithIronclad()
        if not _G.Ironclad then return end
        if isfunction(_G.Ironclad.RegisterModule) then
            pcall(_G.Ironclad.RegisterModule, {
                id = "duels_elite",
                name = "Система Дуэлей Elite V5.1",
                version = DuelElite.Version,
                author = "Дедушка|Песочница",
                commands = { "!дуэль", "!ставка", "!топдуэлей", "!реванш", "!сдаться", "!дуэльдед", "F7" },
            })
        end
        if isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #NET_CHANNELS do
                pcall(_G.Ironclad.RegisterNetChannel, NET_CHANNELS[i], "duels_elite")
            end
        end
    end

    hook.Add("Ironclad_CoreReady", "DuelElite_IroncladRegister", RegisterWithIronclad)
    timer.Simple(1, RegisterWithIronclad)

    -- ------------------------------------------------------------------------
    -- 2.2. Сетевой транспорт (сжатый JSON < 60 КБ) и утилиты
    -- ------------------------------------------------------------------------
    local function SendCompressed(channel, tbl, target)
        local json = util_TableToJSON(tbl or {})
        if not json then return end
        local comp = util_Compress(json)
        if not comp or #comp > 60000 then return end
        net_Start(channel)
        net_WriteUInt(#comp, 16)
        net_WriteData(comp, #comp)
        if target then
            net_Send(target)
        else
            net_Broadcast()
        end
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

    local function SendChat(target, parts)
        if not parts or #parts == 0 then return end
        SendCompressed("DuelElite_Chat", parts, target)
    end

    local function SendBanner(target, title, subtitle, accentKey, duration)
        if not DuelElite.Config.ShowHUDBanners then return end
        SendCompressed("DuelElite_Banner", {
            title    = tostring(title or ""),
            subtitle = tostring(subtitle or ""),
            accent   = tostring(accentKey or "cyan"),
            duration = DuelElite.SafeNum(duration, 1.5, 10, 4.5),
        }, target)
    end

    local function SendToast(target, toastTbl)
        if not DuelElite.Config.ShowHUDBanners then return end
        SendCompressed("DuelElite_Toast", toastTbl, target)
    end

    local function SendSound(target, soundPath)
        if not soundPath or soundPath == "" then return end
        net_Start("DuelElite_Sound")
        net_WriteString(soundPath)
        if target then
            net_Send(target)
        else
            net_Broadcast()
        end
    end

    local function CheckRateLimit(ply, cooldown)
        if not IsValid(ply) then return false end
        local sid = ply:SteamID()
        local now = CurTime()
        local last = DuelElite.RateLimits[sid] or 0
        if now - last < (cooldown or 0.25) then return false end
        DuelElite.RateLimits[sid] = now
        return true
    end

    -- ------------------------------------------------------------------------
    -- 2.3. Безопасная обертка PointShop 1
    -- ------------------------------------------------------------------------
    local function HasPoints(ply, amount)
        amount = math_floor(DuelElite.SafeNum(amount, 0, 100000000, 0))
        if amount <= 0 then return true end
        if not IsValid(ply) then return false end
        if isfunction(ply.PS_HasPoints) then
            local ok, res = pcall(ply.PS_HasPoints, ply, amount)
            return ok and res == true
        end
        return false
    end

    local function TakePoints(ply, amount)
        amount = math_floor(DuelElite.SafeNum(amount, 0, 100000000, 0))
        if amount <= 0 then return true end
        if not IsValid(ply) then return false end
        if isfunction(ply.PS_TakePoints) then
            local ok = pcall(ply.PS_TakePoints, ply, amount)
            return ok
        end
        return false
    end

    local function GivePoints(ply, amount)
        amount = math_floor(DuelElite.SafeNum(amount, 0, 100000000, 0))
        if amount <= 0 then return true end
        if not IsValid(ply) then return false end
        if isfunction(ply.PS_GivePoints) then
            local ok = pcall(ply.PS_GivePoints, ply, amount)
            return ok
        end
        return false
    end

    local function GetPoints(ply)
        if not IsValid(ply) then return 0 end
        if isfunction(ply.PS_GetPoints) then
            local ok, pts = pcall(ply.PS_GetPoints, ply)
            if ok and isnumber(pts) then return math_floor(pts) end
        end
        return 0
    end

    -- ------------------------------------------------------------------------
    -- 2.4. База данных SQLite + RAM-кэш (0 нагрузки на тикрейт)
    -- ------------------------------------------------------------------------
    local function InitDatabase()
        sql_Query([[
            CREATE TABLE IF NOT EXISTS duel_elite_stats (
                steamid TEXT PRIMARY KEY,
                nick TEXT NOT NULL DEFAULT 'Игрок',
                wins INTEGER NOT NULL DEFAULT 0,
                losses INTEGER NOT NULL DEFAULT 0,
                draws INTEGER NOT NULL DEFAULT 0,
                kills INTEGER NOT NULL DEFAULT 0,
                deaths INTEGER NOT NULL DEFAULT 0,
                streak INTEGER NOT NULL DEFAULT 0,
                best_streak INTEGER NOT NULL DEFAULT 0,
                elo INTEGER NOT NULL DEFAULT 1000,
                total_won INTEGER NOT NULL DEFAULT 0,
                total_lost INTEGER NOT NULL DEFAULT 0,
                bets_won INTEGER NOT NULL DEFAULT 0,
                bets_total INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS duel_elite_config (
                cfg_key TEXT PRIMARY KEY,
                cfg_val TEXT NOT NULL
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS duel_elite_arenas (
                map_name TEXT PRIMARY KEY,
                p1_pos TEXT NOT NULL,
                p1_ang TEXT NOT NULL,
                p2_pos TEXT NOT NULL,
                p2_ang TEXT NOT NULL
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS duel_elite_history (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                p1_name TEXT NOT NULL,
                p2_name TEXT NOT NULL,
                winner_name TEXT NOT NULL,
                score TEXT NOT NULL,
                mode_name TEXT NOT NULL,
                pot INTEGER NOT NULL DEFAULT 0,
                bets_pool INTEGER NOT NULL DEFAULT 0,
                ts INTEGER NOT NULL DEFAULT 0
            )
        ]])
    end

    local function LoadConfigFromDB()
        DuelElite.Config = table.Copy(DuelElite.DefaultConfig)
        local rows = sql_Query("SELECT cfg_key, cfg_val FROM duel_elite_config")
        if istable(rows) then
            for i = 1, #rows do
                local k = rows[i].cfg_key
                local v = rows[i].cfg_val
                local def = DuelElite.DefaultConfig[k]
                if def ~= nil then
                    if isbool(def) then
                        DuelElite.Config[k] = (v == "1" or v == "true")
                    elseif isnumber(def) then
                        DuelElite.Config[k] = DuelElite.SafeNum(v, nil, nil, def)
                    else
                        DuelElite.Config[k] = tostring(v)
                    end
                end
            end
        end
    end

    local function SaveConfigToDB()
        for k, def in pairs(DuelElite.DefaultConfig) do
            local val = DuelElite.Config[k]
            if val == nil then val = def end
            local strVal = isbool(val) and (val and "1" or "0") or tostring(val)
            sql_Query("REPLACE INTO duel_elite_config (cfg_key, cfg_val) VALUES (" .. sql_SQLStr(k) .. ", " .. sql_SQLStr(strVal) .. ")")
        end
    end

    local function VecToStr(v)
        return string.format("%.2f %.2f %.2f", v.x, v.y, v.z)
    end

    local function AngToStr(a)
        return string.format("%.2f %.2f %.2f", a.p, a.y, a.r)
    end

    local function StrToVec(s)
        if not s or s == "" then return nil end
        local x, y, z = string.match(s, "([%-%.%d]+)%s+([%-%.%d]+)%s+([%-%.%d]+)")
        if not x then return nil end
        return Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
    end

    local function StrToAng(s)
        if not s or s == "" then return Angle(0, 0, 0) end
        local p, y, r = string.match(s, "([%-%.%d]+)%s+([%-%.%d]+)%s+([%-%.%d]+)")
        if not p then return Angle(0, 0, 0) end
        return Angle(tonumber(p) or 0, tonumber(y) or 0, tonumber(r) or 0)
    end

    local function LoadArenaForMap()
        local map = string.lower(game.GetMap())
        local rows = sql_Query("SELECT * FROM duel_elite_arenas WHERE map_name = " .. sql_SQLStr(map))
        if istable(rows) and rows[1] then
            local r = rows[1]
            DuelElite.ArenaSpawns = {
                p1_pos = StrToVec(r.p1_pos),
                p1_ang = StrToAng(r.p1_ang),
                p2_pos = StrToVec(r.p2_pos),
                p2_ang = StrToAng(r.p2_ang),
            }
        else
            DuelElite.ArenaSpawns = nil
        end
    end

    local function SaveArenaForMap()
        local map = string.lower(game.GetMap())
        if not DuelElite.ArenaSpawns then
            sql_Query("DELETE FROM duel_elite_arenas WHERE map_name = " .. sql_SQLStr(map))
            return
        end
        local a = DuelElite.ArenaSpawns
        sql_Query(string.format(
            "REPLACE INTO duel_elite_arenas (map_name, p1_pos, p1_ang, p2_pos, p2_ang) VALUES (%s, %s, %s, %s, %s)",
            sql_SQLStr(map),
            sql_SQLStr(a.p1_pos and VecToStr(a.p1_pos) or ""),
            sql_SQLStr(a.p1_ang and AngToStr(a.p1_ang) or "0 0 0"),
            sql_SQLStr(a.p2_pos and VecToStr(a.p2_pos) or ""),
            sql_SQLStr(a.p2_ang and AngToStr(a.p2_ang) or "0 0 0")
        ))
    end

    local function IsArenaReady()
        local a = DuelElite.ArenaSpawns
        return DuelElite.Config.AllowArenaTeleport and a ~= nil and a.p1_pos ~= nil and a.p2_pos ~= nil
    end

    local function RebuildGlobalCache()
        -- Топ-50 глобального рейтинга
        local lb = {}
        local rows = sql_Query("SELECT * FROM duel_elite_stats ORDER BY elo DESC, wins DESC LIMIT 50")
        if istable(rows) then
            for i = 1, #rows do
                local r = rows[i]
                lb[#lb + 1] = {
                    sid    = r.steamid,
                    nick   = r.nick,
                    w      = tonumber(r.wins) or 0,
                    l      = tonumber(r.losses) or 0,
                    d      = tonumber(r.draws) or 0,
                    k      = tonumber(r.kills) or 0,
                    dt     = tonumber(r.deaths) or 0,
                    st     = tonumber(r.streak) or 0,
                    bst    = tonumber(r.best_streak) or 0,
                    elo    = tonumber(r.elo) or 1000,
                    won    = tonumber(r.total_won) or 0,
                    lost   = tonumber(r.total_lost) or 0,
                    bw     = tonumber(r.bets_won) or 0,
                    bt     = tonumber(r.bets_total) or 0,
                }
            end
        end
        DuelElite.Cache.leaderboard = lb

        -- Глобальная агрегированная статистика сервера
        local agg = sql_Query([[
            SELECT
                COUNT(*) AS total_players,
                COALESCE(SUM(wins), 0) AS total_wins,
                COALESCE(SUM(draws), 0) AS total_draws,
                COALESCE(SUM(kills), 0) AS total_kills,
                COALESCE(SUM(total_won), 0) AS total_won,
                COALESCE(MAX(best_streak), 0) AS max_streak
            FROM duel_elite_stats
        ]])
        local hAgg = sql_Query("SELECT COUNT(*) AS cnt, COALESCE(SUM(pot), 0) AS pot_sum, COALESCE(SUM(bets_pool), 0) AS bet_sum FROM duel_elite_history")

        local a1 = (istable(agg) and agg[1]) or {}
        local a2 = (istable(hAgg) and hAgg[1]) or {}
        local champ = lb[1]
        DuelElite.Cache.globalStats = {
            totalPlayers = tonumber(a1.total_players) or 0,
            totalDuels   = (tonumber(a1.total_wins) or 0) + math_floor((tonumber(a1.total_draws) or 0) * 0.5),
            totalKills   = tonumber(a1.total_kills) or 0,
            totalWon     = tonumber(a1.total_won) or 0,
            maxStreak    = tonumber(a1.max_streak) or 0,
            recentBets   = tonumber(a2.bet_sum) or 0,
            championName = champ and champ.nick or "Нет данных",
            championElo  = champ and champ.elo or 1000,
        }

        -- Последние 30 дуэлей
        local hist = {}
        local hRows = sql_Query("SELECT * FROM duel_elite_history ORDER BY id DESC LIMIT 30")
        if istable(hRows) then
            for i = 1, #hRows do
                local r = hRows[i]
                hist[#hist + 1] = {
                    p1     = r.p1_name,
                    p2     = r.p2_name,
                    winner = r.winner_name,
                    score  = r.score,
                    mode   = r.mode_name,
                    pot    = tonumber(r.pot) or 0,
                    bets   = tonumber(r.bets_pool) or 0,
                    ts     = tonumber(r.ts) or 0,
                }
            end
        end
        DuelElite.Cache.history = hist
        DuelElite.Cache.dirty = false
    end

    local function GetOrCreateStats(steamid, nick)
        if not steamid or steamid == "" then return nil end
        local cached = DuelElite.Cache.stats[steamid]
        if cached then
            if nick and nick ~= "" then cached.nick = nick end
            return cached
        end

        local rows = sql_Query("SELECT * FROM duel_elite_stats WHERE steamid = " .. sql_SQLStr(steamid))
        local st
        if istable(rows) and rows[1] then
            local r = rows[1]
            st = {
                steamid     = r.steamid,
                nick        = nick or r.nick or "Игрок",
                wins        = tonumber(r.wins) or 0,
                losses      = tonumber(r.losses) or 0,
                draws       = tonumber(r.draws) or 0,
                kills       = tonumber(r.kills) or 0,
                deaths      = tonumber(r.deaths) or 0,
                streak      = tonumber(r.streak) or 0,
                best_streak = tonumber(r.best_streak) or 0,
                elo         = tonumber(r.elo) or 1000,
                total_won   = tonumber(r.total_won) or 0,
                total_lost  = tonumber(r.total_lost) or 0,
                bets_won    = tonumber(r.bets_won) or 0,
                bets_total  = tonumber(r.bets_total) or 0,
            }
        else
            local cleanNick = nick or "Игрок"
            sql_Query(string.format(
                "INSERT OR IGNORE INTO duel_elite_stats (steamid, nick, updated_at) VALUES (%s, %s, %d)",
                sql_SQLStr(steamid), sql_SQLStr(cleanNick), os_time()
            ))
            st = {
                steamid = steamid, nick = cleanNick,
                wins = 0, losses = 0, draws = 0, kills = 0, deaths = 0,
                streak = 0, best_streak = 0, elo = 1000,
                total_won = 0, total_lost = 0, bets_won = 0, bets_total = 0,
            }
        end
        DuelElite.Cache.stats[steamid] = st
        return st
    end

    local function SaveStats(st)
        if not st or not st.steamid then return end
        DuelElite.Cache.stats[st.steamid] = st
        sql_Query(string.format([[
            REPLACE INTO duel_elite_stats
            (steamid, nick, wins, losses, draws, kills, deaths, streak, best_streak, elo, total_won, total_lost, bets_won, bets_total, updated_at)
            VALUES (%s, %s, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d)
        ]],
            sql_SQLStr(st.steamid), sql_SQLStr(st.nick or "Игрок"),
            math_floor(st.wins or 0), math_floor(st.losses or 0), math_floor(st.draws or 0),
            math_floor(st.kills or 0), math_floor(st.deaths or 0),
            math_floor(st.streak or 0), math_floor(st.best_streak or 0),
            math_max(100, math_floor(st.elo or 1000)),
            math_floor(st.total_won or 0), math_floor(st.total_lost or 0),
            math_floor(st.bets_won or 0), math_floor(st.bets_total or 0),
            os_time()
        ))
        DuelElite.Cache.dirty = true
    end

    local function AddHistoryRow(p1Name, p2Name, winnerName, scoreStr, modeName, pot, betsPool)
        sql_Query(string.format([[
            INSERT INTO duel_elite_history (p1_name, p2_name, winner_name, score, mode_name, pot, bets_pool, ts)
            VALUES (%s, %s, %s, %s, %s, %d, %d, %d)
        ]],
            sql_SQLStr(p1Name or "?"), sql_SQLStr(p2Name or "?"),
            sql_SQLStr(winnerName or "Ничья"), sql_SQLStr(scoreStr or "0:0"),
            sql_SQLStr(modeName or "Свое оружие"),
            math_floor(pot or 0), math_floor(betsPool or 0), os_time()
        ))
        sql_Query("DELETE FROM duel_elite_history WHERE id NOT IN (SELECT id FROM duel_elite_history ORDER BY id DESC LIMIT 50)")
        DuelElite.Cache.dirty = true
    end

    InitDatabase()
    LoadConfigFromDB()
    LoadArenaForMap()
    RebuildGlobalCache()

    hook.Add("PlayerInitialSpawn", "DuelElite_PreloadStats", function(ply)
        timer.Simple(1, function()
            if IsValid(ply) then
                GetOrCreateStats(ply:SteamID(), ply:Nick())
            end
        end)
    end)

    -- ------------------------------------------------------------------------
    -- 2.5. Вспомогательные функции дуэлей и тотализатора
    -- ------------------------------------------------------------------------
    local function GetDuelForPlayer(ply)
        if not IsValid(ply) then return nil end
        local sid = ply:SteamID()
        local id = DuelElite.PlayerDuel[sid]
        if not id then return nil end
        local d = DuelElite.ActiveDuels[id]
        if not d or not d.active or not IsValid(d.p1) or not IsValid(d.p2) then
            DuelElite.PlayerDuel[sid] = nil
            return nil
        end
        return d
    end

    -- Надёжный серверный перехват клавиши F6 в мультиплеере (открывает Тотализатор/Дуэли!)
    hook.Add("PlayerButtonDown", "DuelElite_ServerHotkeyF6", function(ply, btn)
        if btn ~= KEY_F6 or not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (ply._DuelF6CD or 0) > now then return end
        ply._DuelF6CD = now + 0.45
        local hasActive = (next(DuelElite.ActiveDuels) ~= nil)
        SendMenuState(ply, hasActive and 2 or 1)
    end)

    local function CalcBetPools(duel)
        local p1, p2, c1, c2 = 0, 0, 0, 0
        for _, amt in pairs(duel.betsP1) do p1 = p1 + amt; c1 = c1 + 1 end
        for _, amt in pairs(duel.betsP2) do p2 = p2 + amt; c2 = c2 + 1 end
        local total = p1 + p2
        local comm = DuelElite.SafeNum(DuelElite.Config.Commission, 0, 0.5, 0.05)
        local mult1 = (p1 > 0 and p2 > 0) and (1 + (p2 * (1 - comm)) / p1) or 1.0
        local mult2 = (p2 > 0 and p1 > 0) and (1 + (p1 * (1 - comm)) / p2) or 1.0
        return p1, p2, total, c1, c2, math.Round(mult1, 2), math.Round(mult2, 2)
    end

    local function BroadcastDuelHUD(duel)
        if not duel then return end
        local p1, p2, totalBets, _, _, m1, m2 = CalcBetPools(duel)
        local payload = {
            active      = true,
            id          = duel.id,
            p1Name      = duel.p1Name,
            p2Name      = duel.p2Name,
            p1Score     = duel.p1Score,
            p2Score     = duel.p2Score,
            p1Streak    = duel.p1Streak,
            p2Streak    = duel.p2Streak,
            maxKills    = duel.maxKills,
            endTime     = duel.endTime,
            countdownTo = duel.countdownTo or 0,
            bet         = duel.bet,
            modeName    = duel.modeShort,
            pool1       = p1,
            pool2       = p2,
            totalBets   = totalBets,
            mult1       = m1,
            mult2       = m2,
        }
        local targets = {}
        if IsValid(duel.p1) then targets[#targets + 1] = duel.p1 end
        if IsValid(duel.p2) then targets[#targets + 1] = duel.p2 end
        for sid, _ in pairs(duel.betsP1) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) and b ~= duel.p1 and b ~= duel.p2 then targets[#targets + 1] = b end
        end
        for sid, _ in pairs(duel.betsP2) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) and b ~= duel.p1 and b ~= duel.p2 then targets[#targets + 1] = b end
        end
        if #targets > 0 then
            SendCompressed("DuelElite_HUD", payload, targets)
        end
    end

    local function ClearDuelHUD(duel)
        local targets = {}
        if IsValid(duel.p1) then targets[#targets + 1] = duel.p1 end
        if IsValid(duel.p2) then targets[#targets + 1] = duel.p2 end
        for sid, _ in pairs(duel.betsP1) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) then targets[#targets + 1] = b end
        end
        for sid, _ in pairs(duel.betsP2) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) then targets[#targets + 1] = b end
        end
        if #targets > 0 then
            SendCompressed("DuelElite_HUD", { active = false }, targets)
        end
    end

    local function SavePlayerSnapshot(ply)
        if not IsValid(ply) then return nil end
        local weps = {}
        for _, w in ipairs(ply:GetWeapons()) do
            if IsValid(w) then weps[#weps + 1] = w:GetClass() end
        end
        return {
            pos     = ply:GetPos(),
            ang     = ply:EyeAngles(),
            hp      = ply:Health(),
            armor   = ply:Armor(),
            weapons = weps,
        }
    end

    local function ApplyModeLoadout(ply, modeId)
        if not IsValid(ply) or not ply:Alive() then return end
        local mode = DuelElite.WeaponModeById[modeId]
        ply:SetHealth(100)
        ply:SetArmor(100)
        if not mode or not mode.weapons then return end
        ply:StripWeapons()
        for i = 1, #mode.weapons do
            local w = mode.weapons[i]
            ply:Give(w.cls)
            if w.ammo and w.count then ply:SetAmmo(w.count, w.ammo) end
        end
        if mode.weapons[1] then ply:SelectWeapon(mode.weapons[1].cls) end
    end

    local function RestorePlayerSnapshot(ply, snap, usedArena, usedWeaponMode)
        if not IsValid(ply) then return end
        ply:Freeze(false)
        if not ply:Alive() then return end
        if usedWeaponMode and snap and istable(snap.weapons) then
            ply:StripWeapons()
            for i = 1, #snap.weapons do ply:Give(snap.weapons[i]) end
        end
        if usedArena and snap and snap.pos then
            ply:SetPos(snap.pos + Vector(0, 0, 8))
            if snap.ang then ply:SetEyeAngles(snap.ang) end
        end
        ply:SetHealth(100)
    end

    local function TeleportToArenaSlot(ply, slotIdx)
        if not IsValid(ply) or not IsArenaReady() then return end
        local a = DuelElite.ArenaSpawns
        if slotIdx == 1 and a.p1_pos then
            ply:SetPos(a.p1_pos + Vector(0, 0, 8))
            if a.p1_ang then ply:SetEyeAngles(a.p1_ang) end
        elseif slotIdx == 2 and a.p2_pos then
            ply:SetPos(a.p2_pos + Vector(0, 0, 8))
            if a.p2_ang then ply:SetEyeAngles(a.p2_ang) end
        end
        ply:SetVelocity(Vector(0, 0, 0))
    end

    -- ------------------------------------------------------------------------
    -- 2.6. Запуск, завершение и отмена дуэлей
    -- ------------------------------------------------------------------------
    local function StartDuel(p1, p2, bet, durationMin, maxKills, modeId)
        if not IsValid(p1) or not IsValid(p2) then return false, "Один из игроков вышел с сервера." end
        if GetDuelForPlayer(p1) or GetDuelForPlayer(p2) then
            return false, "Один из игроков уже участвует в дуэли."
        end
        if not HasPoints(p1, bet) then return false, p1:Nick() .. " не хватает поинтов для ставки." end
        if not HasPoints(p2, bet) then return false, p2:Nick() .. " не хватает поинтов для ставки." end

        if bet > 0 then
            TakePoints(p1, bet)
            TakePoints(p2, bet)
        end

        local mode = DuelElite.WeaponModeById[modeId] or DuelElite.WeaponModes[1]
        local useMode = DuelElite.Config.AllowWeaponModes and (mode.weapons ~= nil)
        local useArena = IsArenaReady()
        local cd = math_floor(DuelElite.SafeNum(DuelElite.Config.CountdownSeconds, 0, 10, 3))

        local id = DuelElite.NextDuelId
        DuelElite.NextDuelId = id + 1

        local duel = {
            id           = id,
            p1           = p1,
            p2           = p2,
            p1SID        = p1:SteamID(),
            p2SID        = p2:SteamID(),
            p1Name       = p1:Nick(),
            p2Name       = p2:Nick(),
            p1Score      = 0,
            p2Score      = 0,
            p1Streak     = 0,
            p2Streak     = 0,
            p1Deaths     = 0,
            p2Deaths     = 0,
            firstBlood   = false,
            matchPoint   = false,
            bet          = bet,
            maxKills     = maxKills,
            durationMin  = durationMin,
            modeId       = mode.id,
            modeName     = mode.name,
            modeShort    = mode.short,
            useArena     = useArena,
            useWeapon    = useMode,
            startTime    = CurTime() + cd,
            countdownTo  = CurTime() + cd,
            endTime      = CurTime() + cd + (durationMin * 60),
            betsP1       = {},
            betsP2       = {},
            snap1        = SavePlayerSnapshot(p1),
            snap2        = SavePlayerSnapshot(p2),
            active       = true,
        }

        DuelElite.ActiveDuels[id] = duel
        DuelElite.PlayerDuel[duel.p1SID] = id
        DuelElite.PlayerDuel[duel.p2SID] = id

        if not p1:Alive() then p1:Spawn() end
        if not p2:Alive() then p2:Spawn() end

        if useArena then
            TeleportToArenaSlot(p1, 1)
            TeleportToArenaSlot(p2, 2)
        end
        ApplyModeLoadout(p1, mode.id)
        ApplyModeLoadout(p2, mode.id)

        if cd > 0 then
            p1:Freeze(true)
            p2:Freeze(true)
            timer.Simple(cd, function()
                local d = DuelElite.ActiveDuels[id]
                if not d or not d.active then return end
                if IsValid(d.p1) then d.p1:Freeze(false) end
                if IsValid(d.p2) then d.p2:Freeze(false) end
                d.countdownTo = 0
                SendBanner({ d.p1, d.p2 }, "В БОЙ!", d.p1Name .. " vs " .. d.p2Name .. " (" .. d.modeShort .. ")", "crimson", 2.5)
                SendSound({ d.p1, d.p2 }, "ambient/alarms/klaxon1.wav")
                BroadcastDuelHUD(d)
            end)
        end

        BroadcastDuelHUD(duel)

        -- Глобальное чат-оповещение
        if DuelElite.Config.GlobalChatAlerts then
            local potText = bet > 0 and (DuelElite.FormatPoints(bet * 2) .. " поинтов") or "На интерес"
            SendChat(nil, {
                { c = "cyan",   t = "[ДУЭЛЬ] " },
                { c = "white",  t = "Началась битва: " },
                { c = "gold",   t = duel.p1Name },
                { c = "white",  t = " против " },
                { c = "gold",   t = duel.p2Name },
                { c = "white",  t = "! Режим: " },
                { c = "purple", t = duel.modeShort },
                { c = "white",  t = " | Банк: " },
                { c = "green",  t = potText },
                { c = "white",  t = " | До " .. maxKills .. " уб. (Меню и ставки: F6 или !ставка)" },
            })
        end

        -- Интерактивное уведомление с кнопкой «ПОСТАВИТЬ» для всех зрителей!
        if DuelElite.Config.AllowBetting then
            local spectators = {}
            local all = player_GetAll()
            for i = 1, #all do
                local pl = all[i]
                if IsValid(pl) and pl ~= p1 and pl ~= p2 then
                    spectators[#spectators + 1] = pl
                end
            end
            if #spectators > 0 then
                SendToast(spectators, {
                    title    = "НАЧАЛАСЬ ДУЭЛЬ!",
                    subtitle = duel.p1Name .. " vs " .. duel.p2Name .. " (" .. duel.modeShort .. ")",
                    accent   = "gold",
                    btnText  = "СДЕЛАТЬ СТАВКУ",
                    btnTab   = 2,
                    duration = 10,
                })
            end
        end

        SendBanner(nil, "НАЧАЛАСЬ ДУЭЛЬ!", duel.p1Name .. " vs " .. duel.p2Name .. " | " .. duel.modeShort, "cyan", 4.5)
        SendSound(nil, "buttons/bell1.wav")
        return true
    end

    local function RefundAllBets(duel, reason)
        for sid, amt in pairs(duel.betsP1) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) then
                GivePoints(b, amt)
                SendChat(b, {
                    { c = "cyan",  t = "[ТОТАЛИЗАТОР] " },
                    { c = "white", t = "Возврат ставки " },
                    { c = "green", t = DuelElite.FormatPoints(amt) .. " поинтов" },
                    { c = "white", t = " (" .. (reason or "отмена") .. ")." },
                })
            end
        end
        for sid, amt in pairs(duel.betsP2) do
            local b = player_GetBySteamID(sid)
            if IsValid(b) then
                GivePoints(b, amt)
                SendChat(b, {
                    { c = "cyan",  t = "[ТОТАЛИЗАТОР] " },
                    { c = "white", t = "Возврат ставки " },
                    { c = "green", t = DuelElite.FormatPoints(amt) .. " поинтов" },
                    { c = "white", t = " (" .. (reason or "отмена") .. ")." },
                })
            end
        end
    end

    local function AbortDuel(duel, reason)
        if not duel or not duel.active then return end
        duel.active = false
        DuelElite.ActiveDuels[duel.id] = nil
        DuelElite.PlayerDuel[duel.p1SID] = nil
        DuelElite.PlayerDuel[duel.p2SID] = nil

        if duel.bet > 0 then
            if IsValid(duel.p1) then GivePoints(duel.p1, duel.bet) end
            if IsValid(duel.p2) then GivePoints(duel.p2, duel.bet) end
        end

        RefundAllBets(duel, reason or "дуэль отменена")
        RestorePlayerSnapshot(duel.p1, duel.snap1, duel.useArena, duel.useWeapon)
        RestorePlayerSnapshot(duel.p2, duel.snap2, duel.useArena, duel.useWeapon)
        ClearDuelHUD(duel)

        SendChat(nil, {
            { c = "red",   t = "[ДУЭЛЬ] " },
            { c = "white", t = "Дуэль " },
            { c = "gold",  t = duel.p1Name .. " vs " .. duel.p2Name },
            { c = "white", t = " отменена (" .. (reason or "администратором") .. "). Все ставки возвращены!" },
        })
    end

    local function EndDuel(duel, winnerNum, reason)
        if not duel or not duel.active then return end
        duel.active = false
        DuelElite.ActiveDuels[duel.id] = nil
        DuelElite.PlayerDuel[duel.p1SID] = nil
        DuelElite.PlayerDuel[duel.p2SID] = nil

        local comm = DuelElite.SafeNum(DuelElite.Config.Commission, 0, 0.5, 0.05)
        local p1Pool, p2Pool, totalBets = CalcBetPools(duel)
        local totalPot = duel.bet * 2
        local scoreStr = duel.p1Score .. ":" .. duel.p2Score

        local st1 = GetOrCreateStats(duel.p1SID, duel.p1Name)
        local st2 = GetOrCreateStats(duel.p2SID, duel.p2Name)
        st1.kills  = st1.kills + duel.p1Score
        st1.deaths = st1.deaths + duel.p1Deaths
        st2.kills  = st2.kills + duel.p2Score
        st2.deaths = st2.deaths + duel.p2Deaths

        local winnerName = "Ничья"
        local eloDelta = 0
        local prize = 0

        if winnerNum == 0 then
            if duel.bet > 0 then
                if IsValid(duel.p1) then GivePoints(duel.p1, duel.bet) end
                if IsValid(duel.p2) then GivePoints(duel.p2, duel.bet) end
            end
            RefundAllBets(duel, "ничья в дуэли")
            st1.draws = st1.draws + 1
            st2.draws = st2.draws + 1
            SaveStats(st1)
            SaveStats(st2)

            SendChat(nil, {
                { c = "cyan",  t = "[ДУЭЛЬ] " },
                { c = "white", t = "Ничья между " },
                { c = "gold",  t = duel.p1Name },
                { c = "white", t = " и " },
                { c = "gold",  t = duel.p2Name },
                { c = "white", t = " (" .. scoreStr .. ")! Ставки возвращены." },
            })
            SendBanner(nil, "НИЧЬЯ В ДУЭЛИ!", duel.p1Name .. " " .. scoreStr .. " " .. duel.p2Name, "gold", 5)
        else
            local isP1Win   = (winnerNum == 1)
            local winPly    = isP1Win and duel.p1 or duel.p2
            local winName   = isP1Win and duel.p1Name or duel.p2Name
            local loseName  = isP1Win and duel.p2Name or duel.p1Name
            local winSt     = isP1Win and st1 or st2
            local loseSt    = isP1Win and st2 or st1
            winnerName      = winName

            local expWin = 1 / (1 + 10 ^ ((loseSt.elo - winSt.elo) / 400))
            eloDelta = math_max(8, math_floor(32 * (1 - expWin) + 0.5))

            prize = math_floor(totalPot * (1 - comm))
            if prize > 0 and IsValid(winPly) then GivePoints(winPly, prize) end

            winSt.wins = winSt.wins + 1
            winSt.streak = winSt.streak + 1
            if winSt.streak > winSt.best_streak then winSt.best_streak = winSt.streak end
            winSt.elo = winSt.elo + eloDelta
            winSt.total_won = winSt.total_won + prize

            loseSt.losses = loseSt.losses + 1
            loseSt.streak = 0
            loseSt.elo = math_max(100, loseSt.elo - eloDelta)
            loseSt.total_lost = loseSt.total_lost + duel.bet

            SaveStats(winSt)
            SaveStats(loseSt)

            local winBets  = isP1Win and duel.betsP1 or duel.betsP2
            local loseBets = isP1Win and duel.betsP2 or duel.betsP1
            local winPool  = isP1Win and p1Pool or p2Pool
            local losePool = isP1Win and p2Pool or p1Pool

            if winPool > 0 and losePool > 0 then
                local distPool = math_floor(losePool * (1 - comm))
                for sid, amt in pairs(winBets) do
                    local share = math_floor((amt / winPool) * distPool)
                    local payout = amt + share
                    local b = player_GetBySteamID(sid)
                    if IsValid(b) then
                        GivePoints(b, payout)
                        SendChat(b, {
                            { c = "green", t = "[ТОТАЛИЗАТОР] " },
                            { c = "white", t = "Твоя ставка сыграла! Выплата: " },
                            { c = "gold",  t = DuelElite.FormatPoints(payout) .. " поинтов" },
                            { c = "white", t = " (прибыль +" .. DuelElite.FormatPoints(share) .. ")." },
                        })
                    end
                    local bst = GetOrCreateStats(sid, IsValid(b) and b:Nick() or nil)
                    if bst then
                        bst.bets_won = bst.bets_won + 1
                        bst.bets_total = bst.bets_total + 1
                        SaveStats(bst)
                    end
                end
                for sid, _ in pairs(loseBets) do
                    local b = player_GetBySteamID(sid)
                    if IsValid(b) then
                        SendChat(b, {
                            { c = "red",   t = "[ТОТАЛИЗАТОР] " },
                            { c = "white", t = "Ставка не сыграла. Победил " },
                            { c = "gold",  t = winName },
                            { c = "white", t = "." },
                        })
                    end
                    local bst = GetOrCreateStats(sid, IsValid(b) and b:Nick() or nil)
                    if bst then
                        bst.bets_total = bst.bets_total + 1
                        SaveStats(bst)
                    end
                end
            elseif totalBets > 0 then
                RefundAllBets(duel, "не было ставок на соперника")
            end

            local streakTxt = winSt.streak >= 2 and (" [СЕРИЯ ПОБЕД: " .. winSt.streak .. "!]") or ""
            SendChat(nil, {
                { c = "green",  t = "[ПОБЕДА В ДУЭЛИ] " },
                { c = "gold",   t = winName },
                { c = "white",  t = " одолел " },
                { c = "red",    t = loseName },
                { c = "white",  t = " со счетом " },
                { c = "cyan",   t = scoreStr },
                { c = "white",  t = " (" .. (reason or "победа") .. ")! Выигрыш: " },
                { c = "green",  t = DuelElite.FormatPoints(prize) .. " поинтов" },
                { c = "purple", t = " (+" .. eloDelta .. " ELO)" .. streakTxt },
            })
            SendBanner(nil, "ПОБЕДИТЕЛЬ: " .. winName .. "!", scoreStr .. " | +" .. DuelElite.FormatPoints(prize) .. " поинтов | +" .. eloDelta .. " ELO", "green", 5.5)
            SendSound(nil, "garrysmod/save_load1.wav")
        end

        AddHistoryRow(duel.p1Name, duel.p2Name, winnerName, scoreStr, duel.modeShort, totalPot, totalBets)
        RebuildGlobalCache()

        -- Сохраняем данные для реванша и шлем бойцам интерактивное окно итогов с кнопкой РЕВАНШ!
        local rematchSec = DuelElite.SafeNum(DuelElite.Config.RematchTimeout, 10, 120, 30)
        local rematchExpire = CurTime() + rematchSec
        DuelElite.RematchMemory[duel.p1SID] = {
            targetSID = duel.p2SID, targetName = duel.p2Name, bet = duel.bet,
            duration = duel.durationMin, kills = duel.maxKills, modeId = duel.modeId, expire = rematchExpire,
        }
        DuelElite.RematchMemory[duel.p2SID] = {
            targetSID = duel.p1SID, targetName = duel.p1Name, bet = duel.bet,
            duration = duel.durationMin, kills = duel.maxKills, modeId = duel.modeId, expire = rematchExpire,
        }

        if IsValid(duel.p1) then
            SendCompressed("DuelElite_Result", {
                outcome    = (winnerNum == 0 and "draw") or (winnerNum == 1 and "win" or "lose"),
                winnerName = winnerName,
                oppName    = duel.p2Name,
                score      = scoreStr,
                prize      = (winnerNum == 1) and prize or 0,
                eloDelta   = (winnerNum == 0) and 0 or ((winnerNum == 1) and eloDelta or -eloDelta),
                newElo     = st1.elo,
                canRematch = IsValid(duel.p2),
                rematchSec = rematchSec,
            }, duel.p1)
        end
        if IsValid(duel.p2) then
            SendCompressed("DuelElite_Result", {
                outcome    = (winnerNum == 0 and "draw") or (winnerNum == 2 and "win" or "lose"),
                winnerName = winnerName,
                oppName    = duel.p1Name,
                score      = scoreStr,
                prize      = (winnerNum == 2) and prize or 0,
                eloDelta   = (winnerNum == 0) and 0 or ((winnerNum == 2) and eloDelta or -eloDelta),
                newElo     = st2.elo,
                canRematch = IsValid(duel.p1),
                rematchSec = rematchSec,
            }, duel.p2)
        end

        RestorePlayerSnapshot(duel.p1, duel.snap1, duel.useArena, duel.useWeapon)
        RestorePlayerSnapshot(duel.p2, duel.snap2, duel.useArena, duel.useWeapon)
        ClearDuelHUD(duel)
    end

    -- ------------------------------------------------------------------------
    -- 2.7. Хуки боя, изоляции урона, спавна, выхода и таймера
    -- ------------------------------------------------------------------------
    hook.Add("PlayerShouldTakeDamage", "DuelElite_DamageIsolation", function(victim, attacker)
        if not DuelElite.Config.NoDamageOutsideDuel then return end
        if not IsValid(victim) or not victim:IsPlayer() then return end

        local vDuel = GetDuelForPlayer(victim)
        local aIsPly = IsValid(attacker) and attacker:IsPlayer()
        local aDuel = aIsPly and GetDuelForPlayer(attacker) or nil

        if vDuel or aDuel then
            if vDuel and aDuel and vDuel.id == aDuel.id then
                if victim == attacker then return true end
                if CurTime() < (vDuel.countdownTo or 0) then return false end
                return true
            end
            return false
        end
    end)

    hook.Add("PlayerDeath", "DuelElite_KillTracker", function(victim, inflictor, attacker)
        if not IsValid(victim) or not victim:IsPlayer() then return end
        local duel = GetDuelForPlayer(victim)
        if not duel or not duel.active then return end
        if CurTime() < (duel.countdownTo or 0) then return end

        local isP1Victim = (victim:SteamID() == duel.p1SID)
        -- Сбрасываем последнюю боевую точку, чтобы после респавна игрока не телепортировало обратно на место смерти!
        local vIdx = isP1Victim and 1 or 2
        duel["lastCombatPos" .. vIdx] = nil
        duel["safeWarn" .. vIdx] = 0
        duel["respawnGrace" .. vIdx] = CurTime() + 4.5
        local killerIsOpponent = IsValid(attacker) and attacker:IsPlayer() and (
            (isP1Victim and attacker:SteamID() == duel.p2SID) or
            (not isP1Victim and attacker:SteamID() == duel.p1SID)
        )
        local isSuicide = (attacker == victim) or (not IsValid(attacker)) or (not attacker:IsPlayer())
        if not killerIsOpponent and not isSuicide then return end

        local scorerName, scorerScore, scorerStreak, oppScore
        if isP1Victim then
            duel.p2Score  = duel.p2Score + 1
            duel.p1Deaths = duel.p1Deaths + 1
            duel.p2Streak = duel.p2Streak + 1
            duel.p1Streak = 0
            scorerName    = duel.p2Name
            scorerScore   = duel.p2Score
            scorerStreak  = duel.p2Streak
            oppScore      = duel.p1Score
        else
            duel.p1Score  = duel.p1Score + 1
            duel.p2Deaths = duel.p2Deaths + 1
            duel.p1Streak = duel.p1Streak + 1
            duel.p2Streak = 0
            scorerName    = duel.p1Name
            scorerScore   = duel.p1Score
            scorerStreak  = duel.p1Streak
            oppScore      = duel.p2Score
        end

        BroadcastDuelHUD(duel)

        if duel.p1Score >= duel.maxKills then
            EndDuel(duel, 1, "достигнут лимит убийств")
            return
        elseif duel.p2Score >= duel.maxKills then
            EndDuel(duel, 2, "достигнут лимит убийств")
            return
        end

        local targets = {}
        if IsValid(duel.p1) then targets[#targets + 1] = duel.p1 end
        if IsValid(duel.p2) then targets[#targets + 1] = duel.p2 end

        if not duel.firstBlood then
            duel.firstBlood = true
            SendBanner(targets, "ПЕРВАЯ КРОВЬ!", scorerName .. " открывает счет (" .. duel.p1Score .. ":" .. duel.p2Score .. ")", "crimson", 3.5)
            SendSound(targets, "npc/roller/mine/rmine_blip3.wav")
            if DuelElite.Config.GlobalChatAlerts then
                SendChat(nil, {
                    { c = "red",   t = "[ПЕРВАЯ КРОВЬ] " },
                    { c = "gold",  t = scorerName },
                    { c = "white", t = " проливает первую кровь (" .. duel.p1Name .. " " .. duel.p1Score .. ":" .. duel.p2Score .. " " .. duel.p2Name .. ")!" },
                })
            end
        end

        local streakMin = math_floor(DuelElite.SafeNum(DuelElite.Config.KillStreakAnnounce, 2, 20, 3))
        if scorerStreak >= streakMin and (scorerStreak == streakMin or scorerStreak == 5 or scorerStreak == 7 or scorerStreak == 10) then
            local streakLabel = "СЕРИЯ УБИЙСТВ x" .. scorerStreak .. "!"
            if scorerStreak >= 10 then streakLabel = "БОГ АРЕНЫ x" .. scorerStreak .. "!"
            elseif scorerStreak >= 5 then streakLabel = "ДОМИНАЦИЯ x" .. scorerStreak .. "!" end
            SendBanner(nil, streakLabel, scorerName .. " крушит соперника (" .. duel.p1Score .. ":" .. duel.p2Score .. ")", "purple", 4)
            SendSound(targets, "ambient/levels/labs/electric_explosion1.wav")
        end

        if not duel.matchPoint and duel.maxKills >= 3 and (scorerScore == duel.maxKills - 1) then
            duel.matchPoint = true
            SendBanner(targets, "РЕШАЮЩИЙ РАУНД!", scorerName .. " в шаге от победы (" .. duel.p1Score .. ":" .. duel.p2Score .. ")", "gold", 4)
            SendSound(targets, "buttons/blip2.wav")
        elseif scorerScore == oppScore and scorerScore >= 3 then
            SendChat(targets, {
                { c = "purple", t = "[НАКАЛ] " },
                { c = "white",  t = "Счет равный " .. duel.p1Score .. ":" .. duel.p2Score .. "! Настоящая битва!" },
            })
        end
    end)

    hook.Add("PlayerSpawn", "DuelElite_ArenaRespawn", function(ply)
        if not IsValid(ply) then return end
        local duel = GetDuelForPlayer(ply)
        if not duel or not duel.active then return end
        local sid = ply:SteamID()
        local slot = (sid == duel.p1SID) and 1 or 2
        duel["lastCombatPos" .. slot] = nil
        duel["safeWarn" .. slot] = 0
        duel["respawnGrace" .. slot] = CurTime() + 4.5
        timer.Simple(0.1, function()
            if not IsValid(ply) or not ply:Alive() then return end
            local d = DuelElite.ActiveDuels[duel.id]
            if not d or not d.active then return end
            if d.useArena then TeleportToArenaSlot(ply, slot) end
            if d.useWeapon then
                ApplyModeLoadout(ply, d.modeId)
            else
                ply:SetHealth(100)
                ply:SetArmor(100)
            end
        end)
    end)

    hook.Add("PlayerDisconnected", "DuelElite_DisconnectGuard", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        DuelElite.PendingInvites[sid] = nil
        DuelElite.RateLimits[sid] = nil

        local duel = GetDuelForPlayer(ply)
        if not duel or not duel.active then return end

        local isP1 = (sid == duel.p1SID)
        local other = isP1 and duel.p2 or duel.p1
        if not IsValid(other) or CurTime() < (duel.countdownTo or 0) then
            AbortDuel(duel, "игрок покинул сервер до старта")
        else
            EndDuel(duel, isP1 and 2 or 1, "соперник вышел с сервера")
        end
    end)

    -- Универсальная проверка: прячется ли дуэлянт в Зелёной / Сейф-зоне, BuildMode, GodMode или Noclip
    local function IsPlayerHidingInSafeZone(ply, opp)
        if not IsValid(ply) or not ply:Alive() then return false, nil end
        if ply:GetMoveType() == MOVETYPE_NOCLIP then
            return true, "Noclip запрещён в дуэли"
        end
        if ply:HasGodMode() then
            return true, "Режим бессмертия (GodMode)"
        end
        if ply:GetNWBool("InSafeZone") or ply:GetNWBool("SafeZone") or ply:GetNWBool("IsInSafeZone")
            or ply:GetNWBool("SH_SZ.Safe") or ply:GetNWBool("BuildMode") or ply:GetNWBool("buildmode") then
            return true, "Зелёная / Сейф-зона"
        end

        local pPos = ply:GetPos()
        -- Проверка всех зон IronZones (NoPvP, Изоляция урона, Барьер, Закрытые зоны)
        if _G.IronZones and istable(_G.IronZones.Zones) then
            for _, z in pairs(_G.IronZones.Zones) do
                if z and z.min and z.max and pPos:WithinAABox(z.min, z.max) then
                    local fl = z.flags or {}
                    if fl.NoPvP then
                        return true, "Зелёная зона (" .. tostring(z.name or "NoPvP") .. ")"
                    end
                    if fl.IsolateDamage and IsValid(opp) and not opp:GetPos():WithinAABox(z.min, z.max) then
                        return true, "Изолированная зона (" .. tostring(z.name or "Приват") .. ")"
                    end
                    if fl.CollisionWall and IsValid(opp) and not opp:GetPos():WithinAABox(z.min, z.max) then
                        return true, "Закрытая зона (" .. tostring(z.name or "Барьер") .. ")"
                    end
                end
            end
        end

        -- Проверка старых CustomZones (если установлены)
        if _G.CustomZones and istable(_G.CustomZones.List) then
            for _, cz in pairs(_G.CustomZones.List) do
                if cz and cz.min and cz.max and pPos:WithinAABox(cz.min, cz.max) and not cz.allowDamage then
                    return true, "Зелёная зона (" .. tostring(cz.name or "Сейф") .. ")"
                end
            end
        end

        return false, nil
    end

    timer.Create("DuelElite_MainTick", 0.5, 0, function()
        local now = CurTime()
        for id, duel in pairs(DuelElite.ActiveDuels) do
            if duel.active then
                -- Проверка выхода одного из дуэлянтов
                if not IsValid(duel.p1) then
                    EndDuel(duel, 2, "соперник покинул сервер")
                elseif not IsValid(duel.p2) then
                    EndDuel(duel, 1, "соперник покинул сервер")
                elseif now >= duel.endTime then
                    if duel.p1Score > duel.p2Score then EndDuel(duel, 1, "время вышло")
                    elseif duel.p2Score > duel.p1Score then EndDuel(duel, 2, "время вышло")
                    else EndDuel(duel, 0, "время вышло") end
                else
                    -- АНТИ-АБУЗ ЗЕЛЁНОЙ ЗОНЫ / СЕЙФ-ЗОНЫ (10 сек -> ТЕХНИЧЕСКОЕ ПОРАЖЕНИЕ!)
                    local duelEnded = false
                    for idx = 1, 2 do
                        local ply = (idx == 1) and duel.p1 or duel.p2
                        local opp = (idx == 1) and duel.p2 or duel.p1
                        local otherIdx = (idx == 1) and 2 or 1
                        local wKey = "safeWarn" .. idx
                        local pKey = "lastCombatPos" .. idx
                        local nKey = "nextSafeNotify" .. idx

                        if IsValid(ply) and ply:Alive() then
                            if now < (duel["respawnGrace" .. idx] or 0) then
                                duel[wKey] = 0
                                continue
                            end
                            local hiding, reasonTxt = IsPlayerHidingInSafeZone(ply, opp)
                            if hiding then
                                -- Сразу снимаем Noclip, если попытался улететь
                                if ply:GetMoveType() == MOVETYPE_NOCLIP then
                                    ply:SetMoveType(MOVETYPE_WALK)
                                end
                                duel[wKey] = (duel[wKey] or 0) + 0.5
                                local leftSec = math.max(0, math.ceil(10 - duel[wKey]))

                                -- Мягко возвращаем на последнюю боевую точку при первой попытке зайти в сейф-зону
                                if duel[wKey] <= 1.0 and duel[pKey] and ply:GetPos():DistToSqr(duel[pKey]) > 2500 then
                                    ply:SetPos(duel[pKey] + Vector(0, 0, 10))
                                end

                                if (duel[nKey] or 0) <= now then
                                    duel[nKey] = now + 2.0
                                    SendBanner(ply, "ВЫЙДИ ИЗ ЗЕЛЁНОЙ ЗОНЫ!", "Нарушение (" .. tostring(reasonTxt) .. ") - " .. leftSec .. " сек до ТЕХ. ПОРАЖЕНИЯ!", "crimson", 2.2)
                                    SendChat(ply, {
                                        { c = "red",   t = "[ДУЭЛЬ АНТИ-АБУЗ] " },
                                        { c = "white", t = "Покинь " .. tostring(reasonTxt) .. "! Осталось " },
                                        { c = "gold",  t = tostring(leftSec) .. " сек." },
                                        { c = "white", t = " до технического поражения!" },
                                    })
                                end

                                if duel[wKey] >= 10 then
                                    SendChat(nil, {
                                        { c = "red",   t = "[ДУЭЛЬ АНТИ-АБУЗ] " },
                                        { c = "gold",  t = ply:Nick() },
                                        { c = "white", t = " прятался в Зелёной зоне и получил " },
                                        { c = "red",   t = "ТЕХНИЧЕСКОЕ ПОРАЖЕНИЕ!" },
                                    })
                                    EndDuel(duel, otherIdx, "прятался в Зелёной зоне (Тех. поражение)")
                                    duelEnded = true
                                    break
                                end
                            else
                                -- Сохраняем честную боевую позицию и медленно снижаем счётчик (защита от вбегал/выбегал!)
                                if ply:IsOnGround() then
                                    duel[pKey] = ply:GetPos()
                                end
                                if (duel[wKey] or 0) > 0 then
                                    duel[wKey] = math.max(0, duel[wKey] - 0.25)
                                end
                            end
                        end
                    end

                    -- АНТИ-КАЙТ / БЕГСТВО ПО КАРТЕ (для свободных дуэлей вне арены)
                    if not duelEnded and not duel.useArena and IsValid(duel.p1) and IsValid(duel.p2) and duel.p1:Alive() and duel.p2:Alive() then
                        local distSqr = duel.p1:GetPos():DistToSqr(duel.p2:GetPos())
                        if distSqr > 16000000 then -- > 4000 юнитов друг от друга
                            duel.farTimer = (duel.farTimer or 0) + 0.5
                            if duel.farTimer == 15 then
                                SendBanner({ duel.p1, duel.p2 }, "СБЛИЗЬТЕСЬ ДЛЯ БОЯ!", "Вы слишком далеко друг от друга - через 10 сек авто-сближение!", "gold", 3.5)
                            elseif duel.farTimer >= 25 then
                                duel.farTimer = 0
                                -- Телепортируем лидера (или p1) на безопасную дистанцию 350 юнитов к сопернику
                                local runner = (duel.p1Score >= duel.p2Score) and duel.p1 or duel.p2
                                local target = (runner == duel.p1) and duel.p2 or duel.p1
                                local fwd = target:GetForward()
                                fwd.z = 0
                                if fwd:LengthSqr() < 0.01 then fwd = Vector(1, 0, 0) else fwd:Normalize() end
                                local tpPos = target:GetPos() + fwd * 280 + Vector(0, 0, 16)
                                local tr = util.TraceHull({ start = target:GetPos() + Vector(0,0,24), endpos = tpPos, mins = Vector(-16,-16,0), maxs = Vector(16,16,72), filter = { target, runner } })
                                runner:SetPos(tr.Hit and (tr.HitPos - fwd * 24) or tpPos)
                                SendBanner({ duel.p1, duel.p2 }, "АВТО-СБЛИЖЕНИЕ!", "Прятаться на другом конце карты запрещено - в бой!", "crimson", 3.0)
                            end
                        else
                            duel.farTimer = 0
                        end
                    end
                end
            else
                DuelElite.ActiveDuels[id] = nil
            end
        end

        for sid, inv in pairs(DuelElite.PendingInvites) do
            if now >= inv.expire then
                if IsValid(inv.from) then
                    SendChat(inv.from, {
                        { c = "red",   t = "[ДУЭЛЬ] " },
                        { c = "white", t = "Приглашение для " .. (inv.toName or "игрока") .. " истекло." },
                    })
                end
                DuelElite.PendingInvites[sid] = nil
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.8. Сборка состояния меню (0 SQL-запросов, все из RAM-кэша!)
    -- ------------------------------------------------------------------------
    local function BuildFullState(ply, openTab)
        if DuelElite.Cache.dirty then RebuildGlobalCache() end

        local players = {}
        local allPlys = player_GetAll()
        for i = 1, #allPlys do
            local p = allPlys[i]
            if IsValid(p) then
                local st = GetOrCreateStats(p:SteamID(), p:Nick())
                players[#players + 1] = {
                    steamid = p:SteamID(),
                    nick    = p:Nick(),
                    inDuel  = (GetDuelForPlayer(p) ~= nil),
                    elo     = st and st.elo or 1000,
                    wins    = st and st.wins or 0,
                    losses  = st and st.losses or 0,
                    streak  = st and st.streak or 0,
                }
            end
        end

        local activeList = {}
        for _, d in pairs(DuelElite.ActiveDuels) do
            if d.active then
                local p1Pool, p2Pool, tot, c1, c2, m1, m2 = CalcBetPools(d)
                activeList[#activeList + 1] = {
                    id        = d.id,
                    p1Name    = d.p1Name,
                    p2Name    = d.p2Name,
                    p1SID     = d.p1SID,
                    p2SID     = d.p2SID,
                    p1Score   = d.p1Score,
                    p2Score   = d.p2Score,
                    maxKills  = d.maxKills,
                    bet       = d.bet,
                    modeName  = d.modeShort,
                    timeLeft  = math_max(0, math_floor(d.endTime - CurTime())),
                    pool1     = p1Pool,
                    pool2     = p2Pool,
                    totalBets = tot,
                    c1        = c1,
                    c2        = c2,
                    mult1     = m1,
                    mult2     = m2,
                }
            end
        end

        local mySID = ply:SteamID()
        local myStats = GetOrCreateStats(mySID, ply:Nick())
        local rem = DuelElite.RematchMemory[mySID]
        local rematchReady = (rem ~= nil and CurTime() < rem.expire and IsValid(player_GetBySteamID(rem.targetSID)))

        return {
            openTab      = openTab or 1,
            isDedushka   = DuelElite.IsDedushka(ply),
            myPoints     = GetPoints(ply),
            mySID        = mySID,
            myInDuel     = (GetDuelForPlayer(ply) ~= nil),
            rematchReady = rematchReady,
            rematchName  = rematchReady and rem.targetName or nil,
            myStats      = myStats,
            config       = DuelElite.Config,
            arena        = {
                map   = game.GetMap(),
                hasP1 = DuelElite.ArenaSpawns ~= nil and DuelElite.ArenaSpawns.p1_pos ~= nil,
                hasP2 = DuelElite.ArenaSpawns ~= nil and DuelElite.ArenaSpawns.p2_pos ~= nil,
                ready = IsArenaReady(),
            },
            players      = players,
            activeDuels  = activeList,
            globalStats  = DuelElite.Cache.globalStats,
            leaderboard  = DuelElite.Cache.leaderboard,
            history      = DuelElite.Cache.history,
        }
    end

    local function OpenMenuForPlayer(ply, tabIdx)
        if not IsValid(ply) then return end
        SendCompressed("DuelElite_State", BuildFullState(ply, tabIdx or 1), ply)
    end

    -- ------------------------------------------------------------------------
    -- 2.9. Отправка приглашения на дуэль
    -- ------------------------------------------------------------------------
    local function SendDuelInvite(fromPly, targetSID, bet, durMin, kills, modeId)
        if not DuelElite.Config.Enabled and not DuelElite.IsDedushka(fromPly) then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Система дуэлей временно отключена Дедушкой." } })
            return
        end
        if GetDuelForPlayer(fromPly) then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Ты уже участвуешь в дуэли!" } })
            return
        end

        local now = CurTime()
        local lastInv = DuelElite.InviteCooldowns[fromPly:SteamID()] or 0
        if now - lastInv < DuelElite.Config.InviteCooldown then
            local wait = math_ceil(DuelElite.Config.InviteCooldown - (now - lastInv))
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Подожди " .. wait .. " сек. перед новым вызовом." } })
            return
        end

        local target = player_GetBySteamID(targetSID)
        if not IsValid(target) or target == fromPly then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Игрок не найден на сервере." } })
            return
        end
        if GetDuelForPlayer(target) then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = target:Nick() .. " уже сражается в дуэли." } })
            return
        end
        if DuelElite.PendingInvites[targetSID] then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = target:Nick() .. " уже получил вызов. Подожди немного." } })
            return
        end

        bet    = math_floor(DuelElite.SafeNum(bet, DuelElite.Config.MinBet, DuelElite.Config.MaxBet, DuelElite.Config.MinBet))
        durMin = math_floor(DuelElite.SafeNum(durMin, DuelElite.Config.MinTime, DuelElite.Config.MaxTime, 5))
        kills  = math_floor(DuelElite.SafeNum(kills, DuelElite.Config.MinKills, DuelElite.Config.MaxKills, 5))
        if not DuelElite.WeaponModeById[modeId] then modeId = "sandbox" end
        if not DuelElite.Config.AllowWeaponModes then modeId = "sandbox" end
        local mode = DuelElite.WeaponModeById[modeId]

        if not HasPoints(fromPly, bet) then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "У тебя недостаточно поинтов для ставки " .. DuelElite.FormatPoints(bet) .. "." } })
            return
        end
        if not HasPoints(target, bet) then
            SendChat(fromPly, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "У " .. target:Nick() .. " недостаточно поинтов для такой ставки." } })
            return
        end

        DuelElite.InviteCooldowns[fromPly:SteamID()] = now
        local life = DuelElite.SafeNum(DuelElite.Config.InviteLifetime, 15, 180, 60)
        DuelElite.PendingInvites[targetSID] = {
            from     = fromPly,
            fromSID  = fromPly:SteamID(),
            fromName = fromPly:Nick(),
            toName   = target:Nick(),
            bet      = bet,
            duration = durMin,
            kills    = kills,
            modeId   = mode.id,
            modeName = mode.name,
            expire   = now + life,
        }

        SendChat(fromPly, {
            { c = "cyan",  t = "[ДУЭЛЬ] " },
            { c = "white", t = "Вызов отправлен игроку " },
            { c = "gold",  t = target:Nick() },
            { c = "white", t = " (" .. mode.short .. ", ставка " .. DuelElite.FormatPoints(bet) .. ", до " .. kills .. " уб.)." },
        })

        SendCompressed("DuelElite_Invite", {
            fromName  = fromPly:Nick(),
            fromSID   = fromPly:SteamID(),
            bet       = bet,
            duration  = durMin,
            kills     = kills,
            modeName  = mode.name,
            modeShort = mode.short,
            useArena  = IsArenaReady(),
            lifetime  = life,
        }, target)
        SendSound(target, "buttons/button15.wav")
    end

    -- ------------------------------------------------------------------------
    -- 2.10. Единый защищенный обработчик действий (Zero-Trust)
    -- ------------------------------------------------------------------------
    net.Receive("DuelElite_Action", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not CheckRateLimit(ply, 0.25) then return end

        local data = ReadCompressed()
        if not istable(data) or not isstring(data.act) then return end
        local act = data.act

        if act == "refresh" or act == "open" then
            OpenMenuForPlayer(ply, DuelElite.SafeNum(data.tab, 1, 5, 1))
            return
        end

        if act == "invite" then
            SendDuelInvite(ply, tostring(data.targetSID or ""), data.bet, data.duration, data.kills, tostring(data.modeId or "sandbox"))
            return
        end

        if act == "rematch" then
            local mem = DuelElite.RematchMemory[ply:SteamID()]
            if not mem or CurTime() > mem.expire then
                SendChat(ply, { { c = "red", t = "[РЕВАНШ] " }, { c = "white", t = "Время на быстрый реванш истекло." } })
                return
            end
            SendDuelInvite(ply, mem.targetSID, mem.bet, mem.duration, mem.kills, mem.modeId)
            return
        end

        if act == "respond_invite" then
            local sid = ply:SteamID()
            local inv = DuelElite.PendingInvites[sid]
            if not inv then
                SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Приглашение уже недействительно." } })
                return
            end
            DuelElite.PendingInvites[sid] = nil
            if data.accept == true then
                local ok, err = StartDuel(inv.from, ply, inv.bet, inv.duration, inv.kills, inv.modeId)
                if not ok then
                    SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = err or "Не удалось начать дуэль." } })
                    if IsValid(inv.from) then
                        SendChat(inv.from, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = err or "Не удалось начать дуэль." } })
                    end
                end
            else
                if IsValid(inv.from) then
                    SendChat(inv.from, {
                        { c = "red",   t = "[ДУЭЛЬ] " },
                        { c = "gold",  t = ply:Nick() },
                        { c = "white", t = " отклонил твой вызов на дуэль." },
                    })
                end
                SendChat(ply, { { c = "cyan", t = "[ДУЭЛЬ] " }, { c = "white", t = "Ты отклонил вызов на дуэль." } })
            end
            return
        end

        if act == "place_bet" then
            if not DuelElite.Config.AllowBetting then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Ставки зрителей временно отключены." } })
                return
            end
            local duelId = math_floor(DuelElite.SafeNum(data.duelId, 1, 999999, 0))
            local duel = DuelElite.ActiveDuels[duelId]
            if not duel or not duel.active then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Эта дуэль уже завершена." } })
                return
            end
            local sid = ply:SteamID()
            if sid == duel.p1SID or sid == duel.p2SID then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Нельзя ставить на собственную дуэль!" } })
                return
            end

            local side = (data.side == 2) and 2 or 1
            if side == 1 and duel.betsP2[sid] then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Ты уже поставил на " .. duel.p2Name .. "." } })
                return
            elseif side == 2 and duel.betsP1[sid] then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Ты уже поставил на " .. duel.p1Name .. "." } })
                return
            end

            local amt = math_floor(DuelElite.SafeNum(data.amount, DuelElite.Config.MinBet, DuelElite.Config.MaxBet, 0))
            if amt < DuelElite.Config.MinBet or amt <= 0 then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "Минимальная ставка: " .. DuelElite.FormatPoints(DuelElite.Config.MinBet) .. "." } })
                return
            end
            if not HasPoints(ply, amt) then
                SendChat(ply, { { c = "red", t = "[ТОТАЛИЗАТОР] " }, { c = "white", t = "У тебя недостаточно поинтов." } })
                return
            end

            TakePoints(ply, amt)
            local targetName = (side == 1) and duel.p1Name or duel.p2Name
            if side == 1 then
                duel.betsP1[sid] = (duel.betsP1[sid] or 0) + amt
            else
                duel.betsP2[sid] = (duel.betsP2[sid] or 0) + amt
            end

            SendSound(ply, "buttons/button9.wav")
            SendChat(ply, {
                { c = "green", t = "[ТОТАЛИЗАТОР] " },
                { c = "white", t = "Ставка принята: " },
                { c = "gold",  t = DuelElite.FormatPoints(amt) .. " поинтов" },
                { c = "white", t = " на победу " },
                { c = "cyan",  t = targetName },
                { c = "white", t = "!" },
            })

            if DuelElite.Config.GlobalChatAlerts and amt >= DuelElite.Config.BigBetThreshold then
                SendChat(nil, {
                    { c = "gold",   t = "[КРУПНАЯ СТАВКА] " },
                    { c = "white",  t = ply:Nick() .. " зарядил " },
                    { c = "green",  t = DuelElite.FormatPoints(amt) .. " поинтов" },
                    { c = "white",  t = " на победу " },
                    { c = "cyan",   t = targetName },
                    { c = "white",  t = "!" },
                })
            end

            BroadcastDuelHUD(duel)
            OpenMenuForPlayer(ply, 2)
            return
        end

        if act == "surrender" then
            local duel = GetDuelForPlayer(ply)
            if not duel or not duel.active then
                SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Ты сейчас не в дуэли." } })
                return
            end
            local isP1 = (ply:SteamID() == duel.p1SID)
            EndDuel(duel, isP1 and 2 or 1, ply:Nick() .. " сдался")
            return
        end

        -- --------------------------------------------------------------------
        -- АДМИН-ДЕЙСТВИЯ ПАНЕЛИ ДЕДУШКИ (СТРОГО superadmin / OwnerSteamIDs)
        -- --------------------------------------------------------------------
        if string.sub(act, 1, 6) == "admin_" then
            if not DuelElite.IsDedushka(ply) then
                SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Доступ разрешен только Дедушке (SuperAdmin)!" } })
                return
            end

            if act == "admin_save_config" and istable(data.cfg) then
                local c = data.cfg
                if c.Enabled ~= nil then DuelElite.Config.Enabled = tobool(c.Enabled) end
                if c.AllowBetting ~= nil then DuelElite.Config.AllowBetting = tobool(c.AllowBetting) end
                if c.AllowWeaponModes ~= nil then DuelElite.Config.AllowWeaponModes = tobool(c.AllowWeaponModes) end
                if c.AllowArenaTeleport ~= nil then DuelElite.Config.AllowArenaTeleport = tobool(c.AllowArenaTeleport) end
                if c.ShowHUDBanners ~= nil then DuelElite.Config.ShowHUDBanners = tobool(c.ShowHUDBanners) end
                if c.GlobalChatAlerts ~= nil then DuelElite.Config.GlobalChatAlerts = tobool(c.GlobalChatAlerts) end
                if c.NoDamageOutsideDuel ~= nil then DuelElite.Config.NoDamageOutsideDuel = tobool(c.NoDamageOutsideDuel) end

                if c.Commission ~= nil then
                    DuelElite.Config.Commission = math.Round(DuelElite.SafeNum(c.Commission, 0, 50, 5) / 100, 3)
                end
                if c.MinBet ~= nil then DuelElite.Config.MinBet = math_floor(DuelElite.SafeNum(c.MinBet, 0, 10000000, 1)) end
                if c.MaxBet ~= nil then DuelElite.Config.MaxBet = math_floor(DuelElite.SafeNum(c.MaxBet, DuelElite.Config.MinBet, 100000000, 1000000)) end
                if c.MinTime ~= nil then DuelElite.Config.MinTime = math_floor(DuelElite.SafeNum(c.MinTime, 1, 60, 2)) end
                if c.MaxTime ~= nil then DuelElite.Config.MaxTime = math_floor(DuelElite.SafeNum(c.MaxTime, DuelElite.Config.MinTime, 120, 60)) end
                if c.MinKills ~= nil then DuelElite.Config.MinKills = math_floor(DuelElite.SafeNum(c.MinKills, 1, 50, 1)) end
                if c.MaxKills ~= nil then DuelElite.Config.MaxKills = math_floor(DuelElite.SafeNum(c.MaxKills, DuelElite.Config.MinKills, 100, 50)) end
                if c.InviteCooldown ~= nil then DuelElite.Config.InviteCooldown = math_floor(DuelElite.SafeNum(c.InviteCooldown, 1, 120, 5)) end
                if c.InviteLifetime ~= nil then DuelElite.Config.InviteLifetime = math_floor(DuelElite.SafeNum(c.InviteLifetime, 10, 300, 60)) end
                if c.CountdownSeconds ~= nil then DuelElite.Config.CountdownSeconds = math_floor(DuelElite.SafeNum(c.CountdownSeconds, 0, 10, 3)) end
                if c.BigBetThreshold ~= nil then DuelElite.Config.BigBetThreshold = math_floor(DuelElite.SafeNum(c.BigBetThreshold, 100, 10000000, 5000)) end

                SaveConfigToDB()
                SendChat(ply, { { c = "green", t = "[ПАНЕЛЬ ДЕДУШКИ] " }, { c = "white", t = "Все настройки дуэлей сохранены в SQLite!" } })
                SendSound(ply, "buttons/button14.wav")
                OpenMenuForPlayer(ply, 5)
                return
            end

            if act == "admin_set_spawn1" then
                DuelElite.ArenaSpawns = DuelElite.ArenaSpawns or {}
                DuelElite.ArenaSpawns.p1_pos = ply:GetPos()
                DuelElite.ArenaSpawns.p1_ang = ply:EyeAngles()
                SaveArenaForMap()
                SendChat(ply, { { c = "green", t = "[АРЕНА] " }, { c = "white", t = "Точка спавна Бойца #1 установлена для карты " .. game.GetMap() .. "!" } })
                SendSound(ply, "buttons/button9.wav")
                OpenMenuForPlayer(ply, 5)
                return
            end

            if act == "admin_set_spawn2" then
                DuelElite.ArenaSpawns = DuelElite.ArenaSpawns or {}
                DuelElite.ArenaSpawns.p2_pos = ply:GetPos()
                DuelElite.ArenaSpawns.p2_ang = ply:EyeAngles()
                SaveArenaForMap()
                SendChat(ply, { { c = "green", t = "[АРЕНА] " }, { c = "white", t = "Точка спавна Бойца #2 установлена для карты " .. game.GetMap() .. "!" } })
                SendSound(ply, "buttons/button9.wav")
                OpenMenuForPlayer(ply, 5)
                return
            end

            if act == "admin_clear_arena" then
                DuelElite.ArenaSpawns = nil
                SaveArenaForMap()
                SendChat(ply, { { c = "gold", t = "[АРЕНА] " }, { c = "white", t = "Точки арены очищены. Дуэли будут проходить на месте." } })
                OpenMenuForPlayer(ply, 5)
                return
            end

            if act == "admin_tp_arena" then
                if DuelElite.ArenaSpawns and DuelElite.ArenaSpawns.p1_pos then
                    ply:SetPos(DuelElite.ArenaSpawns.p1_pos + Vector(0, 0, 12))
                    SendChat(ply, { { c = "cyan", t = "[АРЕНА] " }, { c = "white", t = "Ты телепортирован на Арену." } })
                else
                    SendChat(ply, { { c = "red", t = "[АРЕНА] " }, { c = "white", t = "Точка спавна арены еще не задана." } })
                end
                return
            end

            if act == "admin_abort_duel" then
                local id = math_floor(DuelElite.SafeNum(data.duelId, 1, 999999, 0))
                local d = DuelElite.ActiveDuels[id]
                if d then
                    AbortDuel(d, "отменено Дедушкой")
                    OpenMenuForPlayer(ply, 5)
                end
                return
            end

            if act == "admin_force_win" then
                local id = math_floor(DuelElite.SafeNum(data.duelId, 1, 999999, 0))
                local d = DuelElite.ActiveDuels[id]
                if d then
                    EndDuel(d, (data.winner == 2) and 2 or 1, "решение Дедушки")
                    OpenMenuForPlayer(ply, 5)
                end
                return
            end

            if act == "admin_reset_player" then
                local targetSID = tostring(data.steamid or "")
                if targetSID ~= "" then
                    sql_Query("DELETE FROM duel_elite_stats WHERE steamid = " .. sql_SQLStr(targetSID))
                    DuelElite.Cache.stats[targetSID] = nil
                    RebuildGlobalCache()
                    SendChat(ply, { { c = "gold", t = "[ПАНЕЛЬ ДЕДУШКИ] " }, { c = "white", t = "Статистика игрока " .. targetSID .. " полностью сброшена." } })
                    OpenMenuForPlayer(ply, 5)
                end
                return
            end

            if act == "admin_clear_history" then
                sql_Query("DELETE FROM duel_elite_history")
                RebuildGlobalCache()
                SendChat(ply, { { c = "gold", t = "[ПАНЕЛЬ ДЕДУШКИ] " }, { c = "white", t = "История дуэлей очищена." } })
                OpenMenuForPlayer(ply, 5)
                return
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.11. Чат-команды (дублируют кнопочное управление для удобства)
    -- ------------------------------------------------------------------------
    hook.Add("PlayerSay", "DuelElite_ChatCommands", function(ply, text)
        if not IsValid(ply) then return end
        local cmd = string.Trim(DuelElite.LowerRU(text))

        if cmd == "!дуэль" or cmd == "/дуэль" or cmd == "!дуэли" or cmd == "/дуэли" or cmd == "!duel" or cmd == "/duel" then
            OpenMenuForPlayer(ply, 1)
            return ""
        elseif cmd == "!ставка" or cmd == "/ставка" or cmd == "!ставки" or cmd == "/ставки" or cmd == "!bet" or cmd == "/bet" or cmd == "!тотализатор" then
            OpenMenuForPlayer(ply, 2)
            return ""
        elseif cmd == "!топдуэлей" or cmd == "/топдуэлей" or cmd == "!dueltop" then
            OpenMenuForPlayer(ply, 3)
            return ""
        elseif cmd == "!дуэльдед" or cmd == "/дуэльдед" then
            if DuelElite.IsDedushka(ply) then
                OpenMenuForPlayer(ply, 5)
            else
                SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Доступ только для Дедушки!" } })
            end
            return ""
        elseif cmd == "!сдаться" or cmd == "/сдаться" then
            local duel = GetDuelForPlayer(ply)
            if duel and duel.active then
                local isP1 = (ply:SteamID() == duel.p1SID)
                EndDuel(duel, isP1 and 2 or 1, ply:Nick() .. " сдался")
            else
                SendChat(ply, { { c = "red", t = "[ДУЭЛЬ] " }, { c = "white", t = "Ты сейчас не участвуешь в дуэли." } })
            end
            return ""
        elseif cmd == "!реванш" or cmd == "/реванш" then
            local mem = DuelElite.RematchMemory[ply:SteamID()]
            if not mem or CurTime() > mem.expire then
                SendChat(ply, { { c = "red", t = "[РЕВАНШ] " }, { c = "white", t = "Нет недавней дуэли для реванша." } })
                return ""
            end
            SendDuelInvite(ply, mem.targetSID, mem.bet, mem.duration, mem.kills, mem.modeId)
            return ""
        end
    end)

end

-- ============================================================================
-- 3. КЛИЕНТСКАЯ ЧАСТЬ (CLIENT - INTERACTIVE NEON UI, TOASTS, TOP-50 & HUD)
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
    local math_ceil                = math.ceil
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

    CreateFont("DuelE_Title",       24, 800)
    CreateFont("DuelE_Sub",         15, 500)
    CreateFont("DuelE_Section",     17, 700)
    CreateFont("DuelE_Tab",         14, 700)
    CreateFont("DuelE_Text",        15, 500)
    CreateFont("DuelE_Bold",        16, 700)
    CreateFont("DuelE_Small",       13, 500)
    CreateFont("DuelE_HUDScore",    30, 800)
    CreateFont("DuelE_HUDName",     16, 700)
    CreateFont("DuelE_BannerTitle", 28, 900)
    CreateFont("DuelE_BannerSub",   17, 600)
    CreateFont("DuelE_Countdown",   54, 900)

    -- ------------------------------------------------------------------------
    -- 3.2. Палитра Ironclad Neon (предкэширована, 0 аллокаций в Paint)
    -- ------------------------------------------------------------------------
    local C = {
        bg          = Color(10, 14, 24, 246),
        bgHeader    = Color(15, 21, 36, 255),
        bgCard      = Color(18, 25, 42, 240),
        bgCardHover = Color(25, 35, 58, 250),
        bgInput     = Color(12, 17, 29, 255),
        bgTabBar    = Color(13, 18, 30, 255),
        border      = Color(42, 58, 92, 190),
        text        = Color(238, 244, 255, 255),
        textMuted   = Color(148, 166, 198, 255),
        white       = Color(255, 255, 255, 255),
        cyan        = Color(0, 215, 255, 255),
        cyanSoft    = Color(0, 215, 255, 38),
        green       = Color(40, 225, 130, 255),
        greenSoft   = Color(40, 225, 130, 38),
        gold        = Color(255, 196, 48, 255),
        goldSoft    = Color(255, 196, 48, 38),
        purple      = Color(178, 102, 255, 255),
        purpleSoft  = Color(178, 102, 255, 38),
        crimson     = Color(255, 68, 96, 255),
        crimsonSoft = Color(255, 68, 96, 40),
        red         = Color(255, 78, 78, 255),
        silver      = Color(200, 212, 228, 255),
        bronze      = Color(214, 136, 76, 255),
        hudBg       = Color(10, 14, 24, 225),
        shadow      = Color(0, 0, 0, 150),
    }

    local CHAT_COLS = {
        cyan   = C.cyan,
        green  = C.green,
        gold   = C.gold,
        purple = C.purple,
        red    = C.crimson,
        white  = C.text,
    }

    local ACCENT_MAP = {
        cyan    = C.cyan,
        green   = C.green,
        gold    = C.gold,
        purple  = C.purple,
        crimson = C.crimson,
        red     = C.crimson,
        muted   = C.textMuted,
    }

    local ICO = {
        sword   = Material("icon16/sport_raquet.png", "smooth"),
        coins   = Material("icon16/coins.png", "smooth"),
        trophy  = Material("icon16/award_star_gold_3.png", "smooth"),
        book    = Material("icon16/book_open.png", "smooth"),
        shield  = Material("icon16/shield.png", "smooth"),
        user    = Material("icon16/user.png", "smooth"),
        map     = Material("icon16/map.png", "smooth"),
        clock   = Material("icon16/clock.png", "smooth"),
        accept  = Material("icon16/tick.png", "smooth"),
        cancel  = Material("icon16/cross.png", "smooth"),
        refresh = Material("icon16/arrow_refresh.png", "smooth"),
        cog     = Material("icon16/cog.png", "smooth"),
        star    = Material("icon16/star.png", "smooth"),
        fire    = Material("icon16/lightning.png", "smooth"),
        chart   = Material("icon16/chart_bar.png", "smooth"),
    }

    local CL = {
        frame        = nil,
        inviteFrame  = nil,
        resultFrame  = nil,
        dossierFrame = nil,
        toastPanel   = nil,
        toastTab     = nil,
        state        = nil,
        activeTab    = 1,
        selectedSID  = nil,
        selectedMode = "sandbox",
        topSort      = "elo",
        lastF6       = 0,
        hud          = { active = false },
        banner       = nil,
    }

    -- ------------------------------------------------------------------------
    -- 3.3. Сетевой транспорт клиента и горячая клавиша F7 -> Дуэли
    -- ------------------------------------------------------------------------
    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start("DuelElite_Action")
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

    concommand.Add("duel_menu", function()
        SendAction({ act = "open", tab = 1 })
    end)

    -- Клавиша F6: если висит оповещение о ставках/дуэли -> сразу открывает Тотализатор (Tab 2), иначе меню Дуэлей!
    local wasF6Down = false
    hook.Add("Think", "DuelElite_HotkeyF6_Reliable", function()
        local down = input.IsKeyDown(KEY_F6)
        if not down then wasF6Down = false; return end
        if wasF6Down then return end
        wasF6Down = true
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
        local focus = vgui.GetKeyboardFocus()
        if IsValid(focus) and focus:GetClassName() == "TextEntry" then return end
        if (CL.nextF6At or 0) > CurTime() then return end
        CL.nextF6At = CurTime() + 0.45

        if IsValid(CL.toastPanel) then
            local targetTab = CL.toastTab or 2
            CL.toastPanel:Remove()
            SendAction({ act = "open", tab = targetTab })
        else
            SendAction({ act = "open", tab = 1 })
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.4. Библиотека Zero-Overlap UI компонентов (Ironclad Neon)
    -- ------------------------------------------------------------------------
    local function DrawIcon(mat, x, y, sz)
        if not mat then return end
        surface_SetDrawColor(255, 255, 255, 255)
        surface_SetMaterial(mat)
        surface_DrawTexturedRect(x, y, sz, sz)
    end

    local function StyleScrollBar(scroll)
        local vbar = scroll:GetVBar()
        if not IsValid(vbar) then return end
        vbar:SetWide(8)
        vbar:SetHideButtons(true)
        vbar.Paint = function(_, w, h)
            draw_RoundedBox(4, 1, 0, w - 2, h, C.bgInput)
        end
        vbar.btnGrip.Paint = function(_, w, h)
            draw_RoundedBox(4, 1, 0, w - 2, h, C.border)
        end
    end

    local function CreateNeonButton(parent, label, accentCol, iconMat, onClick, fontName)
        local btn = vgui.Create("DButton", parent)
        btn:SetText("")
        btn:SetCursor("hand")
        local accent = accentCol or C.cyan
        local fnt = fontName or "DuelE_Bold"
        local hoverAmt = 0

        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered() and self:IsEnabled()
            hoverAmt = math_Approach(hoverAmt, hovered and 1 or 0, FrameTime() * 8)

            draw_RoundedBox(10, 0, 0, w, h, hovered and C.bgCardHover or C.bgCard)
            draw_RoundedBoxEx(10, 0, h - 3, w, 3, accent, false, false, true, true)

            if hoverAmt > 0.05 then
                surface_SetDrawColor(accent.r, accent.g, accent.b, math_floor(160 * hoverAmt))
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            else
                surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 140)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            if iconMat then
                surface.SetFont(fnt)
                local tw = surface.GetTextSize(label)
                local startX = math_floor((w - (16 + 7 + tw)) * 0.5)
                DrawIcon(iconMat, startX, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(label, fnt, startX + 23, h * 0.5 - 1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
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
            local totalWeight = 0
            for i = 1, n do totalWeight = totalWeight + self._items[i].w end
            local availW = w - self._gap * (n - 1)
            local x = 0
            for i = 1, n do
                local it = self._items[i]
                local iw = (i == n) and (w - x) or math_floor(availW * (it.w / totalWeight))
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
        local accent = accentCol or C.cyan

        card.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_RoundedBoxEx(10, 0, 0, w, 34, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 220)
            surface_DrawRect(0, 32, w, 2)
            local tx = 14
            if iconMat then
                DrawIcon(iconMat, 12, 9, 16)
                tx = 34
            end
            draw_SimpleText(title, "DuelE_Section", tx, 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return card
    end

    local function CreateNeonInput(parent, label, initVal, isNumeric)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:SetTall(54)
        wrap:DockMargin(0, 0, 0, 6)
        wrap.Paint = function()
            draw_SimpleText(label, "DuelE_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local entry = vgui.Create("DTextEntry", wrap)
        entry:SetPos(0, 20)
        entry:SetTall(32)
        entry:SetFont("DuelE_Text")
        entry:SetText(tostring(initVal or ""))
        entry:SetNumeric(isNumeric == true)
        entry:SetTextColor(C.text)
        entry:SetCursorColor(C.cyan)
        entry:SetHighlightColor(C.cyanSoft)
        entry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.cyan or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end

        wrap.PerformLayout = function(_, w)
            entry:SetWide(w)
        end
        wrap.Entry = entry
        return wrap, entry
    end

    local function CreateNeonToggle(parent, label, initVal, onChange)
        local pnl = vgui.Create("DButton", parent)
        pnl:SetText("")
        pnl:SetCursor("hand")
        pnl._val = (initVal == true)

        pnl.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgInput)
            draw_SimpleText(label, "DuelE_Text", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local sw, sh = 46, 22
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
    -- 3.5. Досье Дуэлянта (подробная статистика по клику в Глобальном Топе)
    -- ------------------------------------------------------------------------
    local function OpenPlayerDossier(row, st, onChallenge)
        if IsValid(CL.dossierFrame) then CL.dossierFrame:Remove() end

        local rankTitle, rankColKey = DuelElite.GetEloRank(row.elo)
        local rankCol = ACCENT_MAP[rankColKey] or C.cyan
        local games = (row.w or 0) + (row.l or 0) + (row.d or 0)
        local wr = games > 0 and math_floor(((row.w or 0) / games) * 100) or 0
        local kd = (row.dt or 0) > 0 and math.Round((row.k or 0) / row.dt, 2) or (row.k or 0)
        local netProfit = (row.won or 0) - (row.lost or 0)
        local betRate = (row.bt or 0) > 0 and (math_floor(((row.bw or 0) / row.bt) * 100) .. "% (" .. (row.bw or 0) .. "/" .. (row.bt or 0) .. ")") or "Нет ставок"

        -- Проверяем, онлайн ли игрок
        local isOnline = false
        for i = 1, #(st.players or {}) do
            if st.players[i].steamid == row.sid and row.sid ~= st.mySID then
                isOnline = true
                break
            end
        end

        local f = vgui.Create("DFrame")
        f:SetSize(520, 390)
        f:Center()
        f:SetTitle("")
        f:SetDraggable(true)
        f:ShowCloseButton(false)
        f:MakePopup()
        if _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end
        f:DockPadding(16, 70, 16, 16)
        CL.dossierFrame = f

        f.Paint = function(_, w, h)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 60, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(rankCol)
            surface_DrawRect(0, 58, w, 2)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.trophy, 16, 18, 22)
            draw_SimpleText(row.nick or "Игрок", "DuelE_Title", 46, 22, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(rankTitle .. "  |  " .. tostring(row.sid or ""), "DuelE_Small", 46, 44, rankCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeX = vgui.Create("DButton", f)
        closeX:SetSize(32, 32)
        closeX:SetPos(520 - 46, 14)
        closeX:SetText("")
        closeX:SetCursor("hand")
        closeX.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.crimson or C.bgCard)
            draw_SimpleText("X", "DuelE_Bold", w * 0.5, h * 0.5, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        closeX.DoClick = function() f:Close() end

        -- Сетка показателей 2x4
        local metrics = {
            { { l = "РЕЙТИНГ ELO", v = tostring(row.elo or 1000) .. " (" .. rankTitle .. ")", c = rankCol },
              { l = "ВИНРЕЙТ",     v = wr .. "% (" .. games .. " боев)", c = C.green } },
            { { l = "ПОБЕДЫ / ПОРАЖ. / НИЧЬИ", v = (row.w or 0) .. " / " .. (row.l or 0) .. " / " .. (row.d or 0), c = C.cyan },
              { l = "УБИЙСТВА / СМЕРТИ (K/D)", v = (row.k or 0) .. " / " .. (row.dt or 0) .. " (" .. kd .. ")", c = C.purple } },
            { { l = "ТЕКУЩАЯ / ЛУЧШАЯ СЕРИЯ",  v = (row.st or 0) .. " / " .. (row.bst or 0), c = C.crimson },
              { l = "ТОЧНОСТЬ СТАВОК",         v = betRate, c = C.gold } },
            { { l = "ВСЕГО ВЫИГРАНО",          v = "+" .. DuelElite.FormatPoints(row.won or 0) .. " pts", c = C.green },
              { l = "ЧИСТАЯ ПРИБЫЛЬ",          v = (netProfit >= 0 and "+" or "") .. DuelElite.FormatPoints(netProfit) .. " pts", c = netProfit >= 0 and C.gold or C.crimson } },
        }

        for rIdx = 1, #metrics do
            local mRow = CreateFlexRow(f, 54, 8)
            for cIdx = 1, 2 do
                local m = metrics[rIdx][cIdx]
                local box = vgui.Create("DPanel", mRow)
                box.Paint = function(_, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, C.bgCard)
                    draw_SimpleText(m.l, "DuelE_Small", 12, 16, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText(m.v, "DuelE_Bold", 12, 37, m.c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                mRow:AddItem(box, 1)
            end
        end

        local actRow = CreateFlexRow(f, 42, 10)
        actRow:Dock(BOTTOM)
        actRow:DockMargin(0, 0, 0, 0)
        if isOnline then
            actRow:AddItem(CreateNeonButton(actRow, "ВЫЗВАТЬ НА ДУЭЛЬ!", C.green, ICO.sword, function()
                CL.selectedSID = row.sid
                f:Close()
                if onChallenge then onChallenge() end
            end), 1.3)
        end
        actRow:AddItem(CreateNeonButton(actRow, "ЗАКРЫТЬ ДОСЬЕ", C.cyan, ICO.cancel, function()
            f:Close()
        end), 1)
    end

    -- ------------------------------------------------------------------------
    -- 3.6. Вкладки главного меню
    -- ------------------------------------------------------------------------

    -- ВКЛАДКА 1: ВЫЗВАТЬ НА ДУЭЛЬ
    local function BuildTabChallenge(container, st)
        local cfg = st.config or DuelElite.DefaultConfig
        local split = vgui.Create("DPanel", container)
        split:Dock(FILL)
        split.Paint = function() end

        local leftCol = vgui.Create("DPanel", split)
        local rightCol = vgui.Create("DPanel", split)
        leftCol.Paint = function() end
        rightCol.Paint = function() end

        split.PerformLayout = function(_, w, h)
            local lw = math_floor(w * 0.44)
            leftCol:SetPos(0, 0)
            leftCol:SetSize(lw, h)
            rightCol:SetPos(lw + 12, 0)
            rightCol:SetSize(w - lw - 12, h)
        end

        local plyCard = CreateNeonCard(leftCol, "ВЫБЕРИ СОПЕРНИКА", C.cyan, ICO.user)
        plyCard:Dock(FILL)
        plyCard:DockMargin(0, 0, 0, 0)

        local plyScroll = vgui.Create("DScrollPanel", plyCard)
        plyScroll:Dock(FILL)
        StyleScrollBar(plyScroll)

        local players = st.players or {}
        local count = 0
        for i = 1, #players do
            local p = players[i]
            if p.steamid ~= st.mySID then
                count = count + 1
                local rowBtn = vgui.Create("DButton", plyScroll)
                rowBtn:Dock(TOP)
                rowBtn:SetTall(54)
                rowBtn:DockMargin(0, 0, 4, 6)
                rowBtn:SetText("")
                rowBtn:SetCursor("hand")

                local rTitle, rColKey = DuelElite.GetEloRank(p.elo)
                local rCol = ACCENT_MAP[rColKey] or C.textMuted

                rowBtn.Paint = function(self, w, h)
                    local sel = (CL.selectedSID == p.steamid)
                    local bg = sel and C.cyanSoft or (self:IsHovered() and C.bgCardHover or C.bgInput)
                    draw_RoundedBox(8, 0, 0, w, h, bg)
                    if sel then
                        surface_SetDrawColor(C.cyan)
                        surface.DrawOutlinedRect(0, 0, w, h, 2)
                    end
                    DrawIcon(ICO.user, 10, 10, 16)
                    draw_SimpleText(p.nick, "DuelE_Bold", 32, 18, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                    local sub = string.format("%s (%d ELO)  |  W/L: %d/%d", rTitle, p.elo or 1000, p.wins or 0, p.losses or 0)
                    draw_SimpleText(sub, "DuelE_Small", 12, 39, rCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                    draw_SimpleText(p.inDuel and "В БОЮ" or "СВОБОДЕН", "DuelE_Small", w - 12, 18, p.inDuel and C.crimson or C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end

                rowBtn.DoClick = function()
                    CL.selectedSID = p.steamid
                    surface_PlaySound("UI/buttonclick.wav")
                end
            end
        end

        if count == 0 then
            local empty = vgui.Create("DLabel", plyScroll)
            empty:Dock(TOP)
            empty:SetTall(44)
            empty:SetFont("DuelE_Text")
            empty:SetTextColor(C.textMuted)
            empty:SetText("На сервере пока нет других игроков для дуэли.")
        end

        local rightScroll = vgui.Create("DScrollPanel", rightCol)
        rightScroll:Dock(FILL)
        StyleScrollBar(rightScroll)

        local setupCard = CreateNeonCard(rightScroll, "ПАРАМЕТРЫ ДУЭЛИ", C.purple, ICO.sword, 470)

        local infoBar = vgui.Create("DPanel", setupCard)
        infoBar:Dock(TOP)
        infoBar:SetTall(36)
        infoBar:DockMargin(0, 0, 0, 10)
        infoBar.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            DrawIcon(ICO.coins, 10, 10, 16)
            draw_SimpleText("Твой баланс: " .. DuelElite.FormatPoints(st.myPoints) .. " pts", "DuelE_Bold", 32, h * 0.5, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local arenaTxt = (st.arena and st.arena.ready) and "Арена: ВКЛ" or "Арена: на месте"
            draw_SimpleText(arenaTxt, "DuelE_Small", w - 12, h * 0.5, (st.arena and st.arena.ready) and C.green or C.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local _, betEntry = CreateNeonInput(setupCard, "Ставка (мин. " .. DuelElite.FormatPoints(cfg.MinBet) .. " - макс. " .. DuelElite.FormatPoints(cfg.MaxBet) .. "):", math_max(cfg.MinBet or 1, 100), true)

        local presetsRow = CreateFlexRow(setupCard, 32, 6)
        local presets = { 100, 500, 1000, 5000, 25000 }
        for i = 1, #presets do
            local val = presets[i]
            presetsRow:AddItem(CreateNeonButton(presetsRow, DuelElite.FormatPoints(val), C.gold, nil, function()
                betEntry:SetText(tostring(math_Clamp(val, cfg.MinBet or 0, cfg.MaxBet or 1000000)))
            end, "DuelE_Small"), 1)
        end

        local tkRow = CreateFlexRow(setupCard, 56, 10)
        local timeWrap, timeEntry = CreateNeonInput(tkRow, "Время (мин: " .. cfg.MinTime .. "-" .. cfg.MaxTime .. "):", math_Clamp(5, cfg.MinTime or 2, cfg.MaxTime or 60), true)
        local killWrap, killEntry = CreateNeonInput(tkRow, "До убийств (" .. cfg.MinKills .. "-" .. cfg.MaxKills .. "):", math_Clamp(5, cfg.MinKills or 1, cfg.MaxKills or 50), true)
        tkRow:AddItem(timeWrap, 1)
        tkRow:AddItem(killWrap, 1)

        local modeLbl = vgui.Create("DLabel", setupCard)
        modeLbl:Dock(TOP)
        modeLbl:SetTall(20)
        modeLbl:DockMargin(0, 4, 0, 4)
        modeLbl:SetFont("DuelE_Small")
        modeLbl:SetTextColor(C.textMuted)
        modeLbl:SetText(cfg.AllowWeaponModes and "Режим вооружения:" or "Режимы оружия отключены Дедушкой (только Свое оружие):")

        local modeCombo = vgui.Create("DComboBox", setupCard)
        modeCombo:Dock(TOP)
        modeCombo:SetTall(36)
        modeCombo:DockMargin(0, 0, 0, 12)
        modeCombo:SetFont("DuelE_Bold")
        modeCombo:SetTextColor(C.text)
        modeCombo:SetSortItems(false)
        for i = 1, #DuelElite.WeaponModes do
            local m = DuelElite.WeaponModes[i]
            if cfg.AllowWeaponModes or m.id == "sandbox" then
                modeCombo:AddChoice(m.name .. " - " .. m.desc, m.id, m.id == CL.selectedMode)
            end
        end
        modeCombo.OnSelect = function(_, _, _, data)
            CL.selectedMode = data or "sandbox"
        end
        modeCombo.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.purple)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local sendBtn = CreateNeonButton(setupCard, "ОТПРАВИТЬ ВЫЗОВ НА ДУЭЛЬ!", C.green, ICO.sword, function()
            if not CL.selectedSID then
                chat.AddText(C.crimson, "[ДУЭЛЬ] ", C.text, "Сначала выбери соперника в списке слева!")
                return
            end
            SendAction({
                act       = "invite",
                targetSID = CL.selectedSID,
                bet       = tonumber(betEntry:GetValue()) or cfg.MinBet,
                duration  = tonumber(timeEntry:GetValue()) or 5,
                kills     = tonumber(killEntry:GetValue()) or 5,
                modeId    = CL.selectedMode or "sandbox",
            })
            if IsValid(CL.frame) then CL.frame:Close() end
        end)
        sendBtn:Dock(TOP)
        sendBtn:SetTall(44)
        sendBtn:DockMargin(0, 4, 0, 8)
    end

    -- ВКЛАДКА 2: ТОТАЛИЗАТОР
    local function BuildTabBetting(container, st, switchTabFn)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = st.config or DuelElite.DefaultConfig
        local duels = st.activeDuels or {}

        local topBar = vgui.Create("DPanel", scroll)
        topBar:Dock(TOP)
        topBar:SetTall(42)
        topBar:DockMargin(0, 0, 0, 10)
        topBar.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgCard)
            DrawIcon(ICO.coins, 12, 13, 16)
            draw_SimpleText("Твой баланс: " .. DuelElite.FormatPoints(st.myPoints) .. " поинтов", "DuelE_Bold", 36, h * 0.5, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Комиссия сервера: " .. math_floor((cfg.Commission or 0.05) * 100) .. "%  |  Активных дуэлей: " .. #duels, "DuelE_Small", w - 14, h * 0.5, C.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        if #duels == 0 then
            local emptyCard = CreateNeonCard(scroll, "АКТИВНЫХ ДУЭЛЕЙ НЕТ", C.gold, ICO.coins, 138)
            local lbl = vgui.Create("DLabel", emptyCard)
            lbl:Dock(TOP)
            lbl:SetTall(30)
            lbl:DockMargin(0, 0, 0, 8)
            lbl:SetFont("DuelE_Text")
            lbl:SetTextColor(C.textMuted)
            lbl:SetText("Сейчас никто не сражается. Нажми кнопку ниже, чтобы самому открыть бой!")

            local goBtn = CreateNeonButton(emptyCard, "ПЕРЕЙТИ К ВЫЗОВУ НА ДУЭЛЬ", C.cyan, ICO.sword, function()
                if switchTabFn then switchTabFn(1) end
            end)
            goBtn:Dock(TOP)
            goBtn:SetTall(40)
            return
        end

        for i = 1, #duels do
            local d = duels[i]
            local card = CreateNeonCard(scroll,
                string.format("ДУЭЛЬ #%d: %s  vs  %s  (%s)", d.id, d.p1Name, d.p2Name, d.modeName or "Бой"),
                C.gold, ICO.fire, 200)

            local statsPnl = vgui.Create("DPanel", card)
            statsPnl:Dock(TOP)
            statsPnl:SetTall(48)
            statsPnl:DockMargin(0, 0, 0, 8)
            statsPnl.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(string.format("СЧЕТ: %d : %d (до %d)", d.p1Score, d.p2Score, d.maxKills), "DuelE_Bold", 14, 16, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Осталось: " .. DuelElite.FormatTime(d.timeLeft) .. "  |  Призовой фонд: " .. DuelElite.FormatPoints(d.bet * 2) .. " pts", "DuelE_Small", 14, 36, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText(string.format("Банк ставок: %s pts", DuelElite.FormatPoints(d.totalBets)), "DuelE_Bold", w - 14, 16, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw_SimpleText(string.format("Коэф: x%.2f  /  x%.2f", d.mult1 or 1, d.mult2 or 1), "DuelE_Small", w - 14, 36, C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local betRow = CreateFlexRow(card, 40, 8)
            local amtEntry = vgui.Create("DTextEntry", betRow)
            amtEntry:SetFont("DuelE_Bold")
            amtEntry:SetNumeric(true)
            amtEntry:SetText(tostring(math_max(cfg.MinBet or 1, 500)))
            amtEntry:SetTextColor(C.gold)
            amtEntry:SetCursorColor(C.cyan)
            amtEntry.Paint = function(self, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                surface_SetDrawColor(self:HasFocus() and C.gold or C.border)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                self:DrawTextEntryText(C.gold, C.goldSoft, C.gold)
            end

            betRow:AddItem(amtEntry, 0.75)
            betRow:AddItem(CreateNeonButton(betRow, "НА " .. d.p1Name .. " (" .. DuelElite.FormatPoints(d.pool1) .. ")", C.cyan, ICO.coins, function()
                local val = math_floor(tonumber(amtEntry:GetValue()) or 0)
                if val > 0 then SendAction({ act = "place_bet", duelId = d.id, side = 1, amount = val }) end
            end), 1.3)
            betRow:AddItem(CreateNeonButton(betRow, "НА " .. d.p2Name .. " (" .. DuelElite.FormatPoints(d.pool2) .. ")", C.crimson, ICO.coins, function()
                local val = math_floor(tonumber(amtEntry:GetValue()) or 0)
                if val > 0 then SendAction({ act = "place_bet", duelId = d.id, side = 2, amount = val }) end
            end), 1.3)
        end
    end

    -- ВКЛАДКА 3: ГЛОБАЛЬНЫЙ ТОП-50 И СТАТИСТИКА СЕРВЕРА
    local function BuildTabLeaderboard(container, st, switchTabFn)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        -- Блок 1: Глобальная статистика сервера
        local gs = st.globalStats or {}
        local globCard = CreateNeonCard(scroll, "ГЛОБАЛЬНАЯ СТАТИСТИКА АРЕНЫ СЕРВЕРА", C.purple, ICO.chart, 112)
        local gRow = CreateFlexRow(globCard, 52, 8)
        local gBoxes = {
            { lbl = "ВСЕГО БОЙЦОВ",    val = tostring(gs.totalPlayers or 0),                      col = C.cyan },
            { lbl = "СЫГРАНО ДУЭЛЕЙ",  val = tostring(gs.totalDuels or 0),                        col = C.green },
            { lbl = "УБИЙСТВ НА АРЕНЕ", val = DuelElite.FormatPoints(gs.totalKills or 0),         col = C.crimson },
            { lbl = "ОБЩИЙ ВЫИГРЫШ",   val = DuelElite.FormatPoints(gs.totalWon or 0) .. " pts",  col = C.gold },
            { lbl = "ЧЕМПИОН #1",      val = tostring(gs.championName or "Нет"),                  col = C.purple },
        }
        for i = 1, #gBoxes do
            local gb = gBoxes[i]
            local box = vgui.Create("DPanel", gRow)
            box.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(gb.lbl, "DuelE_Small", w * 0.5, 14, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(gb.val, "DuelE_Bold", w * 0.5, 36, gb.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            gRow:AddItem(box, 1)
        end

        -- Блок 2: Личная карточка
        local ms = st.myStats or {}
        local totalGames = (ms.wins or 0) + (ms.losses or 0) + (ms.draws or 0)
        local wr = totalGames > 0 and math_floor(((ms.wins or 0) / totalGames) * 100) or 0
        local kd = (ms.deaths or 0) > 0 and math.Round((ms.kills or 0) / ms.deaths, 2) or (ms.kills or 0)
        local myRank, myRankKey = DuelElite.GetEloRank(ms.elo)
        local myRankCol = ACCENT_MAP[myRankKey] or C.cyan

        local myCard = CreateNeonCard(scroll, "ТВОЯ СТАТИСТИКА  -  " .. myRank, myRankCol, ICO.star, 112)
        local myRow = CreateFlexRow(myCard, 52, 8)
        local statBoxes = {
            { lbl = "РЕЙТИНГ ELO",     val = tostring(ms.elo or 1000),                           col = myRankCol },
            { lbl = "ПОБЕДЫ / ПОРАЖ.", val = (ms.wins or 0) .. " / " .. (ms.losses or 0),        col = C.green },
            { lbl = "ВИНРЕЙТ / K/D",   val = wr .. "%  |  " .. kd,                               col = C.purple },
            { lbl = "ЛУЧШАЯ СЕРИЯ",    val = tostring(ms.best_streak or 0),                      col = C.crimson },
            { lbl = "ВЫИГРАНО",        val = DuelElite.FormatPoints(ms.total_won or 0) .. " pts", col = C.gold },
        }
        for i = 1, #statBoxes do
            local sb = statBoxes[i]
            local box = vgui.Create("DPanel", myRow)
            box.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(sb.lbl, "DuelE_Small", w * 0.5, 14, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(sb.val, "DuelE_Bold", w * 0.5, 36, sb.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            myRow:AddItem(box, 1)
        end

        -- Блок 3: Глобальный Топ-50 с 6 кнопками сортировки и кликом по досье
        local lb = table.Copy(st.leaderboard or {})
        local topCard = CreateNeonCard(scroll, "ГЛОБАЛЬНЫЙ ТОП-50 ДУЭЛЯНТОВ (КЛИКНИ ПО ИГРОКУ ДЛЯ ДОСЬЕ)", C.gold, ICO.trophy)

        local sortRow = CreateFlexRow(topCard, 32, 6)
        local listHolder = vgui.Create("DPanel", topCard)
        listHolder:Dock(TOP)
        listHolder.Paint = function() end

        local function CalcWR(r)
            local g = (r.w or 0) + (r.l or 0) + (r.d or 0)
            return g > 0 and ((r.w or 0) / g) or 0
        end
        local function CalcKD(r)
            return (r.dt or 0) > 0 and ((r.k or 0) / r.dt) or (r.k or 0)
        end

        local function RenderRows()
            listHolder:Clear()
            if #lb == 0 then
                topCard:SetTall(150)
                listHolder:SetTall(50)
                local empty = vgui.Create("DLabel", listHolder)
                empty:Dock(TOP)
                empty:SetTall(40)
                empty:SetFont("DuelE_Text")
                empty:SetTextColor(C.textMuted)
                empty:SetText("Рейтинг пока пуст. Сыграй первую дуэль и займи 1-е место!")
                return
            end

            table.sort(lb, function(a, b)
                if CL.topSort == "wins" then return (a.w or 0) > (b.w or 0)
                elseif CL.topSort == "wr" then return CalcWR(a) > CalcWR(b)
                elseif CL.topSort == "kd" then return CalcKD(a) > CalcKD(b)
                elseif CL.topSort == "streak" then return (a.bst or 0) > (b.bst or 0)
                elseif CL.topSort == "won" then return (a.won or 0) > (b.won or 0)
                else return (a.elo or 1000) > (b.elo or 1000) end
            end)

            local rowH = 42
            listHolder:SetTall(#lb * (rowH + 5) + 4)
            topCard:SetTall(96 + #lb * (rowH + 5))

            for i = 1, #lb do
                local r = lb[i]
                local btn = vgui.Create("DButton", listHolder)
                btn:Dock(TOP)
                btn:SetTall(rowH)
                btn:DockMargin(0, 0, 0, 5)
                btn:SetText("")
                btn:SetCursor("hand")

                local rankCol = (i == 1 and C.gold) or (i == 2 and C.silver) or (i == 3 and C.bronze) or C.textMuted
                local rTitle, rColKey = DuelElite.GetEloRank(r.elo)
                local eloCol = ACCENT_MAP[rColKey] or C.cyan
                local rWR = math_floor(CalcWR(r) * 100)
                local rKD = math.Round(CalcKD(r), 2)

                btn.Paint = function(self, w, h)
                    local isMe = (r.sid == st.mySID)
                    local bg = self:IsHovered() and C.bgCardHover or (isMe and C.cyanSoft or C.bgInput)
                    draw_RoundedBox(8, 0, 0, w, h, bg)
                    if isMe then
                        surface_SetDrawColor(C.cyan.r, C.cyan.g, C.cyan.b, 140)
                        surface.DrawOutlinedRect(0, 0, w, h, 1)
                    end
                    draw_SimpleText("#" .. i, "DuelE_Bold", 12, h * 0.5, rankCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText(r.nick or "Игрок", "DuelE_Bold", 48, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText(tostring(r.elo or 1000) .. " (" .. rTitle .. ")", "DuelE_Small", w * 0.34, h * 0.5, eloCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText(string.format("W/L: %d/%d (%d%%)", r.w or 0, r.l or 0, rWR), "DuelE_Small", w * 0.57, h * 0.5, C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText("K/D: " .. rKD .. " | Стр: " .. (r.bst or 0), "DuelE_Small", w * 0.74, h * 0.5, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw_SimpleText("+" .. DuelElite.FormatPoints(r.won or 0), "DuelE_Small", w - 12, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end

                btn.DoClick = function()
                    surface_PlaySound("UI/buttonclick.wav")
                    OpenPlayerDossier(r, st, function()
                        if switchTabFn then switchTabFn(1) end
                    end)
                end
            end
        end

        local sortDefs = {
            { id = "elo",    lbl = "ПО ELO",        col = C.cyan },
            { id = "wins",   lbl = "ПО ПОБЕДАМ",    col = C.green },
            { id = "wr",     lbl = "ВИНРЕЙТ %",     col = C.purple },
            { id = "kd",     lbl = "ПО K/D",        col = C.crimson },
            { id = "streak", lbl = "ЛУЧШАЯ СЕРИЯ",  col = C.gold },
            { id = "won",    lbl = "ПО ВЫИГРЫШУ",   col = C.gold },
        }
        for i = 1, #sortDefs do
            local sd = sortDefs[i]
            sortRow:AddItem(CreateNeonButton(sortRow, sd.lbl, sd.col, nil, function()
                CL.topSort = sd.id
                RenderRows()
            end, "DuelE_Small"), 1)
        end

        RenderRows()
    end

    -- ВКЛАДКА 4: ИСТОРИЯ И ПРАВИЛА
    local function BuildTabHistory(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = st.config or DuelElite.DefaultConfig
        local rulesCard = CreateNeonCard(scroll, "УПРАВЛЕНИЕ И ПРАВИЛА АРЕНЫ", C.purple, ICO.book, 158)
        local rulesLines = {
            "1. Быстрое открытие меню: клавиша F7 -> Дуэли (или кнопки прямо в уведомлениях и в шапке меню). Команды в чат (!дуэль, !ставка) тоже работают.",
            "2. Изоляция боя: посторонние игроки не могут нанести урон дуэлянтам и не получают урон от них.",
            "3. Честная экономика: комиссия сервера " .. math_floor((cfg.Commission or 0.05) * 100) .. "%. При ничьей или отмене все ставки возвращаются на 100%.",
            "4. Режимы оружия и Арена: после боя твое оружие и позиция автоматически возвращаются, а окно итогов позволяет взять реванш в 1 клик.",
        }
        for i = 1, #rulesLines do
            local l = vgui.Create("DLabel", rulesCard)
            l:Dock(TOP)
            l:SetTall(24)
            l:SetFont("DuelE_Text")
            l:SetTextColor(C.text)
            l:SetText(rulesLines[i])
        end

        local hist = st.history or {}
        local histCard = CreateNeonCard(scroll, "ПОСЛЕДНИЕ ДУЭЛИ (" .. #hist .. ")", C.cyan, ICO.clock, math_max(120, #hist * 44 + 60))
        if #hist == 0 then
            local empty = vgui.Create("DLabel", histCard)
            empty:Dock(TOP)
            empty:SetTall(36)
            empty:SetFont("DuelE_Text")
            empty:SetTextColor(C.textMuted)
            empty:SetText("История дуэлей пока пуста.")
            return
        end

        for i = 1, #hist do
            local hRow = hist[i]
            local pnl = vgui.Create("DPanel", histCard)
            pnl:Dock(TOP)
            pnl:SetTall(38)
            pnl:DockMargin(0, 0, 0, 5)
            pnl.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(hRow.p1 .. "  vs  " .. hRow.p2, "DuelE_Bold", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Счет: " .. hRow.score .. " (" .. hRow.mode .. ")", "DuelE_Small", w * 0.42, h * 0.5, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Победитель: " .. hRow.winner, "DuelE_Small", w * 0.68, h * 0.5, C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText(DuelElite.FormatPoints(hRow.pot) .. " pts", "DuelE_Small", w - 12, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- ВКЛАДКА 5: ПАНЕЛЬ ДЕДУШКИ (ТОЛЬКО SUPERADMIN / OWNER)
    local function BuildTabDedushka(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = table.Copy(st.config or DuelElite.DefaultConfig)

        local togCard = CreateNeonCard(scroll, "ПАНЕЛЬ ДЕДУШКИ - ГЛОБАЛЬНЫЕ ПЕРЕКЛЮЧАТЕЛИ", C.crimson, ICO.shield, 224)
        local r1 = CreateFlexRow(togCard, 36, 8)
        r1:AddItem(CreateNeonToggle(r1, "Система дуэлей ВКЛ", cfg.Enabled, function(v) cfg.Enabled = v end), 1)
        r1:AddItem(CreateNeonToggle(r1, "Тотализатор (ставки)", cfg.AllowBetting, function(v) cfg.AllowBetting = v end), 1)

        local r2 = CreateFlexRow(togCard, 36, 8)
        r2:AddItem(CreateNeonToggle(r2, "Режимы оружия", cfg.AllowWeaponModes, function(v) cfg.AllowWeaponModes = v end), 1)
        r2:AddItem(CreateNeonToggle(r2, "Телепорт на Арену", cfg.AllowArenaTeleport, function(v) cfg.AllowArenaTeleport = v end), 1)

        local r3 = CreateFlexRow(togCard, 36, 8)
        r3:AddItem(CreateNeonToggle(r3, "Неоновые HUD-баннеры", cfg.ShowHUDBanners, function(v) cfg.ShowHUDBanners = v end), 1)
        r3:AddItem(CreateNeonToggle(r3, "Чат-оповещения", cfg.GlobalChatAlerts, function(v) cfg.GlobalChatAlerts = v end), 1)

        local r4 = CreateFlexRow(togCard, 36, 8)
        r4:AddItem(CreateNeonToggle(r4, "Изоляция урона в дуэли", cfg.NoDamageOutsideDuel, function(v) cfg.NoDamageOutsideDuel = v end), 1)

        local numCard = CreateNeonCard(scroll, "ЭКОНОМИКА И ЛИМИТЫ (СОХРАНЯЮТСЯ В SQLITE)", C.gold, ICO.cog, 316)

        local nr1 = CreateFlexRow(numCard, 56, 8)
        local wComm, eComm = CreateNeonInput(nr1, "Комиссия сервера (%):", math_floor((cfg.Commission or 0.05) * 100), true)
        local wMinB, eMinB = CreateNeonInput(nr1, "Мин. ставка (pts):", cfg.MinBet, true)
        local wMaxB, eMaxB = CreateNeonInput(nr1, "Макс. ставка (pts):", cfg.MaxBet, true)
        nr1:AddItem(wComm, 1); nr1:AddItem(wMinB, 1); nr1:AddItem(wMaxB, 1)

        local nr2 = CreateFlexRow(numCard, 56, 8)
        local wMinT, eMinT = CreateNeonInput(nr2, "Мин. время (мин):", cfg.MinTime, true)
        local wMaxT, eMaxT = CreateNeonInput(nr2, "Макс. время (мин):", cfg.MaxTime, true)
        local wMinK, eMinK = CreateNeonInput(nr2, "Мин. убийств:", cfg.MinKills, true)
        local wMaxK, eMaxK = CreateNeonInput(nr2, "Макс. убийств:", cfg.MaxKills, true)
        nr2:AddItem(wMinT, 1); nr2:AddItem(wMaxT, 1); nr2:AddItem(wMinK, 1); nr2:AddItem(wMaxK, 1)

        local nr3 = CreateFlexRow(numCard, 56, 8)
        local wCD, eCD     = CreateNeonInput(nr3, "КД вызова (сек):", cfg.InviteCooldown, true)
        local wLife, eLife = CreateNeonInput(nr3, "Жизнь вызова (сек):", cfg.InviteLifetime, true)
        local wCnt, eCnt   = CreateNeonInput(nr3, "Отсчет старта (сек):", cfg.CountdownSeconds, true)
        local wBig, eBig   = CreateNeonInput(nr3, "Порог крупной ставки:", cfg.BigBetThreshold, true)
        nr3:AddItem(wCD, 1); nr3:AddItem(wLife, 1); nr3:AddItem(wCnt, 1); nr3:AddItem(wBig, 1)

        local saveBtn = CreateNeonButton(numCard, "СОХРАНИТЬ ВСЕ НАСТРОЙКИ В SQLITE", C.green, ICO.accept, function()
            SendAction({
                act = "admin_save_config",
                cfg = {
                    Enabled             = cfg.Enabled,
                    AllowBetting        = cfg.AllowBetting,
                    AllowWeaponModes    = cfg.AllowWeaponModes,
                    AllowArenaTeleport  = cfg.AllowArenaTeleport,
                    ShowHUDBanners      = cfg.ShowHUDBanners,
                    GlobalChatAlerts    = cfg.GlobalChatAlerts,
                    NoDamageOutsideDuel = cfg.NoDamageOutsideDuel,
                    Commission          = tonumber(eComm:GetValue()) or 5,
                    MinBet              = tonumber(eMinB:GetValue()) or 1,
                    MaxBet              = tonumber(eMaxB:GetValue()) or 1000000,
                    MinTime             = tonumber(eMinT:GetValue()) or 2,
                    MaxTime             = tonumber(eMaxT:GetValue()) or 60,
                    MinKills            = tonumber(eMinK:GetValue()) or 1,
                    MaxKills            = tonumber(eMaxK:GetValue()) or 50,
                    InviteCooldown      = tonumber(eCD:GetValue()) or 5,
                    InviteLifetime      = tonumber(eLife:GetValue()) or 60,
                    CountdownSeconds    = tonumber(eCnt:GetValue()) or 3,
                    BigBetThreshold     = tonumber(eBig:GetValue()) or 5000,
                },
            })
        end)
        saveBtn:Dock(TOP)
        saveBtn:SetTall(42)
        saveBtn:DockMargin(0, 6, 0, 0)

        local a = st.arena or {}
        local arenaCard = CreateNeonCard(scroll, "НАСТРОЙКА АРЕНЫ ДЛЯ КАРТЫ: " .. tostring(a.map or "?"), C.cyan, ICO.map, 146)
        local aStatus = vgui.Create("DPanel", arenaCard)
        aStatus:Dock(TOP)
        aStatus:SetTall(34)
        aStatus:DockMargin(0, 0, 0, 8)
        aStatus.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            draw_SimpleText(a.hasP1 and "Точка #1: ЗАДАНА" or "Точка #1: НЕТ", "DuelE_Bold", 14, h * 0.5, a.hasP1 and C.green or C.crimson, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(a.hasP2 and "Точка #2: ЗАДАНА" or "Точка #2: НЕТ", "DuelE_Bold", w * 0.5, h * 0.5, a.hasP2 and C.green or C.crimson, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw_SimpleText(a.ready and "АРЕНА ГОТОВА" or "БОИ НА МЕСТЕ", "DuelE_Bold", w - 14, h * 0.5, a.ready and C.cyan or C.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local aRow = CreateFlexRow(arenaCard, 38, 8)
        aRow:AddItem(CreateNeonButton(aRow, "ЗАДАТЬ СПАВН #1", C.cyan, ICO.map, function() SendAction({ act = "admin_set_spawn1" }) end), 1)
        aRow:AddItem(CreateNeonButton(aRow, "ЗАДАТЬ СПАВН #2", C.purple, ICO.map, function() SendAction({ act = "admin_set_spawn2" }) end), 1)
        aRow:AddItem(CreateNeonButton(aRow, "ТП НА АРЕНУ", C.green, ICO.fire, function() SendAction({ act = "admin_tp_arena" }) end), 0.9)
        aRow:AddItem(CreateNeonButton(aRow, "ОЧИСТИТЬ", C.crimson, ICO.cancel, function() SendAction({ act = "admin_clear_arena" }) end), 0.8)

        local duels = st.activeDuels or {}
        local ctrlCard = CreateNeonCard(scroll, "КОНТРОЛЬ АКТИВНЫХ ДУЭЛЕЙ (" .. #duels .. ") И БАЗЫ", C.purple, ICO.shield, math_max(150, #duels * 48 + 118))

        if #duels == 0 then
            local empty = vgui.Create("DLabel", ctrlCard)
            empty:Dock(TOP)
            empty:SetTall(28)
            empty:DockMargin(0, 0, 0, 8)
            empty:SetFont("DuelE_Text")
            empty:SetTextColor(C.textMuted)
            empty:SetText("Сейчас нет активных дуэлей на сервере.")
        else
            for i = 1, #duels do
                local d = duels[i]
                local dRow = CreateFlexRow(ctrlCard, 38, 6)
                local info = vgui.Create("DPanel", dRow)
                info.Paint = function(_, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                    draw_SimpleText(string.format("#%d %s (%d:%d) %s", d.id, d.p1Name, d.p1Score, d.p2Score, d.p2Name), "DuelE_Small", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                dRow:AddItem(info, 1.8)
                dRow:AddItem(CreateNeonButton(dRow, "ПОБЕДА #1", C.cyan, nil, function() SendAction({ act = "admin_force_win", duelId = d.id, winner = 1 }) end, "DuelE_Small"), 0.7)
                dRow:AddItem(CreateNeonButton(dRow, "ПОБЕДА #2", C.purple, nil, function() SendAction({ act = "admin_force_win", duelId = d.id, winner = 2 }) end, "DuelE_Small"), 0.7)
                dRow:AddItem(CreateNeonButton(dRow, "ОТМЕНА + ВОЗВРАТ", C.crimson, nil, function() SendAction({ act = "admin_abort_duel", duelId = d.id }) end, "DuelE_Small"), 1.0)
            end
        end

        local utilRow = CreateFlexRow(ctrlCard, 38, 8)
        local sidEntry = vgui.Create("DTextEntry", utilRow)
        sidEntry:SetFont("DuelE_Text")
        sidEntry:SetPlaceholderText("STEAM_0:X:XXXXXX для сброса статистики")
        sidEntry:SetTextColor(C.text)
        sidEntry:SetCursorColor(C.cyan)
        sidEntry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end
        utilRow:AddItem(sidEntry, 1.4)
        utilRow:AddItem(CreateNeonButton(utilRow, "СБРОСИТЬ ИГРОКА", C.gold, ICO.refresh, function()
            local sid = string.Trim(sidEntry:GetValue() or "")
            if sid ~= "" then SendAction({ act = "admin_reset_player", steamid = sid }) end
        end, "DuelE_Small"), 0.9)
        utilRow:AddItem(CreateNeonButton(utilRow, "ОЧИСТИТЬ ИСТОРИЮ", C.crimson, ICO.cancel, function()
            SendAction({ act = "admin_clear_history" })
        end, "DuelE_Small"), 0.9)
    end

    -- ------------------------------------------------------------------------
    -- 3.7. Главное Неоновое Окно с быстрыми кнопками управления в шапке
    -- ------------------------------------------------------------------------
    local function OpenMainMenu(st)
        if IsValid(CL.frame) then CL.frame:Remove() end
        CL.state = st
        CL.activeTab = st.openTab or 1

        local sw, sh = ScrW(), ScrH()
        local fw = math_Clamp(math_floor(sw * 0.76), 900, 1180)
        local fh = math_Clamp(math_floor(sh * 0.80), 600, 780)

        local frame = vgui.Create("DFrame")
        frame:SetSize(fw, fh)
        frame:Center()
        frame:SetTitle("")
        frame:SetDraggable(true)
        frame:ShowCloseButton(false)
        frame:MakePopup()
        frame:DockPadding(14, 78, 14, 14)
        CL.frame = frame

        frame.Paint = function(_, w, h)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 66, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(C.cyan.r, C.cyan.g, C.cyan.b, 220)
            surface_DrawRect(0, 64, w, 2)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.sword, 18, 16, 24)
            draw_SimpleText("АРЕНА ДУЭЛЕЙ ELITE", "DuelE_Title", 52, 24, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Дедушка | Песочница  -  Меню F7 -> Дуэли или !дуэль  -  v" .. DuelElite.Version, "DuelE_Small", 52, 46, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- Кнопки быстрого управления в шапке (справа налево, без наложений!)
        local rx = fw - 14
        local function PlaceHeaderBtn(w, label, col, ico, onClick)
            rx = rx - w
            local b = CreateNeonButton(frame, label, col, ico, onClick, "DuelE_Small")
            b:SetSize(w, 36)
            b:SetPos(rx, 15)
            rx = rx - 8
            return b
        end

        PlaceHeaderBtn(38, "X", C.crimson, nil, function() frame:Close() end)
        PlaceHeaderBtn(114, "ОБНОВИТЬ", C.cyan, ICO.refresh, function()
            SendAction({ act = "refresh", tab = CL.activeTab })
        end)

        if st.myInDuel then
            PlaceHeaderBtn(124, "СДАТЬСЯ", C.crimson, ICO.cancel, function()
                SendAction({ act = "surrender" })
                frame:Close()
            end)
        elseif st.rematchReady then
            PlaceHeaderBtn(136, "РЕВАНШ!", C.gold, ICO.fire, function()
                SendAction({ act = "rematch" })
                frame:Close()
            end)
        end

        -- Вкладки (FlexRow, Zero-Overlap)
        local tabs = {
            { id = 1, name = "ВЫЗВАТЬ НА ДУЭЛЬ", col = C.cyan,    ico = ICO.sword },
            { id = 2, name = "ТОТАЛИЗАТОР",      col = C.gold,    ico = ICO.coins },
            { id = 3, name = "ГЛОБАЛЬНЫЙ ТОП",   col = C.green,   ico = ICO.trophy },
            { id = 4, name = "ИСТОРИЯ И ПРАВИЛА", col = C.purple, ico = ICO.book },
        }
        if st.isDedushka then
            tabs[#tabs + 1] = { id = 5, name = "ПАНЕЛЬ ДЕДУШКИ", col = C.crimson, ico = ICO.shield }
        end

        local tabBar = CreateFlexRow(frame, 42, 8)
        local content = vgui.Create("DPanel", frame)
        content:Dock(FILL)
        content:DockMargin(0, 4, 0, 0)
        content.Paint = function() end

        local function SwitchTab(id)
            CL.activeTab = id
            content:Clear()
            if id == 1 then BuildTabChallenge(content, st)
            elseif id == 2 then BuildTabBetting(content, st, SwitchTab)
            elseif id == 3 then BuildTabLeaderboard(content, st, SwitchTab)
            elseif id == 4 then BuildTabHistory(content, st)
            elseif id == 5 and st.isDedushka then BuildTabDedushka(content, st) end
        end

        for i = 1, #tabs do
            local t = tabs[i]
            local tb = vgui.Create("DButton", tabBar)
            tb:SetText("")
            tb:SetCursor("hand")
            tb.Paint = function(self, w, h)
                local active = (CL.activeTab == t.id)
                local bg = active and C.bgCardHover or (self:IsHovered() and C.bgCard or C.bgTabBar)
                draw_RoundedBox(10, 0, 0, w, h, bg)
                if active then
                    draw_RoundedBoxEx(10, 0, h - 3, w, 3, t.col, false, false, true, true)
                    surface_SetDrawColor(t.col.r, t.col.g, t.col.b, 180)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                surface.SetFont("DuelE_Tab")
                local tw = surface.GetTextSize(t.name)
                local sx = math_floor((w - (tw + 22)) * 0.5)
                DrawIcon(t.ico, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(t.name, "DuelE_Tab", sx + 22, h * 0.5 - 1, active and C.white or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            tb.DoClick = function()
                surface_PlaySound("UI/buttonclick.wav")
                SwitchTab(t.id)
            end
            tabBar:AddItem(tb, 1)
        end

        SwitchTab(CL.activeTab)
    end

    -- ------------------------------------------------------------------------
    -- 3.8. Интерактивные уведомления с кнопками (Вызов, Итоги+Реванш, Тост)
    -- ------------------------------------------------------------------------
    local function OpenInvitePopup(inv)
        if IsValid(CL.inviteFrame) then CL.inviteFrame:Remove() end

        local expireAt = CurTime() + (inv.lifetime or 60)
        local lifeTotal = math_max(1, inv.lifetime or 60)

        local f = vgui.Create("DFrame")
        f:SetSize(460, 310)
        f:Center()
        f:SetTitle("")
        f:SetDraggable(true)
        f:ShowCloseButton(false)
        f:MakePopup()
        f:DockPadding(16, 68, 16, 16)
        CL.inviteFrame = f

        f.Paint = function(self, w, h)
            local left = math_max(0, expireAt - CurTime())
            if left <= 0 then self:Close() return end

            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 58, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(C.gold)
            surface_DrawRect(0, 56, math_floor(w * (left / lifeTotal)), 3)
            surface_SetDrawColor(C.gold.r, C.gold.g, C.gold.b, 160)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.sword, 16, 17, 22)
            draw_SimpleText("ВЫЗОВ НА ДУЭЛЬ!", "DuelE_Title", 46, 28, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(math_ceil(left) .. " сек", "DuelE_Bold", w - 16, 28, C.crimson, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local info = vgui.Create("DPanel", f)
        info:Dock(FILL)
        info:DockMargin(0, 0, 0, 12)
        info.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_SimpleText("Соперник: " .. tostring(inv.fromName or "?"), "DuelE_Bold", 14, 24, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Режим: " .. tostring(inv.modeName or "Свое оружие"), "DuelE_Text", 14, 54, C.purple, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Ставка: " .. DuelElite.FormatPoints(inv.bet) .. " pts  (Банк: " .. DuelElite.FormatPoints((inv.bet or 0) * 2) .. " pts)", "DuelE_Bold", 14, 84, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Условия: до " .. tostring(inv.kills) .. " убийств  |  Время: " .. tostring(inv.duration) .. " мин", "DuelE_Text", 14, 114, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local aTxt = inv.useArena and "Место боя: Телепорт на Арену (оружие и позиция вернутся)" or "Место боя: Текущая позиция на карте"
            draw_SimpleText(aTxt, "DuelE_Small", 14, 144, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local btnRow = CreateFlexRow(f, 44, 10)
        btnRow:Dock(BOTTOM)
        btnRow:DockMargin(0, 0, 0, 0)
        btnRow:AddItem(CreateNeonButton(btnRow, "ПРИНЯТЬ БОЙ!", C.green, ICO.accept, function()
            SendAction({ act = "respond_invite", accept = true })
            if IsValid(f) then f:Close() end
        end), 1.2)
        btnRow:AddItem(CreateNeonButton(btnRow, "ОТКЛОНИТЬ", C.crimson, ICO.cancel, function()
            SendAction({ act = "respond_invite", accept = false })
            if IsValid(f) then f:Close() end
        end), 1)
    end

    -- Итоговое интерактивное окно после завершения дуэли с кнопкой РЕВАНШ В 1 КЛИК
    local function OpenResultPopup(res)
        if IsValid(CL.resultFrame) then CL.resultFrame:Remove() end

        local remTotal = math_max(5, tonumber(res.rematchSec) or 30)
        local remExpire = CurTime() + remTotal
        local isWin = (res.outcome == "win")
        local isDraw = (res.outcome == "draw")
        local accent = isWin and C.green or (isDraw and C.gold or C.crimson)
        local titleTxt = isWin and "ПОБЕДА В ДУЭЛИ!" or (isDraw and "НИЧЬЯ В ДУЭЛИ!" or "ПОРАЖЕНИЕ В ДУЭЛИ")
        local rankTitle = DuelElite.GetEloRank(res.newElo)

        local f = vgui.Create("DFrame")
        f:SetSize(480, 290)
        f:Center()
        f:SetTitle("")
        f:SetDraggable(true)
        f:ShowCloseButton(false)
        f:MakePopup()
        f:DockPadding(16, 68, 16, 16)
        CL.resultFrame = f

        f.Paint = function(_, w, h)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 58, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent)
            surface_DrawRect(0, 56, w, 3)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 150)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(isWin and ICO.trophy or ICO.sword, 16, 17, 22)
            draw_SimpleText(titleTxt, "DuelE_Title", 46, 28, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local body = vgui.Create("DPanel", f)
        body:Dock(FILL)
        body:DockMargin(0, 0, 0, 12)
        body.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_SimpleText("Соперник: " .. tostring(res.oppName or "?") .. "  |  Счет: " .. tostring(res.score or "0:0"), "DuelE_Bold", 14, 26, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local prizeStr = (res.prize or 0) > 0 and ("Выигрыш: +" .. DuelElite.FormatPoints(res.prize) .. " поинтов") or (isDraw and "Ставка возвращена на 100%" or "Ставка перешла победителю")
            draw_SimpleText(prizeStr, "DuelE_Bold", 14, 58, isWin and C.gold or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local ed = tonumber(res.eloDelta) or 0
            local eloSign = ed >= 0 and "+" or ""
            draw_SimpleText(string.format("Рейтинг ELO: %d (%s%d)  -  Ранг: %s", res.newElo or 1000, eloSign, ed, rankTitle), "DuelE_Text", 14, 90, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local left = math_max(0, math_ceil(remExpire - CurTime()))
            local hint = res.canRematch and ("Быстрый реванш доступен еще " .. left .. " сек.") or "Соперник недоступен для реванша."
            draw_SimpleText(hint, "DuelE_Small", 14, 122, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local btnRow = CreateFlexRow(f, 44, 8)
        btnRow:Dock(BOTTOM)
        btnRow:DockMargin(0, 0, 0, 0)
        if res.canRematch then
            btnRow:AddItem(CreateNeonButton(btnRow, "РЕВАНШ В 1 КЛИК!", C.gold, ICO.fire, function()
                SendAction({ act = "rematch" })
                if IsValid(f) then f:Close() end
            end), 1.3)
        end
        btnRow:AddItem(CreateNeonButton(btnRow, "ТОП-50", C.cyan, ICO.trophy, function()
            SendAction({ act = "open", tab = 3 })
            if IsValid(f) then f:Close() end
        end), 0.9)
        btnRow:AddItem(CreateNeonButton(btnRow, "ЗАКРЫТЬ", C.crimson, ICO.cancel, function()
            if IsValid(f) then f:Close() end
        end), 0.8)
    end

    -- Неблокирующая неоновая карточка-уведомление с кнопкой действия (справа сверху)
    local function ShowInteractiveToast(t)
        if IsValid(CL.toastPanel) then CL.toastPanel:Remove() end
        local dur = math_max(3, tonumber(t.duration) or 10)
        local endAt = CurTime() + dur
        local accent = ACCENT_MAP[t.accent] or C.gold
        CL.toastTab = tonumber(t.btnTab) or 2

        local p = vgui.Create("DPanel")
        p:SetSize(360, 122)
        p:SetPos(ScrW() - 378, 90)
        p:DockPadding(12, 10, 12, 10)
        p:SetZPos(32000)
        p:SetMouseInputEnabled(true)
        p:SetKeyboardInputEnabled(false)
        p:MoveToFront()
        CL.toastPanel = p

        p.Paint = function(self, w, h)
            local left = endAt - CurTime()
            if left <= 0 then self:Remove() return end
            draw_RoundedBox(12, 0, 0, w, h, C.bg)
            surface_SetDrawColor(accent)
            surface_DrawRect(0, 0, math_floor(w * (left / dur)), 3)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 150)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.coins, 12, 12, 16)
            draw_SimpleText(tostring(t.title or "УВЕДОМЛЕНИЕ"), "DuelE_Bold", 34, 20, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(tostring(t.subtitle or ""), "DuelE_Small", 12, 42, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Нажми [F6] или зажми [C] и кликни по кнопке ниже", "DuelE_Small", 12, 60, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local btnRow = CreateFlexRow(p, 34, 8)
        btnRow:Dock(BOTTOM)
        btnRow:DockMargin(0, 0, 0, 0)
        btnRow:AddItem(CreateNeonButton(btnRow, tostring(t.btnText or "ОТКРЫТЬ") .. " (F6)", accent, ICO.coins, function()
            SendAction({ act = "open", tab = CL.toastTab or 2 })
            if IsValid(p) then p:Remove() end
        end, "DuelE_Small"), 1.6)
        btnRow:AddItem(CreateNeonButton(btnRow, "СКРЫТЬ", C.border, nil, function()
            if IsValid(p) then p:Remove() end
        end, "DuelE_Small"), 0.7)
    end

    -- ------------------------------------------------------------------------
    -- 3.9. Живой Неоновый HUD дуэли и Анимированные Баннеры
    -- ------------------------------------------------------------------------
    hook.Add("HUDPaint", "DuelElite_NeonHUD", function()
        local sw = ScrW()
        local now = CurTime()

        local h = CL.hud
        if h and h.active then
            local bw, bh = 460, 86
            local bx, by = math_floor((sw - bw) * 0.5), 18

            draw_RoundedBox(12, bx, by, bw, bh, C.hudBg)
            surface_SetDrawColor(C.cyan.r, C.cyan.g, C.cyan.b, 200)
            surface_DrawRect(bx + 12, by, bw - 24, 2)

            draw_SimpleText(tostring(h.p1Name or "Боец 1"), "DuelE_HUDName", bx + 16, by + 26, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(tostring(h.p2Name or "Боец 2"), "DuelE_HUDName", bx + bw - 16, by + 26, C.crimson, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            draw_SimpleText(tostring(h.p1Score or 0) .. " : " .. tostring(h.p2Score or 0), "DuelE_HUDScore", bx + bw * 0.5, by + 26, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local tLeft = math_max(0, math_floor((h.endTime or 0) - now))
            local midLine = string.format("%s  |  До %d уб.  |  %s  |  Банк: %s",
                tostring(h.modeName or "Бой"),
                tonumber(h.maxKills) or 5,
                DuelElite.FormatTime(tLeft),
                DuelElite.FormatPoints((h.bet or 0) * 2))
            draw_SimpleText(midLine, "DuelE_Small", bx + bw * 0.5, by + 54, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if (h.totalBets or 0) > 0 then
                local betLine = string.format("Тотализатор: %s pts  (x%.2f / x%.2f)",
                    DuelElite.FormatPoints(h.totalBets), h.mult1 or 1, h.mult2 or 1)
                draw_SimpleText(betLine, "DuelE_Small", bx + bw * 0.5, by + 72, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if (h.countdownTo or 0) > now then
                local sec = math_ceil(h.countdownTo - now)
                draw_SimpleText(tostring(sec), "DuelE_Countdown", sw * 0.5 + 2, 162, C.shadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(tostring(sec), "DuelE_Countdown", sw * 0.5, 160, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText("ПРИГОТОВЬСЯ К БОЮ!", "DuelE_Section", sw * 0.5, 200, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        local b = CL.banner
        if b then
            if now >= b.endAt then
                CL.banner = nil
            else
                local alpha = 255
                local elapsed = now - b.startAt
                local remain = b.endAt - now
                if elapsed < 0.25 then
                    alpha = math_floor(255 * (elapsed / 0.25))
                elseif remain < 0.45 then
                    alpha = math_floor(255 * (remain / 0.45))
                end
                alpha = math_Clamp(alpha, 0, 255)

                local accent = ACCENT_MAP[b.accent] or C.cyan
                local bw, bh = 520, 74
                local bx = math_floor((sw - bw) * 0.5)
                local by = (h and h.active) and 116 or 28

                surface_SetDrawColor(10, 14, 24, math_floor(alpha * 0.9))
                surface_DrawRect(bx, by, bw, bh)
                surface_SetDrawColor(accent.r, accent.g, accent.b, alpha)
                surface_DrawRect(bx, by, bw, 3)
                surface_DrawRect(bx, by + bh - 2, bw, 2)

                draw_SimpleText(b.title, "DuelE_BannerTitle", bx + bw * 0.5, by + 26, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(b.subtitle, "DuelE_BannerSub", bx + bw * 0.5, by + 54, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.10. Сетевые обработчики клиента
    -- ------------------------------------------------------------------------
    net.Receive("DuelElite_State", function()
        local st = ReadCompressed()
        if istable(st) then OpenMainMenu(st) end
    end)

    net.Receive("DuelElite_Invite", function()
        local inv = ReadCompressed()
        if istable(inv) then OpenInvitePopup(inv) end
    end)

    net.Receive("DuelElite_Result", function()
        local res = ReadCompressed()
        if istable(res) then OpenResultPopup(res) end
    end)

    net.Receive("DuelElite_Toast", function()
        local t = ReadCompressed()
        if istable(t) then ShowInteractiveToast(t) end
    end)

    net.Receive("DuelElite_HUD", function()
        local hud = ReadCompressed()
        if istable(hud) then CL.hud = hud end
    end)

    net.Receive("DuelElite_Banner", function()
        local b = ReadCompressed()
        if istable(b) then
            local now = CurTime()
            CL.banner = {
                title    = tostring(b.title or ""),
                subtitle = tostring(b.subtitle or ""),
                accent   = tostring(b.accent or "cyan"),
                startAt  = now,
                endAt    = now + (tonumber(b.duration) or 4),
            }
        end
    end)

    net.Receive("DuelElite_Chat", function()
        local parts = ReadCompressed()
        if not istable(parts) then return end
        local args = {}
        for i = 1, #parts do
            local p = parts[i]
            if istable(p) and p.t then
                args[#args + 1] = CHAT_COLS[p.c] or C.text
                args[#args + 1] = tostring(p.t)
            end
        end
        if #args > 0 then chat.AddText(unpack(args)) end
    end)

    net.Receive("DuelElite_Sound", function()
        local snd = net.ReadString()
        if snd and snd ~= "" then surface_PlaySound(snd) end
    end)

end

