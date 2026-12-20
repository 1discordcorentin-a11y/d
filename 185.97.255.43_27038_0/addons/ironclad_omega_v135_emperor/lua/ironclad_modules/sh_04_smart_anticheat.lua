-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_04_smart_anticheat.lua
--[[
================================================================================
  IRONCLAD SMART ANTICHEAT ELITE V6.0 - NEON EDITION
  Сервер: «Дедушка|Песочница» | Совместимость: Ironclad V100.0 + ULX + Sandbox
  Путь установки: garrysmod/lua/autorun/sh_smart_anticheat.lua
================================================================================
  Возможности V6.0:
  - 6 модулей детекта без ложных срабатываний:
    1) Anti-Spinbot / Anti-Aim / Защита от NaN-краш углов
    2) Snap-Aimbot (резкие флики на хитбокс с троттлингом)
    3) Wallhack / ESP & Tracking AimLock (Staggering 1/6 тика, DistToSqr, 0 GC)
    4) SilentAim / Серия попаданий + Аномальный процент хедшотов
    5) Auto-Bhop (роботизированные серии идеальных прыжков)
    6) Проверка целостности клиента (Mat_Wireframe, r_drawothermodels, sv_cheats)
  - 0 нагрузки на тикрейт: Staggering, DistToSqr, переиспользуемый буфер лучей,
    RAM-кэш SQLite (0 SQL-запросов при открытии меню)
  - Интерактивные неоновые тревоги для админов с кнопками: СЛЕДИТЬ / МЕНЮ / КИК
  - Неоновая панель управления (F7 или !античит / !ac): Монитор угроз, Логи,
    Статистика модулей и отдельная «Панель Дедушки» (настройки в SQLite, Вайтлист,
    выбор режима: Только тревога / Авто-Кик / Авто-Бан)
  - Полная интеграция с Ironclad V100.0 Puzzle Bus
================================================================================
]]

if SERVER then AddCSLuaFile() end

SmartAC = SmartAC or {}
SmartAC.Version = "7.0.0 IRONCLAD ZERO-BAN"

-- ============================================================================
-- 1. ОБЩИЕ НАСТРОЙКИ И УТИЛИТЫ (SHARED)
-- ============================================================================

SmartAC.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

SmartAC.AdminRanks = {
    ["superadmin"] = true,
    ["ga"]         = true,
    ["admin"]      = true,
    ["operator"]   = true,
}

SmartAC.DefaultConfig = {
    Enabled             = true,
    IgnoreAdmins        = true,
    LogToFile           = true,
    ShowAdminToasts     = true,

    -- Включение отдельных модулей
    ModSpinbot          = true,
    ModSnapAim          = true,
    ModWallhack         = true,
    ModAimLock          = true,
    ModSilentAim        = true,
    ModAutoBhop         = false,   -- Выключено: обычный BunnyHop разрешён и не даёт ложных срабатываний
    ModClientIntegrity  = true,

    -- Режим реакции: ТОЛЬКО "alert" | "kick" (V160 ZERO-BAN: античит НЕ МОЖЕТ банить игроков!)
    ActionMode          = "alert", -- Только тревога админам и лог (безопасно по умолчанию)
    ViolationsForAction = 5,       -- Порог детектов (только если вручную включён режим "kick")

    -- Пороги детекта (выверены под Sandbox, 0 ложных срабатываний)
    MaxConsecutiveHits  = 18,
    MinTargetSpeed      = 150,
    MinDistance         = 500,
    MaxSnapAngle        = 58,
    AimLockTime         = 4.8,
    WHTrackTime         = 4.5,
    HeadshotMinHits     = 14,      -- минимум хитов по бегущим для проверки HS%
    HeadshotMaxRatio    = 0.88,    -- 88%+ хедшотов подряд
    BhopMaxChain        = 28,      -- только для робот-скриптов если Дедушка включит вручную
    MaxSuspicion        = 10,
    DecayDelay          = 5,
    LogDir              = "anticheat_data",
}

SmartAC.Config = SmartAC.Config or table.Copy(SmartAC.DefaultConfig)

SmartAC.IgnoredWeapons = {
    ["weapon_physgun"]    = true,
    ["gmod_tool"]         = true,
    ["gmod_camera"]       = true,
    ["weapon_physcannon"] = true,
    ["stunstick"]         = true,
    ["arrest_stick"]      = true,
    ["unarrest_stick"]    = true,
    ["keys"]              = true,
    ["pocket"]            = true,
    ["weapon_fists"]      = true,
    ["weapon_medkit"]     = true,
}

function SmartAC.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SmartAC.OwnerSteamIDs[ply:SteamID()] then return true end
    if ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function SmartAC.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SmartAC.IsDedushka(ply) then return true end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return SmartAC.AdminRanks[grp] == true
end

function SmartAC.SafeNum(val, minV, maxV, fallback)
    local n = tonumber(val)
    if not n or n ~= n or n == math.huge or n == -math.huge then
        return fallback or 0
    end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

local RU_UP_TO_LO = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

function SmartAC.LowerRU(str)
    if not isstring(str) then return "" end
    local s = string.lower(str)
    for up, lo in pairs(RU_UP_TO_LO) do
        s = string.gsub(s, up, lo)
    end
    return s
end

