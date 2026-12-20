-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_02_clans_elite.lua
-- ============================================================================
-- CLANS SYSTEM ELITE V5.0 - IRONCLAD NEON EDITION
-- УЛЬТИМАТИВНАЯ КЛАНОВАЯ СИСТЕМА: ГИБКИЕ НАСТРОЙКИ ЛИДЕРА + КАСТОМНЫЕ РАНГИ
-- + ВОЙНЫ С ТАБЛО И ПРИЗАМИ + АЛЬЯНСЫ + ПРОКАЧКА, ПЕРКИ И ЕЖЕДНЕВНЫЕ КВЕСТЫ
-- + ИНТЕГРАЦИЯ POINTSHOP 1 И IRONCLAD V100 + ПАНЕЛЬ ДЕДУШКИ (SUPERADMIN)
-- Установка: garrysmod/lua/autorun/clans_system_elite.lua (Shared)
-- ============================================================================

local IsValid   = IsValid
local CurTime   = CurTime
local SysTime   = SysTime
local math      = math
local table     = table
local string    = string
local net       = net
local util      = util
local hook      = hook
local timer     = timer
local player    = player
local pairs     = pairs
local ipairs    = ipairs
local tonumber  = tonumber
local tostring  = tostring
local type      = type
local pcall     = pcall
local Color     = Color
local Vector    = Vector
local Angle     = Angle

local function SafeNum(v, def)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return def or 0 end
    return n
end

local CFG = {
    ItemLeaderID = "clan_license",
    Currency     = "поинтов",
    MinNameLen   = 3,
    MaxNameLen   = 36,
    MaxDistSqr   = 250000, -- 500 юнитов в квадрате для 3D2D ESP
    OwnerSteamIDs = {
        ["STEAM_0:1:381031819"] = true,
        ["STEAM_0:0:538740715"] = true
    }
}

-- Уровни прокачки перков клана
local CLAN_PERKS = {
    slots = { name = "Расширение штата (+5 мест)", maxLvl = 5, baseCost = 5000,  stepCost = 5000,  reqLvl = 1 },
    armor = { name = "Броня при спавне (+10/ур)",  maxLvl = 4, baseCost = 8000,  stepCost = 8000,  reqLvl = 2 },
    hp    = { name = "Здоровье при спавне (+8/ур)",maxLvl = 4, baseCost = 10000, stepCost = 10000, reqLvl = 3 },
    speed = { name = "Скорость бега (+4%/ур)",     maxLvl = 3, baseCost = 12000, stepCost = 12000, reqLvl = 4 }
}

local function GetPerkCost(perkKey, currentLvl)
    local p = CLAN_PERKS[perkKey]
    if not p then return 9999999 end
    return p.baseCost + (SafeNum(currentLvl, 0) * p.stepCost)
end

local function GetXPForNextLevel(lvl)
    local l = math.Clamp(math.floor(SafeNum(lvl, 1)), 1, 100)
    if l >= 100 then return 0 end
    -- Усложнённая прогрессивная кривая до 100 уровня (1->2: 650, 10->11: 5600, 50->51: 86400, 99->100: 316210)
    return math.floor(400 + (l * 220) + (l * l * 30))
end

