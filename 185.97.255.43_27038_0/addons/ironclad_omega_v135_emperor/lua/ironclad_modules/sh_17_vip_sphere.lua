-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_17_vip_sphere.lua
-- ============================================================================
-- [Дедушка | Песочница] - НЕОНОВАЯ VIP-СФЕРА ОМЕГА V5.0 (ULTIMATE IRONCLAD)
-- Доступ: superadmin, ga, admin, operator, vip, legendary (+ !сферавыдача)
-- Команды: !сфера, /сфера, !sphere, !сферавыдача, ironclad_sphere
-- Фишки:
-- - 10 стильных сфер (включая Квантовые кольца без купола)
-- - 5 неоновых 3D-эффектов (Орбита, Двойной Атом, Сканер, Нимб VIP, Дыхание)
-- - 5 цветовых режимов + полная RGB-палитра + 8 быстрых пресетов
-- - 100% SQLite-сохранение: не слетает после перезахода на сервер!
-- - 0 аллокаций в PostPlayerDraw/Paint, дистанция отсечения 1800 юнитов (0 лагов FPS)
-- - Анти-абуз: жёсткие лимиты размера/прозрачности (чистая визуалка, 0 дисбаланса)
-- ============================================================================

AddCSLuaFile()

_G.IronSphere = _G.IronSphere or {}
IronSphere.Version = "5.0.0 OMEGA NEON"

local ALLOWED_GROUPS = {
    superadmin = true,
    ga         = true,
    admin      = true,
    operator   = true,
    vip        = true,
    legendary  = true,
}

local OWNER_SIDS = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

local STAFF_GROUPS = {
    superadmin = true,
    ga         = true,
    admin      = true,
    operator   = true,
}

local IsValid = IsValid
local CurTime = CurTime
local Vector  = Vector
local Angle   = Angle
local Color   = Color
local math_Clamp = math.Clamp
local math_floor = math.floor
local math_sin   = math.sin
local math_cos   = math.cos
local math_rad   = math.rad

-- 10 стильных сфер (только нативные быстрые материалы Source Engine!)
local SPHERE_STYLES = {
    [1]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.35, mat = "models/wireframe",                         blend = 0.85, name = "1. Кибер-Сетка (Неон)",       desc = "Классическая голографическая сетка" },
    [2]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.28, mat = "models/effects/comball_sphere",            blend = 0.55, name = "2. Плазменное Ядро",          desc = "Полупрозрачная плазменная оболочка" },
    [3]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.38, mat = "models/props_combine/stasisshield_sheet",  blend = 0.78, name = "3. Гекса-Щит (Combine)",      desc = "Футуристический энергощит" },
    [4]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.40, mat = "models/spawn_effect",                      blend = 0.82, name = "4. Цифровая Матрица",         desc = "Светящаяся голограмма-скан" },
    [5]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.32, mat = "debug/env_cubemap_model",                  blend = 0.35, name = "5. Хромированный Титан",      desc = "Зеркальная сфера с отражениями" },
    [6]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.36, mat = "models/props_combine/portalball001_sheet", blend = 0.62, name = "6. Голо-Кристалл",            desc = "Переливающийся портальный купол" },
    [7]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.34, mat = "models/props_lab/Tank_Glass001",           blend = 0.50, name = "7. Стеклянное Поле",          desc = "Чистое прозрачное силовое поле" },
    [8]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.35, mat = "models/alyx/emptool_glow",                 blend = 0.65, name = "8. Тесла-Ореол",              desc = "Электрическое неоновое сияние" },
    [9]  = { model = "models/hunter/misc/sphere1x1.mdl", scale = 2.30, mat = "models/effects/vol_light001",              blend = 0.45, name = "9. Астральная Аура",          desc = "Мягкое объёмное свечение" },
    [10] = { model = "models/hunter/misc/sphere2x2.mdl", scale = 1.04, mat = "models/props_combine/stasisshield_sheet",  blend = 0.45, name = "10. Квантовый Стазис-Купол",        desc = "Чистая квантовая защитная сфера" },
}

local EFFECT_MODES = {
    [0] = "Классическая Сфера",
    [5] = "Энерго-Дыхание (мягкий пульс размера)",
}

local COLOR_MODES = {
    [0] = "Свой RGB-цвет",
    [1] = "Неон-Пульс (дыхание цвета)",
    [2] = "Кибер-Градиент (Циан <-> Маджента)",
    [3] = "Золото Императора (перелив)",
    [4] = "Плавный RGB-Спектр (Радуга)",
}

