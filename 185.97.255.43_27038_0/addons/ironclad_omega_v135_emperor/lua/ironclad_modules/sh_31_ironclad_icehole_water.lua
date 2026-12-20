-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_31_ironclad_icehole_water.lua
--[[
================================================================================
  IRONCLAD WATER OASIS & ICEHOLE MODULE V2.0 (GUARANTEED)
  Сервер: "ДЕДУШКА | ПЕСОЧНИЦА" | Стандарт: Ironclad Omega
  - Загружается штатным загрузчиком Ironclad (100% AddCSLuaFile на клиент)
  - Команды:
      !вода / !прорубь / !water / консоль ic_water -> Неоновое меню управления
      !поставитьводу   -> Мгновенно поставить прорубь под прицел
      !поставитькупель -> Мгновенно поставить объёмную купель (можно плавать!)
      !удалитьводу     -> Удалить ближайшую прорубь/купель
  - 100% совместимость с Fishing Mod V2.0, dedjo (лейка/полив) и 3D-плаванием
  - Автосохранение по карте (data/ironclad_water_oases/<map>.json)
================================================================================
]]

if SERVER then AddCSLuaFile() end

local IsValid    = IsValid
local CurTime    = CurTime
local math_Clamp = math.Clamp
local math_min   = math.min
local math_max   = math.max
local math_abs   = math.abs
local math_floor = math.floor
local bit_bor    = bit.bor
local bit_band   = bit.band
local ipairs     = ipairs
local pairs      = pairs
local tonumber   = tonumber
local tostring   = tostring

_G.Ironclad = _G.Ironclad or {}
_G.IroncladWater = _G.IroncladWater or {}
local IW = _G.IroncladWater

IW.Zones = IW.Zones or {}
IW.MaxZonesPerMap = 16

local PRESETS = {
    { id = 1, name = "Малая прорубь",   radius = 120, height = 10, style = 0 },
    { id = 2, name = "Средняя прорубь", radius = 210, height = 12, style = 0 },
    { id = 3, name = "Большая прорубь", radius = 340, height = 14, style = 0 },
    { id = 4, name = "Купель (плавать)",radius = 220, height = 74, style = 1 },
    { id = 5, name = "Озеро (плавать)", radius = 380, height = 84, style = 1 },
}
IW.Presets = PRESETS

local function IsWaterAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local sid = ply:SteamID()
    if sid == "STEAM_0:1:381031819" or sid == "STEAM_0:0:538740715" then return true end
    return ply:IsAdmin() or ply:IsSuperAdmin()
end
IW.IsWaterAdmin = IsWaterAdmin

