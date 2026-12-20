-- oink.industries
-- lua source: addons/ded_menu/lua/entities/ent_ded_infoboard.lua
-- ============================================================================
-- ent_ded_infoboard.lua
-- Универсальный оптимизированный 3D2D Инфо-Борд + Конструктор (!борд)
-- Объединяет:
--   1. Инфо-меню сервера «ДЕДУШКА | ПЕСОЧНИЦА» (все согласованные кнопки с подписями, наигровка, свободное поле объявлений, правила)
--   2. Топ баланса (PointShop / PointShop 2 — top_points_cache.txt)
--   3. Топ убийств (top_killers.txt — полная совместимость со старым и новым форматом)
--   4. Топ аирдропов (drophunters_top.txt)
--   5. Топ заданий информатора (top_hitman_contracts.txt — автоматический учёт выполненных контрактов)
--   6. Информатор / Хитман (заказы, авто-заказ, принятие/отмена, выплаты, живой список активных заказов)
--   7. Теневой Контракт / Darkroom Квесты (4 тира, анти-эксплоит блэклист, награды)
--   8. Конструктор в реальном времени (!борд): кнопки-ссылки с подписями и цветами,
--      свободные редактируемые текстовые поля, неоновый перелив, оптимизация, Perma-сохранение
-- Стандарт защиты: Ironclad Omega (Zero Trust, Rate-Limit, Anti-NaN/Inf, Zero-Alloc Draw)
-- Установка: распаковать архив в garrysmod/addons/
-- ============================================================================

AddCSLuaFile()

local IsValid = IsValid
local CurTime = CurTime
local Vector = Vector
local Angle = Angle
local Color = Color
local math = math
local table = table
local string = string
local net = net
local util = util
local hook = hook
local timer = timer
local ents = ents
local player = player
local pairs = pairs
local ipairs = ipairs
local type = type
local tonumber = tonumber
local tostring = tostring
local file = file

local surface = CLIENT and surface or nil
local draw = CLIENT and draw or nil
local vgui = CLIENT and vgui or nil
local cam = CLIENT and cam or nil
local gui = CLIENT and gui or nil
local chat = CLIENT and chat or nil
local LocalPlayer = CLIENT and LocalPlayer or nil
local WorldToLocal = CLIENT and WorldToLocal or nil

-- ============================================================================
-- РЕГИСТРАЦИЯ ЭНТИТИ
-- ============================================================================
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Универсальный Инфо-Борд"
ENT.Author = "Ded"
ENT.Category = "Ded Server"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- ============================================================================
-- ОБЩИЕ КОНСТАНТЫ И ХЕЛПЕРЫ (SHARED)
-- ============================================================================
local BOARD_W = 1360
local BOARD_H = 720
local MAX_BUTTONS = 32
local BUTTONS_PER_PAGE = 8
local MAX_HOURS_LINES = 5
local MAX_NOTICE_LINES = 5

local FILE_CONFIG = "ded_infoboard_config.json"
local FILE_TOP_POINTS = "top_points_cache.txt"
local FILE_TOP_KILLS = "top_killers.txt"
local FILE_TOP_DROPS = "drophunters_top.txt"
local FILE_TOP_HITMAN = "top_hitman_contracts.txt"

local QUEST_TIERS = {
    [1] = { kills = 200, mult = 1.00, reward = 1600, title = "Рекрут",  desc = "Рекрут: Уничтожить 200 целей." },
    [2] = { kills = 300, mult = 1.05, reward = 2520, title = "Ветеран", desc = "Ветеран: Уничтожить 300 целей." },
    [3] = { kills = 400, mult = 1.12, reward = 3584, title = "Элита",   desc = "Элита: Уничтожить 400 целей." },
    [4] = { kills = 500, mult = 1.25, reward = 5000, title = "Легенда", desc = "Легенда: Уничтожить 500 целей." }
}

local function GetEconMult()
    if _G.Ironclad and _G.Ironclad.GetEconomyMultiplier then
        return math.Clamp(tonumber(_G.Ironclad.GetEconomyMultiplier()) or 1.0, 0.1, 5.0)
    end
    return 1.0
end

local function GetLiveDarkroomReward(tierID)
    local t = QUEST_TIERS[tierID]
    if not t then return 1600 end
    local perNpc = (_G.Ironclad and _G.Ironclad.Settings and tonumber(_G.Ironclad.Settings.grek_pts_per_npc)) or 8
    perNpc = math.Clamp(perNpc, 1, 100)
    return math.Clamp(math.floor(t.kills * perNpc * (t.mult or 1.0) * GetEconMult()), 50, 12000)
end

local function GetHitmanMinOrder()
    return math.max(50, math.floor(200 * GetEconMult()))
end

local function GetHitmanMaxOrder()
    return math.max(5000, math.floor(25000 * GetEconMult()))
end

local function GetHitmanAutoBounty()
    return math.max(50, math.floor(250 * GetEconMult()))
end

local function GetHitmanAutoCap()
    return math.max(200, math.floor(600 * GetEconMult()))
end

local function SafeNum(v, def, minV, maxV)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then
        n = def or 0
    end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

local function UTF8Sub(str, maxChars)
    str = tostring(str or "")
    if str == "" then return "" end
    if utf8 and utf8.len and utf8.sub then
        local len = utf8.len(str)
        if len and len > maxChars then
            return utf8.sub(str, 1, maxChars) .. ".."
        end
        return str
    end
    if #str > maxChars * 2 then
        return string.sub(str, 1, maxChars * 2)
    end
    return str
end

local function IsBoardAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    if ULib and ULib.ucl and ULib.ucl.query then
        return ULib.ucl.query(ply, "ded_infoboard_edit") == true
    end
    return false
end

local function GetDefaultConfig()
    return {
        title = "ДОБРО ПОЖАЛОВАТЬ НА СЕРВЕР «ДЕДУШКА | ПЕСОЧНИЦА»",
        subtitle = "Наведи прицел на любую кнопку и нажми [E]",
        maxDist = 750,
        scale = 0.115,
        heightOffset = 58,
        autoCycle = true,
        autoCycleSec = 10,
        neonShift = true,
        hideModel = false,
        accent = { r = 0, g = 230, b = 255 },
        rulesTitle = "ПРАВИЛА СЕРВЕРА",
        rulesSub = ">> НАЖМИ [E], ЧТОБЫ ОТКРЫТЬ <<",
        rulesCmd = "say !правила",
        hoursLines = {
            "Постоянный — 10 часов",
            "Мастер — 100 часов",
            "Легенда — 200 часов"
        },
        noticeTitle = "ОБЪЯВЛЕНИЯ И НОВОСТИ",
        noticeColor = { r = 180, g = 80, b = 255 },
        noticeLines = {
            "Выполняй заказы Информатора и попадай в ТОП!",
            "Заходи в наш Discord — розыгрыши и бонусы.",
            "Редактируй этот блок в реальном времени: !борд"
        },
        buttons = {
            { name = "ПоинтSHOP", sub = "Магазин скинов, шапок и бонусов", kind = "cmd", value = "say !shop", r = 255, g = 165, b = 0 },
            { name = "Build режим", sub = "Мирный режим строительства", kind = "cmd", value = "say !build", r = 46, g = 204, b = 113 },
            { name = "PVP режим", sub = "Боевой режим — сражения и топы", kind = "cmd", value = "say !pvp", r = 235, g = 45, b = 75 },
            { name = "Настройки HUD", sub = "Персонализация интерфейса", kind = "cmd", value = "say !hud", r = 65, g = 145, b = 225 },
            { name = "Меню телепортов", sub = "Быстрое перемещение по карте", kind = "cmd", value = "menuteleport", r = 155, g = 95, b = 235 },
            { name = "Включить FPS бустер", sub = "Оптимизация графики и FPS", kind = "cmd", value = "say !fps", r = 34, g = 175, b = 95 },
            { name = "3 лицо вкл / выкл", sub = "Переключить камеру персонажа", kind = "cmd", value = "simple_thirdperson_enable_toggle", r = 100, g = 155, b = 245 },
            { name = "Discord сервер", sub = "Общение, новости и ивенты", kind = "url", value = "https://discord.gg/f5JR7ssZu8", r = 114, g = 137, b = 218 },
            { name = "Контент сервера", sub = "Коллекция Steam без ERROR", kind = "url", value = "https://steamcommunity.com/sharedfiles/filedetails/?id=3698719795", r = 55, g = 110, b = 155 }
        }
    }
end

