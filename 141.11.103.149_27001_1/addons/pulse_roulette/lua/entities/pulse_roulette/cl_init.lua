-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_roulette/cl_init.lua
include("shared.lua")

local C = PULSE_ROULETTE

------------------------------------------------------------
-- POLICES
------------------------------------------------------------
surface.CreateFont("PRoul_3D",      {font = "Roboto", size = 64, weight = 800})
surface.CreateFont("PRoul_3DSmall", {font = "Roboto", size = 32, weight = 600})
surface.CreateFont("PRoul_Title",   {font = "Times New Roman", size = 30, weight = 700})
surface.CreateFont("PRoul_Serif",   {font = "Times New Roman", size = 24, weight = 700})
surface.CreateFont("PRoul_Num",     {font = "Roboto", size = 26, weight = 800})
surface.CreateFont("PRoul_LED",     {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PRoul_LEDSmall",{font = "Roboto", size = 17, weight = 600})
surface.CreateFont("PRoul_Money",   {font = "Roboto", size = 34, weight = 800})
surface.CreateFont("PRoul_Label",   {font = "Roboto", size = 16, weight = 700})
surface.CreateFont("PRoul_Sub",     {font = "Roboto", size = 14, weight = 600})
surface.CreateFont("PRoul_Wheel",   {font = "Roboto", size = 13, weight = 800})
surface.CreateFont("PRoul_Chip",    {font = "Roboto", size = 12, weight = 800})
surface.CreateFont("PRoul_ChipBig", {font = "Roboto", size = 17, weight = 800})
surface.CreateFont("PRoul_Center",  {font = "Roboto", size = 36, weight = 800})

------------------------------------------------------------
-- COULEURS
------------------------------------------------------------
local GOLD     = Color(214, 174, 70)
local GOLD_HI  = Color(255, 226, 135)
local GOLD_DIM = Color(140, 108, 38)
local CREAM    = Color(236, 228, 196)
local LINE     = Color(236, 228, 196, 190)
local AMBER    = Color(255, 176, 32)
local AMBER_DK = Color(48, 32, 4)
local LEDRED   = Color(255, 70, 55)
local BLACKA   = Color(0, 0, 0, 120)

-- Tapis : vert casino classique.
-- Pour un tapis rouge/bordeaux comme sur ta photo, remplace par : Color(112, 18, 28)
local FELT     = Color(12, 82, 48)

local WOOD_1   = Color(26, 14, 7)
local WOOD_2   = Color(92, 56, 25)
local WOOD_3   = Color(58, 33, 15)

local T_RED    = Color(192, 28, 38)
local T_BLACK  = Color(22, 22, 25)
local T_GREEN  = Color(14, 128, 66)

local SHADOW   = Color(0, 0, 0, 120)
local GLOSS    = Color(255, 255, 255, 26)

local MyBets = {}
net.Receive("PulseRoulette_MyBets", function()
    MyBets = net.ReadTable()
end)

local function Money(n) return "$" .. string.Comma(math.floor(n)) end

local function Short(n)
    if n >= 1000000 then return math.floor(n / 100000) / 10 .. "M" end
    if n >= 1000 then return math.floor(n / 100) / 10 .. "k" end
    return tostring(n)
end

local function ColorOf(n)
    if n == 0 then return T_GREEN end
    return C.Reds[n] and T_RED or T_BLACK
end

local function Descr(n)
    if n == 0 then return "ZÉRO" end
    return n .. "   " .. (C.Reds[n] and "ROUGE" or "NOIR") .. "   " .. (n % 2 == 0 and "PAIR" or "IMPAIR") .. "   " .. (n <= 18 and "MANQUE" or "PASSE")
end

------------------------------------------------------------
-- Rendu 3D2D au-dessus de la table
------------------------------------------------------------
function ENT:Draw()
    self:DrawModel()
    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(self:GetPos()) > 600 * 600 then return end

    local pos = self:GetPos() + Vector(0, 0, self:OBBMaxs().z + 22)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        draw.SimpleText("Roulette", "PRoul_3D", 0, 0, color_white, 1, 1)
        draw.SimpleText("[E] Pour miser", "PRoul_3DSmall", 0, 56, color_white, 1, 1)
    cam.End3D2D()
end

------------------------------------------------------------
-- Helpers de dessin
------------------------------------------------------------
local function Circle(cx, cy, r, col, seg)
    seg = seg or 48
    local pts = {}
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * 360)
        pts[#pts + 1] = {x = cx + math.sin(a) * r, y = cy - math.cos(a) * r}
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
end

local function RingSlice(cx, cy, rIn, rOut, a1, a2, col)
    local pts = {
        {x = cx + math.sin(a1) * rOut, y = cy - math.cos(a1) * rOut},
        {x = cx + math.sin(a2) * rOut, y = cy - math.cos(a2) * rOut},
        {x = cx + math.sin(a2) * rIn,  y = cy - math.cos(a2) * rIn},
        {x = cx + math.sin(a1) * rIn,  y = cy - math.cos(a1) * rIn},
    }
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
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
-- Jetons de casino
------------------------------------------------------------
local TIERS = {
    {v = 20,    col = Color(226, 226, 230), edge = Color(50, 90, 175),   txt = Color(20, 20, 20)},
    {v = 50,    col = Color(196, 36, 40),   edge = Color(240, 240, 240), txt = color_white},
    {v = 100,   col = Color(30, 30, 34),    edge = Color(214, 174, 70),  txt = color_white},
    {v = 500,   col = Color(112, 52, 150),  edge = Color(240, 240, 240), txt = color_white},
    {v = 1000,  col = Color(228, 176, 36),  edge = Color(40, 30, 10),    txt = Color(30, 20, 0)},
    {v = 5000,  col = Color(30, 110, 60),   edge = Color(240, 240, 240), txt = color_white},
    {v = 10000, col = Color(20, 70, 140),   edge = Color(214, 174, 70),  txt = color_white},
}

local function TierFor(amount)
    local t = TIERS[1]
    for _, tier in ipairs(TIERS) do
        if amount >= tier.v then t = tier end
    end
    return t
end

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
        draw.SimpleText(label, font or "PRoul_Chip", cx, cy, tier.txt, 1, 1)
    end
end

------------------------------------------------------------
-- Roue
------------------------------------------------------------
local STEP = 360 / 37

local function WheelState(ent)
    local res = ent:GetResult()
    if res < 0 then return CurTime() * 8, nil end
    local final = -C.Index[res] * STEP
    if ent:GetPhase() == 2 then
        local t = math.Clamp(1 - (ent:GetEndTime() - CurTime()) / C.SpinTime, 0, 1)
        local e = 1 - (1 - t) ^ 3
        return final + (1 - e) * 360 * 6, e
    end
    return final, 1
end

local SILVER = Color(190, 192, 200)
local WHEEL_BOWL = Color(70, 42, 20)

local function PaintWheel(ent, s, w, h)
    local cx, cy = w / 2, h / 2
    local rIn, rOut = 84, 120

    -- bois + cadre doré + piste de la bille
    Circle(cx, cy, 161, Color(30, 17, 8))
    Circle(cx, cy, 158, WOOD_2)
    Circle(cx, cy, 151, WOOD_3)
    Circle(cx, cy, 147, GOLD_DIM)
    Circle(cx, cy, 144, GOLD)
    Circle(cx, cy, 141, Color(26, 26, 30))
    Circle(cx, cy, 138, Color(56, 58, 66))
    Circle(cx, cy, 124, Color(36, 38, 44))

    local rot, e = WheelState(ent)

    for i = 0, 36 do
        local n = C.Wheel[i + 1]
        local a1 = math.rad(rot + (i - 0.5) * STEP)
        local a2 = math.rad(rot + (i + 0.5) * STEP)
        RingSlice(cx, cy, rIn, rOut, a1, a2, ColorOf(n))
    end

    -- séparateurs métalliques
    for i = 0, 36 do
        local a = math.rad(rot + (i - 0.5) * STEP)
        RingSlice(cx, cy, rIn, rOut + 2, a - 0.007, a + 0.007, SILVER)
    end

    -- numéros (texte droit, toujours lisible)
    for i = 0, 36 do
        local n = C.Wheel[i + 1]
        local am = math.rad(rot + i * STEP)
        local tx, ty = cx + math.sin(am) * 102, cy - math.cos(am) * 102
        draw.SimpleText(n, "PRoul_Wheel", tx + 1, ty + 1, Color(0, 0, 0, 200), 1, 1)
        draw.SimpleText(n, "PRoul_Wheel", tx, ty, color_white, 1, 1)
    end

    -- cuvette en bois + turret doré
    Circle(cx, cy, rIn, WHEEL_BOWL)
    Circle(cx, cy, rIn - 6, Color(104, 64, 30))
    Circle(cx, cy, rIn - 16, Color(62, 37, 17))
    Circle(cx, cy, 56, Color(40, 24, 12))

    for k = 0, 3 do
        local a = math.rad(rot + k * 90)
        RingSlice(cx, cy, 8, 58, a - 0.075, a + 0.075, GOLD)
        Circle(cx + math.sin(a) * 58, cy - math.cos(a) * 58, 5, GOLD_HI, 16)
    end

    Circle(cx, cy, 24, GOLD_DIM)
    Circle(cx, cy, 20, GOLD)
    Circle(cx, cy, 8, GOLD_HI)

    -- numéro gagnant au centre
    local ph = ent:GetPhase()
    if ph == 3 then
        local n = ent:GetResult()
        Circle(cx, cy, 38, GOLD)
        Circle(cx, cy, 34, ColorOf(n))
        draw.SimpleText(n, "PRoul_Center", cx, cy, color_white, 1, 1)
    end

    -- bille
    if e then
        local ba = math.rad(-(1 - e) * 360 * 8)
        local br = 130 - 28 * (e ^ 2.2)
        local bx, by = cx + math.sin(ba) * br, cy - math.cos(ba) * br
        Circle(bx + 1.5, by + 2, 5, SHADOW, 16)
        Circle(bx, by, 5, Color(245, 245, 245), 16)
        Circle(bx - 1.5, by - 1.5, 2, color_white, 12)
    end

    -- repère fixe
    draw.NoTexture()
    surface.SetDrawColor(20, 12, 4)
    surface.DrawPoly({
        {x = cx - 12, y = cy - 157},
        {x = cx + 12, y = cy - 157},
        {x = cx,      y = cy - 126},
    })
    surface.SetDrawColor(GOLD_HI)
    surface.DrawPoly({
        {x = cx - 9, y = cy - 154},
        {x = cx + 9, y = cy - 154},
        {x = cx,     y = cy - 131},
    })
end

------------------------------------------------------------
-- Menu
------------------------------------------------------------
local function Stake(btype, value)
    for _, b in ipairs(MyBets) do
        if b.type == btype and b.value == value then return b.amount end
    end
    return 0
end

local function OpenMenu(ent)
    if IsValid(PULSE_ROULETTE_MENU) then PULSE_ROULETTE_MENU:Remove() end

    local hov = nil -- case survolée : {t = type, v = valeur}

    local function Covered(n)
        if not hov then return false end
        if hov.t == "straight" then return n == hov.v end
        return C.IsWin(hov.t, hov.v, n)
    end

    local FW, FH = 1200, 700
    local TX, TY = 392, 100
    local ZW, CW, CH, DH, OH = 56, 56, 60, 46, 54
    local TW, TH = ZW + 13 * CW, 3 * CH + DH + OH

    local frame = vgui.Create("DFrame")
    PULSE_ROULETTE_MENU = frame
    frame:SetSize(FW, FH)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    frame.Paint = function(s, w, h)
        -- cadre en bois verni + filet doré
        draw.RoundedBox(18, 0, 0, w, h, WOOD_1)
        draw.RoundedBox(16, 2, 2, w - 4, h - 4, WOOD_2)
        draw.RoundedBox(14, 6, 6, w - 12, h - 12, WOOD_3)
        draw.RoundedBox(10, 11, 11, w - 22, h - 22, GOLD_DIM)
        draw.RoundedBox(9, 13, 13, w - 26, h - 26, WOOD_1)
        draw.RoundedBox(8, 15, 15, w - 30, h - 30, FELT)
        Vignette(15, 15, w - 30, h - 30, 28, 130)

        -- titre
        draw.SimpleText("ROULETTE FRANÇAISE", "PRoul_Title", 38, 42, GOLD_HI, 0, 1)
        draw.SimpleText("PULSE CASINO   ·   UN SEUL ZÉRO", "PRoul_Sub", 40, 70, CREAM, 0, 1)

        -- filets dorés autour du tapis
        surface.SetDrawColor(GOLD)
        surface.DrawOutlinedRect(TX - 6, TY - 6, TW + 12, TH + 12, 2)
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(TX - 9, TY - 9, TW + 18, TH + 18, 1)
    end

    frame.Think = function(s)
        if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > (C.UseDistance + 80) ^ 2 then
            s:Remove()
        end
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

    -- afficheur LED
    local led = vgui.Create("DPanel", frame)
    led:SetPos(392, 24)
    led:SetSize(634, 58)
    led.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, Color(6, 6, 8))
        draw.RoundedBoxEx(6, 2, 2, w - 4, (h - 4) * 0.4, Color(255, 255, 255, 10), true, true, false, false)
        if not IsValid(ent) then return end

        local ph = ent:GetPhase()
        if ph == 0 then
            draw.SimpleText("FAITES VOS JEUX", "PRoul_LED", 20, h / 2, AMBER, 0, 1)
            draw.SimpleText("Placez une mise pour lancer le tour", "PRoul_LEDSmall", w - 20, h / 2, Color(160, 112, 24), TEXT_ALIGN_RIGHT, 1)
        elseif ph == 1 then
            local left = math.max(0, ent:GetEndTime() - CurTime())
            draw.SimpleText("FAITES VOS JEUX", "PRoul_LED", 20, h / 2 - 5, AMBER, 0, 1)
            draw.SimpleText(string.format("%02d", math.ceil(left)), "PRoul_LED", w - 20, h / 2 - 5, AMBER, TEXT_ALIGN_RIGHT, 1)
            local frac = math.Clamp(left / C.BetTime, 0, 1)
            surface.SetDrawColor(AMBER_DK)
            surface.DrawRect(20, h - 12, w - 40, 4)
            surface.SetDrawColor(AMBER)
            surface.DrawRect(20, h - 12, (w - 40) * frac, 4)
        elseif ph == 2 then
            draw.SimpleText("LA ROUE TOURNE", "PRoul_LED", 20, h / 2, AMBER, 0, 1)
        else
            local n = ent:GetResult()
            draw.RoundedBox(6, 14, 9, 58, h - 18, GOLD)
            draw.RoundedBox(5, 16, 11, 54, h - 22, ColorOf(n))
            draw.SimpleText(n, "PRoul_LED", 43, h / 2, color_white, 1, 1)
            draw.SimpleText(Descr(n), "PRoul_LED", 92, h / 2, AMBER, 0, 1)
        end
    end

    -- plaque mise min / max
    local plaque = vgui.Create("DPanel", frame)
    plaque:SetPos(1040, 24)
    plaque:SetSize(104, 58)
    plaque.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(5, 2, 2, w - 4, h - 4, GOLD)
        draw.RoundedBoxEx(5, 2, 2, w - 4, (h - 4) * 0.45, Color(255, 255, 255, 40), true, true, false, false)
        draw.SimpleText("MIN  " .. Money(C.MinBet), "PRoul_Sub", w / 2, h / 2 - 11, Color(30, 18, 4), 1, 1)
        draw.SimpleText("MAX  " .. Money(C.MaxBet), "PRoul_Sub", w / 2, h / 2 + 11, Color(30, 18, 4), 1, 1)
    end

    -- roue
    local wheel = vgui.Create("DPanel", frame)
    wheel:SetPos(30, 96)
    wheel:SetSize(330, 330)
    wheel.Paint = function(s, w, h)
        if not IsValid(ent) then return end
        PaintWheel(ent, s, w, h)
    end

    -- historique
    local history = vgui.Create("DPanel", frame)
    history:SetPos(30, 440)
    history:SetSize(330, 130)
    history.Paint = function(s, w, h)
        Panel(w, h)
        draw.SimpleText("DERNIERS TIRAGES", "PRoul_Label", 16, 18, GOLD, 0, 1)
        if not IsValid(ent) then return end
        local i = 0
        for _, v in ipairs(string.Explode(",", ent:GetHistory())) do
            local n = tonumber(v)
            if n then
                local col, row = i % 6, math.floor(i / 6)
                local x, y = 14 + col * 51, 38 + row * 44
                draw.RoundedBox(6, x, y, 46, 38, i == 0 and GOLD or GOLD_DIM)
                draw.RoundedBox(5, x + 2, y + 2, 42, 34, ColorOf(n))
                draw.SimpleText(n, "PRoul_Label", x + 23, y + 19, color_white, 1, 1)
                i = i + 1
            end
        end
        if i == 0 then
            draw.SimpleText("Aucun tirage pour le moment", "PRoul_Sub", w / 2, h / 2 + 10, CREAM, 1, 1)
        end
    end

    -- solde
    local balance = vgui.Create("DPanel", frame)
    balance:SetPos(30, 584)
    balance:SetSize(330, 88)
    balance.Paint = function(s, w, h)
        Panel(w, h)
        draw.SimpleText("VOTRE SOLDE", "PRoul_Label", 16, 20, GOLD, 0, 1)
        local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0
        draw.SimpleText(Money(money), "PRoul_Money", w - 16, 58, GOLD_HI, TEXT_ALIGN_RIGHT, 1)
    end

    -- montant de mise
    local tray = vgui.Create("DPanel", frame)
    tray:SetPos(TX, 398)
    tray:SetSize(TW, 108)
    tray.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(24, 14, 8, 230))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("CHOISISSEZ VOTRE JETON", "PRoul_Label", 18, 16, GOLD, 0, 1)
        draw.SimpleText("MISE PAR CLIC", "PRoul_Label", 612, 16, GOLD, 0, 1)
    end

    local entry = vgui.Create("DTextEntry", tray)
    entry:SetPos(612, 36)
    entry:SetSize(150, 48)
    entry:SetNumeric(true)
    entry:SetValue(tostring(C.MinBet))
    entry:SetFont("PRoul_LED")
    entry.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(6, 6, 8))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(AMBER, GOLD_HI, AMBER)
    end

    local function SendBet(btype, value)
        local ph = ent:GetPhase()
        if ph == 2 or ph == 3 then
            notification.AddLegacy("La roue tourne, attends le prochain tour.", NOTIFY_ERROR, 2)
            surface.PlaySound("buttons/button10.wav")
            return
        end
        local amount = math.floor(tonumber(entry:GetValue()) or 0)
        if amount < C.MinBet then
            notification.AddLegacy("Mise minimum : " .. Money(C.MinBet), NOTIFY_ERROR, 3)
            surface.PlaySound("buttons/button10.wav")
            return
        end
        net.Start("PulseRoulette_Bet")
        net.WriteEntity(ent)
        net.WriteString(btype)
        net.WriteUInt(value, 6)
        net.WriteUInt(amount, 32)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    -- annule le dernier jeton posé (clic droit)
    local function UndoBet()
        local ph = ent:GetPhase()
        if ph == 2 or ph == 3 then return end
        if #MyBets == 0 then return end
        net.Start("PulseRoulette_Undo")
        net.WriteEntity(ent)
        net.SendToServer()
        surface.PlaySound("garrysmod/ui_click.wav")
    end

    -- jetons sélectionnables
    for i, tier in ipairs(TIERS) do
        local b = vgui.Create("DButton", tray)
        b:SetPos(18 + (i - 1) * 84, 30)
        b:SetSize(76, 72)
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = function(s, w, h)
            local selected = tonumber(entry:GetValue()) == tier.v
            local lift = selected and 5 or (s:IsHovered() and 2 or 0)
            if selected then
                Circle(w / 2, h / 2 + 2, 33, GOLD_HI, 40)
                Circle(w / 2, h / 2 + 2, 30, Color(24, 14, 8), 40)
            end
            DrawChip(w / 2, h / 2 + 2 - lift, 27, tier, Short(tier.v), "PRoul_ChipBig")
        end
        b.DoClick = function()
            entry:SetValue(tostring(tier.v))
            surface.PlaySound("garrysmod/ui_click.wav")
        end
    end

    -- mes mises
    local mine = vgui.Create("DPanel", frame)
    mine:SetPos(TX, 520)
    mine:SetSize(TW, 152)
    mine.Paint = function(s, w, h)
        Panel(w, h)
        draw.SimpleText("MES MISES", "PRoul_Label", 18, 18, GOLD, 0, 1)
        draw.SimpleText("clic droit : annuler le dernier jeton", "PRoul_Sub", 112, 18, CREAM, 0, 1)

        surface.SetDrawColor(GOLD_DIM)
        surface.DrawLine(w - 260, 14, w - 260, h - 14)

        local total = 0
        for _, b in ipairs(MyBets) do total = total + b.amount end

        if #MyBets == 0 then
            draw.SimpleText("Aucune mise. Cliquez sur le tapis pour miser.", "PRoul_Sub", 18, 56, CREAM, 0, 1)
        else
            for i, b in ipairs(MyBets) do
                local y = 46 + (i - 1) * 20
                if i > 5 then
                    draw.SimpleText("+ " .. (#MyBets - 5) .. " autre(s) mise(s)", "PRoul_Sub", 18, y + 4, CREAM, 0, 1)
                    break
                end
                DrawChip(28, y + 6, 8, TierFor(b.amount))
                draw.SimpleText(C.Label(b.type, b.value), "PRoul_Label", 46, y + 6, CREAM, 0, 1)
                draw.SimpleText(Money(b.amount), "PRoul_Label", w - 280, y + 6, GOLD_HI, TEXT_ALIGN_RIGHT, 1)
            end
        end

        draw.SimpleText("MISE TOTALE", "PRoul_Label", w - 130, 40, GOLD, 1, 1)
        draw.SimpleText(Money(total), "PRoul_Money", w - 130, 78, GOLD_HI, 1, 1)
        draw.SimpleText(#MyBets .. " case(s) misée(s)", "PRoul_Sub", w - 130, 112, CREAM, 1, 1)
    end

    ------------------------------------------------------------
    -- Tapis de jeu
    ------------------------------------------------------------
    local function MakeBet(x, y, w, h, btype, value, painter)
        local b = vgui.Create("DButton", frame)
        b:SetPos(x, y)
        b:SetSize(w + 1, h + 1)
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = function(s, pw, ph)
            if not IsValid(ent) then return end
            local phase, res = ent:GetPhase(), ent:GetResult()
            local settled = phase == 3 and res >= 0

            surface.SetDrawColor(LINE)
            surface.DrawOutlinedRect(0, 0, pw, ph, 1)

            painter(pw, ph)

            local hot
            if btype == "straight" then
                hot = Covered(value)
            else
                hot = hov ~= nil and hov.t == btype and hov.v == value
            end
            if hot and phase <= 1 then
                surface.SetDrawColor(255, 255, 255, 42)
                surface.DrawRect(1, 1, pw - 2, ph - 2)
            end

            if settled then
                if C.IsWin(btype, value, res) then
                    local k = math.abs(math.sin(CurTime() * 4))
                    surface.SetDrawColor(255, 215, 90, 28 + 40 * k)
                    surface.DrawRect(1, 1, pw - 2, ph - 2)
                    surface.SetDrawColor(255, 226, 120, 150 + 105 * k)
                    surface.DrawOutlinedRect(1, 1, pw - 2, ph - 2, 3)
                else
                    surface.SetDrawColor(0, 0, 0, 150)
                    surface.DrawRect(0, 0, pw, ph)
                end
            elseif phase == 2 then
                surface.SetDrawColor(0, 0, 0, 70)
                surface.DrawRect(0, 0, pw, ph)
            end

            local amt = Stake(btype, value)
            if amt > 0 then
                DrawChip(pw / 2, ph / 2, 16, TierFor(amt), Short(amt))
            end
        end
        b.DoClick = function() SendBet(btype, value) end
        b.DoRightClick = function() UndoBet() end
        b.OnCursorEntered = function() hov = {t = btype, v = value} end
        b.OnCursorExited = function()
            if hov and hov.t == btype and hov.v == value then hov = nil end
        end
        return b
    end

    local function PaintNumber(n, pw, ph)
        local m = 6
        local iw, ih = pw - 1 - m * 2, ph - 1 - m * 2
        draw.RoundedBox(11, m, m, iw, ih, ColorOf(n))
        draw.RoundedBoxEx(11, m + 2, m + 2, iw - 4, ih * 0.42, GLOSS, true, true, false, false)
        draw.SimpleText(n, "PRoul_Num", pw / 2, ph / 2, color_white, 1, 1)
    end

    local function PaintText(txt)
        return function(pw, ph)
            draw.RoundedBox(8, 4, 4, pw - 9, ph - 9, Color(0, 0, 0, 40))
            draw.SimpleText(txt, "PRoul_Serif", pw / 2, ph / 2, CREAM, 1, 1)
        end
    end

    local function PaintDiamond(col)
        return function(pw, ph)
            local cx, cy = pw / 2, ph / 2
            local function D(d, c)
                draw.NoTexture()
                surface.SetDrawColor(c)
                surface.DrawPoly({
                    {x = cx,           y = cy - d},
                    {x = cx + d * 1.3, y = cy},
                    {x = cx,           y = cy + d},
                    {x = cx - d * 1.3, y = cy},
                })
            end
            D(24, GOLD)
            D(21, col)
            draw.NoTexture()
            surface.SetDrawColor(GLOSS)
            surface.DrawPoly({
                {x = cx,            y = cy - 21},
                {x = cx + 21 * 1.3, y = cy},
                {x = cx,            y = cy},
                {x = cx - 21 * 1.3, y = cy},
            })
        end
    end

    -- zéro
    MakeBet(TX, TY, ZW, CH * 3, "straight", 0, function(pw, ph)
        draw.RoundedBox(14, 6, 6, pw - 13, ph - 13, T_GREEN)
        draw.RoundedBoxEx(14, 8, 8, pw - 17, (ph - 13) * 0.3, GLOSS, true, true, false, false)
        draw.SimpleText("0", "PRoul_Center", pw / 2, ph / 2, color_white, 1, 1)
    end)

    -- 36 numéros
    for c = 0, 11 do
        for rr = 0, 2 do
            local n = c * 3 + (3 - rr)
            MakeBet(TX + ZW + c * CW, TY + rr * CH, CW, CH, "straight", n, function(pw, ph)
                PaintNumber(n, pw, ph)
            end)
        end
    end

    -- colonnes 2:1
    for rr = 0, 2 do
        MakeBet(TX + ZW + 12 * CW, TY + rr * CH, CW, CH, "column", 3 - rr, PaintText("2:1"))
    end

    -- douzaines
    local dy = TY + CH * 3
    local dlabels = {"1ère 12", "2ème 12", "3ème 12"}
    for d = 1, 3 do
        MakeBet(TX + ZW + (d - 1) * CW * 4, dy, CW * 4, DH, "dozen", d, PaintText(dlabels[d]))
    end

    -- chances simples
    local oy = dy + DH
    local outside = {
        {"low",   PaintText("1-18")},
        {"even",  PaintText("PAIR")},
        {"red",   PaintDiamond(T_RED)},
        {"black", PaintDiamond(T_BLACK)},
        {"odd",   PaintText("IMPAIR")},
        {"high",  PaintText("19-36")},
    }
    for i, o in ipairs(outside) do
        MakeBet(TX + ZW + (i - 1) * CW * 2, oy, CW * 2, OH, o[1], 0, o[2])
    end
end

net.Receive("PulseRoulette_Open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then OpenMenu(ent) end
end)