-- ============================================================================
-- SERVER SIDE
-- ============================================================================
if SERVER then
    local sql = sql
    local os  = os

    util.AddNetworkString("CLN_Menu")
    util.AddNetworkString("CLN_Action")
    util.AddNetworkString("CLN_ChatText")
    util.AddNetworkString("CLN_InviteRequest")
    util.AddNetworkString("CLN_GlobalBanner")
    util.AddNetworkString("CLN_WarHUD")
    util.AddNetworkString("CLN_ReqClanRoster")
    util.AddNetworkString("CLN_SendClanRoster")

    -- Глобальные настройки Дедушки (сохраняются в SQLite clans_sys_config)
    local SYS_CFG = {
        require_license  = 1,     -- 1 = нужна лицензия clan_license в PS1, 0 = без лицензии
        create_cost      = 0,     -- Доп. цена создания в поинтах PS1
        base_max_members = 12,    -- Базовый лимит участников
        max_tag_len      = 6,     -- Макс. длина тега [TAG]
        war_duration_min = 20,    -- Длительность войны (минут)
        war_cooldown_min = 15,    -- Кулдаун между войнами (минут)
        xp_multiplier    = 100,   -- Множитель опыта клана (в %)
        perks_enabled    = 1,     -- 1 = перки клана работают
        base_tp_enabled  = 1,     -- 1 = телепорт на базу !кбаза включен
        base_tp_cd       = 60,    -- Кулдаун телепорта на базу (сек)
        ff_override      = 0,     -- 0 = решает лидер, 1 = всегда разрешен, 2 = всегда запрещен
        ally_damage      = 0      -- 0 = урон между союзными кланами ВЫКЛ, 1 = ВКЛ глобально (галочка Дедушки!)
    }

    local SYS_CFG_SCHEMA = {
        require_license  = { min = 0, max = 1 },
        create_cost      = { min = 0, max = 5000000 },
        base_max_members = { min = 3, max = 100 },
        max_tag_len      = { min = 2, max = 10 },
        war_duration_min = { min = 5, max = 180 },
        war_cooldown_min = { min = 0, max = 360 },
        xp_multiplier    = { min = 10, max = 1000 },
        perks_enabled    = { min = 0, max = 1 },
        base_tp_enabled  = { min = 0, max = 1 },
        base_tp_cd       = { min = 5, max = 600 },
        ff_override      = { min = 0, max = 2 },
        ally_damage      = { min = 0, max = 1 }
    }

    local ActiveWarChallenges = {} -- [targetCid] = { fromCid, fromName, prize, reason, expires }
    local ClanWarCooldowns    = {} -- [cid] = timestamp
    local PlayerBaseTPCD      = {} -- [sid] = CurTime

    local function IsDedushka(ply)
        if not IsValid(ply) then return true end
        if CFG.OwnerSteamIDs[ply:SteamID()] then return true end
        return ply:IsSuperAdmin() or string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
    end

    local function SendChatText(ply, prefix, prefixCol, msg, msgCol)
        if not IsValid(ply) then return end
        net.Start("CLN_ChatText")
        net.WriteString(tostring(prefix))
        net.WriteColor(prefixCol or Color(0, 234, 255))
        net.WriteString(tostring(msg))
        net.WriteColor(msgCol or Color(238, 243, 252))
        net.Send(ply)
    end

    local function SysNotify(ply, msg, col)
        SendChatText(ply, "[КЛАНЫ]", Color(0, 234, 255), " " .. tostring(msg), col or Color(0, 255, 160))
    end

    local function SendClanBanner(targetOrAll, title, text, col)
        net.Start("CLN_GlobalBanner")
        net.WriteString(tostring(title or "КЛАНОВОЕ ОПОВЕЩЕНИЕ"))
        net.WriteString(tostring(text or ""))
        net.WriteColor(col or Color(0, 234, 255))
        if targetOrAll == "ALL" then
            net.Broadcast()
        elseif type(targetOrAll) == "number" then
            local rec = {}
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:GetNWInt("CLN_ID", 0) == targetOrAll then table.insert(rec, p) end
            end
            if #rec > 0 then net.Send(rec) end
        elseif IsValid(targetOrAll) then
            net.Send(targetOrAll)
        end
    end

    local function ClanChatNotify(cid, msg, col)
        local c = math.floor(SafeNum(cid, 0))
        if c <= 0 then return end
        local cData = sql.QueryRow("SELECT name, clan_color FROM clans_list WHERE id = " .. c)
        if not cData then return end
        local sp = string.Explode(" ", cData.clan_color or "0 234 255")
        local pCol = Color(SafeNum(sp[1], 0), SafeNum(sp[2], 234), SafeNum(sp[3], 255))
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:GetNWInt("CLN_ID", 0) == c then
                SendChatText(p, "[" .. cData.name .. "]", pCol, " " .. tostring(msg), col or Color(238, 243, 252))
            end
        end
    end

    local function LogClanAction(cid, text, silent)
        local c = math.floor(SafeNum(cid, 0))
        if c <= 0 then return end
        sql.Query(string.format("INSERT INTO clans_logs (cid, log, date) VALUES (%d, %s, %s)", c, sql.SQLStr(tostring(text)), sql.SQLStr(os.date("%d.%m.%Y %H:%M"))))
        if not silent then ClanChatNotify(c, text, Color(255, 190, 40)) end
    end

    -- Инициализация и безопасная авто-миграция SQLite (сохраняет все существующие кланы!)
    local function EnsureColumn(tbl, col, colDef)
        local info = sql.Query("PRAGMA table_info(" .. tbl .. ")")
        if type(info) == "table" then
            for _, v in ipairs(info) do if v.name == col then return end end
        end
        sql.Query("ALTER TABLE " .. tbl .. " ADD COLUMN " .. col .. " " .. colDef)
    end

    local function InitClanDB()
        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_list (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT, balance INTEGER DEFAULT 0, salary INTEGER DEFAULT 0,
                interval INTEGER DEFAULT 3600, last_pay INTEGER DEFAULT 0,
                exit_fee INTEGER DEFAULT 0, entry_fee INTEGER DEFAULT 0,
                leader_sid TEXT, description TEXT, clan_color TEXT DEFAULT '0 234 255'
            );
        ]])
        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_members (
                sid TEXT PRIMARY KEY, cid INTEGER, rank TEXT, rating INTEGER DEFAULT 0,
                contribution INTEGER DEFAULT 0, joined_date TEXT, characteristic TEXT,
                status TEXT, is_deputy INTEGER DEFAULT 0, deputy_perms TEXT,
                last_name TEXT DEFAULT 'Неизвестно'
            );
        ]])
        sql.Query("CREATE TABLE IF NOT EXISTS clans_logs (id INTEGER PRIMARY KEY AUTOINCREMENT, cid INTEGER, log TEXT, date TEXT);")
        sql.Query("CREATE TABLE IF NOT EXISTS clans_custom_ranks (id INTEGER PRIMARY KEY AUTOINCREMENT, cid INTEGER, name TEXT, priority INTEGER DEFAULT 10, color TEXT DEFAULT '0 234 255', perms TEXT DEFAULT '');")
        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_wars (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                cid_a INTEGER, cid_b INTEGER, name_a TEXT, name_b TEXT,
                score_a INTEGER DEFAULT 0, score_b INTEGER DEFAULT 0,
                prize INTEGER DEFAULT 0, reason TEXT, status TEXT DEFAULT 'active',
                start_time INTEGER, end_time INTEGER
            );
        ]])
        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_quests (
                cid INTEGER PRIMARY KEY,
                q_kills INTEGER DEFAULT 0, q_deposit INTEGER DEFAULT 0, q_online INTEGER DEFAULT 0, q_npcs INTEGER DEFAULT 0,
                claimed_mask INTEGER DEFAULT 0, reset_day TEXT
            );
        ]])
        sql.Query("CREATE TABLE IF NOT EXISTS clans_sys_config (key TEXT PRIMARY KEY, val TEXT);")

        -- Мягкие миграции для старых баз
        EnsureColumn("clans_list", "entry_fee",     "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "clan_color",    "TEXT DEFAULT '0 234 255'")
        EnsureColumn("clans_list", "tag",           "TEXT DEFAULT ''")
        EnsureColumn("clans_list", "motd",          "TEXT DEFAULT ''")
        EnsureColumn("clans_list", "level",         "INTEGER DEFAULT 1")
        EnsureColumn("clans_list", "xp",            "INTEGER DEFAULT 0")
        EnsureColumn("clans_quests", "q_npcs",       "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "wins",          "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "losses",        "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "kills",         "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "friendly_fire", "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "open_join",     "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "perk_slots",    "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "perk_armor",    "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "perk_hp",       "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "perk_speed",    "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "ally_cid",      "INTEGER DEFAULT 0")
        EnsureColumn("clans_list", "base_map",      "TEXT DEFAULT ''")
        EnsureColumn("clans_list", "base_x",        "REAL DEFAULT 0")
        EnsureColumn("clans_list", "base_y",        "REAL DEFAULT 0")
        EnsureColumn("clans_list", "base_z",        "REAL DEFAULT 0")

        EnsureColumn("clans_members", "last_name",  "TEXT DEFAULT 'Неизвестно'")
        EnsureColumn("clans_members", "kills",         "INTEGER DEFAULT 0")
        EnsureColumn("clans_members", "deaths",        "INTEGER DEFAULT 0")
        EnsureColumn("clans_members", "rank_id",       "INTEGER DEFAULT 0")
        EnsureColumn("clans_members", "activity_mins", "INTEGER DEFAULT 0")

        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_ally_requests (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                from_cid INTEGER NOT NULL,
                from_name TEXT NOT NULL,
                to_cid INTEGER NOT NULL,
                created_at INTEGER NOT NULL DEFAULT 0
            );
        ]])
        sql.Query([[
            CREATE TABLE IF NOT EXISTS clans_notifications (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                cid INTEGER NOT NULL,
                ntype TEXT NOT NULL DEFAULT 'info',
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                created_at INTEGER NOT NULL DEFAULT 0,
                is_read INTEGER NOT NULL DEFAULT 0
            );
        ]])

        -- Загрузка глобальных настроек Дедушки
        local rows = sql.Query("SELECT key, val FROM clans_sys_config")
        if type(rows) == "table" then
            for _, r in ipairs(rows) do
                local sc = SYS_CFG_SCHEMA[r.key]
                if sc then SYS_CFG[r.key] = math.Clamp(math.floor(SafeNum(r.val, SYS_CFG[r.key])), sc.min, sc.max) end
            end
        end
    end
    local ClanAllyCache = {}
    local ClanFFCache   = {}

    local function RefreshClanFastCache()
        ClanAllyCache = {}
        ClanFFCache   = {}
        local rows = sql.Query("SELECT id, ally_cid, friendly_fire FROM clans_list")
        if type(rows) == "table" then
            for i = 1, #rows do
                local id = math.floor(SafeNum(rows[i].id, 0))
                if id > 0 then
                    ClanAllyCache[id] = math.floor(SafeNum(rows[i].ally_cid, 0))
                    ClanFFCache[id]   = math.floor(SafeNum(rows[i].friendly_fire, 0))
                end
            end
        end
    end

    local function AddClanNotification(cid, ntype, title, body, notifyOnline)
        cid = math.floor(SafeNum(cid, 0))
        if cid <= 0 then return end
        sql.Query(string.format(
            "INSERT INTO clans_notifications (cid, ntype, title, body, created_at, is_read) VALUES (%d, %s, %s, %s, %d, 0)",
            cid, sql.SQLStr(tostring(ntype or "info")), sql.SQLStr(tostring(title or "Уведомление")), sql.SQLStr(tostring(body or "")), os.time()
        ))
        -- Оставляем последние 40 уведомлений на клан, чтобы БД не разрасталась
        sql.Query("DELETE FROM clans_notifications WHERE cid = " .. cid .. " AND id NOT IN (SELECT id FROM clans_notifications WHERE cid = " .. cid .. " ORDER BY id DESC LIMIT 40)")
        if notifyOnline then
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:GetNWInt("CLN_ID", 0) == cid then
                    p:ChatPrint("[Клан | " .. tostring(title) .. "] " .. tostring(body))
                end
            end
        end
    end

    InitClanDB()
    RefreshClanFastCache()
    hook.Add("Initialize", "CLN_InitDB_V5", function()
        InitClanDB()
        RefreshClanFastCache()
    end)

    -- Проверка прав игрока внутри клана (Лидер, Заместитель ИЛИ кастомный ранг!)
    local function GetMemberFullRecord(ply)
        if not IsValid(ply) then return nil end
        local sid = sql.SQLStr(ply:SteamID())
        return sql.QueryRow("SELECT m.*, g.name AS cname, g.leader_sid, g.balance, g.level, g.xp, g.tag, g.clan_color, g.perk_slots, g.perk_armor, g.perk_hp, g.perk_speed, g.friendly_fire, g.ally_cid, g.base_map, g.base_x, g.base_y, g.base_z FROM clans_members m JOIN clans_list g ON m.cid = g.id WHERE m.sid = " .. sid)
    end

    local function HasClanPerm(rec, ply, perm)
        if not rec or not IsValid(ply) then return false end
        if rec.leader_sid == ply:SteamID() then return true end
        if SafeNum(rec.is_deputy, 0) == 1 and string.find(rec.deputy_perms or "", perm, 1, true) then return true end
        local rid = math.floor(SafeNum(rec.rank_id, 0))
        if rid > 0 then
            local rPerms = sql.QueryValue("SELECT perms FROM clans_custom_ranks WHERE id = " .. rid .. " AND cid = " .. math.floor(SafeNum(rec.cid, 0)))
            if type(rPerms) == "string" and string.find(rPerms, perm, 1, true) then return true end
        end
        return false
    end

    local function GetClanMaxMembers(cRow)
        return SafeNum(SYS_CFG.base_max_members, 12) + SafeNum(cRow and cRow.perk_slots, 0) * 5
    end

    -- Начисление опыта клану и авто-повышение уровня!
    local function AddClanXP(cid, rawXP, reason)
        local c = math.floor(SafeNum(cid, 0))
        if c <= 0 then return end
        local globPct = (_G.Ironclad and _G.Ironclad.Settings and tonumber(_G.Ironclad.Settings.clan_xp_pct)) or 100
        local mult = (SafeNum(SYS_CFG.xp_multiplier, 100) / 100) * (math.Clamp(globPct, 10, 500) / 100)
        local gain = math.max(1, math.floor(SafeNum(rawXP, 0) * mult))
        local row = sql.QueryRow("SELECT name, level, xp FROM clans_list WHERE id = " .. c)
        if not row then return end

        local lvl = math.Clamp(math.floor(SafeNum(row.level, 1)), 1, 100)
        if lvl >= 100 then
            sql.Query(string.format("UPDATE clans_list SET level = 100, xp = 0 WHERE id = %d", c))
            return
        end
        local xp  = SafeNum(row.xp, 0) + gain
        local leveledUp = false
        while lvl < 100 do
            local need = GetXPForNextLevel(lvl)
            if need <= 0 or xp < need then break end
            xp = xp - need
            lvl = lvl + 1
            leveledUp = true
        end
        if lvl >= 100 then lvl = 100; xp = 0 end
        sql.Query(string.format("UPDATE clans_list SET level = %d, xp = %d WHERE id = %d", lvl, xp, c))
        if leveledUp then
            LogClanAction(c, "Клан достиг " .. lvl .. " уровня! Открыты новые возможности.")
            SendClanBanner(c, "НОВЫЙ УРОВЕНЬ КЛАНА!", row.name .. " достиг " .. lvl .. " уровня!", Color(0, 255, 160))
        end
    end

    -- Ежедневные квесты клана
    local function GetOrResetClanQuests(cid)
        local c = math.floor(SafeNum(cid, 0))
        local today = os.date("%Y-%m-%d")
        local q = sql.QueryRow("SELECT * FROM clans_quests WHERE cid = " .. c)
        if not q or q.reset_day ~= today then
            sql.Query(string.format("REPLACE INTO clans_quests (cid, q_kills, q_deposit, q_online, q_npcs, claimed_mask, reset_day) VALUES (%d, 0, 0, 0, 0, 0, %s)", c, sql.SQLStr(today)))
            q = { cid = c, q_kills = 0, q_deposit = 0, q_online = 0, q_npcs = 0, claimed_mask = 0, reset_day = today }
        end
        return q
    end

    local function ProgressClanQuest(cid, field, amount)
        local c = math.floor(SafeNum(cid, 0))
        if c <= 0 then return end
        GetOrResetClanQuests(c)
        if field == "q_kills" or field == "q_deposit" or field == "q_online" or field == "q_npcs" then
            local delta = math.floor(SafeNum(amount, 1))
            sql.Query(string.format("UPDATE clans_quests SET %s = MAX(0, %s + (%d)) WHERE cid = %d", field, field, delta, c))
        end
    end

    -- Обновление NW-переменных для 3D2D ESP (Zero-Leak)
    local function CLN_UpdateNW(ply)
        if not IsValid(ply) then return end
        local row = GetMemberFullRecord(ply)
        if row then
            ply:SetNWInt("CLN_ID", math.floor(SafeNum(row.cid, 0)))
            ply:SetNWString("CLN_Name", tostring(row.cname or ""))
            ply:SetNWString("CLN_Tag", tostring(row.tag or ""))
            ply:SetNWInt("CLN_Level", math.floor(SafeNum(row.level, 1)))
            ply:SetNWString("CLN_Rank", tostring(row.rank or "Боец"))
            local col = string.Explode(" ", row.clan_color or "0 234 255")
            ply:SetNWVector("CLN_Color", Vector(SafeNum(col[1], 0), SafeNum(col[2], 234), SafeNum(col[3], 255)))
        else
            ply:SetNWInt("CLN_ID", 0)
            ply:SetNWString("CLN_Name", "")
            ply:SetNWString("CLN_Tag", "")
            ply:SetNWInt("CLN_Level", 0)
            ply:SetNWString("CLN_Rank", "")
        end
    end

    local function CLN_UpdateAllInClan(cid)
        local c = math.floor(SafeNum(cid, 0))
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:GetNWInt("CLN_ID", 0) == c then CLN_UpdateNW(p) end
        end
    end

    -- Активная война клана + синхронизация HUD табло войны
    local function GetActiveWarForClan(cid)
        local c = math.floor(SafeNum(cid, 0))
        if c <= 0 then return nil end
        return sql.QueryRow(string.format("SELECT * FROM clans_wars WHERE status = 'active' AND (cid_a = %d OR cid_b = %d) ORDER BY id DESC LIMIT 1", c, c))
    end

    local function SyncWarHUDToClan(cid)
        local c = math.floor(SafeNum(cid, 0))
        local war = GetActiveWarForClan(c)
        local rec = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:GetNWInt("CLN_ID", 0) == c then table.insert(rec, p) end
        end
        if #rec == 0 then return end
        net.Start("CLN_WarHUD")
        if war then
            net.WriteBool(true)
            net.WriteString(tostring(war.name_a or "?"))
            net.WriteString(tostring(war.name_b or "?"))
            net.WriteInt(SafeNum(war.score_a, 0), 32)
            net.WriteInt(SafeNum(war.score_b, 0), 32)
            net.WriteInt(math.max(0, SafeNum(war.end_time, 0) - os.time()), 32)
        else
            net.WriteBool(false)
        end
        net.Send(rec)
    end

    local function FinishClanWar(warRow, forced)
        if not warRow then return end
        local wid = math.floor(SafeNum(warRow.id, 0))
        local sa, sb = SafeNum(warRow.score_a, 0), SafeNum(warRow.score_b, 0)
        local ca, cb = math.floor(SafeNum(warRow.cid_a, 0)), math.floor(SafeNum(warRow.cid_b, 0))
        local prize = math.max(0, SafeNum(warRow.prize, 0))
        sql.Query("UPDATE clans_wars SET status = 'finished' WHERE id = " .. wid)

        local cdSec = SafeNum(SYS_CFG.war_cooldown_min, 15) * 60
        ClanWarCooldowns[ca], ClanWarCooldowns[cb] = os.time() + cdSec, os.time() + cdSec

        if sa > sb then
            sql.Query("UPDATE clans_list SET wins = wins + 1, balance = balance + " .. prize .. " WHERE id = " .. ca)
            sql.Query("UPDATE clans_list SET losses = losses + 1 WHERE id = " .. cb)
            AddClanXP(ca, 350, "Победа в войне")
            SendClanBanner("ALL", "ПОБЕДА В КЛАНОВОЙ ВОЙНЕ!", string.format("%s победил %s (%d : %d)! Приз: %d %s", warRow.name_a, warRow.name_b, sa, sb, prize, CFG.Currency), Color(0, 255, 160))
        elseif sb > sa then
            sql.Query("UPDATE clans_list SET wins = wins + 1, balance = balance + " .. prize .. " WHERE id = " .. cb)
            sql.Query("UPDATE clans_list SET losses = losses + 1 WHERE id = " .. ca)
            AddClanXP(cb, 350, "Победа в войне")
            SendClanBanner("ALL", "ПОБЕДА В КЛАНОВОЙ ВОЙНЕ!", string.format("%s победил %s (%d : %d)! Приз: %d %s", warRow.name_b, warRow.name_a, sb, sa, prize, CFG.Currency), Color(0, 255, 160))
        else
            -- Ничья: возвращаем по половине приза
            local half = math.floor(prize / 2)
            if half > 0 then
                sql.Query("UPDATE clans_list SET balance = balance + " .. half .. " WHERE id = " .. ca)
                sql.Query("UPDATE clans_list SET balance = balance + " .. half .. " WHERE id = " .. cb)
            end
            SendClanBanner("ALL", "НИЧЬЯ В КЛАНОВОЙ ВОЙНЕ!", string.format("%s и %s завершили войну со счетом %d : %d!", warRow.name_a, warRow.name_b, sa, sb), Color(255, 182, 24))
        end
        SyncWarHUDToClan(ca)
        SyncWarHUDToClan(cb)
    end

    -- Интеграция с пазл-шиной Ironclad V100.0 (нулевые самосрабатывания!)
    local function RegisterWithIronclad(IC)
        if type(IC) ~= "table" then return end
        if IC.RegisterNetChannel then
            IC.RegisterNetChannel("CLN_Menu", { large = true })
            IC.RegisterNetChannel("CLN_Action", {})
            IC.RegisterNetChannel("CLN_SendClanRoster", { large = true })
        end
        if IC.RegisterModule then
            IC.RegisterModule({
                id = "clans_elite",
                name = "Клановая Система Elite V5.0",
                version = "5.0",
                author = "Дедушка",
                category = "Игровые модули",
                description = "Кланы, войны, альянсы, кастомные ранги, перки, квесты и интеграция PS1.",
                getStatus = function()
                    local cnt = SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_list"), 0)
                    local wars = SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_wars WHERE status = 'active'"), 0)
                    return "ONLINE", string.format("Кланов: %d | Активных войн: %d", cnt, wars)
                end
            })
        end
    end
    if _G.Ironclad then RegisterWithIronclad(_G.Ironclad) end
    hook.Add("Ironclad_CoreReady", "CLN_PlugIntoIronclad", RegisterWithIronclad)

    -- ========================================================================
    -- СЕРВЕРНАЯ СИНХРОНИЗАЦИЯ, ТАЙМЕРЫ, БОЕВЫЕ ХУКИ И ZERO-TRUST ПРИЕМНИК
    -- ========================================================================
    local function IsLeaderAllowed(ply)
        if not IsValid(ply) then return false end
        if IsDedushka(ply) then return true end
        if SafeNum(SYS_CFG.require_license, 1) == 0 then return true end
        return (ply.PS_HasItem and ply:PS_HasItem(CFG.ItemLeaderID)) or (ply.PS_Items and ply.PS_Items[CFG.ItemLeaderID])
    end

    local function OpenClanMenu(ply)
        if not IsValid(ply) then return end
        local sid = sql.SQLStr(ply:SteamID())
        local data = sql.QueryRow("SELECT m.*, g.name, g.tag, g.motd, g.balance, g.salary, g.interval, g.exit_fee, g.entry_fee, g.leader_sid, g.description, g.clan_color, g.level, g.xp, g.wins, g.losses, g.kills AS clan_kills, g.friendly_fire, g.open_join, g.perk_slots, g.perk_armor, g.perk_hp, g.perk_speed, g.ally_cid, g.base_map FROM clans_members m JOIN clans_list g ON m.cid = g.id WHERE m.sid = " .. sid)

        local allClansRaw = sql.Query("SELECT g.id, g.name, g.tag, g.clan_color, g.description, g.level, g.xp, g.wins, g.losses, g.kills, g.balance, g.open_join, g.entry_fee, (SELECT COUNT(*) FROM clans_members WHERE cid = g.id) AS mcount FROM clans_list g ORDER BY g.level DESC, g.wins DESC, g.kills DESC LIMIT 50") or {}
        local topKills    = sql.Query("SELECT m.last_name, m.kills, m.deaths, g.name AS cname, g.tag, g.clan_color FROM clans_members m JOIN clans_list g ON m.cid = g.id ORDER BY m.kills DESC LIMIT 20") or {}
        local topDonate   = sql.Query("SELECT m.last_name, m.contribution, g.name AS cname, g.tag, g.clan_color FROM clans_members m JOIN clans_list g ON m.cid = g.id WHERE m.contribution > 0 ORDER BY m.contribution DESC LIMIT 20") or {}
        local topActivity = sql.Query("SELECT m.last_name, m.activity_mins, g.name AS cname, g.tag, g.clan_color FROM clans_members m JOIN clans_list g ON m.cid = g.id ORDER BY m.activity_mins DESC LIMIT 20") or {}

        local payload = {
            inClan     = (data ~= nil),
            canCreate  = IsLeaderAllowed(ply),
            createCost = SafeNum(SYS_CFG.create_cost, 0),
            reqLicense = SafeNum(SYS_CFG.require_license, 1) == 1,
            isSuper    = IsDedushka(ply),
            allClans    = allClansRaw,
            topKills    = topKills,
            topDonate   = topDonate,
            topActivity = topActivity,
            sysCfg      = SYS_CFG
        }

        if data then
            local cid = math.floor(SafeNum(data.cid, 0))
            payload.clan        = data
            payload.maxMembers  = GetClanMaxMembers(data)
            payload.nextLvlXP   = GetXPForNextLevel(data.level)
            payload.roster      = sql.Query("SELECT sid, rank, rank_id, rating, contribution, kills, deaths, joined_date, characteristic, status, is_deputy, deputy_perms, last_name FROM clans_members WHERE cid = " .. cid .. " ORDER BY contribution DESC") or {}
            payload.customRanks = sql.Query("SELECT * FROM clans_custom_ranks WHERE cid = " .. cid .. " ORDER BY priority DESC") or {}
            payload.logs        = sql.Query("SELECT log, date FROM clans_logs WHERE cid = " .. cid .. " ORDER BY id DESC LIMIT 25") or {}
            payload.quests      = GetOrResetClanQuests(cid)
            payload.activeWar   = GetActiveWarForClan(cid)
            local inc = ActiveWarChallenges[cid]
            if inc and inc.expires > os.time() then payload.incomingWar = inc else ActiveWarChallenges[cid] = nil end
            if SafeNum(data.ally_cid, 0) > 0 then
                payload.allyName = sql.QueryValue("SELECT name FROM clans_list WHERE id = " .. math.floor(SafeNum(data.ally_cid, 0))) or ""
            end
            payload.allyRequests  = sql.Query("SELECT id, from_cid, from_name, created_at FROM clans_ally_requests WHERE to_cid = " .. cid .. " ORDER BY id DESC LIMIT 10") or {}
            payload.notifications = sql.Query("SELECT id, ntype, title, body, created_at, is_read FROM clans_notifications WHERE cid = " .. cid .. " ORDER BY id DESC LIMIT 25") or {}
            payload.unreadNotifs  = math.floor(SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_notifications WHERE cid = " .. cid .. " AND is_read = 0"), 0)) + #(payload.allyRequests or {})
        end

        if payload.isSuper then
            local onP = {}
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) then table.insert(onP, { nick = p:Nick(), sid = p:SteamID(), cid = p:GetNWInt("CLN_ID", 0), cname = p:GetNWString("CLN_Name", "") }) end
            end
            payload.onlinePlayers = onP
            payload.activeWarsAll = sql.Query("SELECT * FROM clans_wars WHERE status = 'active' ORDER BY id DESC LIMIT 15") or {}
        end

        local comp = util.Compress(util.TableToJSON(payload) or "")
        if not comp or #comp > 64000 then return end
        net.Start("CLN_Menu")
        net.WriteUInt(#comp, 32)
        net.WriteData(comp, #comp)
        net.Send(ply)
    end

    local function ForceRefresh(ply) OpenClanMenu(ply) end

    hook.Add("PlayerInitialSpawn", "CLN_V5_JoinSync", function(ply)
        timer.Simple(2, function()
            if not IsValid(ply) then return end
            sql.Query("UPDATE clans_members SET last_name = " .. sql.SQLStr(ply:Nick()) .. " WHERE sid = " .. sql.SQLStr(ply:SteamID()))
            CLN_UpdateNW(ply)
            local cid = ply:GetNWInt("CLN_ID", 0)
            if cid > 0 then
                SyncWarHUDToClan(cid)
                local motd = sql.QueryValue("SELECT motd FROM clans_list WHERE id = " .. cid)
                if motd and motd ~= "" then SysNotify(ply, "Сообщение дня клана: " .. motd, Color(0, 234, 255)) end

                -- Спустя 8 секунд после захода уведомляем лидера/участников о заявках на союз и непрочитанных уведомлениях!
                timer.Simple(6, function()
                    if not IsValid(ply) then return end
                    local leaderSid = sql.QueryValue("SELECT leader_sid FROM clans_list WHERE id = " .. cid)
                    local isLdr = (leaderSid == ply:SteamID())
                    local reqs = sql.Query("SELECT from_name FROM clans_ally_requests WHERE to_cid = " .. cid) or {}
                    if isLdr and #reqs > 0 then
                        SysNotify(ply, string.format("Входящие предложения союза (%d шт., от '%s')! Откройте !клан -> УВЕДОМЛЕНИЯ для подтверждения.", #reqs, tostring(reqs[1].from_name)), Color(255, 198, 48))
                    end
                    local unrd = math.floor(SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_notifications WHERE cid = " .. cid .. " AND is_read = 0"), 0))
                    if unrd > 0 then
                        SysNotify(ply, string.format("У вашего клана %d новых уведомлений (войны / союзы / события). Откройте !клан -> УВЕДОМЛЕНИЯ.", unrd), Color(0, 234, 255))
                    end
                end)
            end
        end)
    end)

    -- Применение перков клана при спавне (если Дедушка разрешил перки)
    hook.Add("PlayerSpawn", "CLN_V5_ApplyPerks", function(ply)
        timer.Simple(0.25, function()
            if not IsValid(ply) or not ply:Alive() or SafeNum(SYS_CFG.perks_enabled, 1) ~= 1 then return end
            local cid = ply:GetNWInt("CLN_ID", 0)
            if cid <= 0 then return end
            local c = sql.QueryRow("SELECT perk_armor, perk_hp, perk_speed FROM clans_list WHERE id = " .. cid)
            if not c then return end
            local pArm = math.Clamp(SafeNum(c.perk_armor, 0), 0, 4)
            local pHP  = math.Clamp(SafeNum(c.perk_hp, 0), 0, 4)
            local pSpd = math.Clamp(SafeNum(c.perk_speed, 0), 0, 3)
            if pArm > 0 then ply:SetArmor(math.max(ply:Armor(), pArm * 10)) end
            if pHP > 0 then
                local bonus = pHP * 8
                ply:SetMaxHealth(100 + bonus)
                ply:SetHealth(100 + bonus)
            end
            if pSpd > 0 then
                local mult = 1 + (pSpd * 0.04)
                ply:SetRunSpeed(ply:GetRunSpeed() * mult)
            end
        end)
    end)

    -- Контроль Friendly Fire и урона между союзниками (0 SQL-запросов на выстрел - RAM-кэш!)
    hook.Add("PlayerShouldTakeDamage", "CLN_V5_FriendlyFireGuard", function(victim, attacker)
        if not IsValid(victim) or not IsValid(attacker) or not attacker:IsPlayer() or victim == attacker then return end
        local cidV, cidA = victim:GetNWInt("CLN_ID", 0), attacker:GetNWInt("CLN_ID", 0)
        if cidV <= 0 or cidA <= 0 then return end

        local function WarnFF(ply, msg)
            local now = CurTime()
            if (ply._clnFFWarn or 0) < now then
                ply._clnFFWarn = now + 4
                ply:ChatPrint("[Кланы] " .. msg)
            end
        end

        if cidV == cidA then
            local ffMode = SafeNum(SYS_CFG.ff_override, 0)
            if ffMode == 1 then return end
            if ffMode == 2 then WarnFF(attacker, "Огонь по соклановцам отключён на сервере."); return false end
            if (ClanFFCache[cidV] or 0) == 0 then
                WarnFF(attacker, "В вашем клане отключён Friendly Fire (огонь по своим).")
                return false
            end
        else
            -- Проверка альянса + глобальная галочка Дедушки «Урон между союзными кланами»
            local isAllied = (ClanAllyCache[cidV] == cidA) or (ClanAllyCache[cidA] == cidV)
            if isAllied and SafeNum(SYS_CFG.ally_damage, 0) == 0 then
                WarnFF(attacker, "Вы в союзе с кланом этого игрока (урон между союзниками отключён).")
                return false
            end
        end
    end)

    -- Дублирующий щит Friendly Fire в EntityTakeDamage (взрывы, гранаты, TFA-снаряды, пропы, авто)
    hook.Add("EntityTakeDamage", "CLN_V5_FriendlyFireDmgGuard", function(victim, dmginfo)
        if not IsValid(victim) or not victim:IsPlayer() or not dmginfo then return end
        local att = dmginfo:GetAttacker()
        if IsValid(att) and not att:IsPlayer() then
            if att.GetOwner and IsValid(att:GetOwner()) and att:GetOwner():IsPlayer() then
                att = att:GetOwner()
            elseif att.CPPIGetOwner and IsValid(att:CPPIGetOwner()) and att:CPPIGetOwner():IsPlayer() then
                att = att:CPPIGetOwner()
            elseif att.GetDriver and IsValid(att:GetDriver()) and att:GetDriver():IsPlayer() then
                att = att:GetDriver()
            end
        end
        if not IsValid(att) or not att:IsPlayer() or att == victim then return end
        local cidV, cidA = victim:GetNWInt("CLN_ID", 0), att:GetNWInt("CLN_ID", 0)
        if cidV <= 0 or cidA <= 0 then return end

        local blockMsg = nil
        if cidV == cidA then
            local ffMode = SafeNum(SYS_CFG.ff_override, 0)
            if ffMode == 1 then return end
            if ffMode == 2 then
                blockMsg = "Огонь по соклановцам отключён на сервере."
            elseif (ClanFFCache[cidV] or 0) == 0 then
                blockMsg = "В вашем клане отключён Friendly Fire (огонь по своим)."
            end
        else
            local isAllied = (ClanAllyCache[cidV] == cidA) or (ClanAllyCache[cidA] == cidV)
            if isAllied and SafeNum(SYS_CFG.ally_damage, 0) == 0 then
                blockMsg = "Вы в союзе с кланом этого игрока (урон между союзниками отключён)."
            end
        end

        if blockMsg then
            local now = CurTime()
            if (att._clnFFWarn or 0) < now then
                att._clnFFWarn = now + 4
                att:ChatPrint("[Кланы] " .. blockMsg)
            end
            dmginfo:SetDamage(0)
            return true
        end
    end)

    -- Убийства, очки войны, опыт клана и прогресс ежедневного квеста
    local ClanKillAntiFarm = {}
    hook.Add("PlayerDeath", "CLN_V5_CombatAndWars", function(victim, _, attacker)
        if not IsValid(victim) or not IsValid(attacker) or not attacker:IsPlayer() or victim == attacker then return end
        local cidA, cidV = attacker:GetNWInt("CLN_ID", 0), victim:GetNWInt("CLN_ID", 0)
        if cidA > 0 and cidA ~= cidV then
            -- Анти-фарм одного и того же игрока чаще 1 раза в 25 секунд
            local fk = attacker:SteamID() .. "_" .. victim:SteamID()
            local now = CurTime()
            if (ClanKillAntiFarm[fk] or 0) > now then return end
            ClanKillAntiFarm[fk] = now + 25

            sql.Query("UPDATE clans_members SET kills = kills + 1 WHERE sid = " .. sql.SQLStr(attacker:SteamID()))
            sql.Query("UPDATE clans_list SET kills = kills + 1 WHERE id = " .. cidA)
            AddClanXP(cidA, 25, "Убийство игрока")
            ProgressClanQuest(cidA, "q_kills", 1)

            if cidV > 0 then
                sql.Query("UPDATE clans_members SET deaths = deaths + 1 WHERE sid = " .. sql.SQLStr(victim:SteamID()))
                local war = GetActiveWarForClan(cidA)
                if war then
                    local ca, cb = math.floor(SafeNum(war.cid_a, 0)), math.floor(SafeNum(war.cid_b, 0))
                    if (ca == cidA and cb == cidV) then
                        sql.Query("UPDATE clans_wars SET score_a = score_a + 1 WHERE id = " .. math.floor(SafeNum(war.id, 0)))
                        AddClanXP(cidA, 25, "Убийство в войне")
                        SyncWarHUDToClan(ca) SyncWarHUDToClan(cb)
                    elseif (cb == cidA and ca == cidV) then
                        sql.Query("UPDATE clans_wars SET score_b = score_b + 1 WHERE id = " .. math.floor(SafeNum(war.id, 0)))
                        AddClanXP(cidA, 25, "Убийство в войне")
                        SyncWarHUDToClan(ca) SyncWarHUDToClan(cb)
                    end
                end
            end
        end
    end)

    hook.Add("OnNPCKilled", "CLN_V6_NPCQuestProgress", function(npc, attacker)
        if not IsValid(attacker) or not attacker:IsPlayer() then return end
        local cidA = attacker:GetNWInt("CLN_ID", 0)
        if cidA > 0 then
            AddClanXP(cidA, 3, "Уничтожение NPC")
            ProgressClanQuest(cidA, "q_npcs", 1)
        end
    end)

    -- Единый оптимизированный таймер: Дивиденды + Онлайн-XP/Квесты + Завершение войн по времени
    timer.Create("CLN_V5_MasterTicker", 60, 0, function()
        local now = os.time()
        -- 1. Проверка завершения войн
        local activeWars = sql.Query("SELECT * FROM clans_wars WHERE status = 'active'")
        if type(activeWars) == "table" then
            for _, w in ipairs(activeWars) do
                if SafeNum(w.end_time, 0) <= now then FinishClanWar(w, false) end
            end
        end

        -- 2. Онлайн-игроки по кланам + учёт активности (activity_mins) для Топа актива!
        local onlineByClan = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local cid = p:GetNWInt("CLN_ID", 0)
                if cid > 0 then
                    sql.Query("UPDATE clans_members SET activity_mins = activity_mins + 1 WHERE sid = " .. sql.SQLStr(p:SteamID()))
                end
                if cid > 0 then
                    onlineByClan[cid] = onlineByClan[cid] or {}
                    table.insert(onlineByClan[cid], p)
                end
            end
        end

        local clans = sql.Query("SELECT id, salary, interval, last_pay, balance FROM clans_list")
        if type(clans) ~= "table" then return end
        for _, cl in ipairs(clans) do
            local cid = math.floor(SafeNum(cl.id, 0))
            local mems = onlineByClan[cid]
            if mems and #mems > 0 then
                -- Онлайн квест и опыт (1 минута за каждого бойца)
                ProgressClanQuest(cid, "q_online", #mems)
                if #mems >= 2 then AddClanXP(cid, 5, "Онлайн клана") end

                local sal = SafeNum(cl.salary, 0)
                local interv = math.max(60, SafeNum(cl.interval, 3600))
                local last = SafeNum(cl.last_pay, 0)
                local bal = SafeNum(cl.balance, 0)
                if sal > 0 and (now - last) >= interv then
                    local cost = sal * #mems
                    if bal >= cost then
                        sql.Query(string.format("UPDATE clans_list SET balance = balance - %d, last_pay = %d WHERE id = %d", cost, now, cid))
                        for _, p in ipairs(mems) do
                            if p.PS_GivePoints then p:PS_GivePoints(sal) end
                            SysNotify(p, "Дивиденды клана: +" .. sal .. " " .. CFG.Currency, Color(0, 255, 160))
                        end
                    else
                        sql.Query(string.format("UPDATE clans_list SET last_pay = %d WHERE id = %d", now, cid))
                        ClanChatNotify(cid, "В казне недостаточно средств для выплаты дивидендов!", Color(255, 68, 88))
                    end
                end
            end
        end
    end)

    -- Запрос состава чужого клана (Zero-Trust)
    net.Receive("CLN_ReqClanRoster", function(len, ply)
        if not IsValid(ply) then return end
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["CLN_Roster"] or 0) > now then return end
        ply._ironcladNetCD["CLN_Roster"] = now + 0.5

        local targetCid = math.floor(SafeNum(net.ReadInt(32), 0))
        if targetCid <= 0 then return end
        local cName = sql.QueryValue("SELECT name FROM clans_list WHERE id = " .. targetCid)
        if not cName then return end
        local members = sql.Query("SELECT m.sid, m.rank, m.last_name, m.is_deputy, m.contribution, m.kills, g.leader_sid FROM clans_members m JOIN clans_list g ON m.cid = g.id WHERE m.cid = " .. targetCid .. " ORDER BY m.contribution DESC") or {}

        local comp = util.Compress(util.TableToJSON({ name = cName, members = members }) or "")
        if not comp or #comp > 64000 then return end
        net.Start("CLN_SendClanRoster")
        net.WriteUInt(#comp, 32)
        net.WriteData(comp, #comp)
        net.Send(ply)
    end)

    -- Серверное хранилище реальных приглашений (100% защита от читерского accept_invite!)
    local PendingClanInvites = {}
    local ClanHopCooldowns   = {}
    local ClanExploitAlerts  = {}

    hook.Add("PlayerDisconnected", "CLN_SecCleanup", function(ply)
        if IsValid(ply) then
            PendingClanInvites[ply:SteamID()] = nil
        end
    end)

    -- Единый Zero-Trust обработчик всех действий (4 барьера безопасности!)
    net.Receive("CLN_Action", function(len, ply)
        if not IsValid(ply) then return end
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["CLN_Action"] or 0) > now then return end
        ply._ironcladNetCD["CLN_Action"] = now + 0.20

        local act = net.ReadString()
        local sidRaw = ply:SteamID()
        local sid = sql.SQLStr(sidRaw)
        local pClan = GetMemberFullRecord(ply)
        local myCid = pClan and math.floor(SafeNum(pClan.cid, 0)) or 0
        local isLeader = pClan and (pClan.leader_sid == sidRaw)

        if act == "refresh" then
            ForceRefresh(ply)

        elseif act == "create" then
            local name = string.sub(string.Trim(net.ReadString()), 1, CFG.MaxNameLen)
            local tag  = string.upper(string.sub(string.gsub(string.Trim(net.ReadString()), "[^%wА-Яа-яЁё_%-]", ""), 1, SafeNum(SYS_CFG.max_tag_len, 6)))
            if not IsLeaderAllowed(ply) then SysNotify(ply, "Нужна лицензия '" .. CFG.ItemLeaderID .. "' в PointShop 1!", Color(255, 68, 88)) return end
            if pClan then SysNotify(ply, "Вы уже состоите в клане!", Color(255, 68, 88)) return end
            if #name < CFG.MinNameLen then SysNotify(ply, "Название слишком короткое (мин. 3 символа)!", Color(255, 68, 88)) return end
            if sql.QueryValue("SELECT id FROM clans_list WHERE name = " .. sql.SQLStr(name)) then SysNotify(ply, "Клан с таким названием уже существует!", Color(255, 68, 88)) return end

            local cost = SafeNum(SYS_CFG.create_cost, 0)
            if cost > 0 and not IsDedushka(ply) then
                if not ply.PS_HasPoints or not ply:PS_HasPoints(cost) then SysNotify(ply, "Недостаточно поинтов! Нужно: " .. cost, Color(255, 68, 88)) return end
                ply:PS_TakePoints(cost)
            end

            sql.Begin()
                sql.Query(string.format("INSERT INTO clans_list (name, tag, balance, salary, interval, last_pay, exit_fee, entry_fee, leader_sid, description, clan_color, level, xp) VALUES (%s,%s,0,0,3600,0,0,0,%s,'','0 234 255',1,0)", sql.SQLStr(name), sql.SQLStr(tag), sid))
                local newCid = math.floor(SafeNum(sql.QueryValue("SELECT id FROM clans_list WHERE leader_sid = " .. sid .. " ORDER BY id DESC LIMIT 1"), 0))
                sql.Query(string.format("INSERT INTO clans_members (sid, cid, rank, rating, contribution, joined_date, characteristic, status, is_deputy, deputy_perms, last_name) VALUES (%s,%d,'Лидер',100,0,%s,'','',0,'',%s)", sid, newCid, sql.SQLStr(os.date("%d.%m.%Y")), sql.SQLStr(ply:Nick())))
            sql.Commit()
            LogClanAction(newCid, "Клан '" .. name .. "' основан игроком " .. ply:Nick() .. "!")
            SendClanBanner("ALL", "ОСНОВАН НОВЫЙ КЛАН!", ply:Nick() .. " основал клан " .. (tag ~= "" and ("[" .. tag .. "] ") or "") .. name, Color(0, 234, 255))
            CLN_UpdateNW(ply)
            ForceRefresh(ply)

        elseif act == "join_open" then
            if pClan then SysNotify(ply, "Вы уже состоите в клане!", Color(255, 68, 88)) return end
            if not IsDedushka(ply) and (ClanHopCooldowns[sidRaw] or 0) > now then
                SysNotify(ply, "Подождите " .. math.ceil(ClanHopCooldowns[sidRaw] - now) .. " сек. перед вступлением в другой клан!", Color(255, 182, 24))
                return
            end
            local targetCid = math.floor(SafeNum(net.ReadInt(32), 0))
            local cl = sql.QueryRow("SELECT * FROM clans_list WHERE id = " .. targetCid)
            if not cl or SafeNum(cl.open_join, 0) ~= 1 then SysNotify(ply, "Набор в этот клан закрыт (только по приглашению)!", Color(255, 68, 88)) return end
            local mCnt = SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_members WHERE cid = " .. targetCid), 0)
            if mCnt >= GetClanMaxMembers(cl) then SysNotify(ply, "В клане нет свободных мест!", Color(255, 68, 88)) return end
            local fee = math.max(0, SafeNum(cl.entry_fee, 0))
            if fee > 0 then
                if not ply.PS_HasPoints or not ply:PS_HasPoints(fee) then SysNotify(ply, "Недостаточно поинтов для входа! Нужно: " .. fee, Color(255, 68, 88)) return end
                ply:PS_TakePoints(fee)
                sql.Query("UPDATE clans_list SET balance = balance + " .. fee .. " WHERE id = " .. targetCid)
            end
            sql.Query(string.format("INSERT INTO clans_members (sid, cid, rank, rating, contribution, joined_date, characteristic, status, is_deputy, deputy_perms, last_name) VALUES (%s,%d,'Новобранец',0,0,%s,'','',0,'',%s)", sid, targetCid, sql.SQLStr(os.date("%d.%m.%Y")), sql.SQLStr(ply:Nick())))
            LogClanAction(targetCid, ply:Nick() .. " вступил в клан по открытому набору.")
            CLN_UpdateNW(ply) ForceRefresh(ply)

        elseif act == "invite" then
            if not pClan or not HasClanPerm(pClan, ply, "invite") then SysNotify(ply, "Нет прав на приглашение!", Color(255, 68, 88)) return end
            local target = net.ReadEntity()
            if not IsValid(target) or not target:IsPlayer() or target == ply then return end
            if sql.QueryValue("SELECT cid FROM clans_members WHERE sid = " .. sql.SQLStr(target:SteamID())) then SysNotify(ply, "Игрок уже в клане!", Color(255, 68, 88)) return end
            local mCnt = SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_members WHERE cid = " .. myCid), 0)
            if mCnt >= GetClanMaxMembers(pClan) then SysNotify(ply, "Достигнут лимит мест! Улучшите перк штата.", Color(255, 68, 88)) return end
            local fee = SafeNum(sql.QueryValue("SELECT entry_fee FROM clans_list WHERE id = " .. myCid), 0)
            local tSid = target:SteamID()
            PendingClanInvites[tSid] = PendingClanInvites[tSid] or {}
            PendingClanInvites[tSid][myCid] = { by = ply:Nick(), bySid = sidRaw, expires = CurTime() + 90 }
            net.Start("CLN_InviteRequest")
            net.WriteString(ply:Nick()) net.WriteInt(myCid, 32) net.WriteString(pClan.cname) net.WriteInt(fee, 32)
            net.Send(target)
            SysNotify(ply, "Приглашение отправлено игроку " .. target:Nick(), Color(0, 255, 160))

        elseif act == "accept_invite" then
            local cid = math.floor(SafeNum(net.ReadInt(32), 0))
            if cid <= 0 or pClan then return end

            -- ЖЁСТКАЯ СЕРВЕРНАЯ ПРОВЕРКА ПРИГЛАШЕНИЯ (ЗАКРЫВАЕТ ЭКСПЛОЙТ ВХОДА БЕЗ ИНВАЙТА!)
            local invTable = PendingClanInvites[sidRaw]
            local inv = invTable and invTable[cid]
            if not inv or CurTime() > (inv.expires or 0) then
                if invTable then invTable[cid] = nil end
                SysNotify(ply, "Приглашение недействительно или истекло!", Color(255, 68, 88))
                if (ClanExploitAlerts[sidRaw] or 0) < now then
                    ClanExploitAlerts[sidRaw] = now + 15
                    local alertMsg = string.format("[IRONCLAD SECURITY] ЭКСПЛОЙТ КЛАНОВ: %s (%s) попытался зайти в клан #%d БЕЗ приглашения!", ply:Nick(), sidRaw, cid)
                    ServerLog(alertMsg .. "\n")
                    for _, adm in ipairs(player.GetHumans()) do
                        if IsValid(adm) and (IsDedushka(adm) or adm:IsAdmin()) then
                            adm:ChatPrint(alertMsg)
                        end
                    end
                    hook.Run("SmartAC_Detection", ply, "ClanInviteExploit", "Поддельный accept_invite в клан #" .. cid)
                end
                return
            end
            -- Одноразовый токен приглашения: сразу сжигаем!
            invTable[cid] = nil

            local cl = sql.QueryRow("SELECT * FROM clans_list WHERE id = " .. cid)
            if not cl then return end
            local mCnt = SafeNum(sql.QueryValue("SELECT COUNT(*) FROM clans_members WHERE cid = " .. cid), 0)
            if mCnt >= GetClanMaxMembers(cl) then SysNotify(ply, "Клан переполнен!", Color(255, 68, 88)) return end
            local fee = math.max(0, SafeNum(cl.entry_fee, 0))
            if fee > 0 then
                if not ply.PS_HasPoints or not ply:PS_HasPoints(fee) then SysNotify(ply, "Недостаточно поинтов! Нужно: " .. fee, Color(255, 68, 88)) return end
                ply:PS_TakePoints(fee) sql.Query("UPDATE clans_list SET balance = balance + " .. fee .. " WHERE id = " .. cid)
            end
            sql.Query(string.format("INSERT INTO clans_members (sid, cid, rank, rating, contribution, joined_date, characteristic, status, is_deputy, deputy_perms, last_name) VALUES (%s,%d,'Новобранец',0,0,%s,'','',0,'',%s)", sid, cid, sql.SQLStr(os.date("%d.%m.%Y")), sql.SQLStr(ply:Nick())))
            LogClanAction(cid, ply:Nick() .. " вступил в клан!")
            CLN_UpdateNW(ply) SyncWarHUDToClan(cid) ForceRefresh(ply)

        elseif act == "kick" then
            if not pClan or not HasClanPerm(pClan, ply, "kick") then SysNotify(ply, "Нет прав на изгнание!", Color(255, 68, 88)) return end
            local tSid = string.Trim(net.ReadString())
            if tSid == pClan.leader_sid or tSid == sidRaw then return end
            if math.floor(SafeNum(sql.QueryValue("SELECT cid FROM clans_members WHERE sid = " .. sql.SQLStr(tSid)), 0)) == myCid then
                local nm = sql.QueryValue("SELECT last_name FROM clans_members WHERE sid = " .. sql.SQLStr(tSid)) or tSid
                sql.Query("DELETE FROM clans_members WHERE sid = " .. sql.SQLStr(tSid) .. " AND cid = " .. myCid)
                LogClanAction(myCid, ply:Nick() .. " изгнал " .. nm .. " из клана.")
                local tp = player.GetBySteamID(tSid) if IsValid(tp) then CLN_UpdateNW(tp) end
                ForceRefresh(ply)
            end

        elseif act == "deposit" then
            if not pClan then return end
            local amt = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 1, 50000000)
            if ply.PS_HasPoints and ply:PS_HasPoints(amt) then
                ply:PS_TakePoints(amt)
                sql.Query("UPDATE clans_list SET balance = balance + " .. amt .. " WHERE id = " .. myCid)
                sql.Query("UPDATE clans_members SET contribution = contribution + " .. amt .. " WHERE sid = " .. sid)
                ProgressClanQuest(myCid, "q_deposit", amt)
                -- Анти-накрутка: пополнение казны НЕ даёт бесплатный XP (XP только за бои, квесты, войны и онлайн!)
                LogClanAction(myCid, ply:Nick() .. " пополнил казну на " .. amt .. " " .. CFG.Currency)
                ForceRefresh(ply)
            else SysNotify(ply, "Недостаточно поинтов DedShop!", Color(255, 68, 88)) end

        elseif act == "withdraw" then
            if not pClan or not HasClanPerm(pClan, ply, "bank") then SysNotify(ply, "Нет доступа к выводу из казны!", Color(255, 68, 88)) return end
            local amt = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 1, 50000000)
            local bal = SafeNum(sql.QueryValue("SELECT balance FROM clans_list WHERE id = " .. myCid), 0)
            if bal >= amt then
                sql.Query("UPDATE clans_list SET balance = balance - " .. amt .. " WHERE id = " .. myCid)
                -- Анти-накрутка: снятие из казны вычитается из личного чистого вклада и прогресса квеста казны!
                sql.Query("UPDATE clans_members SET contribution = MAX(0, contribution - " .. amt .. ") WHERE sid = " .. sid)
                ProgressClanQuest(myCid, "q_deposit", -amt)
                if ply.PS_GivePoints then ply:PS_GivePoints(amt) end
                LogClanAction(myCid, ply:Nick() .. " снял из казны " .. amt .. " " .. CFG.Currency .. " (вычтено из вклада)")
                ForceRefresh(ply)
            else SysNotify(ply, "В казне недостаточно средств!", Color(255, 68, 88)) end

        elseif act == "edit_passport" then
            if not pClan or not HasClanPerm(pClan, ply, "passport") then return end
            local tSid = string.Trim(net.ReadString())
            if tSid == pClan.leader_sid and not isLeader then SysNotify(ply, "Нельзя менять паспорт Лидера!", Color(255, 68, 88)) return end
            local nRank = string.sub(net.ReadString(), 1, 40)
            local nRat = math.Clamp(SafeNum(net.ReadInt(32), 0), -100000, 100000)
            local nChar = string.sub(net.ReadString(), 1, 300)
            if math.floor(SafeNum(sql.QueryValue("SELECT cid FROM clans_members WHERE sid = " .. sql.SQLStr(tSid)), 0)) == myCid then
                sql.Query(string.format("UPDATE clans_members SET rank=%s, rating=%d, characteristic=%s WHERE sid=%s", sql.SQLStr(nRank), nRat, sql.SQLStr(nChar), sql.SQLStr(tSid)))
                local tp = player.GetBySteamID(tSid) if IsValid(tp) then CLN_UpdateNW(tp) end
                SysNotify(ply, "Паспорт участника обновлен.", Color(0, 255, 160)) ForceRefresh(ply)
            end

        elseif act == "edit_status" then
            if not pClan then return end
            sql.Query("UPDATE clans_members SET status = " .. sql.SQLStr(string.sub(string.Trim(net.ReadString()), 1, 100)) .. " WHERE sid = " .. sid)
            SysNotify(ply, "Личный статус обновлен.", Color(0, 255, 160)) ForceRefresh(ply)

        elseif act == "save_custom_rank" then
            if not pClan or not HasClanPerm(pClan, ply, "ranks") then SysNotify(ply, "Нет прав на управление рангами!", Color(255, 68, 88)) return end
            local rId   = math.floor(SafeNum(net.ReadInt(32), 0))
            local rName = string.sub(string.Trim(net.ReadString()), 1, 32)
            local rPrio = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 10)), 1, 99)
            local rCol  = string.sub(net.ReadString(), 1, 20)
            local rPerms= string.sub(net.ReadString(), 1, 160)
            if #rName < 2 then SysNotify(ply, "Слишком короткое название ранга!", Color(255, 68, 88)) return end
            if rId > 0 then
                sql.Query(string.format("UPDATE clans_custom_ranks SET name=%s, priority=%d, color=%s, perms=%s WHERE id=%d AND cid=%d", sql.SQLStr(rName), rPrio, sql.SQLStr(rCol), sql.SQLStr(rPerms), rId, myCid))
            else
                sql.Query(string.format("INSERT INTO clans_custom_ranks (cid, name, priority, color, perms) VALUES (%d,%s,%d,%s,%s)", myCid, sql.SQLStr(rName), rPrio, sql.SQLStr(rCol), sql.SQLStr(rPerms)))
            end
            LogClanAction(myCid, ply:Nick() .. " обновил кастомный ранг '" .. rName .. "'", true)
            SysNotify(ply, "Ранг '" .. rName .. "' сохранен!", Color(0, 255, 160)) ForceRefresh(ply)

        elseif act == "delete_custom_rank" then
            if not pClan or not HasClanPerm(pClan, ply, "ranks") then return end
            local rId = math.floor(SafeNum(net.ReadInt(32), 0))
            sql.Query("DELETE FROM clans_custom_ranks WHERE id = " .. rId .. " AND cid = " .. myCid)
            sql.Query("UPDATE clans_members SET rank_id = 0 WHERE rank_id = " .. rId .. " AND cid = " .. myCid)
            SysNotify(ply, "Ранг удален.", Color(255, 182, 24)) ForceRefresh(ply)

        elseif act == "assign_custom_rank" then
            if not pClan or not HasClanPerm(pClan, ply, "ranks") then return end
            local tSid = string.Trim(net.ReadString())
            local rId  = math.floor(SafeNum(net.ReadInt(32), 0))
            if tSid == pClan.leader_sid then return end
            local rRow = sql.QueryRow("SELECT name FROM clans_custom_ranks WHERE id = " .. rId .. " AND cid = " .. myCid)
            if rRow then
                sql.Query(string.format("UPDATE clans_members SET rank_id = %d, rank = %s WHERE sid = %s AND cid = %d", rId, sql.SQLStr(rRow.name), sql.SQLStr(tSid), myCid))
                local tp = player.GetBySteamID(tSid) if IsValid(tp) then CLN_UpdateNW(tp) end
                SysNotify(ply, "Должность '" .. rRow.name .. "' назначена!", Color(0, 255, 160)) ForceRefresh(ply)
            end

        elseif act == "settings" then
            if not pClan or not HasClanPerm(pClan, ply, "settings") then SysNotify(ply, "Нет прав на настройки!", Color(255, 68, 88)) return end
            local sal      = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 0, 100000)
            local interv   = math.Clamp(math.max(1, SafeNum(net.ReadInt(32), 60)) * 60, 60, 86400)
            local exitFee  = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 0, 500000)
            local entryFee = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 0, 500000)
            local desc     = string.sub(net.ReadString(), 1, 400)
            local motd     = string.sub(net.ReadString(), 1, 200)
            local newName  = string.sub(string.Trim(net.ReadString()), 1, CFG.MaxNameLen)
            local newTag   = string.upper(string.sub(string.gsub(string.Trim(net.ReadString()), "[^%wА-Яа-яЁё_%-]", ""), 1, SafeNum(SYS_CFG.max_tag_len, 6)))
            local openJoin = net.ReadBool() and 1 or 0
            local ffOn     = net.ReadBool() and 1 or 0
            local cR, cG, cB = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)
            local colorStr = cR .. " " .. cG .. " " .. cB

            if isLeader and #newName >= CFG.MinNameLen and newName ~= pClan.cname then
                if not sql.QueryValue("SELECT id FROM clans_list WHERE name = " .. sql.SQLStr(newName)) then
                    sql.Query("UPDATE clans_list SET name = " .. sql.SQLStr(newName) .. " WHERE id = " .. myCid)
                    LogClanAction(myCid, "Имя клана изменено на '" .. newName .. "'")
                else SysNotify(ply, "Имя '" .. newName .. "' уже занято!", Color(255, 68, 88)) end
            end
            sql.Query(string.format("UPDATE clans_list SET salary=%d, interval=%d, exit_fee=%d, entry_fee=%d, description=%s, motd=%s, tag=%s, open_join=%d, friendly_fire=%d, clan_color=%s WHERE id=%d",
                sal, interv, exitFee, entryFee, sql.SQLStr(desc), sql.SQLStr(motd), sql.SQLStr(newTag), openJoin, ffOn, sql.SQLStr(colorStr), myCid))
            ClanFFCache[myCid] = ffOn
            SysNotify(ply, "Все настройки клана успешно сохранены! (Огонь по своим: " .. (ffOn == 1 and "ВКЛ" or "ВЫКЛ") .. ")", Color(0, 255, 160))
            CLN_UpdateAllInClan(myCid) ForceRefresh(ply)

        elseif act == "toggle_ff" then
            if not pClan or not HasClanPerm(pClan, ply, "settings") then SysNotify(ply, "Нет прав на настройки!", Color(255, 68, 88)) return end
            local ffOn = net.ReadBool() and 1 or 0
            sql.Query(string.format("UPDATE clans_list SET friendly_fire=%d WHERE id=%d", ffOn, myCid))
            ClanFFCache[myCid] = ffOn
            LogClanAction(myCid, ply:Nick() .. (ffOn == 1 and " ВКЛЮЧИЛ Friendly Fire (огонь по своим)" or " ВЫКЛЮЧИЛ Friendly Fire (огонь по своим)"))
            SysNotify(ply, "Огонь по своим (Friendly Fire): " .. (ffOn == 1 and "ВКЛЮЧЁН" or "ВЫКЛЮЧЕН"), ffOn == 1 and Color(255, 100, 100) or Color(0, 255, 160))
            ForceRefresh(ply)

        elseif act == "toggle_open" then
            if not pClan or not HasClanPerm(pClan, ply, "settings") then SysNotify(ply, "Нет прав на настройки!", Color(255, 68, 88)) return end
            local openJoin = net.ReadBool() and 1 or 0
            sql.Query(string.format("UPDATE clans_list SET open_join=%d WHERE id=%d", openJoin, myCid))
            SysNotify(ply, "Свободный вход в клан: " .. (openJoin == 1 and "ОТКРЫТ" or "ЗАКРЫТ"), openJoin == 1 and Color(0, 255, 160) or Color(255, 182, 24))
            ForceRefresh(ply)

        elseif act == "set_base" then
            if not pClan or not HasClanPerm(pClan, ply, "base") then SysNotify(ply, "Нет прав на установку базы!", Color(255, 68, 88)) return end
            local pos = ply:GetPos()
            sql.Query(string.format("UPDATE clans_list SET base_map=%s, base_x=%.2f, base_y=%.2f, base_z=%.2f WHERE id=%d", sql.SQLStr(game.GetMap()), pos.x, pos.y, pos.z, myCid))
            LogClanAction(myCid, ply:Nick() .. " установил точку сбора базы клана (!кбаза).")
            ForceRefresh(ply)

        elseif act == "tp_base" then
            if not pClan then return end
            if SafeNum(SYS_CFG.base_tp_enabled, 1) ~= 1 then SysNotify(ply, "Телепорт на базу отключен Дедушкой!", Color(255, 68, 88)) return end
            local cd = SafeNum(SYS_CFG.base_tp_cd, 60)
            if (PlayerBaseTPCD[sidRaw] or 0) > CurTime() then SysNotify(ply, "Подождите " .. math.ceil(PlayerBaseTPCD[sidRaw] - CurTime()) .. " сек.", Color(255, 182, 24)) return end
            if pClan.base_map ~= game.GetMap() or (SafeNum(pClan.base_x) == 0 and SafeNum(pClan.base_y) == 0) then SysNotify(ply, "База клана еще не установлена на этой карте!", Color(255, 68, 88)) return end
            PlayerBaseTPCD[sidRaw] = CurTime() + cd
            ply:SetPos(Vector(SafeNum(pClan.base_x), SafeNum(pClan.base_y), SafeNum(pClan.base_z) + 12))
            SysNotify(ply, "Вы телепортированы на базу клана!", Color(0, 255, 160))

        elseif act == "clan_announce" then
            if not pClan or not HasClanPerm(pClan, ply, "announce") then SysNotify(ply, "Нет прав на клановые оповещения!", Color(255, 68, 88)) return end
            local txt = string.sub(string.Trim(net.ReadString()), 1, 180)
            if txt == "" then return end
            local sp = string.Explode(" ", pClan.clan_color or "0 234 255")
            SendClanBanner(myCid, "СООБЩЕНИЕ КЛАНА [" .. pClan.cname .. "]", ply:Nick() .. ": " .. txt, Color(SafeNum(sp[1],0), SafeNum(sp[2],234), SafeNum(sp[3],255)))
            LogClanAction(myCid, "Оповещение от " .. ply:Nick() .. ": " .. txt, true)

        elseif act == "buy_perk" then
            if not pClan or not isLeader then SysNotify(ply, "Покупать улучшения может только Лидер!", Color(255, 68, 88)) return end
            local pKey = net.ReadString()
            local pDef = CLAN_PERKS[pKey]
            if not pDef then return end
            local colName = "perk_" .. pKey
            local curLvl = SafeNum(pClan[colName], 0)
            if curLvl >= pDef.maxLvl then SysNotify(ply, "Максимальный уровень улучшения!", Color(255, 182, 24)) return end
            if SafeNum(pClan.level, 1) < pDef.reqLvl then SysNotify(ply, "Требуется уровень клана: " .. pDef.reqLvl, Color(255, 68, 88)) return end
            local cost = GetPerkCost(pKey, curLvl)
            if SafeNum(pClan.balance, 0) < cost then SysNotify(ply, "В казне не хватает средств! Нужно: " .. cost, Color(255, 68, 88)) return end
            sql.Query(string.format("UPDATE clans_list SET balance = balance - %d, %s = %s + 1 WHERE id = %d", cost, colName, colName, myCid))
            LogClanAction(myCid, "Улучшение '" .. pDef.name .. "' повышено до ур. " .. (curLvl + 1) .. "!")
            ForceRefresh(ply)

        elseif act == "claim_quest" then
            if not pClan then return end
            local qIdx = math.floor(SafeNum(net.ReadInt(8), 0))
            local q = GetOrResetClanQuests(myCid)
            local mask = math.floor(SafeNum(q.claimed_mask, 0))
            local eMult = (_G.Ironclad and _G.Ironclad.GetEconomyMultiplier) and _G.Ironclad.GetEconomyMultiplier() or 1.0
            local qSpecs = {
                [1] = { bit = 1,  cur = SafeNum(q.q_kills),   goal = 15,   xp = 200,  pts = math.floor(800  * eMult), name = "Боевая разминка (15 игроков)" },
                [2] = { bit = 2,  cur = SafeNum(q.q_kills),   goal = 40,   xp = 550,  pts = math.floor(2200 * eMult), name = "Охота на врагов (40 игроков)" },
                [3] = { bit = 4,  cur = SafeNum(q.q_kills),   goal = 100,  xp = 1400, pts = math.floor(5500 * eMult), name = "Кровавое доминирование (100 игроков)" },
                [4] = { bit = 8,  cur = SafeNum(q.q_npcs),    goal = 30,   xp = 150,  pts = math.floor(450  * eMult), name = "Зачистка NPC (30 NPC)" },
                [5] = { bit = 16, cur = SafeNum(q.q_online),  goal = 120,  xp = 250,  pts = math.floor(900  * eMult), name = "Сплочённость (120 мин онлайна)" },
                [6] = { bit = 32, cur = SafeNum(q.q_deposit), goal = 3000, xp = 180,  pts = math.floor(600  * eMult), name = "Честная казна (чистый взнос 3000)" },
            }
            local sp = qSpecs[qIdx]
            if not sp or bit.band(mask, sp.bit) ~= 0 then SysNotify(ply, "Награда уже получена!", Color(255, 182, 24)) return end
            if sp.cur < sp.goal then SysNotify(ply, "Задание еще не выполнено!", Color(255, 68, 88)) return end
            sql.Query(string.format("UPDATE clans_quests SET claimed_mask = %d WHERE cid = %d", bit.bor(mask, sp.bit), myCid))
            sql.Query("UPDATE clans_list SET balance = balance + " .. sp.pts .. " WHERE id = " .. myCid)
            AddClanXP(myCid, sp.xp, "Клан-квест")
            LogClanAction(myCid, ply:Nick() .. " выполнил [" .. sp.name .. "]: +" .. sp.xp .. " XP и +" .. sp.pts .. " в казну!")
            ForceRefresh(ply)

        elseif act == "declare_war" then
            if not pClan or not HasClanPerm(pClan, ply, "war") then SysNotify(ply, "Нет прав на объявление войн!", Color(255, 68, 88)) return end
            local enemyCid = math.floor(SafeNum(net.ReadInt(32), 0))
            local prize    = math.Clamp(math.floor(SafeNum(net.ReadInt(32), 0)), 0, 5000000)
            local reason   = string.sub(string.Trim(net.ReadString()), 1, 140)
            if enemyCid <= 0 or enemyCid == myCid then return end
            if GetActiveWarForClan(myCid) or GetActiveWarForClan(enemyCid) then SysNotify(ply, "Один из кланов уже воюет!", Color(255, 68, 88)) return end
            if (ClanWarCooldowns[myCid] or 0) > os.time() then SysNotify(ply, "Клан на перезарядке после прошлой войны!", Color(255, 182, 24)) return end
            if prize > 0 and SafeNum(pClan.balance, 0) < prize then SysNotify(ply, "В казне нет средств на ставку " .. prize .. "!", Color(255, 68, 88)) return end
            local eName = sql.QueryValue("SELECT name FROM clans_list WHERE id = " .. enemyCid)
            if not eName then return end
            if reason == "" then reason = "Борьба за власть на сервере" end
            ActiveWarChallenges[enemyCid] = { fromCid = myCid, fromName = pClan.cname, prize = prize, reason = reason, expires = os.time() + 180 }
            ClanChatNotify(enemyCid, "ВЫЗОВ НА ВОЙНУ от '" .. pClan.cname .. "' (Ставка: " .. prize .. ")! Откройте !клан -> Войны.", Color(255, 68, 88))
            SendClanBanner(enemyCid, "ВЫЗОВ НА КЛАНОВУЮ ВОЙНУ!", pClan.cname .. " бросил вам вызов! Ставка: " .. prize .. " | " .. reason, Color(255, 68, 88))
            SysNotify(ply, "Вызов на войну отправлен клану '" .. eName .. "'!", Color(0, 255, 160))

        elseif act == "accept_war" then
            if not pClan or not HasClanPerm(pClan, ply, "war") then return end
            local inc = ActiveWarChallenges[myCid]
            if not inc or inc.expires < os.time() then SysNotify(ply, "Срок вызова истек.", Color(255, 182, 24)) return end
            local prize = math.max(0, SafeNum(inc.prize, 0))
            local balA = SafeNum(sql.QueryValue("SELECT balance FROM clans_list WHERE id = " .. inc.fromCid), 0)
            local balB = SafeNum(pClan.balance, 0)
            if prize > 0 and (balA < prize or balB < prize) then SysNotify(ply, "У одного из кланов не хватает средств на ставку!", Color(255, 68, 88)) return end
            if prize > 0 then
                sql.Query("UPDATE clans_list SET balance = balance - " .. prize .. " WHERE id = " .. inc.fromCid)
                sql.Query("UPDATE clans_list SET balance = balance - " .. prize .. " WHERE id = " .. myCid)
            end
            ActiveWarChallenges[myCid] = nil
            local dur = SafeNum(SYS_CFG.war_duration_min, 20) * 60
            sql.Query(string.format("INSERT INTO clans_wars (cid_a, cid_b, name_a, name_b, score_a, score_b, prize, reason, status, start_time, end_time) VALUES (%d,%d,%s,%s,0,0,%d,%s,'active',%d,%d)",
                inc.fromCid, myCid, sql.SQLStr(inc.fromName), sql.SQLStr(pClan.cname), prize * 2, sql.SQLStr(inc.reason), os.time(), os.time() + dur))
            SendClanBanner("ALL", "НАЧАЛАСЬ КЛАНОВАЯ ВОЙНА!", string.format("%s VS %s | Приз: %d %s | %s", inc.fromName, pClan.cname, prize * 2, CFG.Currency, inc.reason), Color(255, 32, 145))
            AddClanNotification(inc.fromCid, "war", "Война началась!", "Клан '" .. pClan.cname .. "' принял вызов на войну! Приз: " .. (prize * 2), false)
            AddClanNotification(myCid, "war", "Война началась!", "Началась война с кланом '" .. inc.fromName .. "'! Приз: " .. (prize * 2), false)
            SyncWarHUDToClan(inc.fromCid) SyncWarHUDToClan(myCid) ForceRefresh(ply)

        elseif act == "decline_war" then
            if not pClan or not HasClanPerm(pClan, ply, "war") then return end
            ActiveWarChallenges[myCid] = nil
            SysNotify(ply, "Вызов на войну отклонен.", Color(255, 182, 24)) ForceRefresh(ply)

        elseif act == "surrender_war" then
            if not pClan or not isLeader then return end
            local w = GetActiveWarForClan(myCid)
            if w then
                if math.floor(SafeNum(w.cid_a, 0)) == myCid then w.score_a = -1 else w.score_b = -1 end
                FinishClanWar(w, true) ForceRefresh(ply)
            end

        elseif act == "set_ally" then
            if not pClan or not isLeader then return end
            local targetCid = math.floor(SafeNum(net.ReadInt(32), 0))
            if targetCid == myCid or targetCid < 0 then return end

            if targetCid == 0 then
                -- Расторжение союза у обоих кланов
                local oldAlly = math.floor(SafeNum(pClan.ally_cid, 0))
                sql.Query("UPDATE clans_list SET ally_cid = 0 WHERE id = " .. myCid)
                if oldAlly > 0 then
                    sql.Query("UPDATE clans_list SET ally_cid = 0 WHERE id = " .. oldAlly .. " AND ally_cid = " .. myCid)
                    AddClanNotification(oldAlly, "ally_break", "Союз расторгнут", "Клан '" .. tostring(pClan.cname) .. "' расторг дипломатический союз.", true)
                end
                RefreshClanFastCache()
                LogClanAction(myCid, "Дипломатический союз расторгнут.")
                AddClanNotification(myCid, "ally_break", "Союз расторгнут", "Ваш лидер расторг текущий дипломатический союз.", false)
                SysNotify(ply, "Союз расторгнут.", Color(255, 182, 24))
                ForceRefresh(ply)
                return
            end

            local tRow = sql.QueryRow("SELECT id, name, leader_sid FROM clans_list WHERE id = " .. targetCid)
            if not tRow then return end
            if math.floor(SafeNum(pClan.ally_cid, 0)) == targetCid then
                SysNotify(ply, "Вы уже состоите в союзе с этим кланом!", Color(255, 182, 24))
                return
            end
            local exists = sql.QueryValue("SELECT id FROM clans_ally_requests WHERE from_cid = " .. myCid .. " AND to_cid = " .. targetCid)
            if exists then
                SysNotify(ply, "Предложение союза клану '" .. tostring(tRow.name) .. "' уже отправлено! Ожидайте подтверждения второго лидера.", Color(255, 182, 24))
                return
            end

            sql.Query(string.format(
                "INSERT INTO clans_ally_requests (from_cid, from_name, to_cid, created_at) VALUES (%d, %s, %d, %d)",
                myCid, sql.SQLStr(tostring(pClan.cname)), targetCid, os.time()
            ))
            AddClanNotification(targetCid, "ally_req", "Предложение союза!", "Клан '" .. tostring(pClan.cname) .. "' предлагает заключить союз! Лидер может подтвердить во вкладке Уведомления.", true)
            LogClanAction(myCid, "Отправлено предложение союза клану '" .. tostring(tRow.name) .. "'.")
            SysNotify(ply, "Предложение союза отправлено лидеру клана '" .. tostring(tRow.name) .. "'! Союз вступит в силу после его подтверждения.", Color(0, 234, 255))
            ForceRefresh(ply)

        elseif act == "accept_ally" then
            if not pClan or not isLeader then return end
            local reqId = math.floor(SafeNum(net.ReadInt(32), 0))
            local req = sql.QueryRow("SELECT * FROM clans_ally_requests WHERE id = " .. reqId .. " AND to_cid = " .. myCid)
            if not req then SysNotify(ply, "Заявка на союз не найдена или уже обработана.", Color(255, 68, 88)) ForceRefresh(ply) return end
            local fromCid = math.floor(SafeNum(req.from_cid, 0))
            if fromCid <= 0 or not sql.QueryValue("SELECT id FROM clans_list WHERE id = " .. fromCid) then
                sql.Query("DELETE FROM clans_ally_requests WHERE id = " .. reqId)
                ForceRefresh(ply)
                return
            end
            -- Заключаем двусторонний союз между обоими кланами!
            sql.Query("UPDATE clans_list SET ally_cid = " .. fromCid .. " WHERE id = " .. myCid)
            sql.Query("UPDATE clans_list SET ally_cid = " .. myCid .. " WHERE id = " .. fromCid)
            sql.Query("DELETE FROM clans_ally_requests WHERE id = " .. reqId)
            RefreshClanFastCache()
            LogClanAction(myCid, "Подтверждён дипломатический союз с кланом '" .. tostring(req.from_name) .. "'!")
            LogClanAction(fromCid, "Клан '" .. tostring(pClan.cname) .. "' подтвердил ваш союз!")
            AddClanNotification(myCid, "ally_ok", "Союз заключён!", "Вы подтвердили союз с кланом '" .. tostring(req.from_name) .. "'!", true)
            AddClanNotification(fromCid, "ally_ok", "Союз подтверждён!", "Лидер клана '" .. tostring(pClan.cname) .. "' принял ваше предложение союза!", true)
            ForceRefresh(ply)

        elseif act == "decline_ally" then
            if not pClan or not isLeader then return end
            local reqId = math.floor(SafeNum(net.ReadInt(32), 0))
            local req = sql.QueryRow("SELECT * FROM clans_ally_requests WHERE id = " .. reqId .. " AND to_cid = " .. myCid)
            if not req then ForceRefresh(ply) return end
            local fromCid = math.floor(SafeNum(req.from_cid, 0))
            sql.Query("DELETE FROM clans_ally_requests WHERE id = " .. reqId)
            if fromCid > 0 then
                AddClanNotification(fromCid, "ally_no", "Союз отклонён", "Лидер клана '" .. tostring(pClan.cname) .. "' отклонил ваше предложение союза.", true)
            end
            SysNotify(ply, "Предложение союза отклонено.", Color(255, 182, 24))
            ForceRefresh(ply)

        elseif act == "read_notifs" then
            if not pClan then return end
            sql.Query("UPDATE clans_notifications SET is_read = 1 WHERE cid = " .. myCid)
            ForceRefresh(ply)

        elseif act == "transfer_leader" then
            if not pClan or not isLeader then return end
            local tSid = string.Trim(net.ReadString())
            if tSid == sidRaw then return end
            if math.floor(SafeNum(sql.QueryValue("SELECT cid FROM clans_members WHERE sid = " .. sql.SQLStr(tSid)), 0)) == myCid then
                sql.Query("UPDATE clans_list SET leader_sid = " .. sql.SQLStr(tSid) .. " WHERE id = " .. myCid)
                sql.Query("UPDATE clans_members SET rank = 'Ветеран' WHERE sid = " .. sid)
                sql.Query("UPDATE clans_members SET rank = 'Лидер' WHERE sid = " .. sql.SQLStr(tSid))
                LogClanAction(myCid, ply:Nick() .. " передал власть над кланом новому Лидеру!")
                CLN_UpdateAllInClan(myCid) ForceRefresh(ply)
            end

        elseif act == "disband" then
            if not pClan or not isLeader then return end
            local mems = sql.Query("SELECT sid FROM clans_members WHERE cid = " .. myCid) or {}
            sql.Query("DELETE FROM clans_members WHERE cid = " .. myCid)
            sql.Query("DELETE FROM clans_list WHERE id = " .. myCid)
            sql.Query("DELETE FROM clans_logs WHERE cid = " .. myCid)
            sql.Query("DELETE FROM clans_custom_ranks WHERE cid = " .. myCid)
            sql.Query("DELETE FROM clans_quests WHERE cid = " .. myCid)
            for _, m in ipairs(mems) do local p = player.GetBySteamID(m.sid) if IsValid(p) then CLN_UpdateNW(p) end end
            SysNotify(ply, "Клан распущен.", Color(255, 68, 88)) ForceRefresh(ply)

        elseif act == "leave" then
            if not pClan or isLeader then return end
            local fee = math.max(0, SafeNum(sql.QueryValue("SELECT exit_fee FROM clans_list WHERE id = " .. myCid), 0))
            if fee > 0 then
                if not ply.PS_HasPoints or not ply:PS_HasPoints(fee) then SysNotify(ply, "Недостаточно поинтов для штрафа выхода: " .. fee, Color(255, 68, 88)) return end
                ply:PS_TakePoints(fee)
            end
            sql.Query("DELETE FROM clans_members WHERE sid = " .. sid)
            ClanHopCooldowns[sidRaw] = CurTime() + 30
            LogClanAction(myCid, ply:Nick() .. " покинул клан.")
            CLN_UpdateNW(ply) ForceRefresh(ply)

        -- ====================================================================
        -- ЭКСКЛЮЗИВНЫЕ ДЕЙСТВИЯ ПАНЕЛИ ДЕДУШКИ (ТОЛЬКО SUPERADMIN!)
        -- ====================================================================
        elseif act == "admin_set_sys_cfg" and IsDedushka(ply) then
            local k = net.ReadString()
            local v = SafeNum(net.ReadInt(32), 0)
            local sc = SYS_CFG_SCHEMA[k]
            if sc then
                local clamped = math.Clamp(math.floor(v), sc.min, sc.max)
                SYS_CFG[k] = clamped
                sql.Query(string.format("REPLACE INTO clans_sys_config (key, val) VALUES (%s, %s)", sql.SQLStr(k), sql.SQLStr(tostring(clamped))))
                SysNotify(ply, "Глобальный параметр '" .. k .. "' = " .. clamped .. " сохранен!", Color(0, 255, 160))
                ForceRefresh(ply)
            end

        elseif act == "admin_edit_clan" and IsDedushka(ply) then
            local sub = net.ReadString()
            local tCid = math.floor(SafeNum(net.ReadInt(32), 0))
            local valNum = math.floor(SafeNum(net.ReadInt(32), 0))
            local valStr = string.Trim(net.ReadString())
            if tCid <= 0 then return end
            if sub == "give_bal" then
                sql.Query("UPDATE clans_list SET balance = MAX(0, balance + " .. valNum .. ") WHERE id = " .. tCid)
                SysNotify(ply, "Казна клана #" .. tCid .. " изменена на " .. valNum, Color(0, 255, 160))
            elseif sub == "reset_contribs" then
                sql.Query("UPDATE clans_members SET contribution = 0 WHERE cid = " .. tCid)
                SysNotify(ply, "Накрученные вклады участников выбранного клана обнулены!", Color(0, 255, 160))
                ForceRefresh(ply)
            elseif sub == "give_xp" then
                AddClanXP(tCid, valNum, "Награда от Дедушки")
                SysNotify(ply, "Клану #" .. tCid .. " выдано +" .. valNum .. " XP!", Color(0, 255, 160))
            elseif sub == "rename" and #valStr >= 3 then
                sql.Query("UPDATE clans_list SET name = " .. sql.SQLStr(valStr) .. " WHERE id = " .. tCid)
                CLN_UpdateAllInClan(tCid) SysNotify(ply, "Клан переименован в '" .. valStr .. "'!", Color(0, 255, 160))
            elseif sub == "disband" then
                local mems = sql.Query("SELECT sid FROM clans_members WHERE cid = " .. tCid) or {}
                sql.Query("DELETE FROM clans_members WHERE cid = " .. tCid)
                sql.Query("DELETE FROM clans_list WHERE id = " .. tCid)
                sql.Query("DELETE FROM clans_logs WHERE cid = " .. tCid)
                sql.Query("DELETE FROM clans_custom_ranks WHERE cid = " .. tCid)
                for _, m in ipairs(mems) do local p = player.GetBySteamID(m.sid) if IsValid(p) then CLN_UpdateNW(p) end end
                SysNotify(ply, "Клан #" .. tCid .. " принудительно распущен Дедушкой!", Color(255, 68, 88))
            end
            ForceRefresh(ply)

        elseif act == "admin_end_war" and IsDedushka(ply) then
            local wid = math.floor(SafeNum(net.ReadInt(32), 0))
            local w = sql.QueryRow("SELECT * FROM clans_wars WHERE id = " .. wid)
            if w then FinishClanWar(w, true) SysNotify(ply, "Война #" .. wid .. " завершена!", Color(0, 255, 160)) ForceRefresh(ply) end
        end
    end)

    -- Чат-команды (!клан, !ч, !кбаза)
    hook.Add("PlayerSay", "CLN_V5_ChatRoute", function(ply, txt)
        if not IsValid(ply) or not txt then return end
        local low = string.lower(string.Trim(txt))
        local rawC = string.Trim(txt)
        if low == "!clan" or low == "/clan" or low == "!clans" or low == "/clans" or rawC == "!клан" or rawC == "/клан" or rawC == "!Клан" or rawC == "/Клан" or rawC == "!кланы" or rawC == "/кланы" or rawC == "!Кланы" or rawC == "/Кланы" then
            OpenClanMenu(ply)
            return ""
        end
        if low == "!кбаза" or low == "!cbase" then
            local pClan = GetMemberFullRecord(ply)
            if not pClan then SysNotify(ply, "Вы не состоите в клане!", Color(255, 68, 88)) return "" end
            if SafeNum(SYS_CFG.base_tp_enabled, 1) ~= 1 then SysNotify(ply, "Телепорт на базу отключен!", Color(255, 68, 88)) return "" end
            local sidRaw = ply:SteamID()
            if (PlayerBaseTPCD[sidRaw] or 0) > CurTime() then SysNotify(ply, "Подождите " .. math.ceil(PlayerBaseTPCD[sidRaw] - CurTime()) .. " сек.", Color(255, 182, 24)) return "" end
            if pClan.base_map ~= game.GetMap() or (SafeNum(pClan.base_x) == 0 and SafeNum(pClan.base_y) == 0) then SysNotify(ply, "База клана не задана на этой карте!", Color(255, 68, 88)) return "" end
            PlayerBaseTPCD[sidRaw] = CurTime() + SafeNum(SYS_CFG.base_tp_cd, 60)
            ply:SetPos(Vector(SafeNum(pClan.base_x), SafeNum(pClan.base_y), SafeNum(pClan.base_z) + 12))
            SysNotify(ply, "Вы телепортированы на базу клана!", Color(0, 255, 160))
            return ""
        end
        if string.StartWith(txt, "!ч ") or string.StartWith(txt, "!Ч ") then
            local msg = string.Trim(string.sub(txt, 5))
            local pClan = GetMemberFullRecord(ply)
            if pClan and msg ~= "" then
                local sp = string.Explode(" ", pClan.clan_color or "0 234 255")
                local col = Color(SafeNum(sp[1],0), SafeNum(sp[2],234), SafeNum(sp[3],255))
                local cid = math.floor(SafeNum(pClan.cid, 0))
                for _, p in ipairs(player.GetAll()) do
                    if IsValid(p) and p:GetNWInt("CLN_ID", 0) == cid then
                        SendChatText(p, "[" .. pClan.cname .. " | " .. (pClan.rank or "Боец") .. "]", col, " " .. ply:Nick() .. ": " .. msg, Color(255, 255, 255))
                    end
                end
            elseif not pClan then
                SysNotify(ply, "Вы не состоите в клане!", Color(255, 68, 88))
            end
            return ""
        end
    end)
