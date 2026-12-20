-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_theme.lua
--[[-------------------------------------------------------------------------
    Thème graphique : échelle, polices, couleurs, primitives de dessin
---------------------------------------------------------------------------]]

local C = PulseDL.Config
PulseDL.UI = PulseDL.UI or {}
local UI = PulseDL.UI

-- ===========================================================================
--  Échelle adaptée à la résolution (référence 1080p)
-- ===========================================================================
function UI.Scale()
    return math.Clamp(ScrH() / 1080, 0.65, 2.2)
end

function PulseDL.S(v)
    return math.max(1, math.Round(v * UI.Scale()))
end
local S = PulseDL.S

-- ===========================================================================
--  Polices
-- ===========================================================================
UI.FontSizes = { 12, 13, 14, 16, 18, 20, 22, 24, 28, 32, 40, 48, 64 }

function UI.CreateFonts()
    for _, size in ipairs(UI.FontSizes) do
        surface.CreateFont("PulseDL." .. size, { font = "Roboto", size = S(size), weight = 500, extended = true, antialias = true })
        surface.CreateFont("PulseDL." .. size .. "b", { font = "Roboto", size = S(size), weight = 800, extended = true, antialias = true })
    end
    surface.CreateFont("PulseDL.Mono", { font = "Roboto Mono", size = S(16), weight = 600, extended = true, antialias = true })
    surface.CreateFont("PulseDL.3D", { font = "Roboto", size = 64, weight = 800, extended = true, antialias = true })
    surface.CreateFont("PulseDL.3Dsmall", { font = "Roboto", size = 36, weight = 600, extended = true, antialias = true })
    -- Polices de la carte physique (3D2D, carte de 1000 x 630)
    surface.CreateFont("PulseDL.C48b", { font = "Roboto", size = 52, weight = 900, extended = true, antialias = true })
    surface.CreateFont("PulseDL.C34b", { font = "Roboto", size = 34, weight = 800, extended = true, antialias = true })
    surface.CreateFont("PulseDL.C28", { font = "Roboto", size = 28, weight = 600, extended = true, antialias = true })
    surface.CreateFont("PulseDL.C24", { font = "Roboto", size = 24, weight = 600, extended = true, antialias = true })
    surface.CreateFont("PulseDL.C22b", { font = "Roboto", size = 22, weight = 800, extended = true, antialias = true })
end

UI.CardFonts3D = { big = "PulseDL.C48b", mid = "PulseDL.C34b", small = "PulseDL.C28", tiny = "PulseDL.C24", label = "PulseDL.C22b" }
UI.CreateFonts()

hook.Add("OnScreenSizeChanged", "PulseDL_Fonts", function()
    UI.CreateFonts()
end)

function UI.Font(size, bold)
    local best = UI.FontSizes[1]
    for _, s in ipairs(UI.FontSizes) do
        if s <= size then best = s end
    end
    return "PulseDL." .. best .. (bold and "b" or "")
end

-- ===========================================================================
--  Couleurs
-- ===========================================================================
function UI.Col(name)
    if name == "Accent" then return PulseDL.GetAccent() end
    return C.Theme[name] or color_white
end

function UI.Alpha(col, a)
    return Color(col.r, col.g, col.b, a)
end

function UI.LerpColor(t, a, b)
    return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
end

function UI.Lighten(col, amount)
    return Color(math.min(255, col.r + amount), math.min(255, col.g + amount), math.min(255, col.b + amount), col.a or 255)
end

-- ===========================================================================
--  Matériaux
-- ===========================================================================
local blur = Material("pp/blurscreen")
local gradDown = Material("vgui/gradient-d")
local gradRight = Material("vgui/gradient-r")
local gradUp = Material("vgui/gradient-u")
UI.GradDown, UI.GradRight, UI.GradUp = gradDown, gradRight, gradUp

local iconCache = {}
function UI.Icon(name)
    if not name or name == "" then return nil end
    local m = iconCache[name]
    if m == nil then
        m = Material("pulse_license/icons/" .. name .. ".png", "smooth mips")
        if m:IsError() then m = false end
        iconCache[name] = m
    end
    return m or nil
end

