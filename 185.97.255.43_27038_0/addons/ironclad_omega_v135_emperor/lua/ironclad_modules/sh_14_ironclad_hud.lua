-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_14_ironclad_hud.lua
-- ============================================================================
-- IRONCLAD ULTIMATE PLAYER HUD & GAME STUDIO V1.0
-- Сервер: "Дедушка | Песочница" | Модуль Ironclad Omega (Zero-Allocation Paint)
-- Установка (выбери 1 вариант):
--   Вариант А (рекомендуется): addons/ironclad_omega_v123/lua/ironclad_modules/sh_14_ironclad_hud.lua
--   Вариант Б (отдельно):      garrysmod/lua/autorun/sh_14_ironclad_hud.lua
-- Команды: !hud, !худ, hud_menu, ironclad_hud
-- ============================================================================

AddCSLuaFile()

_G.IronHUD = _G.IronHUD or {}
IronHUD.Version = "2.0.0 V130 GLOBAL STYLE + RANK"

-- ============================================================================
-- SERVER: РЕГИСТРАЦИЯ МОДУЛЯ В IRONCLAD + ЧАТ-КОМАНДА
-- ============================================================================
if SERVER then
    util.AddNetworkString("IronHUD_OpenMenu")

    local function RegisterHUDModule()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("ultimate_hud", {
                name    = "Ultimate HUD и Студия Игры V1.0",
                version = IronHUD.Version,
                author  = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronHUD_Register", RegisterHUDModule)
    timer.Simple(3, RegisterHUDModule)

    hook.Add("PlayerSay", "IronHUD_ServerChatOpen", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!hud" or low == "!худ" or low == "/hud" or low == "!прицел" or low == "!настройки" then
            net.Start("IronHUD_OpenMenu")
            net.Send(ply)
            return ""
        end
    end)
    return
end

-- ============================================================================
-- CLIENT: НАСТРОЙКИ, 10 ЖИВЫХ ТЕМ, 6 ВИДЖЕТОВ, ПРИЦЕЛ, 3-Е ЛИЦО И FPS-БУСТЕР
-- ============================================================================
local LocalPlayer = LocalPlayer
local IsValid     = IsValid
local CurTime     = CurTime
local FrameTime   = FrameTime
local ScrW        = ScrW
local ScrH        = ScrH
local Lerp        = Lerp
local math_Clamp  = math.Clamp
local math_floor  = math.floor
local math_max    = math.max
local math_sin    = math.sin
local math_abs    = math.abs
local draw_RoundedBox    = draw.RoundedBox
local draw_SimpleText    = draw.SimpleText
local surface_SetDrawColor   = surface.SetDrawColor
local surface_DrawRect       = surface.DrawRect
local surface_DrawOutlinedRect = surface.DrawOutlinedRect

local function S(x) return x * (ScrH() / 1080) end

-- Шрифты с поддержкой кириллицы (extended = true)
local function BuildHUDFonts(sc)
    local mult = math_Clamp(tonumber(sc) or 1.0, 0.65, 1.5)
    local function mk(name, sz, wt)
        surface.CreateFont(name, {
            font = "Roboto",
            size = math_max(11, math_floor(S(sz * mult) + 0.5)),
            weight = wt or 700,
            extended = true,
            antialias = true
        })
    end
    mk("IHUD_Big",   24, 900)
    mk("IHUD_Main",  19, 800)
    mk("IHUD_Sub",   15, 600)
    mk("IHUD_Small", 13, 600)

    -- Шрифты окна настроек (фиксированный комфортный размер)
    surface.CreateFont("IHUD_MTitle", { font = "Roboto", size = 25, weight = 900, extended = true, antialias = true })
    surface.CreateFont("IHUD_MTab",   { font = "Roboto", size = 16, weight = 800, extended = true, antialias = true })
    surface.CreateFont("IHUD_MSec",   { font = "Roboto", size = 17, weight = 800, extended = true, antialias = true })
    surface.CreateFont("IHUD_MText",  { font = "Roboto", size = 15, weight = 500, extended = true, antialias = true })
    surface.CreateFont("IHUD_MBtn",   { font = "Roboto", size = 15, weight = 800, extended = true, antialias = true })
end

-- Дефолтная конфигурация игрока
local function MakeDefaultCfg()
    local sw, sh = ScrW(), ScrH()
    return {
        enabled        = true,
        theme          = "neon",
        scale          = 1.0,
        alpha          = 225,
        radius         = 10,
        neonBorder     = true,
        lowHpPulse     = true,
        hideZeroArmor  = false,
        speedKmh       = true,

        -- Включение 6 виджетов
        showHP         = true,
        showArmor      = true,
        showAmmo       = true,
        showProfile    = true,
        showTelemetry  = true,
        showCompass    = true,

        -- Позиции 5 перетаскиваемых блоков (компас закреплен сверху по центру)
        hpX   = math_floor(S(26)),            hpY   = math_floor(sh - S(150)),
        arX   = math_floor(S(26)),            arY   = math_floor(sh - S(102)),
        profX = math_floor(S(26)),            profY = math_floor(sh - S(204)),
        amX   = math_floor(sw - S(300)),      amY   = math_floor(sh - S(116)),
        telX  = math_floor(sw - S(330)),      telY  = math_floor(S(22)),

        -- Студия прицела
        chEnabled   = false,
        chStyle     = "cross", -- cross | dot | circle | tshape
        chSize      = 8,
        chThick     = 2,
        chGap       = 4,
        chAlpha     = 240,
        chOutline   = true,
        chColor     = "cyan",

        -- Настройки игры и FPS-бустер
        fpsMulticore = false,
        fpsNo3DSky   = false,
        fpsNoShadows = false,
        vmFov        = 68,
        thirdPerson  = false,
        tpDist       = 105,
    }
end

local CFG_FILE = "ironclad_hud_v1.json"
local cfg = MakeDefaultCfg()

local function SaveCfg()
    file.Write(CFG_FILE, util.TableToJSON(cfg, true) or "{}")
end

local function LoadCfg()
    local def = MakeDefaultCfg()
    if file.Exists(CFG_FILE, "DATA") then
        local dec = util.JSONToTable(file.Read(CFG_FILE, "DATA") or "{}")
        if istable(dec) then
            for k, v in pairs(def) do
                if dec[k] ~= nil then cfg[k] = dec[k] else cfg[k] = v end
            end
        end
    end
    BuildHUDFonts(cfg.scale)
end
LoadCfg()

-- Пресеты раскладки
local function ApplyLayoutPreset(preset)
    local sw, sh = ScrW(), ScrH()
    if preset == "classic" then
        cfg.profX, cfg.profY = math_floor(S(26)), math_floor(sh - S(204))
        cfg.hpX,   cfg.hpY   = math_floor(S(26)), math_floor(sh - S(150))
        cfg.arX,   cfg.arY   = math_floor(S(26)), math_floor(sh - S(102))
        cfg.amX,   cfg.amY   = math_floor(sw - S(300)), math_floor(sh - S(116))
        cfg.telX,  cfg.telY  = math_floor(sw - S(330)), math_floor(S(22))
        cfg.showProfile, cfg.showTelemetry, cfg.showCompass = true, true, true
    elseif preset == "esports" then
        local cx = math_floor(sw * 0.5)
        cfg.hpX,   cfg.hpY   = math_floor(cx - S(310)), math_floor(sh - S(86))
        cfg.arX,   cfg.arY   = math_floor(cx + S(10)),  math_floor(sh - S(86))
        cfg.amX,   cfg.amY   = math_floor(sw - S(280)), math_floor(sh - S(96))
        cfg.profX, cfg.profY = math_floor(S(22)),       math_floor(S(22))
        cfg.telX,  cfg.telY  = math_floor(sw - S(320)), math_floor(S(22))
        cfg.showProfile, cfg.showTelemetry, cfg.showCompass = false, true, false
    elseif preset == "minimal" then
        cfg.hpX,   cfg.hpY   = math_floor(S(24)), math_floor(sh - S(94))
        cfg.arX,   cfg.arY   = math_floor(S(24)), math_floor(sh - S(50))
        cfg.amX,   cfg.amY   = math_floor(sw - S(260)), math_floor(sh - S(94))
        cfg.profX, cfg.profY = math_floor(S(24)), math_floor(sh - S(142))
        cfg.telX,  cfg.telY  = math_floor(sw - S(300)), math_floor(S(18))
        cfg.showProfile, cfg.showTelemetry, cfg.showCompass = false, true, false
    elseif preset == "streamer" then
        cfg.profX, cfg.profY = math_floor(S(24)), math_floor(S(22))
        cfg.hpX,   cfg.hpY   = math_floor(S(24)), math_floor(sh - S(140))
        cfg.arX,   cfg.arY   = math_floor(S(24)), math_floor(sh - S(92))
        cfg.amX,   cfg.amY   = math_floor(sw - S(290)), math_floor(sh - S(110))
        cfg.telX,  cfg.telY  = math_floor(sw - S(320)), math_floor(S(22))
        cfg.showProfile, cfg.showTelemetry, cfg.showCompass = true, true, true
    end
    SaveCfg()
end

-- Применение FPS-настроек клиента
local function ApplyGameSettings()
    RunConsoleCommand("gmod_mcore_test", cfg.fpsMulticore and "1" or "0")
    RunConsoleCommand("r_3dsky", cfg.fpsNo3DSky and "0" or "1")
    RunConsoleCommand("r_shadows", cfg.fpsNoShadows and "0" or "1")
    RunConsoleCommand("viewmodel_fov", tostring(math_floor(math_Clamp(cfg.vmFov or 68, 54, 90))))
end

-- ============================================================================
-- 10 АНИМИРОВАННЫХ ТЕМ (0 АЛЛОКАЦИЙ COLOR В HUDPAINT - ПЕРЕИСПОЛЬЗУЕМЫЙ БУФЕР!)
-- ============================================================================
local THEME_LIST = {
    { id = "neon",      name = "Неон Циан" },
    { id = "cyberpunk", name = "Киберпанк" },
    { id = "dark",      name = "Тёмный Графит" },
    { id = "gold",      name = "Император (Золото)" },
    { id = "rgb",       name = "Радужный RGB" },
    { id = "fire",      name = "Огненный" },
    { id = "ice",       name = "Ледяной" },
    { id = "matrix",    name = "Матрица" },
    { id = "blood",     name = "Кровавая Арена" },
    { id = "minimal",   name = "Ультра-Минимал" },
}

local function PulseVal(a, b, spd)
    return a + (b - a) * ((math_sin(CurTime() * spd) + 1) * 0.5)
end

-- Переиспользуемые Color-буферы (0 GC в HUDPaint!)
local dynBg     = Color(12, 16, 28, 225)
local dynAccent = Color(0, 220, 255, 255)
local dynHpCol  = Color(235, 65, 85, 255)
local dynChCol  = Color(0, 225, 255, 240)

local COL_BAR_BG  = Color(0, 0, 0, 150)
local COL_ARMOR   = Color(55, 165, 255, 255)
local COL_WHITE   = Color(245, 248, 255, 255)
local COL_MUTED   = Color(175, 194, 222, 255)
local COL_GOLD    = Color(255, 198, 48, 255)
local COL_GREEN   = Color(42, 232, 138, 255)
local COL_YELLOW  = Color(255, 210, 60, 255)
local COL_RED     = Color(255, 72, 92, 255)
local COL_CYAN    = Color(0, 220, 255, 255)
local COL_PURPLE  = Color(195, 95, 255, 255)
local COL_BLACK   = Color(0, 0, 0, 220)
local COL_EDIT_OK = Color(0, 255, 150, 255)
local COL_M_BG    = Color(9, 13, 24, 248)
local COL_M_HDR   = Color(15, 21, 38, 255)
local COL_M_CARD  = Color(19, 27, 48, 246)
local COL_M_HOV   = Color(30, 42, 72, 252)
local COL_M_DARK  = Color(10, 14, 26, 255)

local CH_PALETTE = {
    cyan   = { 0, 225, 255 },
    green  = { 45, 245, 130 },
    gold   = { 255, 200, 45 },
    red    = { 255, 65, 85 },
    purple = { 205, 95, 255 },
    white  = { 255, 255, 255 },
}

local function ComputeThemeColors(id, alpha, outBg, outAcc)
    outBg.a = alpha or 225
    outAcc.a = 255
    if id == "neon" then
        outBg.r, outBg.g, outBg.b = 10, 18, 34
        outAcc.r, outAcc.g, outAcc.b = 0, PulseVal(160, 235, 2.2), 255
    elseif id == "cyberpunk" then
        outBg.r, outBg.g, outBg.b = PulseVal(18, 34, 1.5), 10, PulseVal(38, 68, 1.5)
        outAcc.r, outAcc.g, outAcc.b = 220, 75, 255
    elseif id == "rgb" then
        local h = (CurTime() * 55) % 360
        local c = HSVToColor(h, 0.85, 0.95)
        outBg.r, outBg.g, outBg.b = 14, 16, 24
        outAcc.r, outAcc.g, outAcc.b = c.r, c.g, c.b
    elseif id == "fire" then
        outBg.r, outBg.g, outBg.b = 30, 12, 10
        outAcc.r, outAcc.g, outAcc.b = 255, PulseVal(90, 165, 3.0), 30
    elseif id == "ice" then
        outBg.r, outBg.g, outBg.b = 14, 26, 40
        outAcc.r, outAcc.g, outAcc.b = 135, PulseVal(210, 245, 2.0), 255
    elseif id == "matrix" then
        outBg.r, outBg.g, outBg.b = 6, 18, 10
        outAcc.r, outAcc.g, outAcc.b = 20, PulseVal(175, 255, 3.5), 90
    elseif id == "blood" then
        outBg.r, outBg.g, outBg.b = 26, 8, 12
        outAcc.r, outAcc.g, outAcc.b = PulseVal(190, 255, 2.4), 38, 62
    elseif id == "gold" then
        outBg.r, outBg.g, outBg.b = 24, 20, 12
        outAcc.r, outAcc.g, outAcc.b = 255, PulseVal(185, 220, 2.0), 48
    elseif id == "minimal" then
        outBg.r, outBg.g, outBg.b = 8, 8, 10
        outAcc.r, outAcc.g, outAcc.b = 215, 220, 230
    else -- dark
        outBg.r, outBg.g, outBg.b = 18, 20, 28
        outAcc.r, outAcc.g, outAcc.b = 110, 145, 210
    end
end

-- Скрытие стандартного HL2 HUD (и прицела, если включен кастомный)
local HIDE_DEFAULT = {
    CHudHealth        = true,
    CHudBattery       = true,
    CHudAmmo          = true,
    CHudSecondaryAmmo = true,
}

hook.Add("HUDShouldDraw", "IronHUD_HideDefault", function(name)
    if not cfg.enabled then return end
    if HIDE_DEFAULT[name] then return false end
    if name == "CHudCrosshair" and cfg.chEnabled then return false end
end)

-- Третье лицо (Third-Person)
local tpView = {}
local VEC_TP_MIN = Vector(-6, -6, -6)
local VEC_TP_MAX = Vector(6, 6, 6)
hook.Add("CalcView", "IronHUD_ThirdPerson", function(ply, pos, angles, fov)
    if not cfg.thirdPerson or not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
    local dist = math_Clamp(tonumber(cfg.tpDist) or 105, 50, 190)
    local tr = util.TraceHull({
        start  = pos,
        endpos = pos - angles:Forward() * dist + angles:Right() * 14 + angles:Up() * 6,
        mins   = VEC_TP_MIN,
        maxs   = VEC_TP_MAX,
        filter = ply,
    })
    tpView.origin = tr.HitPos
    tpView.angles = angles
    tpView.fov = fov
    tpView.drawviewer = true
    return tpView
end)

-- ============================================================================
-- DRAG & DROP РЕЖИМ ПЕРЕМЕЩЕНИЯ ВСЕХ 5 ВИДЖЕТОВ
-- ============================================================================
local editMode = false
local draggingKey = nil
local dragOffX, dragOffY = 0, 0

local function GetBoxDims()
    local sc = cfg.scale or 1.0
    return {
        hp   = { w = S(300 * sc), h = S(38 * sc) },
        ar   = { w = S(300 * sc), h = S(38 * sc) },
        prof = { w = S(300 * sc), h = S(44 * sc) },
        am   = { w = S(268 * sc), h = S(82 * sc) },
        tel  = { w = S(306 * sc), h = S(40 * sc) },
    }
end

local function PointInRect(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

hook.Add("Think", "IronHUD_DragHandler", function()
    if not editMode then return end
    local mx, my = gui.MousePos()
    local dims = GetBoxDims()

    if input.IsMouseDown(MOUSE_LEFT) then
        if not draggingKey then
            local checks = {
                { key = "hp",   show = cfg.showHP },
                { key = "ar",   show = cfg.showArmor },
                { key = "prof", show = cfg.showProfile },
                { key = "am",   show = cfg.showAmmo },
                { key = "tel",  show = cfg.showTelemetry },
            }
            for i = 1, #checks do
                local c = checks[i]
                if c.show then
                    local bx, by = cfg[c.key .. "X"], cfg[c.key .. "Y"]
                    local d = dims[c.key]
                    if PointInRect(mx, my, bx, by, d.w, d.h) then
                        draggingKey = c.key
                        dragOffX = mx - bx
                        dragOffY = my - by
                        break
                    end
                end
            end
        else
            local d = dims[draggingKey]
            cfg[draggingKey .. "X"] = math_floor(math_Clamp(mx - dragOffX, 4, ScrW() - d.w - 4))
            cfg[draggingKey .. "Y"] = math_floor(math_Clamp(my - dragOffY, 4, ScrH() - d.h - 4))
        end
    else
        if draggingKey then
            SaveCfg()
            draggingKey = nil
        end
    end
end)

-- ============================================================================
-- ГЛАВНЫЙ HUDPAINT (0 АЛЛОКАЦИЙ, ПЛАВНЫЕ АНИМАЦИИ, КОМПАС, ПРИЦЕЛ)
-- ============================================================================
local smoothHP, smoothAR = 100, 0
local fpsDisplay, nextFpsUpd = 60, 0

local COMPASS_DIRS = {
    { deg = 0,   txt = "N"  }, { deg = 45,  txt = "NE" },
    { deg = 90,  txt = "E"  }, { deg = 135, txt = "SE" },
    { deg = 180, txt = "S"  }, { deg = 225, txt = "SW" },
    { deg = 270, txt = "W"  }, { deg = 315, txt = "NW" },
}

local function DrawGlassBox(x, y, w, h, rad)
    draw_RoundedBox(rad, x, y, w, h, dynBg)
    if cfg.neonBorder then
        surface_SetDrawColor(dynAccent.r, dynAccent.g, dynAccent.b, 200)
        surface_DrawRect(x + rad, y, w - rad * 2, 2)
    end
    if editMode then
        surface_SetDrawColor(COL_EDIT_OK)
        surface_DrawOutlinedRect(x, y, w, h, 2)
    end
end

local function DrawCustomCrosshair()
    if not cfg.chEnabled then return end
    local cx, cy = ScrW() * 0.5, ScrH() * 0.5
    local sz  = math_floor(cfg.chSize or 8)
    local th  = math_floor(cfg.chThick or 2)
    local gap = math_floor(cfg.chGap or 4)
    local half = math_floor(th * 0.5)
    local pal = CH_PALETTE[cfg.chColor] or CH_PALETTE.cyan
    dynChCol.r, dynChCol.g, dynChCol.b, dynChCol.a = pal[1], pal[2], pal[3], math_floor(cfg.chAlpha or 240)

    local function RectOut(x, y, w, h)
        if cfg.chOutline then
            surface_SetDrawColor(COL_BLACK)
            surface_DrawRect(x - 1, y - 1, w + 2, h + 2)
        end
        surface_SetDrawColor(dynChCol)
        surface_DrawRect(x, y, w, h)
    end

    if cfg.chStyle == "dot" then
        RectOut(cx - half - 1, cy - half - 1, th + 2, th + 2)
    elseif cfg.chStyle == "circle" then
        surface.DrawCircle(cx, cy, sz + gap, dynChCol.r, dynChCol.g, dynChCol.b, dynChCol.a)
        RectOut(cx - 1, cy - 1, 2, 2)
    else
        -- cross или tshape
        RectOut(cx - gap - sz, cy - half, sz, th)
        RectOut(cx + gap, cy - half, sz, th)
        RectOut(cx - half, cy + gap, th, sz)
        if cfg.chStyle ~= "tshape" then
            RectOut(cx - half, cy - gap - sz, th, sz)
        end
    end
end

hook.Add("HUDPaint", "IronHUD_MainDraw", function()
    if not cfg.enabled then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    ComputeThemeColors(cfg.theme, cfg.alpha, dynBg, dynAccent)
    local rad = math_floor(cfg.radius or 10)
    local dims = GetBoxDims()
    local ft = FrameTime()

    if CurTime() >= nextFpsUpd then
        nextFpsUpd = CurTime() + 0.35
        fpsDisplay = (ft and ft > 0.0001) and math_Clamp(math_floor(1 / ft), 0, 999) or 60
    end

    local hp = math_max(0, ply:Health())
    local maxHp = math_max(1, ply:GetMaxHealth())
    local ar = math_max(0, ply:Armor())
    smoothHP = Lerp(math_Clamp(ft * 8, 0.01, 1), smoothHP, hp)
    smoothAR = Lerp(math_Clamp(ft * 8, 0.01, 1), smoothAR, ar)

    -- 1. ВИДЖЕТ ПРОФИЛЯ (Ник + Ранг + PointShop 1)
    if cfg.showProfile then
        local d = dims.prof
        local x, y = cfg.profX, cfg.profY
        DrawGlassBox(x, y, d.w, d.h, rad)
        local grp = string.upper(tostring(ply:GetUserGroup() or "user"))
        local pts = (ply.PS_GetPoints and ply:PS_GetPoints()) or nil
        draw_SimpleText(ply:Nick(), "IHUD_Main", x + 12, y + d.h * 0.34, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(grp, "IHUD_Small", x + d.w - 12, y + d.h * 0.34, dynAccent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        if pts then
            draw_SimpleText("Баланс: " .. string.Comma(math_floor(pts)) .. " PTS", "IHUD_Small", x + 12, y + d.h * 0.72, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw_SimpleText("Дедушка | Песочница", "IHUD_Small", x + 12, y + d.h * 0.72, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- 2. ВИДЖЕТ HP
    if cfg.showHP then
        local d = dims.hp
        local x, y = cfg.hpX, cfg.hpY
        DrawGlassBox(x, y, d.w, d.h, rad)
        local pad = 6
        local bw, bh = d.w - pad * 2, d.h - pad * 2
        draw_RoundedBox(6, x + pad, y + pad, bw, bh, COL_BAR_BG)
        local frac = math_Clamp(smoothHP / maxHp, 0, 1)
        if cfg.lowHpPulse and hp <= 25 then
            dynHpCol.r, dynHpCol.g, dynHpCol.b = PulseVal(180, 255, 8), 35, 55
        else
            dynHpCol.r, dynHpCol.g, dynHpCol.b = 225, 62, 82
        end
        if frac > 0.005 then
            draw_RoundedBox(6, x + pad, y + pad, bw * frac, bh, dynHpCol)
        end
        draw_SimpleText("HP", "IHUD_Sub", x + 14, y + d.h * 0.5, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(tostring(hp), "IHUD_Main", x + d.w - 14, y + d.h * 0.5, COL_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- 3. ВИДЖЕТ БРОНИ
    if cfg.showArmor and (not cfg.hideZeroArmor or ar > 0 or editMode) then
        local d = dims.ar
        local x, y = cfg.arX, cfg.arY
        DrawGlassBox(x, y, d.w, d.h, rad)
        local pad = 6
        local bw, bh = d.w - pad * 2, d.h - pad * 2
        draw_RoundedBox(6, x + pad, y + pad, bw, bh, COL_BAR_BG)
        local frac = math_Clamp(smoothAR / 100, 0, 1)
        if frac > 0.005 then
            draw_RoundedBox(6, x + pad, y + pad, bw * frac, bh, COL_ARMOR)
        end
        draw_SimpleText("БРОНЯ", "IHUD_Sub", x + 14, y + d.h * 0.5, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(tostring(ar), "IHUD_Main", x + d.w - 14, y + d.h * 0.5, COL_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- 4. ВИДЖЕТ ОРУЖИЯ И ПАТРОНОВ
    if cfg.showAmmo then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) or editMode then
            local d = dims.am
            local x, y = cfg.amX, cfg.amY
            DrawGlassBox(x, y, d.w, d.h, rad)
            local wName = IsValid(wep) and (wep:GetPrintName() or wep:GetClass()) or "Оружие"
            local clip = IsValid(wep) and wep:Clip1() or 0
            local pType = IsValid(wep) and wep:GetPrimaryAmmoType() or -1
            local reserve = (pType >= 0) and ply:GetAmmoCount(pType) or 0
            local sType = IsValid(wep) and wep:GetSecondaryAmmoType() or -1
            local secAmmo = (sType >= 0) and ply:GetAmmoCount(sType) or 0

            draw_SimpleText(string.sub(wName, 1, 24), "IHUD_Sub", x + 14, y + d.h * 0.28, dynAccent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if clip >= 0 then
                draw_SimpleText(tostring(clip), "IHUD_Big", x + 14, y + d.h * 0.68, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw_SimpleText("/ " .. tostring(reserve), "IHUD_Main", x + 76, y + d.h * 0.70, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            elseif reserve > 0 then
                draw_SimpleText(tostring(reserve), "IHUD_Big", x + 14, y + d.h * 0.68, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw_SimpleText("ГОТОВО", "IHUD_Sub", x + 14, y + d.h * 0.68, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if secAmmo > 0 then
                draw_SimpleText("ALT: " .. secAmmo, "IHUD_Small", x + d.w - 14, y + d.h * 0.70, COL_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- 5. ВИДЖЕТ ТЕЛЕМЕТРИИ (FPS / PING / СКОРОСТЬ / ВРЕМЯ)
    if cfg.showTelemetry then
        local d = dims.tel
        local x, y = cfg.telX, cfg.telY
        DrawGlassBox(x, y, d.w, d.h, rad)
        local fpsCol = (fpsDisplay >= 55) and COL_GREEN or ((fpsDisplay >= 30) and COL_YELLOW or COL_RED)
        local ping = ply:Ping()
        local vel = ply:GetVelocity():Length2D()
        local spdTxt = cfg.speedKmh and (math_floor(vel * 0.06858) .. " км/ч") or (math_floor(vel) .. " u/s")
        local tm = os.date("%H:%M")

        draw_SimpleText("FPS " .. fpsDisplay, "IHUD_Sub", x + 12, y + d.h * 0.5, fpsCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(ping .. "ms", "IHUD_Sub", x + d.w * 0.34, y + d.h * 0.5, COL_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(spdTxt, "IHUD_Sub", x + d.w * 0.56, y + d.h * 0.5, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(tm, "IHUD_Sub", x + d.w - 12, y + d.h * 0.5, COL_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- 6. ТАКТИЧЕСКИЙ КОМПАС СВЕРХУ ПО ЦЕНТРУ
    if cfg.showCompass then
        local sw = ScrW()
        local cw, ch = S(280), S(28)
        local cx, cy = (sw - cw) * 0.5, S(12)
        draw_RoundedBox(8, cx, cy, cw, ch, dynBg)
        local yaw = (360 - (ply:EyeAngles().y % 360)) % 360
        for i = 1, #COMPASS_DIRS do
            local dir = COMPASS_DIRS[i]
            local diff = ((dir.deg - yaw + 540) % 360) - 180
            if math_abs(diff) <= 65 then
                local px = sw * 0.5 + (diff / 65) * (cw * 0.44)
                draw_SimpleText(dir.txt, "IHUD_Small", px, cy + ch * 0.5, (dir.txt == "N") and COL_RED or COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        draw_SimpleText(tostring(math_floor(yaw)), "IHUD_Small", sw * 0.5, cy + ch + 8, dynAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    DrawCustomCrosshair()
end)

-- ============================================================================
-- НЕОНОВАЯ СТУДИЯ НАСТРОЕК HUD И ИГРЫ (!hud / !худ / ironclad_hud)
-- ============================================================================
local hudFrame = nil

local function OpenHUDStudio()
    if IsValid(hudFrame) then hudFrame:Remove() end
    local fw, fh = math.min(920, ScrW() - 40), math.min(660, ScrH() - 40)

    local f = vgui.Create("DFrame")
    hudFrame = f
    f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
    f:DockPadding(14, 74, 14, 14)

    f.OnClose = function()
        if editMode then
            editMode = false
            SaveCfg()
            chat.AddText(COL_CYAN, "[IronHUD] ", COL_GREEN, "Позиции HUD сохранены!")
        end
    end

    f.Paint = function(s, w, h)
        draw_RoundedBox(14, 0, 0, w, h, COL_M_BG)
        draw.RoundedBoxEx(14, 0, 0, w, 64, COL_M_HDR, true, true, false, false)
        surface_SetDrawColor(COL_CYAN); surface_DrawRect(0, 62, w, 2)
        draw_SimpleText("СТУДИЯ HUD И НАСТРОЙКИ ИГРЫ - IRONCLAD", "IHUD_MTitle", 20, 32, COL_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bBack = vgui.Create("DButton", f)
    bBack:SetSize(148, 34); bBack:SetPos(fw - 208, 15); bBack:SetText("")

    local bFpsTop = vgui.Create("DButton", f)
    bFpsTop:SetSize(156, 34); bFpsTop:SetPos(fw - 372, 15); bFpsTop:SetText("")
    bFpsTop.Paint = function(s, w, h)
        draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_GREEN or COL_M_CARD)
        surface_SetDrawColor(COL_GREEN); surface_DrawOutlinedRect(0, 0, w, h, 1)
        draw_SimpleText("FPS BOOSTER", "IHUD_MBtn", w / 2, h / 2, s:IsHovered() and COL_M_DARK or COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bFpsTop.DoClick = function()
        f:Close()
        if _G.IronFPS and _G.IronFPS.OpenMenu then
            _G.IronFPS.OpenMenu()
        else
            RunConsoleCommand("fps_menu")
        end
    end
    bBack.Paint = function(s, w, h)
        draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_CYAN or COL_M_CARD)
        surface_SetDrawColor(COL_CYAN); surface_DrawOutlinedRect(0, 0, w, h, 1)
        draw_SimpleText("<- В ХАБ [F7]", "IHUD_MBtn", w / 2, h / 2, s:IsHovered() and COL_M_DARK or COL_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bBack.DoClick = function() f:Close(); RunConsoleCommand("ironclad_hub") end

    local bX = vgui.Create("DButton", f)
    bX:SetSize(38, 34); bX:SetPos(fw - 50, 15); bX:SetText("X"); bX:SetFont("IHUD_MTab"); bX:SetTextColor(COL_WHITE)
    bX.Paint = function(s, w, h) draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_RED or COL_M_CARD) end
    bX.DoClick = function() f:Close() end

    local nav = vgui.Create("DPanel", f); nav:Dock(TOP); nav:SetTall(40); nav:DockMargin(0, 0, 0, 10); nav.Paint = function() end
    local body = vgui.Create("DPanel", f); body:Dock(FILL); body.Paint = function() end

    local activeTab = 1
    local BuildTab

    local function AddTab(lbl, idx, col)
        local b = vgui.Create("DButton", nav)
        b:Dock(LEFT); b:SetWide(210); b:DockMargin(0, 0, 8, 0); b:SetText("")
        b.Paint = function(s, w, h)
            local act = (activeTab == idx)
            draw_RoundedBox(8, 0, 0, w, h, act and COL_M_HOV or COL_M_CARD)
            surface_SetDrawColor(act and col or COL_MUTED); surface_DrawRect(8, h - 3, w - 16, act and 3 or 1)
            draw_SimpleText(lbl, "IHUD_MTab", w / 2, h / 2, act and col or COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() activeTab = idx; BuildTab() end
    end

    AddTab("1. ВИДЖЕТЫ И МАКЕТ", 1, COL_CYAN)
    AddTab("2. 10 ЖИВЫХ ТЕМ",    2, COL_PURPLE)
    AddTab("3. СТУДИЯ ПРИЦЕЛА", 3, COL_GOLD)
    AddTab("4. ИГРА И FPS",     4, COL_GREEN)

    local function MkBtn(parent, txt, col, fn)
        local b = vgui.Create("DButton", parent)
        b:Dock(TOP); b:SetTall(38); b:DockMargin(0, 0, 6, 8); b:SetText("")
        b.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_WHITE or col)
            draw_SimpleText(txt, "IHUD_MBtn", w / 2, h / 2, COL_M_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = fn
        return b
    end

    local function MkToggle(parent, lbl, key, onChange)
        local cb = vgui.Create("DCheckBoxLabel", parent)
        cb:Dock(TOP); cb:DockMargin(4, 3, 4, 5)
        cb:SetText(lbl); cb:SetFont("IHUD_MText"); cb:SetTextColor(COL_WHITE)
        cb:SetValue(cfg[key] and 1 or 0)
        cb.OnChange = function(_, v)
            cfg[key] = v
            SaveCfg()
            if onChange then onChange(v) end
        end
        return cb
    end

    local function MkSlider(parent, lbl, key, minV, maxV, dec, onChange)
        local s = vgui.Create("DNumSlider", parent)
        s:Dock(TOP); s:SetTall(34); s:DockMargin(4, 2, 8, 4)
        s:SetText(lbl); s:SetMin(minV); s:SetMax(maxV); s:SetDecimals(dec or 0)
        s:SetValue(tonumber(cfg[key]) or minV)
        s.Label:SetFont("IHUD_MText"); s.Label:SetTextColor(COL_WHITE)
        s.OnValueChanged = function(_, v)
            cfg[key] = v
            SaveCfg()
            if onChange then onChange(v) end
        end
        return s
    end

    BuildTab = function()
        body:Clear()
        local sc = vgui.Create("DScrollPanel", body); sc:Dock(FILL)

        if activeTab == 1 then
            MkBtn(sc, editMode and "ВЫКЛЮЧИТЬ РЕЖИМ ПЕРЕМЕЩЕНИЯ (СОХРАНИТЬ)" or "ВКЛЮЧИТЬ РЕЖИМ ПЕРЕМЕЩЕНИЯ БЛОКОВ МЫШКОЙ", editMode and COL_RED or COL_GREEN, function()
                editMode = not editMode
                chat.AddText(COL_CYAN, "[IronHUD] ", COL_WHITE, editMode and "Перетаскивай блоки HUD мышкой прямо по экрану!" or "Режим перемещения выключен.")
                BuildTab()
            end)

            local pRow = vgui.Create("DPanel", sc); pRow:Dock(TOP); pRow:SetTall(40); pRow:DockMargin(0, 2, 6, 10); pRow.Paint = function() end
            local presets = {
                { id = "classic",  lbl = "КЛАССИКА",   col = COL_CYAN },
                { id = "esports",  lbl = "КИБЕРСПОРТ", col = COL_GOLD },
                { id = "minimal",  lbl = "МИНИМАЛИЗМ", col = COL_PURPLE },
                { id = "streamer", lbl = "СТРИМЕР",    col = COL_GREEN },
            }
            for _, pr in ipairs(presets) do
                local pb = vgui.Create("DButton", pRow)
                pb:Dock(LEFT); pb:SetWide(205); pb:DockMargin(0, 0, 8, 0); pb:SetText("")
                pb.Paint = function(s, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and pr.col or COL_M_CARD)
                    surface_SetDrawColor(pr.col); surface_DrawOutlinedRect(0, 0, w, h, 1)
                    draw_SimpleText(pr.lbl, "IHUD_MBtn", w / 2, h / 2, s:IsHovered() and COL_M_DARK or pr.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                pb.DoClick = function() ApplyLayoutPreset(pr.id); BuildTab() end
            end

            MkToggle(sc, "Включить кастомный HUD Ironclad", "enabled")
            MkSlider(sc, "Размер HUD (масштаб):", "scale", 0.65, 1.45, 2, function(v) BuildHUDFonts(v) end)
            MkSlider(sc, "Прозрачность фона:", "alpha", 40, 255, 0)
            MkSlider(sc, "Скругление углов:", "radius", 0, 16, 0)

            MkToggle(sc, "Показывать Здоровье (HP)", "showHP")
            MkToggle(sc, "Показывать Броню (Armor)", "showArmor")
            MkToggle(sc, "Скрывать Броню, когда она равна 0", "hideZeroArmor")
            MkToggle(sc, "Показывать Оружие и Патроны", "showAmmo")
            MkToggle(sc, "Показывать Профиль (Ник, Ранг, PointShop PTS)", "showProfile")
            MkToggle(sc, "Показывать Телеметрию (FPS, Пинг, Скорость, Время)", "showTelemetry")
            MkToggle(sc, "Показывать скорость в км/ч (выкл = u/s)", "speedKmh")
            MkToggle(sc, "Показывать Тактический Компас сверху", "showCompass")
            MkToggle(sc, "Неоновая полоска сверху каждого блока", "neonBorder")
            MkToggle(sc, "Пульсация красным при низком HP (<= 25)", "lowHpPulse")

            MkBtn(sc, "СБРОСИТЬ ВСЕ НАСТРОЙКИ ПО УМОЛЧАНИЮ", COL_RED, function()
                cfg = MakeDefaultCfg()
                BuildHUDFonts(cfg.scale)
                SaveCfg()
                BuildTab()
            end)

        elseif activeTab == 2 then
            local pBg, pAcc = Color(0, 0, 0), Color(0, 0, 0)
            for _, th in ipairs(THEME_LIST) do
                local tb = vgui.Create("DButton", sc)
                tb:Dock(TOP); tb:SetTall(44); tb:DockMargin(0, 0, 6, 8); tb:SetText("")
                tb.Paint = function(s, w, h)
                    ComputeThemeColors(th.id, 240, pBg, pAcc)
                    draw_RoundedBox(10, 0, 0, w, h, pBg)
                    surface_SetDrawColor(pAcc)
                    surface_DrawRect(0, 0, 8, h)
                    if cfg.theme == th.id then
                        surface_DrawOutlinedRect(0, 0, w, h, 2)
                    end
                    draw_SimpleText(th.name .. (cfg.theme == th.id and "  [АКТИВНА]" or ""), "IHUD_MSec", 20, h / 2, pAcc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                tb.DoClick = function()
                    cfg.theme = th.id
                    SaveCfg()
                    surface.PlaySound("buttons/button14.wav")
                end
            end

        elseif activeTab == 3 then
            MkToggle(sc, "Включить кастомный прицел (скрывает стандартный)", "chEnabled")
            MkToggle(sc, "Чёрная обводка прицела (лучше видно на светлом)", "chOutline")

            local sRow = vgui.Create("DPanel", sc); sRow:Dock(TOP); sRow:SetTall(38); sRow:DockMargin(0, 4, 6, 8); sRow.Paint = function() end
            for _, st in ipairs({ { id="cross", lbl="КРЕСТ" }, { id="dot", lbl="ТОЧКА" }, { id="circle", lbl="КРУГ" }, { id="tshape", lbl="T-ПРИЦЕЛ" } }) do
                local b = vgui.Create("DButton", sRow)
                b:Dock(LEFT); b:SetWide(195); b:DockMargin(0, 0, 8, 0); b:SetText("")
                b.Paint = function(s, w, h)
                    local act = (cfg.chStyle == st.id)
                    draw_RoundedBox(8, 0, 0, w, h, act and COL_GOLD or COL_M_CARD)
                    draw_SimpleText(st.lbl, "IHUD_MBtn", w / 2, h / 2, act and COL_M_DARK or COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function() cfg.chStyle = st.id; SaveCfg() end
            end

            local cRow = vgui.Create("DPanel", sc); cRow:Dock(TOP); cRow:SetTall(36); cRow:DockMargin(0, 2, 6, 10); cRow.Paint = function() end
            for _, cl in ipairs({ { id="cyan", lbl="Циан", c=COL_CYAN }, { id="green", lbl="Зелёный", c=COL_GREEN }, { id="gold", lbl="Золотой", c=COL_GOLD }, { id="red", lbl="Красный", c=COL_RED }, { id="purple", lbl="Фиолет", c=COL_PURPLE }, { id="white", lbl="Белый", c=COL_WHITE } }) do
                local b = vgui.Create("DButton", cRow)
                b:Dock(LEFT); b:SetWide(130); b:DockMargin(0, 0, 8, 0); b:SetText("")
                b.Paint = function(s, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, cl.c)
                    if cfg.chColor == cl.id then surface_SetDrawColor(COL_M_DARK); surface_DrawOutlinedRect(2, 2, w - 4, h - 4, 2) end
                    draw_SimpleText(cl.lbl, "IHUD_MBtn", w / 2, h / 2, COL_M_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function() cfg.chColor = cl.id; SaveCfg() end
            end

            MkSlider(sc, "Размер лучей / круга:", "chSize", 2, 24, 0)
            MkSlider(sc, "Толщина линий:", "chThick", 1, 6, 0)
            MkSlider(sc, "Зазор в центре (Gap):", "chGap", 0, 18, 0)
            MkSlider(sc, "Прозрачность прицела:", "chAlpha", 50, 255, 0)

        elseif activeTab == 4 then
            MkBtn(sc, "ОТКРЫТЬ ПОЛНЫЙ IRONCLAD FPS BOOSTER V2.0 (ТУМАН / Z-CLIP / ЭФФЕКТЫ)", COL_GREEN, function()
                f:Close()
                if _G.IronFPS and _G.IronFPS.OpenMenu then
                    _G.IronFPS.OpenMenu()
                else
                    RunConsoleCommand("fps_menu")
                end
            end)
            MkBtn(sc, "АКТИВИРОВАТЬ МАКСИМАЛЬНЫЙ MULTICORE (10 ПАРАМЕТРОВ + ОЧИСТКА)", COL_GOLD, function()
                if _G.IronFPS and _G.IronFPS.ApplyMaxMulticore then
                    _G.IronFPS.ApplyMaxMulticore()
                else
                    cfg.fpsMulticore = true; SaveCfg(); ApplyGameSettings()
                end
            end)
            MkToggle(sc, "Многоядерный рендер (gmod_mcore_test - +30-60% FPS!)", "fpsMulticore", ApplyGameSettings)
            MkToggle(sc, "Отключить 3D-скайбокс (+FPS на больших картах)", "fpsNo3DSky", ApplyGameSettings)
            MkToggle(sc, "Отключить динамические тени (+FPS)", "fpsNoShadows", ApplyGameSettings)
            MkSlider(sc, "Отдаление рук / оружия (Viewmodel FOV):", "vmFov", 54, 90, 0, ApplyGameSettings)
            MkToggle(sc, "Вид от 3-го лица (Third-Person)", "thirdPerson")
            MkSlider(sc, "Дистанция камеры 3-го лица:", "tpDist", 55, 185, 0)

            MkBtn(sc, "ОЧИСТИТЬ ДЕКАЛИ И СЛЕДЫ ПУЛЬ (r_cleardecals)", COL_CYAN, function()
                RunConsoleCommand("r_cleardecals")
                chat.AddText(COL_CYAN, "[IronHUD] ", COL_GREEN, "Декали очищены!")
            end)
        end
    end

    BuildTab()
end

net.Receive("IronHUD_OpenMenu", OpenHUDStudio)
concommand.Add("hud_menu", OpenHUDStudio)
concommand.Add("ironclad_hud", OpenHUDStudio)

hook.Add("InitPostEntity", "IronHUD_ApplyOnJoin", function()
    timer.Simple(2, function()
        LoadCfg()
        ApplyGameSettings()
    end)
end)


-- ============================================================================
-- IRONCLAD V130 SYNC BRIDGE: ГЛОБАЛЬНЫЙ СТИЛЬ + ПЛАШКА ТИТУЛА И СЕРИИ ДНЕЙ
-- ============================================================================
if CLIENT then
    local _icHudAccent = Color(0, 220, 255, 255)
    local _icHudBg     = Color(10, 14, 24, 220)
    local _icHudText   = Color(240, 246, 255, 255)
    local _icHudGold   = Color(255, 212, 75, 255)

    local function SyncHUDWithGlobalTheme()
        if not (_G.Ironclad and _G.Ironclad.UI and _G.Ironclad.UI.C) then return end
        local C = _G.Ironclad.UI.C
        if C.accent then _icHudAccent = Color(C.accent.r, C.accent.g, C.accent.b, 255) end
        if C.bg then _icHudBg = Color(C.bg.r, C.bg.g, C.bg.b, 218) end
        if C.text then _icHudText = Color(C.text.r, C.text.g, C.text.b, 255) end
        if C.gold then _icHudGold = Color(C.gold.r, C.gold.g, C.gold.b, 255) end
    end
    hook.Add("Ironclad_ThemeChanged", "IronHUD_V130_GlobalThemeSync", SyncHUDWithGlobalTheme)
    timer.Simple(2, SyncHUDWithGlobalTheme)
end

