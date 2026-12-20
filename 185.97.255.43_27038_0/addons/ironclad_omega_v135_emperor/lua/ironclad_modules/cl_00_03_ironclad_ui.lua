-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/cl_00_03_ironclad_ui.lua
-- ============================================================================
-- IRONCLAD OMEGA V130 ULTIMATE - UNIFIED NEON DESIGN SYSTEM (CLIENT ONLY)
-- Единые закруглённые кнопки, окна, карточки, переключатели, скролл и тосты
-- Мгновенная смена глобального стиля по всему серверу (0 Color() в Paint!)
-- ============================================================================

if SERVER then return end

_G.Ironclad = _G.Ironclad or {}
Ironclad.UI = Ironclad.UI or {}

local draw_RoundedBox       = draw.RoundedBox
local draw_SimpleText       = draw.SimpleText
local surface_SetDrawColor  = surface.SetDrawColor
local surface_DrawRect      = surface.DrawRect
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local surface_PlaySound     = surface.PlaySound
local surface_SetFont       = surface.SetFont
local surface_GetTextSize   = surface.GetTextSize
local Lerp                  = Lerp
local FrameTime             = FrameTime
local CurTime               = CurTime
local math_Clamp            = math.Clamp
local math_max              = math.max
local math_floor            = math.floor
local math_sin              = math.sin
local IsValid               = IsValid

-- Кэш цветов активной темы (обновляется только при смене темы, 0 аллокаций в Paint)
Ironclad.UI.C = Ironclad.UI.C or {}
Ironclad.UI.S = Ironclad.UI.S or { frameR = 12, cardR = 10, btnR = 8, borderA = 90, barW = 3, name = 'Неоновое Стекло' }

local function CopyColorTo(dst, src)
    dst.r, dst.g, dst.b, dst.a = src.r, src.g, src.b, src.a
end

local function MakeAlpha(src, alpha)
    return Color(src.r, src.g, src.b, alpha)
end

function Ironclad.UI.ApplyTheme(themeId)
    local t = Ironclad.GetTheme(themeId)
    local C = Ironclad.UI.C
    local keys = { "bg", "bg2", "panel", "card", "header", "accent", "accent2", "gold", "green", "red", "orange", "text", "muted", "border", "glow" }
    for i = 1, #keys do
        local k = keys[i]
        C[k] = C[k] or Color(255, 255, 255, 255)
        CopyColorTo(C[k], t[k])
    end
    -- Производные кэш-цвета для кнопок и ховеров
    C.btnBase     = MakeAlpha(t.card, 230)
    C.btnHover    = MakeAlpha(t.accent, 42)
    C.btnActive   = MakeAlpha(t.accent, 68)
    C.accentSoft  = MakeAlpha(t.accent, 26)
    C.accentMid   = MakeAlpha(t.accent, 110)
    C.accentLine  = MakeAlpha(t.accent, 180)
    C.greenSoft   = MakeAlpha(t.green, 32)
    C.redSoft     = MakeAlpha(t.red, 35)
    C.goldSoft    = MakeAlpha(t.gold, 32)
    C.whiteSoft   = Color(255, 255, 255, 16)
    C.darkOverlay = Color(5, 8, 14, 185)
    C.scrollBg    = Color(8, 12, 20, 120)
    C.themeId     = t.id
    C.themeName   = t.name
    local st = Ironclad.GetMenuStyle and Ironclad.GetMenuStyle(Ironclad.Settings.menu_style) or { frameR = 12, cardR = 10, btnR = 8, borderA = 90, barW = 3, name = "Неоновое Стекло" }
    Ironclad.UI.S.frameR  = st.frameR
    Ironclad.UI.S.cardR   = st.cardR
    Ironclad.UI.S.btnR    = st.btnR
    Ironclad.UI.S.borderA = st.borderA
    Ironclad.UI.S.barW    = st.barW
    Ironclad.UI.S.name    = st.name
    hook.Run("Ironclad_ThemeChanged", t.id, t, st)
end

Ironclad.UI.ApplyTheme(Ironclad.Settings.active_theme or "cyber_neon")