-- Dessine une icône ; si le fichier est absent, dessine un cercle avec une lettre
function UI.DrawIcon(name, x, y, size, col)
    local m = UI.Icon(name)
    if m then
        surface.SetDrawColor(col or color_white)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(x, y, size, size)
    else
        UI.Circle(x + size / 2, y + size / 2, size / 2, UI.Alpha(col or color_white, 40))
        draw.SimpleText(string.upper(string.sub(name or "?", 1, 1)), UI.Font(math.floor(size / UI.Scale() * 0.6), true), x + size / 2, y + size / 2, col or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- ===========================================================================
--  Primitives
-- ===========================================================================
function UI.Blur(panel, amount, alpha)
    if not C.Theme.Blur then return end
    local x, y = panel:LocalToScreen(0, 0)
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(blur)
    for i = 1, 3 do
        blur:SetFloat("$blur", (i / 3) * (amount or 6))
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
    end
end

function UI.Box(r, x, y, w, h, col)
    draw.RoundedBox(r, x, y, w, h, col)
end

function UI.BoxEx(r, x, y, w, h, col, tl, tr, bl, br)
    draw.RoundedBoxEx(r, x, y, w, h, col, tl, tr, bl, br)
end

function UI.Outline(r, x, y, w, h, col, thickness)
    thickness = thickness or 1
    draw.RoundedBox(r, x, y, w, h, col)
    draw.RoundedBox(math.max(0, r - thickness), x + thickness, y + thickness, w - thickness * 2, h - thickness * 2, UI.Col("Panel"))
end

function UI.Shadow(r, x, y, w, h, strength)
    strength = strength or 5
    for i = strength, 1, -1 do
        draw.RoundedBox(r + i, x - i, y - i + 2, w + i * 2, h + i * 2, Color(0, 0, 0, 12))
    end
end

function UI.Gradient(x, y, w, h, col, dir)
    surface.SetDrawColor(col)
    surface.SetMaterial(dir == "right" and gradRight or (dir == "up" and gradUp or gradDown))
    surface.DrawTexturedRect(x, y, w, h)
end

local circleCache = {}
function UI.Circle(x, y, r, col, seg)
    seg = seg or 32
    local key = seg
    local unit = circleCache[key]
    if not unit then
        unit = {}
        for i = 0, seg - 1 do
            local a = math.rad((i / seg) * -360)
            unit[#unit + 1] = { math.sin(a), math.cos(a) }
        end
        circleCache[key] = unit
    end
    local poly = {}
    for i, p in ipairs(unit) do poly[i] = { x = x + p[1] * r, y = y + p[2] * r } end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
end

-- Arc épais (anneau de progression). fraction de 0 à 1
function UI.Arc(cx, cy, radius, thickness, fraction, col, seg)
    seg = seg or 64
    fraction = math.Clamp(fraction, 0, 1)
    local steps = math.max(1, math.floor(seg * fraction))
    draw.NoTexture()
    surface.SetDrawColor(col)
    local inner = radius - thickness
    for i = 0, steps - 1 do
        local a1 = math.rad(-90 + (i / seg) * 360)
        local a2 = math.rad(-90 + (math.min(i + 1, seg * fraction) / seg) * 360)
        surface.DrawPoly({
            { x = cx + math.cos(a1) * radius, y = cy + math.sin(a1) * radius },
            { x = cx + math.cos(a2) * radius, y = cy + math.sin(a2) * radius },
            { x = cx + math.cos(a2) * inner,  y = cy + math.sin(a2) * inner },
            { x = cx + math.cos(a1) * inner,  y = cy + math.sin(a1) * inner },
        })
    end
end

function UI.Text(text, font, x, y, col, ax, ay)
    return draw.SimpleText(text, font, x, y, col or color_white, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

-- Découpe un texte en lignes selon une largeur maximale
function UI.Wrap(text, font, width)
    surface.SetFont(font)
    local lines = {}
    for paragraph in string.gmatch(tostring(text or "") .. "\n", "(.-)\n") do
        local line = ""
        for word in string.gmatch(paragraph, "%S+") do
            local test = line == "" and word or (line .. " " .. word)
            if surface.GetTextSize(test) > width and line ~= "" then
                lines[#lines + 1] = line
                line = word
            else
                line = test
            end
        end
        lines[#lines + 1] = line
    end
    return lines
end

function UI.TextHeight(font)
    surface.SetFont(font)
    local _, h = surface.GetTextSize("Ag")
    return h
end

-- Retire le dernier caractère UTF-8 (sans jamais couper un caractère accentué)
local function DropLastChar(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end -- octet de début de caractère
        i = i - 1
    end
    return string.sub(s, 1, i - 1)
end

-- Texte tronqué avec "..."
function UI.Ellipsis(text, font, width)
    text = tostring(text or "")
    surface.SetFont(font)
    if surface.GetTextSize(text) <= width then return text end
    while #text > 0 and surface.GetTextSize(text .. "…") > width do
        text = DropLastChar(text)
    end
    return text .. "…"
end

function UI.Badge(text, x, y, col, font, ax)
    font = font or "PulseDL.12b"
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    local pw, ph = S(8), S(3)
    local w, h = tw + pw * 2, th + ph * 2
    if ax == TEXT_ALIGN_RIGHT then x = x - w end
    draw.RoundedBox(h / 2, x, y, w, h, UI.Alpha(col, 40))
    draw.SimpleText(text, font, x + w / 2, y + h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w, h
end

-- Barre de progression arrondie
function UI.Bar(x, y, w, h, fraction, col, bg)
    draw.RoundedBox(h / 2, x, y, w, h, bg or Color(255, 255, 255, 15))
    local fw = math.floor(w * math.Clamp(fraction, 0, 1))
    if fw > 0 then draw.RoundedBox(h / 2, x, y, math.max(fw, h), h, col) end
end

-- Son d'interface discret
function UI.Sound(kind)
    if kind == "click" then surface.PlaySound("ui/buttonclick.wav")
    elseif kind == "hover" then surface.PlaySound("ui/buttonrollover.wav")
    elseif kind == "success" then surface.PlaySound("buttons/button14.wav")
    elseif kind == "error" then surface.PlaySound("buttons/button10.wav")
    end
end

