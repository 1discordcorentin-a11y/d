-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_07_ironclad_zones.lua
--[[
================================================================================
  IRONCLAD ZONE ARCHITECT & EVENTS V8.0 - NEON SPECTACLE EDITION
  Сервер: «Дедушка|Песочница» | Совместимость: Ironclad V100.0 + PointShop 1 + ULX + IronRating
  Путь установки: garrysmod/lua/autorun/sh_ironclad_zones.lua
================================================================================
  Возможности V8.0:
  - 3 формы зон: Куб (Box) | Круглая Сфера (Sphere) | Круглый Цилиндр (Cylinder)
  - 5 неоновых 3D-эффектов (самореклама зон, 0 аллокаций и 0 лагов):
    Неон-Пульс | Кибер-Сканер | Небесный Маяк | Киберпанк-RGB | Энергощит + 3D-вывеска
  - Четкое разделение прав:
    * Дедушка (superadmin / OwnerSteamIDs): полный конструктор, продажи, бизнес, монитор, ивенты
    * Администрация (ga / admin / operator): ТОЛЬКО Пульт Мероприятий (без прав правки/продажи зон)
    * Игроки / VIP: вход по паролю/билету, покупка зон, бизнес-кабинет владельца, участие в ивентах
  - Тонкий доступ: точный список групп ULX (через запятую) + выборные SteamID (друзья/избранные)
  - Бизнес-модуль владельцев (пароль, платный вход, ВАУ Gate Popup, касса, рубильник Дедушки)
  - Гибкий таймер владения/аренды: Навсегда | Часы | Дни | Точная дата (ДД.ММ.ГГГГ ЧЧ:ММ)
  - 5 готовых мероприятий для Админов и Дедушки:
    1) ЛАЗЕРНАЯ НАРЕЗКА (настоящие неоновые лазерные лучи с ускорением - прыгай/приседай!)
    2) Царь Горы (удержание) | 3) PvP-Арена: Выживание | 4) Захват | 5) Сбор на ивент
  - Защита PermaProps, AntiPropLag (буст FPS), Изоляция урона, Локальный чат, SQLite + RAM-кэш
================================================================================
]]

if SERVER then AddCSLuaFile() end

IronZones = IronZones or {}
IronZones.Version = "8.4.0 NEON SPECTACLE"

-- ============================================================================
-- 1. ОБЩИЕ НАСТРОЙКИ, ФОРМЫ, ЭФФЕКТЫ И УТИЛИТЫ (SHARED)
-- ============================================================================

IronZones.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

IronZones.AdminRanks = {
    ["superadmin"] = true,
    ["ga"]         = true,
    ["admin"]      = true,
    ["operator"]   = true,
}

IronZones.VIPRanks = {
    ["superadmin"] = true, ["ga"] = true, ["admin"] = true, ["operator"] = true,
    ["vip"] = true, ["legendary"] = true,
}

IronZones.LegendaryRanks = {
    ["superadmin"] = true, ["ga"] = true, ["admin"] = true, ["legendary"] = true,
}

IronZones.Shapes = {
    { id = "box",      name = "Куб / Прямоугольник" },
    { id = "cylinder", name = "Круглый Цилиндр (Колизей)" },
    { id = "sphere",   name = "Круглая Сфера (Купол)" },
}

IronZones.VFXStyles = {
    { id = "neon_pulse",    name = "Неон-Пульс (мягкое свечение)" },
    { id = "cyber_scan",    name = "Кибер-Сканер (бегущее кольцо)" },
    { id = "beacon",        name = "Небесный Маяк (столб света в небо)" },
    { id = "rainbow",       name = "Киберпанк-RGB (перелив цветов)" },
    { id = "energy_shield", name = "Энергетический Щит (двойной контур)" },
}

IronZones.DefaultFlags = {
    NoPvP             = false,
    ForcePvP          = false,
    IsolateDamage     = true,
    NoBuild           = false,
    CleanForeignProps = false,
    NoNoclip          = false,
    NoTools           = false,
    AutoHeal          = false,
    LowGravity        = false,
    SpeedBoost        = false,
    LocalChat         = false,
    CollisionWall     = false,
    AntiPropLag       = true,
    ShowHUD           = true,
    ShowBorder3D      = true,
    AllowTeleport     = false,
}

IronZones.DefaultPerms = {
    AllowMonetize = false,
    CanPassword   = true,
    CanPaidEntry  = false,
    CanInvite     = true,
    CanEditStyle  = true,
    CommissionPct = 10,
}

IronZones.EventPresets = {
    { id = "laser_slice", name = "ЛАЗЕРНАЯ НАРЕЗКА (Увернись!)", desc = "Неоновые лазеры режут зону! Прыгай и приседай, выживший забирает приз!", dur = 120, goal = 0,  col = "crimson" },
    { id = "koth",        name = "Царь Горы (Удержание)",        desc = "Удерживай зону дольше всех и забери призовой фонд!",                     dur = 180, goal = 45, col = "gold" },
    { id = "pvp_surv",    name = "PvP-Арена: Выживание",         desc = "Барьер закрыт! Последний выживший в зоне забирает приз!",                dur = 240, goal = 1,  col = "crimson" },
    { id = "capture",     name = "Молниеносный Захват",          desc = "Первый игрок, продержавшийся в зоне 15 сек, побеждает!",                 dur = 180, goal = 15, col = "cyan" },
    { id = "gather",      name = "Свободный Ивент / Сбор",       desc = "Администрация зовет всех на ивент! Жми телепорт и участвуй!",            dur = 300, goal = 0,  col = "purple" },
}

function IronZones.IsPersistent(ent)
    if not IsValid(ent) then return false end
    if ent:GetPersistent() then return true end
    if ent.PermaProps or ent:GetNWBool("PermaProps") or ent:GetNWBool("Persist") or ent.IsPermaProp then return true end
    if ent:CreatedByMap() then return true end
    return false
end