-- ============================================================================
-- ШРИФТЫ (КИРИЛЛИЦА, ЧЁТКИЙ КОНТРАСТ)
-- ============================================================================
local function CreateICFonts()
    local defs = {
        { "IC_UI_Hero",   28, 900 },
        { "IC_UI_Title",  21, 800 },
        { "IC_UI_Sub",    16, 700 },
        { "IC_UI_Btn",    15, 700 },
        { "IC_UI_Body",   15, 500 },
        { "IC_UI_Small",  13, 600 },
        { "IC_UI_Micro",  12, 600 },
        { "IC_UI_BigNum", 30, 900 },
    }
    for i = 1, #defs do
        surface.CreateFont(defs[i][1], {
            font      = "Roboto",
            size      = defs[i][2],
            weight    = defs[i][3],
            extended  = true,
            antialias = true,
        })
    end
end
CreateICFonts()

-- ============================================================================
-- ЗВУКИ МИКРО-ОТКЛИКА (ДЕЛАЮТ ИНТЕРФЕЙС ЖИВЫМ И ПРЕМИАЛЬНЫМ)
-- ============================================================================
function Ironclad.UI.PlayHover()
    surface_PlaySound("UI/buttonrollover.wav")
end

function Ironclad.UI.PlayClick()
    surface_PlaySound("UI/buttonclick.wav")
end

function Ironclad.UI.PlaySuccess()
    surface_PlaySound("buttons/button14.wav")
end

function Ironclad.UI.PlayError()
    surface_PlaySound("buttons/button10.wav")
end

-- ============================================================================
-- РИСОВАНИЕ ЗАКРУГЛЁННОЙ НЕОНОВОЙ РАМКИ (ОПТИМИЗИРОВАНО)
-- ============================================================================
function Ironclad.UI.DrawNeonBox(r, x, y, w, h, bgCol, borderCol)
    draw_RoundedBox(r, x, y, w, h, bgCol)
    if borderCol then
        surface_SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a)
        surface_DrawOutlinedRect(x, y, w, h, 1)
    end
end

-- ============================================================================
-- ЕДИНЫЙ СКРОЛЛБАР
-- ============================================================================
function Ironclad.UI.StyleScroll(scroll)
    if not IsValid(scroll) then return end
    local vbar = scroll:GetVBar()
    if not IsValid(vbar) then return end
    vbar:SetWide(7)
    vbar:SetHideButtons(true)
    vbar.Paint = function(_, w, h)
        draw_RoundedBox(4, 0, 0, w, h, Ironclad.UI.C.scrollBg)
    end
    vbar.btnGrip.Paint = function(self, w, h)
        local col = self:IsHovered() and Ironclad.UI.C.accent or Ironclad.UI.C.accentMid
        draw_RoundedBox(4, 1, 0, w - 2, h, col)
    end
end

