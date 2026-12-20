-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/cl_rageui.lua
if SERVER then return end

-- ============================================================
--  PULSE STAFF  |  Mini-lib "RageUI" pour GMod
--  Menu 100% clavier dessiné en HUD (bannière, sous-titre, lignes blanches
--  en surbrillance, checkbox, listes < >, sous-menus, description en bas).
--  On peut continuer à marcher / viser pendant que le menu est ouvert.
-- ============================================================
PulseStaff = PulseStaff or {}
local cfg = PulseStaff.Config

PulseStaff.UI = PulseStaff.UI or {}
local UI = PulseStaff.UI
UI.Pages    = UI.Pages or {}
UI.Stack    = {}
UI.Active   = false
UI.Alpha    = 0
UI.State    = UI.State or {}
UI.OpenTime = 0

local accent = cfg.Accent

-- ------------------------------------------------------------
--  Échelle / polices
-- ------------------------------------------------------------
local scale, scaleH = 1, 0
local function S(n) return math.Round(n * scale) end
UI.S = S

local function MakeFonts()
    surface.CreateFont("PulseUI.Banner", { font = "Roboto", size = S(46), weight = 900, extended = true })
    surface.CreateFont("PulseUI.Sub",    { font = "Roboto", size = S(15), weight = 700, extended = true })
    surface.CreateFont("PulseUI.Item",   { font = "Roboto", size = S(19), weight = 600, extended = true })
    surface.CreateFont("PulseUI.Small",  { font = "Roboto", size = S(15), weight = 600, extended = true })
    surface.CreateFont("PulseUI.Desc",   { font = "Roboto", size = S(16), weight = 500, extended = true })
    surface.CreateFont("PulseUI.Hint",   { font = "Roboto", size = S(13), weight = 600, extended = true })
end

local function EnsureScale()
    if scaleH == ScrH() then return end
    scaleH = ScrH()
    scale = math.Clamp(scaleH / 1080, 0.6, 1.6)
    MakeFonts()
end

-- ------------------------------------------------------------
--  Helpers de dessin
-- ------------------------------------------------------------
local TL, TC, TR = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local C_WHITE = Color(255, 255, 255)
local C_BLACK = Color(12, 12, 12)

local function Darker(c, f)
    f = f or 0.6
    return Color(c.r * f, c.g * f, c.b * f, 255)
end

local function Fit(text, font, maxw)
    text = tostring(text or "")
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. "...") > maxw do
        local cut = utf8.offset(text, -1)
        if not cut or cut <= 1 then break end
        text = string.sub(text, 1, cut - 1)
    end
    return text .. "..."
end