local function RebuildZoneCache()
    local list = {}
    for _, ent in ipairs(ents.FindByClass("ic_water_oasis")) do
        if IsValid(ent) then
            list[#list + 1] = ent
        end
    end
    IW.Zones = list
end
IW.RebuildCache = RebuildZoneCache

function IW.GetZoneAtPos(pos, padTop)
    local zones = IW.Zones
    local count = #zones
    if count == 0 or not pos then return nil end
    local px, py, pz = pos.x, pos.y, pos.z
    local extraTop = padTop or 0

    for i = 1, count do
        local ent = zones[i]
        if IsValid(ent) then
            local epos = ent:GetPos()
            local r = ent:GetWaterRadius()
            local dx = px - epos.x
            local dy = py - epos.y
            if (dx * dx + dy * dy) <= (r * r) then
                local h = ent:GetWaterHeight()
                local surfZ = epos.z + h
                local botZ  = epos.z - 48
                if pz >= botZ and pz <= (surfZ + extraTop) then
                    return ent, surfZ, epos.z, (surfZ - pz)
                end
            end
        end
    end
    return nil
end

function _G.Ironclad.IsPointInCustomWater(pos)
    return IW.GetZoneAtPos(pos, 6) ~= nil
end

local function CalcCustomWaterLevel(ent)
    if #IW.Zones == 0 or not IsValid(ent) then return 0 end
    local pos = ent:GetPos()
    if ent:IsPlayer() then
        local zEnt, surfZ = IW.GetZoneAtPos(pos, 4)
        if not zEnt then return 0 end
        if zEnt:GetWaterHeight() <= 20 then return 1 end
        local eyeZ = ent:EyePos().z
        if eyeZ <= surfZ then return 3 end
        if (pos.z + 32) <= surfZ then return 2 end
        return 1
    else
        local zEnt = IW.GetZoneAtPos(pos, 14)
        if not zEnt then return 0 end
        return 3
    end
end

-- ============================================================================
-- ХУКИ ДВИЖКА ДЛЯ 100% СОВМЕСТИМОСТИ С FISHING MOD V2.0 И DEDJO
-- ============================================================================
if not _G._IC_WATER_HOOKS_INSTALLED then
    _G._IC_WATER_HOOKS_INSTALLED = true

    local ENT_META = FindMetaTable("Entity")
    if ENT_META and ENT_META.WaterLevel then
        local origWaterLevel = ENT_META.WaterLevel
        ENT_META.WaterLevel = function(self)
            local lvl = origWaterLevel(self)
            if lvl and lvl > 0 then return lvl end
            if #IW.Zones == 0 then return 0 end
            return CalcCustomWaterLevel(self)
        end
    end

    if util and util.PointContents then
        local origPointContents = util.PointContents
        util.PointContents = function(pos)
            local c = origPointContents(pos)
            if #IW.Zones == 0 or not pos then return c end
            if bit_band(c, CONTENTS_WATER) ~= 0 then return c end
            if IW.GetZoneAtPos(pos, 8) then
                return bit_bor(c, CONTENTS_WATER)
            end
            return c
        end
    end

    if util and util.TraceLine then
        local origTraceLine = util.TraceLine
        util.TraceLine = function(tbl)
            local tr = origTraceLine(tbl)
            if not tbl or tbl.mask ~= CONTENTS_WATER or #IW.Zones == 0 then
                return tr
            end
            if tr and tr.Hit then return tr end
            local sp, ep = tbl.start, tbl.endpos
            if not sp or not ep then return tr end

            local zones = IW.Zones
            for i = 1, #zones do
                local ent = zones[i]
                if IsValid(ent) then
                    local epos = ent:GetPos()
                    local r = ent:GetWaterRadius()
                    local surfZ = epos.z + ent:GetWaterHeight() + 6
                    local dz = ep.z - sp.z
                    local t, hit = 0, false
                    if sp.z >= surfZ and ep.z <= surfZ and math_abs(dz) > 0.001 then
                        t = (surfZ - sp.z) / dz
                        hit = true
                    elseif sp.z <= surfZ and sp.z >= (epos.z - 48) then
                        t = 0
                        hit = true
                    end
                    if hit then
                        t = math_Clamp(t, 0, 1)
                        local hx = sp.x + (ep.x - sp.x) * t
                        local hy = sp.y + (ep.y - sp.y) * t
                        local hz = sp.z + (ep.z - sp.z) * t
                        local dx = hx - epos.x
                        local dy = hy - epos.y
                        if (dx * dx + dy * dy) <= (r * r) then
                            tr.Hit = true
                            tr.HitPos = Vector(hx, hy, hz)
                            tr.HitNormal = Vector(0, 0, 1)
                            tr.Fraction = t
                            tr.MatType = MAT_SLOSH
                            tr.Entity = ent
                            return tr
                        end
                    end
                end
            end
            return tr
        end
    end
end

-- ============================================================================
-- ФИЗИКА ПЛАВАНИЯ И ВСПЛЕСКОВ (SHARED PREDICTION)
-- ============================================================================
hook.Add("SetupMove", "Ironclad_WaterOasis_SwimMove", function(ply, mv, cmd)
    if #IW.Zones == 0 then return end
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:GetMoveType() == MOVETYPE_NOCLIP then return end

    local pos = mv:GetOrigin()
    local zEnt, surfZ = IW.GetZoneAtPos(pos, 2)
    if not zEnt then
        if ply._IC_InCustomWater then
            ply._IC_InCustomWater = false
            if SERVER then
                ply:EmitSound("ambient/water/water_splash2.wav", 68, 105, 0.55)
            end
        end
        return
    end

    if not ply._IC_InCustomWater then
        ply._IC_InCustomWater = true
        if SERVER then
            ply:EmitSound("ambient/water/water_splash1.wav", 75, math.random(95, 110), 0.7)
            local ef = EffectData()
            ef:SetOrigin(Vector(pos.x, pos.y, surfZ))
            ef:SetScale(7)
            util.Effect("WaterSplash", ef, true, true)
        end
    end

    local h = zEnt:GetWaterHeight()
    local vel = mv:GetVelocity()

    if h <= 20 then
        vel.x = vel.x * 0.94
        vel.y = vel.y * 0.94
        mv:SetVelocity(vel)
        if SERVER and vel:Length2D() > 70 and (CurTime() - (ply._IC_NextWaterStep or 0)) > 0.45 then
            ply._IC_NextWaterStep = CurTime()
            ply:EmitSound("player/footsteps/slosh" .. math.random(1, 4) .. ".wav", 65, math.random(95, 108), 0.5)
            local ef = EffectData()
            ef:SetOrigin(Vector(pos.x, pos.y, surfZ))
            ef:SetScale(3.5)
            util.Effect("WaterRipple", ef, true, true)
        end
        return
    end

    local dt = FrameTime()
    if dt <= 0 or dt > 0.1 then dt = 0.015 end

    local aim = mv:GetMoveAngles()
    local fwd = aim:Forward()
    local right = aim:Right()
    local fMove = mv:GetForwardSpeed()
    local sMove = mv:GetSideSpeed()

    local wish = Vector(0, 0, 0)
    if fMove ~= 0 then wish = wish + fwd * (fMove > 0 and 1 or -1) end
    if sMove ~= 0 then wish = wish + right * (sMove > 0 and 1 or -1) end
    if wish:LengthSqr() > 0 then wish:Normalize() end

    local swimSpeed = 190
    vel = vel * (1 - math_Clamp(dt * 4.5, 0, 0.8))
    vel = vel + wish * (swimSpeed * dt * 5.0)

    if mv:KeyDown(IN_JUMP) then
        if pos.z > (surfZ - 26) then
            vel.z = 265
        else
            vel.z = math_min(vel.z + 420 * dt, 185)
        end
    elseif mv:KeyDown(IN_DUCK) then
        vel.z = math_max(vel.z - 380 * dt, -170)
    else
        local targetZ = surfZ - 36
        if pos.z < targetZ then
            vel.z = vel.z + 720 * dt
        else
            vel.z = (vel.z + 520 * dt) * 0.85
        end
    end

    if vel:Length() > 290 then
        vel = vel:GetNormalized() * 290
    end
    mv:SetVelocity(vel)
end)

-- ============================================================================
-- СЕРВЕР: СОХРАНЕНИЕ, КОМАНДЫ И НАДЁЖНАЯ СЕТЬ (JSON)
-- ============================================================================
if SERVER then
    util.AddNetworkString("IC_Water_OpenMenu")
    util.AddNetworkString("IC_Water_Action")
    util.AddNetworkString("IC_Water_Chat")

    local SAVE_DIR = "ironclad_water_oases"

    local function GetSavePath()
        local map = string.gsub(string.lower(game.GetMap() or "unknown"), "[^a-z0-9_%-]", "_")
        return SAVE_DIR .. "/" .. map .. ".json"
    end

    function IW.SendChat(target, msg, msgType)
        net.Start("IC_Water_Chat")
            net.WriteString(tostring(msg or ""))
            net.WriteUInt(tonumber(msgType) or 0, 4)
        if IsValid(target) then net.Send(target) else net.Broadcast() end
    end

    function IW.SaveMapZones()
        if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
        RebuildZoneCache()
        local data = {}
        for i = 1, #IW.Zones do
            local ent = IW.Zones[i]
            if IsValid(ent) then
                local p = ent:GetPos()
                data[#data + 1] = {
                    x = math_floor(p.x * 10) / 10,
                    y = math_floor(p.y * 10) / 10,
                    z = math_floor(p.z * 10) / 10,
                    r = ent:GetWaterRadius(),
                    h = ent:GetWaterHeight(),
                    s = ent:GetWaterStyle(),
                }
            end
        end
        file.Write(GetSavePath(), util.TableToJSON(data, true) or "[]")
    end

    function IW.LoadMapZones()
        local path = GetSavePath()
        if not file.Exists(path, "DATA") then return end
        local raw = file.Read(path, "DATA")
        local data = raw and util.JSONToTable(raw)
        if not istable(data) then return end

        for _, old in ipairs(ents.FindByClass("ic_water_oasis")) do
            if IsValid(old) then old:Remove() end
        end

        local loaded = 0
        for i = 1, math_min(#data, IW.MaxZonesPerMap) do
            local row = data[i]
            if istable(row) and tonumber(row.x) and tonumber(row.y) and tonumber(row.z) then
                local ent = ents.Create("ic_water_oasis")
                if IsValid(ent) then
                    ent:SetPos(Vector(tonumber(row.x), tonumber(row.y), tonumber(row.z)))
                    ent:SetAngles(Angle(0, 0, 0))
                    ent:Spawn()
                    ent:Activate()
                    ent:SetWaterRadius(math_Clamp(tonumber(row.r) or 210, 60, 600))
                    ent:SetWaterHeight(math_Clamp(tonumber(row.h) or 12, 4, 140))
                    ent:SetWaterStyle(math_Clamp(math_floor(tonumber(row.s) or 0), 0, 1))
                    loaded = loaded + 1
                end
            end
        end
        timer.Simple(0.1, RebuildZoneCache)
        if loaded > 0 then
            MsgC(Color(0, 224, 255), "[Ironclad Water V2.0] Загружено водных зон на карте: " .. loaded .. "\n")
        end
    end

    hook.Add("InitPostEntity", "Ironclad_WaterOasis_LoadInit", function()
        timer.Simple(1.5, IW.LoadMapZones)
    end)
    hook.Add("PostCleanupMap", "Ironclad_WaterOasis_LoadCleanup", function()
        timer.Simple(0.5, IW.LoadMapZones)
    end)

    hook.Add("PhysgunPickup", "Ironclad_WaterOasis_NoPhys", function(ply, ent)
        if IsValid(ent) and ent:GetClass() == "ic_water_oasis" then return false end
    end)
    hook.Add("CanTool", "Ironclad_WaterOasis_NoTool", function(ply, tr)
        if tr and IsValid(tr.Entity) and tr.Entity:GetClass() == "ic_water_oasis" then
            return IsWaterAdmin(ply)
        end
    end)

    local function SpawnZoneForPlayer(ply, rad, hgt, sty)
        RebuildZoneCache()
        if #IW.Zones >= IW.MaxZonesPerMap then
            IW.SendChat(ply, "Лимит водных зон на карте (" .. IW.MaxZonesPerMap .. "). Удалите лишнюю через !вода.", 2)
            return false
        end
        local tr = ply:GetEyeTrace()
        local spawnPos = (tr and tr.Hit and tr.HitPos:DistToSqr(ply:GetPos()) <= (1800 * 1800))
            and (tr.HitPos + Vector(0, 0, 1))
            or (ply:GetPos() + Vector(0, 0, 1))

        local ent = ents.Create("ic_water_oasis")
        if not IsValid(ent) then
            ply:ChatPrint("[ВОДА] Ошибка создания ic_water_oasis — проверьте папку lua/entities/ic_water_oasis/")
            return false
        end
        ent:SetPos(spawnPos)
        ent:SetAngles(Angle(0, 0, 0))
        ent:Spawn()
        ent:Activate()
        ent:SetWaterRadius(math_Clamp(tonumber(rad) or 210, 60, 600))
        ent:SetWaterHeight(math_Clamp(tonumber(hgt) or 12, 4, 140))
        ent:SetWaterStyle(math_Clamp(math_floor(tonumber(sty) or 0), 0, 1))
        IW.SaveMapZones()
        IW.SendChat(ply, string.format("Водная зона создана и сохранена (R=%d, H=%d)!", math_floor(rad), math_floor(hgt)), 1)
        return true
    end

    local function OpenWaterMenuFor(ply)
        if not IsWaterAdmin(ply) then
            IW.SendChat(ply, "Команда !вода доступна только Дедушке и администраторам.", 2)
            return
        end
        RebuildZoneCache()
        local payload = {}
        for i = 1, #IW.Zones do
            local e = IW.Zones[i]
            if IsValid(e) then
                local p = e:GetPos()
                payload[#payload + 1] = {
                    idx = e:EntIndex(),
                    r   = math_floor(e:GetWaterRadius()),
                    h   = math_floor(e:GetWaterHeight()),
                    s   = e:GetWaterStyle(),
                    x   = math_floor(p.x),
                    y   = math_floor(p.y),
                    z   = math_floor(p.z),
                }
            end
        end
        local json = util.TableToJSON(payload) or "[]"
        -- Небольшая задержка 0.05с чтобы окно чата точно закрылось до MakePopup()
        timer.Simple(0.05, function()
            if not IsValid(ply) then return end
            net.Start("IC_Water_OpenMenu")
                net.WriteString(json)
            net.Send(ply)
        end)
    end

    local RU_LOW = {
        ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
        ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
        ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
        ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
        ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
    }
    local function LowerRU(s)
        s = string.lower(tostring(s or ""))
        for u, l in pairs(RU_LOW) do s = string.gsub(s, u, l) end
        return s
    end

    hook.Add("PlayerSay", "Ironclad_WaterOasis_ChatCmd", function(ply, text)
        local low = string.Trim(LowerRU(text))
        if low == "!вода" or low == "/вода" or low == "!прорубь" or low == "/прорубь" or low == "!water" or low == "/water" then
            OpenWaterMenuFor(ply)
            return ""
        elseif low == "!поставитьводу" or low == "/поставитьводу" then
            if IsWaterAdmin(ply) then SpawnZoneForPlayer(ply, 210, 12, 0) end
            return ""
        elseif low == "!поставитькупель" or low == "/поставитькупель" then
            if IsWaterAdmin(ply) then SpawnZoneForPlayer(ply, 220, 74, 1) end
            return ""
        elseif low == "!очиститьводу" or low == "/очиститьводу" then
            if IsWaterAdmin(ply) then
                for _, e in ipairs(ents.FindByClass("ic_water_oasis")) do
                    if IsValid(e) then e:Remove() end
                end
                timer.Simple(0.05, IW.SaveMapZones)
                IW.SendChat(ply, "Все водные зоны на карте очищены!", 0)
            end
            return ""
        elseif low == "!удалитьводу" or low == "/удалитьводу" then
            if IsWaterAdmin(ply) then
                RebuildZoneCache()
                local best, bestD = nil, math.huge
                local ppos = ply:GetPos()
                for i = 1, #IW.Zones do
                    local e = IW.Zones[i]
                    if IsValid(e) then
                        local d = e:GetPos():DistToSqr(ppos)
                        if d < bestD then bestD = d; best = e end
                    end
                end
                if IsValid(best) then
                    best:Remove()
                    timer.Simple(0.05, IW.SaveMapZones)
                    IW.SendChat(ply, "Ближайшая водная зона удалена!", 0)
                else
                    IW.SendChat(ply, "На карте нет водных зон.", 2)
                end
            end
            return ""
        end
    end)

    concommand.Add("ic_water", function(ply)
        if IsValid(ply) then OpenWaterMenuFor(ply) end
    end)

    local lastNetUse = {}
    net.Receive("IC_Water_Action", function(_, ply)
        if not IsWaterAdmin(ply) then return end
        local sid = ply:SteamID()
        local now = CurTime()
        if (now - (lastNetUse[sid] or 0)) < 0.25 then return end
        lastNetUse[sid] = now

        local act = net.ReadString()
        if act == "spawn" then
            local rad = net.ReadFloat()
            local hgt = net.ReadFloat()
            local sty = net.ReadUInt(4)
            if SpawnZoneForPlayer(ply, rad, hgt, sty) then
                OpenWaterMenuFor(ply)
            end
        elseif act == "remove" then
            local idx = net.ReadUInt(16)
            local ent = Entity(idx)
            if IsValid(ent) and ent:GetClass() == "ic_water_oasis" then
                ent:Remove()
                timer.Simple(0.05, function()
                    IW.SaveMapZones()
                    if IsValid(ply) then
                        IW.SendChat(ply, "Водная зона удалена и карта пересохранена.", 0)
                        OpenWaterMenuFor(ply)
                    end
                end)
            end
        elseif act == "clear_all" then
            for _, e in ipairs(ents.FindByClass("ic_water_oasis")) do
                if IsValid(e) then e:Remove() end
            end
            timer.Simple(0.05, function()
                IW.SaveMapZones()
                if IsValid(ply) then
                    IW.SendChat(ply, "Все водные зоны на карте очищены.", 0)
                    OpenWaterMenuFor(ply)
                end
            end)
        end
    end)

    MsgC(Color(0, 224, 255), "[IRONCLAD WATER V2.0] Загружен! Команды: !вода, !прорубь, !поставитьводу, !поставитькупель, !удалитьводу, ic_water\n")
end

-- ============================================================================
-- КЛИЕНТ: ПОДВОДНЫЙ ЭФФЕКТ, ЧАТ И НЕОНОВОЕ МЕНЮ СОЗДАТЕЛЯ ВОДЫ
-- ============================================================================
if CLIENT then
    local C_TAG   = Color(0, 224, 255)
    local C_INFO  = Color(230, 244, 255)
    local C_OK    = Color(75, 255, 165)
    local C_ERR   = Color(255, 95, 110)
    local C_BG    = Color(10, 16, 28, 245)
    local C_CARD  = Color(18, 28, 46, 230)
    local C_LINE  = Color(0, 210, 255, 130)
    local C_BTN   = Color(0, 170, 220, 210)
    local C_BTNH  = Color(0, 220, 255, 245)
    local C_RED   = Color(210, 55, 75, 215)
    local C_REDH  = Color(255, 70, 90, 235)
    local C_SUB   = Color(235, 250, 255)


    -- Ультра-лёгкий 3D2D-рендер водных зон (0 mesh.Begin, 0 нагрузки на память 32-bit клиентов, 0 конфликтов с ULib)
    local COL_DEPTH_ICE   = Color(6, 30, 58, 235)
    local COL_DEPTH_OASIS = Color(4, 52, 74, 225)
    local COL_WATER_ICE   = Color(32, 155, 220, 155)
    local COL_WATER_OASIS = Color(24, 202, 220, 150)
    local COL_RIM_ICE     = Color(210, 242, 255, 220)
    local COL_RIM_OASIS   = Color(0, 235, 255, 200)
    local COL_RIPPLE      = Color(235, 252, 255, 110)

    local SEGS = 28
    local UNIT_POLY = {}
    for i = 0, SEGS - 1 do
        local a = (i / SEGS) * math.pi * 2
        UNIT_POLY[i + 1] = { x = math.cos(a), y = math.sin(a) }
    end

    local POLY_CACHE = {}
    local function GetCirclePoly(radius)
        local key = math_floor(radius)
        local poly = POLY_CACHE[key]
        if poly then return poly end
        poly = {}
        for i = 1, SEGS do
            poly[i] = { x = UNIT_POLY[i].x * key, y = UNIT_POLY[i].y * key }
        end
        POLY_CACHE[key] = poly
        return poly
    end

    local RENDER_DIST_SQR = 3200 * 3200
    local FLAT_ANG = Angle(0, 0, 0)
    local TMP_POS  = Vector(0, 0, 0)

    hook.Add("OnEntityCreated", "Ironclad_WaterOasis_CLCacheAdd", function(ent)
        if IsValid(ent) and ent:GetClass() == "ic_water_oasis" then
            timer.Simple(0.1, RebuildZoneCache)
        end
    end)
    hook.Add("EntityRemoved", "Ironclad_WaterOasis_CLCacheRem", function(ent)
        if IsValid(ent) and ent:GetClass() == "ic_water_oasis" then
            timer.Simple(0.1, RebuildZoneCache)
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "Ironclad_WaterOasis_RenderAll", function(bDepth, bSkybox)
        if bDepth or bSkybox then return end
        local zones = IW.Zones
        local count = #zones
        if count == 0 then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local lpPos = lp:GetPos()
        local t = CurTime()

        for zIdx = 1, count do
            local ent = zones[zIdx]
            if IsValid(ent) then
                local pos = ent:GetPos()
                if pos:DistToSqr(lpPos) <= RENDER_DIST_SQR then
                    local r = math_Clamp(ent:GetWaterRadius(), 60, 600)
                    local h = math_Clamp(ent:GetWaterHeight(), 4, 140)
                    local style = ent:GetWaterStyle()
                    local depthCol = (style == 1) and COL_DEPTH_OASIS or COL_DEPTH_ICE
                    local waterCol = (style == 1) and COL_WATER_OASIS or COL_WATER_ICE
                    local rimCol   = (style == 1) and COL_RIM_OASIS   or COL_RIM_ICE

                    -- 1. Тёмное дно + кромка на уровне льда
                    TMP_POS.x = pos.x; TMP_POS.y = pos.y; TMP_POS.z = pos.z + 1.2
                    cam.Start3D2D(TMP_POS, FLAT_ANG, 1)
                        draw.NoTexture()
                        surface.SetDrawColor(rimCol.r, rimCol.g, rimCol.b, rimCol.a)
                        surface.DrawPoly(GetCirclePoly(r * 1.04))
                        surface.SetDrawColor(depthCol.r, depthCol.g, depthCol.b, depthCol.a)
                        surface.DrawPoly(GetCirclePoly(r * 0.96))
                    cam.End3D2D()

                    -- 2. Живая верхняя поверхность воды + мягкие блики-круги
                    local waveZ = math.sin(t * 2.0 + zIdx) * 0.8
                    TMP_POS.x = pos.x; TMP_POS.y = pos.y; TMP_POS.z = pos.z + h + waveZ
                    cam.Start3D2D(TMP_POS, FLAT_ANG, 1)
                        draw.NoTexture()
                        surface.SetDrawColor(waterCol.r, waterCol.g, waterCol.b, waterCol.a)
                        surface.DrawPoly(GetCirclePoly(r))

                        local pulse = (t * 0.35 + zIdx * 0.27) % 1
                        local ripA = math_floor((1 - pulse) * 75)
                        if ripA > 6 then
                            surface.SetDrawColor(COL_RIPPLE.r, COL_RIPPLE.g, COL_RIPPLE.b, ripA)
                            surface.DrawPoly(GetCirclePoly(r * (0.15 + pulse * 0.72)))
                        end
                    cam.End3D2D()
                end
            end
        end
    end)

    hook.Add("HUDPaintBackground", "Ironclad_WaterOasis_UnderwaterTint", function()
        if #IW.Zones == 0 then return end
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then return end
        local zEnt = IW.GetZoneAtPos(lp:EyePos(), 0)
        if not zEnt or zEnt:GetWaterHeight() < 40 then return end

        surface.SetDrawColor(12, 95, 135, 95)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end)

    net.Receive("IC_Water_Chat", function()
        local msg = net.ReadString()
        local t = net.ReadUInt(4)
        local col = (t == 1) and C_OK or ((t == 2) and C_ERR or C_INFO)
        chat.AddText(C_TAG, "[ВОДНЫЙ ОАЗИС] ", col, msg)
    end)

    surface.CreateFont("IC_Water_Title", { font = "Roboto", size = 20, weight = 800, extended = true })
    surface.CreateFont("IC_Water_Text",  { font = "Roboto", size = 15, weight = 600, extended = true })
    surface.CreateFont("IC_Water_Small", { font = "Roboto", size = 13, weight = 500, extended = true })

    local activeFrame
    local function BuildWaterMenu(zones)
        if IsValid(activeFrame) then activeFrame:Remove() end

        local fr = vgui.Create("DFrame")
        activeFrame = fr
        fr:SetSize(560, 520)
        fr:Center()
        fr:SetTitle("")
        fr:ShowCloseButton(false)
        fr:MakePopup()
        fr.Paint = function(self, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C_BG)
            surface.SetDrawColor(C_LINE)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            draw.SimpleText("IRONCLAD | СОЗДАТЕЛЬ ВОДНЫХ ЗОН И ПРОРУБЕЙ", "IC_Water_Title", 18, 16, C_TAG)
            draw.SimpleText("Ставится ровно под прицел и сохраняется после рестарта", "IC_Water_Small", 18, 40, C_INFO)
        end

        local closeBtn = vgui.Create("DButton", fr)
        closeBtn:SetSize(30, 30)
        closeBtn:SetPos(fr:GetWide() - 40, 12)
        closeBtn:SetText("X")
        closeBtn:SetFont("IC_Water_Text")
        closeBtn:SetTextColor(color_white)
        closeBtn.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_RED or C_CARD)
        end
        closeBtn.DoClick = function() fr:Close() end

        local pCard = vgui.Create("DPanel", fr)
        pCard:SetPos(16, 68)
        pCard:SetSize(fr:GetWide() - 32, 168)
        pCard.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_CARD)
            draw.SimpleText("БЫСТРО ПОСТАВИТЬ ПОД ПРИЦЕЛ (РЫБАЛКА + ЛЕЙКА + ПЛАВАНИЕ):", "IC_Water_Small", 12, 10, C_TAG)
        end

        local bx, by = 12, 34
        for i = 1, #PRESETS do
            local pr = PRESETS[i]
            local b = vgui.Create("DButton", pCard)
            b:SetSize(162, 54)
            b:SetPos(bx, by)
            b:SetText("")
            b.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTNH or C_BTN)
                draw.SimpleText(pr.name, "IC_Water_Text", w * 0.5, 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                local sub = (pr.height >= 40) and ("R=" .. pr.radius .. " | Глуб. " .. pr.height) or ("R=" .. pr.radius .. " | На льду")
                draw.SimpleText(sub, "IC_Water_Small", w * 0.5, 38, C_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                net.Start("IC_Water_Action")
                    net.WriteString("spawn")
                    net.WriteFloat(pr.radius)
                    net.WriteFloat(pr.height)
                    net.WriteUInt(pr.style, 4)
                net.SendToServer()
            end
            bx = bx + 170
            if i == 3 then bx = 12; by = by + 64 end
        end

        local lCard = vgui.Create("DPanel", fr)
        lCard:SetPos(16, 248)
        lCard:SetSize(fr:GetWide() - 32, 212)
        lCard.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_CARD)
            draw.SimpleText("АКТИВНЫЕ ВОДНЫЕ ЗОНЫ НА КАРТЕ (" .. #zones .. " / " .. IW.MaxZonesPerMap .. "):", "IC_Water_Small", 12, 10, C_TAG)
        end

        local sc = vgui.Create("DScrollPanel", lCard)
        sc:SetPos(8, 32)
        sc:SetSize(lCard:GetWide() - 16, lCard:GetTall() - 40)

        if #zones == 0 then
            local empty = vgui.Create("DLabel", sc)
            empty:Dock(TOP)
            empty:SetTall(36)
            empty:SetFont("IC_Water_Text")
            empty:SetTextColor(C_INFO)
            empty:SetText("  Пока нет водных зон. Наведи прицел на лёд и выбери пресет выше!")
        else
            local lpPos = LocalPlayer():GetPos()
            for i = 1, #zones do
                local z = zones[i]
                local zpos = Vector(tonumber(z.x) or 0, tonumber(z.y) or 0, tonumber(z.z) or 0)
                local row = vgui.Create("DPanel", sc)
                row:Dock(TOP)
                row:DockMargin(2, 2, 2, 4)
                row:SetTall(38)
                row.Paint = function(self, w, h)
                    draw.RoundedBox(6, 0, 0, w, h, C_BG)
                    local mode = ((tonumber(z.h) or 0) >= 40) and "Купель (плавать)" or "Прорубь на льду"
                    local dist = math_floor(lpPos:Distance(zpos) / 40)
                    draw.SimpleText(string.format("#%d  %s  |  R=%d  |  %d м от вас", i, mode, math_floor(tonumber(z.r) or 200), dist), "IC_Water_Text", 12, h * 0.5, C_INFO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local del = vgui.Create("DButton", row)
                del:Dock(RIGHT)
                del:DockMargin(4, 5, 6, 5)
                del:SetWide(88)
                del:SetText("УДАЛИТЬ")
                del:SetFont("IC_Water_Small")
                del:SetTextColor(color_white)
                del.Paint = function(self, w, h)
                    draw.RoundedBox(5, 0, 0, w, h, self:IsHovered() and C_REDH or C_RED)
                end
                del.DoClick = function()
                    net.Start("IC_Water_Action")
                        net.WriteString("remove")
                        net.WriteUInt(tonumber(z.idx) or 0, 16)
                    net.SendToServer()
                end
            end
        end

        local clr = vgui.Create("DButton", fr)
        clr:SetPos(16, 470)
        clr:SetSize(fr:GetWide() - 32, 34)
        clr:SetText("ОЧИСТИТЬ ВСЕ ВОДНЫЕ ЗОНЫ НА ЭТОЙ КАРТЕ")
        clr:SetFont("IC_Water_Text")
        clr:SetTextColor(color_white)
        clr.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_REDH or C_RED)
        end
        clr.DoClick = function()
            net.Start("IC_Water_Action")
                net.WriteString("clear_all")
            net.SendToServer()
        end
    end

    net.Receive("IC_Water_OpenMenu", function()
        local raw = net.ReadString()
        local zones = util.JSONToTable(raw or "[]")
        if not istable(zones) then zones = {} end
        local ok, err = xpcall(function() BuildWaterMenu(zones) end, debug.traceback)
        if not ok then
            chat.AddText(C_ERR, "[ВОДА ОШИБКА UI] ", C_INFO, tostring(err))
        end
    end)
end