-- ============================================================================
-- ЕДИНАЯ ЗАКРУГЛЁННАЯ НЕОНОВАЯ КНОПКА (100% ИДЕНТИЧНА ВО ВСЕХ МЕНЮ)
-- ============================================================================
function Ironclad.UI.CreateButton(parent, text, accentCol, onClick)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetTall(38)
    btn._icLabel = tostring(text or "")
    btn._icAccent = accentCol -- nil = берет активный цвет темы
    btn._icHover = 0
    btn._icActive = false
    btn._icRadius = 8
    btn._icFont = "IC_UI_Btn"
    btn._icHoveredPrev = false

    btn.Paint = function(self, w, h)
        local C = Ironclad.UI.C
        local acc = self._icAccent or C.accent
        local hov = self:IsHovered()
        if hov and not self._icHoveredPrev then
            Ironclad.UI.PlayHover()
        end
        self._icHoveredPrev = hov

        local target = (self._icActive and 1.0) or (hov and 0.75) or 0
        self._icHover = Lerp(math_Clamp(FrameTime() * 14, 0, 1), self._icHover, target)

        -- Основа
        local br = Ironclad.UI.S.btnR or self._icRadius
        draw_RoundedBox(br, 0, 0, w, h, C.btnBase)

        -- Неоновая подсветка при наведении или активности
        if self._icHover > 0.01 then
            local a = math_floor(self._icHover * 52)
            draw_RoundedBox(br, 0, 0, w, h, Color(acc.r, acc.g, acc.b, a))
        end

        -- Левая неоновая полоска-индикатор
        local barH = math_floor(h * (0.45 + 0.35 * self._icHover))
        draw_RoundedBox(2, 3, math_floor((h - barH) * 0.5), 3, barH, acc)

        -- Тонкая верхняя линия блеска при активности
        if self._icHover > 0.25 then
            surface_SetDrawColor(acc.r, acc.g, acc.b, math_floor(self._icHover * 145))
            surface_DrawRect(10, 0, w - 20, 1)
            surface_DrawRect(10, h - 1, w - 20, 1)
        end

        draw_SimpleText(self._icLabel, self._icFont, w * 0.5 + 2, h * 0.5, (hov or self._icActive) and C.text or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn.DoClick = function(self)
        Ironclad.UI.PlayClick()
        if isfunction(onClick) then onClick(self) end
    end

    return btn
end

-- ============================================================================
-- ЕДИНЫЙ ПЕРЕКЛЮЧАТЕЛЬ [ВКЛ / ВЫКЛ]
-- ============================================================================
function Ironclad.UI.CreateToggle(parent, title, desc, initialState, locked, onToggle)
    local row = vgui.Create("DPanel", parent)
    row:SetTall(58)
    row._state = initialState == true
    row._locked = locked == true
    row._anim = row._state and 1 or 0

    row.Paint = function(self, w, h)
        local C = Ironclad.UI.C
        draw_RoundedBox(8, 0, 0, w, h, C.card)
        local barCol = self._locked and C.gold or (self._state and C.green or C.muted)
        draw_RoundedBox(2, 0, 8, 3, h - 16, barCol)
        draw_SimpleText(title, "IC_UI_Sub", 16, 12, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw_SimpleText(desc or "", "IC_UI_Small", 16, 34, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local sw = vgui.Create("DButton", row)
    sw:SetText("")
    sw:SetSize(96, 30)
    sw.Paint = function(self, w, h)
        local C = Ironclad.UI.C
        row._anim = Lerp(math_Clamp(FrameTime() * 14, 0, 1), row._anim, row._state and 1 or 0)
        local col = row._locked and C.gold or (row._state and C.green or C.red)
        draw_RoundedBox(15, 0, 0, w, h, C.bg)
        draw_RoundedBox(15, 1, 1, w - 2, h - 2, Color(col.r, col.g, col.b, row._state and 45 or 24))
        local knobX = math_floor(4 + row._anim * (w - 28))
        draw_RoundedBox(12, knobX, 4, 22, 22, col)
        local lbl = row._locked and "ЯДРО" or (row._state and "ВКЛ" or "ВЫКЛ")
        draw_SimpleText(lbl, "IC_UI_Micro", row._state and 36 or (w - 34), h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    sw.DoClick = function()
        if row._locked then
            Ironclad.UI.PlayError()
            Ironclad.UI.Notify("Критический модуль ядра нельзя отключить.", "warn")
            return
        end
        row._state = not row._state
        Ironclad.UI.PlayClick()
        if isfunction(onToggle) then onToggle(row._state, row) end
    end

    row.PerformLayout = function(self, w, h)
        sw:SetPos(w - 110, math_floor((h - 30) * 0.5))
    end

    return row
end

-- ============================================================================
-- ЕДИНОЕ ОКНО IRONCLAD V130
-- ============================================================================
function Ironclad.UI.CreateFrame(w, h, title, subtitle)
    local frame = vgui.Create("DFrame")
    frame:SetSize(math_floor(math.min(w, ScrW() - 30)), math_floor(math.min(h, ScrH() - 30)))
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame:SetDraggable(true)
    frame._icTitle = tostring(title or "IRONCLAD OMEGA V130")
    frame._icSubtitle = tostring(subtitle or "")

    frame.Paint = function(self, pw, ph)
        local C = Ironclad.UI.C
        -- Основной фон
        local frR = Ironclad.UI.S.frameR or 12
        draw_RoundedBox(frR, 0, 0, pw, ph, C.bg)
        -- Шапка
        draw_RoundedBox(frR, 0, 0, pw, 62, C.header)
        surface_SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 190)
        surface_DrawRect(0, 61, pw, 2)

        -- Живое неоновое свечение в левом углу шапки
        local pulse = 160 + math_floor(math_sin(CurTime() * 2.5) * 60)
        draw_RoundedBox(6, 16, 15, 6, 32, Color(C.accent.r, C.accent.g, C.accent.b, pulse))

        draw_SimpleText(self._icTitle, "IC_UI_Title", 32, 13, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if self._icSubtitle ~= "" then
            draw_SimpleText(self._icSubtitle, "IC_UI_Small", 32, 37, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local ms = (Ironclad.Settings and Ironclad.Settings.menu_style) or "neon_glass"
        if ms == "cyber_sharp" then
            surface_SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 200)
            surface_DrawOutlinedRect(0, 0, pw, ph, 2)
            surface_SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 255)
            surface_DrawRect(0, 0, 26, 3) surface_DrawRect(0, 0, 3, 26)
            surface_DrawRect(pw - 26, ph - 3, 26, 3) surface_DrawRect(pw - 3, ph - 26, 3, 26)
        elseif ms == "royal_soft" then
            surface_SetDrawColor(C.accent.r, C.accent.g, C.accent.b, 55)
            surface_DrawOutlinedRect(1, 1, pw - 2, ph - 2, 1)
        else
            surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 110)
            surface_DrawOutlinedRect(0, 0, pw, ph, 1)
        end
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetText("")
    closeBtn:SetSize(34, 34)
    closeBtn.Paint = function(self, bw, bh)
        local C = Ironclad.UI.C
        local col = self:IsHovered() and C.red or C.card
        draw_RoundedBox(8, 0, 0, bw, bh, col)
        draw_SimpleText("X", "IC_UI_Sub", bw * 0.5, bh * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        Ironclad.UI.PlayClick()
        if IsValid(frame) then frame:Close() end
    end

    frame.PerformLayout = function(self, pw, ph)
        if IsValid(closeBtn) then
            closeBtn:SetPos(pw - 48, 14)
        end
    end

    return frame
end

-- ============================================================================
-- СИСТЕМА НЕОНОВЫХ ТОСТОВ (ВСПЛЫВАЮЩИЕ УВЕДОМЛЕНИЯ)
-- ============================================================================
Ironclad.UI.Toasts = Ironclad.UI.Toasts or {}

function Ironclad.UI.Notify(text, kind, duration)
    local msg = tostring(text or "")
    if msg == "" then return end
    local k = kind or "info"
    if k == "success" or k == "prestige" then
        Ironclad.UI.PlaySuccess()
    elseif k == "error" then
        Ironclad.UI.PlayError()
    end

    table.insert(Ironclad.UI.Toasts, 1, {
        text     = msg,
        kind     = k,
        created  = CurTime(),
        duration = tonumber(duration) or 5.0,
        alpha    = 0,
        yOff     = 0,
    })
    if #Ironclad.UI.Toasts > 5 then
        table.remove(Ironclad.UI.Toasts)
    end
end

hook.Add("HUDPaint", "Ironclad_V130_Toasts", function()
    local list = Ironclad.UI.Toasts
    if not list or #list == 0 then return end
    local C = Ironclad.UI.C
    local now = CurTime()
    local ft = math_Clamp(FrameTime() * 10, 0, 1)
    local sw = ScrW()
    local baseY = 26

    for i = #list, 1, -1 do
        local t = list[i]
        local age = now - t.created
        if age >= t.duration then
            table.remove(list, i)
        else
            local targetA = (age > t.duration - 0.5) and 0 or 255
            t.alpha = Lerp(ft, t.alpha, targetA)
            local targetY = baseY + (i - 1) * 52
            t.yOff = Lerp(ft, t.yOff == 0 and targetY or t.yOff, targetY)

            local acc = C.accent
            if t.kind == "success" then acc = C.green
            elseif t.kind == "error" then acc = C.red
            elseif t.kind == "warn" then acc = C.orange
            elseif t.kind == "prestige" then acc = C.gold end

            surface_SetFont("IC_UI_Btn")
            local tw = surface_GetTextSize(t.text)
            local bw = math_Clamp(tw + 44, 240, 560)
            local bh = 42
            local bx = sw - bw - 22
            local by = math_floor(t.yOff)
            local aFactor = t.alpha / 255

            draw_RoundedBox(8, bx, by, bw, bh, Color(C.bg.r, C.bg.g, C.bg.b, math_floor(238 * aFactor)))
            draw_RoundedBox(2, bx, by + 6, 4, bh - 12, Color(acc.r, acc.g, acc.b, math_floor(255 * aFactor)))
            draw_SimpleText(t.text, "IC_UI_Btn", bx + 18, by + bh * 0.5, Color(C.text.r, C.text.g, C.text.b, math_floor(255 * aFactor)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- Полоска оставшегося времени
            local prog = math_Clamp(1 - (age / t.duration), 0, 1)
            surface_SetDrawColor(acc.r, acc.g, acc.b, math_floor(160 * aFactor))
            surface_DrawRect(bx + 8, by + bh - 2, math_floor((bw - 16) * prog), 2)
        end
    end
end)


-- ============================================================================
-- V137: ФИРМЕННАЯ ОТРИСОВКА 3 РАЗНЫХ ТИПОВ МЕНЮ + ГЛОБАЛЬНАЯ КНОПКА "НАЗАД [F7]"
-- ============================================================================
function Ironclad.UI.DrawStyledCard(x, y, w, h, bgCol, accentCol)
    local C = Ironclad.UI.C
    local S = Ironclad.UI.S
    local mode = (Ironclad.Settings and Ironclad.Settings.menu_style) or "neon_glass"
    local bg = bgCol or C.card
    local acc = accentCol or C.accent

    if mode == "cyber_sharp" then
        -- КИБЕР-ГРАНЬ: строгие 2px углы, контрастная рамка и угловые техно-засечки
        draw.RoundedBox(2, x, y, w, h, bg)
        surface.SetDrawColor(acc.r, acc.g, acc.b, 155)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        surface.SetDrawColor(acc.r, acc.g, acc.b, 255)
        surface.DrawRect(x, y, 14, 2)
        surface.DrawRect(x, y, 2, 14)
        surface.DrawRect(x + w - 14, y + h - 2, 14, 2)
        surface.DrawRect(x + w - 2, y + h - 14, 2, 14)
    elseif mode == "royal_soft" then
        -- ПРЕМИУМ-ПЛАВНОСТЬ: глубокие 16px скругления, мягкая тень без жёстких рамок
        draw.RoundedBox(16, x + 2, y + 3, w, h, Color(0, 0, 0, 70))
        draw.RoundedBox(16, x, y, w, h, bg)
        draw.RoundedBox(3, x + 16, y, w - 32, 3, Color(acc.r, acc.g, acc.b, 185))
    else
        -- НЕОНОВОЕ СТЕКЛО: плавные 10px скругления + тонкая неоновая обводка
        draw.RoundedBox(10, x, y, w, h, bg)
        surface.SetDrawColor(acc.r, acc.g, acc.b, 85)
        surface.DrawOutlinedRect(x, y, w, h, 1)
    end
end

-- ГЛОБАЛЬНАЯ КНОПКА "НАЗАД В F7" ДЛЯ ВСЕХ МОДУЛЕЙ СЕРВЕРА (возвращает в актуальный режим F7!)
function _G.IronHub_AddBackButton(frame)
    if not IsValid(frame) then return end
    if IsValid(frame._icBackBtn) then return end

    local b = vgui.Create("DButton", frame)
    b:SetSize(128, 30)
    b:SetPos(math.max(14, (frame:GetWide() or 800) - 190), 14)
    b:SetText("")
    b:SetCursor("hand")
    b:SetZPos(999)
    b.Paint = function(self, w, h)
        local C = Ironclad.UI.C
        local br = (Ironclad.UI.S and Ironclad.UI.S.btnR) or 8
        draw.RoundedBox(br, 0, 0, w, h, self:IsHovered() and Color(C.accent.r, C.accent.g, C.accent.b, 55) or C.panel)
        surface.SetDrawColor(C.accent.r, C.accent.g, C.accent.b, self:IsHovered() and 230 or 120)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("< НАЗАД [F7]", "IC_UI_Small", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function()
        Ironclad.UI.PlayClick()
        if IsValid(frame) then frame:Close() end
        RunConsoleCommand("say", "!меню")
    end
    frame._icBackBtn = b
    return b
end