function IronZones.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronZones.OwnerSteamIDs[ply:SteamID()] then return true end
    if ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function IronZones.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronZones.IsDedushka(ply) then return true end
    return IronZones.AdminRanks[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

function IronZones.SafeNum(val, minV, maxV, fallback)
    local n = tonumber(val)
    if not n or n ~= n or n == math.huge or n == -math.huge then return fallback or 0 end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

function IronZones.FormatNum(num)
    local n = math.floor(IronZones.SafeNum(num, -999999999, 999999999, 0))
    local sign = n < 0 and "-" or ""
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    if string.sub(out, 1, 1) == " " then out = string.sub(out, 2) end
    return sign .. out
end

function IronZones.FormatExpiry(ts)
    local t = tonumber(ts) or 0
    if t <= 0 then return "Навсегда" end
    if t <= os.time() then return "Истек" end
    return os.date("%d.%m.%Y %H:%M", t)
end

function IronZones.ParseDateString(str)
    if not isstring(str) then return nil end
    local s = string.Trim(str)
    local d, m, y, hh, mm = string.match(s, "^(%d%d?)%.(%d%d?)%.(%d%d%d%d)%s+(%d%d?):(%d%d?)$")
    if not d then
        d, m, y = string.match(s, "^(%d%d?)%.(%d%d?)%.(%d%d%d%d)$")
        hh, mm = 23, 59
    end
    if not d then return nil end
    local ok, ts = pcall(os.time, {
        day = tonumber(d), month = tonumber(m), year = tonumber(y),
        hour = tonumber(hh) or 23, min = tonumber(mm) or 59, sec = 0,
    })
    return (ok and isnumber(ts)) and ts or nil
end

-- Универсальная сверхбыстрая проверка точки в Кубе / Сфере / Цилиндре (0 sqrt!)
function IronZones.PointInZone(pos, z)
    if not z then return false end
    local shp = z.shape or "box"
    if shp == "sphere" then
        return pos:DistToSqr(z.center) <= (z.radiusSqr or 160000)
    elseif shp == "cylinder" then
        if pos.z < z.min.z or pos.z > z.max.z then return false end
        local dx = pos.x - z.center.x
        local dy = pos.y - z.center.y
        return (dx * dx + dy * dy) <= (z.radiusSqr or 160000)
    end
    return pos.x >= z.min.x and pos.x <= z.max.x
        and pos.y >= z.min.y and pos.y <= z.max.y
        and pos.z >= z.min.z and pos.z <= z.max.z
end

local RU_UP = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

function IronZones.LowerRU(str)
    if not isstring(str) then return "" end
    local s = string.lower(str)
    for u, l in pairs(RU_UP) do s = string.gsub(s, u, l) end
    return s
end

-- ============================================================================
-- 2. СЕРВЕРНОЕ ЯДРО (SERVER - ФОРМЫ, ГРУППЫ, БИЗНЕС, ЛАЗЕРНАЯ НАРЕЗКА)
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
    local player_GetHumans = player.GetHumans
    local player_GetBySteamID = player.GetBySteamID
    local CurTime          = CurTime
    local os_time          = os.time
    local math_min         = math.min
    local math_max         = math.max
    local math_abs         = math.abs
    local math_floor       = math.floor

    local NET_CHANNELS = {
        "IronZones_Open",
        "IronZones_Action",
        "IronZones_Sync3D",
        "IronZones_HUD",
        "IronZones_EventHUD",
        "IronZones_LaserSync",
        "IronZones_GatePopup",
        "IronZones_LocalChat",
        "IronZones_Notify",
    }

    for i = 1, #NET_CHANNELS do
        util.AddNetworkString(NET_CHANNELS[i])
    end

    IronZones.Zones         = IronZones.Zones or {}
    IronZones.ZoneList      = IronZones.ZoneList or {}
    IronZones.PlayerZone    = IronZones.PlayerZone or {}
    IronZones.ZoneOccupants = IronZones.ZoneOccupants or {}
    IronZones.LastSafePos   = IronZones.LastSafePos or {}
    IronZones.GateCooldown  = IronZones.GateCooldown or {}
    IronZones.TempPasses    = IronZones.TempPasses or {}
    IronZones.DraftCorners  = IronZones.DraftCorners or {}
    IronZones.RateLimits    = IronZones.RateLimits or {}
    IronZones.ActiveEvent   = IronZones.ActiveEvent or nil

    -- ------------------------------------------------------------------------
    -- 2.1. Интеграция с Ironclad V100.0 и Залом Славы IronRating
    -- ------------------------------------------------------------------------
    local function RegisterIntegrations()
        if _G.Ironclad then
            if isfunction(_G.Ironclad.RegisterModule) then
                pcall(_G.Ironclad.RegisterModule, {
                    id       = "ironclad_zones_v8",
                    name     = "Архитектор Зон и Ивентов V8.0",
                    version  = IronZones.Version,
                    author   = "Дедушка|Песочница",
                    commands = { "!зоны", "!zones", "!доступ", "!ивент", "F7" },
                })
            end
            if isfunction(_G.Ironclad.RegisterNetChannel) then
                for i = 1, #NET_CHANNELS do
                    pcall(_G.Ironclad.RegisterNetChannel, NET_CHANNELS[i], "ironclad_zones_v8")
                end
            end
        end

        if _G.IronRating and isfunction(_G.IronRating.RegisterCategory) then
            pcall(_G.IronRating.RegisterCategory, {
                id     = "zone_events",
                name   = "КОРОЛИ ИВЕНТОВ",
                unit   = "побед",
                accent = "purple",
                desc   = "Чемпионы мероприятий на зонах сервера (Лазерная Нарезка, Царь Горы, Выживание)",
                icon   = "fire",
                fetch  = function()
                    local rows = sql_Query("SELECT steamid, nick, wins, prizes FROM ironzones_event_stats ORDER BY wins DESC, prizes DESC LIMIT 50") or {}
                    local out = {}
                    for i = 1, #rows do
                        local r = rows[i]
                        out[#out + 1] = {
                            id    = r.steamid,
                            name  = r.nick or "Игрок",
                            score = tonumber(r.wins) or 0,
                            extra = "Призов выиграно: " .. IronZones.FormatNum(tonumber(r.prizes) or 0) .. " pts",
                        }
                    end
                    return out
                end,
            })
        end
    end

    hook.Add("Ironclad_CoreReady", "IronZones_Register", RegisterIntegrations)
    timer.Simple(2, RegisterIntegrations)

    -- ------------------------------------------------------------------------
    -- 2.2. Сетевой транспорт и PointShop 1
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

    local function Notify(target, msg, isErr)
        SendCompressed("IronZones_Notify", { text = tostring(msg or ""), err = isErr == true }, target)
    end

    local function CheckRateLimit(ply, cd)
        if not IsValid(ply) then return false end
        local sid = ply:SteamID()
        local now = CurTime()
        if now - (IronZones.RateLimits[sid] or 0) < (cd or 0.25) then return false end
        IronZones.RateLimits[sid] = now
        return true
    end

    local function HasPS(ply, amt)
        amt = math_floor(IronZones.SafeNum(amt, 0, 100000000, 0))
        if amt <= 0 then return true end
        if not IsValid(ply) or not isfunction(ply.PS_HasPoints) then return false end
        local ok, r = pcall(ply.PS_HasPoints, ply, amt)
        return ok and r == true
    end

    local function TakePS(ply, amt)
        amt = math_floor(IronZones.SafeNum(amt, 0, 100000000, 0))
        if amt <= 0 then return true end
        if not IsValid(ply) or not isfunction(ply.PS_TakePoints) then return false end
        return pcall(ply.PS_TakePoints, ply, amt)
    end

    local function GivePS(ply, amt)
        amt = math_floor(IronZones.SafeNum(amt, 0, 100000000, 0))
        if amt <= 0 then return true end
        if not IsValid(ply) or not isfunction(ply.PS_GivePoints) then return false end
        return pcall(ply.PS_GivePoints, ply, amt)
    end

    -- ------------------------------------------------------------------------
    -- 2.3. База данных SQLite с автомиграцией V6/V7 -> V8
    -- ------------------------------------------------------------------------
    local function EnsureColumn(tbl, col, defSql)
        local info = sql_Query("PRAGMA table_info(" .. tbl .. ")")
        if istable(info) then
            for i = 1, #info do
                if info[i].name == col then return end
            end
        end
        sql_Query("ALTER TABLE " .. tbl .. " ADD COLUMN " .. col .. " " .. defSql)
    end

    local function InitDatabase()
        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironzones_list (
                id TEXT PRIMARY KEY,
                map_name TEXT NOT NULL,
                name TEXT NOT NULL,
                descr TEXT NOT NULL DEFAULT '',
                ztype TEXT NOT NULL DEFAULT 'custom',
                accent TEXT NOT NULL DEFAULT 'cyan',
                access TEXT NOT NULL DEFAULT 'all',
                owner_sid TEXT NOT NULL DEFAULT '',
                owner_nick TEXT NOT NULL DEFAULT '',
                expires_at INTEGER NOT NULL DEFAULT 0,
                for_sale INTEGER NOT NULL DEFAULT 0,
                sale_price INTEGER NOT NULL DEFAULT 0,
                sale_days INTEGER NOT NULL DEFAULT 7,
                min_x REAL NOT NULL, min_y REAL NOT NULL, min_z REAL NOT NULL,
                max_x REAL NOT NULL, max_y REAL NOT NULL, max_z REAL NOT NULL,
                flags_json TEXT NOT NULL DEFAULT '{}',
                friends_json TEXT NOT NULL DEFAULT '{}',
                perms_json TEXT NOT NULL DEFAULT '{}',
                entry_password TEXT NOT NULL DEFAULT '',
                paid_entry INTEGER NOT NULL DEFAULT 0,
                entry_price INTEGER NOT NULL DEFAULT 0,
                entry_mins INTEGER NOT NULL DEFAULT 30,
                vault_pts INTEGER NOT NULL DEFAULT 0,
                total_earned INTEGER NOT NULL DEFAULT 0,
                visits_count INTEGER NOT NULL DEFAULT 0,
                shape TEXT NOT NULL DEFAULT 'box',
                radius REAL NOT NULL DEFAULT 400,
                vfx TEXT NOT NULL DEFAULT 'neon_pulse',
                allowed_groups TEXT NOT NULL DEFAULT ''
            )
        ]])

        EnsureColumn("ironzones_list", "perms_json",     "TEXT NOT NULL DEFAULT '{}'")
        EnsureColumn("ironzones_list", "entry_password", "TEXT NOT NULL DEFAULT ''")
        EnsureColumn("ironzones_list", "paid_entry",     "INTEGER NOT NULL DEFAULT 0")
        EnsureColumn("ironzones_list", "entry_price",    "INTEGER NOT NULL DEFAULT 0")
        EnsureColumn("ironzones_list", "entry_mins",     "INTEGER NOT NULL DEFAULT 30")
        EnsureColumn("ironzones_list", "vault_pts",      "INTEGER NOT NULL DEFAULT 0")
        EnsureColumn("ironzones_list", "total_earned",   "INTEGER NOT NULL DEFAULT 0")
        EnsureColumn("ironzones_list", "visits_count",   "INTEGER NOT NULL DEFAULT 0")
        EnsureColumn("ironzones_list", "shape",          "TEXT NOT NULL DEFAULT 'box'")
        EnsureColumn("ironzones_list", "radius",         "REAL NOT NULL DEFAULT 400")
        EnsureColumn("ironzones_list", "vfx",            "TEXT NOT NULL DEFAULT 'neon_pulse'")
        EnsureColumn("ironzones_list", "allowed_groups", "TEXT NOT NULL DEFAULT ''")

        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironzones_event_stats (
                steamid TEXT PRIMARY KEY,
                nick TEXT NOT NULL DEFAULT 'Игрок',
                wins INTEGER NOT NULL DEFAULT 0,
                prizes INTEGER NOT NULL DEFAULT 0
            )
        ]])
    end

    local function ParseGroupsMap(str)
        local map = {}
        if not isstring(str) or str == "" then return map end
        for _, g in ipairs(string.Explode(",", str)) do
            local clean = string.lower(string.Trim(g))
            if clean ~= "" then map[clean] = true end
        end
        return map
    end

    local function BuildClient3DPayload()
        local out = {}
        for i = 1, #IronZones.ZoneList do
            local z = IronZones.ZoneList[i]
            local sub = ""
            if z.paid_entry and z.perms.AllowMonetize and z.perms.CanPaidEntry and z.entry_price > 0 then
                sub = "ВХОД: " .. IronZones.FormatNum(z.entry_price) .. " pts"
            elseif z.entry_password ~= "" then
                sub = "ВХОД ПО ПАРОЛЮ"
            elseif z.owner_nick ~= "" then
                sub = "Владелец: " .. z.owner_nick
            elseif z.for_sale then
                sub = "ПРОДАЕТСЯ: " .. IronZones.FormatNum(z.sale_price) .. " pts"
            elseif z.allowed_groups ~= "" then
                sub = "ГРУППЫ: " .. string.upper(z.allowed_groups)
            elseif z.flags.NoPvP then
                sub = "SAFEZONE"
            end
            out[#out + 1] = {
                id     = z.id,
                name   = z.name,
                sub    = sub,
                accent = z.accent,
                shape  = z.shape,
                radius = z.radius,
                vfx    = z.vfx,
                min    = { z.min.x, z.min.y, z.min.z },
                max    = { z.max.x, z.max.y, z.max.z },
                show3D = z.flags.ShowBorder3D == true,
            }
        end
        return out
    end

    local function Sync3DToAll(target)
        SendCompressed("IronZones_Sync3D", BuildClient3DPayload(), target)
    end

    local function LoadZonesForCurrentMap()
        IronZones.Zones = {}
        IronZones.ZoneList = {}
        local map = string.lower(game.GetMap())
        local rows = sql_Query("SELECT * FROM ironzones_list WHERE map_name = " .. sql_SQLStr(map)) or {}

        for i = 1, #rows do
            local r = rows[i]
            local flags = table.Copy(IronZones.DefaultFlags)
            local decFlags = util_JSONToTable(r.flags_json or "{}")
            if istable(decFlags) then
                for k, v in pairs(decFlags) do flags[k] = tobool(v) end
            end

            local perms = table.Copy(IronZones.DefaultPerms)
            local decPerms = util_JSONToTable(r.perms_json or "{}")
            if istable(decPerms) then
                for k, v in pairs(decPerms) do
                    if isbool(IronZones.DefaultPerms[k]) then perms[k] = tobool(v)
                    elseif isnumber(IronZones.DefaultPerms[k]) then perms[k] = IronZones.SafeNum(v, 0, 90, IronZones.DefaultPerms[k]) end
                end
            end

            local friends = util_JSONToTable(r.friends_json or "{}")
            if not istable(friends) then friends = {} end

            local mn = Vector(tonumber(r.min_x) or 0, tonumber(r.min_y) or 0, tonumber(r.min_z) or 0)
            local mx = Vector(tonumber(r.max_x) or 0, tonumber(r.max_y) or 0, tonumber(r.max_z) or 0)
            local rad = math_max(80, tonumber(r.radius) or math_max((mx.x - mn.x) * 0.5, (mx.y - mn.y) * 0.5))
            local agStr = r.allowed_groups or ""

            local z = {
                id             = r.id,
                map_name       = map,
                name           = r.name or "Зона",
                desc           = r.descr or "",
                ztype          = r.ztype or "custom",
                accent         = r.accent or "cyan",
                access         = r.access or "all",
                owner_sid      = r.owner_sid or "",
                owner_nick     = r.owner_nick or "",
                expires_at     = tonumber(r.expires_at) or 0,
                for_sale       = (tonumber(r.for_sale) == 1),
                sale_price     = tonumber(r.sale_price) or 0,
                sale_days      = tonumber(r.sale_days) or 7,
                min            = mn,
                max            = mx,
                center         = (mn + mx) * 0.5,
                shape          = r.shape or "box",
                radius         = rad,
                radiusSqr      = rad * rad,
                vfx            = r.vfx or "neon_pulse",
                allowed_groups = agStr,
                groupsMap      = ParseGroupsMap(agStr),
                flags          = flags,
                friends        = friends,
                perms          = perms,
                entry_password = r.entry_password or "",
                paid_entry     = (tonumber(r.paid_entry) == 1),
                entry_price    = tonumber(r.entry_price) or 0,
                entry_mins     = tonumber(r.entry_mins) or 30,
                vault_pts      = tonumber(r.vault_pts) or 0,
                total_earned   = tonumber(r.total_earned) or 0,
                visits_count   = tonumber(r.visits_count) or 0,
            }
            IronZones.Zones[z.id] = z
            IronZones.ZoneList[#IronZones.ZoneList + 1] = z
        end
    end

    local function SaveZoneToDB(z, skipReload)
        if not z or not z.id then return end
        local map = string.lower(game.GetMap())
        sql_Query(string.format([[
            REPLACE INTO ironzones_list
            (id, map_name, name, descr, ztype, accent, access, owner_sid, owner_nick, expires_at,
             for_sale, sale_price, sale_days, min_x, min_y, min_z, max_x, max_y, max_z,
             flags_json, friends_json, perms_json, entry_password, paid_entry, entry_price, entry_mins,
             vault_pts, total_earned, visits_count, shape, radius, vfx, allowed_groups)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%d,%d,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%s,%s,%s,%s,%d,%d,%d,%d,%d,%d,%s,%.1f,%s,%s)
        ]],
            sql_SQLStr(z.id), sql_SQLStr(map), sql_SQLStr(z.name), sql_SQLStr(z.desc or ""),
            sql_SQLStr(z.ztype or "custom"), sql_SQLStr(z.accent or "cyan"), sql_SQLStr(z.access or "all"),
            sql_SQLStr(z.owner_sid or ""), sql_SQLStr(z.owner_nick or ""), math_floor(z.expires_at or 0),
            z.for_sale and 1 or 0, math_floor(z.sale_price or 0), math_floor(z.sale_days or 7),
            z.min.x, z.min.y, z.min.z, z.max.x, z.max.y, z.max.z,
            sql_SQLStr(util_TableToJSON(z.flags or {})), sql_SQLStr(util_TableToJSON(z.friends or {})),
            sql_SQLStr(util_TableToJSON(z.perms or {})), sql_SQLStr(z.entry_password or ""),
            z.paid_entry and 1 or 0, math_floor(z.entry_price or 0), math_floor(z.entry_mins or 30),
            math_floor(z.vault_pts or 0), math_floor(z.total_earned or 0), math_floor(z.visits_count or 0),
            sql_SQLStr(z.shape or "box"), tonumber(z.radius) or 400, sql_SQLStr(z.vfx or "neon_pulse"),
            sql_SQLStr(z.allowed_groups or "")
        ))
        if not skipReload then
            LoadZonesForCurrentMap()
            Sync3DToAll(nil)
        end
    end


    -- Публичный мост для Toolgun (custom_zone_creator.lua): единая база SQLite + RAM-кэш + 3D-синхронизация
    function IronZones.SaveZoneExternal(z)
        if not istable(z) or not z.id then return false end
        SaveZoneToDB(z, false)
        return true
    end

    function IronZones.DeleteZoneExternal(zoneId)
        local id = tostring(zoneId or "")
        if id == "" then return false end
        sql_Query("DELETE FROM ironzones_list WHERE id=" .. sql_SQLStr(id))
        LoadZonesForCurrentMap()
        Sync3DToAll(nil)
        return true
    end

    -- API для VIP-хаба
    function IronZones.GrantZoneToPlayer(zoneId, sid, nick, timeMode, timeVal, allowMonetize)
        local z = IronZones.Zones[zoneId]
        if not z then return false, "Зона не найдена" end
        z.owner_sid = tostring(sid or "")
        z.owner_nick = tostring(nick or sid or "VIP")
        if timeMode == "hours" then z.expires_at = os_time() + math_floor(IronZones.SafeNum(timeVal, 1, 8760, 24) * 3600)
        elseif timeMode == "days" then z.expires_at = os_time() + math_floor(IronZones.SafeNum(timeVal, 1, 3650, 30) * 86400)
        elseif timeMode == "date" then z.expires_at = IronZones.ParseDateString(timeVal) or 0
        else z.expires_at = 0 end
        if allowMonetize ~= nil then
            z.perms.AllowMonetize = tobool(allowMonetize)
            z.perms.CanPaidEntry  = tobool(allowMonetize)
        end
        SaveZoneToDB(z)
        return true
    end

    -- ------------------------------------------------------------------------
    -- 2.4. Проверка доступа (Группы ULX + Выборные люди + Пароль/Билет)
    -- ------------------------------------------------------------------------
    local function HasTempPass(ply, z)
        local passes = IronZones.TempPasses[z.id]
        if not passes then return false end
        local exp = passes[ply:SteamID()]
        if not exp then return false end
        if exp == 0 or os_time() < exp then return true end
        passes[ply:SteamID()] = nil
        return false
    end

    local function GrantTempPass(ply, z, mins)
        IronZones.TempPasses[z.id] = IronZones.TempPasses[z.id] or {}
        IronZones.TempPasses[z.id][ply:SteamID()] = os_time() + (math_floor(IronZones.SafeNum(mins, 1, 1440, 30)) * 60)
    end

    local function ZoneNeedsGate(z)
        local hasPwd = (z.entry_password ~= nil and z.entry_password ~= "")
        local hasPaid = (z.paid_entry == true and z.perms.AllowMonetize == true and z.perms.CanPaidEntry == true and (z.entry_price or 0) > 0)
        return hasPwd, hasPaid
    end

    local function PlayerCanEnterZone(ply, z)
        if not IsValid(ply) or not z then return false end
        if IronZones.IsDedushka(ply) then return true end
        local sid = ply:SteamID()
        if z.owner_sid ~= "" and z.owner_sid == sid then return true end
        if istable(z.friends) and z.friends[sid] then return true end
        if HasTempPass(ply, z) then return true end

        -- Если на зоне активен ивент - пускаем всех участников!
        if IronZones.ActiveEvent and IronZones.ActiveEvent.zoneId == z.id then return true end

        local hasPwd, hasPaid = ZoneNeedsGate(z)
        if hasPwd or hasPaid then return false end

        local grp = string.lower(tostring(ply:GetUserGroup() or "user"))
        local access = string.lower(tostring(z.access or "all"))

        if access == "all" then return true end
        if access == "vip" then return IronZones.VIPRanks[grp] == true end
        if access == "legendary" then return IronZones.LegendaryRanks[grp] == true end
        if access == "admins" or access == "admin" then return IronZones.AdminRanks[grp] == true end
        if access == "owner" then return false end
        if access == "groups" then
            if istable(z.groupsMap) and next(z.groupsMap) ~= nil then
                return z.groupsMap[grp] == true
            end
            return false
        end

        -- Фолбэк для нестандартных старых зон
        if z.allowed_groups and z.allowed_groups ~= "" and istable(z.groupsMap) then
            return z.groupsMap[grp] == true
        end
        return false
    end

    local function FindZoneAtPos(pos)
        local list = IronZones.ZoneList
        for i = 1, #list do
            if IronZones.PointInZone(pos, list[i]) then return list[i] end
        end
        return nil
    end

    local function TeleportToZone(ply, z)
        if not IsValid(ply) or not z then return end
        ply:SetPos(Vector(z.center.x, z.center.y, z.min.z + 18))
        ply:SetVelocity(Vector(0, 0, 0))
    end

    local function PushPlayerOutOfZone(ply, z)
        if not IsValid(ply) or not z then return end
        if ply:InVehicle() then
            local veh = ply:GetVehicle()
            ply:ExitVehicle()
            if IsValid(veh) and not IronZones.IsPersistent(veh) then
                local phys = veh:GetPhysicsObject()
                if IsValid(phys) then phys:SetVelocity(Vector(0, 0, 0)) end
            end
        end
        if ply:GetMoveType() == MOVETYPE_NOCLIP and not IronZones.IsDedushka(ply) then
            ply:SetMoveType(MOVETYPE_WALK)
        end

        local safe = IronZones.LastSafePos[ply]
        if safe and not IronZones.PointInZone(safe, z) then
            ply:SetPos(safe)
            ply:SetVelocity(Vector(0, 0, 0))
            return
        end

        -- Вычисляем ближайшую безопасную точку СТРОГО снаружи периметра зоны
        local pos = ply:GetPos()
        local exitPos
        if z.shape == "sphere" or z.shape == "cylinder" then
            local dir = pos - z.center
            dir.z = 0
            if dir:LengthSqr() < 1 then dir = Vector(1, 0, 0) end
            dir:Normalize()
            exitPos = Vector(z.center.x + dir.x * (z.radius + 52), z.center.y + dir.y * (z.radius + 52), pos.z + 8)
        else
            local dMinX = math.abs(pos.x - z.min.x)
            local dMaxX = math.abs(z.max.x - pos.x)
            local dMinY = math.abs(pos.y - z.min.y)
            local dMaxY = math.abs(z.max.y - pos.y)
            local m = math_min(dMinX, dMaxX, dMinY, dMaxY)
            if m == dMinX then
                exitPos = Vector(z.min.x - 52, pos.y, pos.z + 8)
            elseif m == dMaxX then
                exitPos = Vector(z.max.x + 52, pos.y, pos.z + 8)
            elseif m == dMinY then
                exitPos = Vector(pos.x, z.min.y - 52, pos.z + 8)
            else
                exitPos = Vector(pos.x, z.max.y + 52, pos.z + 8)
            end
        end

        ply:SetPos(exitPos)
        ply:SetVelocity(Vector(0, 0, 0))
    end

    local function OpenGatePopupForPlayer(ply, z)
        local now = CurTime()
        local sid = ply:SteamID()
        if now - (IronZones.GateCooldown[sid] or 0) < 3.5 then return end
        IronZones.GateCooldown[sid] = now

        local hasPwd, hasPaid = ZoneNeedsGate(z)
        local occ = IronZones.ZoneOccupants[z.id] or {}
        SendCompressed("IronZones_GatePopup", {
            id = z.id, name = z.name, desc = z.desc, accent = z.accent, owner = z.owner_nick,
            insideCount = #occ, hasPwd = hasPwd, hasPaid = hasPaid,
            entryPrice = z.entry_price, entryMins = z.entry_mins,
            noPvP = z.flags.NoPvP, autoHeal = z.flags.AutoHeal, localChat = z.flags.LocalChat,
        }, ply)
    end

    local function ApplyZonePhysics(ply, z)
        if not IsValid(ply) or not ply:Alive() then return end
        ply:SetGravity((z and z.flags.LowGravity) and 0.45 or 1.0)
        if z and z.flags.SpeedBoost then ply:SetRunSpeed(520); ply:SetWalkSpeed(280)
        else ply:SetRunSpeed(400); ply:SetWalkSpeed(200) end
    end

    InitDatabase()
    LoadZonesForCurrentMap()

    -- ------------------------------------------------------------------------
    -- 2.5. Движок Мероприятий (включая ЛАЗЕРНУЮ НАРЕЗКУ для Админов и Дедушки!)
    -- ------------------------------------------------------------------------
    local function RecordEventWin(ply, prize)
        if not IsValid(ply) then return end
        local sid, nick = ply:SteamID(), ply:Nick()
        sql_Query(string.format("INSERT OR IGNORE INTO ironzones_event_stats (steamid, nick, wins, prizes) VALUES (%s, %s, 0, 0)", sql_SQLStr(sid), sql_SQLStr(nick)))
        sql_Query(string.format("UPDATE ironzones_event_stats SET nick = %s, wins = wins + 1, prizes = prizes + %d WHERE steamid = %s", sql_SQLStr(nick), math_floor(prize or 0), sql_SQLStr(sid)))
        if _G.IronRating and _G.IronRating.Cache then _G.IronRating.Cache.dirty = true end
    end

    local function BroadcastEventHUD()
        local ev = IronZones.ActiveEvent
        if not ev then
            SendCompressed("IronZones_EventHUD", { active = false }, nil)
            SendCompressed("IronZones_LaserSync", { active = false }, nil)
            return
        end
        SendCompressed("IronZones_EventHUD", {
            active = true, preset = ev.preset, title = ev.title, zoneName = ev.zoneName, zoneId = ev.zoneId,
            prize = ev.prize, endTime = ev.endTime, leaderName = ev.leaderName or "Никто",
            leaderVal = math_floor(ev.leaderVal or 0), goal = ev.goal or 0, accent = ev.accent or "purple",
        }, nil)
    end

    local function FinishEvent(winnerPly, reason)
        local ev = IronZones.ActiveEvent
        if not ev then return end
        IronZones.ActiveEvent = nil
        BroadcastEventHUD()
        if IsValid(winnerPly) then
            if ev.prize > 0 then GivePS(winnerPly, ev.prize) end
            RecordEventWin(winnerPly, ev.prize)
            Notify(nil, string.format("ИВЕНТ «%s» ЗАВЕРШЕН! Победитель: %s (+%s pts)! (%s)", ev.title, winnerPly:Nick(), IronZones.FormatNum(ev.prize), reason or "победа"), false)
        else
            Notify(nil, "ИВЕНТ «" .. ev.title .. "» завершен (" .. (reason or "время вышло") .. ").", false)
        end
    end

    local function StartZoneEvent(starterPly, zoneId, presetId, prize, durSec)
        local z = IronZones.Zones[zoneId]
        if not z then Notify(starterPly, "Зона не найдена!", true) return end
        local preset = IronZones.EventPresets[1]
        for i = 1, #IronZones.EventPresets do
            if IronZones.EventPresets[i].id == presetId then preset = IronZones.EventPresets[i] break end
        end
        prize  = math_floor(IronZones.SafeNum(prize, 0, 10000000, 1500))
        durSec = math_floor(IronZones.SafeNum(durSec, 30, 1800, preset.dur))
        IronZones.ActiveEvent = {
            preset = preset.id, title = preset.name, accent = preset.col, zoneId = z.id, zoneName = z.name,
            prize = prize, goal = preset.goal, startTime = CurTime(), endTime = CurTime() + durSec,
            scores = {}, leaderName = "Никто", leaderVal = 0,
            -- Состояние для Лазерной Нарезки
            laserWave = 0, nextLaserAt = CurTime() + 6, activeLaser = nil,
        }
        BroadcastEventHUD()
        Notify(nil, string.format("%s ЗАПУСТИЛ ИВЕНТ «%s» на зоне «%s»! Приз: %s pts! Жми F7 -> Зоны (или !ивент)!",
            starterPly:Nick(), preset.name, z.name, IronZones.FormatNum(prize)), false)
    end

    -- ------------------------------------------------------------------------
    -- 2.6. Главный тикер зон (0.15 сек для плавной Лазерной Нарезки + AABB/Sphere)
    -- ------------------------------------------------------------------------
    local nextQuarterTick = 0
    local nextSecondTick  = 0
    local nextCleanTick   = 0

    timer.Create("IronZones_MainTick", 0.1, 0, function()
        local now = CurTime()
        local ev = IronZones.ActiveEvent

        -- Быстрый тик Лазерной Нарезки (только когда активен этот ивент!)
        if ev and ev.preset == "laser_slice" then
            local z = IronZones.Zones[ev.zoneId]
            if z then
                if not ev.activeLaser and now >= ev.nextLaserAt then
                    ev.laserWave = ev.laserWave + 1
                    local speed = math_min(650, 220 + ev.laserWave * 28)
                    local isHigh = (math.random(1, 2) == 1) -- высокий (приседать) или низкий (прыгать)
                    local axis = (math.random(1, 2) == 1) and "x" or "y"
                    local startCoord = (axis == "x") and z.min.x or z.min.y
                    local endCoord   = (axis == "x") and z.max.x or z.max.y
                    local span = math_max(120, endCoord - startCoord)
                    local dur = span / speed
                    ev.activeLaser = {
                        axis = axis, startC = startCoord, endC = endCoord,
                        zOff = isHigh and 52 or 18, isHigh = isHigh,
                        startT = now, endT = now + dur,
                    }
                    SendCompressed("IronZones_LaserSync", {
                        active = true, zoneId = z.id, axis = axis,
                        minX = z.min.x, maxX = z.max.x, minY = z.min.y, maxY = z.max.y,
                        zPos = z.min.z + ev.activeLaser.zOff,
                        startC = startCoord, endC = endCoord, startT = now, endT = now + dur,
                        wave = ev.laserWave,
                    }, nil)
                elseif ev.activeLaser then
                    local ls = ev.activeLaser
                    if now >= ls.endT then
                        ev.activeLaser = nil
                        ev.nextLaserAt = now + math_max(1.2, 3.0 - ev.laserWave * 0.12)
                        SendCompressed("IronZones_LaserSync", { active = false }, nil)
                    else
                        local frac = (now - ls.startT) / math_max(0.05, ls.endT - ls.startT)
                        local curC = ls.startC + (ls.endC - ls.startC) * frac
                        local lz = z.min.z + ls.zOff
                        local humans = player_GetHumans()
                        for i = 1, #humans do
                            local p = humans[i]
                            if IsValid(p) and p:Alive() and IronZones.PlayerZone[p] == z.id then
                                local pos = p:GetPos()
                                local pCoord = (ls.axis == "x") and pos.x or pos.y
                                if math_abs(pCoord - curC) < 26 then
                                    local pTop = pos.z + (p:Crouching() and 36 or 70)
                                    if lz >= pos.z + 4 and lz <= pTop then
                                        p:TakeDamage(200, p, p)
                                        Notify(p, "Тебя разрезал неоновый лазер! (Волна #" .. ev.laserWave .. ")", true)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if now < nextQuarterTick then return end
        nextQuarterTick = now + 0.25

        local doSec = (now >= nextSecondTick)
        if doSec then nextSecondTick = now + 1.0 end

        local humans = player_GetHumans()
        local occMap = {}

        for i = 1, #humans do
            local ply = humans[i]
            if IsValid(ply) and ply:Alive() then
                local pos = ply:GetPos()
                local z = FindZoneAtPos(pos)
                local prevId = IronZones.PlayerZone[ply]

                if z and not PlayerCanEnterZone(ply, z) then
                    local hasPwd, hasPaid = ZoneNeedsGate(z)
                    PushPlayerOutOfZone(ply, z)
                    if hasPwd or hasPaid then
                        OpenGatePopupForPlayer(ply, z)
                    elseif doSec then
                        Notify(ply, "Доступ в зону «" .. z.name .. "» закрыт для вашего ранга!", true)
                    end
                    z = nil
                else
                    if not z then IronZones.LastSafePos[ply] = pos end
                end

                if z then
                    occMap[z.id] = occMap[z.id] or {}
                    occMap[z.id][#occMap[z.id] + 1] = { sid = ply:SteamID(), nick = ply:Nick() }
                end

                local newId = z and z.id or nil
                if newId ~= prevId then
                    IronZones.PlayerZone[ply] = newId
                    ApplyZonePhysics(ply, z)
                    if z and z.flags.ShowHUD then
                        SendCompressed("IronZones_HUD", {
                            inZone = true, name = z.name, desc = z.desc, accent = z.accent,
                            owner = z.owner_nick, expires = IronZones.FormatExpiry(z.expires_at),
                            noPvP = z.flags.NoPvP, forcePvP = z.flags.ForcePvP, localChat = z.flags.LocalChat,
                        }, ply)
                    else
                        SendCompressed("IronZones_HUD", { inZone = false }, ply)
                    end
                end

                if doSec and z then
                    if z.flags.AutoHeal then
                        if ply:Health() < ply:GetMaxHealth() then ply:SetHealth(math_min(ply:GetMaxHealth(), ply:Health() + 5)) end
                        if ply:Armor() < 100 then ply:SetArmor(math_min(100, ply:Armor() + 5)) end
                    end
                    if z.flags.NoNoclip and not IronZones.IsAdmin(ply) and ply:GetMoveType() == MOVETYPE_NOCLIP then
                        ply:SetMoveType(MOVETYPE_WALK)
                        Notify(ply, "В зоне «" .. z.name .. "» запрещен Noclip!", true)
                    end
                    if ev and z.id == ev.zoneId then
                        local sid = ply:SteamID()
                        if ev.preset == "koth" or ev.preset == "capture" or ev.preset == "laser_slice" then
                            ev.scores[sid] = (ev.scores[sid] or 0) + 1
                            if ev.scores[sid] > (ev.leaderVal or 0) then
                                ev.leaderVal = ev.scores[sid]; ev.leaderName = ply:Nick()
                            end
                            if ev.goal > 0 and ev.scores[sid] >= ev.goal then
                                FinishEvent(ply, "цель удержания достигнута!")
                                ev = nil
                            end
                        end
                    end
                end
            end
        end

        IronZones.ZoneOccupants = occMap

        if doSec then
            if ev then
                if now >= ev.endTime then
                    local bestSID, bestVal = nil, 0
                    for sid, val in pairs(ev.scores) do
                        if val > bestVal then bestVal = val; bestSID = sid end
                    end
                    FinishEvent(bestSID and player_GetBySteamID(bestSID) or nil, "время вышло")
                else
                    BroadcastEventHUD()
                end
            end

            local tsNow = os_time()
            for i = 1, #IronZones.ZoneList do
                local z = IronZones.ZoneList[i]
                if z.owner_sid ~= "" and z.expires_at > 0 and tsNow >= z.expires_at then
                    local oldOwner = z.owner_nick
                    z.owner_sid = ""; z.owner_nick = ""; z.expires_at = 0
                    z.friends = {}; z.entry_password = ""; z.paid_entry = false
                    SaveZoneToDB(z)
                    Notify(nil, "Срок аренды зоны «" .. z.name .. "» (" .. oldOwner .. ") истек! Зона свободна.", false)
                    break
                end
            end

            if now >= nextCleanTick then
                nextCleanTick = now + 0.5
                for i = 1, #IronZones.ZoneList do
                    local z = IronZones.ZoneList[i]
                    local fl = z.flags or {}
                    if fl.NoBuild or fl.CleanForeignProps or fl.NoPvP then
                        local entsIn = ents.FindInBox(z.min, z.max)
                        for j = 1, #entsIn do
                            local ent = entsIn[j]
                            if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() then continue end
                            -- Абсолютная защита PermaProps / Persist / Карты
                            if IronZones.IsPersistent(ent) then continue end

                            local cls = string.lower(tostring(ent:GetClass() or ""))
                            -- Не трогаем системные сущности, серверных NPC (Мика, Грэк), руки и оружие игроков
                            if cls == "viewmodel" or cls == "gmod_hands" or cls == "predicted_viewmodel" or cls == "physgun_beam"
                                or cls == "npc_drek" or cls == "npc_ironclad_mika"
                                or string.StartWith(cls, "info_") or string.StartWith(cls, "env_")
                                or string.StartWith(cls, "func_") or string.StartWith(cls, "trigger_")
                                or string.StartWith(cls, "prop_door") or string.StartWith(cls, "light")
                                or string.StartWith(cls, "point_") or string.StartWith(cls, "logic_") then
                                continue
                            end
                            if ent:IsWeapon() then
                                local wOwn = ent:GetOwner()
                                local wPar = ent:GetParent()
                                if (IsValid(wOwn) and wOwn:IsPlayer()) or (IsValid(wPar) and wPar:IsPlayer()) then continue end
                            end
                            if IsValid(ent:GetParent()) and ent:GetParent():IsPlayer() then continue end

                            -- Уничтожаем враждебные снаряды / ракеты / гранаты в NoPvP и NoBuild зонах
                            local isProj = string.find(cls, "missile", 1, true) or string.find(cls, "rocket", 1, true)
                                or string.find(cls, "grenade", 1, true) or cls == "crossbow_bolt" or cls == "rpg_missile"
                                or string.find(cls, "proj", 1, true) or string.find(cls, "bomb", 1, true)
                            if isProj and (fl.NoPvP or fl.NoBuild) then
                                ent:Remove()
                                continue
                            end

                            -- Определяем владельца (CPPI / Owner / Водитель / Пилот дрона)
                            local owner = (ent.CPPIGetOwner and ent:CPPIGetOwner()) or ent:GetOwner()
                            if (not IsValid(owner) or not owner:IsPlayer()) and ent.GetDriver then
                                local drv = ent:GetDriver()
                                if IsValid(drv) and drv:IsPlayer() then owner = drv end
                            end
                            if (not IsValid(owner) or not owner:IsPlayer()) and ent.GetCreator then
                                local cr = ent:GetCreator()
                                if IsValid(cr) and cr:IsPlayer() then owner = cr end
                            end

                            -- Вещи самого Дедушки не трогаем
                            if IsValid(owner) and owner:IsPlayer() and IronZones.IsDedushka(owner) then continue end

                            local isVehicle = ent:IsVehicle() or string.StartWith(cls, "glide_") or string.StartWith(cls, "lvs_")
                                or string.StartWith(cls, "sim_fphys") or string.StartWith(cls, "gmod_sent_vehicle")
                                or string.StartWith(cls, "wac_") or string.StartWith(cls, "lfs_") or string.find(cls, "vehicle", 1, true)
                            local isDrone = string.find(cls, "drone", 1, true) or string.find(cls, "dronesrewrite", 1, true)

                            local shouldRemove = false
                            if fl.NoBuild then
                                -- В NoBuild зоне НЕЛЬЗЯ находиться ничему кроме игроков и PermaProps (никаких пропов, машин, дронов!)
                                shouldRemove = true
                            elseif fl.CleanForeignProps then
                                if IsValid(owner) and owner:IsPlayer() then
                                    if not PlayerCanEnterZone(owner, z) then shouldRemove = true end
                                elseif isVehicle or isDrone or string.StartWith(cls, "prop_") then
                                    shouldRemove = true
                                end
                            end

                            if shouldRemove then
                                -- Безопасно высаживаем водителя / пассажиров из машины или Glide-транспорта перед удалением!
                                if isVehicle then
                                    if ent.GetDriver then
                                        local drv = ent:GetDriver()
                                        if IsValid(drv) and drv:IsPlayer() then
                                            drv:ExitVehicle()
                                            Notify(drv, "Транспорт в зоне '" .. tostring(z.name) .. "' запрещён и удалён!", true)
                                        end
                                    end
                                    if ent.Seats and istable(ent.Seats) then
                                        for _, seat in pairs(ent.Seats) do
                                            if IsValid(seat) and seat.GetDriver then
                                                local pass = seat:GetDriver()
                                                if IsValid(pass) and pass:IsPlayer() then pass:ExitVehicle() end
                                            end
                                        end
                                    end
                                end
                                -- Безопасно отключаем управление дроном (Drones Rewrite и др.) перед удалением!
                                if isDrone then
                                    if ent.GetDriver then
                                        local pil = ent:GetDriver()
                                        if IsValid(pil) and pil:IsPlayer() then
                                            if ent.SetDriver then pcall(ent.SetDriver, ent, NULL) end
                                            pil:SetViewEntity(pil)
                                            Notify(pil, "Дроны в зоне '" .. tostring(z.name) .. "' запрещены и удалены!", true)
                                        end
                                    elseif IsValid(owner) and owner:IsPlayer() then
                                        owner:SetViewEntity(owner)
                                        Notify(owner, "Дроны в зоне '" .. tostring(z.name) .. "' запрещены и удалены!", true)
                                    end
                                end
                                ent:Remove()
                            end
                        end
                    end
                end
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.7. Хуки урона, строительства, AntiPropLag и подключения
    -- ------------------------------------------------------------------------
    -- Мгновенная точная проверка PvP (PlayerShouldTakeDamage + EntityTakeDamage без задержки кэша!)
    hook.Add("PlayerShouldTakeDamage", "IronZones_PvPShouldTake", function(ply, attacker)
        if not IsValid(ply) then return end
        local tz = FindZoneAtPos(ply:GetPos())
        local az = IsValid(attacker) and FindZoneAtPos(attacker:GetPos()) or nil

        if IronZones.ActiveEvent and IronZones.ActiveEvent.preset == "laser_slice" and tz and tz.id == IronZones.ActiveEvent.zoneId and attacker == ply then
            return true
        end

        if tz and tz.flags and tz.flags.NoPvP then return false end
        if tz and tz.flags and tz.flags.IsolateDamage and (tz.flags.NoPvP or tz.flags.ForcePvP) and tz ~= az then return false end
        if az and az.flags and az.flags.IsolateDamage and (az.flags.NoPvP or az.flags.ForcePvP) and tz ~= az then return false end
    end)

    hook.Add("ScalePlayerDamage", "IronZones_ScaleDamageGuard", function(ply, hitgroup, dmg)
        if not IsValid(ply) then return end
        local attacker = dmg and dmg:GetAttacker()
        local tz = FindZoneAtPos(ply:GetPos())
        local az = IsValid(attacker) and FindZoneAtPos(attacker:GetPos()) or nil

        if IronZones.ActiveEvent and IronZones.ActiveEvent.preset == "laser_slice" and tz and tz.id == IronZones.ActiveEvent.zoneId and attacker == ply then
            return
        end

        if tz and tz.flags and tz.flags.NoPvP then dmg:ScaleDamage(0); dmg:SetDamage(0); return true end
        if tz and tz.flags and tz.flags.IsolateDamage and (tz.flags.NoPvP or tz.flags.ForcePvP) and tz ~= az then dmg:ScaleDamage(0); dmg:SetDamage(0); return true end
        if az and az.flags and az.flags.IsolateDamage and (az.flags.NoPvP or az.flags.ForcePvP) and tz ~= az then dmg:ScaleDamage(0); dmg:SetDamage(0); return true end
    end)

    hook.Add("EntityTakeDamage", "IronZones_DamageGuard", function(target, dmg)
        if not IsValid(target) then return end
        local attacker = dmg:GetAttacker()
        local inflictor = dmg:GetInflictor()
        local tz = FindZoneAtPos(target:GetPos()) or FindZoneAtPos(dmg:GetDamagePosition())
        local az = (IsValid(attacker) and FindZoneAtPos(attacker:GetPos())) or (IsValid(inflictor) and FindZoneAtPos(inflictor:GetPos())) or nil

        -- Внутри активной Лазерной Нарезки разрешаем урон от лазера (attacker == target)
        if IronZones.ActiveEvent and IronZones.ActiveEvent.preset == "laser_slice" and tz and tz.id == IronZones.ActiveEvent.zoneId and attacker == target then
            return
        end

        if tz and tz.flags and tz.flags.NoPvP then
            if target:IsPlayer() and target:IsOnFire() then target:Extinguish() end
            dmg:ScaleDamage(0); dmg:SetDamage(0); return true
        end
        if tz and tz.flags and tz.flags.IsolateDamage and (tz.flags.NoPvP or tz.flags.ForcePvP) and tz ~= az then
            dmg:ScaleDamage(0); dmg:SetDamage(0); return true
        end
        if az and az.flags and az.flags.IsolateDamage and (az.flags.NoPvP or az.flags.ForcePvP) and tz ~= az then
            dmg:ScaleDamage(0); dmg:SetDamage(0); return true
        end
    end)

    -- Запрет затаскивать пропы физганом внутрь NoBuild зоны
    hook.Add("PhysgunDrop", "IronZones_PhysgunNoBuildDrop", function(ply, ent)
        if not IsValid(ply) or not IsValid(ent) or IronZones.IsDedushka(ply) then return end
        if ent:IsPlayer() or IronZones.IsPersistent(ent) then return end
        local z = FindZoneAtPos(ent:GetPos())
        if z and z.flags and z.flags.NoBuild then
            ent:Remove()
            Notify(ply, "Затаскивать пропы и объекты в зону '" .. tostring(z.name) .. "' запрещено!", true)
        end
    end)

    -- 100% жёсткая блокировка стройки (все 7 Sandbox-хуков + проверка точки прицела!)
    local function CheckNoBuildZone(ply)
        if not IsValid(ply) or IronZones.IsDedushka(ply) then return end
        local z = FindZoneAtPos(ply:GetPos())
        if not z then
            local tr = ply:GetEyeTrace()
            if tr and tr.HitPos then z = FindZoneAtPos(tr.HitPos) end
        end
        if z and z.flags and z.flags.NoBuild then
            Notify(ply, "Строительство в зоне '" .. tostring(z.name) .. "' запрещено!", true)
            return false
        end
    end

    local BUILD_HOOKS = { "PlayerSpawnProp", "PlayerSpawnSENT", "PlayerSpawnSWEP", "PlayerSpawnVehicle", "PlayerSpawnNPC", "PlayerSpawnEffect", "PlayerSpawnRagdoll" }
    for _, hk in ipairs(BUILD_HOOKS) do
        hook.Add(hk, "IronZones_BuildGuard_" .. hk, CheckNoBuildZone)
    end

    hook.Add("PlayerSpawnedProp", "IronZones_AntiPropLag", function(ply, _, ent)
        if not IsValid(ply) or not IsValid(ent) then return end
        local z = FindZoneAtPos(ent:GetPos()) or FindZoneAtPos(ply:GetPos())
        if z and z.flags and z.flags.AntiPropLag then
            local phys = ent:GetPhysicsObject()
            if IsValid(phys) then phys:EnableMotion(false) end
        end
    end)

    hook.Add("CanTool", "IronZones_ToolGuard", function(ply, tr)
        if not IsValid(ply) or IronZones.IsDedushka(ply) then return end
        local z = FindZoneAtPos(ply:GetPos())
        if not z and tr and tr.HitPos then z = FindZoneAtPos(tr.HitPos) end
        if z and z.flags and (z.flags.NoTools or z.flags.NoBuild) then
            Notify(ply, "Тулган в зоне '" .. tostring(z.name) .. "' запрещён!", true)
            return false
        end
    end)


    -- 100% изоляция ГОЛОСОВОГО ЧАТА (микрофона) в зоне с флагом LocalChat!
    hook.Add("PlayerCanHearPlayersVoice", "IronZones_VoiceIsolation", function(listener, talker)
        if not IsValid(listener) or not IsValid(talker) or listener == talker then return end
        local tz = FindZoneAtPos(talker:GetPos())
        local lz = FindZoneAtPos(listener:GetPos())
        local tIso = tz and tz.flags and tz.flags.LocalChat
        local lIso = lz and lz.flags and lz.flags.LocalChat
        if tIso or lIso then
            if tz ~= lz then
                return false
            end
        end
    end)

    -- Дополнительная изоляция текстового чата (страховка поверх кастомных чатбоксов / ULX)
    hook.Add("PlayerCanSeePlayersChat", "IronZones_TextIsolation", function(text, teamOnly, listener, speaker)
        if not IsValid(listener) or not IsValid(speaker) or listener == speaker then return end
        if isstring(text) and (string.sub(text, 1, 1) == "!" or string.sub(text, 1, 1) == "/") then return end
        local sz = FindZoneAtPos(speaker:GetPos())
        local lz = FindZoneAtPos(listener:GetPos())
        local sIso = sz and sz.flags and sz.flags.LocalChat
        local lIso = lz and lz.flags and lz.flags.LocalChat
        if sIso or lIso then
            if sz ~= lz then
                return false
            end
        end
    end)

    hook.Add("PlayerNoClip", "IronZones_NoClipGuard", function(ply, desiredState)
        if not desiredState or not IsValid(ply) or IronZones.IsDedushka(ply) then return end
        local z = FindZoneAtPos(ply:GetPos())
        if z and z.flags and z.flags.NoNoclip then
            Notify(ply, "Noclip в зоне '" .. tostring(z.name) .. "' запрещён!", true)
            return false
        end
    end)

    hook.Add("PlayerInitialSpawn", "IronZones_ClientSync", function(ply)
        timer.Simple(2, function()
            if IsValid(ply) then
                Sync3DToAll(ply)
                if IronZones.ActiveEvent then BroadcastEventHUD() end
            end
        end)
    end)

    hook.Add("PlayerDisconnected", "IronZones_Cleanup", function(ply)
        IronZones.PlayerZone[ply] = nil
        IronZones.LastSafePos[ply] = nil
        if IsValid(ply) then
            local sid = ply:SteamID()
            IronZones.RateLimits[sid] = nil; IronZones.GateCooldown[sid] = nil; IronZones.DraftCorners[sid] = nil
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.8. Отправка состояния меню (разделение прав: Дедушка / Админ / Игрок)
    -- ------------------------------------------------------------------------
    local function OpenMenuForPlayer(ply, tabIdx)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        local isDed = IronZones.IsDedushka(ply)
        local isAdm = IronZones.IsAdmin(ply)
        local zonesOut = {}

        for i = 1, #IronZones.ZoneList do
            local z = IronZones.ZoneList[i]
            local occ = IronZones.ZoneOccupants[z.id] or {}
            local occNames = {}
            for j = 1, #occ do occNames[#occNames + 1] = occ[j].nick end
            local isOwner = (z.owner_sid == sid)

            zonesOut[#zonesOut + 1] = {
                id = z.id, name = z.name, desc = z.desc, ztype = z.ztype, accent = z.accent,
                shape = z.shape, radius = z.radius, vfx = z.vfx, allowed_groups = z.allowed_groups,
                access = z.access, owner_sid = z.owner_sid, owner_nick = z.owner_nick,
                expires_at = z.expires_at, exp_str = IronZones.FormatExpiry(z.expires_at),
                for_sale = z.for_sale, sale_price = z.sale_price, sale_days = z.sale_days,
                flags = z.flags, perms = z.perms, friends = z.friends,
                hasAccess = PlayerCanEnterZone(ply, z),
                hasPwd = (z.entry_password ~= ""),
                entry_password = (isDed or isOwner) and z.entry_password or "",
                paid_entry = z.paid_entry, entry_price = z.entry_price, entry_mins = z.entry_mins,
                vault_pts = (isDed or isOwner) and z.vault_pts or 0,
                total_earned = (isDed or isOwner) and z.total_earned or 0,
                visits_count = z.visits_count, insideCount = #occ, insideNames = table.concat(occNames, ", "),
            }
        end

        local onlinePlys = {}
        if isDed then
            local h = player_GetHumans()
            for i = 1, #h do
                if IsValid(h[i]) then onlinePlys[#onlinePlys + 1] = { sid = h[i]:SteamID(), nick = h[i]:Nick() } end
            end
        end

        local draft = IronZones.DraftCorners[sid]
        SendCompressed("IronZones_Open", {
            openTab = tabIdx or 1, isDedushka = isDed, isAdmin = isAdm, mySID = sid,
            mapName = game.GetMap(), serverDate = os.date("%d.%m.%Y %H:%M"),
            zones = zonesOut,
            activeEvent = IronZones.ActiveEvent and {
                title = IronZones.ActiveEvent.title, zoneName = IronZones.ActiveEvent.zoneName,
                zoneId = IronZones.ActiveEvent.zoneId, prize = IronZones.ActiveEvent.prize,
                timeLeft = math_max(0, math_floor(IronZones.ActiveEvent.endTime - CurTime())),
                leaderName = IronZones.ActiveEvent.leaderName,
            } or nil,
            onlinePlys = onlinePlys,
            hasP1 = draft ~= nil and draft.p1 ~= nil,
            hasP2 = draft ~= nil and draft.p2 ~= nil,
        }, ply)
    end

    -- ------------------------------------------------------------------------
    -- 2.9. Защищенный обработчик действий (Zero-Trust: Админы = ТОЛЬКО ИВЕНТЫ!)
    -- ------------------------------------------------------------------------
    net.Receive("IronZones_Action", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not CheckRateLimit(ply, 0.25) then return end

        local data = ReadCompressed()
        if not istable(data) or not isstring(data.act) then return end
        local act = data.act
        local sid = ply:SteamID()

        if act == "open" then OpenMenuForPlayer(ply, IronZones.SafeNum(data.tab, 1, 4, 1)); return end

        if act == "gate_password" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z or z.entry_password == "" then return end
            if string.Trim(tostring(data.password or "")) == z.entry_password then
                GrantTempPass(ply, z, 120); z.visits_count = z.visits_count + 1; SaveZoneToDB(z, true)
                TeleportToZone(ply, z); Notify(ply, "Пароль принят! Добро пожаловать в «" .. z.name .. "»!", false)
            else
                Notify(ply, "Неверный пароль от зоны «" .. z.name .. "»!", true)
            end
            return
        end

        if act == "gate_pay" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z then return end
            local _, hasPaid = ZoneNeedsGate(z)
            if not hasPaid then Notify(ply, "Платный вход отключен.", true) return end
            local price = math_floor(IronZones.SafeNum(z.entry_price, 1, 10000000, 0))
            if not HasPS(ply, price) then Notify(ply, "Недостаточно поинтов! Нужно: " .. IronZones.FormatNum(price) .. " pts.", true) return end
            TakePS(ply, price)
            local comm = IronZones.SafeNum(z.perms.CommissionPct, 0, 90, 10) / 100
            local ownerShare = math_floor(price * (1 - comm))
            z.vault_pts = (z.vault_pts or 0) + ownerShare
            z.total_earned = (z.total_earned or 0) + ownerShare
            z.visits_count = (z.visits_count or 0) + 1
            SaveZoneToDB(z, true)
            GrantTempPass(ply, z, z.entry_mins or 30)
            TeleportToZone(ply, z)
            Notify(ply, string.format("Билет куплен за %s pts (на %d мин)!", IronZones.FormatNum(price), z.entry_mins or 30), false)
            local ownerPly = player_GetBySteamID(z.owner_sid)
            if IsValid(ownerPly) then Notify(ownerPly, string.format("%s оплатил вход в «%s» (+%s pts в кассу)!", ply:Nick(), z.name, IronZones.FormatNum(ownerShare)), false) end
            return
        end

        if act == "owner_withdraw" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z or (z.owner_sid ~= sid and not IronZones.IsDedushka(ply)) then return end
            local amt = math_floor(z.vault_pts or 0)
            if amt <= 0 then Notify(ply, "Касса пуста.", true) return end
            z.vault_pts = 0; SaveZoneToDB(z, true); GivePS(ply, amt)
            Notify(ply, "Выручка получена: +" .. IronZones.FormatNum(amt) .. " поинтов!", false)
            OpenMenuForPlayer(ply, 1); return
        end

        if act == "owner_save_biz" and istable(data.biz) then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z or (z.owner_sid ~= sid and not IronZones.IsDedushka(ply)) then return end
            local b = data.biz
            if z.perms.CanPassword or IronZones.IsDedushka(ply) then
                z.entry_password = string.sub(string.Trim(tostring(b.password or "")), 1, 24)
            end
            if (z.perms.AllowMonetize and z.perms.CanPaidEntry) or IronZones.IsDedushka(ply) then
                z.paid_entry = tobool(b.paid_entry)
                z.entry_price = math_floor(IronZones.SafeNum(b.entry_price, 0, 1000000, 500))
                z.entry_mins = math_floor(IronZones.SafeNum(b.entry_mins, 5, 1440, 30))
            end
            SaveZoneToDB(z); Notify(ply, "Настройки бизнеса сохранены!", false); OpenMenuForPlayer(ply, 1); return
        end

        if act == "tp_zone" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z then return end
            local isEv = (IronZones.ActiveEvent and IronZones.ActiveEvent.zoneId == z.id)
            if not isEv and not PlayerCanEnterZone(ply, z) then
                local hasPwd, hasPaid = ZoneNeedsGate(z)
                if hasPwd or hasPaid then OpenGatePopupForPlayer(ply, z) else Notify(ply, "Нет доступа к этой зоне!", true) end
                return
            end
            if not isEv and not z.flags.AllowTeleport and not IronZones.IsDedushka(ply) and z.owner_sid ~= sid then
                Notify(ply, "Телепорт в эту зону отключен.", true); return
            end
            TeleportToZone(ply, z); Notify(ply, "Ты телепортирован в «" .. z.name .. "»!", false); return
        end

        if act == "buy_zone" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z or not z.for_sale or z.owner_sid ~= "" then Notify(ply, "Зона недоступна для покупки.", true) return end
            if z.access == "vip" and not IronZones.VIPRanks[string.lower(ply:GetUserGroup() or "")] then Notify(ply, "Только для VIP и выше!", true) return end
            if not HasPS(ply, z.sale_price) then Notify(ply, "Недостаточно поинтов!", true) return end
            TakePS(ply, z.sale_price)
            z.owner_sid = sid; z.owner_nick = ply:Nick()
            z.expires_at = (z.sale_days > 0) and (os_time() + z.sale_days * 86400) or 0
            z.friends = {}; SaveZoneToDB(z)
            Notify(nil, string.format("%s приобрел зону «%s»!", ply:Nick(), z.name), false)
            OpenMenuForPlayer(ply, 1); return
        end

        if act == "friend_add" or act == "friend_del" then
            local z = IronZones.Zones[tostring(data.id or "")]
            if not z or (z.owner_sid ~= sid and not IronZones.IsDedushka(ply)) then return end
            if not z.perms.CanInvite and not IronZones.IsDedushka(ply) then Notify(ply, "Приглашения отключены Дедушкой.", true) return end
            local fsid = string.Trim(tostring(data.fsid or ""))
            if fsid == "" then return end
            z.friends = z.friends or {}
            z.friends[fsid] = (act == "friend_add") and true or nil
            SaveZoneToDB(z); Notify(ply, "Список доступа обновлен.", false); OpenMenuForPlayer(ply, 1); return
        end

        -- АДМИНСКИЕ ДЕЙСТВИЯ: ТОЛЬКО ЗАПУСК/ОСТАНОВКА МЕРОПРИЯТИЙ (ga/admin/operator + Дедушка)
        if act == "adm_start_event" or act == "adm_stop_event" then
            if not IronZones.IsAdmin(ply) then Notify(ply, "Доступ только для Администрации!", true) return end
            if act == "adm_start_event" then
                StartZoneEvent(ply, tostring(data.zoneId or ""), tostring(data.presetId or "laser_slice"), data.prize, data.dur)
            else
                FinishEvent(nil, "остановлен " .. ply:Nick())
            end
            OpenMenuForPlayer(ply, 2)
            return
        end

        -- ДЕЙСТВИЯ ДЕДУШКИ (СТРОГО superadmin / OwnerSteamIDs - админам ЗАКРЫТО!)
        if string.sub(act, 1, 4) == "ded_" then
            if not IronZones.IsDedushka(ply) then Notify(ply, "Редактирование и продажа зон доступны ТОЛЬКО Дедушке!", true) return end

            if act == "ded_set_p1" then
                IronZones.DraftCorners[sid] = IronZones.DraftCorners[sid] or {}
                IronZones.DraftCorners[sid].p1 = ply:GetPos()
                Notify(ply, "Угол #1 зафиксирован!", false); OpenMenuForPlayer(ply, 4); return
            elseif act == "ded_set_p2" then
                IronZones.DraftCorners[sid] = IronZones.DraftCorners[sid] or {}
                IronZones.DraftCorners[sid].p2 = ply:GetPos()
                Notify(ply, "Угол #2 зафиксирован!", false); OpenMenuForPlayer(ply, 4); return
            elseif act == "ded_quick_box" then
                local rad = IronZones.SafeNum(data.radius, 100, 3000, 400)
                local p = ply:GetPos()
                IronZones.DraftCorners[sid] = { p1 = Vector(p.x - rad, p.y - rad, p.z - 20), p2 = Vector(p.x + rad, p.y + rad, p.z + 320), rad = rad }
                Notify(ply, "Размечена область радиусом " .. rad .. " вокруг тебя!", false); OpenMenuForPlayer(ply, 4); return
            elseif act == "ded_toggle_biz" then
                local z = IronZones.Zones[tostring(data.id or "")]
                if z then
                    z.perms.AllowMonetize = not z.perms.AllowMonetize
                    z.perms.CanPaidEntry = z.perms.AllowMonetize
                    if not z.perms.AllowMonetize then z.paid_entry = false end
                    SaveZoneToDB(z)
                    Notify(ply, "Бизнес на «" .. z.name .. "»: " .. (z.perms.AllowMonetize and "РАЗРЕШЕН" or "ЗАБРАН"), false)
                    OpenMenuForPlayer(ply, 3)
                end
                return
            elseif act == "ded_clear_owner" then
                local z = IronZones.Zones[tostring(data.id or "")]
                if z then
                    z.owner_sid = ""; z.owner_nick = ""; z.expires_at = 0; z.friends = {}; z.entry_password = ""; z.paid_entry = false
                    SaveZoneToDB(z); Notify(ply, "Владелец снят с «" .. z.name .. "».", false); OpenMenuForPlayer(ply, 3)
                end
                return
            elseif act == "ded_save_zone" and istable(data.zone) then
                local dz = data.zone
                local zid = string.Trim(tostring(dz.id or ""))
                local existing = IronZones.Zones[zid]
                local mn, mx
                local draft = IronZones.DraftCorners[sid]
                if draft and draft.p1 and draft.p2 then
                    mn = Vector(math_min(draft.p1.x, draft.p2.x), math_min(draft.p1.y, draft.p2.y), math_min(draft.p1.z, draft.p2.z))
                    mx = Vector(math_max(draft.p1.x, draft.p2.x), math_max(draft.p1.y, draft.p2.y), math_max(draft.p1.z, draft.p2.z))
                    if (mx.z - mn.z) < 120 then mx.z = mn.z + 280 end
                    IronZones.DraftCorners[sid] = nil
                elseif existing then
                    mn, mx = existing.min, existing.max
                else
                    Notify(ply, "Сначала задай Угол #1 и Угол #2 (или Быстрая R=400/800)!", true) return
                end

                if zid == "" then zid = "zone_" .. os_time() .. "_" .. math.random(100, 999) end

                local shape = tostring(dz.shape or "box")
                if shape ~= "box" and shape ~= "cylinder" and shape ~= "sphere" then shape = "box" end
                local rad = IronZones.SafeNum(dz.radius, 80, 3000, math_max((mx.x - mn.x) * 0.5, (mx.y - mn.y) * 0.5))
                if shape == "cylinder" or shape == "sphere" then
                    local c = (mn + mx) * 0.5
                    mn = Vector(c.x - rad, c.y - rad, shape == "sphere" and (c.z - rad) or mn.z)
                    mx = Vector(c.x + rad, c.y + rad, shape == "sphere" and (c.z + rad) or mx.z)
                end

                local expiresAt = existing and existing.expires_at or 0
                local tMode = tostring(dz.time_mode or "keep")
                if tMode == "forever" then expiresAt = 0
                elseif tMode == "hours" then expiresAt = os_time() + math_floor(IronZones.SafeNum(dz.time_val, 1, 8760, 24) * 3600)
                elseif tMode == "days" then expiresAt = os_time() + math_floor(IronZones.SafeNum(dz.time_val, 1, 3650, 7) * 86400)
                elseif tMode == "date" then
                    local parsed = IronZones.ParseDateString(dz.date_str)
                    if not parsed or parsed <= os_time() then Notify(ply, "Неверная дата! Формат: ДД.ММ.ГГГГ ЧЧ:ММ", true) return end
                    expiresAt = parsed
                end

                local ownerSID = string.Trim(tostring(dz.owner_sid or ""))
                local ownerNick = string.Trim(tostring(dz.owner_nick or ""))
                if ownerSID ~= "" and ownerNick == "" then
                    local op = player_GetBySteamID(ownerSID)
                    ownerNick = IsValid(op) and op:Nick() or ownerSID
                elseif ownerSID == "" then ownerNick = ""; expiresAt = 0 end

                local flags = table.Copy(IronZones.DefaultFlags)
                if istable(dz.flags) then
                    for k, _ in pairs(IronZones.DefaultFlags) do
                        if dz.flags[k] ~= nil then flags[k] = tobool(dz.flags[k]) end
                    end
                end

                local perms = table.Copy(IronZones.DefaultPerms)
                if istable(dz.perms) then
                    for k, def in pairs(IronZones.DefaultPerms) do
                        if dz.perms[k] ~= nil then perms[k] = isbool(def) and tobool(dz.perms[k]) or IronZones.SafeNum(dz.perms[k], 0, 90, def) end
                    end
                end

                local ag = string.sub(string.Trim(tostring(dz.allowed_groups or "")), 1, 160)
                local vfx = tostring(dz.vfx or "neon_pulse")
                local z = {
                    id = zid, name = string.sub(string.Trim(tostring(dz.name or "Новая зона")), 1, 48),
                    desc = string.sub(string.Trim(tostring(dz.desc or "")), 1, 160),
                    ztype = tostring(dz.ztype or "custom"), accent = tostring(dz.accent or "cyan"),
                    access = tostring(dz.access or "all"), allowed_groups = ag, groupsMap = ParseGroupsMap(ag),
                    shape = shape, radius = rad, radiusSqr = rad * rad, vfx = vfx,
                    owner_sid = ownerSID, owner_nick = ownerNick, expires_at = expiresAt,
                    for_sale = tobool(dz.for_sale),
                    sale_price = math_floor(IronZones.SafeNum(dz.sale_price, 0, 100000000, 0)),
                    sale_days = math_floor(IronZones.SafeNum(dz.sale_days, 0, 3650, 7)),
                    min = mn, max = mx, center = (mn + mx) * 0.5, flags = flags, perms = perms,
                    friends = existing and existing.friends or {},
                    entry_password = existing and existing.entry_password or "",
                    paid_entry = existing and existing.paid_entry or false,
                    entry_price = existing and existing.entry_price or 0,
                    entry_mins = existing and existing.entry_mins or 30,
                    vault_pts = existing and existing.vault_pts or 0,
                    total_earned = existing and existing.total_earned or 0,
                    visits_count = existing and existing.visits_count or 0,
                }
                SaveZoneToDB(z)
                Notify(ply, "Зона «" .. z.name .. "» (" .. shape .. ", " .. vfx .. ") сохранена!", false)
                OpenMenuForPlayer(ply, 4); return
            elseif act == "ded_delete_zone" then
                local zid = string.Trim(tostring(data.id or ""))
                if zid ~= "" then
                    sql_Query("DELETE FROM ironzones_list WHERE id = " .. sql_SQLStr(zid))
                    LoadZonesForCurrentMap(); Sync3DToAll(nil)
                    Notify(ply, "Зона удалена.", false); OpenMenuForPlayer(ply, 3)
                end
                return
            end
        end
    end)

    hook.Add("PlayerSay", "IronZones_ChatAndLocal", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.Trim(IronZones.LowerRU(text))
        if low == "!зоны" or low == "/зоны" or low == "!zones" or low == "/zones" then OpenMenuForPlayer(ply, 1); return ""
        elseif low == "!ивент" or low == "/ивент" or low == "!ивенты" then OpenMenuForPlayer(ply, 2); return ""
        elseif low == "!зоныдед" then if IronZones.IsDedushka(ply) then OpenMenuForPlayer(ply, 3) end return ""
        elseif string.sub(low, 1, 14) == "!доступ " or low == "!доступ" then
            local z = IronZones.Zones[IronZones.PlayerZone[ply] or ""]
            if not z then Notify(ply, "Ты должен находиться внутри своей зоны!", true) return "" end
            if z.owner_sid ~= ply:SteamID() and not IronZones.IsDedushka(ply) then Notify(ply, "Нет прав.", true) return "" end
            if not z.perms.CanInvite and not IronZones.IsDedushka(ply) then Notify(ply, "Приглашения отключены Дедушкой.", true) return "" end
            local targetQ = string.Trim(string.sub(text, 15) or "")
            if targetQ == "" then Notify(ply, "Использование: !доступ <ник>", true) return "" end
            local target
            for _, p in ipairs(player_GetHumans()) do
                if string.find(IronZones.LowerRU(p:Nick()), IronZones.LowerRU(targetQ), 1, true) then target = p break end
            end
            if not IsValid(target) then Notify(ply, "Игрок не найден.", true) return "" end
            local tsid = target:SteamID()
            z.friends = z.friends or {}
            z.friends[tsid] = (not z.friends[tsid]) and true or nil
            Notify(ply, z.friends[tsid] and ("Доступ выдан: " .. target:Nick()) or ("Доступ забран: " .. target:Nick()), false)
            SaveZoneToDB(z); return ""
        end

        local z = FindZoneAtPos(ply:GetPos())
        if z and z.flags and z.flags.LocalChat and string.sub(text, 1, 1) ~= "!" and string.sub(text, 1, 1) ~= "/" then
            local recips = {}
            for _, h in ipairs(player_GetHumans()) do
                if IsValid(h) and FindZoneAtPos(h:GetPos()) == z then
                    recips[#recips + 1] = h
                end
            end
            if #recips > 0 then
                SendCompressed("IronZones_LocalChat", { zone = z.name, accent = z.accent, nick = ply:Nick(), msg = text }, recips)
            end
            return ""
        end
    end)

end

-- ============================================================================
-- 3. КЛИЕНТСКАЯ ЧАСТЬ (CLIENT - 3 ФОРМЫ, 5 3D-ЭФФЕКТОВ, ЛАЗЕРЫ, ПУЛЬТ ИВЕНТОВ)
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
    local render_SetColorMaterial  = render.SetColorMaterial
    local render_DrawWireframeBox  = render.DrawWireframeBox
    local render_DrawWireframeSphere = render.DrawWireframeSphere
    local render_DrawBox           = render.DrawBox
    local render_DrawBeam          = render.DrawBeam
    local render_SetMaterial       = render.SetMaterial
    local cam_Start3D2D            = cam.Start3D2D
    local cam_End3D2D              = cam.End3D2D
    local math_Clamp               = math.Clamp
    local math_floor               = math.floor
    local math_max                 = math.max
    local math_sin                 = math.sin
    local math_cos                 = math.cos
    local math_pi                  = math.pi
    local math_Approach            = math.Approach
    local CurTime                  = CurTime
    local FrameTime                = FrameTime
    local ScrW                     = ScrW
    local ScrH                     = ScrH

    local function CreateFont(name, size, weight)
        surface_CreateFont(name, { font = "Roboto", size = size, weight = weight or 600, extended = true, antialias = true })
    end

    CreateFont("IZone_Title",   24, 800)
    CreateFont("IZone_Section", 17, 700)
    CreateFont("IZone_Tab",     14, 700)
    CreateFont("IZone_Bold",    15, 700)
    CreateFont("IZone_Text",    15, 500)
    CreateFont("IZone_Small",   13, 500)
    CreateFont("IZone_HUD",     19, 800)
    CreateFont("IZone_3DTitle", 40, 800)
    CreateFont("IZone_3DSub",   24, 700)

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
        purple      = Color(185, 105, 255, 255),
        crimson     = Color(255, 68, 96, 255),
        hudBg       = Color(10, 14, 24, 228),
        fillCyan    = Color(0, 215, 255, 75),
        fillGreen   = Color(40, 225, 130, 75),
        fillGold    = Color(255, 196, 48, 75),
        fillPurple  = Color(185, 105, 255, 75),
        fillCrimson = Color(255, 68, 96, 75),
        beaconGlow  = Color(0, 225, 255, 42),
        laserCore   = Color(255, 40, 75, 255),
    }

    local ACCENTS = { cyan = C.cyan, green = C.green, gold = C.gold, purple = C.purple, crimson = C.crimson }
    local FILLS   = { cyan = C.fillCyan, green = C.fillGreen, gold = C.fillGold, purple = C.fillPurple, crimson = C.fillCrimson }
    local RGB_COL_CACHE  = {}
    local RGB_FILL_CACHE = {}
    local C_COLORLESS_WIRE = Color(220, 235, 255, 115)

    local function GetAccentColors(acc)
        local s = tostring(acc or "cyan")
        if s == "none" or s == "invisible" then
            return C.cyan, nil, true
        end
        if ACCENTS[s] then
            return ACCENTS[s], FILLS[s], false
        end
        if RGB_COL_CACHE[s] then
            return RGB_COL_CACHE[s], RGB_FILL_CACHE[s], false
        end
        local rr, gg, bb = string.match(s, "^rgb:(%d+),(%d+),(%d+)$")
        if rr then
            rr = math_Clamp(tonumber(rr) or 0, 0, 255)
            gg = math_Clamp(tonumber(gg) or 220, 0, 255)
            bb = math_Clamp(tonumber(bb) or 255, 0, 255)
            local c1 = Color(rr, gg, bb, 255)
            local c2 = Color(rr, gg, bb, 85)
            RGB_COL_CACHE[s] = c1
            RGB_FILL_CACHE[s] = c2
            return c1, c2, false
        end
        return C.cyan, C.fillCyan, false
    end

    local function IsHoldingZoneCreatorTool(lp)
        if not IsValid(lp) then return false end
        local wep = lp:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return false end
        local cv = GetConVar("gmod_toolmode")
        return cv ~= nil and cv:GetString() == "custom_zone_creator"
    end

    -- Предвычисленная палитра из 36 неоновых RGB-оттенков (0 Color() аллокаций в кадре!)
    local RAINBOW_PALETTE = {}
    for i = 0, 35 do
        RAINBOW_PALETTE[i + 1] = HSVToColor(i * 10, 0.85, 1.0)
    end

    -- Предвычисленный единичный круг из 24 сегментов для рендера цилиндров и сканеров (0 Vector() аллокаций!)
    local CIRCLE_SEG = 24
    local UNIT_COS, UNIT_SIN = {}, {}
    for i = 0, CIRCLE_SEG do
        local a = (i / CIRCLE_SEG) * math_pi * 2
        UNIT_COS[i] = math_cos(a)
        UNIT_SIN[i] = math_sin(a)
    end

    local MAT_LASER = Material("cable/redlaser")
    local MAT_BEAM  = Material("sprites/laserbeam")

    local VEC_ZERO = Vector(0, 0, 0)
    local ANG_ZERO = Angle(0, 0, 0)
    local SIGN_ANG = Angle(0, 0, 90)
    local TMP_P1   = Vector(0, 0, 0)
    local TMP_P2   = Vector(0, 0, 0)

    local ICO = {
        map     = Material("icon16/map.png", "smooth"),
        shield  = Material("icon16/shield.png", "smooth"),
        fire    = Material("icon16/lightning.png", "smooth"),
        coins   = Material("icon16/coins.png", "smooth"),
        cog     = Material("icon16/cog.png", "smooth"),
        accept  = Material("icon16/tick.png", "smooth"),
        cancel  = Material("icon16/cross.png", "smooth"),
        add     = Material("icon16/add.png", "smooth"),
        refresh = Material("icon16/arrow_refresh.png", "smooth"),
        user    = Material("icon16/user.png", "smooth"),
        key     = Material("icon16/key.png", "smooth"),
        trophy  = Material("icon16/award_star_gold_3.png", "smooth"),
        eye     = Material("icon16/eye.png", "smooth"),
        chart   = Material("icon16/chart_bar.png", "smooth"),
    }

    local CL = {
        frame     = nil,
        gateFrame = nil,
        activeTab = 1,
        lastF9    = 0,
        zones3D   = {},
        showAll3D = false,
        zoneHUD   = { inZone = false },
        eventHUD  = { active = false },
        laser     = { active = false },
    }

    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start("IronZones_Action")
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

    concommand.Add("ironclad_zones", function() SendAction({ act = "open", tab = 1 }) end)

    -- Хоткей F9 отключен: единое меню на F7 и !зоны

    -- ------------------------------------------------------------------------
    -- 3.4. ВАУ 3D-рендер: Кубы / Сферы / Цилиндры + 5 эффектов + ЛАЗЕРЫ (0 GC!)
    -- ------------------------------------------------------------------------
    local function DrawRingBeam(cx, cy, zPos, rad, col, width)
        render_SetMaterial(MAT_BEAM)
        for s = 0, CIRCLE_SEG - 1 do
            TMP_P1.x = cx + UNIT_COS[s] * rad
            TMP_P1.y = cy + UNIT_SIN[s] * rad
            TMP_P1.z = zPos
            TMP_P2.x = cx + UNIT_COS[s + 1] * rad
            TMP_P2.y = cy + UNIT_SIN[s + 1] * rad
            TMP_P2.z = zPos
            render_DrawBeam(TMP_P1, TMP_P2, width, 0, 1, col)
        end
    end

    hook.Add("PostDrawTranslucentRenderables", "IronZones_Draw3DSpectacle", function(depth, sky)
        if sky then return end
        local now = CurTime()

        -- 1. Рендер активного смертельного луча «ЛАЗЕРНОЙ НАРЕЗКИ»
        local ls = CL.laser
        if ls and ls.active then
            if now >= (ls.endT or 0) then
                ls.active = false
            else
                local frac = (now - ls.startT) / math_max(0.05, ls.endT - ls.startT)
                local curC = ls.startC + (ls.endC - ls.startC) * frac
                if ls.axis == "x" then
                    TMP_P1.x = curC; TMP_P1.y = ls.minY; TMP_P1.z = ls.zPos
                    TMP_P2.x = curC; TMP_P2.y = ls.maxY; TMP_P2.z = ls.zPos
                else
                    TMP_P1.x = ls.minX; TMP_P1.y = curC; TMP_P1.z = ls.zPos
                    TMP_P2.x = ls.maxX; TMP_P2.y = curC; TMP_P2.z = ls.zPos
                end
                render_SetMaterial(MAT_LASER)
                render_DrawBeam(TMP_P1, TMP_P2, 16, 0, 1, C.laserCore)
                render_SetMaterial(MAT_BEAM)
                render_DrawBeam(TMP_P1, TMP_P2, 6, 0, 1, C.white)
            end
        end

        -- 2. Рендер 3D-зон с выбранными формами и эффектами
        local list = CL.zones3D
        if #list == 0 then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local lpPos = lp:GetPos()
        local eyeYaw = lp:EyeAngles().y - 90
        local rbIdx = (math_floor(now * 12) % 36) + 1
        local scanFrac = (math_sin(now * 2.2) + 1) * 0.5

        local holdingTool = IsHoldingZoneCreatorTool(lp)

        for i = 1, #list do
            local z = list[i]
            if z.show3D or CL.showAll3D or holdingTool then
                local distSqr = lpPos:DistToSqr(z.center)
                if distSqr < 25000000 then -- до 5000 юнитов (маяк виден издалека!)
                    if z.isColorless then
                        -- Бесцветная зона: абсолютно невидима для игроков; тонкий контур виден ТОЛЬКО Дедушке с тулганом!
                        if holdingTool or CL.showAll3D then
                            render_SetColorMaterial()
                            if z.shape == "sphere" then
                                render_DrawWireframeSphere(z.center, z.radius, 14, 10, C_COLORLESS_WIRE, true)
                            else
                                render_DrawWireframeBox(VEC_ZERO, ANG_ZERO, z.min, z.max, C_COLORLESS_WIRE, true)
                            end
                        end
                    else
                        local col = (z.vfx == "rainbow") and RAINBOW_PALETTE[rbIdx] or (z.customCol or C.cyan)
                        local fill = z.customFill or C.fillCyan

                        -- Основная геометрия: СТРОГО ТОЛЬКО СНАРУЖИ (изнутри зона на 100% прозрачна!)
                        render_SetColorMaterial()
                        if z.shape == "sphere" then
                            render.DrawSphere(z.center, z.radius, 18, 14, fill)
                            render_DrawWireframeSphere(z.center, z.radius, 16, 12, col, true)
                        elseif z.shape == "cylinder" then
                            DrawRingBeam(z.center.x, z.center.y, z.min.z + 4, z.radius, col, 8)
                            DrawRingBeam(z.center.x, z.center.y, z.max.z, z.radius, col, 8)
                            DrawRingBeam(z.center.x, z.center.y, z.center.z, z.radius, col, 5)
                        else
                            render_DrawBox(z.center, ANG_ZERO, z.relMin, z.relMax, fill)
                            render_DrawWireframeBox(VEC_ZERO, ANG_ZERO, z.min, z.max, col, true)
                        end

                        -- Дополнительные неоновые эффекты (самореклама зоны!)
                        if z.vfx == "cyber_scan" then
                            local sz = z.min.z + (z.max.z - z.min.z) * scanFrac
                            DrawRingBeam(z.center.x, z.center.y, sz, z.radius, col, 8)
                        elseif z.vfx == "beacon" then
                            TMP_P1.x = z.center.x; TMP_P1.y = z.center.y; TMP_P1.z = z.min.z
                            TMP_P2.x = z.center.x; TMP_P2.y = z.center.y; TMP_P2.z = z.max.z + 1800
                            render_SetMaterial(MAT_BEAM)
                            render_DrawBeam(TMP_P1, TMP_P2, 32, 0, 1, col)
                        elseif z.vfx == "energy_shield" and z.shape == "box" then
                            local pulseZ = z.min.z + 6 + scanFrac * 18
                            DrawRingBeam(z.center.x, z.center.y, pulseZ, z.radius * 0.9, col, 5)
                        end

                        -- Парящая 3D2D-вывеска (до 1600 юнитов)
                        if distSqr < 2560000 then
                            SIGN_ANG.y = eyeYaw
                            cam_Start3D2D(z.signPos, SIGN_ANG, 0.22)
                                draw_RoundedBox(14, -230, -48, 460, 96, C.hudBg)
                                surface_SetDrawColor(col)
                                surface_DrawRect(-220, -48, 440, 4)
                                draw_SimpleText(z.name, "IZone_3DTitle", 0, -14, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                if z.sub ~= "" then
                                    draw_SimpleText(z.sub, "IZone_3DSub", 0, 26, C.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                end
                            cam_End3D2D()
                        end
                    end
                end
            end
        end
    end)

    hook.Add("HUDPaint", "IronZones_NeonHUD", function()
        local sw = ScrW()
        local now = CurTime()
        local topY = 18

        local zh = CL.zoneHUD
        if zh and zh.inZone then
            local bw, bh = 380, 56
            local bx = math_floor((sw - bw) * 0.5)
            local accent = GetAccentColors(zh.accent)
            draw_RoundedBox(10, bx, topY, bw, bh, C.hudBg)
            surface_SetDrawColor(accent); surface_DrawRect(bx + 10, topY, bw - 20, 2)
            draw_SimpleText(tostring(zh.name or "ЗОНА"), "IZone_HUD", bx + bw * 0.5, topY + 20, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tag = zh.noPvP and "БЕЗОПАСНАЯ ЗОНА" or (zh.forcePvP and "PVP-АРЕНА" or "ПРИВАТНАЯ ЗОНА")
            if zh.owner and zh.owner ~= "" then tag = "Владелец: " .. zh.owner .. " (до " .. tostring(zh.expires or "Навсегда") .. ")" end
            draw_SimpleText(tag, "IZone_Small", bx + bw * 0.5, topY + 41, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            topY = topY + bh + 10
        end

        local ev = CL.eventHUD
        if ev and ev.active then
            local bw, bh = 460, 68
            local bx = math_floor((sw - bw) * 0.5)
            local accent = ACCENTS[ev.accent] or C.purple
            local left = math_max(0, math_floor((ev.endTime or 0) - now))
            local tStr = string.format("%02d:%02d", math_floor(left / 60), left % 60)
            draw_RoundedBox(10, bx, topY, bw, bh, C.hudBg)
            surface_SetDrawColor(accent); surface_DrawRect(bx + 10, topY, bw - 20, 2)
            draw_SimpleText("ИВЕНТ: " .. tostring(ev.title) .. "  |  " .. tStr, "IZone_HUD", bx + bw * 0.5, topY + 20, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local sub = string.format("Зона: %s  |  Лидер: %s (%d)  |  Приз: %s pts [F7 / !ивент]",
                tostring(ev.zoneName), tostring(ev.leaderName), tonumber(ev.leaderVal) or 0, IronZones.FormatNum(ev.prize))
            draw_SimpleText(sub, "IZone_Small", bx + bw * 0.5, topY + 46, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.5. Zero-Overlap UI компоненты
    -- ------------------------------------------------------------------------
    local function DrawIcon(mat, x, y, sz)
        if not mat then return end
        surface_SetDrawColor(255, 255, 255, 255); surface_SetMaterial(mat); surface_DrawTexturedRect(x, y, sz, sz)
    end

    local function StyleScrollBar(scroll)
        local vbar = scroll:GetVBar()
        if not IsValid(vbar) then return end
        vbar:SetWide(8); vbar:SetHideButtons(true)
        vbar.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.bgInput) end
        vbar.btnGrip.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.border) end
    end

    local function CreateNeonButton(parent, label, accentCol, iconMat, onClick, fontName)
        local btn = vgui.Create("DButton", parent)
        btn:SetText(""); btn:SetCursor("hand")
        local accent = accentCol or C.cyan; local fnt = fontName or "IZone_Bold"; local hoverAmt = 0
        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered() and self:IsEnabled()
            hoverAmt = math_Approach(hoverAmt, hovered and 1 or 0, FrameTime() * 8)
            draw_RoundedBox(9, 0, 0, w, h, hovered and C.bgCardHover or C.bgCard)
            draw_RoundedBoxEx(9, 0, h - 3, w, 3, accent, false, false, true, true)
            if hoverAmt > 0.05 then surface_SetDrawColor(accent.r, accent.g, accent.b, math_floor(170 * hoverAmt))
            else surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 145) end
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            if iconMat then
                surface.SetFont(fnt); local tw = surface.GetTextSize(label)
                local sx = math_floor((w - (16 + 6 + tw)) * 0.5)
                DrawIcon(iconMat, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(label, fnt, sx + 22, h * 0.5 - 1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw_SimpleText(label, fnt, w * 0.5, h * 0.5 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        btn.DoClick = function() surface_PlaySound("UI/buttonclick.wav"); if onClick then onClick(btn) end end
        return btn
    end

    local function CreateFlexRow(parent, height, gap)
        local row = vgui.Create("DPanel", parent)
        row:Dock(TOP); row:SetTall(height); row:DockMargin(0, 0, 0, 8); row.Paint = function() end
        row._items = {}; row._gap = gap or 8
        function row:AddItem(pnl, weight)
            pnl:SetParent(self); self._items[#self._items + 1] = { pnl = pnl, w = weight or 1 }; self:InvalidateLayout(true); return pnl
        end
        row.PerformLayout = function(self, w, h)
            local n = #self._items; if n == 0 then return end
            local tw = 0; for i = 1, n do tw = tw + self._items[i].w end
            local availW = w - self._gap * (n - 1); local x = 0
            for i = 1, n do
                local it = self._items[i]
                local iw = (i == n) and (w - x) or math_floor(availW * (it.w / tw))
                if IsValid(it.pnl) then it.pnl:SetPos(x, 0); it.pnl:SetSize(iw, h) end
                x = x + iw + self._gap
            end
        end
        return row
    end

    local function CreateNeonCard(parent, title, accentCol, iconMat, tall)
        local card = vgui.Create("DPanel", parent)
        card:Dock(TOP); if tall then card:SetTall(tall) end
        card:DockMargin(0, 0, 0, 10); card:DockPadding(14, 42, 14, 12)
        local accent = accentCol or C.cyan
        card.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_RoundedBoxEx(10, 0, 0, w, 34, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 225); surface_DrawRect(0, 32, w, 2)
            local tx = 14; if iconMat then DrawIcon(iconMat, 12, 9, 16); tx = 34 end
            draw_SimpleText(title, "IZone_Section", tx, 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return card
    end

    local function CreateNeonInput(parent, label, initVal, isNumeric)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP); wrap:SetTall(54); wrap:DockMargin(0, 0, 0, 6)
        wrap.Paint = function() draw_SimpleText(label, "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local entry = vgui.Create("DTextEntry", wrap)
        entry:SetPos(0, 20); entry:SetTall(32); entry:SetFont("IZone_Text")
        entry:SetText(tostring(initVal or "")); entry:SetNumeric(isNumeric == true)
        entry:SetTextColor(C.text); entry:SetCursorColor(C.cyan)
        entry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.cyan or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end
        wrap.PerformLayout = function(_, w) entry:SetWide(w) end
        return wrap, entry
    end

    local function CreateNeonToggle(parent, label, initVal, onChange)
        local pnl = vgui.Create("DButton", parent)
        pnl:SetText(""); pnl:SetCursor("hand"); pnl._val = (initVal == true)
        pnl.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgInput)
            draw_SimpleText(label, "IZone_Small", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sw, sh = 42, 20; local sx, sy = w - sw - 8, math_floor((h - sh) * 0.5)
            draw_RoundedBox(10, sx, sy, sw, sh, self._val and C.greenSoft or C.bgCard)
            surface_SetDrawColor(self._val and C.green or C.border); surface.DrawOutlinedRect(sx, sy, sw, sh, 1)
            draw_RoundedBox(7, self._val and (sx + sw - 16) or (sx + 3), sy + 3, 14, 14, self._val and C.green or C.textMuted)
        end
        pnl.DoClick = function(self) self._val = not self._val; surface_PlaySound("UI/buttonclick.wav"); if onChange then onChange(self._val) end end
        return pnl
    end

    -- ------------------------------------------------------------------------
    -- 3.6. ВАУ-ОКНО НА ВХОДЕ (GATE POPUP: ПАРОЛЬ И/ИЛИ ПЛАТНЫЙ ВХОД)
    -- ------------------------------------------------------------------------
    local function OpenGatePopup(g)
        if IsValid(CL.gateFrame) then CL.gateFrame:Remove() end
        local accent = ACCENTS[g.accent] or C.gold
        local fh = (g.hasPwd and g.hasPaid) and 385 or 300
        local f = vgui.Create("DFrame")
        f:SetSize(480, fh); f:Center(); f:SetTitle(""); f:SetDraggable(true); f:ShowCloseButton(false); f:MakePopup()
        if _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end
        f:DockPadding(16, 68, 16, 16); CL.gateFrame = f

        f.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 58, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent); surface_DrawRect(0, 56, w, 3)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 175); surface.DrawOutlinedRect(0, 0, w, h, 1)
            DrawIcon(g.hasPaid and ICO.coins or ICO.key, 16, 17, 22)
            draw_SimpleText("ВХОД В ЗОНУ: " .. tostring(g.name), "IZone_Title", 46, 28, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local info = vgui.Create("DPanel", f)
        info:Dock(TOP); info:SetTall(76); info:DockMargin(0, 0, 0, 10)
        info.Paint = function(_, w, h)
            draw_RoundedBox(10, 0, 0, w, h, C.bgCard)
            draw_SimpleText(g.desc ~= "" and g.desc or "Приватная зона с особым доступом", "IZone_Bold", 14, 20, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(string.format("Владелец: %s  |  Внутри сейчас: %d чел.", g.owner ~= "" and g.owner or "Сервер", g.insideCount or 0), "IZone_Small", 14, 42, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local perks = (g.noPvP and "[SafeZone] " or "") .. (g.autoHeal and "[Авто-хил] " or "") .. (g.localChat and "[Локальный чат]" or "")
            draw_SimpleText(perks ~= "" and perks or "Эксклюзивная территория", "IZone_Small", 14, 60, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        if g.hasPwd then
            local pwdRow = CreateFlexRow(f, 40, 8)
            local pIn = vgui.Create("DTextEntry", pwdRow)
            pIn:SetFont("IZone_Bold"); pIn:SetPlaceholderText("Введи пароль от зоны..."); pIn:SetTextColor(C.text); pIn:SetCursorColor(C.cyan)
            pIn.Paint = function(self, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(self:HasFocus() and C.cyan or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan) end
            pwdRow:AddItem(pIn, 1.3)
            pwdRow:AddItem(CreateNeonButton(pwdRow, "ВОЙТИ ПО ПАРОЛЮ", C.cyan, ICO.key, function()
                SendAction({ act = "gate_password", id = g.id, password = pIn:GetValue() }); if IsValid(f) then f:Close() end
            end, "IZone_Small"), 1.1)
        end

        if g.hasPaid then
            local payCard = vgui.Create("DPanel", f)
            payCard:Dock(TOP); payCard:SetTall(92); payCard:DockMargin(0, 2, 0, 10); payCard:DockPadding(12, 36, 12, 10)
            payCard.Paint = function(_, w, h)
                draw_RoundedBox(10, 0, 0, w, h, C.bgCard); surface_SetDrawColor(C.gold); surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw_SimpleText(string.format("ПЛАТНЫЙ ВХОД: %s pts (билет на %d мин)", IronZones.FormatNum(g.entryPrice), g.entryMins or 30), "IZone_Bold", w * 0.5, 18, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            local payBtn = CreateNeonButton(payCard, "ОПЛАТИТЬ " .. IronZones.FormatNum(g.entryPrice) .. " PTS И ВОЙТИ!", C.green, ICO.coins, function()
                SendAction({ act = "gate_pay", id = g.id }); if IsValid(f) then f:Close() end
            end)
            payBtn:Dock(FILL)
        end

        local closeBtn = CreateNeonButton(f, "УЙТИ / ЗАКРЫТЬ", C.crimson, ICO.cancel, function() f:Close() end)
        closeBtn:Dock(BOTTOM); closeBtn:SetTall(38)
    end

    -- ------------------------------------------------------------------------
    -- 3.7. Вкладка 1: ЗОНЫ И БИЗНЕС ВЛАДЕЛЬЦА
    -- ------------------------------------------------------------------------
    local function BuildTabZones(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local zones = st.zones or {}
        if #zones == 0 then
            local empty = CreateNeonCard(scroll, "НА КАРТЕ " .. tostring(st.mapName) .. " ПОКА НЕТ ЗОН", C.cyan, ICO.map, 110)
            local l = vgui.Create("DLabel", empty); l:Dock(FILL); l:SetFont("IZone_Text"); l:SetTextColor(C.textMuted)
            l:SetText("Дедушка может создать зоны, VIP-приваты и арены во вкладке «СОЗДАТЕЛЬ И ПРАВА».")
            return
        end

        for i = 1, #zones do
            local z = zones[i]
            local accent = ACCENTS[z.accent] or C.cyan
            local isMine = (z.owner_sid == st.mySID)
            local canBiz = (z.perms and z.perms.AllowMonetize and z.perms.CanPaidEntry)
            local card = CreateNeonCard(scroll, string.format("%s  [%s]  |  Внутри: %d чел.", z.name, string.upper(z.shape or "BOX"), z.insideCount or 0), accent, ICO.map, isMine and 340 or 142)
            card:DockMargin(0, 0, 6, 10)

            local info = vgui.Create("DPanel", card)
            info:Dock(TOP); info:SetTall(46); info:DockMargin(0, 0, 0, 8)
            info.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(z.desc ~= "" and z.desc or "Универсальная зона сервера", "IZone_Text", 12, 14, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local ownerStr = (z.owner_sid ~= "") and ("Владелец: " .. z.owner_nick .. "  |  Срок: " .. z.exp_str)
                    or (z.for_sale and ("ПРОДАЕТСЯ: " .. IronZones.FormatNum(z.sale_price) .. " pts (" .. (z.sale_days > 0 and (z.sale_days .. " дн.") or "Навсегда") .. ")") or (z.allowed_groups ~= "" and ("Группы: " .. z.allowed_groups) or "Свободная зона"))
                draw_SimpleText(ownerStr, "IZone_Small", 12, 33, z.for_sale and z.owner_sid == "" and C.gold or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local rTag = (z.paid_entry and canBiz and ("БИЛЕТ: " .. IronZones.FormatNum(z.entry_price) .. " pts")) or (z.hasPwd and "ПАРОЛЬ") or (z.flags.NoPvP and "SAFEZONE") or ""
                draw_SimpleText(rTag, "IZone_Bold", w - 12, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local actRow = CreateFlexRow(card, 36, 8)
            if z.flags.AllowTeleport or isMine or st.isDedushka or z.hasPwd or (z.paid_entry and canBiz) then
                actRow:AddItem(CreateNeonButton(actRow, "ВОЙТИ / ТЕЛЕПОРТ", C.cyan, ICO.fire, function()
                    SendAction({ act = "tp_zone", id = z.id }); if IsValid(CL.frame) then CL.frame:Close() end
                end, "IZone_Small"), 1)
            end
            if z.for_sale and z.owner_sid == "" then
                actRow:AddItem(CreateNeonButton(actRow, "КУПИТЬ (" .. IronZones.FormatNum(z.sale_price) .. " pts)", C.gold, ICO.coins, function()
                    SendAction({ act = "buy_zone", id = z.id })
                end, "IZone_Small"), 1.3)
            end

            if isMine then
                local vaultRow = CreateFlexRow(card, 36, 8)
                local vBox = vgui.Create("DPanel", vaultRow)
                vBox.Paint = function(_, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                    draw_SimpleText(string.format("КАССА: %s pts  |  Заработано: %s pts  |  Визитов: %d", IronZones.FormatNum(z.vault_pts), IronZones.FormatNum(z.total_earned), z.visits_count or 0), "IZone_Small", 10, h * 0.5, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                vaultRow:AddItem(vBox, 2)
                vaultRow:AddItem(CreateNeonButton(vaultRow, "ЗАБРАТЬ ВЫРУЧКУ", C.green, ICO.coins, function() SendAction({ act = "owner_withdraw", id = z.id }) end, "IZone_Small"), 0.9)

                local paidOn = z.paid_entry == true
                local bizRow = CreateFlexRow(card, 52, 8)
                local wPw, ePw = CreateNeonInput(bizRow, z.perms.CanPassword and "Пароль входа:" or "Пароль (откл.):", z.entry_password, false)
                local wPr, ePr = CreateNeonInput(bizRow, canBiz and "Цена билета (pts):" or "Платный вход (откл.):", z.entry_price, true)
                local wMn, eMn = CreateNeonInput(bizRow, "Билет (мин):", z.entry_mins, true)
                bizRow:AddItem(wPw, 1.1); bizRow:AddItem(wPr, 0.8); bizRow:AddItem(wMn, 0.6)

                local bizRow2 = CreateFlexRow(card, 34, 8)
                bizRow2:AddItem(CreateNeonToggle(bizRow2, canBiz and "Платный вход ВКЛ" or "Заработок не выдан Дедушкой", paidOn, function(v) paidOn = v end), 1.3)
                bizRow2:AddItem(CreateNeonButton(bizRow2, "СОХРАНИТЬ БИЗНЕС", C.gold, ICO.accept, function()
                    SendAction({ act = "owner_save_biz", id = z.id, biz = { password = ePw:GetValue(), paid_entry = paidOn, entry_price = tonumber(ePr:GetValue()) or 0, entry_mins = tonumber(eMn:GetValue()) or 30 } })
                end, "IZone_Small"), 1)

                local fRow = CreateFlexRow(card, 32, 8)
                local fIn = vgui.Create("DTextEntry", fRow)
                fIn:SetFont("IZone_Text"); fIn:SetPlaceholderText("STEAM_0:X:XXXXXX друга (или !доступ ник)"); fIn:SetTextColor(C.text); fIn:SetCursorColor(C.cyan)
                fIn.Paint = function(self, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan) end
                fRow:AddItem(fIn, 1.8)
                fRow:AddItem(CreateNeonButton(fRow, "+ ДРУГ", C.green, ICO.add, function() SendAction({ act = "friend_add", id = z.id, fsid = fIn:GetValue() }) end, "IZone_Small"), 0.7)
                fRow:AddItem(CreateNeonButton(fRow, "- УБРАТЬ", C.crimson, ICO.cancel, function() SendAction({ act = "friend_del", id = z.id, fsid = fIn:GetValue() }) end, "IZone_Small"), 0.7)
            end
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.8. Вкладка 2: МЕРОПРИЯТИЯ (ПУЛЬТ ДЛЯ АДМИНОВ И ДЕДУШКИ + ЛАЗЕРНАЯ НАРЕЗКА!)
    -- ------------------------------------------------------------------------
    local function BuildTabEvents(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local ev = st.activeEvent
        local statusCard = CreateNeonCard(scroll, ev and ("АКТИВНОЕ МЕРОПРИЯТИЕ: " .. ev.title) or "СЕЙЧАС НЕТ АКТИВНОГО ИВЕНТА", ev and C.gold or C.purple, ICO.trophy, ev and 146 or 104)
        statusCard:DockMargin(0, 0, 6, 10)

        if ev then
            local info = vgui.Create("DLabel", statusCard)
            info:Dock(TOP); info:SetTall(36); info:DockMargin(0, 0, 0, 8); info:SetFont("IZone_Bold"); info:SetTextColor(C.text)
            info:SetText(string.format("Зона: %s  |  Приз: %s pts  |  Лидер: %s  |  Осталось: %d сек", ev.zoneName, IronZones.FormatNum(ev.prize), ev.leaderName or "Никто", ev.timeLeft or 0))
            local row = CreateFlexRow(statusCard, 40, 10)
            row:AddItem(CreateNeonButton(row, "УЧАСТВОВАТЬ - ТЕЛЕПОРТ НА ИВЕНТ!", C.green, ICO.fire, function()
                SendAction({ act = "tp_zone", id = ev.zoneId }); if IsValid(CL.frame) then CL.frame:Close() end
            end), 1.5)
            if st.isAdmin then
                row:AddItem(CreateNeonButton(row, "ОСТАНОВИТЬ ИВЕНТ", C.crimson, ICO.cancel, function() SendAction({ act = "adm_stop_event" }) end), 0.9)
            end
        else
            local l = vgui.Create("DLabel", statusCard); l:Dock(FILL); l:SetFont("IZone_Text"); l:SetTextColor(C.textMuted)
            l:SetText("Следи за анонсами! Когда Администрация запустит Лазерную Нарезку или Царя Горы, здесь появится кнопка телепорта.")
        end

        -- Пульт запуска мероприятий доступен АДМИНАМ (ga, admin, operator) и ДЕДУШКЕ!
        if st.isAdmin then
            local launchCard = CreateNeonCard(scroll, "ПУЛЬТ МЕРОПРИЯТИЙ ДЛЯ АДМИНИСТРАЦИИ (ЛАЗЕРНАЯ НАРЕЗКА И ДР.)", C.crimson, ICO.fire, 250)
            launchCard:DockMargin(0, 0, 6, 10)
            local selZoneId = (st.zones and st.zones[1]) and st.zones[1].id or ""
            local selPresetId = "laser_slice"

            local r1 = CreateFlexRow(launchCard, 36, 8)
            local zBox = vgui.Create("DComboBox", r1)
            zBox:SetFont("IZone_Bold"); zBox:SetTextColor(C.text); zBox:SetSortItems(false)
            for i = 1, #(st.zones or {}) do zBox:AddChoice("Зона: " .. st.zones[i].name, st.zones[i].id, i == 1) end
            zBox.OnSelect = function(_, _, _, v) selZoneId = v or "" end
            zBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1) end

            local pBox = vgui.Create("DComboBox", r1)
            pBox:SetFont("IZone_Bold"); pBox:SetTextColor(C.text); pBox:SetSortItems(false)
            for i = 1, #IronZones.EventPresets do pBox:AddChoice(IronZones.EventPresets[i].name, IronZones.EventPresets[i].id, i == 1) end
            pBox.OnSelect = function(_, _, _, v) selPresetId = v or "laser_slice" end
            pBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.purple); surface.DrawOutlinedRect(0, 0, w, h, 1) end
            r1:AddItem(zBox, 1); r1:AddItem(pBox, 1)

            local r2 = CreateFlexRow(launchCard, 54, 8)
            local wPr, ePr = CreateNeonInput(r2, "Приз PointShop 1 (pts):", "1500", true)
            local wDr, eDr = CreateNeonInput(r2, "Длительность (сек):", "120", true)
            r2:AddItem(wPr, 1); r2:AddItem(wDr, 1)

            local startBtn = CreateNeonButton(launchCard, "ЗАПУСТИТЬ МЕРОПРИЯТИЕ НА ВЫБРАННОЙ ЗОНЕ!", C.gold, ICO.fire, function()
                if selZoneId ~= "" then SendAction({ act = "adm_start_event", zoneId = selZoneId, presetId = selPresetId, prize = tonumber(ePr:GetValue()) or 1500, dur = tonumber(eDr:GetValue()) or 120 }) end
            end)
            startBtn:Dock(TOP); startBtn:SetTall(42); startBtn:DockMargin(0, 4, 0, 0)
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.9. Вкладка 3 (ТОЛЬКО ДЕДУШКА): МОНИТОР ВСЕХ ЗОН
    -- ------------------------------------------------------------------------
    local function BuildTabMonitor(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local zones = st.zones or {}
        local totalInside, totalEarned, bizActive = 0, 0, 0
        for i = 1, #zones do
            totalInside = totalInside + (zones[i].insideCount or 0)
            totalEarned = totalEarned + (zones[i].total_earned or 0)
            if zones[i].perms and zones[i].perms.AllowMonetize then bizActive = bizActive + 1 end
        end

        local sumCard = CreateNeonCard(scroll, "ДИСПЕТЧЕРСКАЯ ДЕДУШКИ - СВОДКА ПО КАРТЕ " .. tostring(st.mapName), C.crimson, ICO.chart, 108)
        sumCard:DockMargin(0, 0, 6, 10)
        local sRow = CreateFlexRow(sumCard, 50, 8)
        local tiles = {
            { l = "ВСЕГО ЗОН",      v = tostring(#zones),                           c = C.cyan },
            { l = "ЛЮДЕЙ В ЗОНАХ",  v = tostring(totalInside) .. " чел.",           c = C.green },
            { l = "БИЗНЕС-ЗОН ВКЛ", v = tostring(bizActive),                        c = C.gold },
            { l = "ОБОРОТ ЗОН",     v = IronZones.FormatNum(totalEarned) .. " pts", c = C.purple },
        }
        for i = 1, #tiles do
            local tl = tiles[i]
            local box = vgui.Create("DPanel", sRow)
            box.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(tl.l, "IZone_Small", w * 0.5, 14, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(tl.v, "IZone_Bold", w * 0.5, 35, tl.c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            sRow:AddItem(box, 1)
        end

        for i = 1, #zones do
            local z = zones[i]
            local accent = ACCENTS[z.accent] or C.cyan
            local bizOn = z.perms and z.perms.AllowMonetize == true
            local card = CreateNeonCard(scroll, string.format("%s [%s | %s]  |  Внутри: %d чел.", z.name, string.upper(z.shape or "box"), z.vfx or "pulse", z.insideCount or 0), accent, ICO.shield, 152)
            card:DockMargin(0, 0, 6, 10)

            local det = vgui.Create("DPanel", card)
            det:Dock(TOP); det:SetTall(54); det:DockMargin(0, 0, 0, 8)
            det.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(string.format("Владелец: %s  |  Срок: %s  |  Группы: %s", z.owner_nick ~= "" and z.owner_nick or "Нет", z.exp_str, z.allowed_groups ~= "" and z.allowed_groups or z.access), "IZone_Small", 10, 11, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText(string.format("Пароль: %s  |  Билет: %s pts  |  Касса: %s pts  |  Оборот: %s pts", z.entry_password ~= "" and z.entry_password or "Нет", IronZones.FormatNum(z.entry_price), IronZones.FormatNum(z.vault_pts), IronZones.FormatNum(z.total_earned)), "IZone_Small", 10, 28, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Сейчас внутри: " .. (z.insideNames ~= "" and z.insideNames or "Никого"), "IZone_Small", 10, 44, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local aRow = CreateFlexRow(card, 34, 6)
            aRow:AddItem(CreateNeonButton(aRow, "ТЕЛЕПОРТ", C.cyan, ICO.fire, function() SendAction({ act = "tp_zone", id = z.id }); if IsValid(CL.frame) then CL.frame:Close() end end, "IZone_Small"), 0.8)
            aRow:AddItem(CreateNeonButton(aRow, bizOn and "ЗАБРАТЬ БИЗНЕС" or "ВЫДАТЬ БИЗНЕС", bizOn and C.crimson or C.green, ICO.coins, function() SendAction({ act = "ded_toggle_biz", id = z.id }) end, "IZone_Small"), 1.1)
            aRow:AddItem(CreateNeonButton(aRow, "СНЯТЬ ВЛАДЕЛЬЦА", C.gold, ICO.user, function() SendAction({ act = "ded_clear_owner", id = z.id }) end, "IZone_Small"), 1.0)
            aRow:AddItem(CreateNeonButton(aRow, "УДАЛИТЬ", C.crimson, ICO.cancel, function() SendAction({ act = "ded_delete_zone", id = z.id }) end, "IZone_Small"), 0.7)
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.10. Вкладка 4 (ТОЛЬКО ДЕДУШКА): УНИВЕРСАЛЬНЫЙ СОЗДАТЕЛЬ ЗОН
    -- ------------------------------------------------------------------------
    local function BuildTabCreator(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local geoCard = CreateNeonCard(scroll, "1. РАЗМЕТКА ГРАНИЦ ЗОНЫ (КАРТА: " .. tostring(st.mapName) .. ")", C.cyan, ICO.map, 138)
        geoCard:DockMargin(0, 0, 6, 10)
        local stBar = vgui.Create("DPanel", geoCard)
        stBar:Dock(TOP); stBar:SetTall(30); stBar:DockMargin(0, 0, 0, 8)
        stBar.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            draw_SimpleText(st.hasP1 and "Угол #1: ЗАДАН" or "Угол #1: НЕТ", "IZone_Bold", 12, h * 0.5, st.hasP1 and C.green or C.crimson, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(st.hasP2 and "Угол #2: ЗАДАН" or "Угол #2: НЕТ", "IZone_Bold", w * 0.45, h * 0.5, st.hasP2 and C.green or C.crimson, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw_SimpleText("Время сервера: " .. tostring(st.serverDate or ""), "IZone_Small", w - 12, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local gRow = CreateFlexRow(geoCard, 36, 6)
        gRow:AddItem(CreateNeonButton(gRow, "УГОЛ #1", C.cyan, ICO.map, function() SendAction({ act = "ded_set_p1" }) end, "IZone_Small"), 1)
        gRow:AddItem(CreateNeonButton(gRow, "УГОЛ #2", C.purple, ICO.map, function() SendAction({ act = "ded_set_p2" }) end, "IZone_Small"), 1)
        gRow:AddItem(CreateNeonButton(gRow, "БЫСТРАЯ R=400", C.green, ICO.add, function() SendAction({ act = "ded_quick_box", radius = 400 }) end, "IZone_Small"), 0.9)
        gRow:AddItem(CreateNeonButton(gRow, "БЫСТРАЯ R=800", C.gold, ICO.add, function() SendAction({ act = "ded_quick_box", radius = 800 }) end, "IZone_Small"), 0.9)
        gRow:AddItem(CreateNeonButton(gRow, CL.showAll3D and "3D: ВКЛ" or "3D: ВЫКЛ", C.crimson, ICO.eye, function() CL.showAll3D = not CL.showAll3D; SendAction({ act = "open", tab = 4 }) end, "IZone_Small"), 0.75)

        local editCard = CreateNeonCard(scroll, "2. ФОРМА, 3D-ЭФФЕКТ, ГРУППЫ ULX, ПРАВА БИЗНЕСА, ТАЙМЕР И 16 ФЛАГОВ", C.gold, ICO.cog, 1140)
        editCard:DockMargin(0, 0, 6, 10)

        local selId, selAccent, selAccess, selTimeMode, selShape, selVFX = "", "cyan", "all", "keep", "box", "neon_pulse"
        local forSale = false
        local flags = table.Copy(IronZones.DefaultFlags)
        local perms = table.Copy(IronZones.DefaultPerms)
        local flagToggles, permToggles = {}, {}

        local pickRow = CreateFlexRow(editCard, 36, 8)
        local zCombo = vgui.Create("DComboBox", pickRow)
        zCombo:SetFont("IZone_Bold"); zCombo:SetTextColor(C.text); zCombo:SetSortItems(false)
        zCombo:AddChoice("[+ СОЗДАТЬ НОВУЮ ЗОНУ]", "__new__", true)
        for i = 1, #(st.zones or {}) do zCombo:AddChoice("Редактировать: " .. st.zones[i].name .. " (" .. st.zones[i].exp_str .. ")", st.zones[i].id, false) end
        zCombo.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.gold); surface.DrawOutlinedRect(0, 0, w, h, 1) end

        local accCombo = vgui.Create("DComboBox", pickRow)
        accCombo:SetFont("IZone_Bold"); accCombo:SetTextColor(C.text); accCombo:SetSortItems(false)
        accCombo:AddChoice("Цвет: Голубой", "cyan", true); accCombo:AddChoice("Цвет: Зеленый", "green", false)
        accCombo:AddChoice("Цвет: Золотой", "gold", false); accCombo:AddChoice("Цвет: Фиолетовый", "purple", false); accCombo:AddChoice("Цвет: Красный", "crimson", false)
        accCombo.OnSelect = function(_, _, _, v) selAccent = v or "cyan" end
        accCombo.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        pickRow:AddItem(zCombo, 1.8); pickRow:AddItem(accCombo, 0.9)

        -- Форма (Куб/Цилиндр/Сфера) + 3D-эффект + Радиус
        local rGeo = CreateFlexRow(editCard, 54, 8)
        local shWrap = vgui.Create("DPanel", rGeo)
        shWrap.Paint = function() draw_SimpleText("Форма зоны:", "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local shBox = vgui.Create("DComboBox", shWrap)
        shBox:SetPos(0, 20); shBox:SetTall(32); shBox:SetFont("IZone_Bold"); shBox:SetTextColor(C.text); shBox:SetSortItems(false)
        for i = 1, #IronZones.Shapes do shBox:AddChoice(IronZones.Shapes[i].name, IronZones.Shapes[i].id, i == 1) end
        shBox.OnSelect = function(_, _, _, v) selShape = v or "box" end
        shBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        shWrap.PerformLayout = function(_, w) shBox:SetWide(w) end

        local vfWrap = vgui.Create("DPanel", rGeo)
        vfWrap.Paint = function() draw_SimpleText("Неоновый 3D-эффект (самореклама):", "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local vfBox = vgui.Create("DComboBox", vfWrap)
        vfBox:SetPos(0, 20); vfBox:SetTall(32); vfBox:SetFont("IZone_Bold"); vfBox:SetTextColor(C.text); vfBox:SetSortItems(false)
        for i = 1, #IronZones.VFXStyles do vfBox:AddChoice(IronZones.VFXStyles[i].name, IronZones.VFXStyles[i].id, i == 1) end
        vfBox.OnSelect = function(_, _, _, v) selVFX = v or "neon_pulse" end
        vfBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.purple); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        vfWrap.PerformLayout = function(_, w) vfBox:SetWide(w) end

        local wRad, eRad = CreateNeonInput(rGeo, "Радиус (для Сферы/Цилиндра):", "400", true)
        rGeo:AddItem(shWrap, 1); rGeo:AddItem(vfWrap, 1.3); rGeo:AddItem(wRad, 0.7)

        local rName = CreateFlexRow(editCard, 54, 8)
        local wZN, eZN = CreateNeonInput(rName, "Название зоны:", "Неоновый Колизей", false)
        local wZD, eZD = CreateNeonInput(rName, "Описание / Подпись:", "Элитная зона с неоновыми эффектами", false)
        rName:AddItem(wZN, 1); rName:AddItem(wZD, 1.4)

        local rAccess = CreateFlexRow(editCard, 54, 8)
        local acWrap = vgui.Create("DPanel", rAccess)
        acWrap.Paint = function() draw_SimpleText("Базовый доступ:", "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local accessBox = vgui.Create("DComboBox", acWrap)
        accessBox:SetPos(0, 20); accessBox:SetTall(32); accessBox:SetFont("IZone_Bold"); accessBox:SetTextColor(C.text); accessBox:SetSortItems(false)
        accessBox:AddChoice("Все игроки", "all", true)
        accessBox:AddChoice("VIP / Legendary / Pro / Админы", "vip", false)
        accessBox:AddChoice("Только Legendary+", "legendary", false)
        accessBox:AddChoice("Только Администрация", "admins", false)
        accessBox:AddChoice("Строго Владелец + Избранные", "owner_only", false)
        accessBox.OnSelect = function(_, _, _, v) selAccess = v or "all" end
        accessBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        acWrap.PerformLayout = function(_, w) accessBox:SetWide(w) end

        local wGrp, eGrp = CreateNeonInput(rAccess, "Или точные группы ULX (через запятую: vip,legendary):", "", false)
        rAccess:AddItem(acWrap, 1); rAccess:AddItem(wGrp, 1.4)

        local rSale = CreateFlexRow(editCard, 54, 8)
        local saleTog = CreateNeonToggle(rSale, "Выставить на продажу (PS)", false, function(v) forSale = v end)
        local wSP, eSP = CreateNeonInput(rSale, "Цена зоны (pts):", "25000", true)
        local wSD, eSD = CreateNeonInput(rSale, "Срок (дней, 0=навсегда):", "7", true)
        local wCM, eCM = CreateNeonInput(rSale, "Комиссия с билетов (%):", "10", true)
        rSale:AddItem(saleTog, 1.0); rSale:AddItem(wSP, 0.8); rSale:AddItem(wSD, 0.8); rSale:AddItem(wCM, 0.7)

        local rOwn = CreateFlexRow(editCard, 54, 8)
        local plyWrap = vgui.Create("DPanel", rOwn)
        plyWrap.Paint = function() draw_SimpleText("Выбрать владельца онлайн:", "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local plyBox = vgui.Create("DComboBox", plyWrap)
        plyBox:SetPos(0, 20); plyBox:SetTall(32); plyBox:SetFont("IZone_Bold"); plyBox:SetTextColor(C.text); plyBox:SetSortItems(false)
        plyBox:SetValue("Выбери игрока...")
        for i = 1, #(st.onlinePlys or {}) do plyBox:AddChoice(st.onlinePlys[i].nick .. " (" .. st.onlinePlys[i].sid .. ")", st.onlinePlys[i], false) end
        plyBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        plyWrap.PerformLayout = function(_, w) plyBox:SetWide(w) end
        local wOS, eOS = CreateNeonInput(rOwn, "SteamID владельца:", "", false)
        local wON, eON = CreateNeonInput(rOwn, "Ник владельца:", "", false)
        plyBox.OnSelect = function(_, _, _, op) if istable(op) then eOS:SetText(op.sid); eON:SetText(op.nick) end end
        rOwn:AddItem(plyWrap, 1); rOwn:AddItem(wOS, 1); rOwn:AddItem(wON, 0.9)

        local rTime = CreateFlexRow(editCard, 54, 8)
        local tmWrap = vgui.Create("DPanel", rTime)
        tmWrap.Paint = function() draw_SimpleText("Режим срока владения:", "IZone_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local tmBox = vgui.Create("DComboBox", tmWrap)
        tmBox:SetPos(0, 20); tmBox:SetTall(32); tmBox:SetFont("IZone_Bold"); tmBox:SetTextColor(C.text); tmBox:SetSortItems(false)
        tmBox:AddChoice("Оставить текущий срок", "keep", true)
        tmBox:AddChoice("Навсегда (без срока)", "forever", false)
        tmBox:AddChoice("На N часов (впиши число)", "hours", false)
        tmBox:AddChoice("На N дней (впиши число)", "days", false)
        tmBox:AddChoice("Точная дата (ДД.ММ.ГГГГ ЧЧ:ММ)", "date", false)
        tmBox.OnSelect = function(_, _, _, v) selTimeMode = v or "keep" end
        tmBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.gold); surface.DrawOutlinedRect(0, 0, w, h, 1) end
        tmWrap.PerformLayout = function(_, w) tmBox:SetWide(w) end
        local wTV, eTV = CreateNeonInput(rTime, "Часов / дней:", "24", true)
        local wDT, eDT = CreateNeonInput(rTime, "Точная дата (ДД.ММ.ГГГГ ЧЧ:ММ):", "", false)
        rTime:AddItem(tmWrap, 1.1); rTime:AddItem(wTV, 0.7); rTime:AddItem(wDT, 1.2)

        local pLbl = vgui.Create("DLabel", editCard)
        pLbl:Dock(TOP); pLbl:SetTall(20); pLbl:SetFont("IZone_Bold"); pLbl:SetTextColor(C.gold)
        pLbl:SetText("ПРАВА ВЛАДЕЛЬЦА ЗОНЫ (МОЖНО ВЫДАТЬ И ЗАБРАТЬ В ЛЮБОЙ МОМЕНТ):")
        local permDefs = {
            { { "БИЗНЕС: Разрешить зарабатывать на зоне", "AllowMonetize" }, { "Разрешить ставить платный вход", "CanPaidEntry" } },
            { { "Разрешить ставить/менять пароль", "CanPassword" },          { "Разрешить приглашать (!доступ)", "CanInvite" } },
        }
        for r = 1, #permDefs do
            local pr = CreateFlexRow(editCard, 30, 8)
            for cIdx = 1, 2 do
                local pd = permDefs[r][cIdx]
                local tog = CreateNeonToggle(pr, pd[1], perms[pd[2]], function(v) perms[pd[2]] = v end)
                permToggles[pd[2]] = tog; pr:AddItem(tog, 1)
            end
        end

        local fLbl = vgui.Create("DLabel", editCard)
        fLbl:Dock(TOP); fLbl:SetTall(20); fLbl:SetFont("IZone_Bold"); fLbl:SetTextColor(C.cyan)
        fLbl:SetText("ФЛАГИ И ВОЗМОЖНОСТИ ЗОНЫ (16 НАСТРОЕК):")
        local flagDefs = {
            { { "SafeZone (Запрет урона)", "NoPvP" },               { "PvP-Арена (Боевая зона)", "ForcePvP" } },
            { { "Изоляция урона (извне=0)", "IsolateDamage" },      { "Запрет стройки чужакам", "NoBuild" } },
            { { "Удалять чужие пропы (PermaProps SAFE)", "CleanForeignProps" }, { "Запрет Noclip внутри", "NoNoclip" } },
            { { "Запрет Тулгана чужакам", "NoTools" },              { "Авто-лечение HP и Брони", "AutoHeal" } },
            { { "Низкая гравитация (Паркур)", "LowGravity" },       { "Ускорение бега внутри", "SpeedBoost" } },
            { { "Изолированный локальный чат", "LocalChat" },       { "КОЛЛИЗИЯ / БАРЬЕР (не пускает)", "CollisionWall" } },
            { { "AntiPropLag (Буст FPS, Freeze)", "AntiPropLag" },  { "Неоновая HUD-плашка входа", "ShowHUD" } },
            { { "3D-эффекты и неоновая вывеска", "ShowBorder3D" },  { "Разрешить Телепорт из меню", "AllowTeleport" } },
        }
        for r = 1, #flagDefs do
            local fr = CreateFlexRow(editCard, 30, 8)
            for cIdx = 1, 2 do
                local fd = flagDefs[r][cIdx]
                local tog = CreateNeonToggle(fr, fd[1], flags[fd[2]], function(v) flags[fd[2]] = v end)
                flagToggles[fd[2]] = tog; fr:AddItem(tog, 1)
            end
        end

        zCombo.OnSelect = function(_, _, _, val)
            if val == "__new__" then
                selId = ""; eZN:SetText("Новая зона"); eZD:SetText(""); eOS:SetText(""); eON:SetText(""); eGrp:SetText("")
                forSale = false; saleTog._val = false
                flags = table.Copy(IronZones.DefaultFlags); perms = table.Copy(IronZones.DefaultPerms)
                for k, t in pairs(flagToggles) do t._val = flags[k] end
                for k, t in pairs(permToggles) do t._val = perms[k] end
                return
            end
            for i = 1, #(st.zones or {}) do
                local z = st.zones[i]
                if z.id == val then
                    selId = z.id; selAccent = z.accent or "cyan"; selAccess = z.access or "all"
                    selShape = z.shape or "box"; selVFX = z.vfx or "neon_pulse"
                    forSale = z.for_sale == true; saleTog._val = forSale
                    eZN:SetText(z.name or ""); eZD:SetText(z.desc or ""); eGrp:SetText(z.allowed_groups or "")
                    eRad:SetText(tostring(math_floor(z.radius or 400)))
                    eSP:SetText(tostring(z.sale_price or 0)); eSD:SetText(tostring(z.sale_days or 7))
                    eCM:SetText(tostring((z.perms and z.perms.CommissionPct) or 10))
                    eOS:SetText(z.owner_sid or ""); eON:SetText(z.owner_nick or "")
                    for k, t in pairs(flagToggles) do flags[k] = (z.flags and z.flags[k] == true); t._val = flags[k] end
                    for k, t in pairs(permToggles) do perms[k] = (z.perms and z.perms[k] == true); t._val = perms[k] end
                    break
                end
            end
        end

        local actRow = CreateFlexRow(editCard, 42, 8)
        actRow:AddItem(CreateNeonButton(actRow, "СОХРАНИТЬ ЗОНУ В SQLITE", C.green, ICO.accept, function()
            perms.CommissionPct = tonumber(eCM:GetValue()) or 10
            SendAction({
                act = "ded_save_zone",
                zone = {
                    id = selId, name = eZN:GetValue(), desc = eZD:GetValue(),
                    accent = selAccent, access = selAccess, allowed_groups = eGrp:GetValue(),
                    shape = selShape, radius = tonumber(eRad:GetValue()) or 400, vfx = selVFX,
                    for_sale = forSale, sale_price = tonumber(eSP:GetValue()) or 0, sale_days = tonumber(eSD:GetValue()) or 7,
                    owner_sid = eOS:GetValue(), owner_nick = eON:GetValue(),
                    time_mode = selTimeMode, time_val = tonumber(eTV:GetValue()) or 24, date_str = eDT:GetValue(),
                    flags = flags, perms = perms,
                },
            })
        end), 1.6)
        actRow:AddItem(CreateNeonButton(actRow, "ТП В ЗОНУ", C.cyan, ICO.fire, function() if selId ~= "" then SendAction({ act = "tp_zone", id = selId }) end end), 0.7)
        actRow:AddItem(CreateNeonButton(actRow, "УДАЛИТЬ ЗОНУ", C.crimson, ICO.cancel, function() if selId ~= "" then SendAction({ act = "ded_delete_zone", id = selId }) end end), 0.8)
    end

    -- ------------------------------------------------------------------------
    -- 3.11. Главное Неоновое Окно
    -- ------------------------------------------------------------------------
    local function OpenZonesMenu(st)
        if IsValid(CL.frame) then CL.frame:Remove() end
        CL.activeTab = st.openTab or 1

        local sw, sh = ScrW(), ScrH()
        local fw = math_Clamp(math_floor(sw * 0.80), 940, 1240)
        local fh = math_Clamp(math_floor(sh * 0.84), 620, 820)

        local frame = vgui.Create("DFrame")
        frame:SetSize(fw, fh); frame:Center(); frame:SetTitle(""); frame:SetDraggable(true)
        frame:ShowCloseButton(false); frame:MakePopup(); frame:DockPadding(14, 78, 14, 14)
        CL.frame = frame

        frame.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 66, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(C.cyan.r, C.cyan.g, C.cyan.b, 230); surface_DrawRect(0, 64, w, 2)
            surface_SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.map, 18, 16, 24)
            draw_SimpleText("АРХИТЕКТОР ЗОН И ИВЕНТОВ IRONCLAD", "IZone_Title", 52, 24, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Дедушка | Песочница  -  Меню F7 или !зоны  -  v" .. IronZones.Version, "IZone_Small", 52, 46, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeX = CreateNeonButton(frame, "X", C.crimson, nil, function() frame:Close() end, "IZone_Bold")
        closeX:SetSize(38, 36); closeX:SetPos(fw - 52, 15)
        local refBtn = CreateNeonButton(frame, "ОБНОВИТЬ", C.cyan, ICO.refresh, function() SendAction({ act = "open", tab = CL.activeTab }) end, "IZone_Small")
        refBtn:SetSize(116, 36); refBtn:SetPos(fw - 176, 15)

        local tabs = {
            { id = 1, name = "ЗОНЫ И БИЗНЕС", col = C.cyan,   ico = ICO.map },
            { id = 2, name = "МЕРОПРИЯТИЯ",   col = C.purple, ico = ICO.trophy },
        }
        -- Вкладки Монитора и Создателя видны СТРОГО Дедушке (у Админов только Мероприятия!)
        if st.isDedushka then
            tabs[#tabs + 1] = { id = 3, name = "МОНИТОР ВСЕХ ЗОН",  col = C.gold,    ico = ICO.chart }
            tabs[#tabs + 1] = { id = 4, name = "СОЗДАТЕЛЬ И ПРАВА", col = C.crimson, ico = ICO.cog }
        end

        local tabBar = CreateFlexRow(frame, 42, 8)
        local content = vgui.Create("DPanel", frame)
        content:Dock(FILL); content:DockMargin(0, 4, 0, 0); content.Paint = function() end

        local function SwitchTab(id)
            CL.activeTab = id; content:Clear()
            if id == 1 then BuildTabZones(content, st)
            elseif id == 2 then BuildTabEvents(content, st)
            elseif id == 3 and st.isDedushka then BuildTabMonitor(content, st)
            elseif id == 4 and st.isDedushka then BuildTabCreator(content, st) end
        end

        for i = 1, #tabs do
            local t = tabs[i]
            local tb = vgui.Create("DButton", tabBar)
            tb:SetText(""); tb:SetCursor("hand")
            tb.Paint = function(self, w, h)
                local active = (CL.activeTab == t.id)
                draw_RoundedBox(10, 0, 0, w, h, active and C.bgCardHover or (self:IsHovered() and C.bgCard or C.bgTabBar))
                if active then
                    draw_RoundedBoxEx(10, 0, h - 3, w, 3, t.col, false, false, true, true)
                    surface_SetDrawColor(t.col.r, t.col.g, t.col.b, 185); surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                surface.SetFont("IZone_Tab"); local tw = surface.GetTextSize(t.name)
                local sx = math_floor((w - (tw + 22)) * 0.5)
                DrawIcon(t.ico, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(t.name, "IZone_Tab", sx + 22, h * 0.5 - 1, active and C.white or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            tb.DoClick = function() surface_PlaySound("UI/buttonclick.wav"); SwitchTab(t.id) end
            tabBar:AddItem(tb, 1)
        end

        SwitchTab(CL.activeTab)
    end

    -- ------------------------------------------------------------------------
    -- 3.12. Сетевые приемники клиента
    -- ------------------------------------------------------------------------
    net.Receive("IronZones_Open", function() local st = ReadCompressed(); if istable(st) then OpenZonesMenu(st) end end)
    net.Receive("IronZones_GatePopup", function() local g = ReadCompressed(); if istable(g) then OpenGatePopup(g) end end)
    net.Receive("IronZones_HUD", function() local h = ReadCompressed(); if istable(h) then CL.zoneHUD = h end end)
    net.Receive("IronZones_EventHUD", function() local ev = ReadCompressed(); if istable(ev) then CL.eventHUD = ev end end)
    net.Receive("IronZones_LaserSync", function() local ls = ReadCompressed(); if istable(ls) then CL.laser = ls end end)

    net.Receive("IronZones_Sync3D", function()
        local raw = ReadCompressed()
        if not istable(raw) then return end
        local list = {}
        for i = 1, #raw do
            local z = raw[i]
            local mn = Vector(z.min[1], z.min[2], z.min[3])
            local mx = Vector(z.max[1], z.max[2], z.max[3])
            local center = (mn + mx) * 0.5
            local cCol, cFill, isColLess = GetAccentColors(z.accent)
            list[#list + 1] = {
                id = z.id, name = z.name, sub = z.sub or "", accent = z.accent,
                customCol = cCol, customFill = cFill, isColorless = isColLess,
                shape = z.shape or "box", radius = tonumber(z.radius) or 400, vfx = z.vfx or "neon_pulse",
                min = mn, max = mx, center = center, relMin = mn - center, relMax = mx - center,
                signPos = Vector(center.x, center.y, mx.z + 24),
                show3D = z.show3D == true,
            }
        end
        CL.zones3D = list
    end)

    net.Receive("IronZones_LocalChat", function()
        local m = ReadCompressed(); if not istable(m) then return end
        local lcCol = GetAccentColors(m.accent)
        chat.AddText(lcCol, "[" .. tostring(m.zone) .. "] ", C.gold, tostring(m.nick) .. ": ", C.white, tostring(m.msg))
    end)

    net.Receive("IronZones_Notify", function()
        local n = ReadCompressed(); if not istable(n) then return end
        chat.AddText(n.err and C.crimson or C.cyan, "[Ironclad Зоны] ", C.text, tostring(n.text or ""))
        surface_PlaySound(n.err and "buttons/button10.wav" or "buttons/button14.wav")
    end)

end