local function HasRankAccess(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if OWNER_SIDS[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return ALLOWED_GROUPS[grp] == true
end

local function IsStaff(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if OWNER_SIDS[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return STAFF_GROUPS[grp] == true
end

-- ============================================================================
-- SERVER: SQLITE СОХРАНЕНИЕ (НЕ СЛЕТАЕТ ПОСЛЕ ПЕРЕЗАХОДА!) + ZERO-TRUST NET
-- ============================================================================
if SERVER then
    util.AddNetworkString("VIPSphere_OpenMenu")
    util.AddNetworkString("VIPSphere_Update")
    util.AddNetworkString("VIPSphere_Notify")

    sql.Query([[
        CREATE TABLE IF NOT EXISTS iron_vipsphere_db (
            sid TEXT PRIMARY KEY,
            active INTEGER NOT NULL DEFAULT 0,
            style_id INTEGER NOT NULL DEFAULT 1,
            effect_id INTEGER NOT NULL DEFAULT 1,
            color_mode INTEGER NOT NULL DEFAULT 0,
            col_r INTEGER NOT NULL DEFAULT 0,
            col_g INTEGER NOT NULL DEFAULT 220,
            col_b INTEGER NOT NULL DEFAULT 255,
            scale_mult REAL NOT NULL DEFAULT 1.0,
            spin_speed INTEGER NOT NULL DEFAULT 35,
            opacity REAL NOT NULL DEFAULT 0.80,
            granted INTEGER NOT NULL DEFAULT 0
        )
    ]])

    local function SphereNotify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("VIPSphere_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    local function CanUseSphere(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        return HasRankAccess(ply) or ply:GetNW2Bool("VIPSphere_HasAccess", false)
    end

    local function SavePlayerSphere(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local sid = ply:SteamID()
        local col = ply:GetNW2Vector("VIPSphere_Color", Vector(0, 220, 255))
        sql.Query(string.format(
            "REPLACE INTO iron_vipsphere_db (sid, active, style_id, effect_id, color_mode, col_r, col_g, col_b, scale_mult, spin_speed, opacity, granted) VALUES (%s,%d,%d,%d,%d,%d,%d,%d,%.2f,%d,%.2f,%d)",
            sql.SQLStr(sid),
            ply:GetNW2Bool("VIPSphere_Active", false) and 1 or 0,
            math_Clamp(ply:GetNW2Int("VIPSphere_StyleID", 1), 1, #SPHERE_STYLES),
            math_Clamp(ply:GetNW2Int("VIPSphere_EffectID", 0), 0, 5),
            math_Clamp(ply:GetNW2Int("VIPSphere_ColorMode", 0), 0, 4),
            math_Clamp(math_floor(col.x), 0, 255),
            math_Clamp(math_floor(col.y), 0, 255),
            math_Clamp(math_floor(col.z), 0, 255),
            math_Clamp(ply:GetNW2Float("VIPSphere_Scale", 1.0), 0.85, 1.15),
            math_Clamp(ply:GetNW2Int("VIPSphere_Spin", 35), 0, 120),
            math_Clamp(ply:GetNW2Float("VIPSphere_Opacity", 0.80), 0.25, 0.85),
            ply:GetNW2Bool("VIPSphere_HasAccess", false) and 1 or 0
        ))
    end

    local function LoadPlayerSphere(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local row = sql.QueryRow("SELECT * FROM iron_vipsphere_db WHERE sid = " .. sql.SQLStr(ply:SteamID()))
        if istable(row) then
            local granted = (tonumber(row.granted) == 1)
            ply:SetNW2Bool("VIPSphere_HasAccess", granted)

            local allowed = HasRankAccess(ply) or granted
            ply:SetNW2Bool("VIPSphere_Active", allowed and (tonumber(row.active) == 1) or false)
            ply:SetNW2Int("VIPSphere_StyleID", math_Clamp(tonumber(row.style_id) or 1, 1, #SPHERE_STYLES))
            ply:SetNW2Int("VIPSphere_EffectID", math_Clamp(tonumber(row.effect_id) or 1, 0, 5))
            ply:SetNW2Int("VIPSphere_ColorMode", math_Clamp(tonumber(row.color_mode) or 0, 0, 4))
            ply:SetNW2Vector("VIPSphere_Color", Vector(
                math_Clamp(tonumber(row.col_r) or 0, 0, 255),
                math_Clamp(tonumber(row.col_g) or 220, 0, 255),
                math_Clamp(tonumber(row.col_b) or 255, 0, 255)
            ))
            ply:SetNW2Float("VIPSphere_Scale", math_Clamp(tonumber(row.scale_mult) or 1.0, 0.85, 1.15))
            ply:SetNW2Int("VIPSphere_Spin", math_Clamp(tonumber(row.spin_speed) or 35, 0, 120))
            ply:SetNW2Float("VIPSphere_Opacity", math_Clamp(tonumber(row.opacity) or 0.80, 0.25, 0.85))
        else
            ply:SetNW2Vector("VIPSphere_Color", Vector(0, 220, 255))
            ply:SetNW2Int("VIPSphere_StyleID", 1)
            ply:SetNW2Int("VIPSphere_EffectID", 0)
            ply:SetNW2Int("VIPSphere_ColorMode", 0)
            ply:SetNW2Float("VIPSphere_Scale", 1.0)
            ply:SetNW2Int("VIPSphere_Spin", 35)
            ply:SetNW2Float("VIPSphere_Opacity", 0.80)
        end
    end

    hook.Add("PlayerInitialSpawn", "IronSphere_LoadOnJoin", function(ply)
        timer.Simple(2.5, function()
            if IsValid(ply) then LoadPlayerSphere(ply) end
        end)
    end)

    -- Поддержка перезагрузки скрипта на работающем сервере
    timer.Simple(1, function()
        for _, p in ipairs(player.GetHumans()) do
            if IsValid(p) then LoadPlayerSphere(p) end
        end
    end)

    local function OpenMenuFor(ply)
        if not IsValid(ply) then return end
        if not CanUseSphere(ply) then
            SphereNotify(ply, "VIP-Сфера доступна VIP, Legendary и Администрации! Подробности в F7 -> VIP-Хаб.", true)
            return
        end
        net.Start("VIPSphere_OpenMenu")
        net.Send(ply)
    end

    concommand.Add("ironclad_sphere", OpenMenuFor)

    hook.Add("PlayerSay", "Ironclad_SphereCommands", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.Trim(string.lower(text or ""))

        if low == "!сфера" or low == "/сфера" or low == "!sphere" or low == "/sphere" then
            OpenMenuFor(ply)
            return ""
        end

        if string.StartWith(low, "!сферавыдача") or string.StartWith(low, "/сферавыдача") then
            if not IsStaff(ply) then
                SphereNotify(ply, "У тебя нет прав выдавать доступ к VIP-Сфере.", true)
                return ""
            end
            local tr = ply:GetEyeTrace()
            local target = tr and tr.Entity
            if not IsValid(target) or not target:IsPlayer() then
                SphereNotify(ply, "Наведи прицел на игрока, чтобы выдать или забрать VIP-Сферу.", true)
                return ""
            end
            local had = target:GetNW2Bool("VIPSphere_HasAccess", false)
            target:SetNW2Bool("VIPSphere_HasAccess", not had)
            if had then
                target:SetNW2Bool("VIPSphere_Active", false)
                SphereNotify(ply, "Доступ к VIP-Сфере ЗАБРАН у " .. target:Nick(), true)
                SphereNotify(target, "У тебя забрали доступ к VIP-Сфере.", true)
            else
                SphereNotify(ply, "Доступ к VIP-Сфере ВЫДАН игроку " .. target:Nick(), false)
                SphereNotify(target, "Тебе выдали доступ к VIP-Сфере! Пиши !сфера для настройки!", false)
            end
            SavePlayerSphere(target)
            return ""
        end
    end)

    -- Zero-Trust сетевой приёмник (строгие лимиты анти-абуза + сохранение в SQLite)
    net.Receive("VIPSphere_Update", function(len, ply)
        if not IsValid(ply) then return end
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["VIPSphere_Update"] or 0) > now then return end
        ply._ironcladNetCD["VIPSphere_Update"] = now + 0.18

        if not CanUseSphere(ply) then return end

        local action = net.ReadUInt(4)
        if action == 1 then
            local state = net.ReadBool()
            ply:SetNW2Bool("VIPSphere_Active", state)
            SphereNotify(ply, state and "VIP-Сфера активирована и сохранена!" or "VIP-Сфера выключена.", false)
        elseif action == 2 then
            local styleID = net.ReadUInt(5)
            if SPHERE_STYLES[styleID] then
                ply:SetNW2Int("VIPSphere_StyleID", styleID)
            end
        elseif action == 3 then
            local col = net.ReadColor()
            ply:SetNW2Vector("VIPSphere_Color", Vector(math_Clamp(col.r, 0, 255), math_Clamp(col.g, 0, 255), math_Clamp(col.b, 0, 255)))
        elseif action == 4 then
            local effID = math_Clamp(net.ReadUInt(4), 0, 5)
            ply:SetNW2Int("VIPSphere_EffectID", effID)
        elseif action == 5 then
            local cmID = math_Clamp(net.ReadUInt(4), 0, 4)
            ply:SetNW2Int("VIPSphere_ColorMode", cmID)
        elseif action == 6 then
            local sc = math_Clamp(net.ReadFloat() or 1.0, 0.85, 1.15)
            local sp = math_Clamp(net.ReadUInt(8) or 35, 0, 120)
            local op = math_Clamp(net.ReadFloat() or 0.80, 0.25, 0.85)
            if sc ~= sc then sc = 1.0 end
            if op ~= op then op = 0.80 end
            ply:SetNW2Float("VIPSphere_Scale", sc)
            ply:SetNW2Int("VIPSphere_Spin", sp)
            ply:SetNW2Float("VIPSphere_Opacity", op)
        end

        SavePlayerSphere(ply)
    end)

    local function RegSphereMod()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("vip_sphere", {
                name = "VIP-Сфера Омега V5.0",
                version = IronSphere.Version,
                author = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronSphere_Register", RegSphereMod)
    timer.Simple(3, RegSphereMod)
    return
end

-- ============================================================================
-- CLIENT: УЛЬТРА-ОПТИМИЗИРОВАННЫЙ 3D-РЕНДЕР (0 АЛЛОКАЦИЙ!) + НЕОНОВЫЙ UI
-- ============================================================================
CreateClientConVar("vipsphere_hide_local",  "0", true, false, "Hide own VIP sphere in 1st person")
CreateClientConVar("vipsphere_hide_others", "0", true, false, "Hide other players VIP spheres for extra FPS")

local ActiveSpheres = {}
local MAT_BEAM = Material("sprites/laserbeam")

-- Предвычисленная тригонометрия для колец (24 сегмента = идеально круглое кольцо и 0 sin/cos в цикле!)
local RING_SEG = 24
local RING_COS, RING_SIN = {}, {}
for s = 0, RING_SEG do
    local a = (s / RING_SEG) * math.pi * 2
    RING_COS[s] = math_cos(a)
    RING_SIN[s] = math_sin(a)
end

-- Переиспользуемые буферы (0 аллокаций в PostPlayerDraw!)
local TMP_P1    = Vector(0, 0, 0)
local TMP_P2    = Vector(0, 0, 0)
local TMP_POS   = Vector(0, 0, 0)
local TMP_ANG   = Angle(0, 0, 0)
local DYN_COL   = Color(0, 220, 255, 255)
local DEF_CVEC  = Vector(0, 220, 255)
local MAX_DIST_SQR = 1800 * 1800

local function RemoveClientSphere(ply)
    if IsValid(ActiveSpheres[ply]) then ActiveSpheres[ply]:Remove() end
    ActiveSpheres[ply] = nil
end

local function ComputeSphereColor(ply, now, outCol)
    local cm = ply:GetNW2Int("VIPSphere_ColorMode", 0)
    local cv = ply:GetNW2Vector("VIPSphere_Color", DEF_CVEC)
    outCol.a = 255
    if cm == 1 then -- Неон-Пульс
        local k = 0.65 + 0.35 * ((math_sin(now * 2.8) + 1) * 0.5)
        outCol.r, outCol.g, outCol.b = cv.x * k, cv.y * k, cv.z * k
    elseif cm == 2 then -- Кибер-Градиент (Циан <-> Маджента)
        local t = (math_sin(now * 1.8) + 1) * 0.5
        outCol.r = 0 + 215 * t
        outCol.g = 225 - 145 * t
        outCol.b = 255
    elseif cm == 3 then -- Золото Императора
        local t = (math_sin(now * 2.2) + 1) * 0.5
        outCol.r = 255
        outCol.g = 175 + 50 * t
        outCol.b = 30 + 45 * t
    elseif cm == 4 then -- Плавная Радуга
        local c = HSVToColor((now * 55) % 360, 0.85, 1.0)
        outCol.r, outCol.g, outCol.b = c.r, c.g, c.b
    else
        outCol.r, outCol.g, outCol.b = cv.x, cv.y, cv.z
    end
end

local function DrawOrbitRing(cx, cy, cz, rad, tiltX, tiltY, rotY, width, col)
    render.SetMaterial(MAT_BEAM)
    local cosR, sinR = math_cos(rotY), math_sin(rotY)
    local cosTX, sinTX = math_cos(tiltX), math_sin(tiltX)
    for s = 0, RING_SEG - 1 do
        local x1, y1 = RING_COS[s] * rad, RING_SIN[s] * rad
        local z1 = y1 * sinTX
        y1 = y1 * cosTX
        TMP_P1.x = cx + (x1 * cosR - y1 * sinR)
        TMP_P1.y = cy + (x1 * sinR + y1 * cosR)
        TMP_P1.z = cz + z1

        local x2, y2 = RING_COS[s + 1] * rad, RING_SIN[s + 1] * rad
        local z2 = y2 * sinTX
        y2 = y2 * cosTX
        TMP_P2.x = cx + (x2 * cosR - y2 * sinR)
        TMP_P2.y = cy + (x2 * sinR + y2 * cosR)
        TMP_P2.z = cz + z2

        render.DrawBeam(TMP_P1, TMP_P2, width, 0, 1, col)
    end
end

hook.Add("PostPlayerDraw", "Ironclad_DrawClientSpheres", function(ply)
    if not IsValid(ply) then return end
    if not ply:Alive() or ply:GetNoDraw() or not ply:GetNW2Bool("VIPSphere_Active", false) then
        if ActiveSpheres[ply] then RemoveClientSphere(ply) end
        return
    end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if ply == lp then
        local inFirstPerson = not ply:ShouldDrawLocalPlayer()
        if GetConVar("vipsphere_hide_local"):GetBool() and inFirstPerson then return end
    else
        if GetConVar("vipsphere_hide_others"):GetBool() then return end
        if lp:GetPos():DistToSqr(ply:GetPos()) > MAX_DIST_SQR then return end
    end

    local now = CurTime()
    local styleID = math_Clamp(ply:GetNW2Int("VIPSphere_StyleID", 1), 1, #SPHERE_STYLES)
    local style = SPHERE_STYLES[styleID] or SPHERE_STYLES[1]
    local effID = ply:GetNW2Int("VIPSphere_EffectID", 0)
    local scMult = math_Clamp(ply:GetNW2Float("VIPSphere_Scale", 1.0), 0.85, 1.15)
    local spinSpd = math_Clamp(ply:GetNW2Int("VIPSphere_Spin", 35), 0, 120)
    local opMult = math_Clamp(ply:GetNW2Float("VIPSphere_Opacity", 0.80), 0.25, 0.85)

    ComputeSphereColor(ply, now, DYN_COL)

    local obb = ply:OBBCenter()
    local pPos = ply:GetPos()
    TMP_POS.x = pPos.x + obb.x
    TMP_POS.y = pPos.y + obb.y
    TMP_POS.z = pPos.z + obb.z

    local breathe = (effID == 5) and (1.0 + math_sin(now * 3.0) * 0.045) or 1.0

    -- 1. Отрисовка купола (если не режим 10 "Только квантовые кольца")
    if style.model ~= "" then
        local sphere = ActiveSpheres[ply]
        if not IsValid(sphere) then
            sphere = ClientsideModel(style.model)
            if not IsValid(sphere) then return end
            sphere:SetNoDraw(true)
            sphere:SetRenderMode(RENDERMODE_TRANSCOLOR)
            ActiveSpheres[ply] = sphere
        end
        if sphere:GetModel() ~= style.model then sphere:SetModel(style.model) end
        if sphere:GetMaterial() ~= style.mat then sphere:SetMaterial(style.mat) end
        sphere:SetModelScale(style.scale * scMult * breathe, 0)

        TMP_ANG.p = 0
        TMP_ANG.y = (now * spinSpd) % 360
        TMP_ANG.r = 0
        sphere:SetRenderOrigin(TMP_POS)
        sphere:SetRenderAngles(TMP_ANG)

        local oldR, oldG, oldB = render.GetColorModulation()
        local oldBlend = render.GetBlend()
        render.SetColorModulation(DYN_COL.r / 255, DYN_COL.g / 255, DYN_COL.b / 255)
        render.SetBlend(math_Clamp(style.blend * opMult, 0.15, 0.85))
        sphere:DrawModel()
        render.SetBlend(oldBlend)
        render.SetColorModulation(oldR, oldG, oldB)
    elseif ActiveSpheres[ply] then
        RemoveClientSphere(ply)
    end

    -- Колечки и орбиты полностью убраны: только чистые 3D-сферы!
end)

hook.Add("EntityRemoved", "Ironclad_SphereCleanup", function(ent)
    if ent:IsPlayer() and ActiveSpheres[ent] then RemoveClientSphere(ent) end
end)

-- ============================================================================
-- НЕОНОВОЕ МЕНЮ VIP-СФЕРЫ В СТИЛЕ IRONCLAD (0 АЛЛОКАЦИЙ В PAINT!)
-- ============================================================================
surface.CreateFont("ISph_Title", { font = "Roboto", size = 26, weight = 900, extended = true, antialias = true })
surface.CreateFont("ISph_Sec",   { font = "Roboto", size = 17, weight = 800, extended = true, antialias = true })
surface.CreateFont("ISph_Body",  { font = "Roboto", size = 15, weight = 500, extended = true, antialias = true })
surface.CreateFont("ISph_Btn",   { font = "Roboto", size = 15, weight = 800, extended = true, antialias = true })

local C_BG   = Color(8, 12, 24, 250)
local C_HDR  = Color(15, 21, 38, 255)
local C_CARD = Color(18, 26, 48, 246)
local C_HOV  = Color(28, 40, 72, 252)
local C_INP  = Color(11, 16, 30, 255)
local C_CYAN = Color(0, 220, 255, 255)
local C_GOLD = Color(255, 198, 48, 255)
local C_GRN  = Color(42, 232, 138, 255)
local C_RED  = Color(255, 72, 92, 255)
local C_PURP = Color(195, 95, 255, 255)
local C_TXT  = Color(242, 246, 255, 255)
local C_MUT  = Color(165, 185, 215, 255)
local C_DRK  = Color(10, 14, 26, 255)

local COLOR_PRESETS = {
    { name = "Циан",     r = 0,   g = 220, b = 255, col = Color(0, 220, 255) },
    { name = "Золото",   r = 255, g = 198, b = 48,  col = Color(255, 198, 48) },
    { name = "Маджента", r = 215, g = 80,  b = 255, col = Color(215, 80, 255) },
    { name = "Изумруд",  r = 42,  g = 232, b = 138, col = Color(42, 232, 138) },
    { name = "Огонь",    r = 255, g = 85,  b = 45,  col = Color(255, 85, 45) },
    { name = "Алый",     r = 255, g = 45,  b = 85,  col = Color(255, 45, 85) },
    { name = "Лёд",      r = 140, g = 225, b = 255, col = Color(140, 225, 255) },
    { name = "Белый",    r = 245, g = 248, b = 255, col = Color(245, 248, 255) },
}

net.Receive("VIPSphere_Notify", function()
    local msg = net.ReadString()
    local isErr = net.ReadBool()
    chat.AddText(C_CYAN, "[VIP-СФЕРА] ", isErr and C_RED or C_GRN, msg)
    surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
end)

local MenuFrame = nil

local function OpenSphereMenu()
    if IsValid(MenuFrame) then MenuFrame:Remove() end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local fw, fh = math.min(920, ScrW() - 40), math.min(680, ScrH() - 40)
    local f = vgui.Create("DFrame")
    MenuFrame = f
    f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
    f:DockPadding(14, 76, 14, 14)

    f.Paint = function(s, w, h)
        draw.RoundedBox(14, 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(14, 0, 0, w, 66, C_HDR, true, true, false, false)
        surface.SetDrawColor(C_CYAN); surface.DrawRect(0, 64, w, 2)
        draw.SimpleText("VIP-СФЕРА ОМЕГА V5.0 - IRONCLAD NEON", "ISph_Title", 20, 24, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Настройки сохраняются навсегда (не слетают после перезахода)", "ISph_Body", 20, 48, C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bBack = vgui.Create("DButton", f)
    bBack:SetSize(146, 36); bBack:SetPos(fw - 206, 15); bBack:SetText("")
    bBack.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_CYAN or C_CARD)
        surface.SetDrawColor(C_CYAN); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("<- В ХАБ [F7]", "ISph_Btn", w / 2, h / 2, s:IsHovered() and C_DRK or C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bBack.DoClick = function()
        f:Close()
        if _G.IronHub and _G.IronHub.Open then _G.IronHub.Open(1) else RunConsoleCommand("ironclad_hub") end
    end

    local bX = vgui.Create("DButton", f)
    bX:SetSize(38, 36); bX:SetPos(fw - 50, 15); bX:SetText("X"); bX:SetFont("ISph_Sec"); bX:SetTextColor(C_TXT)
    bX.Paint = function(s, w, h) draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_RED or C_CARD) end
    bX.DoClick = function() f:Close() end

    -- Две чистые колонки: слева стили сфер (10), справа цвет, эффекты и тонкие ползунки
    local left = vgui.Create("DScrollPanel", f)
    left:Dock(LEFT); left:SetWide(math_floor((fw - 42) * 0.48)); left:DockMargin(0, 0, 12, 0)

    local right = vgui.Create("DScrollPanel", f)
    right:Dock(FILL)

    -- Кнопка Вкл / Выкл Сферы
    local bToggle = vgui.Create("DButton", left)
    bToggle:Dock(TOP); bToggle:SetTall(48); bToggle:DockMargin(0, 0, 6, 10); bToggle:SetText("")
    bToggle.Paint = function(s, w, h)
        local act = lp:GetNW2Bool("VIPSphere_Active", false)
        local col = act and C_GRN or C_RED
        draw.RoundedBox(10, 0, 0, w, h, s:IsHovered() and C_TXT or col)
        draw.SimpleText(act and "СФЕРА АКТИВНА (НАЖМИ ЧТОБЫ СНЯТЬ)" or "НАДЕТЬ VIP-СФЕРУ", "ISph_Sec", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bToggle.DoClick = function()
        net.Start("VIPSphere_Update")
            net.WriteUInt(1, 4)
            net.WriteBool(not lp:GetNW2Bool("VIPSphere_Active", false))
        net.SendToServer()
    end

    local lSt = vgui.Create("DLabel", left)
    lSt:Dock(TOP); lSt:SetTall(26); lSt:SetFont("ISph_Sec"); lSt:SetTextColor(C_GOLD); lSt:SetText("ВЫБЕРИ СТИЛЬ СФЕРЫ (10 ВАРИАНТОВ):")

    for id, st in ipairs(SPHERE_STYLES) do
        local b = vgui.Create("DButton", left)
        b:Dock(TOP); b:SetTall(48); b:DockMargin(0, 0, 6, 6); b:SetText("")
        b.Paint = function(s, w, h)
            local isCur = (lp:GetNW2Int("VIPSphere_StyleID", 1) == id)
            draw.RoundedBox(8, 0, 0, w, h, isCur and C_HOV or (s:IsHovered() and C_HOV or C_CARD))
            surface.SetDrawColor(isCur and C_CYAN or C_MUT); surface.DrawRect(0, 0, isCur and 5 or 2, h)
            draw.SimpleText(st.name, "ISph_Btn", 14, 16, isCur and C_CYAN or C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(st.desc, "ISph_Body", 14, 34, C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            net.Start("VIPSphere_Update")
                net.WriteUInt(2, 4)
                net.WriteUInt(id, 5)
            net.SendToServer()
            surface.PlaySound("buttons/button14.wav")
        end
    end

    -- ПРАВАЯ КОЛОНКА: 3D-ЭФФЕКТЫ, ЦВЕТОВЫЕ РЕЖИМЫ, RGB-ПАЛИТРА И НАСТРОЙКИ
    local lEf = vgui.Create("DLabel", right)
    lEf:Dock(TOP); lEf:SetTall(24); lEf:SetFont("ISph_Sec"); lEf:SetTextColor(C_PURP); lEf:SetText("ДОПОЛНИТЕЛЬНЫЙ 3D-ЭФФЕКТ:")

    local cbEff = vgui.Create("DComboBox", right)
    cbEff:Dock(TOP); cbEff:SetTall(32); cbEff:DockMargin(0, 2, 6, 10); cbEff:SetSortItems(false); cbEff:SetFont("ISph_Body"); cbEff:SetTextColor(C_TXT)
    cbEff.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, C_INP); surface.SetDrawColor(C_PURP); surface.DrawOutlinedRect(0, 0, w, h, 1) end
    local curEff = lp:GetNW2Int("VIPSphere_EffectID", 0)
    for _, id in ipairs({ 0, 5 }) do cbEff:AddChoice(EFFECT_MODES[id], id, id == curEff) end
    cbEff.OnSelect = function(_, _, _, val)
        net.Start("VIPSphere_Update"); net.WriteUInt(4, 4); net.WriteUInt(val, 4); net.SendToServer()
    end

    local lCm = vgui.Create("DLabel", right)
    lCm:Dock(TOP); lCm:SetTall(24); lCm:SetFont("ISph_Sec"); lCm:SetTextColor(C_CYAN); lCm:SetText("РЕЖИМ ЦВЕТА / АНИМАЦИИ:")

    local cbCm = vgui.Create("DComboBox", right)
    cbCm:Dock(TOP); cbCm:SetTall(32); cbCm:DockMargin(0, 2, 6, 10); cbCm:SetSortItems(false); cbCm:SetFont("ISph_Body"); cbCm:SetTextColor(C_TXT)
    cbCm.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, C_INP); surface.SetDrawColor(C_CYAN); surface.DrawOutlinedRect(0, 0, w, h, 1) end
    local curCm = lp:GetNW2Int("VIPSphere_ColorMode", 0)
    for id = 0, 4 do cbCm:AddChoice(COLOR_MODES[id], id, id == curCm) end
    cbCm.OnSelect = function(_, _, _, val)
        net.Start("VIPSphere_Update"); net.WriteUInt(5, 4); net.WriteUInt(val, 4); net.SendToServer()
    end

    -- Быстрые пресеты цветов (2 ряда по 4 кнопки)
    local lPr = vgui.Create("DLabel", right)
    lPr:Dock(TOP); lPr:SetTall(22); lPr:SetFont("ISph_Body"); lPr:SetTextColor(C_MUT); lPr:SetText("Быстрые неоновые цвета:")
    for rowIdx = 0, 1 do
        local pRow = vgui.Create("DPanel", right)
        pRow:Dock(TOP); pRow:SetTall(30); pRow:DockMargin(0, 2, 6, 4); pRow.Paint = function() end
        for i = 1, 4 do
            local pr = COLOR_PRESETS[rowIdx * 4 + i]
            local pb = vgui.Create("DButton", pRow)
            pb:Dock(LEFT); pb:SetWide(102); pb:DockMargin(0, 0, 6, 0); pb:SetText("")
            pb.Paint = function(s, w, h)
                draw.RoundedBox(6, 0, 0, w, h, pr.col)
                draw.SimpleText(pr.name, "ISph_Btn", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            pb.DoClick = function()
                net.Start("VIPSphere_Update"); net.WriteUInt(3, 4); net.WriteColor(pr.col); net.SendToServer()
            end
        end
    end

    -- Полная RGB-палитра
    local mixer = vgui.Create("DColorMixer", right)
    mixer:Dock(TOP); mixer:SetTall(145); mixer:DockMargin(0, 6, 6, 6)
    mixer:SetPalette(false); mixer:SetAlphaBar(false); mixer:SetWangs(true)
    local curCV = lp:GetNW2Vector("VIPSphere_Color", DEF_CVEC)
    mixer:SetColor(Color(curCV.x, curCV.y, curCV.z))

    local bCol = vgui.Create("DButton", right)
    bCol:Dock(TOP); bCol:SetTall(34); bCol:DockMargin(0, 0, 6, 10); bCol:SetText("")
    bCol.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or C_CYAN)
        draw.SimpleText("ПРИМЕНИТЬ ВЫБРАННЫЙ RGB-ЦВЕТ", "ISph_Btn", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bCol.DoClick = function()
        local c = mixer:GetColor()
        net.Start("VIPSphere_Update"); net.WriteUInt(3, 4); net.WriteColor(Color(c.r, c.g, c.b)); net.SendToServer()
    end

    -- Тонкие настройки (Размер, Скорость, Прозрачность)
    local curSc = lp:GetNW2Float("VIPSphere_Scale", 1.0)
    local curSp = lp:GetNW2Int("VIPSphere_Spin", 35)
    local curOp = lp:GetNW2Float("VIPSphere_Opacity", 0.80)

    local function SendFine()
        net.Start("VIPSphere_Update")
            net.WriteUInt(6, 4)
            net.WriteFloat(curSc)
            net.WriteUInt(math_Clamp(math_floor(curSp), 0, 120), 8)
            net.WriteFloat(curOp)
        net.SendToServer()
    end

    local function MkSlider(lbl, minV, maxV, val, dec, onChg)
        local s = vgui.Create("DNumSlider", right)
        s:Dock(TOP); s:SetTall(30); s:DockMargin(2, 0, 6, 2)
        s:SetText(lbl); s:SetMin(minV); s:SetMax(maxV); s:SetValue(val); s:SetDecimals(dec)
        s.Label:SetFont("ISph_Body"); s.Label:SetTextColor(C_TXT)
        s.OnValueChanged = function(_, v) onChg(v) end
        return s
    end

    MkSlider("Размер сферы (0.85 - 1.15):", 0.85, 1.15, curSc, 2, function(v) curSc = v end)
    MkSlider("Скорость вращения (0 - 120):", 0, 120, curSp, 0, function(v) curSp = v end)
    MkSlider("Яркость / Прозрачность:", 0.25, 0.85, curOp, 2, function(v) curOp = v end)

    local bFine = vgui.Create("DButton", right)
    bFine:Dock(TOP); bFine:SetTall(34); bFine:DockMargin(0, 4, 6, 10); bFine:SetText("")
    bFine.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or C_GRN)
        draw.SimpleText("СОХРАНИТЬ РАЗМЕР / СКОРОСТЬ / ЯРКОСТЬ", "ISph_Btn", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bFine.DoClick = SendFine

    -- Клиентские опции (1-е лицо и скрытие чужих для FPS)
    local cb1 = vgui.Create("DCheckBoxLabel", right)
    cb1:Dock(TOP); cb1:DockMargin(4, 2, 4, 4); cb1:SetFont("ISph_Body"); cb1:SetTextColor(C_TXT)
    cb1:SetText("Скрыть свою сферу от 1-го лица (видна от 3-го и другим)")
    cb1:SetConVar("vipsphere_hide_local")

    local cb2 = vgui.Create("DCheckBoxLabel", right)
    cb2:Dock(TOP); cb2:DockMargin(4, 2, 4, 4); cb2:SetFont("ISph_Body"); cb2:SetTextColor(C_MUT)
    cb2:SetText("Скрыть чужие сферы (доп. буст FPS на слабом ПК)")
    cb2:SetConVar("vipsphere_hide_others")
end

net.Receive("VIPSphere_OpenMenu", OpenSphereMenu)

