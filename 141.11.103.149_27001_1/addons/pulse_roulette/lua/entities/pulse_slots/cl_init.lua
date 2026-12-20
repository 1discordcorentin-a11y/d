-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_slots/cl_init.lua
include("shared.lua")

local C = PULSE_SLOTS
local L = #C.Strip

------------------------------------------------------------
-- POLICES
------------------------------------------------------------
surface.CreateFont("PSL_3D",       {font = "Roboto", size = 64, weight = 800})
surface.CreateFont("PSL_3DSmall",  {font = "Roboto", size = 32, weight = 600})
surface.CreateFont("PSL_Title",    {font = "Times New Roman", size = 30, weight = 700})
surface.CreateFont("PSL_Serif",    {font = "Times New Roman", size = 22, weight = 700})
surface.CreateFont("PSL_LED",      {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PSL_LEDBig",   {font = "Roboto", size = 38, weight = 800})
surface.CreateFont("PSL_LEDSmall", {font = "Roboto", size = 17, weight = 600})
surface.CreateFont("PSL_Money",    {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PSL_Label",    {font = "Roboto", size = 16, weight = 700})
surface.CreateFont("PSL_Sub",      {font = "Roboto", size = 14, weight = 600})
surface.CreateFont("PSL_Seven",    {font = "Roboto", size = 92, weight = 900, italic = true})
surface.CreateFont("PSL_SevenSm",  {font = "Roboto", size = 30, weight = 900, italic = true})
surface.CreateFont("PSL_Bar",      {font = "Roboto", size = 34, weight = 900})
surface.CreateFont("PSL_BarSm",    {font = "Roboto", size = 13, weight = 900})
surface.CreateFont("PSL_Mult",     {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PSL_Spin",     {font = "Roboto", size = 40, weight = 900})
surface.CreateFont("PSL_Chip",     {font = "Roboto", size = 12, weight = 800})
surface.CreateFont("PSL_ChipBig",  {font = "Roboto", size = 17, weight = 800})

------------------------------------------------------------
-- COULEURS
------------------------------------------------------------
local GOLD     = Color(214, 174, 70)
local GOLD_HI  = Color(255, 226, 135)
local GOLD_DIM = Color(140, 108, 38)
local CREAM    = Color(236, 228, 196)
local AMBER    = Color(255, 176, 32)
local AMBER_DK = Color(48, 32, 4)
local BLACKA   = Color(0, 0, 0, 120)
local WOOD_1   = Color(26, 14, 7)
local WOOD_2   = Color(92, 56, 25)
local WOOD_3   = Color(58, 33, 15)
local SHADOW   = Color(0, 0, 0, 120)
local VELVET   = Color(96, 14, 26)   -- fond rouge de la machine
local REEL_BG  = Color(244, 238, 220)
local RED      = Color(205, 30, 40)
local GREEN_TX = Color(110, 230, 130)
local BTN_TXT  = Color(30, 18, 4)

local function Money(n)
    if n == math.floor(n) then return "$" .. string.Comma(n) end
    return "$" .. string.Comma(math.floor(n))
end

local function Short(n)
    if n >= 1000000 then return math.floor(n / 100000) / 10 .. "M" end
    if n >= 1000 then return math.floor(n / 100) / 10 .. "k" end
    return tostring(n)
end

------------------------------------------------------------
-- Rendu 3D2D au-dessus de la machine
------------------------------------------------------------
function ENT:Draw()
    self:DrawModel()
    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(self:GetPos()) > 600 * 600 then return end

    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 26)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleText("Machine à sous", "PSL_3D", 0, 0, color_white, 1, 1)
        draw.SimpleText("JACKPOT  " .. Money(GetGlobalInt("PulseSlots_Jackpot", 0)), "PSL_3DSmall", 0, 52, GOLD_HI, 1, 1)
        local u = self:GetUser()
        if IsValid(u) and u ~= lp then
            draw.SimpleText("Occupée", "PSL_3DSmall", 0, 92, Color(240, 100, 90), 1, 1)
        else
            draw.SimpleText("[E] Pour jouer", "PSL_3DSmall", 0, 92, color_white, 1, 1)
        end
    cam.End3D2D()
end

------------------------------------------------------------
-- Helpers de dessin
------------------------------------------------------------
local function Circle(cx, cy, r, col, seg)
    seg = seg or 32
    local pts = {}
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * 360)
        pts[#pts + 1] = {x = cx + math.sin(a) * r, y = cy - math.cos(a) * r}
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
end

local function Ellipse(cx, cy, rx, ry, col, seg)
    seg = seg or 28
    local pts = {}
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * 360)
        pts[#pts + 1] = {x = cx + math.sin(a) * rx, y = cy - math.cos(a) * ry}
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
end

local function Poly(col, ...)
    local a, pts = {...}, {}
    for i = 1, #a, 2 do pts[#pts + 1] = {x = a[i], y = a[i + 1]} end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
end

local function RingSlice(cx, cy, rIn, rOut, a1, a2, col)
    Poly(col,
        cx + math.sin(a1) * rOut, cy - math.cos(a1) * rOut,
        cx + math.sin(a2) * rOut, cy - math.cos(a2) * rOut,
        cx + math.sin(a2) * rIn,  cy - math.cos(a2) * rIn,
        cx + math.sin(a1) * rIn,  cy - math.cos(a1) * rIn)
end

local function Vignette(x, y, w, h, n, maxA)
    for i = 0, n - 1 do
        surface.SetDrawColor(0, 0, 0, maxA * (1 - i / n) ^ 2)
        surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2, 1)
    end
end

local function Panel(w, h)
    draw.RoundedBox(8, 0, 0, w, h, BLACKA)
    surface.SetDrawColor(GOLD_DIM)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
end

------------------------------------------------------------
-- Jetons de mise
------------------------------------------------------------
local TIERS = {
    [20]   = {col = Color(226, 226, 230), edge = Color(50, 90, 175),   txt = Color(20, 20, 20)},
    [50]   = {col = Color(196, 36, 40),   edge = Color(240, 240, 240), txt = color_white},
    [100]  = {col = Color(30, 30, 34),    edge = Color(214, 174, 70),  txt = color_white},
    [500]  = {col = Color(112, 52, 150),  edge = Color(240, 240, 240), txt = color_white},
    [1000] = {col = Color(228, 176, 36),  edge = Color(40, 30, 10),    txt = Color(30, 20, 0)},
    [5000] = {col = Color(30, 110, 60),   edge = Color(240, 240, 240), txt = color_white},
}
local DEFAULT_TIER = TIERS[20]

local function DrawChip(cx, cy, r, tier, label, font)
    Circle(cx + 1.5, cy + 3, r, SHADOW, 28)
    Circle(cx, cy, r, tier.col, 28)
    for i = 0, 7 do
        local a = math.rad(i * 45)
        RingSlice(cx, cy, r * 0.8, r, a - 0.17, a + 0.17, tier.edge)
    end
    Circle(cx, cy, r * 0.74, tier.edge, 28)
    Circle(cx, cy, r * 0.69, tier.col, 28)
    if label then
        draw.SimpleText(label, font or "PSL_Chip", cx, cy, tier.txt, 1, 1)
    end
end

------------------------------------------------------------
-- Symboles (dessinés, aucune texture)
------------------------------------------------------------
local Symbols = {}

Symbols.cherry = function(cx, cy, s)
    surface.SetDrawColor(70, 130, 40)
    for o = -1, 1 do
        surface.DrawLine(cx - 0.17 * s + o, cy + 0.05 * s, cx + 0.08 * s + o, cy - 0.33 * s)
        surface.DrawLine(cx + 0.2 * s + o, cy + 0.1 * s, cx + 0.08 * s + o, cy - 0.33 * s)
    end
    Ellipse(cx + 0.2 * s, cy - 0.33 * s, 0.15 * s, 0.06 * s, Color(80, 160, 50), 16)
    Circle(cx - 0.18 * s, cy + 0.2 * s, 0.21 * s, Color(150, 14, 28), 24)
    Circle(cx - 0.18 * s, cy + 0.2 * s, 0.19 * s, Color(214, 30, 46), 24)
    Circle(cx - 0.24 * s, cy + 0.13 * s, 0.05 * s, Color(255, 255, 255, 150), 12)
    Circle(cx + 0.2 * s, cy + 0.24 * s, 0.21 * s, Color(150, 14, 28), 24)
    Circle(cx + 0.2 * s, cy + 0.24 * s, 0.19 * s, Color(214, 30, 46), 24)
    Circle(cx + 0.14 * s, cy + 0.17 * s, 0.05 * s, Color(255, 255, 255, 150), 12)
end

Symbols.lemon = function(cx, cy, s)
    Ellipse(cx, cy, 0.44 * s, 0.31 * s, Color(160, 128, 10), 28)
    Ellipse(cx, cy, 0.41 * s, 0.28 * s, Color(244, 214, 40), 28)
    Ellipse(cx - 0.1 * s, cy - 0.08 * s, 0.16 * s, 0.07 * s, Color(255, 250, 170, 170), 16)
    Ellipse(cx + 0.44 * s, cy, 0.05 * s, 0.035 * s, Color(160, 128, 10), 10)
    Ellipse(cx - 0.44 * s, cy, 0.05 * s, 0.035 * s, Color(160, 128, 10), 10)
end

Symbols.plum = function(cx, cy, s)
    Circle(cx, cy + 0.04 * s, 0.35 * s, Color(60, 16, 90), 32)
    Circle(cx, cy + 0.04 * s, 0.32 * s, Color(120, 44, 170), 32)
    Circle(cx - 0.12 * s, cy - 0.07 * s, 0.07 * s, Color(255, 255, 255, 120), 14)
    surface.SetDrawColor(90, 60, 30)
    for o = -1, 1 do surface.DrawLine(cx + o, cy - 0.3 * s, cx + 0.04 * s + o, cy - 0.44 * s) end
    Ellipse(cx + 0.14 * s, cy - 0.4 * s, 0.14 * s, 0.06 * s, Color(80, 160, 50), 16)
end

Symbols.bell = function(cx, cy, s)
    Circle(cx, cy - 0.38 * s, 0.06 * s, GOLD_DIM, 14)
    Circle(cx, cy - 0.04 * s, 0.31 * s, GOLD_DIM, 28)
    Circle(cx, cy - 0.04 * s, 0.28 * s, GOLD, 28)
    Poly(GOLD_DIM, cx - 0.31 * s, cy - 0.04 * s, cx + 0.31 * s, cy - 0.04 * s, cx + 0.45 * s, cy + 0.27 * s, cx - 0.45 * s, cy + 0.27 * s)
    Poly(GOLD, cx - 0.28 * s, cy - 0.04 * s, cx + 0.28 * s, cy - 0.04 * s, cx + 0.41 * s, cy + 0.25 * s, cx - 0.41 * s, cy + 0.25 * s)
    Ellipse(cx - 0.1 * s, cy - 0.1 * s, 0.06 * s, 0.14 * s, Color(255, 245, 190, 150), 12)
    Circle(cx, cy + 0.34 * s, 0.07 * s, GOLD_HI, 14)
end

Symbols.bar = function(cx, cy, s)
    local w, h = 0.9 * s, 0.44 * s
    draw.RoundedBox(6, cx - w / 2, cy - h / 2, w, h, GOLD_HI)
    draw.RoundedBox(5, cx - w / 2 + 3, cy - h / 2 + 3, w - 6, h - 6, Color(14, 14, 16))
    draw.SimpleText("BAR", s < 50 and "PSL_BarSm" or "PSL_Bar", cx, cy, GOLD_HI, 1, 1)
end

Symbols.seven = function(cx, cy, s)
    local font = s < 50 and "PSL_SevenSm" or "PSL_Seven"
    draw.SimpleTextOutlined("7", font, cx, cy, RED, 1, 1, s < 50 and 1 or 3, GOLD_HI)
end

local function DrawSymbol(name, cx, cy, s)
    local f = Symbols[name]
    if f then f(cx, cy, s) end
end

------------------------------------------------------------
-- État des rouleaux (client)
------------------------------------------------------------
local SYM_H, REEL_W = 104, 150

local Reels = {}
for i = 1, 3 do Reels[i] = {pos = math.random(0, L - 1), anim = nil} end

local Last = {payout = nil, bet = 0, jack = false, shown = false}
local SpinState = nil -- {start, stopped = {}, endAt}

net.Receive("PulseSlots_Spin", function()
    local bet = net.ReadUInt(32)
    local payout = net.ReadUInt(32)
    local jack = net.ReadBool()
    local now = CurTime()

    for i = 1, 3 do
        local f = net.ReadUInt(6)
        local r = Reels[i]
        local p0 = r.pos
        local turns = i
        local endPos = f + L * (math.floor(p0 / L) + turns)
        r.anim = {start = now, stop = now + C.ReelStops[i], p0 = p0, p1 = endPos}
    end

    SpinState = {stopped = {}, endAt = now + C.SpinTime, done = false}
    Last = {payout = payout, bet = bet, jack = jack, shown = false}
end)

-- profil de vitesse : vitesse constante puis freinage
local function Progress(t)
    local a = 0.6
    local v = 2 / (1 + a)
    if t <= a then return v * t end
    local d = t - a
    return v * a + v * d - v * d * d / (2 * (1 - a))
end

local function UpdateReels()
    local now = CurTime()
    for i = 1, 3 do
        local r = Reels[i]
        if r.anim then
            local an = r.anim
            local t = (now - an.start) / (an.stop - an.start)
            if t >= 1 then
                r.pos = an.p1 % L
                r.anim = nil
                if SpinState and not SpinState.stopped[i] then
                    SpinState.stopped[i] = true
                    surface.PlaySound("garrysmod/ui_click.wav")
                end
            else
                r.pos = an.p0 + (an.p1 - an.p0) * Progress(t)
            end
        end
    end

    if SpinState and not SpinState.done and now >= SpinState.endAt then
        SpinState.done = true
        if Last.payout and Last.payout > 0 then
            surface.PlaySound(Last.jack and "ambient/alarms/warningbell1.wav" or "buttons/bell1.wav")
        end
    end
end

local function IsSpinning()
    return SpinState ~= nil and not SpinState.done
end

------------------------------------------------------------
-- Menu
------------------------------------------------------------
local function OpenMenu(ent)
    if IsValid(PULSE_SLOTS_MENU) then PULSE_SLOTS_MENU:Remove() end

    local FW, FH = 900, 720
    local RX, RY, RW, RH = 40, 100, 520, 336
    local selected = 1 -- index dans C.Bets

    local frame = vgui.Create("DFrame")
    PULSE_SLOTS_MENU = frame
    frame:SetSize(FW, FH)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    frame.Paint = function(s, w, h)
        draw.RoundedBox(18, 0, 0, w, h, WOOD_1)
        draw.RoundedBox(16, 2, 2, w - 4, h - 4, WOOD_2)
        draw.RoundedBox(14, 6, 6, w - 12, h - 12, WOOD_3)
        draw.RoundedBox(10, 11, 11, w - 22, h - 22, GOLD_DIM)
        draw.RoundedBox(9, 13, 13, w - 26, h - 26, WOOD_1)
        draw.RoundedBox(8, 15, 15, w - 30, h - 30, VELVET)
        Vignette(15, 15, w - 30, h - 30, 28, 130)

        draw.SimpleText("MACHINE À SOUS", "PSL_Title", 38, 42, GOLD_HI, 0, 1)
        draw.SimpleText("PULSE CASINO   ·   JACKPOT PROGRESSIF", "PSL_Sub", 40, 70, CREAM, 0, 1)
    end

    frame.Think = function(s)
        UpdateReels()
        if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > (C.UseDistance + 80) ^ 2 then
            s:Remove()
        end
    end

    frame.OnRemove = function()
        if IsValid(ent) then
            net.Start("PulseSlots_Close")
            net.WriteEntity(ent)
            net.SendToServer()
        end
    end

    local function Bet() return C.Bets[selected] end

    local function Busy()
        return IsSpinning() or (IsValid(ent) and ent:GetSpinning())
    end

    local function Spin()
        if Busy() then return end
        net.Start("PulseSlots_Spin")
        net.WriteEntity(ent)
        net.WriteUInt(Bet(), 32)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    frame.OnKeyCodePressed = function(s, key)
        if key == KEY_SPACE or key == KEY_ENTER then Spin() end
    end

    -- bouton fermer
    local close = vgui.Create("DButton", frame)
    close:SetPos(FW - 52, 30)
    close:SetSize(30, 30)
    close:SetText("")
    close.Paint = function(s, w, h)
        local hot = s:IsHovered()
        Circle(w / 2, h / 2, w / 2, GOLD_DIM, 32)
        Circle(w / 2, h / 2, w / 2 - 2, hot and Color(190, 40, 36) or WOOD_1, 32)
        surface.SetDrawColor(GOLD_HI)
        for o = 0, 1 do
            surface.DrawLine(w / 2 - 5, h / 2 - 5 + o, w / 2 + 5, h / 2 + 5 + o)
            surface.DrawLine(w / 2 - 5, h / 2 + 5 + o, w / 2 + 5, h / 2 - 5 + o)
        end
    end
    close.DoClick = function() frame:Remove() end

    -- afficheur jackpot
    local jp = vgui.Create("DPanel", frame)
    jp:SetPos(330, 24)
    jp:SetSize(480, 58)
    jp.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, Color(6, 6, 8))
        draw.RoundedBoxEx(6, 2, 2, w - 4, (h - 4) * 0.4, Color(255, 255, 255, 10), true, true, false, false)
        local k = 0.75 + 0.25 * math.abs(math.sin(CurTime() * 2))
        draw.SimpleText("JACKPOT", "PSL_LED", 20, h / 2, Color(255 * k, 70 * k, 55 * k), 0, 1)
        draw.SimpleText(Money(GetGlobalInt("PulseSlots_Jackpot", 0)), "PSL_LEDBig", w - 20, h / 2, AMBER, TEXT_ALIGN_RIGHT, 1)
    end

    -- rouleaux
    local reels = vgui.Create("DPanel", frame)
    reels:SetPos(RX, RY)
    reels:SetSize(RW, RH)
    reels.Paint = function(s, w, h)
        -- caisson doré
        draw.RoundedBox(14, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(12, 3, 3, w - 6, h - 6, GOLD)
        draw.RoundedBox(10, 8, 8, w - 16, h - 16, Color(20, 10, 6))

        local gap = 12
        local total = REEL_W * 3 + gap * 2
        local x0 = (w - total) / 2
        local y0 = (h - SYM_H * 3) / 2
        local cy = y0 + SYM_H * 1.5

        local sx, sy = s:LocalToScreen(0, 0)
        local win = Last.payout and Last.payout > 0 and not IsSpinning()

        for i = 1, 3 do
            local rx = x0 + (i - 1) * (REEL_W + gap)
            local r = Reels[i]

            draw.RoundedBox(4, rx, y0, REEL_W, SYM_H * 3, REEL_BG)

            render.SetScissorRect(sx + rx, sy + y0, sx + rx + REEL_W, sy + y0 + SYM_H * 3, true)
                local base = math.floor(r.pos)
                local frac = r.pos - base
                for k = -1, 2 do
                    local name = C.Strip[((base + k) % L) + 1]
                    local y = cy + (frac - k) * SYM_H
                    DrawSymbol(name, rx + REEL_W / 2, y, 84)
                end
            render.SetScissorRect(0, 0, 0, 0, false)

            -- ombrage cylindrique
            for j = 0, 24 do
                local a = 120 * (1 - j / 25) ^ 2
                surface.SetDrawColor(0, 0, 0, a)
                surface.DrawRect(rx, y0 + j * 2, REEL_W, 2)
                surface.DrawRect(rx, y0 + SYM_H * 3 - (j + 1) * 2, REEL_W, 2)
            end
        end

        -- ligne de gain
        surface.SetDrawColor(220, 40, 40, 190)
        surface.DrawRect(x0 - 6, cy - 1, total + 12, 2)
        Poly(GOLD_HI, x0 - 20, cy - 9, x0 - 7, cy, x0 - 20, cy + 9)
        Poly(GOLD_HI, x0 + total + 20, cy - 9, x0 + total + 20, cy + 9, x0 + total + 7, cy)

        if win then
            local k = math.abs(math.sin(CurTime() * 5))
            surface.SetDrawColor(255, 226, 120, 140 + 115 * k)
            surface.DrawOutlinedRect(x0 - 3, cy - SYM_H / 2, total + 6, SYM_H, 3)
            surface.SetDrawColor(255, 215, 90, 20 + 30 * k)
            surface.DrawRect(x0, cy - SYM_H / 2, total, SYM_H)
        end
    end

    -- afficheur de gain
    local winp = vgui.Create("DPanel", frame)
    winp:SetPos(RX, 448)
    winp:SetSize(RW, 64)
    winp.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, Color(6, 6, 8))
        draw.RoundedBoxEx(6, 2, 2, w - 4, (h - 4) * 0.4, Color(255, 255, 255, 10), true, true, false, false)

        if IsSpinning() then
            draw.SimpleText("LES ROULEAUX TOURNENT…", "PSL_LED", w / 2, h / 2, AMBER, 1, 1)
        elseif Last.payout == nil then
            draw.SimpleText("CHOISISSEZ VOTRE MISE ET LANCEZ", "PSL_LED", w / 2, h / 2, Color(160, 112, 24), 1, 1)
        elseif Last.payout > 0 then
            local k = math.abs(math.sin(CurTime() * 5))
            local col = Color(255, 176 + 50 * k, 32 + 80 * k)
            local label = Last.jack and "JACKPOT !!!" or "GAIN"
            draw.SimpleText(label, "PSL_LED", 20, h / 2, col, 0, 1)
            draw.SimpleText("+" .. Money(Last.payout), "PSL_LEDBig", w - 20, h / 2, col, TEXT_ALIGN_RIGHT, 1)
        else
            draw.SimpleText("PAS DE GAIN", "PSL_LED", w / 2, h / 2, Color(160, 112, 24), 1, 1)
        end
    end

    -- table des gains
    local pay = vgui.Create("DPanel", frame)
    pay:SetPos(590, 100)
    pay:SetSize(270, 412)
    pay.Paint = function(s, w, h)
        Panel(w, h)
        draw.SimpleText("TABLE DES GAINS", "PSL_Label", w / 2, 22, GOLD, 1, 1)
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawLine(16, 40, w - 16, 40)

        local rows = {
            {{"seven", "seven", "seven"}, "JACKPOT"},
            {{"bar", "bar", "bar"},       "x" .. C.Pay3.bar},
            {{"bell", "bell", "bell"},    "x" .. C.Pay3.bell},
            {{"cherry", "cherry", "cherry"}, "x" .. C.Pay3.cherry},
            {{"plum", "plum", "plum"},    "x" .. C.Pay3.plum},
            {{"lemon", "lemon", "lemon"}, "x" .. C.Pay3.lemon},
        }
        if C.PayCherry2 > 0 then rows[#rows + 1] = {{"cherry", "cherry"}, "x" .. C.PayCherry2} end
        if C.PaySeven2 > 0 then rows[#rows + 1] = {{"seven", "seven"}, "x" .. C.PaySeven2} end
        if C.PayCherry1 > 0 then rows[#rows + 1] = {{"cherry"}, "x" .. C.PayCherry1} end
        for i, row in ipairs(rows) do
            local y = 46 + (i - 1) * 36 + 18
            for j, sym in ipairs(row[1]) do
                DrawSymbol(sym, 34 + (j - 1) * 34, y, 30)
            end
            local col = i == 1 and AMBER or GOLD_HI
            draw.SimpleText(row[2], "PSL_Mult", w - 16, y, col, TEXT_ALIGN_RIGHT, 1)
        end

        draw.SimpleText("Jackpot complet dès " .. Money(C.JackpotMinBet) .. " de mise", "PSL_Sub", w / 2, h - 36, CREAM, 1, 1)
        draw.SimpleText("(en dessous : x" .. C.JackpotMult .. ")", "PSL_Sub", w / 2, h - 18, CREAM, 1, 1)
    end

    -- plateau de contrôle
    local tray = vgui.Create("DPanel", frame)
    tray:SetPos(40, 526)
    tray:SetSize(820, 160)
    tray.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(24, 14, 8, 230))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("CHOISISSEZ VOTRE MISE", "PSL_Label", 18, 16, GOLD, 0, 1)

        local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0
        draw.SimpleText("SOLDE", "PSL_Label", 18, 134, GOLD, 0, 1)
        draw.SimpleText(Money(money), "PSL_Money", 90, 134, GOLD_HI, 0, 1)
        draw.SimpleText("ESPACE : lancer", "PSL_Sub", w - 18, 134, CREAM, TEXT_ALIGN_RIGHT, 1)
    end

    for i, v in ipairs(C.Bets) do
        local b = vgui.Create("DButton", tray)
        b:SetPos(18 + (i - 1) * 84, 30)
        b:SetSize(76, 72)
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = function(s, w, h)
            local sel = selected == i
            local lift = sel and 5 or (s:IsHovered() and 2 or 0)
            if sel then
                Circle(w / 2, h / 2 + 2, 33, GOLD_HI, 40)
                Circle(w / 2, h / 2 + 2, 30, Color(24, 14, 8), 40)
            end
            DrawChip(w / 2, h / 2 + 2 - lift, 27, TIERS[v] or DEFAULT_TIER, Short(v), "PSL_ChipBig")
        end
        b.DoClick = function()
            selected = i
            surface.PlaySound("garrysmod/ui_click.wav")
        end
    end

    -- bouton SPIN
    local spin = vgui.Create("DButton", tray)
    spin:SetPos(540, 28)
    spin:SetSize(262, 76)
    spin:SetText("")
    spin:SetCursor("hand")
    spin.Paint = function(s, w, h)
        local on = not Busy()
        local hot = on and s:IsHovered()
        local down = on and s:IsDown()
        draw.RoundedBox(12, 0, 0, w, h, on and GOLD_DIM or Color(50, 40, 24))
        draw.RoundedBox(11, 3, 3, w - 6, h - 6, on and (hot and Color(230, 52, 56) or Color(190, 30, 40)) or Color(70, 60, 40))
        if on then
            draw.RoundedBoxEx(11, 3, 3, w - 6, (h - 6) * 0.45, Color(255, 255, 255, 40), true, true, false, false)
        end
        draw.SimpleText("SPIN  " .. Money(Bet()), "PSL_Spin", w / 2, h / 2 + (down and 2 or 0), on and color_white or Color(130, 118, 90), 1, 1)
    end
    spin.DoClick = Spin
end

net.Receive("PulseSlots_Open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then OpenMenu(ent) end
end)