end

-- ============================================================================
-- CLIENT SIDE (IRONCLAD NEON ZERO-OVERLAP UI + 3D2D ESP + WAR HUD)
-- ============================================================================
if CLIENT then
    surface.CreateFont("CLN_Hero",   { font = "Trebuchet24", size = 24, weight = 900, antialias = true })
    surface.CreateFont("CLN_Title",  { font = "Trebuchet24", size = 20, weight = 800, antialias = true })
    surface.CreateFont("CLN_Val",    { font = "Trebuchet24", size = 22, weight = 900, antialias = true })
    surface.CreateFont("CLN_Sub",    { font = "Roboto",      size = 17, weight = 700, antialias = true })
    surface.CreateFont("CLN_Body",   { font = "Roboto",      size = 15, weight = 500, antialias = true })
    surface.CreateFont("CLN_Btn",    { font = "Roboto",      size = 15, weight = 700, antialias = true })
    surface.CreateFont("CLN_Mono",   { font = "Courier New", size = 14, weight = 600, antialias = true })

    -- Предкэшированная неоновая палитра в стиле Ironclad V100 (0 аллокаций в Paint!)
    local C_BG       = Color(8, 11, 19, 252)
    local C_HEADER   = Color(13, 18, 30, 255)
    local C_NAV      = Color(12, 16, 27, 252)
    local C_BLOCK    = Color(17, 23, 38, 252)
    local C_CARD     = Color(24, 32, 52, 255)
    local C_CARD_HOV = Color(36, 48, 78, 255)
    local C_INPUT    = Color(11, 15, 24, 255)
    local C_TRACK    = Color(14, 19, 30, 220)
    local C_CYAN     = Color(0, 234, 255, 255)
    local C_MAGENTA  = Color(255, 32, 145, 255)
    local C_GREEN    = Color(0, 255, 160, 255)
    local C_GOLD     = Color(255, 182, 24, 255)
    local C_PURPLE   = Color(174, 92, 255, 255)
    local C_RED      = Color(255, 68, 88, 255)
    local C_TEXT     = Color(238, 243, 252, 255)
    local C_MUTED    = Color(145, 158, 182, 255)
    local C_WHITE    = Color(255, 255, 255, 255)
    local C_BAR_BG   = Color(28, 36, 58, 235)
    local C_BANNERBG = Color(10, 14, 25, 245)

    -- Кэшированные цвета для 3D2D ESP (0 аллокаций каждый кадр!)
    local espCol    = Color(0, 234, 255, 255)
    local espShadow = Color(0, 0, 0, 255)
    local espWhite  = Color(255, 255, 255, 255)
    local espMuted  = Color(200, 215, 235, 255)

    -- Нативные оффлайн-иконки Garry's Mod (Silkicons icon16)
    local ICO = {
        shield = Material("icon16/shield.png", "smooth"),
        group  = Material("icon16/group.png", "smooth"),
        star   = Material("icon16/star.png", "smooth"),
        award  = Material("icon16/award_star_gold_3.png", "smooth"),
        coins  = Material("icon16/coins.png", "smooth"),
        bomb   = Material("icon16/bomb.png", "smooth"),
        bolt   = Material("icon16/lightning.png", "smooth"),
        cog    = Material("icon16/cog.png", "smooth"),
        world  = Material("icon16/world.png", "smooth"),
        book   = Material("icon16/book_open.png", "smooth"),
        key    = Material("icon16/key.png", "smooth"),
        sound  = Material("icon16/sound.png", "smooth"),
        tick   = Material("icon16/tick.png", "smooth"),
        cross  = Material("icon16/cross.png", "smooth"),
        wrench = Material("icon16/wrench.png", "smooth")
    }

    -- 3D2D ESP над головой (до 500 юнитов, плавное парение, 0 аллокаций)
    local headBoneName = "ValveBiped.Bip01_Head1"
    hook.Add("PostPlayerDraw", "CLN_V5_DrawOverhead", function(ply)
        if not IsValid(ply) or not ply:Alive() or ply:IsDormant() then return end
        local lp = LocalPlayer()
        if ply == lp then return end
        local cName = ply:GetNWString("CLN_Name", "")
        if cName == "" then return end

        local distSqr = ply:GetPos():DistToSqr(lp:GetPos())
        if distSqr > CFG.MaxDistSqr then return end
        local alpha = math.Clamp(255 - (distSqr / CFG.MaxDistSqr) * 255, 0, 255)
        if alpha <= 4 then return end

        local pos = ply:GetPos()
        local bone = ply:LookupBone(headBoneName)
        if bone then
            local bPos = ply:GetBonePosition(bone)
            if bPos then pos = bPos end
        end
        pos.z = pos.z + 19 + math.sin(CurTime() * 3) * 2.2

        local ang = lp:EyeAngles()
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Right(), 90)

        local cv = ply:GetNWVector("CLN_Color", Vector(0, 234, 255))
        espCol.r, espCol.g, espCol.b, espCol.a = cv.x, cv.y, cv.z, alpha
        espShadow.a, espWhite.a, espMuted.a = alpha, alpha, alpha

        local tag = ply:GetNWString("CLN_Tag", "")
        local lvl = ply:GetNWInt("CLN_Level", 1)
        local rnk = ply:GetNWString("CLN_Rank", "")
        local topLine = (tag ~= "" and ("[" .. tag .. "] ") or "") .. cName .. " (Ур." .. lvl .. ")"

        cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.08)
            draw.SimpleTextOutlined(topLine, "DermaLarge", 0, -28, espCol, 1, 1, 2, espShadow)
            draw.SimpleTextOutlined(ply:Nick() .. (rnk ~= "" and (" | " .. rnk) or ""), "DermaDefaultBold", 0, 4, espWhite, 1, 1, 1, espShadow)
        cam.End3D2D()
    end)

    -- HUD: Глобальные/клановые баннеры и табло активной войны
    local HUD_Banner = { title = "", text = "", col = C_CYAN, startT = 0, endT = 0 }
    local HUD_War    = { active = false, nameA = "", nameB = "", scoreA = 0, scoreB = 0, endT = 0 }

    hook.Add("HUDPaint", "CLN_V5_HUD", function()
        local now, sw = CurTime(), ScrW()
        if HUD_War.active and HUD_War.endT > now then
            local left = math.max(0, math.ceil(HUD_War.endT - now))
            local bw, bh = 520, 56
            local bx, by = (sw - bw) / 2, 14
            draw.RoundedBox(14, bx, by, bw, bh, C_BANNERBG)
            draw.RoundedBoxEx(14, bx, by, bw, 4, C_RED, true, true, false, false)
            draw.SimpleText(string.format("КЛАНОВАЯ ВОЙНА  |  %02d:%02d", math.floor(left / 60), left % 60), "CLN_Btn", sw / 2, by + 18, C_GOLD, 1, 1)
            draw.SimpleText(string.format("%s  [ %d  :  %d ]  %s", HUD_War.nameA, HUD_War.scoreA, HUD_War.scoreB, HUD_War.nameB), "CLN_Title", sw / 2, by + 40, C_WHITE, 1, 1)
        end
        if HUD_Banner.endT > now then
            local frac = math.Clamp((HUD_Banner.endT - now) / math.max(HUD_Banner.endT - HUD_Banner.startT, 0.1), 0, 1)
            local col = HUD_Banner.col or C_CYAN
            local bw, bh = math.min(sw - 60, 820), 96
            local bx, by = (sw - bw) / 2, 82
            draw.RoundedBox(16, bx, by, bw, bh, C_BANNERBG)
            draw.RoundedBoxEx(16, bx, by, bw, 5, col, true, true, false, false)
            draw.SimpleText("[ " .. HUD_Banner.title .. " ]", "CLN_Sub", sw / 2, by + 26, col, 1, 1)
            draw.SimpleText(HUD_Banner.text, "CLN_Hero", sw / 2, by + 58, C_WHITE, 1, 1)
            local pw = bw - 40
            draw.RoundedBox(4, bx + 20, by + bh - 12, pw, 5, C_BAR_BG)
            draw.RoundedBox(4, bx + 20, by + bh - 12, math.floor(pw * frac), 5, col)
        end
    end)

    net.Receive("CLN_ChatText", function()
        local p, pc, m, mc = net.ReadString(), net.ReadColor(), net.ReadString(), net.ReadColor()
        chat.AddText(pc, p, C_WHITE, "", mc, m)
    end)

    net.Receive("CLN_GlobalBanner", function()
        HUD_Banner.title, HUD_Banner.text, HUD_Banner.col = net.ReadString(), net.ReadString(), net.ReadColor()
        HUD_Banner.startT, HUD_Banner.endT = CurTime(), CurTime() + 9
        surface.PlaySound("buttons/blip1.wav")
    end)

    net.Receive("CLN_WarHUD", function()
        local active = net.ReadBool()
        HUD_War.active = active
        if active then
            HUD_War.nameA, HUD_War.nameB = net.ReadString(), net.ReadString()
            HUD_War.scoreA, HUD_War.scoreB = net.ReadInt(32), net.ReadInt(32)
            HUD_War.endT = CurTime() + math.max(0, net.ReadInt(32))
        end
    end)

    net.Receive("CLN_InviteRequest", function()
        local inv, cid, cname, fee = net.ReadString(), net.ReadInt(32), net.ReadString(), net.ReadInt(32)
        local fTxt = fee > 0 and ("\n\nВступительный взнос: " .. fee .. " " .. CFG.Currency) or ""
        Derma_Query(inv .. " приглашает вас в клан '" .. cname .. "'!" .. fTxt, "Приглашение в клан",
            "Вступить", function() net.Start("CLN_Action") net.WriteString("accept_invite") net.WriteInt(cid, 32) net.SendToServer() end,
            "Отклонить", function() end)
    end)

    -- ========================================================================
    -- ZERO-OVERLAP NEON UI HELPERS (В СТИЛЕ IRONCLAD V100)
    -- ========================================================================
    local function StyleScrollBar(scroll)
        local vb = scroll:GetVBar()
        if not IsValid(vb) then return end
        vb:SetWide(8) vb:SetHideButtons(true)
        vb.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_TRACK) end
        vb.btnGrip.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_CYAN) end
    end

    local function SetupVoiceSafeFocus(entry, mainFrame)
        entry.OnGetFocus = function() if IsValid(mainFrame) then mainFrame:SetKeyboardInputEnabled(true) end end
        entry.OnLoseFocus = function() if IsValid(mainFrame) then mainFrame:SetKeyboardInputEnabled(false) end end
    end

    local function StyleInput(entry, mainFrame, placeholder)
        entry:SetTall(36) entry:SetFont("CLN_Body") entry:SetTextColor(C_TEXT) entry:SetCursorColor(C_CYAN) entry:SetHighlightColor(C_MAGENTA)
        if placeholder then entry:SetPlaceholderText(placeholder) end
        if mainFrame then SetupVoiceSafeFocus(entry, mainFrame) end
        entry.Paint = function(s, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C_INPUT)
            s:DrawTextEntryText(C_TEXT, C_MAGENTA, C_CYAN)
            if s:GetValue() == "" and s:GetPlaceholderText() then
                draw.SimpleText(s:GetPlaceholderText(), "CLN_Body", 10, h / 2, C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    local function CreatePillButton(parent, text, accentCol, onClick, isActive, iconMat)
        local btn = vgui.Create("DButton", parent)
        btn:SetText("") btn:SetTall(40) btn._h = 0
        btn._label = text
        btn._accent = accentCol
        btn.Paint = function(s, w, h)
            local hov = s:IsHovered()
            local ac = s._accent or accentCol
            local lbl = s._label or text
            s._h = Lerp(FrameTime() * 14, s._h, (hov or isActive) and 1 or 0)
            draw.RoundedBox(12, 0, 0, w, h, (hov or isActive) and C_CARD_HOV or C_CARD)
            local barH = math.max(12, math.floor((h - 14) * (0.45 + 0.55 * s._h)))
            draw.RoundedBox(2, 6, (h - barH) / 2, 4, barH, ac)
            if s._h > 0.05 then
                surface.SetDrawColor(ac.r, ac.g, ac.b, math.floor(200 * s._h))
                surface.DrawRect(16, h - 2, w - 32, 2)
            end
            if iconMat then
                surface.SetDrawColor(C_WHITE) surface.SetMaterial(iconMat)
                surface.DrawTexturedRect(16, math.floor((h - 16) / 2), 16, 16)
                draw.SimpleText(lbl, "CLN_Btn", 40, h / 2, (hov or isActive) and C_WHITE or ac, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(lbl, "CLN_Btn", w / 2 + 3, h / 2, (hov or isActive) and C_WHITE or ac, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        btn.DoClick = function() surface.PlaySound("buttons/button14.wav") if onClick then onClick() end end
        return btn
    end

    local function CreateNeonBlock(parent, title, accentCol, iconMat, exactH)
        local blk = vgui.Create("DPanel", parent)
        blk:Dock(TOP) blk:DockMargin(0, 0, 8, 12) blk:DockPadding(14, 46, 14, 12)
        blk:SetTall(46 + 12 + (exactH or 40))
        blk.Paint = function(s, w, h)
            draw.RoundedBox(14, 0, 0, w, h, C_BLOCK)
            draw.RoundedBox(2, 12, 12, 5, 20, accentCol)
            local tx = 26
            if iconMat then surface.SetDrawColor(C_WHITE) surface.SetMaterial(iconMat) surface.DrawTexturedRect(24, 14, 16, 16) tx = 48 end
            draw.SimpleText(title, "CLN_Sub", tx, 22, accentCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.SetDrawColor(accentCol.r, accentCol.g, accentCol.b, 42) surface.DrawRect(12, 38, w - 24, 1)
        end
        return blk
    end

    -- Просмотр состава чужого клана
    net.Receive("CLN_SendClanRoster", function()
        local clen = tonumber(net.ReadUInt(32)) or 0
        if clen <= 0 or clen > 65000 then return end
        local tbl = util.JSONToTable(util.Decompress(net.ReadData(clen)) or "")
        if type(tbl) ~= "table" then return end
        if IsValid(CLN_ROSTER_FRAME) then CLN_ROSTER_FRAME:Remove() end
        CLN_ROSTER_FRAME = vgui.Create("DFrame")
        local f = CLN_ROSTER_FRAME
        f:SetSize(560, 580) f:Center() f:SetTitle("") f:MakePopup()
        if _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end f:ShowCloseButton(false) f:DockPadding(12, 70, 12, 12)
        f.Paint = function(s, w, h)
            draw.RoundedBox(16, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(16, 0, 0, w, 58, C_HEADER, true, true, false, false)
            draw.SimpleText("СОСТАВ КЛАНА: " .. string.upper(tostring(tbl.name or "")), "CLN_Title", 18, 29, C_CYAN, 0, 1)
        end
        local cb = CreatePillButton(f, "ЗАКРЫТЬ", C_MAGENTA, function() f:Close() end) cb:SetSize(100, 34) cb:SetPos(f:GetWide() - 112, 12)
        local scr = vgui.Create("DScrollPanel", f) scr:Dock(FILL) StyleScrollBar(scr)
        for _, m in ipairs(tbl.members or {}) do
            local r = scr:Add("DPanel") r:Dock(TOP) r:SetTall(44) r:DockMargin(0, 0, 6, 6)
            local role = (m.sid == m.leader_sid and "ЛИДЕР") or (m.rank or "Боец")
            local rCol = (m.sid == m.leader_sid and C_MAGENTA) or C_CYAN
            r.Paint = function(s, w, h)
                draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                draw.SimpleText(tostring(m.last_name or m.sid), "CLN_Sub", 14, h / 2, C_WHITE, 0, 1)
                draw.SimpleText(string.format("%s  |  Вклад: %d  |  Убийств: %d", role, tonumber(m.contribution) or 0, tonumber(m.kills) or 0), "CLN_Body", w - 14, h / 2, rCol, 2, 1)
            end
        end
    end)

    -- Паспорт / Досье участника клана
    local function OpenPassportUI(m, canEdit)
        if IsValid(CLN_PASS) then CLN_PASS:Remove() end
        local isOnline = player.GetBySteamID(m.sid) ~= false
        CLN_PASS = vgui.Create("DFrame")
        local f = CLN_PASS
        f:SetSize(480, 560) f:Center() f:SetTitle("") f:SetKeyboardInputEnabled(false) f:MakePopup() f:ShowCloseButton(false) f:DockPadding(14, 70, 14, 14)
        f.Paint = function(s, w, h)
            draw.RoundedBox(16, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(16, 0, 0, w, 58, C_HEADER, true, true, false, false)
            draw.SimpleText("ПАСПОРТ БОЙЦА: " .. tostring(m.last_name or m.sid), "CLN_Title", 18, 29, C_CYAN, 0, 1)
        end
        local cb = CreatePillButton(f, "ЗАКРЫТЬ", C_MAGENTA, function() f:Close() end) cb:SetSize(96, 34) cb:SetPos(f:GetWide() - 108, 12)
        local scr = vgui.Create("DScrollPanel", f) scr:Dock(FILL) StyleScrollBar(scr)

        local iBlk = CreateNeonBlock(scr, "ДАННЫЕ УЧАСТНИКА", isOnline and C_GREEN or C_MUTED, ICO.group, 110)
        local infoTxt = vgui.Create("DLabel", iBlk) infoTxt:Dock(FILL) infoTxt:SetFont("CLN_Body") infoTxt:SetTextColor(C_TEXT) infoTxt:SetWrap(true)
        infoTxt:SetText(string.format("Статус: %s\nВклад в казну: %d %s\nУбийств / Смертей: %d / %d\nДата вступления: %s",
            isOnline and "В СЕТИ" or "НЕ В СЕТИ", tonumber(m.contribution) or 0, CFG.Currency, tonumber(m.kills) or 0, tonumber(m.deaths) or 0, tostring(m.joined_date or "-")))

        if canEdit then
            local eBlk = CreateNeonBlock(scr, "РЕДАКТИРОВАНИЕ ПАСПОРТА", C_GOLD, ICO.wrench, 194)
            local rInp = vgui.Create("DTextEntry", eBlk) rInp:Dock(TOP) rInp:DockMargin(0,0,0,8) StyleInput(rInp, f, "Должность") rInp:SetValue(tostring(m.rank or ""))
            local rtInp = vgui.Create("DTextEntry", eBlk) rtInp:Dock(TOP) rtInp:DockMargin(0,0,0,8) StyleInput(rtInp, f, "Рейтинг доверия") rtInp:SetNumeric(true) rtInp:SetValue(tostring(m.rating or 0))
            local chInp = vgui.Create("DTextEntry", eBlk) chInp:Dock(TOP) chInp:DockMargin(0,0,0,8) StyleInput(chInp, f, "Заметка лидера...") chInp:SetValue(tostring(m.characteristic or ""))
            local sv = CreatePillButton(eBlk, "СОХРАНИТЬ ПАСПОРТ", C_GREEN, function()
                net.Start("CLN_Action") net.WriteString("edit_passport") net.WriteString(m.sid) net.WriteString(rInp:GetValue()) net.WriteInt(tonumber(rtInp:GetValue()) or 0, 32) net.WriteString(chInp:GetValue()) net.SendToServer() f:Close()
            end) sv:Dock(TOP)
        end

        if m.sid == LocalPlayer():SteamID() then
            local sBlk = CreateNeonBlock(scr, "ВАШ ЛИЧНЫЙ СТАТУС", C_CYAN, ICO.star, 90)
            local stInp = vgui.Create("DTextEntry", sBlk) stInp:Dock(TOP) stInp:DockMargin(0,0,0,8) StyleInput(stInp, f, "Ваш девиз или статус...") stInp:SetValue(tostring(m.status or ""))
            local bs = CreatePillButton(sBlk, "ОБНОВИТЬ СТАТУС", C_CYAN, function()
                net.Start("CLN_Action") net.WriteString("edit_status") net.WriteString(stInp:GetValue()) net.SendToServer() f:Close()
            end) bs:Dock(TOP)
        end
    end

    -- ========================================================================
    -- ГЛАВНЫЙ ТЕРМИНАЛ КЛАНОВ (!клан) - 9 ВКЛАДОК БЕЗ НАЛОЖЕНИЙ
    -- ========================================================================
    local ActiveClanTab = "overview"
    local SelectedAdminClanID = nil

    net.Receive("CLN_Menu", function()
        local clen = tonumber(net.ReadUInt(32)) or 0
        if clen <= 0 or clen > 65000 then return end
        local data = util.JSONToTable(util.Decompress(net.ReadData(clen)) or "")
        if type(data) ~= "table" then return end

        if IsValid(CLN_MAIN) then CLN_MAIN:Remove() end
        CLN_MAIN = vgui.Create("DFrame")
        local f = CLN_MAIN
        f:SetSize(math.min(ScrW() - 24, 1340), math.min(ScrH() - 24, 840))
        f:Center() f:SetTitle("") f:SetKeyboardInputEnabled(false) f:MakePopup() f:ShowCloseButton(false)
        f:DockPadding(12, 74, 12, 12)

        local d = data.clan
        local clanCol = C_CYAN
        if d then
            local sp = string.Explode(" ", d.clan_color or "0 234 255")
            clanCol = Color(SafeNum(sp[1], 0), SafeNum(sp[2], 234), SafeNum(sp[3], 255))
        end

        f.Paint = function(s, w, h)
            draw.RoundedBox(18, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(18, 0, 0, w, 64, C_HEADER, true, true, false, false)
            surface.SetDrawColor(clanCol) surface.DrawRect(0, 64, w * 0.55, 2)
            surface.SetDrawColor(C_MAGENTA) surface.DrawRect(w * 0.55, 64, w * 0.45, 2)
            surface.SetDrawColor(C_WHITE) surface.SetMaterial(ICO.shield) surface.DrawTexturedRect(18, 24, 16, 16)
            local titleStr = d and ("КЛАНОВЫЙ ТЕРМИНАЛ | " .. (d.tag ~= "" and ("[" .. d.tag .. "] ") or "") .. d.name) or "КЛАНОВЫЙ ТЕРМИНАЛ | СИНДИКАТ V5.0"
            draw.SimpleText(titleStr, "CLN_Hero", 44, 32, clanCol, 0, 1)
        end

        local refB = CreatePillButton(f, "ОБНОВИТЬ", C_CYAN, function() net.Start("CLN_Action") net.WriteString("refresh") net.SendToServer() end)
        refB:SetSize(116, 38) refB:SetPos(f:GetWide() - 242, 13)
        local clsB = CreatePillButton(f, "ЗАКРЫТЬ", C_MAGENTA, function() f:Close() end)
        clsB:SetSize(112, 38) clsB:SetPos(f:GetWide() - 120, 13)

        local nav = vgui.Create("DPanel", f) nav:Dock(LEFT) nav:SetWide(262) nav:DockMargin(0, 0, 10, 0) nav:DockPadding(10, 10, 10, 10)
        nav.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_NAV) end
        local content = vgui.Create("DPanel", f) content:Dock(FILL)
        content.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_NAV) end

        local function ClearC() for _, c in ipairs(content:GetChildren()) do c:Remove() end end

        local isBoss = d and (d.leader_sid == LocalPlayer():SteamID())
        local function CanDo(perm)
            if not d then return false end
            if isBoss then return true end
            if SafeNum(d.is_deputy, 0) == 1 and string.find(d.deputy_perms or "", perm, 1, true) then return true end
            for _, r in ipairs(data.customRanks or {}) do
                if SafeNum(r.id) == SafeNum(d.rank_id) and string.find(r.perms or "", perm, 1, true) then return true end
            end
            return false
        end

        -- ВКЛАДКА: ОБНОВЛЁННЫЕ ТОПЫ (КЛАНЫ / УБИЙСТВА / КАЗНА / АКТИВ)
        local function TabLeaderboard()
            ActiveClanTab = "rating" ClearC()
            local subNav = vgui.Create("DPanel", content) subNav:Dock(TOP) subNav:SetTall(44) subNav:DockMargin(10,10,10,4) subNav.Paint = function() end
            local body = vgui.Create("DScrollPanel", content) body:Dock(FILL) body:DockMargin(10,4,10,10) StyleScrollBar(body)

            local function ShowClansTop(sortMode)
                body:Clear()
                local list = table.Copy(data.allClans or {})
                if sortMode == "kills" then
                    table.sort(list, function(a, b) return SafeNum(a.kills) > SafeNum(b.kills) end)
                elseif sortMode == "balance" then
                    table.sort(list, function(a, b) return SafeNum(a.balance) > SafeNum(b.balance) end)
                else
                    table.sort(list, function(a, b)
                        if SafeNum(a.level) ~= SafeNum(b.level) then return SafeNum(a.level) > SafeNum(b.level) end
                        return SafeNum(a.kills) > SafeNum(b.kills)
                    end)
                end

                local sRow = vgui.Create("DPanel", body) sRow:Dock(TOP) sRow:SetTall(34) sRow:DockMargin(0,0,0,8) sRow.Paint = function() end
                local bs1 = CreatePillButton(sRow, "ПО УРОВНЮ", sortMode == "level" and C_GOLD or C_MUTED, function() ShowClansTop("level") end)
                local bs2 = CreatePillButton(sRow, "ПО УБИЙСТВАМ", sortMode == "kills" and C_RED or C_MUTED, function() ShowClansTop("kills") end)
                local bs3 = CreatePillButton(sRow, "ПО КАЗНЕ", sortMode == "balance" and C_GREEN or C_MUTED, function() ShowClansTop("balance") end)
                sRow.PerformLayout = function(_, w, h) local bw = math.floor((w-16)/3) bs1:SetPos(0,0) bs1:SetSize(bw,h) bs2:SetPos(bw+8,0) bs2:SetSize(bw,h) bs3:SetPos((bw+8)*2,0) bs3:SetSize(bw,h) end

                local blk = CreateNeonBlock(body, "ТОП КЛАНОВ СЕРВЕРА (" .. #list .. ")", C_GOLD, ICO.award, math.max(40, #list * 56))
                for idx, cl in ipairs(list) do
                    local sp = string.Explode(" ", cl.clan_color or "0 234 255")
                    local col = Color(SafeNum(sp[1],0), SafeNum(sp[2],234), SafeNum(sp[3],255))
                    local row = vgui.Create("DPanel", blk) row:Dock(TOP) row:SetTall(50) row:DockMargin(0,0,0,6)
                    row.Paint = function(s, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.RoundedBox(2, 6, 8, 4, h - 16, col)
                        local nm = string.format("#%d  %s%s  (Ур.%d)", idx, (cl.tag and cl.tag ~= "") and ("["..cl.tag.."] ") or "", cl.name, SafeNum(cl.level, 1))
                        draw.SimpleText(nm, "CLN_Sub", 18, 17, col, 0, 1)
                        draw.SimpleText(string.format("Убийств: %d | Побед: %d | Бойцов: %d | Казна: %d | %s", SafeNum(cl.kills), SafeNum(cl.wins), SafeNum(cl.mcount), SafeNum(cl.balance), SafeNum(cl.open_join)==1 and "ОТКРЫТ" or "По заявке"), "CLN_Body", 18, 36, C_MUTED, 0, 1)
                    end
                    local bAn = CreatePillButton(row, "СОСТАВ", col, function() net.Start("CLN_ReqClanRoster") net.WriteInt(SafeNum(cl.id), 32) net.SendToServer() end)
                    bAn:Dock(RIGHT) bAn:SetWide(110) bAn:DockMargin(4, 5, 6, 5)
                    if not data.inClan and SafeNum(cl.open_join) == 1 then
                        local bJ = CreatePillButton(row, "ВСТУПИТЬ", C_GREEN, function() net.Start("CLN_Action") net.WriteString("join_open") net.WriteInt(SafeNum(cl.id), 32) net.SendToServer() end)
                        bJ:Dock(RIGHT) bJ:SetWide(120) bJ:DockMargin(4, 5, 0, 5)
                    end
                end
            end

            local function ShowPlayerTop(title, accent, rows, fmtStat)
                body:Clear()
                local list = rows or {}
                local blk = CreateNeonBlock(body, title .. " (ТОП-" .. #list .. ")", accent, ICO.star, math.max(50, #list * 50))
                if #list == 0 then
                    local emp = vgui.Create("DLabel", blk) emp:Dock(TOP) emp:SetTall(36) emp:SetFont("CLN_Body") emp:SetTextColor(C_MUTED) emp:SetText("Пока нет данных.")
                    return
                end
                for idx, m in ipairs(list) do
                    local sp = string.Explode(" ", m.clan_color or "0 234 255")
                    local col = Color(SafeNum(sp[1],0), SafeNum(sp[2],234), SafeNum(sp[3],255))
                    local medalCol = (idx == 1) and C_GOLD or ((idx == 2) and C_TEXT or ((idx == 3) and C_CYAN or C_MUTED))
                    local row = vgui.Create("DPanel", blk) row:Dock(TOP) row:SetTall(44) row:DockMargin(0,0,0,6)
                    local statStr = fmtStat(m)
                    local tagStr = (m.tag and m.tag ~= "") and ("[" .. m.tag .. "] ") or ""
                    row.Paint = function(_, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                        draw.RoundedBox(2, 6, 7, 4, h - 14, col)
                        draw.SimpleText("#" .. idx .. "  " .. tostring(m.last_name or "Игрок") .. "   (" .. tagStr .. tostring(m.cname or "") .. ")", "CLN_Sub", 18, h * 0.5, medalCol, 0, 1)
                        draw.SimpleText(statStr, "CLN_Sub", w - 16, h * 0.5, accent, 2, 1)
                    end
                end
            end

            local bt1 = CreatePillButton(subNav, "ТОП КЛАНОВ", C_GOLD, function() ShowClansTop("level") end)
            local bt2 = CreatePillButton(subNav, "ТОП УБИЙСТВ", C_RED, function()
                ShowPlayerTop("ТОП БОЙЦОВ ПО УБИЙСТВАМ В КЛАНАХ", C_RED, data.topKills, function(m)
                    local k, dt = SafeNum(m.kills), SafeNum(m.deaths)
                    local kd = (dt > 0) and string.format("%.2f", k / dt) or tostring(k)
                    return string.format("%d убийств  |  K/D: %s", k, kd)
                end)
            end)
            local bt3 = CreatePillButton(subNav, "ТОП ПО КАЗНЕ", C_GREEN, function()
                ShowPlayerTop("ТОП ПО ПОПОЛНЕНИЮ КАЗНЫ КЛАНА", C_GREEN, data.topDonate, function(m)
                    return string.format("%d поинтов в казну", SafeNum(m.contribution))
                end)
            end)
            local bt4 = CreatePillButton(subNav, "ТОП ПО АКТИВУ", C_CYAN, function()
                ShowPlayerTop("ТОП ПО АКТИВНОСТИ В КЛАНАХ", C_CYAN, data.topActivity, function(m)
                    local mins = SafeNum(m.activity_mins)
                    local hrs = math.floor(mins / 60)
                    local rm = mins % 60
                    return (hrs > 0) and string.format("%d ч. %d мин.", hrs, rm) or string.format("%d мин.", rm)
                end)
            end)
            subNav.PerformLayout = function(_, w, h)
                local bw = math.floor((w - 24) / 4)
                bt1:SetPos(0, 0) bt1:SetSize(bw, h)
                bt2:SetPos(bw + 8, 0) bt2:SetSize(bw, h)
                bt3:SetPos((bw + 8) * 2, 0) bt3:SetSize(bw, h)
                bt4:SetPos((bw + 8) * 3, 0) bt4:SetSize(bw, h)
            end
            ShowClansTop("level")
        end

        -- ВКЛАДКА: ПАНЕЛЬ ДЕДУШКИ (ТОЛЬКО SUPERADMIN!)
        local function TabDedushka()
            ActiveClanTab = "dedushka" ClearC()
            local sc = data.sysCfg or {}
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            local cfgItems = {
                { "require_license",  "Требовать лицензию clan_license в PS1 (0/1)", 0, 1 },
                { "create_cost",      "Цена создания клана в поинтах PS1",           0, 5000000 },
                { "base_max_members", "Базовый лимит участников клана",              3, 100 },
                { "max_tag_len",      "Макс. длина тега [TAG]",                      2, 10 },
                { "war_duration_min", "Длительность клановой войны (мин)",           5, 180 },
                { "war_cooldown_min", "Перезарядка между войнами (мин)",             0, 360 },
                { "xp_multiplier",    "Множитель опыта кланов (%)",                  10, 1000 },
                { "perks_enabled",    "Включить перки клана (Броня/HP/Скорость 0/1)",0, 1 },
                { "base_tp_enabled",  "Включить телепорт на базу !кбаза (0/1)",      0, 1 },
                { "base_tp_cd",       "Кулдаун телепорта на базу (сек)",             5, 600 },
                { "ff_override",      "Огонь по своим (0=Лидер, 1=Вкл, 2=Выкл)",     0, 2 }
            }
            -- Глобальная галочка Дедушки: урон между союзными кланами (сохраняется в SQLite!)
            local allyDmgOn = (SafeNum(sc.ally_damage, 0) == 1)
            local aBlk = CreateNeonBlock(scr, "ДИПЛОМАТИЯ И УРОН МЕЖДУ СОЮЗНЫМИ КЛАНАМИ (ГЛОБАЛЬНО)", allyDmgOn and C_RED or C_GREEN, ICO.shield, 54)
            local allyChk = vgui.Create("DCheckBoxLabel", aBlk)
            allyChk:Dock(TOP) allyChk:SetTall(36) allyChk:SetFont("CLN_Sub")
            allyChk:SetTextColor(allyDmgOn and C_RED or C_GREEN)
            allyChk:SetText(allyDmgOn and "Урон между союзными кланами: ВКЛЮЧЁН (союзники могут ранить друг друга)" or "Урон между союзными кланами: ОТКЛЮЧЁН (союзники защищены от урона)")
            allyChk:SetValue(allyDmgOn)
            allyChk.OnChange = function(_, val)
                net.Start("CLN_Action")
                net.WriteString("admin_set_sys_cfg")
                net.WriteString("ally_damage")
                net.WriteInt(val and 1 or 0, 32)
                net.SendToServer()
            end

            local gBlk = CreateNeonBlock(scr, "ГЛОБАЛЬНЫЕ НАСТРОЙКИ КЛАНОВОЙ СИСТЕМЫ (ПАНЕЛЬ ДЕДУШКИ)", C_MAGENTA, ICO.key, #cfgItems * 52)
            for _, it in ipairs(cfgItems) do
                local r = vgui.Create("DPanel", gBlk) r:Dock(TOP) r:SetTall(46) r:DockMargin(0,0,0,6)
                r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(it[2], "CLN_Body", 14, h/2, C_TEXT, 0, 1) end
                local nw = vgui.Create("DNumberWang", r) nw:Dock(RIGHT) nw:SetWide(110) nw:DockMargin(6, 9, 8, 9) nw:SetMinMax(it[3], it[4]) nw:SetValue(SafeNum(sc[it[1]], it[3]))
                local sb = CreatePillButton(r, "СОХРАНИТЬ", C_GREEN, function()
                    net.Start("CLN_Action") net.WriteString("admin_set_sys_cfg") net.WriteString(it[1]) net.WriteInt(tonumber(nw:GetValue()) or 0, 32) net.SendToServer()
                end) sb:Dock(RIGHT) sb:SetWide(124) sb:DockMargin(6, 4, 0, 4)
            end

            -- Прямое управление любым кланом на сервере
            local clans = data.allClans or {}
            if not SelectedAdminClanID and clans[1] then SelectedAdminClanID = SafeNum(clans[1].id) end
            local mBlk = CreateNeonBlock(scr, "ПРЯМОЕ УПРАВЛЕНИЕ ЛЮБЫМ КЛАНОМ СЕРВЕРА", C_RED, ICO.wrench, 180)
            local combo = vgui.Create("DComboBox", mBlk) combo:Dock(TOP) combo:SetTall(36) combo:DockMargin(0,0,0,8) combo:SetFont("CLN_Body")
            for _, cl in ipairs(clans) do combo:AddChoice(string.format("#%d %s (Ур.%d | Казна: %d)", SafeNum(cl.id), cl.name, SafeNum(cl.level,1), SafeNum(cl.balance)), SafeNum(cl.id)) end
            combo.OnSelect = function(_, _, _, val) SelectedAdminClanID = SafeNum(val) end
            if clans[1] then combo:ChooseOptionID(1) end

            local iRow = vgui.Create("DPanel", mBlk) iRow:Dock(TOP) iRow:SetTall(36) iRow:DockMargin(0,0,0,8) iRow.Paint = function() end
            local vNum = vgui.Create("DTextEntry", iRow) vNum:Dock(LEFT) vNum:SetWide(180) vNum:DockMargin(0,0,8,0) StyleInput(vNum, f, "Число (Казна/XP)") vNum:SetValue("10000")
            local vTxt = vgui.Create("DTextEntry", iRow) vTxt:Dock(FILL) StyleInput(vTxt, f, "Новое имя клана (для переименования)...")

            local bRow = vgui.Create("DPanel", mBlk) bRow:Dock(TOP) bRow:SetTall(42) bRow.Paint = function() end
            local abtns = {
                CreatePillButton(bRow, "+ КАЗНА", C_GREEN, function() net.Start("CLN_Action") net.WriteString("admin_edit_clan") net.WriteString("give_bal") net.WriteInt(SelectedAdminClanID or 0, 32) net.WriteInt(tonumber(vNum:GetValue()) or 0, 32) net.WriteString("") net.SendToServer() end),
                CreatePillButton(bRow, "+ ОПЫТ XP", C_CYAN, function() net.Start("CLN_Action") net.WriteString("admin_edit_clan") net.WriteString("give_xp") net.WriteInt(SelectedAdminClanID or 0, 32) net.WriteInt(tonumber(vNum:GetValue()) or 0, 32) net.WriteString("") net.SendToServer() end),
                CreatePillButton(bRow, "СБРОС ВКЛАДОВ", C_RED, function() net.Start("CLN_Action") net.WriteString("admin_edit_clan") net.WriteString("reset_contribs") net.WriteInt(SelectedAdminClanID or 0, 32) net.WriteInt(0, 32) net.WriteString("") net.SendToServer() end),
                CreatePillButton(bRow, "ПЕРЕИМЕНОВАТЬ", C_GOLD, function() net.Start("CLN_Action") net.WriteString("admin_edit_clan") net.WriteString("rename") net.WriteInt(SelectedAdminClanID or 0, 32) net.WriteInt(0, 32) net.WriteString(vTxt:GetValue()) net.SendToServer() end),
                CreatePillButton(bRow, "РАСПУСТИТЬ КЛАН", C_RED, function() net.Start("CLN_Action") net.WriteString("admin_edit_clan") net.WriteString("disband") net.WriteInt(SelectedAdminClanID or 0, 32) net.WriteInt(0, 32) net.WriteString("") net.SendToServer() end)
            }
            bRow.PerformLayout = function(s, w, h) local bw = math.floor((w - 24) / 4) for i, b in ipairs(abtns) do b:SetPos((i-1)*(bw+8), 0) b:SetSize(bw, h) end end

            local wars = data.activeWarsAll or {}
            if #wars > 0 then
                local wBlk = CreateNeonBlock(scr, "АКТИВНЫЕ ВОЙНЫ НА СЕРВЕРЕ (" .. #wars .. ")", C_RED, ICO.bomb, #wars * 50)
                for _, w in ipairs(wars) do
                    local wr = vgui.Create("DPanel", wBlk) wr:Dock(TOP) wr:SetTall(44) wr:DockMargin(0,0,0,6)
                    wr.Paint = function(s, pw, ph) draw.RoundedBox(10, 0, 0, pw, ph, C_CARD) draw.SimpleText(string.format("%s (%d) VS (%d) %s", w.name_a, SafeNum(w.score_a), SafeNum(w.score_b), w.name_b), "CLN_Sub", 14, ph/2, C_WHITE, 0, 1) end
                    local be = CreatePillButton(wr, "ЗАВЕРШИТЬ", C_RED, function() net.Start("CLN_Action") net.WriteString("admin_end_war") net.WriteInt(SafeNum(w.id), 32) net.SendToServer() end)
                    be:Dock(RIGHT) be:SetWide(130) be:DockMargin(4, 4, 6, 4)
                end
            end
        end

        if not data.inClan then
            local function TabCreate()
                ActiveClanTab = "create" ClearC()
                local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)
                local cBlk = CreateNeonBlock(scr, "ОСНОВАТЬ НОВЫЙ КЛАН", C_MAGENTA, ICO.star, 210)
                local reqTxt = vgui.Create("DLabel", cBlk) reqTxt:Dock(TOP) reqTxt:SetTall(28) reqTxt:SetFont("CLN_Sub") reqTxt:SetTextColor(data.canCreate and C_GREEN or C_RED)
                reqTxt:SetText(data.canCreate and ("Доступ разрешен! Стоимость создания: " .. tostring(data.createCost or 0) .. " " .. CFG.Currency) or "Требуется лицензия 'clan_license' в PointShop 1!")
                local nInp = vgui.Create("DTextEntry", cBlk) nInp:Dock(TOP) nInp:DockMargin(0,10,0,10) StyleInput(nInp, f, "Название нового клана (от 3 символов)...")
                local tInp = vgui.Create("DTextEntry", cBlk) tInp:Dock(TOP) tInp:DockMargin(0,0,0,14) StyleInput(tInp, f, "Короткий тег [TAG] (до 6 символов)...")
                local bc = CreatePillButton(cBlk, "ОСНОВАТЬ КЛАН", C_GREEN, function()
                    net.Start("CLN_Action") net.WriteString("create") net.WriteString(nInp:GetValue()) net.WriteString(tInp:GetValue()) net.SendToServer()
                end, false, ICO.tick) bc:Dock(TOP) bc:SetTall(46)
            end

            local navScroll = vgui.Create("DScrollPanel", nav) navScroll:Dock(FILL) StyleScrollBar(navScroll)
            local b1 = CreatePillButton(navScroll, "ОСНОВАТЬ КЛАН", C_MAGENTA, TabCreate, ActiveClanTab == "create", ICO.star) b1:Dock(TOP) b1:DockMargin(0,0,4,8) b1:SetTall(44)
            local b2 = CreatePillButton(navScroll, "РЕЙТИНГ КЛАНОВ", C_GOLD, TabLeaderboard, ActiveClanTab == "rating", ICO.award) b2:Dock(TOP) b2:DockMargin(0,0,4,8) b2:SetTall(44)
            if data.isSuper then
                local b3 = CreatePillButton(navScroll, "ПАНЕЛЬ ДЕДУШКИ", C_RED, TabDedushka, ActiveClanTab == "dedushka", ICO.key) b3:Dock(TOP) b3:DockMargin(0,0,4,8) b3:SetTall(44)
            end
            if ActiveClanTab == "dedushka" and data.isSuper then TabDedushka() elseif ActiveClanTab == "rating" then TabLeaderboard() else TabCreate() end
            return
        end

        -- ====================================================================
        -- ВКЛАДКИ ДЛЯ УЧАСТНИКА / ЛИДЕРА КЛАНА
        -- ====================================================================
        local function TabOverview()
            ActiveClanTab = "overview" ClearC()
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            -- Карточки статуса + Прогресс уровня
            local mBlk = CreateNeonBlock(scr, "ЦЕНТР УПРАВЛЕНИЯ КЛАНОМ", clanCol, ICO.shield, 152)
            local rowC = vgui.Create("DPanel", mBlk) rowC:Dock(TOP) rowC:SetTall(86) rowC:DockMargin(0,0,0,10) rowC.Paint = function() end
            local cards = {
                { "УРОВЕНЬ КЛАНА", "УР. " .. tostring(d.level or 1), "XP: " .. tostring(d.xp or 0) .. " / " .. tostring(data.nextLvlXP or 500), C_CYAN },
                { "КАЗНА КЛАНА",   tostring(d.balance or 0) .. " P", "Дивиденды: " .. tostring(d.salary or 0) .. " / " .. math.Round(SafeNum(d.interval,3600)/60) .. "м", C_GREEN },
                { "БОЕВАЯ СЛАВА",  tostring(d.wins or 0) .. " ПОБЕД", "Поражений: " .. tostring(d.losses or 0) .. " | Убийств: " .. tostring(d.clan_kills or 0), C_GOLD },
                { "СОСТАВ",        tostring(#(data.roster or {})) .. " / " .. tostring(data.maxMembers or 12), data.allyName and ("Союз: " .. data.allyName) or "Союза нет", C_PURPLE }
            }
            local cPnls = {}
            for _, c in ipairs(cards) do
                local cp = vgui.Create("DPanel", rowC)
                cp.Paint = function(s, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, C_CARD) draw.RoundedBox(2, 0, 12, 4, h - 24, c[4])
                    draw.SimpleText(c[1], "CLN_Btn", 14, 18, C_MUTED, 0, 1)
                    draw.SimpleText(c[2], "CLN_Val", 14, 44, c[4], 0, 1)
                    draw.SimpleText(c[3], "CLN_Body", 14, 69, C_TEXT, 0, 1)
                end
                table.insert(cPnls, cp)
            end
            rowC.PerformLayout = function(s, w, h) local cw = math.floor((w - 24) / 4) for i, cp in ipairs(cPnls) do cp:SetPos((i-1)*(cw+8), 0) cp:SetSize(cw, h) end end

            -- Полоса XP
            local xpFrac = math.Clamp(SafeNum(d.xp, 0) / math.max(1, SafeNum(data.nextLvlXP, 500)), 0, 1)
            local xpBar = vgui.Create("DPanel", mBlk) xpBar:Dock(TOP) xpBar:SetTall(24)
            xpBar.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, C_BAR_BG)
                draw.RoundedBox(8, 0, 0, math.floor(w * xpFrac), h, clanCol)
                draw.SimpleText(SafeNum(d.level, 1) >= 100 and "МАКСИМАЛЬНЫЙ УРОВЕНЬ КЛАНА (100 / 100)" or string.format("ПРОГРЕСС УРОВНЯ (%d/100): %d / %d XP (%.0f%%)", SafeNum(d.level, 1), SafeNum(d.xp), SafeNum(data.nextLvlXP, 650), xpFrac * 100), "CLN_Btn", w/2, h/2, C_WHITE, 1, 1)
            end

            -- Казна, База и Оповещение
            local aBlk = CreateNeonBlock(scr, "ДЕЙСТВИЯ, КАЗНА И КЛАНОВОЕ ОПОВЕЩЕНИЕ", C_GREEN, ICO.coins, 106)
            local r1 = vgui.Create("DPanel", aBlk) r1:Dock(TOP) r1:SetTall(42) r1:DockMargin(0,0,0,10) r1.Paint = function() end
            local btns1 = {
                CreatePillButton(r1, "ПОПОЛНИТЬ КАЗНУ", C_GREEN, function()
                    Derma_StringRequest("Казна клана", "Сумма взноса:", "1000", function(v) net.Start("CLN_Action") net.WriteString("deposit") net.WriteInt(tonumber(v) or 0, 32) net.SendToServer() end)
                end, false, ICO.coins),
                CreatePillButton(r1, "ТП НА БАЗУ (!кбаза)", C_CYAN, function() net.Start("CLN_Action") net.WriteString("tp_base") net.SendToServer() end, false, ICO.world),
                CreatePillButton(r1, isBoss and "РАСПУСТИТЬ КЛАН" or "ПОКИНУТЬ КЛАН", C_RED, function()
                    Derma_Query("Вы уверены? Действие необратимо!", "Подтверждение", "Да", function() net.Start("CLN_Action") net.WriteString(isBoss and "disband" or "leave") net.SendToServer() f:Close() end, "Отмена", function() end)
                end, false, ICO.cross)
            }
            if CanDo("bank") then
                table.insert(btns1, 2, CreatePillButton(r1, "СНЯТЬ ИЗ КАЗНЫ", C_GOLD, function()
                    Derma_StringRequest("Вывод из казны", "Сумма вывода:", "1000", function(v) net.Start("CLN_Action") net.WriteString("withdraw") net.WriteInt(tonumber(v) or 0, 32) net.SendToServer() end)
                end))
            end
            r1.PerformLayout = function(s, w, h) local n = #btns1 local bw = math.floor((w - (n-1)*8) / n) for i, b in ipairs(btns1) do b:SetPos((i-1)*(bw+8), 0) b:SetSize(bw, h) end end

            local r2 = vgui.Create("DPanel", aBlk) r2:Dock(TOP) r2:SetTall(40) r2.Paint = function() end
            local annInp = vgui.Create("DTextEntry", r2) annInp:Dock(FILL) annInp:DockMargin(0,0,8,0) StyleInput(annInp, f, "Текст экранного оповещения для всех бойцов клана...")
            local bAnn = CreatePillButton(r2, "ОПОВЕСТИТЬ КЛАН", C_MAGENTA, function()
                net.Start("CLN_Action") net.WriteString("clan_announce") net.WriteString(annInp:GetValue()) net.SendToServer() annInp:SetValue("")
            end, false, ICO.sound) bAnn:Dock(RIGHT) bAnn:SetWide(200)

            -- Манифест / MOTD
            local dBlk = CreateNeonBlock(scr, "ИДЕОЛОГИЯ И СООБЩЕНИЕ ДНЯ (Чат клана: !ч текст)", clanCol, ICO.book, 120)
            local lbl = vgui.Create("DLabel", dBlk) lbl:Dock(FILL) lbl:SetFont("CLN_Body") lbl:SetTextColor(C_TEXT) lbl:SetWrap(true) lbl:SetContentAlignment(7)
            lbl:SetText("СООБЩЕНИЕ ДНЯ: " .. ((d.motd and d.motd ~= "") and d.motd or "Не установлено") .. "\n\nИДЕОЛОГИЯ:\n" .. ((d.description and d.description ~= "") and d.description or "Идеология еще не заполнена лидером."))
        end

        local function TabMembers()
            ActiveClanTab = "members" ClearC()
            local roster = data.roster or {}
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)
            local extra = CanDo("invite") and 50 or 0
            local blk = CreateNeonBlock(scr, "ЛИЧНЫЙ СОСТАВ КЛАНА (" .. #roster .. " / " .. tostring(data.maxMembers or 12) .. ")", C_CYAN, ICO.group, extra + math.max(40, #roster * 56))

            if CanDo("invite") then
                local bi = CreatePillButton(blk, "ПРИГЛАСИТЬ ИГРОКА В КЛАН", C_GREEN, function()
                    local m = DermaMenu()
                    for _, pl in ipairs(player.GetAll()) do
                        if IsValid(pl) and pl ~= LocalPlayer() and pl:GetNWInt("CLN_ID", 0) == 0 then
                            m:AddOption(pl:Nick(), function() net.Start("CLN_Action") net.WriteString("invite") net.WriteEntity(pl) net.SendToServer() end)
                        end
                    end
                    m:Open()
                end, false, ICO.tick)
                bi:Dock(TOP) bi:DockMargin(0, 0, 0, 10)
            end

            for _, m in ipairs(roster) do
                local isOn = player.GetBySteamID(m.sid) ~= false
                local row = vgui.Create("DPanel", blk) row:Dock(TOP) row:SetTall(50) row:DockMargin(0, 0, 0, 6)
                row.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.RoundedBox(2, 6, 8, 4, h - 16, isOn and C_GREEN or C_MUTED)
                    draw.SimpleText(tostring(m.last_name or m.sid) .. "  [" .. tostring(m.rank or "Боец") .. "]", "CLN_Sub", 18, 17, isOn and C_WHITE or C_MUTED, 0, 1)
                    draw.SimpleText(string.format("%s | Вклад: %d | K/D: %d/%d | Рейтинг: %d", isOn and "В СЕТИ" or "ОФФЛАЙН", SafeNum(m.contribution), SafeNum(m.kills), SafeNum(m.deaths), SafeNum(m.rating)), "CLN_Body", 18, 36, C_MUTED, 0, 1)
                end
                if CanDo("kick") and m.sid ~= LocalPlayer():SteamID() and m.sid ~= d.leader_sid then
                    local bk = CreatePillButton(row, "ИЗГНАТЬ", C_RED, function() net.Start("CLN_Action") net.WriteString("kick") net.WriteString(m.sid) net.SendToServer() end)
                    bk:Dock(RIGHT) bk:SetWide(100) bk:DockMargin(4, 5, 6, 5)
                end
                if CanDo("ranks") and m.sid ~= d.leader_sid and #(data.customRanks or {}) > 0 then
                    local br = CreatePillButton(row, "РАНГ", C_PURPLE, function()
                        local dm = DermaMenu()
                        for _, cr in ipairs(data.customRanks) do
                            dm:AddOption(cr.name, function() net.Start("CLN_Action") net.WriteString("assign_custom_rank") net.WriteString(m.sid) net.WriteInt(SafeNum(cr.id), 32) net.SendToServer() end)
                        end
                        dm:Open()
                    end) br:Dock(RIGHT) br:SetWide(84) br:DockMargin(4, 5, 0, 5)
                end
                local bp = CreatePillButton(row, "ПАСПОРТ", clanCol, function() OpenPassportUI(m, CanDo("passport") and m.sid ~= d.leader_sid) end)
                bp:Dock(RIGHT) bp:SetWide(104) bp:DockMargin(4, 5, 0, 5)
            end
        end

        local function TabCustomRanks()
            ActiveClanTab = "ranks" ClearC()
            local cRanks = data.customRanks or {}
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            local cBlk = CreateNeonBlock(scr, "СОЗДАТЬ КАСТОМНЫЙ РАНГ В КЛАНЕ", C_PURPLE, ICO.star, 200)
            local r1 = vgui.Create("DPanel", cBlk) r1:Dock(TOP) r1:SetTall(36) r1:DockMargin(0,0,0,8) r1.Paint = function() end
            local rnInp = vgui.Create("DTextEntry", r1) rnInp:Dock(FILL) rnInp:DockMargin(0,0,8,0) StyleInput(rnInp, f, "Название ранга (напр. Офицер / Казначей / Командир)...")
            local rpInp = vgui.Create("DTextEntry", r1) rpInp:Dock(RIGHT) rpInp:SetWide(120) StyleInput(rpInp, f, "Приоритет") rpInp:SetNumeric(true) rpInp:SetValue("50")

            local permMap = {
                { "invite", "Приглашать" }, { "kick", "Изгонять" }, { "settings", "Настройки" }, { "passport", "Паспорта" },
                { "war", "Войны" }, { "bank", "Казна" }, { "announce", "Оповещения" }, { "base", "База" }, { "ranks", "Ранги" }
            }
            local chosenPerms = {}
            local pRow1 = vgui.Create("DPanel", cBlk) pRow1:Dock(TOP) pRow1:SetTall(36) pRow1:DockMargin(0,0,0,6) pRow1.Paint = function() end
            local pRow2 = vgui.Create("DPanel", cBlk) pRow2:Dock(TOP) pRow2:SetTall(36) pRow2:DockMargin(0,0,0,10) pRow2.Paint = function() end
            for i, pm in ipairs(permMap) do
                local targetRow = (i <= 5) and pRow1 or pRow2
                local cb = vgui.Create("DCheckBoxLabel", targetRow) cb:Dock(LEFT) cb:SetWide(135) cb:SetText(pm[2]) cb:SetFont("CLN_Body") cb:SetTextColor(C_TEXT)
                cb.OnChange = function(_, v) chosenPerms[pm[1]] = v end
            end

            local bAdd = CreatePillButton(cBlk, "СОЗДАТЬ РАНГ В КЛАНЕ", C_GREEN, function()
                local pl = {} for k, v in pairs(chosenPerms) do if v then table.insert(pl, k) end end
                net.Start("CLN_Action") net.WriteString("save_custom_rank") net.WriteInt(0, 32) net.WriteString(rnInp:GetValue())
                net.WriteInt(tonumber(rpInp:GetValue()) or 10, 32) net.WriteString("0 234 255") net.WriteString(table.concat(pl, ",")) net.SendToServer()
            end, false, ICO.tick) bAdd:Dock(TOP) bAdd:SetTall(42)

            local lBlk = CreateNeonBlock(scr, "СУЩЕСТВУЮЩИЕ РАНГИ КЛАНА (" .. #cRanks .. ")", C_CYAN, ICO.group, math.max(36, #cRanks * 52))
            for _, cr in ipairs(cRanks) do
                local r = vgui.Create("DPanel", lBlk) r:Dock(TOP) r:SetTall(46) r:DockMargin(0,0,0,6)
                r.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                    draw.SimpleText(string.format("%s (Приоритет: %d)  |  Права: %s", cr.name, SafeNum(cr.priority), cr.perms ~= "" and cr.perms or "Базовые"), "CLN_Body", 14, h/2, C_TEXT, 0, 1)
                end
                local bd = CreatePillButton(r, "УДАЛИТЬ", C_RED, function() net.Start("CLN_Action") net.WriteString("delete_custom_rank") net.WriteInt(SafeNum(cr.id), 32) net.SendToServer() end)
                bd:Dock(RIGHT) bd:SetWide(100) bd:DockMargin(4, 4, 6, 4)
            end
        end

        local function TabWars()
            ActiveClanTab = "wars" ClearC()
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            if data.incomingWar then
                local inc = data.incomingWar
                local iBlk = CreateNeonBlock(scr, "ВХОДЯЩИЙ ВЫЗОВ НА ВОЙНУ!", C_RED, ICO.bomb, 96)
                local il = vgui.Create("DLabel", iBlk) il:Dock(TOP) il:SetTall(28) il:SetFont("CLN_Sub") il:SetTextColor(C_GOLD)
                il:SetText(string.format("Клан '%s' вызывает вас! Ставка: %d %s | Причина: %s", inc.fromName, SafeNum(inc.prize), CFG.Currency, inc.reason))
                local ir = vgui.Create("DPanel", iBlk) ir:Dock(TOP) ir:SetTall(42) ir:DockMargin(0,8,0,0) ir.Paint = function() end
                local bAc = CreatePillButton(ir, "ПРИНЯТЬ ВОЙНУ", C_GREEN, function() net.Start("CLN_Action") net.WriteString("accept_war") net.SendToServer() end)
                local bDc = CreatePillButton(ir, "ОТКЛОНИТЬ", C_RED, function() net.Start("CLN_Action") net.WriteString("decline_war") net.SendToServer() end)
                ir.PerformLayout = function(s, w, h) local bw = math.floor((w-10)/2) bAc:SetPos(0,0) bAc:SetSize(bw,h) bDc:SetPos(bw+10,0) bDc:SetSize(bw,h) end
            end

            if data.activeWar then
                local w = data.activeWar
                local aBlk = CreateNeonBlock(scr, "ИДЕТ КЛАНОВАЯ ВОЙНА!", C_MAGENTA, ICO.bomb, 100)
                local wl = vgui.Create("DLabel", aBlk) wl:Dock(TOP) wl:SetTall(34) wl:SetFont("CLN_Hero") wl:SetTextColor(C_WHITE)
                wl:SetText(string.format("%s  [ %d  :  %d ]  %s   |   Приз: %d %s", w.name_a, SafeNum(w.score_a), SafeNum(w.score_b), w.name_b, SafeNum(w.prize), CFG.Currency))
                if isBoss then
                    local bs = CreatePillButton(aBlk, "СДАТЬСЯ И ЗАВЕРШИТЬ ВОЙНУ", C_RED, function() net.Start("CLN_Action") net.WriteString("surrender_war") net.SendToServer() end)
                    bs:Dock(TOP) bs:DockMargin(0, 10, 0, 0)
                end
            else
                local dBlk = CreateNeonBlock(scr, "ОБЪЯВИТЬ КЛАНОВУЮ ВОЙНУ", C_RED, ICO.bomb, 190)
                local selEnemy = 0
                local cb = vgui.Create("DComboBox", dBlk) cb:Dock(TOP) cb:SetTall(36) cb:DockMargin(0,0,0,8) cb:SetFont("CLN_Body") cb:SetValue("Выберите вражеский клан...")
                for _, cl in ipairs(data.allClans or {}) do if SafeNum(cl.id) ~= SafeNum(d.cid) then cb:AddChoice(cl.name .. " (Ур." .. SafeNum(cl.level,1) .. ")", SafeNum(cl.id)) end end
                cb.OnSelect = function(_, _, _, val) selEnemy = SafeNum(val) end
                local prInp = vgui.Create("DTextEntry", dBlk) prInp:Dock(TOP) prInp:DockMargin(0,0,0,8) StyleInput(prInp, f, "Ставка из казны (0 = без ставки)") prInp:SetNumeric(true) prInp:SetValue("5000")
                local rsInp = vgui.Create("DTextEntry", dBlk) rsInp:Dock(TOP) rsInp:DockMargin(0,0,0,10) StyleInput(rsInp, f, "Причина войны...")
                local bw = CreatePillButton(dBlk, "БРОСИТЬ ВЫЗОВ НА ВОЙНУ", C_RED, function()
                    net.Start("CLN_Action") net.WriteString("declare_war") net.WriteInt(selEnemy, 32) net.WriteInt(tonumber(prInp:GetValue()) or 0, 32) net.WriteString(rsInp:GetValue()) net.SendToServer()
                end, false, ICO.bomb) bw:Dock(TOP) bw:SetTall(42)
            end

            local alBlk = CreateNeonBlock(scr, "ДИПЛОМАТИЯ И АЛЬЯНСЫ (СОЮЗНИКИ НЕ РАНЯТ ДРУГ ДРУГА)", C_CYAN, ICO.world, 96)
            local selAlly = 0
            local acb = vgui.Create("DComboBox", alBlk) acb:Dock(TOP) acb:SetTall(36) acb:DockMargin(0,0,0,8) acb:SetFont("CLN_Body") acb:SetValue(data.allyName and ("Текущий союз: " .. data.allyName) or "Выберите союзный клан...")
            for _, cl in ipairs(data.allClans or {}) do if SafeNum(cl.id) ~= SafeNum(d.cid) then acb:AddChoice(cl.name, SafeNum(cl.id)) end end
            acb.OnSelect = function(_, _, _, val) selAlly = SafeNum(val) end
            local ar = vgui.Create("DPanel", alBlk) ar:Dock(TOP) ar:SetTall(40) ar.Paint = function() end
            local bS = CreatePillButton(ar, "ПРЕДЛОЖИТЬ СОЮЗ", C_GREEN, function() net.Start("CLN_Action") net.WriteString("set_ally") net.WriteInt(selAlly, 32) net.SendToServer() end)
            local bB = CreatePillButton(ar, "РАЗОРВАТЬ СОЮЗ", C_RED, function() net.Start("CLN_Action") net.WriteString("set_ally") net.WriteInt(0, 32) net.SendToServer() end)
            ar.PerformLayout = function(s, w, h) local bw = math.floor((w-10)/2) bS:SetPos(0,0) bS:SetSize(bw,h) bB:SetPos(bw+10,0) bB:SetSize(bw,h) end
        end

        local function TabPerksAndQuests()
            ActiveClanTab = "perks" ClearC()
            local q = data.quests or {}
            local mask = math.floor(SafeNum(q.claimed_mask, 0))
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            local eM = (_G.Ironclad and _G.Ironclad.GetEconomyMultiplier) and _G.Ironclad.GetEconomyMultiplier() or 1.0
            local qDefs = {
                { 1, 1,  string.format("Боевая разминка: 15 убийств ИГРОКОВ (+200 XP | +%d)", math.floor(800*eM)),     SafeNum(q.q_kills),   15 },
                { 2, 2,  string.format("Охота на врагов: 40 убийств ИГРОКОВ (+550 XP | +%d)", math.floor(2200*eM)),    SafeNum(q.q_kills),   40 },
                { 3, 4,  string.format("Кровавое доминирование: 100 ИГРОКОВ (+1400 XP | +%d)", math.floor(5500*eM)),   SafeNum(q.q_kills),   100 },
                { 4, 8,  string.format("Зачистка карты: 30 NPC (+150 XP | +%d)", math.floor(450*eM)),                  SafeNum(q.q_npcs),    30 },
                { 5, 16, string.format("Сплочённость: 120 мин онлайна клана (+250 XP | +%d)", math.floor(900*eM)),     SafeNum(q.q_online),  120 },
                { 6, 32, string.format("Честная казна: чистый взнос 3000 (+180 XP | +%d)", math.floor(600*eM)),        SafeNum(q.q_deposit), 3000 },
            }
            local qBlk = CreateNeonBlock(scr, "ЕЖЕДНЕВНЫЕ ЗАДАНИЯ КЛАНА (УБИЙСТВА ИГРОКОВ, ОНЛАЙН И КАЗНА)", C_GOLD, ICO.star, #qDefs * 56)
            for _, qd in ipairs(qDefs) do
                local done = qd[4] >= qd[5]
                local claimed = bit.band(mask, qd[2]) ~= 0
                local r = vgui.Create("DPanel", qBlk) r:Dock(TOP) r:SetTall(50) r:DockMargin(0,0,0,6)
                r.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                    draw.SimpleText(qd[3], "CLN_Sub", 14, 17, done and C_GREEN or C_TEXT, 0, 1)
                    draw.SimpleText(string.format("Прогресс: %d / %d", math.min(qd[4], qd[5]), qd[5]), "CLN_Body", 14, 36, C_MUTED, 0, 1)
                end
                local btn = CreatePillButton(r, claimed and "ПОЛУЧЕНО" or (done and "ЗАБРАТЬ НАГРАДУ" or "В ПРОЦЕССЕ"), claimed and C_MUTED or (done and C_GREEN or C_GOLD), function()
                    if done and not claimed then net.Start("CLN_Action") net.WriteString("claim_quest") net.WriteInt(qd[1], 8) net.SendToServer() end
                end)
                btn:Dock(RIGHT) btn:SetWide(175) btn:DockMargin(4, 5, 6, 5)
            end

            local pOrder = { "slots", "armor", "hp", "speed" }
            local pBlk = CreateNeonBlock(scr, "УЛУЧШЕНИЯ И ПЕРКИ КЛАНА (ЗА КАЗНУ)", C_CYAN, ICO.bolt, #pOrder * 62)
            for _, key in ipairs(pOrder) do
                local def = CLAN_PERKS[key]
                local cur = SafeNum(d["perk_" .. key], 0)
                local cost = GetPerkCost(key, cur)
                local maxed = cur >= def.maxLvl
                local r = vgui.Create("DPanel", pBlk) r:Dock(TOP) r:SetTall(56) r:DockMargin(0,0,0,6)
                r.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                    draw.SimpleText(string.format("%s   [ Ур. %d / %d ]", def.name, cur, def.maxLvl), "CLN_Sub", 14, 19, C_CYAN, 0, 1)
                    draw.SimpleText(maxed and "МАКСИМАЛЬНЫЙ УРОВЕНЬ" or string.format("Цена: %d %s | Нужен ур. клана: %d", cost, CFG.Currency, def.reqLvl), "CLN_Body", 14, 40, C_MUTED, 0, 1)
                end
                if isBoss and not maxed then
                    local bb = CreatePillButton(r, "КУПИТЬ", C_GREEN, function() net.Start("CLN_Action") net.WriteString("buy_perk") net.WriteString(key) net.SendToServer() end)
                    bb:Dock(RIGHT) bb:SetWide(130) bb:DockMargin(4, 8, 6, 8)
                end
            end
        end

        local function TabLogs()
            ActiveClanTab = "logs" ClearC()
            local logs = data.logs or {}
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)
            local blk = CreateNeonBlock(scr, "ЖУРНАЛ ОПЕРАЦИЙ КЛАНА", C_CYAN, ICO.book, math.max(40, #logs * 34))
            for _, lg in ipairs(logs) do
                local l = vgui.Create("DLabel", blk) l:Dock(TOP) l:SetTall(28) l:DockMargin(0,0,0,6) l:SetFont("CLN_Body") l:SetTextColor(C_TEXT)
                l:SetText("[" .. tostring(lg.date) .. "]  " .. tostring(lg.log))
            end
        end

        local function TabLeaderSettings()
            ActiveClanTab = "settings" ClearC()
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)
            local sBlk = CreateNeonBlock(scr, "ГИБКИЕ НАСТРОЙКИ КЛАНА (ЛИДЕР)", C_GOLD, ICO.cog, 650)

            local function Field(lbl, val, numeric)
                local r = vgui.Create("DPanel", sBlk) r:Dock(TOP) r:SetTall(36) r:DockMargin(0,0,0,8) r.Paint = function() end
                local l = vgui.Create("DLabel", r) l:Dock(LEFT) l:SetWide(260) l:SetFont("CLN_Body") l:SetTextColor(C_TEXT) l:SetText(lbl)
                local inp = vgui.Create("DTextEntry", r) inp:Dock(FILL) StyleInput(inp, f) inp:SetValue(tostring(val or ""))
                if numeric then inp:SetNumeric(true) end
                return inp
            end

            local iName  = Field("Название клана:", d.name) if not isBoss then iName:SetEditable(false) end
            local iTag   = Field("Тег клана [TAG]:", d.tag)
            local iMotd  = Field("Сообщение дня (при входе):", d.motd)
            local iDesc  = Field("Идеология / Описание:", d.description)
            local iSal   = Field("Зарплата бойцам (поинты):", d.salary, true)
            local iInt   = Field("Интервал зарплаты (минут):", math.Round(SafeNum(d.interval, 3600) / 60), true)
            local iEnt   = Field("Взнос при вступлении:", d.entry_fee or 0, true)
            local iExit  = Field("Штраф при выходе:", d.exit_fee or 0, true)

            local openJ, ffOn = SafeNum(d.open_join) == 1, SafeNum(d.friendly_fire) == 1
            local tRow = vgui.Create("DPanel", sBlk) tRow:Dock(TOP) tRow:SetTall(40) tRow:DockMargin(0,4,0,10) tRow.Paint = function() end
            local bOpen, bFF
            bOpen = CreatePillButton(tRow, "СВОБОДНЫЙ ВХОД: " .. (openJ and "ДА" or "НЕТ"), openJ and C_GREEN or C_MUTED, function()
                openJ = not openJ
                bOpen._label = "СВОБОДНЫЙ ВХОД: " .. (openJ and "ДА" or "НЕТ")
                bOpen._accent = openJ and C_GREEN or C_MUTED
                net.Start("CLN_Action") net.WriteString("toggle_open") net.WriteBool(openJ) net.SendToServer()
            end)
            bFF = CreatePillButton(tRow, "ОГОНЬ ПО СВОИМ: " .. (ffOn and "ВКЛ" or "ВЫКЛ"), ffOn and C_RED or C_GREEN, function()
                ffOn = not ffOn
                bFF._label = "ОГОНЬ ПО СВОИМ: " .. (ffOn and "ВКЛ" or "ВЫКЛ")
                bFF._accent = ffOn and C_RED or C_GREEN
                net.Start("CLN_Action") net.WriteString("toggle_ff") net.WriteBool(ffOn) net.SendToServer()
            end)
            local bBase = CreatePillButton(tRow, "ПОСТАВИТЬ БАЗУ ЗДЕСЬ", C_CYAN, function() net.Start("CLN_Action") net.WriteString("set_base") net.SendToServer() end, false, ICO.world)
            tRow.PerformLayout = function(s, w, h) local bw = math.floor((w-16)/3) bOpen:SetPos(0,0) bOpen:SetSize(bw,h) bFF:SetPos(bw+8,0) bFF:SetSize(bw,h) bBase:SetPos((bw+8)*2,0) bBase:SetSize(bw,h) end

            local mixer = vgui.Create("DColorMixer", sBlk) mixer:Dock(TOP) mixer:SetTall(155) mixer:DockMargin(0,0,0,10)
            mixer:SetPalette(true) mixer:SetAlphaBar(false) mixer:SetWangs(true) mixer:SetColor(clanCol)

            local bSave = CreatePillButton(sBlk, "СОХРАНИТЬ ВСЕ НАСТРОЙКИ КЛАНА", C_GREEN, function()
                local col = mixer:GetColor()
                net.Start("CLN_Action") net.WriteString("settings")
                net.WriteInt(tonumber(iSal:GetValue()) or 0, 32)
                net.WriteInt(tonumber(iInt:GetValue()) or 60, 32)
                net.WriteInt(tonumber(iExit:GetValue()) or 0, 32)
                net.WriteInt(tonumber(iEnt:GetValue()) or 0, 32)
                net.WriteString(iDesc:GetValue()) net.WriteString(iMotd:GetValue())
                net.WriteString(iName:GetValue()) net.WriteString(iTag:GetValue())
                net.WriteBool(openJ) net.WriteBool(ffOn)
                net.WriteUInt(col.r, 8) net.WriteUInt(col.g, 8) net.WriteUInt(col.b, 8)
                net.SendToServer()
            end, false, ICO.tick) bSave:Dock(TOP) bSave:SetTall(44)
        end

        local function TabNotifications()
            ActiveClanTab = "notifs" ClearC()
            local scr = vgui.Create("DScrollPanel", content) scr:Dock(FILL) scr:DockMargin(10,10,10,10) StyleScrollBar(scr)

            local reqs = data.allyRequests or {}
            if #reqs > 0 then
                local rBlk = CreateNeonBlock(scr, "ВХОДЯЩИЕ ПРЕДЛОЖЕНИЯ СОЮЗА (" .. #reqs .. ")", C_GOLD, ICO.world, #reqs * 66)
                for _, rq in ipairs(reqs) do
                    local row = vgui.Create("DPanel", rBlk) row:Dock(TOP) row:SetTall(58) row:DockMargin(0,0,0,8)
                    row.Paint = function(_, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                        draw.RoundedBox(2, 6, 8, 4, h - 16, C_GOLD)
                        draw.SimpleText("Клан '" .. tostring(rq.from_name) .. "' предлагает союз!", "CLN_Sub", 18, 20, C_GOLD, 0, 1)
                        draw.SimpleText(isBoss and "Подтвердите или отклоните предложение:" or "Ожидает подтверждения вашего Лидера", "CLN_Body", 18, 40, C_MUTED, 0, 1)
                    end
                    if isBoss then
                        local bNo = CreatePillButton(row, "ОТКЛОНИТЬ", C_RED, function()
                            net.Start("CLN_Action") net.WriteString("decline_ally") net.WriteInt(SafeNum(rq.id), 32) net.SendToServer()
                        end)
                        bNo:Dock(RIGHT) bNo:SetWide(116) bNo:DockMargin(6, 9, 8, 9)
                        local bYes = CreatePillButton(row, "ПРИНЯТЬ СОЮЗ", C_GREEN, function()
                            net.Start("CLN_Action") net.WriteString("accept_ally") net.WriteInt(SafeNum(rq.id), 32) net.SendToServer()
                        end)
                        bYes:Dock(RIGHT) bYes:SetWide(136) bYes:DockMargin(6, 9, 0, 9)
                    end
                end
            end

            local notifs = data.notifications or {}
            local bRead = CreatePillButton(scr, "ОТМЕТИТЬ ВСЕ ПРОЧИТАННЫМИ", C_CYAN, function()
                net.Start("CLN_Action") net.WriteString("read_notifs") net.SendToServer()
            end)
            bRead:Dock(TOP) bRead:SetTall(36) bRead:DockMargin(0,0,0,8)

            local nBlk = CreateNeonBlock(scr, "УВЕДОМЛЕНИЯ КЛАНА (ВОЙНЫ / СОЮЗЫ / СОБЫТИЯ)", C_CYAN, ICO.book, math.max(60, #notifs * 56))
            if #notifs == 0 then
                local emp = vgui.Create("DLabel", nBlk) emp:Dock(TOP) emp:SetTall(36) emp:SetFont("CLN_Body") emp:SetTextColor(C_MUTED) emp:SetText("Пока нет уведомлений клана.")
            else
                for _, nf in ipairs(notifs) do
                    local nc = (nf.ntype == "war") and C_RED or ((nf.ntype == "ally_req" or nf.ntype == "ally_ok") and C_GOLD or C_CYAN)
                    local row = vgui.Create("DPanel", nBlk) row:Dock(TOP) row:SetTall(50) row:DockMargin(0,0,0,6)
                    local dtStr = os.date("%d.%m %H:%M", SafeNum(nf.created_at, os.time()))
                    row.Paint = function(_, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                        draw.RoundedBox(2, 6, 7, 4, h - 14, nc)
                        draw.SimpleText("[" .. dtStr .. "]  " .. tostring(nf.title or "Событие") .. (SafeNum(nf.is_read) == 0 and "  [НОВОЕ]" or ""), "CLN_Sub", 18, 17, nc, 0, 1)
                        draw.SimpleText(tostring(nf.body or ""), "CLN_Body", 18, 36, C_TEXT, 0, 1)
                    end
                end
            end
        end

        local tabMap = {
            overview = TabOverview, members = TabMembers, ranks = TabCustomRanks,
            wars = TabWars, notifs = TabNotifications, perks = TabPerksAndQuests, rating = TabLeaderboard,
            logs = TabLogs, settings = TabLeaderSettings, dedushka = TabDedushka
        }

        local unrdCnt = SafeNum(data.unreadNotifs, 0)
        local notifLabel = (unrdCnt > 0) and ("УВЕДОМЛЕНИЯ (" .. unrdCnt .. ")") or "УВЕДОМЛЕНИЯ"
        local navDefs = {
            { "overview", "ОБЗОР И КАЗНА",     clanCol,   ICO.shield },
            { "notifs",   notifLabel,          unrdCnt > 0 and C_GOLD or C_CYAN, ICO.star },
            { "members",  "СОСТАВ И ПАСПОРТА", C_CYAN,    ICO.group },
            { "wars",     "ВОЙНЫ И АЛЬЯНСЫ",   C_RED,     ICO.bomb },
            { "perks",    "ПРОКАЧКА И КВЕСТЫ", C_GREEN,   ICO.bolt },
            { "rating",   "ТОПЫ И РЕЙТИНГИ",   C_GOLD,    ICO.award },
            { "logs",     "ЖУРНАЛ ОПЕРАЦИЙ",   C_CYAN,    ICO.book }
        }
        if CanDo("ranks") then table.insert(navDefs, 3, { "ranks", "РАНГИ КЛАНА", C_PURPLE, ICO.star }) end
        if CanDo("settings") then table.insert(navDefs, { "settings", "НАСТРОЙКИ ЛИДЕРА", C_GOLD, ICO.cog }) end
        if data.isSuper then table.insert(navDefs, { "dedushka", "ПАНЕЛЬ ДЕДУШКИ", C_MAGENTA, ICO.key }) end

        local navScroll = vgui.Create("DScrollPanel", nav) navScroll:Dock(FILL) StyleScrollBar(navScroll)
        for _, t in ipairs(navDefs) do
            local tb = CreatePillButton(navScroll, t[2], t[3], tabMap[t[1]], ActiveClanTab == t[1], t[4])
            tb:Dock(TOP) tb:DockMargin(0, 0, 4, 8) tb:SetTall(42)
        end
        (tabMap[ActiveClanTab] or TabOverview)()
    end)
end


-- ============================================================================
-- V142: ОТДЕЛЬНОЕ ОКНО ПОЛНОЙ СПРАВКИ ПО КЛАНАМ (/claninfo, !claninfo, !кланинфо)
-- ============================================================================
if SERVER then
    util.AddNetworkString("CLN_V142_OpenInfo")
    hook.Add("PlayerSay", "CLN_V142_ClanInfoCmd", function(ply, txt)
        if not IsValid(ply) then return end
        local raw = string.Trim(txt or "")
        local low = string.lower(raw)
        if low == "/claninfo" or low == "!claninfo" or raw == "!кланинфо" or raw == "/кланинфо" or raw == "!Кланинфо" then
            net.Start("CLN_V142_OpenInfo") net.Send(ply)
            return ""
        end
    end)
else
    local clanInfoFrame = nil
    local CLAN_INFO_SECTIONS = {
        { t = "ЗАЧЕМ ТЕБЕ КЛАН? (СИЛА, СТАТУС И СВОЯ КОМАНДА)", b = "Одиночка в песочнице просто играет, а клан - это твоя настоящая команда, своя база, общий цветной тег над головой (видно за 500 юнитов) и громкое имя на всём сервере! В клане всегда есть с кем построить грандиозный проект, отбить атаку в PvP, пойти на дуэль и вместе забрать первые строчки Зала Славы." },
        { t = "1. СОЗДАНИЕ, ТЕГ И РАНГИ (!клан / /clans)", b = "Открой меню кланов (!клан или /clans) - выбери название, короткий яркий тег и фирменный цвет. Лидер настраивает иерархию рангов: от Новичка и Бойца до Офицера и Заместителя с гибкими правами на приглашения, казну и дипломатию." },
        { t = "2. ОБЩАЯ КАЗНА И РОСТ УРОВНЯ КЛАНА", b = "Каждый участник может вносить вклад в общую казну клана. Чем богаче и активнее клан, тем быстрее растёт его уровень, открываются престижные клановые перки и растёт уважение на сервере. Каждый взнос навсегда записывается в Топ по Пожертвованиям!" },
        { t = "3. ДИПЛОМАТИЯ: СОЮЗЫ С ПОДТВЕРЖДЕНИЕМ", b = "Объединяйтесь с дружественными кланами! Лидер отправляет официальное предложение о союзе, а второй лидер подтверждает его во вкладке 'Уведомления' (даже если он был оффлайн - уведомление дождётся его входа в игру). Урон между союзниками контролируется глобальной настройкой сервера." },
        { t = "4. КЛАНОВЫЕ ВОЙНЫ И УВЕДОМЛЕНИЯ", b = "Есть принципиальный соперник? Объявляйте официальную Клановую Войну со счётом побед и борьбой за репутацию. Все события - предложения союзов, войны, вступления и взносы - хранятся во вкладке 'Уведомления', ничего не пропустишь." },
        { t = "5. 4 ЧЕСТНЫХ ТОПА (ОСТАВЬ СВОЁ ИМЯ В ИСТОРИИ!)", b = "1) Топ Кланов - по уровню, казне и победам;  2) Топ по Убийствам и K/D - лучшие бойцы сервера;  3) Топ по Пожертвованиям - главные меценаты кланов;  4) Топ по Активности - самые верные и активные игроки. Занимай 1-е место и получай почёт всего комьюнити!" },
        { t = "6. ВСЕ КОМАНДЫ КЛАНОВ", b = "!клан / /clans - главное меню клана  |  /claninfo - это руководство  |  !ч <текст> - закрытый чат только для своих  |  !кбаза - мгновенный телепорт на базу клана." },
    }
    net.Receive("CLN_V142_OpenInfo", function()
        if IsValid(clanInfoFrame) then clanInfoFrame:Close() end
        local fr = Ironclad.UI.CreateFrame(860, 620, "ЭНЦИКЛОПЕДИЯ КЛАНОВ (/claninfo)", "Полное руководство по кланам, союзам, казне, войнам и 4 топам")
        clanInfoFrame = fr
        if _G.IronHub_AddBackButton then
            local bb = _G.IronHub_AddBackButton(fr)
            if IsValid(bb) then bb:SetPos(fr:GetWide() - 186, 14) end
        end

        local sc = vgui.Create("DScrollPanel", fr)
        sc:Dock(FILL); sc:DockMargin(18, 72, 18, 66)
        Ironclad.UI.StyleScroll(sc)

        for i = 1, #CLAN_INFO_SECTIONS do
            local sec = CLAN_INFO_SECTIONS[i]
            local card = vgui.Create("DPanel", sc)
            card:Dock(TOP); card:DockMargin(0, 0, 6, 10); card:DockPadding(16, 12, 16, 12)
            card.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, Ironclad.UI.C.accent) end
            local tl = vgui.Create("DLabel", card)
            tl:Dock(TOP); tl:SetFont("IC_UI_Sub"); tl:SetTextColor(Ironclad.UI.C.gold); tl:SetText(sec.t); tl:SizeToContentsY(); tl:DockMargin(0, 0, 0, 5)
            local bl = vgui.Create("DLabel", card)
            bl:Dock(TOP); bl:SetFont("IC_UI_Body"); bl:SetTextColor(Ironclad.UI.C.text); bl:SetWrap(true); bl:SetAutoStretchVertical(true); bl:SetText(sec.b)
            timer.Simple(0.02, function()
                if IsValid(card) and IsValid(tl) and IsValid(bl) then card:SetTall(tl:GetTall() + bl:GetTall() + 30) end
            end)
        end

        local openClans = Ironclad.UI.CreateButton(fr, "ОТКРЫТЬ МЕНЮ КЛАНОВ (!клан)", Ironclad.UI.C.green, function()
            if IsValid(fr) then fr:Close() end
            RunConsoleCommand("say", "!клан")
        end)
        openClans:Dock(BOTTOM); openClans:DockMargin(18, 6, 18, 16); openClans:SetTall(42)
    end)
end