-- ============================================================================
-- 2. СЕРВЕРНОЕ ЯДРО АНТИЧИТА (SERVER - ZERO-LAG, ZERO-ALLOC, SQLITE CACHE)
-- ============================================================================
if SERVER then

    local IsValid              = IsValid
    local CurTime              = CurTime
    local os_time              = os.time
    local os_date              = os.date
    local math_abs             = math.abs
    local math_max             = math.max
    local math_min             = math.min
    local math_floor           = math.floor
    local math_AngleDifference = math.AngleDifference
    local util_TraceLine       = util.TraceLine
    local util_Compress        = util.Compress
    local util_Decompress      = util.Decompress
    local util_TableToJSON     = util.TableToJSON
    local util_JSONToTable     = util.JSONToTable
    local engine_TickCount     = engine.TickCount
    local engine_TickInterval  = engine.TickInterval
    local player_GetHumans     = player.GetHumans
    local player_GetBySteamID  = player.GetBySteamID
    local sql_Query            = sql.Query
    local sql_SQLStr           = sql.SQLStr
    local net_Start            = net.Start
    local net_WriteUInt        = net.WriteUInt
    local net_WriteData        = net.WriteData
    local net_ReadUInt         = net.ReadUInt
    local net_ReadData         = net.ReadData
    local net_Send             = net.Send

    local NET_CHANNELS = {
        "SmartAC_Action",
        "SmartAC_State",
        "SmartAC_Alert",
        "SmartAC_IntegrityPing",
        "SmartAC_IntegrityPong",
    }

    for i = 1, #NET_CHANNELS do
        util.AddNetworkString(NET_CHANNELS[i])
    end

    if not file.Exists(SmartAC.DefaultConfig.LogDir, "DATA") then
        file.CreateDir(SmartAC.DefaultConfig.LogDir)
    end

    -- Состояние и RAM-кэш
    SmartAC.PlayerData  = SmartAC.PlayerData or {}
    SmartAC.Whitelist   = SmartAC.Whitelist or {}
    SmartAC.RateLimits  = SmartAC.RateLimits or {}
    SmartAC.Cache       = SmartAC.Cache or {
        logs       = {},
        stats      = { totalLogs = 0, uniqueCheaters = 0, totalActions = 0 },
        dirty      = true,
    }

    -- Переиспользуемые структуры для util.TraceLine (0 аллокаций в горячих хуках!)
    local TRACE_RES = {}
    local TRACE_OPT = {
        start  = nil,
        endpos = nil,
        filter = nil,
        mask   = MASK_SHOT,
        output = TRACE_RES,
    }
    local TRACE_FILTER_2 = { nil, nil }

    -- ------------------------------------------------------------------------
    -- 2.1. Интеграция с Ironclad V100.0 Puzzle Bus
    -- ------------------------------------------------------------------------
    local function RegisterWithIronclad()
        if not _G.Ironclad then return end
        if isfunction(_G.Ironclad.RegisterModule) then
            pcall(_G.Ironclad.RegisterModule, {
                id       = "smart_anticheat_v6",
                name     = "Умный Античит Elite V6.0",
                version  = SmartAC.Version,
                author   = "Дедушка|Песочница",
                commands = { "!античит", "!ac", "F7" },
            })
        end
        if isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #NET_CHANNELS do
                pcall(_G.Ironclad.RegisterNetChannel, NET_CHANNELS[i], "smart_anticheat_v6")
            end
        end
    end

    hook.Add("Ironclad_CoreReady", "SmartAC_IroncladRegister", RegisterWithIronclad)
    timer.Simple(1, RegisterWithIronclad)

    -- ------------------------------------------------------------------------
    -- 2.2. Сетевой транспорт и защита от флуда
    -- ------------------------------------------------------------------------
    local function SendCompressed(channel, tbl, target)
        local json = util_TableToJSON(tbl or {})
        if not json then return end
        local comp = util_Compress(json)
        if not comp or #comp > 60000 then return end
        net_Start(channel)
        net_WriteUInt(#comp, 16)
        net_WriteData(comp, #comp)
        net_Send(target)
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

    local function CheckRateLimit(ply, cd)
        if not IsValid(ply) then return false end
        local sid = ply:SteamID()
        local now = CurTime()
        if now - (SmartAC.RateLimits[sid] or 0) < (cd or 0.25) then return false end
        SmartAC.RateLimits[sid] = now
        return true
    end

    -- ------------------------------------------------------------------------
    -- 2.3. База данных SQLite (Конфиг, Вайтлист, Логи) + RAM-кэш
    -- ------------------------------------------------------------------------
    local function InitDatabase()
        sql_Query([[
            CREATE TABLE IF NOT EXISTS smartac_config (
                cfg_key TEXT PRIMARY KEY,
                cfg_val TEXT NOT NULL
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS smartac_whitelist (
                steamid TEXT PRIMARY KEY,
                note TEXT NOT NULL DEFAULT '',
                added_at INTEGER NOT NULL DEFAULT 0
            )
        ]])

        sql_Query([[
            CREATE TABLE IF NOT EXISTS smartac_logs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                steamid TEXT NOT NULL,
                nick TEXT NOT NULL,
                module TEXT NOT NULL,
                reason TEXT NOT NULL,
                ping INTEGER NOT NULL DEFAULT 0,
                action_taken TEXT NOT NULL DEFAULT 'alert',
                ts INTEGER NOT NULL DEFAULT 0
            )
        ]])
    end

    local function LoadConfigFromDB()
        SmartAC.Config = table.Copy(SmartAC.DefaultConfig)
        local rows = sql_Query("SELECT cfg_key, cfg_val FROM smartac_config")
        if istable(rows) then
            for i = 1, #rows do
                local k = rows[i].cfg_key
                local v = rows[i].cfg_val
                local def = SmartAC.DefaultConfig[k]
                if def ~= nil then
                    if isbool(def) then
                        SmartAC.Config[k] = (v == "1" or v == "true")
                    elseif isnumber(def) then
                        SmartAC.Config[k] = SmartAC.SafeNum(v, nil, nil, def)
                    else
                        SmartAC.Config[k] = tostring(v)
                    end
                end
            end
        end

        -- V160 ZERO-BAN: жёсткая гарантия — режим "ban" физически удалён и всегда сбрасывается в "alert"
        if SmartAC.Config.ActionMode ~= "alert" and SmartAC.Config.ActionMode ~= "kick" then
            SmartAC.Config.ActionMode = "alert"
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES ('ActionMode', 'alert')")
        end
        local mig160 = sql_Query("SELECT cfg_val FROM smartac_config WHERE cfg_key = '_mig_v160_zero_ban_forever'")
        if not istable(mig160) or not mig160[1] then
            SmartAC.Config.ActionMode = "alert"
            SmartAC.Config.ModAutoBhop = false
            SmartAC.Config.ViolationsForAction = 5
            sql_Query("DELETE FROM smartac_config WHERE cfg_key IN ('BanMinutes', 'BanOnHeuristics')")
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES ('ActionMode', 'alert')")
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES ('ModAutoBhop', '0')")
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES ('ViolationsForAction', '5')")
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES ('_mig_v160_zero_ban_forever', '1')")
        end
    end

    local function SaveConfigToDB()
        for k, def in pairs(SmartAC.DefaultConfig) do
            local val = SmartAC.Config[k]
            if val == nil then val = def end
            local strVal = isbool(val) and (val and "1" or "0") or tostring(val)
            sql_Query("REPLACE INTO smartac_config (cfg_key, cfg_val) VALUES (" .. sql_SQLStr(k) .. ", " .. sql_SQLStr(strVal) .. ")")
        end
    end

    local function LoadWhitelistFromDB()
        SmartAC.Whitelist = {}
        local rows = sql_Query("SELECT steamid, note FROM smartac_whitelist")
        if istable(rows) then
            for i = 1, #rows do
                SmartAC.Whitelist[rows[i].steamid] = rows[i].note or ""
            end
        end
    end

    local function RebuildLogCache()
        local logs = {}
        local rows = sql_Query("SELECT * FROM smartac_logs ORDER BY id DESC LIMIT 60")
        if istable(rows) then
            for i = 1, #rows do
                local r = rows[i]
                logs[#logs + 1] = {
                    id     = tonumber(r.id) or 0,
                    sid    = r.steamid,
                    nick   = r.nick,
                    mod    = r.module,
                    reason = r.reason,
                    ping   = tonumber(r.ping) or 0,
                    act    = r.action_taken,
                    ts     = tonumber(r.ts) or 0,
                }
            end
        end
        SmartAC.Cache.logs = logs

        local agg = sql_Query([[
            SELECT
                COUNT(*) AS total_logs,
                COUNT(DISTINCT steamid) AS uniq_players,
                SUM(CASE WHEN action_taken != 'alert' THEN 1 ELSE 0 END) AS total_actions
            FROM smartac_logs
        ]])
        local a = (istable(agg) and agg[1]) or {}
        SmartAC.Cache.stats = {
            totalLogs      = tonumber(a.total_logs) or 0,
            uniqueCheaters = tonumber(a.uniq_players) or 0,
            totalActions   = tonumber(a.total_actions) or 0,
        }
        SmartAC.Cache.dirty = false
    end

    InitDatabase()
    LoadConfigFromDB()
    LoadWhitelistFromDB()
    RebuildLogCache()

    -- ------------------------------------------------------------------------
    -- 2.4. Вспомогательные функции проверок и данных игрока
    -- ------------------------------------------------------------------------
    local function IsExempt(ply)
        if not IsValid(ply) or not ply:IsPlayer() or ply:IsBot() then return true end
        local sid = ply:SteamID()
        if SmartAC.OwnerSteamIDs[sid] or SmartAC.Whitelist[sid] ~= nil then return true end
        if SmartAC.Config.IgnoreAdmins and SmartAC.IsAdmin(ply) then return true end
        return false
    end

    local function IsValidCombatState(ply)
        if not IsValid(ply) or not ply:Alive() or ply:IsBot() then return false end
        local mType = ply:GetMoveType()
        if ply:InVehicle() or mType == MOVETYPE_NOCLIP or mType == MOVETYPE_OBSERVER or mType == MOVETYPE_NONE then
            return false
        end
        if ply:IsFlagSet(FL_FROZEN) or ply:IsFlagSet(FL_ATCONTROLS) then return false end
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or SmartAC.IgnoredWeapons[wep:GetClass()] then return false end
        return true
    end

    local function IsValidAngle(ang)
        return ang.p == ang.p and ang.y == ang.y and ang.r == ang.r
            and ang.p ~= math.huge and ang.p ~= -math.huge
            and ang.y ~= math.huge and ang.y ~= -math.huge
    end

    local function GetPlayerData(ply)
        local dat = SmartAC.PlayerData[ply]
        if not dat then
            dat = {
                consecutiveHits = 0,
                movingHits      = 0,
                movingHeadshots = 0,
                suspicion       = 0,
                violations      = 0,
                lastAngles      = ply:EyeAngles(),
                whTrackTime     = 0,
                aimLockTime     = 0,
                nextSnapCheck   = 0,
                lastDecay       = CurTime(),
                lastAlertTime   = 0,
                bhopChain       = 0,
                lastGroundTime  = 0,
                integrityNonce  = nil,
                integritySentAt = 0,
                integrityMissed = 0,
                lastSpawnTime   = CurTime(),
                lastAimMoveTime = 0,
                whTarget        = nil,
                lastReason      = "Чист",
            }
            SmartAC.PlayerData[ply] = dat
        end
        return dat
    end

    hook.Add("PlayerSpawn", "SmartAC_SpawnGrace", function(ply)
        if not IsValid(ply) or ply:IsBot() then return end
        local dat = GetPlayerData(ply)
        dat.lastSpawnTime = CurTime()
        dat.whTrackTime = 0
        dat.aimLockTime = 0
        dat.whTarget = nil
        dat.bhopChain = 0
        dat.lastAngles = ply:EyeAngles()
    end)

    hook.Add("PlayerDisconnected", "SmartAC_Cleanup", function(ply)
        SmartAC.PlayerData[ply] = nil
        if IsValid(ply) then
            SmartAC.RateLimits[ply:SteamID()] = nil
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.5. Логирование, уведомления админам и автоматическая реакция
    -- ------------------------------------------------------------------------
    -- V160 ZERO-BAN: SmartAC может ТОЛЬКО слать тревоги админам или кикать (если включён режим "kick"). Банов НЕТ вообще!
    local function ExecutePunishment(ply, reason, mode)
        if not IsValid(ply) then return "alert" end
        if SmartAC.IsDedushka(ply) then return "alert" end
        if mode == "kick" then
            ply:Kick("[Ironclad AntiCheat] Обнаружено нарушение: " .. tostring(reason or "Подозрительная активность"))
            return "kick"
        end
        return "alert"
    end

    local function TriggerDetection(ply, moduleName, reason, severity, highConfidence)
        if not IsValid(ply) or IsExempt(ply) then return end
        local dat = GetPlayerData(ply)
        local now = CurTime()

        -- Анти-спам по одному игроку (не чаще 1 тревоги в 4 сек)
        if (now - dat.lastAlertTime < 4) then return end
        dat.lastAlertTime = now
        dat.violations = dat.violations + 1
        dat.lastReason = moduleName .. ": " .. reason

        local sid = ply:SteamID()
        local nick = ply:Nick()
        local ping = ply:Ping()
        local actionTaken = "alert"

        -- V160 ZERO-BAN: никаких банов! Только тревога админам (или кик, если Дедушка вручную включил режим "kick")
        local mode = SmartAC.Config.ActionMode or "alert"
        local needV = math_floor(SmartAC.SafeNum(SmartAC.Config.ViolationsForAction, 1, 20, 5))
        if mode == "kick" and (highConfidence or dat.violations >= needV) then
            actionTaken = ExecutePunishment(ply, moduleName .. " (" .. reason .. ")", "kick")
        end

        -- Запись в SQLite
        sql_Query(string.format([[
            INSERT INTO smartac_logs (steamid, nick, module, reason, ping, action_taken, ts)
            VALUES (%s, %s, %s, %s, %d, %s, %d)
        ]],
            sql_SQLStr(sid), sql_SQLStr(nick), sql_SQLStr(moduleName),
            sql_SQLStr(reason), ping, sql_SQLStr(actionTaken), os_time()
        ))
        sql_Query("DELETE FROM smartac_logs WHERE id NOT IN (SELECT id FROM smartac_logs ORDER BY id DESC LIMIT 300)")
        SmartAC.Cache.dirty = true

        -- Запись в текстовый файл (как в старой версии, если включено)
        if SmartAC.Config.LogToFile then
            local safeID = string.Replace(sid or "UNKNOWN", ":", "_")
            local ipAddr = string.match(ply:IPAddress() or "Localhost", "^([^:]+)") or "Localhost"
            local line = string.format(
                "[%s] Ник: %s | SteamID: %s | IP: %s | Пинг: %d | Модуль: %s | Причина: %s | Действие: %s\n",
                os_date("%d.%m.%Y - %H:%M:%S"), nick, sid, ipAddr, ping, moduleName, reason, actionTaken
            )
            file.Append(SmartAC.Config.LogDir .. "/" .. safeID .. ".txt", line)
        end

        ServerLog(string.format("[SmartAC] %s (%s) | %s: %s [v=%d, act=%s]\n", nick, sid, moduleName, reason, dat.violations, actionTaken))

        -- Отправка интерактивной тревоги всем онлайн-админам
        local admins = {}
        local humans = player_GetHumans()
        for i = 1, #humans do
            local adm = humans[i]
            if IsValid(adm) and SmartAC.IsAdmin(adm) then
                admins[#admins + 1] = adm
            end
        end

        if #admins > 0 then
            SendCompressed("SmartAC_Alert", {
                nick       = nick,
                sid        = sid,
                module     = moduleName,
                reason     = reason,
                ping       = ping,
                violations = dat.violations,
                action     = actionTaken,
                severity   = severity or "high",
                showToast  = SmartAC.Config.ShowAdminToasts == true,
            }, admins)
        end
    end

    -- ------------------------------------------------------------------------
    -- 2.6. МОДУЛЬ 1, 2 И 5: SPINBOT, NaN-SHIELD, SNAP-AIMBOT, AUTO-BHOP
    -- ------------------------------------------------------------------------
    hook.Add("StartCommand", "SmartAC_CommandScanner", function(ply, cmd)
        if not SmartAC.Config.Enabled then return end
        if not IsValid(ply) or IsExempt(ply) then return end

        local ang = cmd:GetViewAngles()

        -- Жесткая защита от NaN / Inf углов (краш-эксплоит -> МГНОВЕННЫЙ БАН)
        if not IsValidAngle(ang) then
            cmd:SetViewAngles(Angle(0, 0, 0))
            TriggerDetection(ply, "NaN-Exploit", "Попытка передачи NaN/Inf углов камеры", "critical", true)
            return
        end

        local dat = GetPlayerData(ply)
        local ct = CurTime()

        -- Фиксируем реальное движение мыши игрока (для защиты WH-детектора от стоящих/AFK)
        local dP = math_abs(math_AngleDifference(ang.p, dat.lastAngles.p))
        local dY = math_abs(math_AngleDifference(ang.y, dat.lastAngles.y))
        if (dP + dY) > 0.12 then
            dat.lastAimMoveTime = ct
        end

        -- Естественное затухание подозрений
        if dat.suspicion > 0 and (ct - dat.lastDecay >= SmartAC.Config.DecayDelay) then
            dat.suspicion = math_max(0, dat.suspicion - 1)
            dat.lastDecay = ct
        end

        -- Модуль 5: Auto-Bhop (выключен по умолчанию; если включён вручную — ловит только 28+ идеальных 0-tick прыжков на скорости > 320 u/s)
        if SmartAC.Config.ModAutoBhop and ply:Alive() and ply:GetMoveType() == MOVETYPE_WALK and not ply:InVehicle() then
            if ply:OnGround() then
                if dat.lastGroundTime == 0 then dat.lastGroundTime = ct end
                if cmd:KeyDown(IN_JUMP) and ply:GetVelocity():Length2DSqr() > 102400 then
                    local groundDur = ct - dat.lastGroundTime
                    if groundDur <= (engine_TickInterval() * 1.6) then
                        dat.bhopChain = dat.bhopChain + 1
                        if dat.bhopChain >= math_max(24, SmartAC.Config.BhopMaxChain or 28) then
                            TriggerDetection(ply, "Auto-Bhop", "Роботизированная серия из " .. dat.bhopChain .. " 0-tick прыжков", "medium")
                            dat.bhopChain = 0
                        end
                    else
                        dat.bhopChain = 0
                    end
                elseif (ct - dat.lastGroundTime) > 0.25 then
                    dat.bhopChain = 0
                end
            else
                dat.lastGroundTime = 0
            end
        end

        if not IsValidCombatState(ply) then
            dat.lastAngles = ang
            return
        end

        -- Модуль 1: Spinbot / Anti-Aim (только экстремально невозможные углы камеры, исключая viewpunch/отдачу)
        if SmartAC.Config.ModSpinbot then
            if ang.p > 95 or ang.p < -95 or ang.r > 80 or ang.r < -80 then
                cmd:SetViewAngles(Angle(math.Clamp(ang.p, -89, 89), ang.y, 0))
                dat.suspicion = dat.suspicion + 2.0
                dat.lastDecay = ct
                if dat.suspicion >= math_max(12, SmartAC.Config.MaxSuspicion or 10) then
                    dat.suspicion = 0
                    TriggerDetection(ply, "Spinbot / Anti-Aim", string.format("Аномальные углы (P:%.1f R:%.1f)", ang.p, ang.r), "critical", true)
                end
            end
        end

        -- Модуль 2: Snap Aimbot (резкий флик при выстреле)
        if SmartAC.Config.ModSnapAim and cmd:KeyDown(IN_ATTACK) then
            local pDiff = math_abs(math_AngleDifference(ang.p, dat.lastAngles.p))
            local yDiff = math_abs(math_AngleDifference(ang.y, dat.lastAngles.y))
            local maxSnap = SmartAC.Config.MaxSnapAngle

            if pDiff > maxSnap or yDiff > maxSnap then
                if ct > dat.nextSnapCheck then
                    dat.nextSnapCheck = ct + 0.15
                    local eye = ply:EyePos()
                    TRACE_OPT.start  = eye
                    TRACE_OPT.endpos = eye + ang:Forward() * 5000
                    TRACE_OPT.filter = ply
                    TRACE_OPT.mask   = MASK_SHOT
                    util_TraceLine(TRACE_OPT)

                    local hitEnt = TRACE_RES.Entity
                    if IsValid(hitEnt) and hitEnt:IsPlayer() and hitEnt:Alive() then
                        dat.suspicion = dat.suspicion + 3.5
                        dat.lastDecay = ct
                        if dat.suspicion >= SmartAC.Config.MaxSuspicion then
                            dat.suspicion = 0
                            TriggerDetection(ply, "Snap Aimbot", string.format("Мгновенный рывок %.0f град. на игрока", math_max(pDiff, yDiff)), "high")
                        end
                    end
                end
            end
        end

        dat.lastAngles = ang
    end)

    -- ------------------------------------------------------------------------
    -- 2.7. МОДУЛЬ 3: WALLHACK (ESP) И AIMLOCK (Staggering 1/6 тика, DistToSqr)
    -- ------------------------------------------------------------------------
    hook.Add("PlayerTick", "SmartAC_TickScanner", function(ply)
        if not SmartAC.Config.Enabled then return end
        if not SmartAC.Config.ModWallhack and not SmartAC.Config.ModAimLock then return end
        if not IsValid(ply) or IsExempt(ply) then return end

        -- Распределение нагрузки: 1 раз в 6 тиков со смещением по EntIndex
        if (engine_TickCount() + ply:EntIndex()) % 6 ~= 0 then return end
        if not IsValidCombatState(ply) then return end

        local dat = GetPlayerData(ply)
        local now = CurTime()

        -- Иммунитет на спавне (6 сек после спавна / 20 сек после входа) и при бездействии камеры (AFK/стоит на спавне)
        if ply:TimeConnected() < 20 or (now - (dat.lastSpawnTime or 0)) < 6 then
            dat.whTrackTime = 0
            dat.aimLockTime = 0
            dat.whTarget = nil
            return
        end

        -- Игрок ДОЛЖЕН активно водить прицелом (если стоит на спавне и кто-то прошёл мимо прицела — 0 срабатываний!)
        local isActivelyAiming = (now - (dat.lastAimMoveTime or 0)) <= 0.35
        if not isActivelyAiming then
            dat.whTrackTime = math_max(0, dat.whTrackTime - 0.5)
            dat.aimLockTime = math_max(0, dat.aimLockTime - 0.5)
            return
        end

        local eyePos = ply:EyePos()
        local eyeVec = ply:GetAimVector()
        local tickDelta = 6 * engine_TickInterval()

        local isTrackingWH = false
        local whTrackedTarget = nil
        local isAimLocking = false
        local humans = player_GetHumans()

        for i = 1, #humans do
            local target = humans[i]
            if target ~= ply and IsValid(target) and target:Alive() and target:GetMoveType() == MOVETYPE_WALK then
                local tVel = target:GetVelocity()
                if tVel:Length2DSqr() > 14400 then -- > 120 u/s (цель реально бежит)
                    local posHead = target:EyePos()
                    local distSqr = eyePos:DistToSqr(posHead)
                    if distSqr > 122500 and distSqr < 12250000 then -- 350..3500 юнитов
                        local posChest = target:WorldSpaceCenter()
                        local dirHead  = (posHead - eyePos):GetNormalized()
                        local dirChest = (posChest - eyePos):GetNormalized()
                        local dotHead  = eyeVec:Dot(dirHead)
                        local dotChest = eyeVec:Dot(dirChest)
                        local bestDot  = math_max(dotHead, dotChest)

                        if bestDot > 0.9965 then
                            local checkPos = (dotHead > dotChest) and posHead or posChest
                            local dirToTarget = (dotHead > dotChest) and dirHead or dirChest
                            local moveDir = tVel:GetNormalized()
                            local isStrafing = math_abs(dirToTarget:Dot(moveDir)) < 0.80

                            -- СТРОГАЯ проверка глухой стены карты (MASK_SOLID_BRUSHONLY + HitWorld + отсутствие прямой видимости!)
                            TRACE_FILTER_2[1] = ply
                            TRACE_FILTER_2[2] = target
                            TRACE_OPT.start   = eyePos
                            TRACE_OPT.endpos  = checkPos
                            TRACE_OPT.filter  = TRACE_FILTER_2
                            TRACE_OPT.mask    = MASK_SOLID_BRUSHONLY
                            util_TraceLine(TRACE_OPT)

                            if TRACE_RES.Hit and TRACE_RES.HitWorld and TRACE_RES.Fraction < 0.92 and isStrafing then
                                -- Дополнительно убеждаемся, что цели вообще не видно (ни головы, ни груди)
                                if not ply:IsLineOfSightClear(posHead) and not ply:IsLineOfSightClear(posChest) then
                                    isTrackingWH = true
                                    whTrackedTarget = target
                                end
                            elseif not TRACE_RES.Hit and bestDot > 0.9988 and isStrafing then
                                isAimLocking = true
                            end
                            break
                        end
                    end
                end
            end
        end

        if SmartAC.Config.ModWallhack then
            if isTrackingWH and IsValid(whTrackedTarget) then
                if dat.whTarget ~= whTrackedTarget then
                    dat.whTarget = whTrackedTarget
                    dat.whTrackTime = tickDelta
                else
                    dat.whTrackTime = dat.whTrackTime + tickDelta
                end
                if dat.whTrackTime >= SmartAC.Config.WHTrackTime then
                    dat.whTrackTime = 0
                    dat.whTarget = nil
                    TriggerDetection(ply, "Wallhack / ESP", "Активное ведение прицела по бегущей цели сквозь глухую стену", "high")
                end
            else
                dat.whTrackTime = math_max(0, dat.whTrackTime - (tickDelta * 2.5))
                if dat.whTrackTime <= 0 then dat.whTarget = nil end
            end
        end

        if SmartAC.Config.ModAimLock then
            if isAimLocking then
                dat.aimLockTime = dat.aimLockTime + tickDelta
                if dat.aimLockTime >= SmartAC.Config.AimLockTime then
                    dat.aimLockTime = 0
                    TriggerDetection(ply, "AimLock", "Роботизированное прилипание прицела к стрейфующей цели", "high")
                end
            else
                dat.aimLockTime = math_max(0, dat.aimLockTime - (tickDelta * 2))
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.8. МОДУЛЬ 4: SILENTAIM (СЕРИЯ ПОПАДАНИЙ + АНОМАЛЬНЫЙ HEADSHOT %)
    -- ------------------------------------------------------------------------
    hook.Add("EntityFireBullets", "SmartAC_MissScanner", function(ent, data)
        if not SmartAC.Config.Enabled or not SmartAC.Config.ModSilentAim then return end
        if not data or data.Num ~= 1 then return end -- Пропускаем дробь сразу (0 лишних лучей!)
        if not IsValid(ent) or not ent:IsPlayer() or IsExempt(ent) then return end
        if not IsValidCombatState(ent) then return end

        local dat = GetPlayerData(ent)
        if dat.consecutiveHits <= 0 then return end -- Не трассируем, если серия и так 0!

        TRACE_OPT.start  = data.Src
        TRACE_OPT.endpos = data.Src + (data.Dir * math_min(data.Distance or 8000, 8000))
        TRACE_OPT.filter = ent
        TRACE_OPT.mask   = MASK_SHOT
        util_TraceLine(TRACE_OPT)

        local hit = TRACE_RES.Entity
        if not IsValid(hit) or not (hit:IsPlayer() or hit:IsVehicle()) then
            dat.consecutiveHits = 0
        end
    end)

    hook.Add("ScalePlayerDamage", "SmartAC_HitScanner", function(ply, hitgroup, dmginfo)
        if not SmartAC.Config.Enabled or not SmartAC.Config.ModSilentAim then return end
        local attacker = dmginfo:GetAttacker()
        if not IsValid(attacker) or not attacker:IsPlayer() or attacker == ply or IsExempt(attacker) then return end

        local dat = GetPlayerData(attacker)
        local minSpdSqr = SmartAC.Config.MinTargetSpeed * SmartAC.Config.MinTargetSpeed
        local minDistSqr = SmartAC.Config.MinDistance * SmartAC.Config.MinDistance

        if ply:GetVelocity():Length2DSqr() > minSpdSqr and attacker:GetPos():DistToSqr(ply:GetPos()) > minDistSqr then
            dat.consecutiveHits = dat.consecutiveHits + 1
            dat.movingHits = dat.movingHits + 1
            if hitgroup == HITGROUP_HEAD then
                dat.movingHeadshots = dat.movingHeadshots + 1
            end

            if dat.consecutiveHits >= SmartAC.Config.MaxConsecutiveHits then
                local hits = dat.consecutiveHits
                dat.consecutiveHits = 0
                TriggerDetection(attacker, "SilentAim", hits .. " попаданий подряд без промаха по бегущей цели", "high")
            elseif dat.movingHits >= SmartAC.Config.HeadshotMinHits then
                local ratio = dat.movingHeadshots / dat.movingHits
                if ratio >= SmartAC.Config.HeadshotMaxRatio then
                    local pct = math_floor(ratio * 100)
                    dat.movingHits = 0
                    dat.movingHeadshots = 0
                    TriggerDetection(attacker, "SilentAim / Triggerbot", pct .. "% хедшотов по бегущим целям издалека", "high")
                elseif dat.movingHits >= 30 then
                    -- Сбрасываем скользящее окно
                    dat.movingHits = 0
                    dat.movingHeadshots = 0
                end
            end
        else
            dat.consecutiveHits = 0
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.9. МОДУЛЬ 6: ПРОВЕРКА ЦЕЛОСТНОСТИ КЛИЕНТА (CONVAR HEARTBEAT)
    -- ------------------------------------------------------------------------
    local svCheatsCvar = GetConVar("sv_cheats")
    local svLuaCvar    = GetConVar("sv_allowcslua")

    timer.Create("SmartAC_IntegrityTick", 25, 0, function()
        if not SmartAC.Config.Enabled or not SmartAC.Config.ModClientIntegrity then return end
        if (svCheatsCvar and svCheatsCvar:GetBool()) or (svLuaCvar and svLuaCvar:GetBool()) then return end

        local now = CurTime()
        local humans = player_GetHumans()
        for i = 1, #humans do
            local ply = humans[i]
            if IsValid(ply) and not IsExempt(ply) and ply:TimeConnected() > 90 and ply:Ping() < 250 then
                local dat = GetPlayerData(ply)
                if dat.integrityNonce and (now - dat.integritySentAt) > 22 then
                    dat.integrityMissed = dat.integrityMissed + 1
                    if dat.integrityMissed >= 6 then
                        dat.integrityMissed = 0
                        TriggerDetection(ply, "Client Bypass", "Клиент не ответил на проверку целостности (6 пропусков, возможен Alt-Tab/лаг)", "medium", false)
                    end
                end
                local nonce = math.random(100000, 999999)
                dat.integrityNonce = nonce
                dat.integritySentAt = now
                SendCompressed("SmartAC_IntegrityPing", { n = nonce }, ply)
            end
        end
    end)

    net.Receive("SmartAC_IntegrityPong", function(_, ply)
        if not IsValid(ply) or IsExempt(ply) then return end
        if not CheckRateLimit(ply, 1.0) then return end
        local data = ReadCompressed()
        if not istable(data) then return end

        local dat = GetPlayerData(ply)
        if not dat.integrityNonce or tonumber(data.n) ~= dat.integrityNonce then return end
        dat.integrityNonce = nil
        dat.integrityMissed = 0

        if (svCheatsCvar and svCheatsCvar:GetBool()) or (svLuaCvar and svLuaCvar:GetBool()) then return end

        local wf = tonumber(data.wf) or 0
        local om = tonumber(data.om) or 1
        local ch = tonumber(data.ch) or 0
        local cl = tonumber(data.cl) or 0

        if wf > 0 then
            TriggerDetection(ply, "ConVar Bypass", "Обнаружен mat_wireframe = " .. wf, "critical", true)
        elseif om > 1 then
            TriggerDetection(ply, "ConVar Bypass", "Обнаружен r_drawothermodels = " .. om .. " (Wallhack)", "critical", true)
        elseif ch > 0 then
            TriggerDetection(ply, "ConVar Bypass", "Подмена sv_cheats = " .. ch .. " на клиенте", "critical", true)
        elseif cl > 0 then
            TriggerDetection(ply, "ConVar Bypass", "Подмена sv_allowcslua = " .. cl .. " на клиенте", "critical", true)
        end
    end)

    -- ------------------------------------------------------------------------
    -- 2.10. Сборка состояния панели для админов и Дедушки (0 SQL-запросов!)
    -- ------------------------------------------------------------------------
    local function BuildAdminState(ply, openTab, focusSID)
        if SmartAC.Cache.dirty then RebuildLogCache() end

        local players = {}
        local humans = player_GetHumans()
        local maxSusp = math_max(1, SmartAC.Config.MaxSuspicion or 10)
        for i = 1, #humans do
            local p = humans[i]
            if IsValid(p) then
                local dat = GetPlayerData(p)
                local suspPct = math_min(100, math_floor((dat.suspicion / maxSusp) * 100))
                local hsPct = (dat.movingHits >= 4) and math_floor((dat.movingHeadshots / dat.movingHits) * 100) or 0
                players[#players + 1] = {
                    sid        = p:SteamID(),
                    nick       = p:Nick(),
                    group      = p:GetUserGroup() or "user",
                    ping       = p:Ping(),
                    suspPct    = suspPct,
                    violations = dat.violations,
                    hits       = dat.consecutiveHits,
                    hsPct      = hsPct,
                    lastReason = dat.lastReason or "Чист",
                    whitelisted = (SmartAC.Whitelist[p:SteamID()] ~= nil),
                    exempt     = IsExempt(p),
                }
            end
        end

        table.sort(players, function(a, b)
            if a.violations ~= b.violations then return a.violations > b.violations end
            return a.suspPct > b.suspPct
        end)

        local wl = {}
        for sid, note in pairs(SmartAC.Whitelist) do
            wl[#wl + 1] = { sid = sid, note = note }
        end

        return {
            openTab    = openTab or 1,
            focusSID   = focusSID,
            isDedushka = SmartAC.IsDedushka(ply),
            config     = SmartAC.Config,
            players    = players,
            logs       = SmartAC.Cache.logs,
            stats      = SmartAC.Cache.stats,
            whitelist  = wl,
        }
    end

    local function OpenPanelForAdmin(ply, tabIdx, focusSID)
        if not IsValid(ply) or not SmartAC.IsAdmin(ply) then return end
        SendCompressed("SmartAC_State", BuildAdminState(ply, tabIdx or 1, focusSID), ply)
    end

    -- ------------------------------------------------------------------------
    -- 2.11. Единый защищенный обработчик действий (Zero-Trust)
    -- ------------------------------------------------------------------------
    net.Receive("SmartAC_Action", function(_, ply)
        if not IsValid(ply) or not SmartAC.IsAdmin(ply) then return end
        if not CheckRateLimit(ply, 0.25) then return end

        local data = ReadCompressed()
        if not istable(data) or not isstring(data.act) then return end
        local act = data.act

        if act == "open" or act == "refresh" then
            OpenPanelForAdmin(ply, SmartAC.SafeNum(data.tab, 1, 4, 1), data.focusSID)
            return
        end

        if act == "spectate" then
            local target = player_GetBySteamID(tostring(data.sid or ""))
            if not IsValid(target) or target == ply then return end
            -- Интеграция с ULX spectate или телепорт в noclip рядом для наблюдения
            if ulx and isfunction(ulx.spectate) then
                pcall(ulx.spectate, ply, target)
            else
                ply:SetMoveType(MOVETYPE_NOCLIP)
                ply:SetPos(target:GetPos() + Vector(0, 0, 90))
            end
            return
        end

        if act == "reset_suspicion" then
            local target = player_GetBySteamID(tostring(data.sid or ""))
            if IsValid(target) and SmartAC.PlayerData[target] then
                local d = SmartAC.PlayerData[target]
                d.suspicion = 0
                d.violations = 0
                d.consecutiveHits = 0
                d.whTrackTime = 0
                d.aimLockTime = 0
                d.lastReason = "Сброшено админом"
            end
            OpenPanelForAdmin(ply, 1)
            return
        end

        if act == "kick_player" then
            local target = player_GetBySteamID(tostring(data.sid or ""))
            if IsValid(target) and not SmartAC.IsAdmin(target) then
                ExecutePunishment(target, "Решение администратора (" .. ply:Nick() .. ")", "kick")
            end
            timer.Simple(0.2, function() if IsValid(ply) then OpenPanelForAdmin(ply, 1) end end)
            return
        end

        -- Действия строго для Дедушки (superadmin / OwnerSteamIDs)
        if string.sub(act, 1, 6) == "ded_" then
            if not SmartAC.IsDedushka(ply) then return end

            if act == "ded_save_config" and istable(data.cfg) then
                local c = data.cfg
                local boolKeys = {
                    "Enabled", "IgnoreAdmins", "LogToFile", "ShowAdminToasts",
                    "ModSpinbot", "ModSnapAim", "ModWallhack", "ModAimLock",
                    "ModSilentAim", "ModAutoBhop", "ModClientIntegrity",
                }
                for i = 1, #boolKeys do
                    local k = boolKeys[i]
                    if c[k] ~= nil then SmartAC.Config[k] = tobool(c[k]) end
                end

                if c.ActionMode == "alert" or c.ActionMode == "kick" then
                    SmartAC.Config.ActionMode = c.ActionMode
                else
                    SmartAC.Config.ActionMode = "alert"
                end
                if c.ViolationsForAction ~= nil then SmartAC.Config.ViolationsForAction = math_floor(SmartAC.SafeNum(c.ViolationsForAction, 1, 20, 5)) end
                if c.MaxSnapAngle ~= nil then SmartAC.Config.MaxSnapAngle = math_floor(SmartAC.SafeNum(c.MaxSnapAngle, 20, 120, 52)) end
                if c.MaxConsecutiveHits ~= nil then SmartAC.Config.MaxConsecutiveHits = math_floor(SmartAC.SafeNum(c.MaxConsecutiveHits, 6, 50, 18)) end
                if c.AimLockTime ~= nil then SmartAC.Config.AimLockTime = math.Round(SmartAC.SafeNum(c.AimLockTime, 1.5, 15, 4.5), 1) end
                if c.WHTrackTime ~= nil then SmartAC.Config.WHTrackTime = math.Round(SmartAC.SafeNum(c.WHTrackTime, 1.5, 15, 3.8), 1) end
                if c.MaxSuspicion ~= nil then SmartAC.Config.MaxSuspicion = math_floor(SmartAC.SafeNum(c.MaxSuspicion, 5, 30, 10)) end
                if c.DecayDelay ~= nil then SmartAC.Config.DecayDelay = math_floor(SmartAC.SafeNum(c.DecayDelay, 2, 30, 5)) end
                if c.BhopMaxChain ~= nil then SmartAC.Config.BhopMaxChain = math_floor(SmartAC.SafeNum(c.BhopMaxChain, 5, 40, 12)) end

                SaveConfigToDB()
                OpenPanelForAdmin(ply, 4)
                return
            end

            if act == "ded_wl_add" then
                local sid = string.Trim(tostring(data.sid or ""))
                local note = string.Trim(tostring(data.note or "Добавлен Дедушкой"))
                if sid ~= "" then
                    SmartAC.Whitelist[sid] = note
                    sql_Query(string.format(
                        "REPLACE INTO smartac_whitelist (steamid, note, added_at) VALUES (%s, %s, %d)",
                        sql_SQLStr(sid), sql_SQLStr(note), os_time()
                    ))
                    OpenPanelForAdmin(ply, 4)
                end
                return
            end

            if act == "ded_wl_remove" then
                local sid = string.Trim(tostring(data.sid or ""))
                if sid ~= "" then
                    SmartAC.Whitelist[sid] = nil
                    sql_Query("DELETE FROM smartac_whitelist WHERE steamid = " .. sql_SQLStr(sid))
                    OpenPanelForAdmin(ply, 4)
                end
                return
            end

            if act == "ded_clear_logs" then
                sql_Query("DELETE FROM smartac_logs")
                RebuildLogCache()
                OpenPanelForAdmin(ply, 4)
                return
            end
        end
    end)

    -- Чат-команды (дублируют клавишу F7)
    hook.Add("PlayerSay", "SmartAC_ChatCmds", function(ply, text)
        if not IsValid(ply) then return end
        local cmd = string.Trim(SmartAC.LowerRU(text))
        if cmd == "!античит" or cmd == "/античит" or cmd == "!ac" or cmd == "/ac" then
            if SmartAC.IsAdmin(ply) then
                OpenPanelForAdmin(ply, 1)
            end
            return ""
        elseif cmd == "!асдед" or cmd == "!античитдед" then
            if SmartAC.IsDedushka(ply) then
                OpenPanelForAdmin(ply, 4)
            end
            return ""
        end
    end)

end

-- ============================================================================
-- 3. КЛИЕНТСКАЯ ЧАСТЬ (CLIENT - INTEGRITY PONG, NEON ADMIN UI & TOASTS)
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
    local math_Approach            = math.Approach
    local CurTime                  = CurTime
    local FrameTime                = FrameTime
    local ScrW                     = ScrW
    local ScrH                     = ScrH

    -- ------------------------------------------------------------------------
    -- 3.1. Ответчик проверки целостности (0 нагрузки, запускается раз в 25 сек)
    -- ------------------------------------------------------------------------
    local function ReadCompressed()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net.ReadData(len)
        if not raw then return nil end
        local json = util.Decompress(raw)
        if not json then return nil end
        return util.JSONToTable(json)
    end

    local function SendCompressed(channel, tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start(channel)
        net.WriteUInt(#comp, 16)
        net.WriteData(comp, #comp)
        net.SendToServer()
    end

    local function GetCvarInt(name, def)
        local cv = GetConVar(name)
        if not cv then return def or 0 end
        return cv:GetInt()
    end

    net.Receive("SmartAC_IntegrityPing", function()
        local p = ReadCompressed()
        if not istable(p) or not p.n then return end
        SendCompressed("SmartAC_IntegrityPong", {
            n  = p.n,
            wf = GetCvarInt("mat_wireframe", 0),
            om = GetCvarInt("r_drawothermodels", 1),
            ch = GetCvarInt("sv_cheats", 0),
            cl = GetCvarInt("sv_allowcslua", 0),
        })
    end)

    -- ------------------------------------------------------------------------
    -- 3.2. Шрифты и Палитра Ironclad Neon (0 аллокаций в Paint)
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

    CreateFont("SmartAC_Title",   24, 800)
    CreateFont("SmartAC_Section", 17, 700)
    CreateFont("SmartAC_Tab",     14, 700)
    CreateFont("SmartAC_Bold",    15, 700)
    CreateFont("SmartAC_Text",    15, 500)
    CreateFont("SmartAC_Small",   13, 500)

    local C = {
        bg          = Color(10, 14, 24, 248),
        bgHeader    = Color(15, 21, 36, 255),
        bgCard      = Color(18, 25, 42, 242),
        bgCardHover = Color(25, 35, 58, 252),
        bgInput     = Color(12, 17, 29, 255),
        bgTabBar    = Color(13, 18, 30, 255),
        border      = Color(42, 58, 92, 195),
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
        crimson     = Color(255, 62, 88, 255),
        crimsonSoft = Color(255, 62, 88, 42),
    }

    local ICO = {
        shield  = Material("icon16/shield.png", "smooth"),
        eye     = Material("icon16/eye.png", "smooth"),
        alert   = Material("icon16/exclamation.png", "smooth"),
        log     = Material("icon16/page_white_text.png", "smooth"),
        chart   = Material("icon16/chart_bar.png", "smooth"),
        cog     = Material("icon16/cog.png", "smooth"),
        accept  = Material("icon16/tick.png", "smooth"),
        cancel  = Material("icon16/cross.png", "smooth"),
        refresh = Material("icon16/arrow_refresh.png", "smooth"),
        user    = Material("icon16/user.png", "smooth"),
        ban     = Material("icon16/stop.png", "smooth"),
        key     = Material("icon16/key.png", "smooth"),
    }

    local CL = {
        frame     = nil,
        toast     = nil,
        activeTab = 1,
        lastF7    = 0,
        logFilter = "",
    }

    local function SendAction(tbl)
        SendCompressed("SmartAC_Action", tbl)
    end

    -- Клавиша F7 открывает панель античита (для админов и Дедушки)
    -- Хоткей F7 отключен: F7 закреплена исключительно за Главным Хабом!

    -- ------------------------------------------------------------------------
    -- 3.3. Библиотека Zero-Overlap UI компонентов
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
        vbar.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.bgInput) end
        vbar.btnGrip.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.border) end
    end

    local function CreateNeonButton(parent, label, accentCol, iconMat, onClick, fontName)
        local btn = vgui.Create("DButton", parent)
        btn:SetText("")
        btn:SetCursor("hand")
        local accent = accentCol or C.cyan
        local fnt = fontName or "SmartAC_Bold"
        local hoverAmt = 0

        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered() and self:IsEnabled()
            hoverAmt = math_Approach(hoverAmt, hovered and 1 or 0, FrameTime() * 8)

            draw_RoundedBox(9, 0, 0, w, h, hovered and C.bgCardHover or C.bgCard)
            draw_RoundedBoxEx(9, 0, h - 3, w, 3, accent, false, false, true, true)

            if hoverAmt > 0.05 then
                surface_SetDrawColor(accent.r, accent.g, accent.b, math_floor(165 * hoverAmt))
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            else
                surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 140)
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
        local accent = accentCol or C.crimson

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
            draw_SimpleText(title, "SmartAC_Section", tx, 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return card
    end

    local function CreateNeonToggle(parent, label, initVal, onChange)
        local pnl = vgui.Create("DButton", parent)
        pnl:SetText("")
        pnl:SetCursor("hand")
        pnl._val = (initVal == true)

        pnl.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgInput)
            draw_SimpleText(label, "SmartAC_Text", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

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

    local function CreateNeonInput(parent, label, initVal, isNumeric)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:SetTall(54)
        wrap:DockMargin(0, 0, 0, 6)
        wrap.Paint = function()
            draw_SimpleText(label, "SmartAC_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local entry = vgui.Create("DTextEntry", wrap)
        entry:SetPos(0, 20)
        entry:SetTall(32)
        entry:SetFont("SmartAC_Text")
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

    -- ------------------------------------------------------------------------
    -- 3.4. Вкладки Неоновой Панели Античита
    -- ------------------------------------------------------------------------

    -- ВКЛАДКА 1: МОНИТОР ИГРОКОВ (ЖИВОЙ РАДАР УГРОЗ)
    local function BuildTabMonitor(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local plys = st.players or {}
        if #plys == 0 then
            local empty = CreateNeonCard(scroll, "НЕТ ИГРОКОВ ОНЛАЙН", C.cyan, ICO.user, 100)
            local l = vgui.Create("DLabel", empty)
            l:Dock(FILL)
            l:SetFont("SmartAC_Text")
            l:SetTextColor(C.textMuted)
            l:SetText("На сервере сейчас нет игроков для мониторинга.")
            return
        end

        for i = 1, #plys do
            local p = plys[i]
            local riskCol = (p.violations > 0 or p.suspPct >= 65) and C.crimson or (p.suspPct >= 30 and C.gold or C.green)
            local card = CreateNeonCard(scroll,
                string.format("%s  [%s]  -  Пинг: %d мс", p.nick, p.group, p.ping),
                riskCol, p.violations > 0 and ICO.alert or ICO.user, 136)

            -- Полоса угрозы и метрики
            local barPnl = vgui.Create("DPanel", card)
            barPnl:Dock(TOP)
            barPnl:SetTall(36)
            barPnl:DockMargin(0, 0, 0, 8)
            barPnl.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                local bw = math_floor((w - 4) * math_Clamp((p.suspPct or 0) / 100, 0, 1))
                if bw > 4 then
                    draw_RoundedBox(6, 2, h - 6, bw, 4, riskCol)
                end
                local statusStr = p.exempt and "ИСКЛЮЧЕН (ИММУНИТЕТ)" or ("Угроза: " .. p.suspPct .. "%  |  Детектов: " .. p.violations .. "  |  Хиты: " .. p.hits .. "  |  HS: " .. p.hsPct .. "%")
                draw_SimpleText(statusStr, "SmartAC_Bold", 12, 14, p.exempt and C.cyan or riskCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("Последнее: " .. tostring(p.lastReason or "Чист"), "SmartAC_Small", w - 12, 14, C.textMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            -- Кнопки быстрого управления игроком
            local actRow = CreateFlexRow(card, 34, 8)
            actRow:AddItem(CreateNeonButton(actRow, "СЛЕДИТЬ", C.cyan, ICO.eye, function()
                SendAction({ act = "spectate", sid = p.sid })
                if IsValid(CL.frame) then CL.frame:Close() end
            end, "SmartAC_Small"), 1)
            actRow:AddItem(CreateNeonButton(actRow, "СБРОСИТЬ", C.green, ICO.refresh, function()
                SendAction({ act = "reset_suspicion", sid = p.sid })
            end, "SmartAC_Small"), 1)
            actRow:AddItem(CreateNeonButton(actRow, "КИК", C.gold, ICO.cancel, function()
                SendAction({ act = "kick_player", sid = p.sid })
            end, "SmartAC_Small"), 0.9)
            if st.isDedushka then
                actRow:AddItem(CreateNeonButton(actRow, p.whitelisted and "ИЗ ВАЙТЛИСТА" or "В ВАЙТЛИСТ", C.purple, ICO.key, function()
                    if p.whitelisted then
                        SendAction({ act = "ded_wl_remove", sid = p.sid })
                    else
                        SendAction({ act = "ded_wl_add", sid = p.sid, note = p.nick })
                    end
                end, "SmartAC_Small"), 1.1)
            end
        end
    end

    -- ВКЛАДКА 2: ЖУРНАЛ ДЕТЕКТОВ (SQLITE)
    local function BuildTabLogs(container, st)
        local topRow = CreateFlexRow(container, 36, 8)
        local search = vgui.Create("DTextEntry", topRow)
        search:SetFont("SmartAC_Text")
        search:SetPlaceholderText("Поиск по нику, SteamID или модулю...")
        search:SetText(CL.logFilter)
        search:SetTextColor(C.text)
        search:SetCursorColor(C.cyan)
        search.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.cyan or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end
        topRow:AddItem(search, 1)

        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local logs = st.logs or {}
        local function RenderLogs(filterStr)
            scroll:Clear()
            local q = SmartAC.LowerRU(string.Trim(filterStr or ""))
            local shown = 0
            for i = 1, #logs do
                local r = logs[i]
                local hay = SmartAC.LowerRU((r.nick or "") .. " " .. (r.sid or "") .. " " .. (r.mod or "") .. " " .. (r.reason or ""))
                if q == "" or string.find(hay, q, 1, true) then
                    shown = shown + 1
                    local row = vgui.Create("DButton", scroll)
                    row:Dock(TOP)
                    row:SetTall(48)
                    row:DockMargin(0, 0, 4, 6)
                    row:SetText("")
                    row:SetCursor("hand")

                    local actCol = (r.act == "ban" and C.crimson) or (r.act == "kick" and C.gold) or C.cyan
                    local timeStr = os.date("%d.%m %H:%M", r.ts or 0)
                    row.Paint = function(self, w, h)
                        draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgCard)
                        draw_RoundedBoxEx(8, 0, 0, 4, h, actCol, true, false, true, false)
                        draw_SimpleText(string.format("[%s] %s (%s)  -  %s", timeStr, r.nick, r.sid, r.mod), "SmartAC_Bold", 14, 15, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw_SimpleText(r.reason .. "  |  Пинг: " .. r.ping .. " мс", "SmartAC_Small", 14, 34, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw_SimpleText(string.upper(r.act or "ALERT") .. " (клик = копировать SID)", "SmartAC_Small", w - 12, h * 0.5, actCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                    row.DoClick = function()
                        SetClipboardText(r.sid or "")
                        chat.AddText(C.cyan, "[SmartAC] ", C.text, "SteamID скопирован: " .. tostring(r.sid))
                        surface_PlaySound("UI/buttonclick.wav")
                    end
                end
            end
            if shown == 0 then
                local l = vgui.Create("DLabel", scroll)
                l:Dock(TOP)
                l:SetTall(40)
                l:SetFont("SmartAC_Text")
                l:SetTextColor(C.textMuted)
                l:SetText("Записей в журнале не найдено.")
            end
        end

        search.OnChange = function(self)
            CL.logFilter = self:GetValue() or ""
            RenderLogs(CL.logFilter)
        end
        RenderLogs(CL.logFilter)
    end

    -- ВКЛАДКА 3: МОДУЛИ И СТАТИСТИКА
    local function BuildTabStats(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local s = st.stats or {}
        local cfg = st.config or SmartAC.DefaultConfig
        local modeName = (cfg.ActionMode == "kick" and "АВТО-КИК") or "ТОЛЬКО ТРЕВОГА"

        local statCard = CreateNeonCard(scroll, "СВОДКА ЗАЩИТЫ IRONCLAD SMART ANTICHEAT (ZERO-BAN)", C.cyan, ICO.chart, 114)
        local sRow = CreateFlexRow(statCard, 54, 8)
        local boxes = {
            { l = "СТАТУС ЗАЩИТЫ",    v = cfg.Enabled and "АКТИВНА" or "ОТКЛЮЧЕНА", c = cfg.Enabled and C.green or C.crimson },
            { l = "РЕЖИМ РЕАКЦИИ",    v = modeName,                                 c = cfg.ActionMode == "kick" and C.gold or C.green },
            { l = "ВСЕГО ДЕТЕКТОВ",   v = tostring(s.totalLogs or 0),               c = C.cyan },
            { l = "НАРУШИТЕЛЕЙ",      v = tostring(s.uniqueCheaters or 0),          c = C.purple },
            { l = "АВТО-КИКОВ",       v = tostring(s.totalActions or 0),            c = C.gold },
        }
        for i = 1, #boxes do
            local b = boxes[i]
            local box = vgui.Create("DPanel", sRow)
            box.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(b.l, "SmartAC_Small", w * 0.5, 15, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw_SimpleText(b.v, "SmartAC_Bold", w * 0.5, 37, b.c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            sRow:AddItem(box, 1)
        end

        local mods = {
            { name = "1. Anti-Spinbot & NaN Shield",   on = cfg.ModSpinbot,         desc = "Мгновенная санитизация NaN/Inf углов краша и детекция слома камеры Anti-Aim." },
            { name = "2. Snap-Aimbot Detector",        on = cfg.ModSnapAim,         desc = "Отслеживает невозможные мгновенные флики (> " .. cfg.MaxSnapAngle .. " град.) прямо на хитбокс при выстреле." },
            { name = "3. Wallhack / ESP Tracker",      on = cfg.ModWallhack,        desc = "Staggered-анализ (1/6 тика, 0 GC) удержания прицела на бегущей цели сквозь плотные стены." },
            { name = "4. Tracking AimLock",            on = cfg.ModAimLock,         desc = "Выявляет неестественное роботизированное прилипание прицела к стрейфующему врагу." },
            { name = "5. SilentAim & Headshot Ratio",  on = cfg.ModSilentAim,       desc = "Серии безошибочных попаданий по бегущим на дистанции + аномальный процент хедшотов." },
            { name = "6. Auto-Bhop Macro Detector",    on = cfg.ModAutoBhop,        desc = "Фиксирует длинные серии 0-tick идеальных прыжков без человеческой погрешности." },
            { name = "7. Client ConVar Integrity",     on = cfg.ModClientIntegrity, desc = "Проверка mat_wireframe, r_drawothermodels, sv_cheats и защита от блокировки пакетов." },
        }

        local modCard = CreateNeonCard(scroll, "АКТИВНЫЕ МОДУЛИ ЗАЩИТЫ (7 СЛОЕВ)", C.purple, ICO.shield, 60 + #mods * 48)
        for i = 1, #mods do
            local m = mods[i]
            local row = vgui.Create("DPanel", modCard)
            row:Dock(TOP)
            row:SetTall(42)
            row:DockMargin(0, 0, 0, 6)
            row.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(m.name, "SmartAC_Bold", 12, 14, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText(m.desc, "SmartAC_Small", 12, 31, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText(m.on and "ВКЛЮЧЕН" or "ВЫКЛЮЧЕН", "SmartAC_Bold", w - 12, h * 0.5, m.on and C.green or C.crimson, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- ВКЛАДКА 4: ПАНЕЛЬ ДЕДУШКИ (ТОЛЬКО SUPERADMIN / OWNER)
    local function BuildTabDedushka(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL)
        StyleScrollBar(scroll)

        local cfg = table.Copy(st.config or SmartAC.DefaultConfig)

        -- Блок 1: Переключатели модулей
        local togCard = CreateNeonCard(scroll, "ПАНЕЛЬ ДЕДУШКИ - УПРАВЛЕНИЕ МОДУЛЯМИ", C.crimson, ICO.shield, 268)
        local pairsList = {
            { { "Античит ВКЛ", "Enabled" },              { "Игнорировать админов", "IgnoreAdmins" } },
            { { "Anti-Spinbot / NaN", "ModSpinbot" },    { "Snap-Aimbot", "ModSnapAim" } },
            { { "Wallhack / ESP", "ModWallhack" },       { "Tracking AimLock", "ModAimLock" } },
            { { "SilentAim / HS%", "ModSilentAim" },     { "Auto-Bhop детектор", "ModAutoBhop" } },
            { { "Целостность ConVar", "ModClientIntegrity" }, { "Неоновые тревоги админам", "ShowAdminToasts" } },
        }
        for r = 1, #pairsList do
            local row = CreateFlexRow(togCard, 36, 8)
            for cIdx = 1, 2 do
                local item = pairsList[r][cIdx]
                local key = item[2]
                row:AddItem(CreateNeonToggle(row, item[1], cfg[key], function(v) cfg[key] = v end), 1)
            end
        end

        -- Блок 2: Режим реакции и пороги
        local cfgCard = CreateNeonCard(scroll, "РЕЖИМ РЕАКЦИИ И ЧУВСТВИТЕЛЬНОСТЬ (SQLITE)", C.gold, ICO.cog, 356)

        local modeRow = CreateFlexRow(cfgCard, 38, 8)
        local function AddModeBtn(id, lbl, col)
            local b = vgui.Create("DButton", modeRow)
            b:SetText("")
            b:SetCursor("hand")
            b.Paint = function(self, w, h)
                local active = (cfg.ActionMode == id)
                draw_RoundedBox(9, 0, 0, w, h, active and C.bgCardHover or C.bgInput)
                if active then
                    draw_RoundedBoxEx(9, 0, h - 3, w, 3, col, false, false, true, true)
                    surface_SetDrawColor(col)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                end
                draw_SimpleText(lbl, "SmartAC_Bold", w * 0.5, h * 0.5, active and col or C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                cfg.ActionMode = id
                surface_PlaySound("UI/buttonclick.wav")
            end
            modeRow:AddItem(b, 1)
        end
        AddModeBtn("alert", "ТОЛЬКО ТРЕВОГА (БЕЗОПАСНО)", C.green)
        AddModeBtn("kick",  "АВТО-КИК ПО ПОРОГУ (БЕЗ БАНА)", C.gold)

        local nr1 = CreateFlexRow(cfgCard, 56, 8)
        local wVA, eVA   = CreateNeonInput(nr1, "Детектов до кика:", cfg.ViolationsForAction, true)
        local wMS, eMS   = CreateNeonInput(nr1, "Порог подозрения:", cfg.MaxSuspicion, true)
        local wDD, eDD   = CreateNeonInput(nr1, "Сброс подозрения (сек):", cfg.DecayDelay, true)
        nr1:AddItem(wVA, 1); nr1:AddItem(wMS, 1); nr1:AddItem(wDD, 1)

        local nr2 = CreateFlexRow(cfgCard, 56, 8)
        local wSA, eSA   = CreateNeonInput(nr2, "Макс. угол флика (град):", cfg.MaxSnapAngle, true)
        local wCH, eCH   = CreateNeonInput(nr2, "Хитов подряд (SilentAim):", cfg.MaxConsecutiveHits, true)
        local wWH, eWH   = CreateNeonInput(nr2, "Wallhack время (сек):", cfg.WHTrackTime, false)
        local wAL, eAL   = CreateNeonInput(nr2, "AimLock время (сек):", cfg.AimLockTime, false)
        nr2:AddItem(wSA, 1); nr2:AddItem(wCH, 1); nr2:AddItem(wWH, 1); nr2:AddItem(wAL, 1)

        local nr3 = CreateFlexRow(cfgCard, 56, 8)
        local wBH, eBH = CreateNeonInput(nr3, "Auto-Bhop цепочка прыжков:", cfg.BhopMaxChain, true)
        local tLog = CreateNeonToggle(nr3, "Дублировать логи в data/txt", cfg.LogToFile, function(v) cfg.LogToFile = v end)
        nr3:AddItem(wBH, 1); nr3:AddItem(tLog, 1.4)

        local saveBtn = CreateNeonButton(cfgCard, "СОХРАНИТЬ ВСЕ НАСТРОЙКИ В SQLITE", C.green, ICO.accept, function()
            cfg.ViolationsForAction = tonumber(eVA:GetValue()) or 5
            cfg.MaxSuspicion        = tonumber(eMS:GetValue()) or 10
            cfg.DecayDelay          = tonumber(eDD:GetValue()) or 5
            cfg.MaxSnapAngle        = tonumber(eSA:GetValue()) or 52
            cfg.MaxConsecutiveHits  = tonumber(eCH:GetValue()) or 18
            cfg.WHTrackTime         = tonumber(eWH:GetValue()) or 3.8
            cfg.AimLockTime         = tonumber(eAL:GetValue()) or 4.5
            cfg.BhopMaxChain        = tonumber(eBH:GetValue()) or 12
            SendAction({ act = "ded_save_config", cfg = cfg })
        end)
        saveBtn:Dock(TOP)
        saveBtn:SetTall(42)
        saveBtn:DockMargin(0, 6, 0, 0)

        -- Блок 3: Белый список и очистка логов
        local wl = st.whitelist or {}
        local wlCard = CreateNeonCard(scroll, "БЕЛЫЙ СПИСОК (ИММУНИТЕТ ОТ АНТИЧИТА) И ЛОГИ", C.purple, ICO.key, 148 + #wl * 40)

        local addRow = CreateFlexRow(wlCard, 36, 8)
        local sidIn = vgui.Create("DTextEntry", addRow)
        sidIn:SetFont("SmartAC_Text")
        sidIn:SetPlaceholderText("STEAM_0:X:XXXXXX")
        sidIn:SetTextColor(C.text)
        sidIn:SetCursorColor(C.cyan)
        sidIn.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan)
        end
        addRow:AddItem(sidIn, 1.3)
        addRow:AddItem(CreateNeonButton(addRow, "ДОБАВИТЬ В ВАЙТЛИСТ", C.green, ICO.accept, function()
            local sid = string.Trim(sidIn:GetValue() or "")
            if sid ~= "" then SendAction({ act = "ded_wl_add", sid = sid, note = "Вручную" }) end
        end, "SmartAC_Small"), 1)
        addRow:AddItem(CreateNeonButton(addRow, "ОЧИСТИТЬ ВСЕ ЛОГИ", C.crimson, ICO.cancel, function()
            SendAction({ act = "ded_clear_logs" })
        end, "SmartAC_Small"), 0.9)

        for i = 1, #wl do
            local item = wl[i]
            local wRow = CreateFlexRow(wlCard, 34, 8)
            local lbl = vgui.Create("DPanel", wRow)
            lbl.Paint = function(_, w, h)
                draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                draw_SimpleText(item.sid .. "  (" .. tostring(item.note or "") .. ")", "SmartAC_Small", 12, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            wRow:AddItem(lbl, 2.2)
            wRow:AddItem(CreateNeonButton(wRow, "УДАЛИТЬ", C.crimson, ICO.cancel, function()
                SendAction({ act = "ded_wl_remove", sid = item.sid })
            end, "SmartAC_Small"), 0.7)
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.5. Главное окно панели Античита (Zero-Overlap Neon)
    -- ------------------------------------------------------------------------
    local function OpenAdminPanel(st)
        if IsValid(CL.frame) then CL.frame:Remove() end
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
        if _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(frame) end
        frame:DockPadding(14, 78, 14, 14)
        CL.frame = frame

        frame.Paint = function(_, w, h)
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            draw_RoundedBoxEx(14, 0, 0, w, 66, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(C.crimson.r, C.crimson.g, C.crimson.b, 230)
            surface_DrawRect(0, 64, w, 2)
            surface_SetDrawColor(C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.shield, 18, 16, 24)
            draw_SimpleText("IRONCLAD SMART ANTICHEAT ELITE", "SmartAC_Title", 52, 24, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Дедушка | Песочница  -  Клавиша F7  -  v" .. SmartAC.Version, "SmartAC_Small", 52, 46, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeBtn = CreateNeonButton(frame, "X", C.crimson, nil, function() frame:Close() end, "SmartAC_Bold")
        closeBtn:SetSize(38, 36)
        closeBtn:SetPos(fw - 52, 15)

        local refBtn = CreateNeonButton(frame, "ОБНОВИТЬ", C.cyan, ICO.refresh, function()
            SendAction({ act = "refresh", tab = CL.activeTab })
        end, "SmartAC_Small")
        refBtn:SetSize(116, 36)
        refBtn:SetPos(fw - 176, 15)

        local tabs = {
            { id = 1, name = "МОНИТОР ИГРОКОВ",     col = C.cyan,    ico = ICO.eye },
            { id = 2, name = "ЖУРНАЛ ДЕТЕКТОВ",     col = C.gold,    ico = ICO.log },
            { id = 3, name = "МОДУЛИ И СТАТИСТИКА", col = C.purple,  ico = ICO.chart },
        }
        if st.isDedushka then
            tabs[#tabs + 1] = { id = 4, name = "ПАНЕЛЬ ДЕДУШКИ", col = C.crimson, ico = ICO.shield }
        end

        local tabBar = CreateFlexRow(frame, 42, 8)
        local content = vgui.Create("DPanel", frame)
        content:Dock(FILL)
        content:DockMargin(0, 4, 0, 0)
        content.Paint = function() end

        local function SwitchTab(id)
            CL.activeTab = id
            content:Clear()
            if id == 1 then BuildTabMonitor(content, st)
            elseif id == 2 then BuildTabLogs(content, st)
            elseif id == 3 then BuildTabStats(content, st)
            elseif id == 4 and st.isDedushka then BuildTabDedushka(content, st) end
        end

        for i = 1, #tabs do
            local t = tabs[i]
            local tb = vgui.Create("DButton", tabBar)
            tb:SetText("")
            tb:SetCursor("hand")
            tb.Paint = function(self, w, h)
                local active = (CL.activeTab == t.id)
                draw_RoundedBox(10, 0, 0, w, h, active and C.bgCardHover or (self:IsHovered() and C.bgCard or C.bgTabBar))
                if active then
                    draw_RoundedBoxEx(10, 0, h - 3, w, 3, t.col, false, false, true, true)
                    surface_SetDrawColor(t.col.r, t.col.g, t.col.b, 180)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                surface.SetFont("SmartAC_Tab")
                local tw = surface.GetTextSize(t.name)
                local sx = math_floor((w - (tw + 22)) * 0.5)
                DrawIcon(t.ico, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(t.name, "SmartAC_Tab", sx + 22, h * 0.5 - 1, active and C.white or C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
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
    -- 3.6. Интерактивная тревога админу с кнопками (СЛЕДИТЬ / ПАНЕЛЬ / КИК)
    -- ------------------------------------------------------------------------
    local function ShowAdminToast(a)
        if IsValid(CL.toast) then CL.toast:Remove() end
        local dur = 12
        local endAt = CurTime() + dur
        local accent = (a.severity == "critical") and C.crimson or C.gold

        local p = vgui.Create("DPanel")
        p:SetSize(380, 126)
        p:SetPos(ScrW() - 398, 92)
        p:DockPadding(12, 10, 12, 10)
        CL.toast = p

        p.Paint = function(self, w, h)
            local left = endAt - CurTime()
            if left <= 0 then self:Remove() return end
            draw_RoundedBox(12, 0, 0, w, h, C.bg)
            surface_SetDrawColor(accent)
            surface_DrawRect(0, 0, math_floor(w * (left / dur)), 3)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 170)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.alert, 12, 12, 16)
            draw_SimpleText("ТРЕВОГА АНТИЧИТА: " .. tostring(a.module or "ЧИТ"), "SmartAC_Bold", 34, 20, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(string.format("%s (%s)  |  Детект #%d", tostring(a.nick), tostring(a.sid), tonumber(a.violations) or 1), "SmartAC_Small", 12, 42, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(tostring(a.reason or ""), "SmartAC_Small", 12, 60, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local row = CreateFlexRow(p, 34, 6)
        row:Dock(BOTTOM)
        row:DockMargin(0, 0, 0, 0)
        row:AddItem(CreateNeonButton(row, "СЛЕДИТЬ", C.cyan, ICO.eye, function()
            SendAction({ act = "spectate", sid = a.sid })
            if IsValid(p) then p:Remove() end
        end, "SmartAC_Small"), 1.1)
        row:AddItem(CreateNeonButton(row, "ПАНЕЛЬ (F7)", C.purple, ICO.shield, function()
            SendAction({ act = "open", tab = 1, focusSID = a.sid })
            if IsValid(p) then p:Remove() end
        end, "SmartAC_Small"), 1.1)
        row:AddItem(CreateNeonButton(row, "КИК", C.crimson, ICO.cancel, function()
            SendAction({ act = "kick_player", sid = a.sid })
            if IsValid(p) then p:Remove() end
        end, "SmartAC_Small"), 0.7)
        row:AddItem(CreateNeonButton(row, "X", C.border, nil, function()
            if IsValid(p) then p:Remove() end
        end, "SmartAC_Small"), 0.4)
    end

    -- ------------------------------------------------------------------------
    -- 3.7. Сетевые приемники клиента
    -- ------------------------------------------------------------------------
    net.Receive("SmartAC_State", function()
        local st = ReadCompressed()
        if istable(st) then OpenAdminPanel(st) end
    end)

    net.Receive("SmartAC_Alert", function()
        local a = ReadCompressed()
        if not istable(a) then return end

        local actTxt = (a.action == "kick" and " [АВТО-КИК]") or ""
        chat.AddText(
            C.crimson, "[Ironclad AntiCheat] ",
            C.gold, tostring(a.nick or "?"),
            C.textMuted, " (" .. tostring(a.sid or "?") .. ") ",
            C.text, "- " .. tostring(a.module or "Чит") .. ": " .. tostring(a.reason or "") .. actTxt
        )
        surface_PlaySound("buttons/button10.wav")

        if a.showToast then
            ShowAdminToast(a)
        end
    end)

end