local function SanitizeConfig(raw)
    local def = GetDefaultConfig()
    if type(raw) ~= "table" then return def end

    local cfg = {}
    cfg.title = string.Trim(tostring(raw.title or def.title))
    if cfg.title == "" then cfg.title = def.title end
    cfg.title = string.sub(cfg.title, 1, 160)

    cfg.subtitle = string.Trim(tostring(raw.subtitle or def.subtitle))
    cfg.subtitle = string.sub(cfg.subtitle, 1, 160)

    cfg.maxDist = math.floor(SafeNum(raw.maxDist, def.maxDist, 250, 1800))
    cfg.scale = math.Round(SafeNum(raw.scale, def.scale, 0.05, 0.22), 3)
    cfg.heightOffset = math.floor(SafeNum(raw.heightOffset, def.heightOffset, 15, 180))
    cfg.v2_scale_migrated = (raw.v2_scale_migrated == true)
    cfg.autoCycle = raw.autoCycle ~= false
    cfg.autoCycleSec = math.floor(SafeNum(raw.autoCycleSec, def.autoCycleSec, 3, 60))
    cfg.neonShift = raw.neonShift ~= false
    cfg.hideModel = raw.hideModel == true

    local ac = type(raw.accent) == "table" and raw.accent or def.accent
    cfg.accent = {
        r = math.floor(SafeNum(ac.r, def.accent.r, 0, 255)),
        g = math.floor(SafeNum(ac.g, def.accent.g, 0, 255)),
        b = math.floor(SafeNum(ac.b, def.accent.b, 0, 255))
    }

    cfg.rulesTitle = string.Trim(tostring(raw.rulesTitle or def.rulesTitle))
    if cfg.rulesTitle == "" then cfg.rulesTitle = def.rulesTitle end
    cfg.rulesTitle = string.sub(cfg.rulesTitle, 1, 80)

    cfg.rulesSub = string.Trim(tostring(raw.rulesSub or def.rulesSub))
    cfg.rulesSub = string.sub(cfg.rulesSub, 1, 80)

    cfg.rulesCmd = string.Trim(tostring(raw.rulesCmd or def.rulesCmd))
    if cfg.rulesCmd == "" then cfg.rulesCmd = def.rulesCmd end
    cfg.rulesCmd = string.sub(cfg.rulesCmd, 1, 128)

    cfg.hoursLines = {}
    if type(raw.hoursLines) == "table" then
        for _, line in ipairs(raw.hoursLines) do
            if #cfg.hoursLines >= MAX_HOURS_LINES then break end
            local s = string.Trim(tostring(line or ""))
            if s ~= "" then
                cfg.hoursLines[#cfg.hoursLines + 1] = string.sub(s, 1, 96)
            end
        end
    end
    if #cfg.hoursLines == 0 then
        cfg.hoursLines = def.hoursLines
    end

    cfg.noticeTitle = string.Trim(tostring(raw.noticeTitle or def.noticeTitle))
    if cfg.noticeTitle == "" then cfg.noticeTitle = def.noticeTitle end
    cfg.noticeTitle = string.sub(cfg.noticeTitle, 1, 80)

    local nc = type(raw.noticeColor) == "table" and raw.noticeColor or def.noticeColor
    cfg.noticeColor = {
        r = math.floor(SafeNum(nc.r, def.noticeColor.r, 0, 255)),
        g = math.floor(SafeNum(nc.g, def.noticeColor.g, 0, 255)),
        b = math.floor(SafeNum(nc.b, def.noticeColor.b, 0, 255))
    }

    cfg.noticeLines = {}
    if type(raw.noticeLines) == "table" then
        for _, line in ipairs(raw.noticeLines) do
            if #cfg.noticeLines >= MAX_NOTICE_LINES then break end
            local s = string.Trim(tostring(line or ""))
            if s ~= "" then
                cfg.noticeLines[#cfg.noticeLines + 1] = string.sub(s, 1, 110)
            end
        end
    end
    if #cfg.noticeLines == 0 then
        cfg.noticeLines = def.noticeLines
    end

    cfg.buttons = {}
    if type(raw.buttons) == "table" then
        for _, b in ipairs(raw.buttons) do
            if #cfg.buttons >= MAX_BUTTONS then break end
            if type(b) == "table" then
                local bName = string.Trim(tostring(b.name or ""))
                local bSub = string.Trim(tostring(b.sub or ""))
                local bKind = (b.kind == "url") and "url" or "cmd"
                local bVal = string.Trim(tostring(b.value or ""))
                if bName ~= "" and bVal ~= "" then
                    if bKind == "url" then
                        local low = string.lower(bVal)
                        if not (string.StartWith(low, "https://") or string.StartWith(low, "http://")) then
                            bVal = "https://" .. bVal
                        end
                    end
                    cfg.buttons[#cfg.buttons + 1] = {
                        name = string.sub(bName, 1, 64),
                        sub = string.sub(bSub, 1, 96),
                        kind = bKind,
                        value = string.sub(bVal, 1, 256),
                        r = math.floor(SafeNum(b.r, 60, 0, 255)),
                        g = math.floor(SafeNum(b.g, 130, 0, 255)),
                        b = math.floor(SafeNum(b.b, 220, 0, 255))
                    }
                end
            end
        end
    end
    if #cfg.buttons == 0 then
        cfg.buttons = def.buttons
    end

    return cfg
end

-- ============================================================================
-- СЕРВЕРНАЯ ЧАСТЬ
-- ============================================================================
if SERVER then
    util.AddNetworkString("DedBoard_SyncConfig")
    util.AddNetworkString("DedBoard_SaveConfig")
    util.AddNetworkString("DedBoard_ResetConfig")
    util.AddNetworkString("DedBoard_OpenEditor")
    util.AddNetworkString("DedBoard_SaveSpawns")
    util.AddNetworkString("DedBoard_SyncTops")
    util.AddNetworkString("DedBoard_RequestAll")

    -- Hitman (Информатор)
    util.AddNetworkString("DedBoard_OpenHitman")
    util.AddNetworkString("DedBoard_HitmanMenu")
    util.AddNetworkString("DedBoard_HitmanCreate")
    util.AddNetworkString("DedBoard_HitmanAccept")
    util.AddNetworkString("DedBoard_HitmanCancel")

    -- Darkroom (Теневой Контракт)
    util.AddNetworkString("DedBoard_OpenDarkroom")
    util.AddNetworkString("DedBoard_DR_OpenMenu")
    util.AddNetworkString("DedBoard_DR_Accept")
    util.AddNetworkString("DedBoard_DR_Cancel")
    util.AddNetworkString("DedBoard_DR_Update")
    util.AddNetworkString("DedBoard_DR_Complete")
    util.AddNetworkString("DedBoard_DR_Warning")

    local DEDBOARD_NETS = {
        "DedBoard_SyncConfig", "DedBoard_SaveConfig", "DedBoard_ResetConfig",
        "DedBoard_OpenEditor", "DedBoard_SaveSpawns", "DedBoard_SyncTops",
        "DedBoard_RequestAll", "DedBoard_OpenHitman", "DedBoard_HitmanMenu",
        "DedBoard_HitmanCreate", "DedBoard_HitmanAccept", "DedBoard_HitmanCancel",
        "DedBoard_OpenDarkroom", "DedBoard_DR_OpenMenu", "DedBoard_DR_Accept",
        "DedBoard_DR_Cancel", "DedBoard_DR_Update", "DedBoard_DR_Complete", "DedBoard_DR_Warning"
    }
    local function RegisterDedBoardWithIronclad()
        if _G.Ironclad and isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #DEDBOARD_NETS do
                pcall(_G.Ironclad.RegisterNetChannel, DEDBOARD_NETS[i], "ded_infoboard")
            end
        end
    end
    hook.Add("Ironclad_CoreReady", "DedBoard_RegisterNet", RegisterDedBoardWithIronclad)
    timer.Simple(1.5, RegisterDedBoardWithIronclad)

    -- Защита от спавна борда обычными игроками
    hook.Add("PlayerSpawnSENT", "DedBoard_AdminSpawnOnly", function(ply, cls)
        if cls == "ent_ded_infoboard" and not IsBoardAdmin(ply) then
            ply:ChatPrint("[ИНФО-БОРД] Спавн Инфо-Борда разрешен только администрации!")
            return false
        end
    end)

    -- Ironclad Rate-Limit
    local function CheckRateLimit(ply, id, cd)
        if not IsValid(ply) then return false end
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD[id] or 0) > now then return false end
        ply._ironcladNetCD[id] = now + (cd or 0.35)
        return true
    end

    -- Универсальные хелперы PointShop / PointShop 2
    local function GetPlayerPoints(ply)
        if not IsValid(ply) then return 0 end
        if ply.PS_GetPoints then
            return math.floor(SafeNum(ply:PS_GetPoints(), 0, 0))
        elseif ply.PS2_Wallet and ply.PS2_Wallet.points then
            return math.floor(SafeNum(ply.PS2_Wallet.points, 0, 0))
        end
        return 0
    end

    local function HasPlayerPoints(ply, amount)
        if not IsValid(ply) then return false end
        if ply.PS_HasPoints then
            return ply:PS_HasPoints(amount)
        end
        return GetPlayerPoints(ply) >= amount
    end

    local function TakePlayerPoints(ply, amount)
        if not IsValid(ply) then return false end
        if ply.PS_TakePoints then
            ply:PS_TakePoints(amount)
            return true
        elseif ply.PS2_AddStandardPoints then
            ply:PS2_AddStandardPoints(-amount)
            return true
        end
        return false
    end

    local function GivePlayerPoints(ply, amount)
        if not IsValid(ply) then return false end
        if ply.PS_GivePoints then
            ply:PS_GivePoints(amount)
            return true
        elseif ply.PS2_AddStandardPoints then
            ply:PS2_AddStandardPoints(amount)
            return true
        end
        return false
    end

    local function SendCompressedJSON(netMsg, tbl, targetPly)
        local json = util.TableToJSON(tbl, false)
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start(netMsg)
        net.WriteUInt(#comp, 16)
        net.WriteData(comp, #comp)
        if targetPly then
            net.Send(targetPly)
        else
            net.Broadcast()
        end
    end

    -- ------------------------------------------------------------------------
    -- 1. КОНФИГУРАЦИЯ БОРДА И PERMA-СОХРАНЕНИЕ
    -- ------------------------------------------------------------------------
    local BoardConfig = GetDefaultConfig()
    if file.Exists(FILE_CONFIG, "DATA") then
        local raw = util.JSONToTable(file.Read(FILE_CONFIG, "DATA") or "")
        BoardConfig = SanitizeConfig(raw)
        if not BoardConfig.v2_scale_migrated then
            if BoardConfig.scale <= 0.09 then BoardConfig.scale = 0.115 end
            if BoardConfig.maxDist < 700 then BoardConfig.maxDist = 750 end
            if BoardConfig.heightOffset < 54 then BoardConfig.heightOffset = 58 end
            BoardConfig.v2_scale_migrated = true
            file.Write(FILE_CONFIG, util.TableToJSON(BoardConfig, true))
        end
    else
        BoardConfig.v2_scale_migrated = true
    end

    local function SaveBoardConfig()
        file.Write(FILE_CONFIG, util.TableToJSON(BoardConfig, true))
        SendCompressedJSON("DedBoard_SyncConfig", BoardConfig, nil)
        for _, ent in ipairs(ents.FindByClass("ent_ded_infoboard")) do
            if IsValid(ent) then
                ent:ApplyBoardVisuals()
            end
        end
    end

    local function GetSpawnsFile()
        local map = string.gsub(string.lower(game.GetMap() or "unknown"), "[^%w_%-]", "_")
        return "ded_infoboard_spawns_" .. map .. ".json"
    end

    local function SpawnSavedBoards()
        local spFile = GetSpawnsFile()
        if not file.Exists(spFile, "DATA") then return end
        local list = util.JSONToTable(file.Read(spFile, "DATA") or "")
        if type(list) ~= "table" then return end

        local existing = ents.FindByClass("ent_ded_infoboard")
        if #existing > 0 then return end

        for _, item in ipairs(list) do
            if type(item) == "table" and item.pos and item.ang then
                local ent = ents.Create("ent_ded_infoboard")
                if IsValid(ent) then
                    ent:SetPos(Vector(SafeNum(item.pos[1], 0), SafeNum(item.pos[2], 0), SafeNum(item.pos[3], 0)))
                    ent:SetAngles(Angle(SafeNum(item.ang[1], 0), SafeNum(item.ang[2], 0), SafeNum(item.ang[3], 0)))
                    ent:Spawn()
                    ent:Activate()
                end
            end
        end
    end

    hook.Add("InitPostEntity", "DedBoard_AutoSpawn", function()
        timer.Simple(2, SpawnSavedBoards)
    end)

    hook.Add("PostCleanupMap", "DedBoard_AutoRespawn", function()
        timer.Simple(1, SpawnSavedBoards)
    end)

    -- ------------------------------------------------------------------------
    -- 2. ЛОГИКА ВСЕХ ТОПОВ (БАЛАНС, УБИЙСТВА, АИРДРОПЫ, ИНФОРМАТОР, ЗАКАЗЫ)
    -- ------------------------------------------------------------------------
    local PointsCache = {}
    local KillsCache = {}
    local DropsCache = {}
    local HitmanTopCache = {}

    -- Глобальные таблицы Хитмана (совместимость со старым npc_hitman_informer.lua)
    active_contracts = active_contracts or {}
    player_hunters = player_hunters or {}

    local CachedTopPayload = {
        points = {},
        kills = {},
        drops = {},
        hitman = {},
        contracts = {}
    }

    local function LoadPointsCache()
        PointsCache = {}
        if file.Exists(FILE_TOP_POINTS, "DATA") then
            local raw = util.JSONToTable(file.Read(FILE_TOP_POINTS, "DATA") or "")
            if type(raw) == "table" then
                for k, v in pairs(raw) do
                    if type(v) == "table" and v.p then
                        PointsCache[tostring(k)] = {
                            n = tostring(v.n or "Unknown"),
                            p = math.floor(SafeNum(v.p, 0, 0))
                        }
                    end
                end
            end
        end
    end

    local function LoadKillsCache()
        KillsCache = {}
        if file.Exists(FILE_TOP_KILLS, "DATA") then
            local raw = util.JSONToTable(file.Read(FILE_TOP_KILLS, "DATA") or "")
            if type(raw) == "table" then
                for k, v in pairs(raw) do
                    if type(v) == "table" then
                        if type(k) == "string" and not v.id then
                            KillsCache[k] = {
                                n = tostring(v.n or "Unknown"),
                                k = math.floor(SafeNum(v.k, 0, 0))
                            }
                        elseif type(k) == "number" and v.id then
                            KillsCache[tostring(v.id)] = {
                                n = tostring(v.n or "Unknown"),
                                k = math.floor(SafeNum(v.k, 0, 0))
                            }
                        end
                    end
                end
            end
        end
    end

    local function LoadDropsCache()
        DropsCache = {}
        if file.Exists(FILE_TOP_DROPS, "DATA") then
            local raw = util.JSONToTable(file.Read(FILE_TOP_DROPS, "DATA") or "")
            if type(raw) == "table" then
                for k, v in pairs(raw) do
                    if type(v) == "table" and v.p then
                        DropsCache[tostring(k)] = {
                            n = tostring(v.n or "Unknown"),
                            p = math.floor(SafeNum(v.p, 0, 0))
                        }
                    end
                end
            end
        end
    end

    local function LoadHitmanTopCache()
        HitmanTopCache = {}
        if file.Exists(FILE_TOP_HITMAN, "DATA") then
            local raw = util.JSONToTable(file.Read(FILE_TOP_HITMAN, "DATA") or "")
            if type(raw) == "table" then
                for k, v in pairs(raw) do
                    if type(v) == "table" and v.c then
                        HitmanTopCache[tostring(k)] = {
                            n = tostring(v.n or "Unknown"),
                            c = math.floor(SafeNum(v.c, 0, 0))
                        }
                    end
                end
            end
        end
    end

    local function CleanContracts()
        local onlineMap = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                onlineMap[p:SteamID()] = p
            end
        end
        for sid, _ in pairs(active_contracts) do
            if not onlineMap[sid] then
                active_contracts[sid] = nil
                for hunter, target in pairs(player_hunters) do
                    if target == sid then
                        player_hunters[hunter] = nil
                    end
                end
            end
        end
        return onlineMap
    end

    local function BuildTop10(sourceTable, fieldKey)
        local list = {}
        for _, d in pairs(sourceTable) do
            if d and d[fieldKey] and d[fieldKey] > 0 then
                list[#list + 1] = { n = d.n or "Unknown", v = d[fieldKey] }
            end
        end
        table.sort(list, function(a, b) return a.v > b.v end)
        local top = {}
        for i = 1, math.min(10, #list) do top[i] = list[i] end
        return top
    end

    local function RebuildTopPayload()
        local onlineMap = CleanContracts()
        local contractsList = {}
        for sid, amt in pairs(active_contracts) do
            local targetPly = onlineMap[sid]
            if IsValid(targetPly) and SafeNum(amt, 0) > 0 then
                contractsList[#contractsList + 1] = {
                    n = targetPly:Nick(),
                    v = math.floor(SafeNum(amt, 0, 0))
                }
            end
        end
        table.sort(contractsList, function(a, b) return a.v > b.v end)
        local topContracts = {}
        for i = 1, math.min(10, #contractsList) do topContracts[i] = contractsList[i] end

        CachedTopPayload = {
            points = BuildTop10(PointsCache, "p"),
            kills = BuildTop10(KillsCache, "k"),
            drops = BuildTop10(DropsCache, "p"),
            hitman = BuildTop10(HitmanTopCache, "c"),
            contracts = topContracts
        }
    end

    local function BroadcastTops(targetPly)
        RebuildTopPayload()
        SendCompressedJSON("DedBoard_SyncTops", CachedTopPayload, targetPly)
    end

    -- Отложенная запись на диск (защита Tickrate от фризов)
    local function ScheduleSaveKills()
        if timer.Exists("DedBoard_SaveKillsDisk") then return end
        timer.Create("DedBoard_SaveKillsDisk", 1.5, 1, function()
            local sorted = {}
            for id, d in pairs(KillsCache) do
                sorted[#sorted + 1] = { id = id, n = d.n, k = d.k }
            end
            table.sort(sorted, function(a, b) return (a.k or 0) > (b.k or 0) end)
            file.Write(FILE_TOP_KILLS, util.TableToJSON(sorted, true))
        end)
    end

    local function ScheduleSaveDrops()
        if timer.Exists("DedBoard_SaveDropsDisk") then return end
        timer.Create("DedBoard_SaveDropsDisk", 1.5, 1, function()
            file.Write(FILE_TOP_DROPS, util.TableToJSON(DropsCache, true))
        end)
    end

    local function ScheduleSaveHitmanTop()
        if timer.Exists("DedBoard_SaveHitmanDisk") then return end
        timer.Create("DedBoard_SaveHitmanDisk", 1.5, 1, function()
            file.Write(FILE_TOP_HITMAN, util.TableToJSON(HitmanTopCache, true))
        end)
    end

    local function RefreshOnlinePoints()
        local changed = false
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local pts = GetPlayerPoints(p)
                local sid = p:SteamID()
                if pts > 0 then
                    local old = PointsCache[sid]
                    if not old or old.p ~= pts or old.n ~= p:Nick() then
                        PointsCache[sid] = { n = p:Nick(), p = pts }
                        changed = true
                    end
                elseif PointsCache[sid] then
                    PointsCache[sid].p = 0
                    PointsCache[sid].n = p:Nick()
                    changed = true
                end
            end
        end
        if changed then
            file.Write(FILE_TOP_POINTS, util.TableToJSON(PointsCache, true))
        end
        BroadcastTops(nil)
    end

    -- Инициализация кэшей
    LoadPointsCache()
    LoadKillsCache()
    LoadDropsCache()
    LoadHitmanTopCache()
    RebuildTopPayload()

    -- Глобальный таймер обновления баланса
    timer.Create("DedBoard_RefreshPointsTimer", 30, 0, RefreshOnlinePoints)

    -- Глобальный таймер авто-заказа Информатора (раз в 5 минут, синхронизировано с экономикой Ironclad)
    active_auto_flags = active_auto_flags or {}
    timer.Create("DedBoard_HitmanAuto", 300, 0, function()
        -- Если на карте уже активен глобальный таймер npc_hitman_informer — не дублируем авто-заказы
        if timer.Exists("Ironclad_InformerAutoHit_Global") then return end
        local plys = {}
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) and p:Alive() and not p:HasGodMode() and not p:GetNWBool("BuildMode", false) then
                plys[#plys + 1] = p
            end
        end
        if #plys < 2 then return end
        local target = plys[math.random(#plys)]
        if IsValid(target) then
            local targetID = target:SteamID()
            local autoAmt = GetHitmanAutoBounty()
            local autoCap = GetHitmanAutoCap()
            local curAmt = math.floor(SafeNum(active_contracts[targetID], 0, 0))
            if curAmt >= autoCap then return end
            local newAmt = math.min(autoCap, curAmt + autoAmt)
            active_contracts[targetID] = newAmt
            if curAmt == 0 then active_auto_flags[targetID] = true end
            PrintMessage(HUD_PRINTTALK, "[ТЕНЕВОЙ АВТО-ЗАКАЗ] Информатор назначил награду " .. string.Comma(newAmt) .. " PTS за голову " .. target:Nick() .. "! Успей взять контракт на Инфо-Борде!")
            BroadcastTops(nil)
        end
    end)

    -- Трекинг убийств (Топ убийств + Выплата контракта + Топ заданий информатора)
    hook.Add("PlayerDeath", "DedBoard_TrackKillsAndHitman", function(victim, inflictor, attacker)
        if not IsValid(attacker) or not attacker:IsPlayer() or victim == attacker then return end

        local aID = attacker:SteamID()
        local aNick = attacker:Nick()

        -- 1. Топ убийств
        local curK = KillsCache[aID] and KillsCache[aID].k or 0
        KillsCache[aID] = { n = aNick, k = curK + 1 }
        ScheduleSaveKills()

        -- 2. Выполнение контракта Информатора + автоматическое попадание в Топ заданий информатора
        if IsValid(victim) and victim:IsPlayer() then
            local vID = victim:SteamID()
            if player_hunters[aID] == vID and active_contracts[vID] then
                -- Анти-фарм соклановцев на системных авто-заказах
                if active_auto_flags and active_auto_flags[vID] then
                    local cA, cV = attacker:GetNWInt("CLN_ID", 0), victim:GetNWInt("CLN_ID", 0)
                    if cA > 0 and cA == cV then
                        BroadcastTops(nil)
                        return
                    end
                end

                local reward = math.floor(SafeNum(active_contracts[vID], 0, 0))
                if reward > 0 then
                    GivePlayerPoints(attacker, reward)

                    local curC = HitmanTopCache[aID] and HitmanTopCache[aID].c or 0
                    HitmanTopCache[aID] = { n = aNick, c = curC + 1 }
                    ScheduleSaveHitmanTop()

                    PrintMessage(HUD_PRINTTALK, "[КОНТРАКТ] Киллер " .. aNick .. " исполнил заказ на " .. victim:Nick() .. ", получил " .. string.Comma(reward) .. " PTS и +1 в Топ заданий информатора!")

                    active_contracts[vID] = nil
                    if active_auto_flags then active_auto_flags[vID] = nil end
                    for h, t in pairs(player_hunters) do
                        if t == vID then player_hunters[h] = nil end
                    end
                end
            end
        end

        BroadcastTops(nil)
    end)

    -- Очистка контрактов при выходе игрока
    hook.Add("PlayerDisconnected", "DedBoard_HitmanCleanup", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        local changed = false

        if active_contracts[sid] then
            active_contracts[sid] = nil
            changed = true
        end
        if player_hunters[sid] then
            player_hunters[sid] = nil
        end

        for hunter, target in pairs(player_hunters) do
            if target == sid then
                player_hunters[hunter] = nil
                local hPly = player.GetBySteamID(hunter)
                if IsValid(hPly) then
                    hPly:ChatPrint("[КОНТРАКТ] Ваша цель покинула сервер. Контракт аннулирован (можно брать новый).")
                end
            end
        end

        if changed then
            BroadcastTops(nil)
        end
    end)

    -- Трекинг аирдропов (Топ аирдропов)
    hook.Add("EntityRemoved", "DedBoard_DropHunterTracker", function(e)
        if not IsValid(e) then return end
        if e:GetClass() ~= "prop_physics" or not e:GetNWBool("IsAD") or not e.Opnd then return end

        local ePos = e:GetPos()
        local opener = nil
        local bestDistSqr = 150 * 150

        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local dSqr = p:GetPos():DistToSqr(ePos)
                if dSqr < bestDistSqr then
                    bestDistSqr = dSqr
                    opener = p
                end
            end
        end

        if IsValid(opener) then
            local sid = opener:SteamID()
            local cur = DropsCache[sid] and DropsCache[sid].p or 0
            DropsCache[sid] = { n = opener:Nick(), p = cur + 1 }
            ScheduleSaveDrops()
            BroadcastTops(nil)
        end
    end)

    -- Трекинг NPC (Darkroom Теневой Контракт + SinglePlayer тест убийств)
    local DR_BLACKLIST = {
        "rpg", "grenade", "rocket", "explosive", "launcher", "bomb",
        "missile", "slam", "satchel", "tripmine", "c4", "nuke",
        "turret", "drone", "physgun", "prop_physics", "glide",
        "m203", "smg1_grenade", "npc_turret", "env_explosion"
    }
    local DR_IGNORED_NPCS = {
        ["npc_drek"] = true, ["npc_ironclad_mika"] = true, ["npc_hitman_informer"] = true,
        ["nps_darkroom_qest"] = true, ["npc_viphub"] = true, ["npc_citizen"] = true,
        ["npc_alyx"] = true, ["npc_barney"] = true, ["npc_kleiner"] = true,
        ["npc_eli"] = true, ["npc_mossman"] = true, ["npc_monk"] = true,
        ["npc_breen"] = true, ["npc_gman"] = true, ["npc_dog"] = true,
        ["npc_magnusson"] = true, ["npc_crow"] = true, ["npc_pigeon"] = true, ["npc_seagull"] = true,
    }

    hook.Add("OnNPCKilled", "DedBoard_DarkroomAndSP", function(npc, attacker, inflictor)
        if not IsValid(npc) or not IsValid(attacker) or not attacker:IsPlayer() then return end

        if game.SinglePlayer() then
            local aID = attacker:SteamID()
            local curK = KillsCache[aID] and KillsCache[aID].k or 0
            KillsCache[aID] = { n = attacker:Nick(), k = curK + 1 }
            ScheduleSaveKills()
            BroadcastTops(nil)
        end

        -- Если на сервере уже работает основной трекер nps_darkroom_qest (DR_Trk_Kills) — не дублируем подсчет и выплату!
        local npcHooks = hook.GetTable().OnNPCKilled
        if npcHooks and npcHooks.DR_Trk_Kills then return end

        local kills = attacker:GetNWInt("dr_quest_kills", -1)
        if kills == -1 then return end

        local cls = string.lower(tostring(npc:GetClass() or ""))
        if cls == "" or DR_IGNORED_NPCS[cls] then return end

        local tierID = attacker:GetNWInt("dr_quest_tier", 1)
        local tData = QUEST_TIERS[tierID]
        if not tData then return end

        local w = attacker:GetActiveWeapon()
        local wc = IsValid(w) and string.lower(w:GetClass()) or ""
        local ic = IsValid(inflictor) and string.lower(inflictor:GetClass()) or ""

        for i = 1, #DR_BLACKLIST do
            local bad = DR_BLACKLIST[i]
            if string.find(wc, bad, 1, true) or string.find(ic, bad, 1, true) then
                if CheckRateLimit(attacker, "DedBoard_DR_ExplosiveWarn", 3) then
                    net.Start("DedBoard_DR_Warning")
                    net.WriteString("СИСТЕМА БЕЗОПАСНОСТИ")
                    net.WriteString("Использование взрывчатки, турелей, дронов и пропов строго запрещено!")
                    net.WriteUInt(1, 4)
                    net.Send(attacker)
                end
                return
            end
        end

        kills = kills + 1
        attacker:SetNWInt("dr_quest_kills", kills)

        if (kills == 1 or kills % 10 == 0) and kills < tData.kills then
            net.Start("DedBoard_DR_Update")
            net.WriteUInt(kills, 16)
            net.WriteUInt(tierID, 4)
            net.Send(attacker)
        end

        if kills >= tData.kills then
            attacker:SetNWInt("dr_quest_kills", -1)
            attacker:SetNWInt("dr_quest_tier", 0)

            local liveReward = GetLiveDarkroomReward(tierID)
            GivePlayerPoints(attacker, liveReward)

            net.Start("DedBoard_DR_Complete")
            net.WriteString(attacker:Nick())
            net.WriteUInt(liveReward, 32)
            net.Broadcast()
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3. СЕТЕВЫЕ ОБРАБОТЧИКИ (IRONCLAD ZERO TRUST)
    -- ------------------------------------------------------------------------
    hook.Add("PlayerInitialSpawn", "DedBoard_InitialSync", function(ply)
        timer.Simple(4, function()
            if not IsValid(ply) then return end
            SendCompressedJSON("DedBoard_SyncConfig", BoardConfig, ply)
            SendCompressedJSON("DedBoard_SyncTops", CachedTopPayload, ply)
        end)
    end)

    net.Receive("DedBoard_RequestAll", function(len, ply)
        if not CheckRateLimit(ply, "DedBoard_RequestAll", 2) then return end
        SendCompressedJSON("DedBoard_SyncConfig", BoardConfig, ply)
        SendCompressedJSON("DedBoard_SyncTops", CachedTopPayload, ply)
    end)

    hook.Add("PlayerSay", "DedBoard_ChatCommand", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.Trim(string.lower(text or ""))
        if low == "!борд" or low == "/борд" or low == "!board" or low == "/board" then
            if not IsBoardAdmin(ply) then
                ply:ChatPrint("[ИНФО-БОРД] Доступ к конструктору разрешен только администраторам.")
                return ""
            end
            SendCompressedJSON("DedBoard_OpenEditor", BoardConfig, ply)
            return ""
        end
    end)

    net.Receive("DedBoard_SaveConfig", function(len, ply)
        if not IsBoardAdmin(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_SaveConfig", 0.5) then return end

        local byteLen = net.ReadUInt(16)
        if byteLen <= 0 or byteLen > 60000 then return end
        local comp = net.ReadData(byteLen)
        local json = util.Decompress(comp)
        if not json then return end

        local parsed = util.JSONToTable(json)
        if type(parsed) ~= "table" then return end

        BoardConfig = SanitizeConfig(parsed)
        SaveBoardConfig()
        ply:ChatPrint("[ИНФО-БОРД] Настройки сохранены и применены ко всем бордам в реальном времени!")
    end)

    net.Receive("DedBoard_ResetConfig", function(len, ply)
        if not IsBoardAdmin(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_ResetConfig", 1) then return end

        BoardConfig = GetDefaultConfig()
        SaveBoardConfig()
        SendCompressedJSON("DedBoard_OpenEditor", BoardConfig, ply)
        ply:ChatPrint("[ИНФО-БОРД] Настройки сброшены к значениям по умолчанию.")
    end)

    net.Receive("DedBoard_SaveSpawns", function(len, ply)
        if not IsBoardAdmin(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_SaveSpawns", 1) then return end

        local list = {}
        for _, ent in ipairs(ents.FindByClass("ent_ded_infoboard")) do
            if IsValid(ent) then
                local p = ent:GetPos()
                local a = ent:GetAngles()
                list[#list + 1] = {
                    pos = { math.Round(p.x, 2), math.Round(p.y, 2), math.Round(p.z, 2) },
                    ang = { math.Round(a.p, 2), math.Round(a.y, 2), math.Round(a.r, 2) }
                }
            end
        end

        file.Write(GetSpawnsFile(), util.TableToJSON(list, true))
        ply:ChatPrint("[ИНФО-БОРД] Сохранено позиций бордов на карте (" .. game.GetMap() .. "): " .. #list)
    end)

    local function IsNearAnyBoard(ply, maxDist)
        local pPos = ply:GetPos()
        local maxSqr = maxDist * maxDist
        for _, ent in ipairs(ents.FindByClass("ent_ded_infoboard")) do
            if IsValid(ent) and pPos:DistToSqr(ent:GetPos()) <= maxSqr then
                return true
            end
        end
        return false
    end

    net.Receive("DedBoard_OpenHitman", function(len, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_OpenHitman", 1.0) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        CleanContracts()
        local players = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p ~= ply then
                local starCount = math.Clamp(math.floor(p:Frags() / 10), 0, 7)
                players[#players + 1] = {
                    nick = p:Nick(),
                    id = p:SteamID(),
                    stars = starCount
                }
            end
        end

        local myTargetID = player_hunters[ply:SteamID()]
        local myTargetNick = ""
        if myTargetID then
            local tp = player.GetBySteamID(myTargetID)
            if IsValid(tp) then myTargetNick = tp:Nick() end
        end

        local payload = {
            players = players,
            contracts = active_contracts,
            hasContract = myTargetID ~= nil,
            myTargetNick = myTargetNick,
            minOrder = GetHitmanMinOrder(),
            maxOrder = GetHitmanMaxOrder()
        }
        SendCompressedJSON("DedBoard_HitmanMenu", payload, ply)
    end)

    net.Receive("DedBoard_HitmanCreate", function(len, ply)
        if not IsValid(ply) or len > 256 then return end
        if not CheckRateLimit(ply, "DedBoard_HitmanCreate", 1.0) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        local targetID = string.sub(net.ReadString() or "", 1, 64)
        local minOrd = GetHitmanMinOrder()
        local maxOrd = GetHitmanMaxOrder()
        local amount = math.floor(SafeNum(net.ReadInt(32), 0, 0, maxOrd))

        if amount < minOrd or amount > maxOrd then
            ply:ChatPrint("[ХИТМАН] Сумма контракта должна быть от " .. string.Comma(minOrd) .. " до " .. string.Comma(maxOrd) .. " PTS!")
            return
        end

        if ply:SteamID() == targetID then
            ply:ChatPrint("[ХИТМАН] Вы не можете заказать самого себя!")
            return
        end

        local targetPly = nil
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) and p:SteamID() == targetID then
                targetPly = p
                break
            end
        end

        if not IsValid(targetPly) then
            ply:ChatPrint("[ХИТМАН] Цель не найдена на сервере!")
            return
        end

        if HasPlayerPoints(ply, amount) and TakePlayerPoints(ply, amount) then
            local taxPct = (_G.Ironclad and _G.Ironclad.GetEconomyTax) and math.Clamp(tonumber(_G.Ironclad.GetEconomyTax()) or 5, 0, 15) or 5
            local netBounty = math.max(1, math.floor(amount * (1 - taxPct / 100)))
            active_contracts[targetID] = math.floor(SafeNum(active_contracts[targetID], 0, 0)) + netBounty
            if active_auto_flags then active_auto_flags[targetID] = false end
            ply:ChatPrint("[ХИТМАН] Заказ оформлен! В награду зачислено " .. string.Comma(netBounty) .. " PTS (комиссия биржи " .. taxPct .. "%).")
            PrintMessage(HUD_PRINTTALK, "[ЗАКАЗ] Аноним выставил награду " .. string.Comma(netBounty) .. " PTS за голову игрока! Подробности на Инфо-Борде.")
            BroadcastTops(nil)
        else
            ply:ChatPrint("[ХИТМАН] Недостаточно поинтов!")
        end
    end)

    net.Receive("DedBoard_HitmanAccept", function(len, ply)
        if not IsValid(ply) or len > 128 then return end
        if not CheckRateLimit(ply, "DedBoard_HitmanAccept", 1.0) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        local targetID = string.sub(net.ReadString() or "", 1, 64)
        local plyID = ply:SteamID()

        if plyID == targetID then
            ply:ChatPrint("[ХИТМАН] Вы не можете взять контракт на самого себя!")
            return
        end

        if player_hunters[plyID] then
            ply:ChatPrint("[ХИТМАН] У вас уже есть активный контракт! Сначала выполните или расторгните его.")
            return
        end

        local targetPly = nil
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:SteamID() == targetID then
                targetPly = p
                break
            end
        end

        if IsValid(targetPly) and active_contracts[targetID] then
            player_hunters[plyID] = targetID
            ply:ChatPrint("[ХИТМАН] Контракт на " .. targetPly:Nick() .. " принят! Ликвидируйте цель для получения награды и места в Топе заданий информатора!")
        else
            ply:ChatPrint("[ХИТМАН] Контракт больше не действителен или цель покинула сервер.")
            CleanContracts()
            BroadcastTops(nil)
        end
    end)

    net.Receive("DedBoard_HitmanCancel", function(len, ply)
        if not IsValid(ply) or len > 32 then return end
        if not CheckRateLimit(ply, "DedBoard_HitmanCancel", 1.0) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        local plyID = ply:SteamID()
        if player_hunters[plyID] then
            player_hunters[plyID] = nil
            ply:ChatPrint("[ХИТМАН] Вы расторгли контракт. Теперь можно взять новый.")
        else
            ply:ChatPrint("[ХИТМАН] У вас нет активного контракта!")
        end
    end)

    net.Receive("DedBoard_OpenDarkroom", function(len, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_OpenDarkroom", 0.8) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        local kills = ply:GetNWInt("dr_quest_kills", -1)
        local tier  = ply:GetNWInt("dr_quest_tier", 0)

        net.Start("DedBoard_DR_OpenMenu")
            net.WriteInt(kills, 16)
            net.WriteUInt(math.Clamp(tier, 0, #QUEST_TIERS), 4)
            for i = 1, #QUEST_TIERS do
                net.WriteUInt(GetLiveDarkroomReward(i), 32)
            end
        net.Send(ply)
    end)

    net.Receive("DedBoard_DR_Accept", function(len, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_DR_Accept", 0.8) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        local tierID = net.ReadUInt(4)
        if not QUEST_TIERS[tierID] then return end

        if ply:GetNWInt("dr_quest_kills", -1) == -1 then
            ply:SetNWInt("dr_quest_tier", tierID)
            ply:SetNWInt("dr_quest_kills", 0)

            local liveRwd = GetLiveDarkroomReward(tierID)
            net.Start("DedBoard_DR_Warning")
            net.WriteString("ТЕНЕВОЙ КОНТРАКТ")
            net.WriteString(string.format("Контракт принят: %s | Награда: %s PTS", QUEST_TIERS[tierID].desc, string.Comma(liveRwd)))
            net.WriteUInt(3, 4)
            net.Send(ply)
        else
            net.Start("DedBoard_DR_Warning")
            net.WriteString("ТЕНЕВОЙ КОНТРАКТ")
            net.WriteString("У вас уже есть активный контракт! Отмените его в меню, чтобы выбрать новый.")
            net.WriteUInt(1, 4)
            net.Send(ply)
        end
    end)

    net.Receive("DedBoard_DR_Cancel", function(len, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "DedBoard_DR_Cancel", 0.8) then return end
        if not IsNearAnyBoard(ply, 460) then return end

        if ply:GetNWInt("dr_quest_kills", -1) == -1 then return end
        ply:SetNWInt("dr_quest_kills", -1)
        ply:SetNWInt("dr_quest_tier", 0)

        net.Start("DedBoard_DR_Warning")
        net.WriteString("ТЕНЕВОЙ КОНТРАКТ")
        net.WriteString("Текущий контракт аннулирован. Можно выбрать новый заказ.")
        net.WriteUInt(2, 4)
        net.Send(ply)
    end)

    -- ------------------------------------------------------------------------
    -- 4. ЖИЗНЕННЫЙ ЦИКЛ ЭНТИТИ
    -- ------------------------------------------------------------------------
    function ENT:ApplyBoardVisuals()
        if BoardConfig.hideModel then
            self:SetNoDraw(false)
            self:SetRenderMode(RENDERMODE_TRANSALPHA)
            self:SetColor(Color(255, 255, 255, 0))
        else
            self:SetRenderMode(RENDERMODE_NORMAL)
            self:SetColor(Color(255, 255, 255, 255))
        end
    end

    function ENT:Initialize()
        self:SetModel("models/props_junk/garbage_glassbottle003a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableMotion(false)
            phys:Sleep()
        end

        self:ApplyBoardVisuals()
    end

    function ENT:OnTakeDamage()
        return false
    end

    function ENT:Use(activator)
        return
    end
end

-- ============================================================================
-- КЛИЕНТСКАЯ ЧАСТЬ (ПЕРЕЛИВАЮЩИЙСЯ НЕОН 3D2D + ОПТИМИЗАЦИЯ + КОНСТРУКТОР !борд)
-- ============================================================================
if CLIENT then
    -- ------------------------------------------------------------------------
    -- 1. КЭШ ШРИФТОВ И ЦВЕТОВ (ZERO ALLOCATION В ENT:Draw)
    -- ------------------------------------------------------------------------
    surface.CreateFont("DedBoard_Title",      { font = "Roboto", size = 35, weight = 900, antialias = true, extended = true })
    surface.CreateFont("DedBoard_Sub",        { font = "Roboto", size = 18, weight = 700, antialias = true, extended = true })
    surface.CreateFont("DedBoard_SecHead",    { font = "Roboto", size = 21, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_Tab",        { font = "Roboto", size = 16, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_Btn",        { font = "Roboto", size = 22, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_BtnSub",     { font = "Roboto", size = 15, weight = 600, antialias = true, extended = true })
    surface.CreateFont("DedBoard_BtnSmall",   { font = "Roboto", size = 15, weight = 700, antialias = true, extended = true })
    surface.CreateFont("DedBoard_Row",        { font = "Roboto", size = 21, weight = 600, antialias = true, extended = true })
    surface.CreateFont("DedBoard_RowBold",    { font = "Roboto", size = 21, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_NoticeTxt",  { font = "Roboto", size = 17, weight = 600, antialias = true, extended = true })
    surface.CreateFont("DedBoard_RulesTitle", { font = "Roboto", size = 30, weight = 900, antialias = true, extended = true })
    surface.CreateFont("DedBoard_RulesSub",   { font = "Roboto", size = 18, weight = 700, antialias = true, extended = true })

    surface.CreateFont("DedBoard_UI_Title",   { font = "Roboto", size = 23, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_UI_Head",    { font = "Roboto", size = 19, weight = 700, antialias = true, extended = true })
    surface.CreateFont("DedBoard_UI_Text",    { font = "Roboto", size = 17, weight = 500, antialias = true, extended = true })
    surface.CreateFont("DedBoard_UI_Btn",     { font = "Roboto", size = 16, weight = 800, antialias = true, extended = true })
    surface.CreateFont("DedBoard_UI_Small",   { font = "Roboto", size = 15, weight = 600, antialias = true, extended = true })

    local COL_BG          = Color(9, 11, 18, 246)
    local COL_HEADER      = Color(13, 17, 29, 252)
    local COL_PANEL       = Color(16, 20, 32, 236)
    local COL_PANEL_HEAD  = Color(22, 28, 44, 246)
    local COL_ROW_A       = Color(21, 26, 40, 215)
    local COL_ROW_B       = Color(15, 19, 30, 215)
    local COL_TAB_IDLE    = Color(24, 30, 46, 235)
    local COL_TAB_HOV     = Color(40, 50, 76, 248)
    local COL_WHITE       = Color(255, 255, 255, 255)
    local COL_TEXT_DIM    = Color(180, 192, 215, 255)
    local COL_TEXT_MUTE   = Color(120, 134, 158, 255)
    local COL_GOLD        = Color(255, 212, 55, 255)
    local COL_SILVER      = Color(210, 220, 235, 255)
    local COL_BRONZE      = Color(225, 145, 75, 255)
    local COL_GREEN       = Color(46, 204, 113, 255)
    local COL_GREEN_DARK  = Color(28, 132, 74, 235)
    local COL_RED         = Color(240, 58, 72, 255)
    local COL_RED_DARK    = Color(148, 32, 42, 238)
    local COL_ORANGE      = Color(240, 138, 35, 255)
    local COL_PURPLE      = Color(175, 88, 255, 255)
    local COL_CYAN        = Color(0, 230, 255, 255)
    local COL_BTN_BASE    = Color(24, 30, 46, 238)
    local COL_BTN_HOV     = Color(42, 54, 82, 248)
    local COL_HITMAN_BG   = Color(132, 26, 38, 236)
    local COL_HITMAN_HOV  = Color(195, 42, 58, 248)
    local COL_DR_BG       = Color(16, 96, 132, 236)
    local COL_DR_HOV      = Color(26, 152, 198, 248)
    local COL_BORDER_DIM  = Color(255, 255, 255, 20)
    local COL_SELECT_BG   = Color(0, 180, 255, 115)

    -- Кэш динамических цветов (мутируются на месте без аллокаций)
    local COL_ACCENT      = Color(0, 230, 255, 255)
    local COL_ACCENT_GLOW = Color(0, 230, 255, 38)
    local COL_ACCENT_SOFT = Color(0, 230, 255, 55)
    local COL_NOTICE_ACC  = Color(180, 80, 255, 255)
    local COL_NOTICE_GLOW = Color(180, 80, 255, 24)
    local COL_PULSE_BG    = Color(180, 35, 42, 255)
    local COL_PULSE_GLOW  = Color(255, 35, 50, 42)
    local COL_PULSE_SUB   = Color(255, 255, 255, 210)
    local COL_SHIMMER     = Color(255, 255, 255, 22)
    local COL_TMP_BTN     = Color(60, 130, 220, 255)
    local COL_TMP_GLOW    = Color(60, 130, 220, 45)

    local ClientConfig = GetDefaultConfig()
    local ClientTops = { points = {}, kills = {}, drops = {}, hitman = {}, contracts = {} }

    local TABS = {
        { id = "points",    short = "БАЛАНС",     title = "ТОП БАЛАНСА",              metric = "ПОИНТЫ" },
        { id = "kills",     short = "УБИЙСТВА",   title = "ТОП УБИЙСТВ",              metric = "УБИЙСТВА" },
        { id = "drops",     short = "АИРДРОПЫ",   title = "ТОП АИРДРОПОВ",            metric = "ДРОПЫ" },
        { id = "hitman",    short = "ИНФОРМАТОР", title = "ТОП ЗАДАНИЙ ИНФОРМАТОРА",  metric = "ЗАДАНИЯ" },
        { id = "contracts", short = "ЗАКАЗЫ",     title = "АКТИВНЫЕ ЗАКАЗЫ",          metric = "НАГРАДА" }
    }

    local function UpdateStaticColorCaches()
        local a = ClientConfig.accent or { r = 0, g = 230, b = 255 }
        COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b = a.r, a.g, a.b
        COL_ACCENT_GLOW.r, COL_ACCENT_GLOW.g, COL_ACCENT_GLOW.b = a.r, a.g, a.b
        COL_ACCENT_SOFT.r, COL_ACCENT_SOFT.g, COL_ACCENT_SOFT.b = a.r, a.g, a.b

        local nc = ClientConfig.noticeColor or { r = 180, g = 80, b = 255 }
        COL_NOTICE_ACC.r, COL_NOTICE_ACC.g, COL_NOTICE_ACC.b = nc.r, nc.g, nc.b
        COL_NOTICE_GLOW.r, COL_NOTICE_GLOW.g, COL_NOTICE_GLOW.b = nc.r, nc.g, nc.b
    end
    UpdateStaticColorCaches()

    -- Плавный переливающийся кибер-неон (zero allocation)
    local function UpdateNeonShift(now)
        if not ClientConfig.neonShift then return end
        local t = now * 0.85
        local r = math.Clamp(math.floor(135 + 120 * math.sin(t)), 55, 255)
        local g = math.Clamp(math.floor(135 + 120 * math.sin(t + 2.094)), 55, 255)
        local b = math.Clamp(math.floor(135 + 120 * math.sin(t + 4.188)), 55, 255)
        COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b = r, g, b
        COL_ACCENT_GLOW.r, COL_ACCENT_GLOW.g, COL_ACCENT_GLOW.b = r, g, b
        COL_ACCENT_SOFT.r, COL_ACCENT_SOFT.g, COL_ACCENT_SOFT.b = r, g, b
    end

    local function ReadCompressedJSON()
        local byteLen = net.ReadUInt(16)
        if not byteLen or byteLen <= 0 or byteLen > 60000 then return nil end
        local comp = net.ReadData(byteLen)
        local json = util.Decompress(comp)
        if not json then return nil end
        return util.JSONToTable(json)
    end

    net.Receive("DedBoard_SyncConfig", function()
        local tbl = ReadCompressedJSON()
        if type(tbl) == "table" then
            ClientConfig = SanitizeConfig(tbl)
            UpdateStaticColorCaches()
            for _, ent in ipairs(ents.FindByClass("ent_ded_infoboard")) do
                if IsValid(ent) and ent.UpdateBoardBounds then
                    ent:UpdateBoardBounds()
                end
            end
        end
    end)

    net.Receive("DedBoard_SyncTops", function()
        local tbl = ReadCompressedJSON()
        if type(tbl) == "table" then
            ClientTops = {
                points = type(tbl.points) == "table" and tbl.points or {},
                kills = type(tbl.kills) == "table" and tbl.kills or {},
                drops = type(tbl.drops) == "table" and tbl.drops or {},
                hitman = type(tbl.hitman) == "table" and tbl.hitman or {},
                contracts = type(tbl.contracts) == "table" and tbl.contracts or {}
            }
        end
    end)

    local function ExecuteBoardAction(kind, value)
        if kind == "url" then
            local low = string.lower(value or "")
            if string.StartWith(low, "https://") or string.StartWith(low, "http://") then
                gui.OpenURL(value)
                surface.PlaySound("buttons/button14.wav")
            end
            return
        end

        local cmd = string.Trim(tostring(value or ""))
        if cmd == "" then return end

        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        if string.StartWith(string.lower(cmd), "say ") then
            local msg = string.Trim(string.sub(cmd, 5))
            if msg ~= "" then
                RunConsoleCommand("say", msg)
            end
        else
            lp:ConCommand(cmd)
        end
        surface.PlaySound("buttons/button14.wav")
    end

    -- ------------------------------------------------------------------------
    -- 2. ЭНТИТИ 3D2D (ТРОЙНАЯ ОПТИМИЗАЦИЯ: DISTANCE + BACKFACE + FRUSTUM)
    -- ------------------------------------------------------------------------
    local function CursorInRect(x, y, w, h, cx, cy)
        return cx >= x and cx <= (x + w) and cy >= y and cy <= (y + h)
    end

    local lastClickTime = 0

    function ENT:UpdateBoardBounds()
        local sc = ClientConfig.scale or 0.115
        local ho = ClientConfig.heightOffset or 58
        local halfW = (BOARD_W * sc * 0.5) + 22
        local topH = ho + (BOARD_H * sc) + 28
        self:SetRenderBounds(Vector(-halfW, -halfW, -15), Vector(halfW, halfW, topH))
    end

    function ENT:Initialize()
        self.ActiveTab = 1
        self.BtnPage = 1
        self.NextAutoSwitch = CurTime() + (ClientConfig.autoCycleSec or 10)
        self:UpdateBoardBounds()

        net.Start("DedBoard_RequestAll")
        net.SendToServer()
    end

    function ENT:Draw()
        if not ClientConfig.hideModel then
            self:DrawModel()
        end

        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local entPos = self:GetPos()
        local eyePos = lp:EyePos()

        -- 1. Distance Culling (пропадает при отходе)
        local maxDist = ClientConfig.maxDist or 750
        local distSqr = eyePos:DistToSqr(entPos)
        if distSqr > (maxDist * maxDist) then return end

        local scale = ClientConfig.scale or 0.115
        local heightOffset = ClientConfig.heightOffset or 58

        local ang = self:GetAngles()
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)

        local halfWWorld = BOARD_W * scale * 0.5
        local halfHWorld = BOARD_H * scale * 0.5

        local centerPos = entPos + Vector(0, 0, heightOffset + halfHWorld)
        local panelNormal = ang:Up()

        -- 2. Backface Culling (не рисуем со спины)
        local toEye = eyePos - centerPos
        if toEye:Dot(panelNormal) <= 0 then return end

        -- 3. Frustum / Look-at Culling (не нагружает, когда отвернулся)
        local aimVec = lp:GetAimVector()
        local toBoard = centerPos - eyePos
        local toBoardLen = toBoard:Length()
        if toBoardLen > 1 then
            local dot = aimVec:Dot(toBoard / toBoardLen)
            if dot < 0.05 then return end
        end

        local drawPos = centerPos - ang:Forward() * halfWWorld - ang:Right() * halfHWorld

        -- Raycast на комфортной дистанции взаимодействия (<= 380 юнитов)
        local cx, cy = -100, -100
        local isHoveringBoard = false
        if distSqr <= 144400 then
            local hit = util.IntersectRayWithPlane(eyePos, aimVec, drawPos, panelNormal)
            if hit then
                local localPos = WorldToLocal(hit, angle_zero, drawPos, ang)
                cx = localPos.x / scale
                cy = -localPos.y / scale
                if cx >= 0 and cx <= BOARD_W and cy >= 0 and cy <= BOARD_H then
                    isHoveringBoard = true
                end
            end
        end

        local now = CurTime()
        UpdateNeonShift(now)
        local canClick = isHoveringBoard and lp:KeyDown(IN_USE) and (now - lastClickTime > 0.28)

        if ClientConfig.autoCycle and not isHoveringBoard then
            if now >= (self.NextAutoSwitch or 0) then
                self.ActiveTab = (self.ActiveTab or 1) + 1
                if self.ActiveTab > #TABS then self.ActiveTab = 1 end
                self.NextAutoSwitch = now + (ClientConfig.autoCycleSec or 10)
            end
        elseif isHoveringBoard then
            self.NextAutoSwitch = now + (ClientConfig.autoCycleSec or 10)
        end

        local buttons = ClientConfig.buttons or {}
        local totalPages = math.max(1, math.ceil(#buttons / BUTTONS_PER_PAGE))
        if (self.BtnPage or 1) > totalPages then self.BtnPage = totalPages end
        if (self.BtnPage or 1) < 1 then self.BtnPage = 1 end

        cam.Start3D2D(drawPos, ang, scale)
            -- Внешнее неоновое свечение-ореол (притягивает взгляд)
            draw.RoundedBox(16, -6, -6, BOARD_W + 12, BOARD_H + 12, COL_ACCENT_GLOW)
            draw.RoundedBox(12, 0, 0, BOARD_W, BOARD_H, COL_BG)
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawOutlinedRect(0, 0, BOARD_W, BOARD_H, 2)

            -- ШАПКА БОРДА (y = 0..68) + бегущий неоновый блик
            draw.RoundedBoxEx(12, 2, 2, BOARD_W - 4, 66, COL_HEADER, true, true, false, false)
            local shimmerX = ((now * 260) % (BOARD_W + 240)) - 120
            surface.SetDrawColor(COL_SHIMMER)
            surface.DrawRect(math.Clamp(shimmerX, 2, BOARD_W - 82), 2, 80, 64)

            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(2, 66, BOARD_W - 4, 2)

            draw.SimpleText(ClientConfig.title or "", "DedBoard_Title", BOARD_W * 0.5, 25, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local onlineStr = "ОНЛАЙН: " .. player.GetCount() .. " / " .. game.MaxPlayers()
            local subText = onlineStr .. "   |   " .. (ClientConfig.subtitle or "")
            draw.SimpleText(subText, "DedBoard_Sub", BOARD_W * 0.5, 52, COL_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- ================================================================
            -- КОЛОНКА 1 (ЛЕВАЯ): СЕРВИСЫ И ССЫЛКИ (x = 20..400, y = 84..692)
            -- ================================================================
            draw.RoundedBox(8, 20, 84, 380, 608, COL_PANEL)
            draw.RoundedBoxEx(8, 20, 84, 380, 34, COL_PANEL_HEAD, true, true, false, false)
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(20, 117, 380, 2)

            draw.SimpleText("СЕРВИСЫ И ССЫЛКИ", "DedBoard_SecHead", 34, 101, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if totalPages > 1 then
                draw.SimpleText("СТР. " .. self.BtnPage .. "/" .. totalPages, "DedBoard_BtnSmall", 386, 101, COL_TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end

            local startIdx = (self.BtnPage - 1) * BUTTONS_PER_PAGE + 1
            local endIdx = math.min(#buttons, startIdx + BUTTONS_PER_PAGE - 1)
            local by = 128

            for idx = startIdx, endIdx do
                local btn = buttons[idx]
                local hov = CursorInRect(32, by, 356, 56, cx, cy)
                local hasSub = btn.sub and btn.sub ~= ""

                if hov then
                    COL_TMP_GLOW.r = btn.r or 60
                    COL_TMP_GLOW.g = btn.g or 130
                    COL_TMP_GLOW.b = btn.b or 220
                    draw.RoundedBox(8, 29, by - 3, 362, 62, COL_TMP_GLOW)

                    COL_TMP_BTN.r = math.min((btn.r or 60) + 38, 255)
                    COL_TMP_BTN.g = math.min((btn.g or 130) + 38, 255)
                    COL_TMP_BTN.b = math.min((btn.b or 220) + 38, 255)
                    COL_TMP_BTN.a = 248
                    draw.RoundedBox(6, 32, by, 356, 56, COL_TMP_BTN)

                    if canClick then
                        lastClickTime = now
                        canClick = false
                        ExecuteBoardAction(btn.kind, btn.value)
                    end
                else
                    draw.RoundedBox(6, 32, by, 356, 56, COL_BTN_BASE)
                    COL_TMP_BTN.r = btn.r or 60
                    COL_TMP_BTN.g = btn.g or 130
                    COL_TMP_BTN.b = btn.b or 220
                    COL_TMP_BTN.a = 255
                    draw.RoundedBoxEx(6, 32, by, 8, 56, COL_TMP_BTN, true, false, true, false)
                end

                local labelTxt = UTF8Sub(btn.name, 22)
                if hasSub then
                    draw.SimpleText(labelTxt, "DedBoard_Btn", 50, by + 19, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(UTF8Sub(btn.sub, 34), "DedBoard_BtnSub", 50, by + 40, hov and COL_WHITE or COL_TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(labelTxt, "DedBoard_Btn", 50, by + 28, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local tagTxt = (btn.kind == "url") and "[URL]" or "[CMD]"
                draw.SimpleText(tagTxt, "DedBoard_BtnSmall", 378, by + 19, hov and COL_WHITE or COL_TEXT_MUTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

                by = by + 62
            end

            -- Пагинация кнопок (внизу левой колонки)
            if totalPages > 1 then
                local prevHov = CursorInRect(32, 636, 170, 40, cx, cy)
                draw.RoundedBox(6, 32, 636, 170, 40, prevHov and COL_TAB_HOV or COL_TAB_IDLE)
                draw.SimpleText("< НАЗАД", "DedBoard_BtnSmall", 117, 656, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if prevHov and canClick then
                    lastClickTime = now
                    canClick = false
                    self.BtnPage = (self.BtnPage > 1) and (self.BtnPage - 1) or totalPages
                    surface.PlaySound("buttons/blip1.wav")
                end

                local nextHov = CursorInRect(218, 636, 170, 40, cx, cy)
                draw.RoundedBox(6, 218, 636, 170, 40, nextHov and COL_TAB_HOV or COL_TAB_IDLE)
                draw.SimpleText("ВПЕРЕД >", "DedBoard_BtnSmall", 303, 656, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if nextHov and canClick then
                    lastClickTime = now
                    canClick = false
                    self.BtnPage = (self.BtnPage < totalPages) and (self.BtnPage + 1) or 1
                    surface.PlaySound("buttons/blip1.wav")
                end
            else
                draw.SimpleText("Конструктор борда: !борд в чат", "DedBoard_BtnSmall", 210, 658, COL_TEXT_MUTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            -- ================================================================
            -- КОЛОНКА 2 (ЦЕНТР): ВСЕ 5 ТОПОВ СЕРВЕРА (x = 416..944, y = 84..692)
            -- ================================================================
            draw.RoundedBox(8, 416, 84, 528, 608, COL_PANEL)
            draw.RoundedBoxEx(8, 416, 84, 528, 34, COL_PANEL_HEAD, true, true, false, false)
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(416, 117, 528, 2)

            local curTab = TABS[self.ActiveTab or 1] or TABS[1]
            draw.SimpleText(curTab.title, "DedBoard_SecHead", 430, 101, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(ClientConfig.autoCycle and "[АВТО]" or "[РУЧН]", "DedBoard_BtnSmall", 930, 101, COL_TEXT_MUTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- 5 вкладок топов (x = 428..932, 5 * 96 + 4 * 6 = 504)
            local tabX = 428
            for ti = 1, #TABS do
                local t = TABS[ti]
                local isAct = (self.ActiveTab == ti)
                local tHov = CursorInRect(tabX, 126, 96, 36, cx, cy)

                if isAct then
                    draw.RoundedBox(6, tabX, 126, 96, 36, COL_ACCENT)
                else
                    draw.RoundedBox(6, tabX, 126, 96, 36, tHov and COL_TAB_HOV or COL_TAB_IDLE)
                end

                draw.SimpleText(t.short, "DedBoard_Tab", tabX + 48, 144, isAct and COL_BG or COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if tHov and canClick then
                    lastClickTime = now
                    canClick = false
                    self.ActiveTab = ti
                    self.NextAutoSwitch = now + (ClientConfig.autoCycleSec or 10)
                    surface.PlaySound("buttons/blip1.wav")
                end

                tabX = tabX + 102
            end

            -- Заголовки таблицы (y = 172..198)
            draw.SimpleText("#", "DedBoard_BtnSmall", 442, 184, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("ИГРОК", "DedBoard_BtnSmall", 484, 184, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(curTab.metric, "DedBoard_BtnSmall", 922, 184, COL_TEXT_MUTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            surface.SetDrawColor(COL_BORDER_DIM)
            surface.DrawRect(428, 198, 504, 1)

            -- 10 строк рейтинга (y = 206..670)
            local rows = ClientTops[curTab.id] or {}
            local ry = 206
            for i = 1, 10 do
                local d = rows[i]
                draw.RoundedBox(5, 428, ry, 504, 41, (i % 2 == 1) and COL_ROW_A or COL_ROW_B)

                local rankCol = COL_TEXT_DIM
                if i == 1 then
                    rankCol = COL_GOLD
                    draw.RoundedBoxEx(5, 428, ry, 6, 41, COL_GOLD, true, false, true, false)
                elseif i == 2 then
                    rankCol = COL_SILVER
                    draw.RoundedBoxEx(5, 428, ry, 6, 41, COL_SILVER, true, false, true, false)
                elseif i == 3 then
                    rankCol = COL_BRONZE
                    draw.RoundedBoxEx(5, 428, ry, 6, 41, COL_BRONZE, true, false, true, false)
                end

                draw.SimpleText(i .. ".", "DedBoard_RowBold", 444, ry + 20, rankCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                if d then
                    local nick = UTF8Sub(d.n or "Unknown", 20)
                    local valStr = string.Comma(math.floor(SafeNum(d.v, 0, 0)))
                    if curTab.id == "points" or curTab.id == "contracts" then
                        valStr = valStr .. " PTS"
                    end
                    draw.SimpleText(nick, "DedBoard_Row", 484, ry + 20, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(valStr, "DedBoard_RowBold", 920, ry + 20, (i <= 3) and rankCol or COL_ACCENT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText("---", "DedBoard_Row", 484, ry + 20, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText("0", "DedBoard_Row", 920, ry + 20, COL_TEXT_MUTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end

                ry = ry + 47
            end

            -- ================================================================
            -- КОЛОНКА 3 (ПРАВАЯ): НАИГРОВКА + ОБЪЯВЛЕНИЕ + КВЕСТЫ + ПРАВИЛА
            -- x = 960..1340, y = 84..692
            -- ================================================================

            -- Карточка 1: Наигровка часов (y = 84..228, h = 144)
            draw.RoundedBox(8, 960, 84, 380, 144, COL_PANEL)
            draw.RoundedBoxEx(8, 960, 84, 380, 32, COL_PANEL_HEAD, true, true, false, false)
            surface.SetDrawColor(COL_GOLD)
            surface.DrawRect(960, 115, 380, 2)
            draw.SimpleText("НАИГРОВКА ЧАСОВ", "DedBoard_SecHead", 974, 100, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local hLines = ClientConfig.hoursLines or {}
            local hy = 126
            for i = 1, math.min(4, #hLines) do
                draw.RoundedBox(3, 974, hy + 4, 6, 14, COL_GOLD)
                draw.SimpleText(UTF8Sub(hLines[i], 30), "DedBoard_Row", 988, hy + 11, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                hy = hy + 24
            end

            -- Карточка 2: Свободный текстовый блок / Объявления (y = 240..384, h = 144)
            draw.RoundedBox(8, 958, 238, 384, 148, COL_NOTICE_GLOW)
            draw.RoundedBox(8, 960, 240, 380, 144, COL_PANEL)
            draw.RoundedBoxEx(8, 960, 240, 380, 32, COL_PANEL_HEAD, true, true, false, false)
            surface.SetDrawColor(COL_NOTICE_ACC)
            surface.DrawRect(960, 271, 380, 2)
            draw.SimpleText(UTF8Sub(ClientConfig.noticeTitle or "ОБЪЯВЛЕНИЯ", 28), "DedBoard_SecHead", 974, 256, COL_NOTICE_ACC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local nLines = ClientConfig.noticeLines or {}
            local ny = 282
            for i = 1, math.min(4, #nLines) do
                draw.SimpleText(UTF8Sub(nLines[i], 38), "DedBoard_NoticeTxt", 974, ny + 10, COL_TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ny = ny + 23
            end

            -- Карточка 3: Задания и Контракты (y = 396..568, h = 172)
            draw.RoundedBox(8, 960, 396, 380, 172, COL_PANEL)
            draw.RoundedBoxEx(8, 960, 396, 380, 32, COL_PANEL_HEAD, true, true, false, false)
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(960, 427, 380, 2)
            draw.SimpleText("ЗАДАНИЯ И КОНТРАКТЫ", "DedBoard_SecHead", 974, 412, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- Кнопка Информатора / Хитмана (y = 436..494, h = 58)
            local hitHov = CursorInRect(972, 436, 356, 58, cx, cy)
            draw.RoundedBox(7, 972, 436, 356, 58, hitHov and COL_HITMAN_HOV or COL_HITMAN_BG)
            draw.RoundedBoxEx(7, 972, 436, 8, 58, COL_RED, true, false, true, false)
            draw.SimpleText("ИНФОРМАТОР (ХИТМАН)", "DedBoard_Btn", 990, 455, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local cCount = #(ClientTops.contracts or {})
            draw.SimpleText("Заказы на игроков (Активно: " .. cCount .. ")", "DedBoard_BtnSub", 990, 477, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if hitHov and canClick then
                lastClickTime = now
                canClick = false
                net.Start("DedBoard_OpenHitman")
                net.SendToServer()
                surface.PlaySound("buttons/button14.wav")
            end

            -- Кнопка Теневого Контракта (y = 502..560, h = 58)
            local drHov = CursorInRect(972, 502, 356, 58, cx, cy)
            draw.RoundedBox(7, 972, 502, 356, 58, drHov and COL_DR_HOV or COL_DR_BG)
            draw.RoundedBoxEx(7, 972, 502, 8, 58, COL_CYAN, true, false, true, false)
            draw.SimpleText("ТЕНЕВОЙ КОНТРАКТ", "DedBoard_Btn", 990, 521, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local myDRKills = lp:GetNWInt("dr_quest_kills", -1)
            local myDRTier = lp:GetNWInt("dr_quest_tier", 1)
            local drSub = "Зачистка NPC (" .. string.Comma(GetLiveDarkroomReward(1)) .. " - " .. string.Comma(GetLiveDarkroomReward(4)) .. " PTS)"
            if myDRKills >= 0 and QUEST_TIERS[myDRTier] then
                drSub = "Активен: " .. myDRKills .. " / " .. QUEST_TIERS[myDRTier].kills .. " целей  [E]"
            end
            draw.SimpleText(drSub, "DedBoard_BtnSub", 990, 543, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if drHov and canClick then
                lastClickTime = now
                canClick = false
                net.Start("DedBoard_OpenDarkroom")
                net.SendToServer()
                surface.PlaySound("buttons/button14.wav")
            end

            -- Карточка 4: Пульсирующая кнопка Правил (y = 580..692, h = 112)
            local pulse = (math.sin(now * 4.5) + 1) * 0.5
            local rulesHov = CursorInRect(960, 580, 380, 112, cx, cy)

            local glowPad = math.floor(3 + 6 * pulse)
            COL_PULSE_GLOW.a = math.floor(24 + 50 * pulse)
            draw.RoundedBox(10, 960 - glowPad, 580 - glowPad, 380 + glowPad * 2, 112 + glowPad * 2, COL_PULSE_GLOW)

            if rulesHov then
                COL_PULSE_BG.r, COL_PULSE_BG.g, COL_PULSE_BG.b = 248, 52, 58
                COL_PULSE_SUB.a = 255
                if canClick then
                    lastClickTime = now
                    canClick = false
                    ExecuteBoardAction("cmd", ClientConfig.rulesCmd or "say !правила")
                end
            else
                COL_PULSE_BG.r = math.floor(158 + 70 * pulse)
                COL_PULSE_BG.g = 28
                COL_PULSE_BG.b = 38
                COL_PULSE_SUB.a = math.floor(135 + 120 * pulse)
            end

            draw.RoundedBox(8, 960, 580, 380, 112, COL_PULSE_BG)
            draw.SimpleText(ClientConfig.rulesTitle or "ПРАВИЛА СЕРВЕРА", "DedBoard_RulesTitle", 1150, 622, rulesHov and COL_GOLD or COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(ClientConfig.rulesSub or ">> НАЖМИ [E], ЧТОБЫ ОТКРЫТЬ <<", "DedBoard_RulesSub", 1150, 658, rulesHov and COL_GOLD or COL_PULSE_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Нижняя строка-подсказка (y = 696..718)
            draw.SimpleText("СЕРВЕР «ДЕДУШКА | ПЕСОЧНИЦА»", "DedBoard_BtnSmall", 24, 706, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Управление: наведите прицел + [E]", "DedBoard_BtnSmall", BOARD_W - 24, 706, COL_TEXT_MUTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- Четкий неоновый курсор на борде для точного клика [E]
            if isHoveringBoard then
                surface.SetDrawColor(COL_ACCENT)
                surface.DrawOutlinedRect(cx - 9, cy - 9, 18, 18, 2)
                surface.SetDrawColor(COL_WHITE)
                surface.DrawRect(cx - 3, cy - 3, 6, 6)
            end
        cam.End3D2D()
    end

    -- ------------------------------------------------------------------------
    -- 3. ОБЩИЕ ХЕЛПЕРЫ НЕОНОВОГО VGUI
    -- ------------------------------------------------------------------------
    local function CreateNeonWindow(w, h, title, refKey)
        if _G[refKey] and IsValid(_G[refKey]) then
            _G[refKey]:Remove()
        end

        local frame = vgui.Create("DFrame")
        _G[refKey] = frame
        frame:SetSize(w, h)
        frame:Center()
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:MakePopup()
        frame:SetAlpha(0)
        frame:AlphaTo(255, 0.15, 0)

        frame.Paint = function(s, pw, ph)
            UpdateNeonShift(CurTime())
            draw.RoundedBox(10, 0, 0, pw, ph, COL_BG)
            draw.RoundedBoxEx(10, 0, 0, pw, 44, COL_HEADER, true, true, false, false)
            surface.SetDrawColor(COL_ACCENT)
            surface.DrawRect(0, 43, pw, 2)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)
            draw.SimpleText(title, "DedBoard_UI_Title", 16, 22, COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeBtn = vgui.Create("DButton", frame)
        closeBtn:SetSize(44, 43)
        closeBtn:SetPos(w - 44, 0)
        closeBtn:SetText("X")
        closeBtn:SetFont("DedBoard_UI_Head")
        closeBtn:SetTextColor(COL_WHITE)
        closeBtn.Paint = function(s, pw, ph)
            if s:IsHovered() then
                draw.RoundedBoxEx(10, 0, 0, pw, ph, COL_RED, false, true, false, false)
            end
        end
        closeBtn.DoClick = function()
            if IsValid(frame) then frame:Close() end
        end

        return frame
    end

    local function StyleNeonButton(btn, colIdle, colHover)
        btn:SetFont("DedBoard_UI_Btn")
        btn:SetTextColor(COL_WHITE)
        btn.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, s:IsHovered() and colHover or colIdle)
        end
    end

    local function StyleTextEntry(entry)
        entry:SetFont("DedBoard_UI_Text")
        entry:SetTextColor(COL_WHITE)
        entry:SetCursorColor(COL_CYAN)
        entry:SetHighlightColor(COL_SELECT_BG)
        entry:SetEditable(true)
        entry:SetEnabled(true)
        if entry.SetAllowNonAsciiCharacters then
            entry:SetAllowNonAsciiCharacters(true)
        end
        entry.Paint = function(s, pw, ph)
            draw.RoundedBox(5, 0, 0, pw, ph, COL_PANEL)
            surface.SetDrawColor(s:HasFocus() and COL_ACCENT or COL_BORDER_DIM)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)
            s:DrawTextEntryText(COL_WHITE, COL_SELECT_BG, COL_CYAN)
            if s:GetValue() == "" and s.Placeholder then
                draw.SimpleText(s.Placeholder, "DedBoard_UI_Small", 8, 16, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- ------------------------------------------------------------------------
    -- 4. VGUI КОНСТРУКТОР БОРДА (!борд)
    -- ------------------------------------------------------------------------
    local COLOR_PRESETS = {
        { name = "Неон Циан",  r = 0,   g = 230, b = 255 },
        { name = "Золото",     r = 255, g = 175, b = 0 },
        { name = "Неон Лайм",  r = 46,  g = 204, b = 113 },
        { name = "Алый",       r = 235, g = 45,  b = 75 },
        { name = "Электро",    r = 65,  g = 145, b = 235 },
        { name = "Фиолет",     r = 165, g = 85,  b = 245 },
        { name = "Discord",    r = 114, g = 137, b = 218 },
        { name = "Маджента",   r = 235, g = 55,  b = 185 }
    }

    local function OpenBoardEditor(cfgData)
        local draft = SanitizeConfig(cfgData)
        local frame = CreateNeonWindow(940, 680, "КОНСТРУКТОР ИНФО-БОРДА (!борд)", "_DedBoardEditorFrame")

        local tabBar = vgui.Create("DPanel", frame)
        tabBar:SetPos(14, 54)
        tabBar:SetSize(912, 38)
        tabBar.Paint = function() end

        local contentArea = vgui.Create("DPanel", frame)
        contentArea:SetPos(14, 100)
        contentArea:SetSize(912, 514)
        contentArea.Paint = function(s, pw, ph)
            draw.RoundedBox(8, 0, 0, pw, ph, COL_PANEL)
        end

        local pages = {}
        local activePage = 1
        local tabNames = {
            "1. Кнопки и ссылки",
            "2. Тексты и Объявления",
            "3. Неон и Оптимизация"
        }

        local function SwitchPage(idx)
            activePage = idx
            for i, pnl in ipairs(pages) do
                if IsValid(pnl) then pnl:SetVisible(i == idx) end
            end
        end

        for i, tName in ipairs(tabNames) do
            local tb = vgui.Create("DButton", tabBar)
            tb:SetPos((i - 1) * 308, 0)
            tb:SetSize(296, 38)
            tb:SetText(tName)
            tb:SetFont("DedBoard_UI_Btn")
            tb.Paint = function(s, pw, ph)
                local isAct = (activePage == i)
                draw.RoundedBox(6, 0, 0, pw, ph, isAct and COL_ACCENT or (s:IsHovered() and COL_TAB_HOV or COL_TAB_IDLE))
                s:SetTextColor(isAct and COL_BG or COL_WHITE)
            end
            tb.DoClick = function() SwitchPage(i) end

            local p = vgui.Create("DPanel", contentArea)
            p:Dock(FILL)
            p:DockPadding(12, 12, 12, 12)
            p.Paint = function() end
            p:SetVisible(i == 1)
            pages[i] = p
        end

        -- === ВКЛАДКА 1: КНОПКИ, ПОДПИСИ, ССЫЛКИ И ЦВЕТА ===
        local p1 = pages[1]
        local selectedIdx = 1

        local leftListPanel = vgui.Create("DPanel", p1)
        leftListPanel:SetPos(12, 12)
        leftListPanel:SetSize(390, 490)
        leftListPanel.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, COL_BG)
        end

        local btnScroll = vgui.Create("DScrollPanel", leftListPanel)
        btnScroll:SetPos(8, 8)
        btnScroll:SetSize(374, 430)

        local rightEditPanel = vgui.Create("DPanel", p1)
        rightEditPanel:SetPos(414, 12)
        rightEditPanel:SetSize(486, 490)
        rightEditPanel.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, COL_BG)
        end

        local lblName = vgui.Create("DLabel", rightEditPanel)
        lblName:SetPos(14, 10)
        lblName:SetSize(220, 18)
        lblName:SetFont("DedBoard_UI_Small")
        lblName:SetTextColor(COL_TEXT_DIM)
        lblName:SetText("Название кнопки:")

        local inpName = vgui.Create("DTextEntry", rightEditPanel)
        inpName:SetPos(14, 30)
        inpName:SetSize(222, 32)
        inpName.Placeholder = "Например: Наш Telegram"
        StyleTextEntry(inpName)

        local lblSub = vgui.Create("DLabel", rightEditPanel)
        lblSub:SetPos(246, 10)
        lblSub:SetSize(226, 18)
        lblSub:SetFont("DedBoard_UI_Small")
        lblSub:SetTextColor(COL_TEXT_DIM)
        lblSub:SetText("Подпись под названием (опц.):")

        local inpBtnSub = vgui.Create("DTextEntry", rightEditPanel)
        inpBtnSub:SetPos(246, 30)
        inpBtnSub:SetSize(226, 32)
        inpBtnSub.Placeholder = "Краткое описание кнопки"
        StyleTextEntry(inpBtnSub)

        local lblKind = vgui.Create("DLabel", rightEditPanel)
        lblKind:SetPos(14, 70)
        lblKind:SetSize(180, 18)
        lblKind:SetFont("DedBoard_UI_Small")
        lblKind:SetTextColor(COL_TEXT_DIM)
        lblKind:SetText("Тип действия:")

        local comboKind = vgui.Create("DComboBox", rightEditPanel)
        comboKind:SetPos(14, 90)
        comboKind:SetSize(185, 32)
        comboKind:SetFont("DedBoard_UI_Text")
        comboKind:AddChoice("Команда (Чат/Консоль)", "cmd")
        comboKind:AddChoice("Ссылка (URL)", "url")

        local lblVal = vgui.Create("DLabel", rightEditPanel)
        lblVal:SetPos(208, 70)
        lblVal:SetSize(264, 18)
        lblVal:SetFont("DedBoard_UI_Small")
        lblVal:SetTextColor(COL_TEXT_DIM)
        lblVal:SetText("Ссылка (https://...) или команда:")

        local inpVal = vgui.Create("DTextEntry", rightEditPanel)
        inpVal:SetPos(208, 90)
        inpVal:SetSize(264, 32)
        inpVal.Placeholder = "https://... или say !shop"
        StyleTextEntry(inpVal)

        local lblColor = vgui.Create("DLabel", rightEditPanel)
        lblColor:SetPos(14, 132)
        lblColor:SetSize(458, 18)
        lblColor:SetFont("DedBoard_UI_Small")
        lblColor:SetTextColor(COL_TEXT_DIM)
        lblColor:SetText("Цвет кнопки (палитра или неоновые пресеты):")

        local mixer = vgui.Create("DColorMixer", rightEditPanel)
        mixer:SetPos(14, 154)
        mixer:SetSize(458, 210)
        mixer:SetPalette(false)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local presetX = 14
        for _, pr in ipairs(COLOR_PRESETS) do
            local pb = vgui.Create("DButton", rightEditPanel)
            pb:SetPos(presetX, 374)
            pb:SetSize(52, 28)
            pb:SetText("")
            pb:SetTooltip(pr.name)
            local pCol = Color(pr.r, pr.g, pr.b)
            pb.Paint = function(s, pw, ph)
                draw.RoundedBox(4, 0, 0, pw, ph, pCol)
                if s:IsHovered() then
                    surface.SetDrawColor(COL_WHITE)
                    surface.DrawOutlinedRect(0, 0, pw, ph, 2)
                end
            end
            pb.DoClick = function() mixer:SetColor(pCol) end
            presetX = presetX + 58
        end

        local RebuildButtonList

        local function LoadSelectedToEditor()
            local b = draft.buttons[selectedIdx]
            if not b then return end
            inpName:SetValue(b.name or "")
            inpBtnSub:SetValue(b.sub or "")
            inpVal:SetValue(b.value or "")
            if b.kind == "url" then
                comboKind:ChooseOptionID(2)
            else
                comboKind:ChooseOptionID(1)
            end
            mixer:SetColor(Color(b.r or 60, b.g or 130, b.b or 220))
        end

        local function ApplyEditorToSelected()
            local b = draft.buttons[selectedIdx]
            if not b then return end
            local n = string.Trim(inpName:GetValue() or "")
            local v = string.Trim(inpVal:GetValue() or "")
            if n == "" or v == "" then return end
            local _, kindData = comboKind:GetSelected()
            local c = mixer:GetColor()
            b.name = n
            b.sub = string.Trim(inpBtnSub:GetValue() or "")
            b.kind = (kindData == "url") and "url" or "cmd"
            b.value = v
            b.r, b.g, b.b = c.r, c.g, c.b
            RebuildButtonList()
        end

        RebuildButtonList = function()
            btnScroll:Clear()
            for idx, b in ipairs(draft.buttons) do
                local item = btnScroll:Add("DButton")
                item:Dock(TOP)
                item:SetTall(44)
                item:DockMargin(0, 0, 0, 5)
                item:SetText("")
                local bCol = Color(b.r or 60, b.g or 130, b.b or 220)
                item.Paint = function(s, pw, ph)
                    local isSel = (idx == selectedIdx)
                    draw.RoundedBox(5, 0, 0, pw, ph, isSel and COL_TAB_HOV or (s:IsHovered() and COL_BTN_HOV or COL_PANEL))
                    draw.RoundedBoxEx(5, 0, 0, 10, ph, bCol, true, false, true, false)
                    if isSel then
                        surface.SetDrawColor(COL_ACCENT)
                        surface.DrawOutlinedRect(0, 0, pw, ph, 1)
                    end
                    draw.SimpleText(idx .. ". " .. UTF8Sub(b.name, 22), "DedBoard_UI_Text", 18, 14, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    local subPreview = (b.sub and b.sub ~= "") and UTF8Sub(b.sub, 30) or UTF8Sub(b.value, 30)
                    draw.SimpleText(subPreview, "DedBoard_UI_Small", 18, 32, COL_TEXT_MUTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(b.kind == "url" and "[URL]" or "[CMD]", "DedBoard_UI_Small", pw - 10, 14, COL_TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                item.DoClick = function()
                    selectedIdx = idx
                    LoadSelectedToEditor()
                end
            end
        end

        local btnAdd = vgui.Create("DButton", leftListPanel)
        btnAdd:SetPos(8, 446)
        btnAdd:SetSize(134, 36)
        btnAdd:SetText("+ ДОБАВИТЬ")
        StyleNeonButton(btnAdd, COL_GREEN_DARK, COL_GREEN)
        btnAdd.DoClick = function()
            if #draft.buttons >= MAX_BUTTONS then return end
            draft.buttons[#draft.buttons + 1] = {
                name = "Новая ссылка",
                sub = "Подпись к кнопке",
                kind = "url",
                value = "https://example.com",
                r = 0, g = 210, b = 255
            }
            selectedIdx = #draft.buttons
            RebuildButtonList()
            LoadSelectedToEditor()
        end

        local btnUp = vgui.Create("DButton", leftListPanel)
        btnUp:SetPos(148, 446)
        btnUp:SetSize(74, 36)
        btnUp:SetText("ВВЕРХ")
        StyleNeonButton(btnUp, COL_TAB_IDLE, COL_TAB_HOV)
        btnUp.DoClick = function()
            if selectedIdx > 1 then
                draft.buttons[selectedIdx], draft.buttons[selectedIdx - 1] = draft.buttons[selectedIdx - 1], draft.buttons[selectedIdx]
                selectedIdx = selectedIdx - 1
                RebuildButtonList()
            end
        end

        local btnDown = vgui.Create("DButton", leftListPanel)
        btnDown:SetPos(228, 446)
        btnDown:SetSize(74, 36)
        btnDown:SetText("ВНИЗ")
        StyleNeonButton(btnDown, COL_TAB_IDLE, COL_TAB_HOV)
        btnDown.DoClick = function()
            if selectedIdx < #draft.buttons then
                draft.buttons[selectedIdx], draft.buttons[selectedIdx + 1] = draft.buttons[selectedIdx + 1], draft.buttons[selectedIdx]
                selectedIdx = selectedIdx + 1
                RebuildButtonList()
            end
        end

        local btnDel = vgui.Create("DButton", leftListPanel)
        btnDel:SetPos(308, 446)
        btnDel:SetSize(74, 36)
        btnDel:SetText("УДАЛ.")
        StyleNeonButton(btnDel, COL_RED_DARK, COL_RED)
        btnDel.DoClick = function()
            if #draft.buttons <= 1 then return end
            table.remove(draft.buttons, selectedIdx)
            selectedIdx = math.Clamp(selectedIdx, 1, #draft.buttons)
            RebuildButtonList()
            LoadSelectedToEditor()
        end

        local btnApplyItem = vgui.Create("DButton", rightEditPanel)
        btnApplyItem:SetPos(14, 418)
        btnApplyItem:SetSize(458, 56)
        btnApplyItem:SetText("ПРИМЕНИТЬ ИЗМЕНЕНИЯ К ВЫБРАННОЙ КНОПКЕ")
        StyleNeonButton(btnApplyItem, COL_DR_BG, COL_DR_HOV)
        btnApplyItem.DoClick = ApplyEditorToSelected

        RebuildButtonList()
        LoadSelectedToEditor()

        -- === ВКЛАДКА 2: СВОБОДНЫЕ ТЕКСТОВЫЕ ПОЛЯ, ОБЪЯВЛЕНИЯ И НАИГРОВКА ===
        local p2 = pages[2]

        local function AddLabeledInput(parent, x, y, w, labelText, initialVal, multiline, h)
            local lb = vgui.Create("DLabel", parent)
            lb:SetPos(x, y)
            lb:SetSize(w, 18)
            lb:SetFont("DedBoard_UI_Small")
            lb:SetTextColor(COL_TEXT_DIM)
            lb:SetText(labelText)

            local inp = vgui.Create("DTextEntry", parent)
            inp:SetPos(x, y + 20)
            inp:SetSize(w, h or 32)
            inp:SetMultiline(multiline == true)
            inp:SetValue(initialVal or "")
            StyleTextEntry(inp)
            return inp
        end

        local inpTitle = AddLabeledInput(p2, 14, 8, 860, "Главный заголовок борда:", draft.title, false, 32)
        local inpSub = AddLabeledInput(p2, 14, 66, 860, "Подзаголовок (строка подсказки в шапке):", draft.subtitle, false, 32)
        local inpRulesTitle = AddLabeledInput(p2, 14, 124, 420, "Текст кнопки правил:", draft.rulesTitle, false, 32)
        local inpRulesCmd = AddLabeledInput(p2, 454, 124, 420, "Команда кнопки правил:", draft.rulesCmd, false, 32)

        local inpHours = AddLabeledInput(p2, 14, 186, 420, "Блок «Наигровка часов» (каждый ранг с новой строки):", table.concat(draft.hoursLines or {}, "\n"), true, 130)

        local inpNoticeTitle = AddLabeledInput(p2, 454, 186, 420, "Заголовок свободного поля (Объявления / Новости):", draft.noticeTitle, false, 32)
        local inpNoticeLines = AddLabeledInput(p2, 454, 244, 420, "Текст свободного поля (выделяй и пиши до 4 строк):", table.concat(draft.noticeLines or {}, "\n"), true, 120)

        local lblNoticeCol = vgui.Create("DLabel", p2)
        lblNoticeCol:SetPos(14, 344)
        lblNoticeCol:SetSize(420, 18)
        lblNoticeCol:SetFont("DedBoard_UI_Small")
        lblNoticeCol:SetTextColor(COL_TEXT_DIM)
        lblNoticeCol:SetText("Цвет неоновой подсветки блока «Объявления»:")

        local noticeMixer = vgui.Create("DColorMixer", p2)
        noticeMixer:SetPos(14, 366)
        noticeMixer:SetSize(420, 122)
        noticeMixer:SetPalette(false)
        noticeMixer:SetAlphaBar(false)
        noticeMixer:SetWangs(true)
        noticeMixer:SetColor(Color(draft.noticeColor.r, draft.noticeColor.g, draft.noticeColor.b))

        -- === ВКЛАДКА 3: НЕОНОВЫЙ ПЕРЕЛИВ И ОПТИМИЗАЦИЯ ===
        local p3 = pages[3]

        local function AddSlider(parent, x, y, w, label, minV, maxV, dec, val, onChg)
            local sl = vgui.Create("DNumSlider", parent)
            sl:SetPos(x, y)
            sl:SetSize(w, 36)
            sl:SetText(label)
            sl:SetMin(minV)
            sl:SetMax(maxV)
            sl:SetDecimals(dec)
            sl:SetValue(val)
            sl.Label:SetFont("DedBoard_UI_Text")
            sl.Label:SetTextColor(COL_WHITE)
            sl.OnValueChanged = function(_, v) onChg(v) end
            return sl
        end

        AddSlider(p3, 16, 14, 430, "Дистанция видимости (юниты)", 250, 1800, 0, draft.maxDist, function(v)
            draft.maxDist = math.floor(v)
        end)

        AddSlider(p3, 16, 60, 430, "Масштаб 3D2D панели", 0.05, 0.22, 3, draft.scale, function(v)
            draft.scale = math.Round(v, 3)
        end)

        AddSlider(p3, 16, 106, 430, "Высота над базой (юниты)", 15, 180, 0, draft.heightOffset, function(v)
            draft.heightOffset = math.floor(v)
        end)

        AddSlider(p3, 16, 152, 430, "Интервал авто-вкладок (сек)", 3, 60, 0, draft.autoCycleSec, function(v)
            draft.autoCycleSec = math.floor(v)
        end)

        local chkNeon = vgui.Create("DCheckBoxLabel", p3)
        chkNeon:SetPos(16, 206)
        chkNeon:SetText("Плавный неоновый перелив рамки и акцентов")
        chkNeon:SetFont("DedBoard_UI_Text")
        chkNeon:SetTextColor(COL_CYAN)
        chkNeon:SetValue(draft.neonShift and 1 or 0)
        chkNeon:SizeToContents()
        chkNeon.OnChange = function(_, val) draft.neonShift = val end

        local chkAuto = vgui.Create("DCheckBoxLabel", p3)
        chkAuto:SetPos(16, 240)
        chkAuto:SetText("Автоматически переключать все 5 вкладок топов")
        chkAuto:SetFont("DedBoard_UI_Text")
        chkAuto:SetTextColor(COL_WHITE)
        chkAuto:SetValue(draft.autoCycle and 1 or 0)
        chkAuto:SizeToContents()
        chkAuto.OnChange = function(_, val) draft.autoCycle = val end

        local chkHide = vgui.Create("DCheckBoxLabel", p3)
        chkHide:SetPos(16, 274)
        chkHide:SetText("Скрыть модель-основу (парящий голографический борд)")
        chkHide:SetFont("DedBoard_UI_Text")
        chkHide:SetTextColor(COL_WHITE)
        chkHide:SetValue(draft.hideModel and 1 or 0)
        chkHide:SizeToContents()
        chkHide.OnChange = function(_, val) draft.hideModel = val end

        local lblAcc = vgui.Create("DLabel", p3)
        lblAcc:SetPos(475, 14)
        lblAcc:SetSize(400, 22)
        lblAcc:SetFont("DedBoard_UI_Text")
        lblAcc:SetTextColor(COL_WHITE)
        lblAcc:SetText("Статичный цвет неона (если перелив выключен):")

        local accMixer = vgui.Create("DColorMixer", p3)
        accMixer:SetPos(475, 42)
        accMixer:SetSize(400, 230)
        accMixer:SetPalette(false)
        accMixer:SetAlphaBar(false)
        accMixer:SetWangs(true)
        accMixer:SetColor(Color(draft.accent.r, draft.accent.g, draft.accent.b))

        local btnPerma = vgui.Create("DButton", p3)
        btnPerma:SetPos(16, 355)
        btnPerma:SetSize(430, 52)
        btnPerma:SetText("СОХРАНИТЬ ПОЗИЦИИ БОРДОВ НА КАРТЕ (PERMA)")
        StyleNeonButton(btnPerma, COL_DR_BG, COL_DR_HOV)
        btnPerma.DoClick = function()
            net.Start("DedBoard_SaveSpawns")
            net.SendToServer()
            surface.PlaySound("buttons/button14.wav")
        end

        local btnReset = vgui.Create("DButton", p3)
        btnReset:SetPos(475, 355)
        btnReset:SetSize(400, 52)
        btnReset:SetText("СБРОСИТЬ ВСЕ НАСТРОЙКИ ПО УМОЛЧАНИЮ")
        StyleNeonButton(btnReset, COL_RED_DARK, COL_RED)
        btnReset.DoClick = function()
            net.Start("DedBoard_ResetConfig")
            net.SendToServer()
            frame:Close()
        end

        -- НИЖНЯЯ КНОПКА СОХРАНЕНИЯ
        local btnSaveAll = vgui.Create("DButton", frame)
        btnSaveAll:SetPos(14, 624)
        btnSaveAll:SetSize(912, 44)
        btnSaveAll:SetText("СОХРАНИТЬ И ПРИМЕНИТЬ НА ВСЕХ БОРДАХ В РЕАЛЬНОМ ВРЕМЕНИ")
        StyleNeonButton(btnSaveAll, COL_GREEN_DARK, COL_GREEN)
        btnSaveAll.DoClick = function()
            ApplyEditorToSelected()

            draft.title = inpTitle:GetValue()
            draft.subtitle = inpSub:GetValue()
            draft.rulesTitle = inpRulesTitle:GetValue()
            draft.rulesCmd = inpRulesCmd:GetValue()
            draft.noticeTitle = inpNoticeTitle:GetValue()

            local hLines = {}
            for line in string.gmatch(inpHours:GetValue() or "", "[^\r\n]+") do
                local tr = string.Trim(line)
                if tr ~= "" then hLines[#hLines + 1] = tr end
            end
            draft.hoursLines = hLines

            local nLines = {}
            for line in string.gmatch(inpNoticeLines:GetValue() or "", "[^\r\n]+") do
                local tr = string.Trim(line)
                if tr ~= "" then nLines[#nLines + 1] = tr end
            end
            draft.noticeLines = nLines

            local ac = accMixer:GetColor()
            draft.accent = { r = ac.r, g = ac.g, b = ac.b }

            local nc = noticeMixer:GetColor()
            draft.noticeColor = { r = nc.r, g = nc.g, b = nc.b }

            local clean = SanitizeConfig(draft)
            local json = util.TableToJSON(clean, false)
            local comp = util.Compress(json or "")
            if comp and #comp <= 60000 then
                net.Start("DedBoard_SaveConfig")
                net.WriteUInt(#comp, 16)
                net.WriteData(comp, #comp)
                net.SendToServer()
                surface.PlaySound("garrysmod/save_load1.wav")
                frame:Close()
            end
        end
    end

    net.Receive("DedBoard_OpenEditor", function()
        local tbl = ReadCompressedJSON()
        OpenBoardEditor(tbl or ClientConfig)
    end)

    -- ------------------------------------------------------------------------
    -- 5. VGUI МЕНЮ ИНФОРМАТОРА (ХИТМАН)
    -- ------------------------------------------------------------------------
    local function StyleNeonListView(lv)
        lv.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, COL_PANEL)
        end
        for _, col in pairs(lv.Columns) do
            col.Header:SetFont("DedBoard_UI_Small")
            col.Header:SetTextColor(COL_ACCENT)
            col.Header.Paint = function(s, pw, ph)
                draw.RoundedBox(0, 0, 0, pw, ph, COL_PANEL_HEAD)
            end
        end
        local oldAdd = lv.AddLine
        lv.AddLine = function(s, ...)
            local line = oldAdd(s, ...)
            for i, lbl in pairs(line.Columns) do
                lbl:SetFont("DedBoard_UI_Text")
                lbl:SetTextColor(i == 2 and COL_GOLD or COL_WHITE)
            end
            line.Paint = function(p, pw, ph)
                if p:IsSelected() then
                    draw.RoundedBox(0, 0, 0, pw, ph, COL_HITMAN_BG)
                elseif p:IsHovered() then
                    draw.RoundedBox(0, 0, 0, pw, ph, COL_TAB_IDLE)
                end
            end
            return line
        end
    end

    net.Receive("DedBoard_HitmanMenu", function()
        local data = ReadCompressedJSON()
        if type(data) ~= "table" then return end

        local plys = data.players or {}
        local contracts = data.contracts or {}
        local hasContract = data.hasContract == true
        local myTargetNick = tostring(data.myTargetNick or "")
        local minOrder = math.floor(SafeNum(data.minOrder, GetHitmanMinOrder(), 50, 100000))
        local maxOrder = math.floor(SafeNum(data.maxOrder, GetHitmanMaxOrder(), 1000, 1000000))

        local frame = CreateNeonWindow(580, 540, "ИНФОРМАТОР: КОНТРАКТЫ ХИТМАНА", "_DedBoardHitmanFrame")

        local tabAct = 1
        local pnlOrder = vgui.Create("DPanel", frame)
        pnlOrder:SetPos(14, 102)
        pnlOrder:SetSize(552, 424)
        pnlOrder.Paint = function() end

        local pnlList = vgui.Create("DPanel", frame)
        pnlList:SetPos(14, 102)
        pnlList:SetSize(552, 424)
        pnlList.Paint = function() end
        pnlList:SetVisible(false)

        local btnTab1 = vgui.Create("DButton", frame)
        btnTab1:SetPos(14, 54)
        btnTab1:SetSize(272, 38)
        btnTab1:SetText("ОФОРМИТЬ ЗАКАЗ")
        btnTab1:SetFont("DedBoard_UI_Btn")
        btnTab1.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, tabAct == 1 and COL_RED or COL_TAB_IDLE)
            s:SetTextColor(COL_WHITE)
        end
        btnTab1.DoClick = function()
            tabAct = 1
            pnlOrder:SetVisible(true)
            pnlList:SetVisible(false)
        end

        local btnTab2 = vgui.Create("DButton", frame)
        btnTab2:SetPos(294, 54)
        btnTab2:SetSize(272, 38)
        btnTab2:SetText("АКТИВНЫЕ ЗАКАЗЫ")
        btnTab2:SetFont("DedBoard_UI_Btn")
        btnTab2.Paint = function(s, pw, ph)
            draw.RoundedBox(6, 0, 0, pw, ph, tabAct == 2 and COL_RED or COL_TAB_IDLE)
            s:SetTextColor(COL_WHITE)
        end
        btnTab2.DoClick = function()
            tabAct = 2
            pnlOrder:SetVisible(false)
            pnlList:SetVisible(true)
        end

        -- Панель 1: Выбор цели и оформление заказа
        local lvTargets = vgui.Create("DListView", pnlOrder)
        lvTargets:SetPos(0, 0)
        lvTargets:SetSize(552, 356)
        lvTargets:SetMultiSelect(false)
        lvTargets:AddColumn("Имя игрока")
        lvTargets:AddColumn("Розыск"):SetFixedWidth(130)
        local idCol = lvTargets:AddColumn("ID")
        idCol:SetFixedWidth(0)
        StyleNeonListView(lvTargets)

        for _, p in ipairs(plys) do
            local st = (p.stars and p.stars > 0) and (string.rep("*", p.stars) .. " (" .. p.stars .. ")") or "-"
            lvTargets:AddLine(p.nick or "Unknown", st, p.id or "")
        end

        local btnCreate = vgui.Create("DButton", pnlOrder)
        btnCreate:SetPos(0, 368)
        btnCreate:SetSize(552, 48)
        btnCreate:SetText("ЗАКАЗАТЬ ВЫБРАННОГО ИГРОКА (ОТ " .. string.Comma(minOrder) .. " PTS)")
        StyleNeonButton(btnCreate, COL_HITMAN_BG, COL_HITMAN_HOV)
        btnCreate.DoClick = function()
            local sel = lvTargets:GetSelected()[1]
            if not sel then return end
            local tid = sel:GetValue(3)
            Derma_StringRequest("ОФОРМЛЕНИЕ КОНТРАКТА", "Сумма вознаграждения (от " .. string.Comma(minOrder) .. " до " .. string.Comma(maxOrder) .. " PTS):", tostring(minOrder), function(val)
                net.Start("DedBoard_HitmanCreate")
                net.WriteString(tid)
                net.WriteInt(math.floor(SafeNum(val, minOrder, minOrder, maxOrder)), 32)
                net.SendToServer()
                if IsValid(frame) then frame:Close() end
            end)
        end

        -- Панель 2: Список активных заказов + принятие/расторжение
        local topY = 0
        if hasContract and myTargetNick ~= "" then
            local statusBanner = vgui.Create("DPanel", pnlList)
            statusBanner:SetPos(0, 0)
            statusBanner:SetSize(552, 32)
            statusBanner.Paint = function(s, pw, ph)
                draw.RoundedBox(5, 0, 0, pw, ph, COL_HITMAN_BG)
                draw.SimpleText("ВАША ТЕКУЩАЯ ЦЕЛЬ: " .. myTargetNick, "DedBoard_UI_Btn", pw * 0.5, ph * 0.5, COL_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            topY = 40
        end

        local lvContracts = vgui.Create("DListView", pnlList)
        lvContracts:SetPos(0, topY)
        lvContracts:SetSize(552, (hasContract and 300 or 356) - topY)
        lvContracts:SetMultiSelect(false)
        lvContracts:AddColumn("Имя цели")
        lvContracts:AddColumn("Награда (PTS)"):SetFixedWidth(160)
        local cIdCol = lvContracts:AddColumn("ID")
        cIdCol:SetFixedWidth(0)
        StyleNeonListView(lvContracts)

        for sid, amt in pairs(contracts) do
            local nick = nil
            for _, p in ipairs(plys) do
                if p.id == sid then nick = p.nick break end
            end
            if nick then
                lvContracts:AddLine(nick, string.Comma(math.floor(SafeNum(amt, 0))), sid)
            end
        end

        local btnAccept = vgui.Create("DButton", pnlList)
        btnAccept:SetPos(0, hasContract and 312 or 368)
        btnAccept:SetSize(552, 48)
        btnAccept:SetText("ВЗЯТЬ ВЫБРАННЫЙ КОНТРАКТ")
        StyleNeonButton(btnAccept, COL_GREEN_DARK, COL_GREEN)
        btnAccept.DoClick = function()
            local sel = lvContracts:GetSelected()[1]
            if not sel then return end
            net.Start("DedBoard_HitmanAccept")
            net.WriteString(sel:GetValue(3))
            net.SendToServer()
            frame:Close()
        end

        if hasContract then
            local btnCancel = vgui.Create("DButton", pnlList)
            btnCancel:SetPos(0, 368)
            btnCancel:SetSize(552, 48)
            btnCancel:SetText("РАСТОРГНУТЬ ТЕКУЩИЙ КОНТРАКТ")
            StyleNeonButton(btnCancel, COL_ORANGE, COL_RED)
            btnCancel.DoClick = function()
                net.Start("DedBoard_HitmanCancel")
                net.SendToServer()
                frame:Close()
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 6. VGUI МЕНЮ ТЕНЕВОГО КОНТРАКТА (DARKROOM КВЕСТЫ)
    -- ------------------------------------------------------------------------
    net.Receive("DedBoard_DR_OpenMenu", function()
        local curKills = net.ReadInt(16)
        local curTier  = net.ReadUInt(4)
        for i = 1, #QUEST_TIERS do
            local rwd = net.ReadUInt(32)
            if rwd and rwd > 0 then QUEST_TIERS[i].reward = rwd end
        end

        local hasActive = (curKills >= 0 and QUEST_TIERS[curTier] ~= nil)
        local frame = CreateNeonWindow(660, hasActive and 595 or 540, "ТЕНЕВОЙ КОНТРАКТ: ЗАЧИСТКА СЕКТОРА", "_DedBoardDarkroomFrame")

        local desc = vgui.Create("DLabel", frame)
        desc:Dock(TOP)
        desc:DockMargin(20, 52, 20, 8)
        desc:SetWrap(true)
        desc:SetAutoStretchVertical(true)
        desc:SetFont("DedBoard_UI_Text")
        desc:SetTextColor(COL_TEXT_DIM)
        desc:SetText("Внимание, боец. Сектор переполнен враждебными NPC. Награды синхронизированы с актуальной экономикой сервера.\nУСЛОВИЯ: 1) Стрелковое оружие или ножи. 2) Взрывчатка, турели, дроны и пропы СТРОГО ЗАПРЕЩЕНЫ.")

        if hasActive then
            local tAct = QUEST_TIERS[curTier]
            local actPnl = vgui.Create("DPanel", frame)
            actPnl:Dock(TOP)
            actPnl:SetTall(82)
            actPnl:DockMargin(18, 4, 18, 8)
            actPnl.Paint = function(_, pw, ph)
                draw.RoundedBox(6, 0, 0, pw, ph, COL_PANEL_HEAD)
                surface.SetDrawColor(COL_GOLD)
                surface.DrawOutlinedRect(0, 0, pw, ph, 1)
                draw.SimpleText("АКТИВНЫЙ КОНТРАКТ: " .. tAct.desc, "DedBoard_UI_Text", 14, 12, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(string.format("Прогресс: %d / %d целей  |  Награда: %s PTS", curKills, tAct.kills, string.Comma(tAct.reward)), "DedBoard_UI_Text", 14, 36, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                local frac = math.Clamp(curKills / math.max(1, tAct.kills), 0, 1)
                draw.RoundedBox(3, 14, 62, pw - 188, 10, COL_BG)
                draw.RoundedBox(3, 14, 62, math.floor((pw - 188) * frac), 10, COL_GREEN)
            end

            local bCancel = vgui.Create("DButton", actPnl)
            bCancel:Dock(RIGHT)
            bCancel:SetWide(152)
            bCancel:DockMargin(8, 16, 12, 16)
            bCancel:SetText("ОТМЕНИТЬ")
            StyleNeonButton(bCancel, COL_RED_DARK, COL_RED)
            bCancel.DoClick = function()
                net.Start("DedBoard_DR_Cancel")
                net.SendToServer()
                frame:Close()
            end
        end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(18, 6, 18, 16)

        for k, v in ipairs(QUEST_TIERS) do
            local card = scroll:Add("DPanel")
            card:Dock(TOP)
            card:SetTall(76)
            card:DockMargin(0, 0, 0, 8)
            card.Paint = function(s, pw, ph)
                draw.RoundedBox(6, 0, 0, pw, ph, COL_PANEL)
                surface.SetDrawColor(COL_ACCENT_SOFT)
                surface.DrawOutlinedRect(0, 0, pw, ph, 1)
                draw.SimpleText(v.desc, "DedBoard_UI_Head", 16, 14, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText("Награда: " .. string.Comma(v.reward) .. " PTS", "DedBoard_UI_Text", 16, 44, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            local btn = vgui.Create("DButton", card)
            btn:Dock(RIGHT)
            btn:SetWide(145)
            btn:DockMargin(10, 12, 12, 12)
            btn:SetText(hasActive and (curTier == k and "АКТИВЕН" or "ЗАНЯТ") or "ПРИНЯТЬ")
            btn:SetEnabled(not hasActive)
            StyleNeonButton(btn, hasActive and COL_TAB_IDLE or COL_GREEN_DARK, hasActive and COL_TAB_IDLE or COL_GREEN)
            btn.DoClick = function()
                if hasActive then return end
                net.Start("DedBoard_DR_Accept")
                net.WriteUInt(k, 4)
                net.SendToServer()
                frame:Close()
            end
        end
    end)

    net.Receive("DedBoard_DR_Update", function()
        local kills = net.ReadUInt(16)
        local tier = net.ReadUInt(4)
        local maxK = QUEST_TIERS[tier] and QUEST_TIERS[tier].kills or 0
        chat.AddText(COL_CYAN, "| ", COL_GOLD, "[Теневой Контракт] ", COL_WHITE, "Прогресс зачистки: ", COL_RED, tostring(kills), COL_WHITE, " / ", COL_RED, tostring(maxK), COL_WHITE, " целей.")
        surface.PlaySound("buttons/blip1.wav")
    end)

    net.Receive("DedBoard_DR_Warning", function()
        local title = net.ReadString()
        local text = net.ReadString()
        local tType = net.ReadUInt(4)

        local col = COL_CYAN
        if tType == 1 then
            col = COL_RED
            surface.PlaySound("buttons/weapon_cant_buy.wav")
        elseif tType == 3 then
            col = COL_GREEN
            surface.PlaySound("friends/message.wav")
        end

        chat.AddText(col, "| [" .. title .. "] ", COL_WHITE, text)
    end)

    net.Receive("DedBoard_DR_Complete", function()
        local name = net.ReadString()
        local reward = net.ReadUInt(32)
        chat.AddText(COL_GREEN, "==========================================")
        chat.AddText(COL_GREEN, "| ", COL_GOLD, "[УСПЕХ] ", COL_WHITE, "Боец ", COL_PURPLE, name, COL_WHITE, " выполнил Теневой Контракт!")
        chat.AddText(COL_GREEN, "| ", COL_WHITE, "На счет переведено: ", COL_GOLD, string.Comma(reward) .. " PTS")
        chat.AddText(COL_GREEN, "==========================================")
        surface.PlaySound("garrysmod/save_load1.wav")
    end)
end