local function Wrap(text, font, maxw, maxlines)
    surface.SetFont(font)
    local lines = {}
    for para in string.gmatch(tostring(text or "") .. "\n", "(.-)\n") do
        local cur = ""
        for word in string.gmatch(para, "%S+") do
            local try = (cur == "") and word or (cur .. " " .. word)
            if surface.GetTextSize(try) > maxw and cur ~= "" then
                lines[#lines + 1] = cur
                cur = word
            else
                cur = try
            end
        end
        lines[#lines + 1] = cur
    end
    while #lines > 0 and lines[#lines] == "" do lines[#lines] = nil end
    if maxlines and #lines > maxlines then
        local cut = {}
        for i = 1, maxlines do cut[i] = lines[i] end
        cut[maxlines] = Fit(cut[maxlines] .. "...", font, maxw)
        lines = cut
    end
    return lines
end

-- Triangles (sens horaire obligatoire pour surface.DrawPoly)
local function TriRight(x, y, w, h, col)
    draw.NoTexture() surface.SetDrawColor(col)
    surface.DrawPoly({ { x = x, y = y - h }, { x = x + w, y = y }, { x = x, y = y + h } })
end
local function TriLeft(x, y, w, h, col)
    draw.NoTexture() surface.SetDrawColor(col)
    surface.DrawPoly({ { x = x + w, y = y - h }, { x = x + w, y = y + h }, { x = x, y = y } })
end
local function TriUp(cx, y, w, h, col)
    draw.NoTexture() surface.SetDrawColor(col)
    surface.DrawPoly({ { x = cx, y = y - h }, { x = cx + w, y = y + h }, { x = cx - w, y = y + h } })
end
local function TriDown(cx, y, w, h, col)
    draw.NoTexture() surface.SetDrawColor(col)
    surface.DrawPoly({ { x = cx - w, y = y - h }, { x = cx + w, y = y - h }, { x = cx, y = y + h } })
end

local function DrawBanner(x, y, w, h)
    surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
    surface.DrawRect(x, y, w, h)
    draw.SimpleText(cfg.UI.Title or "PULSE STAFF", "PulseUI.Banner", x + w / 2, y + h / 2, C_WHITE, TC, TC)
end

-- ------------------------------------------------------------
--  Sons
-- ------------------------------------------------------------
local SOUNDS = {
    nav    = "ui/buttonrollover.wav",
    select = "ui/buttonclick.wav",
    back   = "ui/buttonclickrelease.wav",
    err    = "buttons/button10.wav",
}
local function Snd(name)
    if cfg.UI.Sounds == false then return end
    surface.PlaySound(SOUNDS[name] or SOUNDS.select)
end
UI.Sound = Snd

-- ------------------------------------------------------------
--  Rendu d'une ligne
-- ------------------------------------------------------------
local function Selectable(it)
    return it ~= nil and it.type ~= "sep" and not it.disabled
end

local function DrawRow(it, x, y, w, h, sel)
    local font = "PulseUI.Item"
    local pad = S(12)

    if it.type == "sep" then
        surface.SetDrawColor(0, 0, 0, 165)
        surface.DrawRect(x, y, w, h)
        draw.SimpleText(Fit(string.upper(it.label or ""), "PulseUI.Small", w - pad * 2), "PulseUI.Small",
            x + pad, y + h / 2, it.tint or accent, TL, TC)
        return
    end

    if sel then surface.SetDrawColor(250, 250, 250, 245) else surface.SetDrawColor(0, 0, 0, 150) end
    surface.DrawRect(x, y, w, h)

    local fg = sel and C_BLACK or C_WHITE
    if it.tint then fg = sel and Darker(it.tint) or it.tint end
    if it.disabled then fg = Color(fg.r, fg.g, fg.b, 90) end
    local subCol = sel and Color(70, 70, 70) or Color(165, 165, 175)
    local rcol = it.rcolor and (sel and Darker(it.rcolor, 0.7) or it.rcolor) or subCol

    local midY = y + h / 2
    local lx = x + pad
    if it.dot then
        local d = S(10)
        draw.RoundedBox(d / 2, lx, midY - d / 2, d, d, it.dot)
        lx = lx + d + S(10)
    end

    local rx = x + w - pad

    local function RightText(text)
        text = Fit(text, "PulseUI.Item", w * 0.5)
        surface.SetFont("PulseUI.Item")
        local tw = surface.GetTextSize(text)
        draw.SimpleText(text, "PulseUI.Item", rx, midY, rcol, TR, TC)
        rx = rx - tw - S(10)
    end

    local t = it.type or "button"
    if t == "button" then
        if it.sub then
            TriRight(rx - S(6), midY, S(6), S(6), fg)
            rx = rx - S(20)
        end
        if it.right then RightText(it.right) end

    elseif t == "check" then
        local bs = S(22)
        local bx, by = rx - bs, midY - bs / 2
        surface.SetDrawColor(fg)
        surface.DrawOutlinedRect(bx, by, bs, bs, S(2))
        if it.value then
            for o = -1, 1 do
                surface.DrawLine(bx + bs * 0.22, by + bs * 0.55 + o, bx + bs * 0.43, by + bs * 0.77 + o)
                surface.DrawLine(bx + bs * 0.43, by + bs * 0.77 + o, bx + bs * 0.80, by + bs * 0.24 + o)
            end
        end
        rx = bx - S(12)
        if it.right then RightText(it.right) end

    elseif t == "list" then
        local val = tostring((it.values and it.values[it.index]) or "")
        surface.SetFont("PulseUI.Item")
        local tw = surface.GetTextSize(val)
        if sel then
            TriRight(rx - S(6), midY, S(6), S(6), fg)
            rx = rx - S(18)
            draw.SimpleText(val, "PulseUI.Item", rx, midY, fg, TR, TC)
            rx = rx - tw - S(10)
            TriLeft(rx - S(6), midY, S(6), S(6), fg)
            rx = rx - S(18)
        else
            draw.SimpleText(val, "PulseUI.Item", rx - S(2), midY, subCol, TR, TC)
            rx = rx - tw - S(18)
        end
    end

    if it.paintRight then
        local used = it.paintRight(rx, y, h, sel)
        rx = rx - (used or 0) - S(8)
    end

    draw.SimpleText(Fit(it.label or "", font, rx - lx - S(8)), font, lx, midY, fg, TL, TC)
end

-- ------------------------------------------------------------
--  Pages / pile de navigation
-- ------------------------------------------------------------
-- UI.Page(id, { subtitle = string|function(data), desc = string|function(data),
--               build = function(frame) return items [, "back"] end,
--               onOpen = function(data), onThink = function(frame), onClose = function(frame) })
function UI.Page(id, def) UI.Pages[id] = def end

local function Top() return UI.Stack[#UI.Stack] end
UI.Top = Top

local function Fix(f)
    local items, n = f.items or {}, #(f.items or {})
    local mx = cfg.UI.MaxItems or 10

    if f.selKey ~= nil and not (items[f.index] and items[f.index].key == f.selKey) then
        for i, it in ipairs(items) do
            if it.key == f.selKey then f.index = i break end
        end
    end

    f.index = math.Clamp(f.index, 1, math.max(n, 1))
    if n > 0 and not Selectable(items[f.index]) then
        local found
        for i = f.index, n do if Selectable(items[i]) then found = i break end end
        if not found then
            for i = f.index, 1, -1 do if Selectable(items[i]) then found = i break end end
        end
        f.index = found or f.index
    end
    f.selKey = items[f.index] and Selectable(items[f.index]) and items[f.index].key or nil

    if f.index <= mx then f.scroll = 0 end
    if f.index < f.scroll + 1 then f.scroll = f.index - 1 end
    if f.index > f.scroll + mx then f.scroll = f.index - mx end
    f.scroll = math.Clamp(f.scroll, 0, math.max(0, n - mx))
end

-- renvoie true si la page a demandé de revenir en arrière
local function Refresh(f)
    local page = UI.Pages[f.id]
    if not page then return end
    local ok, items, action = pcall(page.build, f)
    if not ok then
        if f.lastErr ~= items then
            f.lastErr = items
            ErrorNoHalt("[PulseStaff] page '" .. tostring(f.id) .. "' : " .. tostring(items) .. "\n")
        end
        items = {}
    end
    f.items = items or {}
    if action == "back" then
        UI.Back(true)
        return true
    end
    Fix(f)
end

function UI.Push(id, data, silent)
    local page = UI.Pages[id]
    if not page then return end
    local f = { id = id, data = data, index = 1, scroll = 0 }
    UI.Stack[#UI.Stack + 1] = f
    if page.onOpen then pcall(page.onOpen, data) end
    Refresh(f)
    if not silent then Snd("select") end
end

function UI.Close()
    if not UI.Active then return end
    UI.Active = false
    PulseStaff.LastClose = CurTime()
    for i = #UI.Stack, 1, -1 do
        local f = UI.Stack[i]
        local page = UI.Pages[f.id]
        if page and page.onClose then pcall(page.onClose, f) end
    end
end

function UI.Back(silent)
    if #UI.Stack <= 1 then UI.Close() return end
    local f = table.remove(UI.Stack)
    local page = UI.Pages[f.id]
    if page and page.onClose then pcall(page.onClose, f) end
    if not silent then Snd("back") end
end

-- ------------------------------------------------------------
--  Entrées clavier
-- ------------------------------------------------------------
local KEYS = {
    up    = { keys = { KEY_UP },                 rep = true,  st = {} },
    down  = { keys = { KEY_DOWN },               rep = true,  st = {} },
    left  = { keys = { KEY_LEFT },               rep = true,  st = {} },
    right = { keys = { KEY_RIGHT },              rep = true,  st = {} },
    enter = { keys = { KEY_ENTER, KEY_PAD_ENTER }, rep = false, st = {} },
    back  = { keys = { KEY_BACKSPACE },          rep = false, st = {} },
}

local function IsDown(def)
    for _, k in ipairs(def.keys) do
        if input.IsKeyDown(k) then return true end
    end
    return false
end

local function Blocked()
    local ply = LocalPlayer()
    if not IsValid(ply) then return true end
    return vgui.CursorVisible() or gui.IsGameUIVisible() or gui.IsConsoleVisible()
        or ply:IsTyping() or CurTime() < UI.OpenTime + 0.12
end

local function Move(f, dir)
    local items, n = f.items or {}, #(f.items or {})
    if n == 0 then return end
    local mx = cfg.UI.MaxItems or 10
    local i = f.index
    for _ = 1, n do
        i = i + dir
        if i > n then i = 1 elseif i < 1 then i = n end
        if Selectable(items[i]) then break end
    end
    if Selectable(items[i]) and i ~= f.index then
        f.index = i
        f.selKey = items[i].key
        Snd("nav")
    end
    if f.index <= mx then f.scroll = 0 end
    if f.index < f.scroll + 1 then f.scroll = f.index - 1 end
    if f.index > f.scroll + mx then f.scroll = f.index - mx end
end

local function Fire(name)
    local f = Top()
    if not f then return end
    local items = f.items or {}
    local it = items[f.index]

    if name == "up" then Move(f, -1)
    elseif name == "down" then Move(f, 1)
    elseif name == "left" or name == "right" then
        if it and it.type == "list" and not it.disabled and it.values and #it.values > 0 then
            local n = #it.values
            local ni = ((it.index or 1) - 1 + (name == "right" and 1 or -1)) % n + 1
            Snd("nav")
            if it.onChange then pcall(it.onChange, ni, it.values[ni], it) end
        end
    elseif name == "enter" then
        if not Selectable(it) then Snd("err") return end
        Snd("select")
        if it.onSelect then
            local ok, err = pcall(it.onSelect, it)
            if not ok then ErrorNoHalt("[PulseStaff] " .. tostring(err) .. "\n") end
        end
        if it.sub then UI.Push(it.sub, it.subdata, true) end
    elseif name == "back" then
        UI.Back()
    end
end

local function Poll()
    local blocked = Blocked()
    local now = CurTime()
    for name, def in pairs(KEYS) do
        local st = def.st
        if IsDown(def) then
            if not st.was then
                st.was = true
                st.nextRep = now + 0.35
                if not blocked then Fire(name) end
            elseif def.rep and now >= st.nextRep then
                st.nextRep = now + 0.06
                if not blocked then Fire(name) end
            end
        else
            st.was = false
        end
        if not UI.Active then return end
    end
end

-- ------------------------------------------------------------
--  Ouverture
-- ------------------------------------------------------------
function UI.Open(id, data)
    EnsureScale()
    UI.Stack = {}
    UI.Active = true
    UI.OpenTime = CurTime()
    -- les touches déjà enfoncées (ex. Entrée du chat) ne déclenchent rien
    for _, def in pairs(KEYS) do
        def.st.was = IsDown(def)
        def.st.nextRep = CurTime() + 0.35
    end
    UI.Push(id, data, true)
    Snd("select")
end

hook.Add("Think", "PulseStaff_UI_Think", function()
    UI.Alpha = math.Approach(UI.Alpha, UI.Active and 1 or 0, FrameTime() * 7)

    if not UI.Active then
        if UI.Alpha <= 0 and #UI.Stack > 0 then UI.Stack = {} end
        return
    end

    if gui.IsGameUIVisible() then
        gui.HideGameUI()
        UI.Close()
        return
    end

    local f = Top()
    if not f then UI.Active = false return end
    local page = UI.Pages[f.id]
    if page and page.onThink then pcall(page.onThink, f) end
    if Refresh(f) then return end
    Poll()
end)

-- ------------------------------------------------------------
--  Rendu
-- ------------------------------------------------------------
function UI.Paint()
    if #UI.Stack == 0 or UI.Alpha <= 0.01 then return end
    if gui.IsGameUIVisible() then return end
    EnsureScale()

    local f = Top()
    local page = f and UI.Pages[f.id]
    if not page or not f.items then return end

    local ucfg = cfg.UI
    local W = S(ucfg.Width or 431)
    local leftSide = ucfg.Side ~= "right"
    local x = leftSide and S(ucfg.OffsetX or 40) or (ScrW() - W - S(ucfg.OffsetX or 40))
    x = x + (leftSide and -1 or 1) * S(26) * (1 - UI.Alpha)
    local y = S(ucfg.OffsetY or 60)

    surface.SetAlphaMultiplier(UI.Alpha)

    -- Bannière
    local bh = S(100)
    DrawBanner(x, y, W, bh)
    y = y + bh

    -- Sous-titre + compteur
    local sh = S(38)
    surface.SetDrawColor(0, 0, 0, 240)
    surface.DrawRect(x, y, W, sh)
    local subtitle = page.subtitle
    if isfunction(subtitle) then subtitle = subtitle(f.data) end
    draw.SimpleText(Fit(string.upper(tostring(subtitle or "")), "PulseUI.Sub", W * 0.7), "PulseUI.Sub", x + S(12), y + sh / 2, C_WHITE, TL, TC)

    local items, n = f.items, #f.items
    local total, pos = 0, 0
    for i, it in ipairs(items) do
        if Selectable(it) then
            total = total + 1
            if i <= f.index then pos = total end
        end
    end
    draw.SimpleText(pos .. " / " .. total, "PulseUI.Sub", x + W - S(12), y + sh / 2, C_WHITE, TR, TC)
    y = y + sh

    -- Lignes
    local mx = ucfg.MaxItems or 10
    local ih = S(38)
    for i = f.scroll + 1, math.min(n, f.scroll + mx) do
        local it = items[i]
        DrawRow(it, x, y, W, ih, i == f.index and Selectable(it))
        y = y + ih
    end

    -- Pied (chevrons haut/bas)
    local fh = S(30)
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawRect(x, y, W, fh)
    local canUp, canDown = f.scroll > 0, f.scroll + mx < n
    TriUp(x + W / 2 - S(16), y + fh / 2, S(8), S(4), canUp and C_WHITE or Color(255, 255, 255, 60))
    TriDown(x + W / 2 + S(16), y + fh / 2, S(8), S(4), canDown and C_WHITE or Color(255, 255, 255, 60))
    y = y + fh

    -- Description
    local it = items[f.index]
    local desc = it and Selectable(it) and it.desc or nil
    if desc == nil then desc = page.desc end
    if isfunction(desc) then desc = desc(f.data) end
    if desc and desc ~= "" then
        local lines = Wrap(desc, "PulseUI.Desc", W - S(24), 8)
        local lh = S(20)
        local bh2 = #lines * lh + S(18)
        surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
        surface.DrawRect(x, y, W, S(3))
        y = y + S(3)
        surface.SetDrawColor(0, 0, 0, 215)
        surface.DrawRect(x, y, W, bh2)
        for i, l in ipairs(lines) do
            draw.SimpleText(l, "PulseUI.Desc", x + S(12), y + S(9) + (i - 0.5) * lh, C_WHITE, TL, TC)
        end
        y = y + bh2
    end

    surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "PulseStaff_UI_Paint", UI.Paint)

