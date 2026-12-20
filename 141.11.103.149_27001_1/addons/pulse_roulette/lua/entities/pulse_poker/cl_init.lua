-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_poker/cl_init.lua
include("shared.lua")

local C = PULSE_POKER

------------------------------------------------------------
-- POLICES
------------------------------------------------------------
surface.CreateFont("PPK_3D",       {font = "Roboto", size = 64, weight = 800})
surface.CreateFont("PPK_3DSmall",  {font = "Roboto", size = 32, weight = 600})
surface.CreateFont("PPK_Title",    {font = "Times New Roman", size = 30, weight = 700})
surface.CreateFont("PPK_Serif",    {font = "Times New Roman", size = 22, weight = 700})
surface.CreateFont("PPK_LED",      {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PPK_LEDSmall", {font = "Roboto", size = 17, weight = 600})
surface.CreateFont("PPK_Money",    {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PPK_Label",    {font = "Roboto", size = 16, weight = 700})
surface.CreateFont("PPK_Sub",      {font = "Roboto", size = 14, weight = 600})
surface.CreateFont("PPK_Rank",     {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PPK_RankBig",  {font = "Roboto", size = 28, weight = 800})
surface.CreateFont("PPK_Total",    {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PPK_Status",   {font = "Roboto", size = 20, weight = 800})
surface.CreateFont("PPK_Button",   {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PPK_Chip",     {font = "Roboto", size = 12, weight = 800})
surface.CreateFont("PPK_ChipBig",  {font = "Roboto", size = 17, weight = 800})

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
local FELT     = Color(12, 82, 48)
local WOOD_1   = Color(26, 14, 7)
local WOOD_2   = Color(92, 56, 25)
local WOOD_3   = Color(58, 33, 15)
local SHADOW   = Color(0, 0, 0, 120)
local SUIT_RED = Color(192, 28, 38)
local SUIT_BLK = Color(20, 20, 24)
local CARD_BG  = Color(246, 242, 230)
local CARD_BACK = Color(120, 20, 30)
local GREEN_TX = Color(110, 230, 130)
local RED_TX   = Color(250, 100, 90)
local BTN_OFF  = Color(50, 40, 24)
local BTN_OFF2 = Color(70, 60, 40)
local BTN_OFFT = Color(120, 108, 80)
local BTN_TXT  = Color(30, 18, 4)

local PK = {dealer = {}, seats = {}}
local CardTime = {}

net.Receive("PulsePoker_State", function()
    local ent = net.ReadEntity()
    local data = net.ReadTable()
    PK.ent = ent
    PK.dealer = data.dealer or {}
    PK.seats = data.seats or {}
    PK.qualified = data.qualified
    if #PK.dealer == 0 then CardTime = {} end
end)

local function Money(n) return "$" .. string.Comma(math.floor(n)) end

local function Short(n)
    if n >= 1000000 then return math.floor(n / 100000) / 10 .. "M" end
    if n >= 1000 then return math.floor(n / 100) / 10 .. "k" end
    return tostring(n)
end

local function MySeat()
    for _, s in ipairs(PK.seats) do
        if s.ply == LocalPlayer() then return s end
    end
end

-- net gagné / perdu sur la manche
local function NetOf(s)
    return (s.payout or 0) - (s.ante or 0) - (s.plus or 0) - (s.playbet or 0)
end

local function HandName(cards)
    if #cards ~= 3 then return end
    for _, c in ipairs(cards) do if c < 0 then return end end
    return C.HandNames[(C.Eval(cards))]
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
        draw.SimpleText("Poker 3 cartes", "PPK_3D", 0, 0, color_white, 1, 1)
        draw.SimpleText("[E] Pour jouer", "PPK_3DSmall", 0, 56, color_white, 1, 1)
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

local function Tri(x1, y1, x2, y2, x3, y3, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly({{x = x1, y = y1}, {x = x2, y = y2}, {x = x3, y = y3}})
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
        draw.SimpleText(label, font or "PPK_Chip", cx, cy, tier.txt, 1, 1)
    end
end

------------------------------------------------------------
-- Cartes
------------------------------------------------------------
local RANKS = {"A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R"}

local function DrawSuit(suit, cx, cy, s, col)
    if suit == 0 then -- pique
        Circle(cx - 0.25 * s, cy + 0.12 * s, 0.27 * s, col, 20)
        Circle(cx + 0.25 * s, cy + 0.12 * s, 0.27 * s, col, 20)
        Tri(cx, cy - 0.55 * s, cx + 0.5 * s, cy + 0.1 * s, cx - 0.5 * s, cy + 0.1 * s, col)
        Tri(cx, cy + 0.1 * s, cx + 0.2 * s, cy + 0.55 * s, cx - 0.2 * s, cy + 0.55 * s, col)
    elseif suit == 1 then -- coeur
        Circle(cx - 0.25 * s, cy - 0.15 * s, 0.28 * s, col, 20)
        Circle(cx + 0.25 * s, cy - 0.15 * s, 0.28 * s, col, 20)
        Tri(cx - 0.52 * s, cy - 0.02 * s, cx + 0.52 * s, cy - 0.02 * s, cx, cy + 0.55 * s, col)
    elseif suit == 2 then -- carreau
        draw.NoTexture()
        surface.SetDrawColor(col)
        surface.DrawPoly({
            {x = cx,            y = cy - 0.58 * s},
            {x = cx + 0.4 * s,  y = cy},
            {x = cx,            y = cy + 0.58 * s},
            {x = cx - 0.4 * s,  y = cy},
        })
    else -- trèfle
        Circle(cx, cy - 0.25 * s, 0.25 * s, col, 20)
        Circle(cx - 0.27 * s, cy + 0.1 * s, 0.25 * s, col, 20)
        Circle(cx + 0.27 * s, cy + 0.1 * s, 0.25 * s, col, 20)
        Circle(cx, cy, 0.2 * s, col, 16)
        Tri(cx, cy + 0.1 * s, cx + 0.2 * s, cy + 0.55 * s, cx - 0.2 * s, cy + 0.55 * s, col)
    end
end

local function DrawCard(x, y, w, h, c)
    if c < 0 then -- carte cachée
        draw.RoundedBox(6, x + 2, y + 3, w, h, SHADOW)
        draw.RoundedBox(6, x, y, w, h, GOLD_DIM)
        draw.RoundedBox(5, x + 2, y + 2, w - 4, h - 4, CARD_BACK)
        surface.SetDrawColor(GOLD)
        surface.DrawOutlinedRect(x + 6, y + 6, w - 12, h - 12, 1)
        Circle(x + w / 2, y + h / 2, w * 0.22, GOLD_DIM, 24)
        Circle(x + w / 2, y + h / 2, w * 0.16, CARD_BACK, 24)
        return
    end

    local rank, suit = C.Rank(c), C.Suit(c)
    local col = (suit == 1 or suit == 2) and SUIT_RED or SUIT_BLK

    draw.RoundedBox(6, x + 2, y + 3, w, h, SHADOW)
    draw.RoundedBox(6, x, y, w, h, CARD_BG)
    draw.SimpleText(RANKS[rank], "PPK_Rank", x + 6, y + 3, col, 0, 0)
    DrawSuit(suit, x + 6 + w * 0.12, y + 33, w * 0.24, col)
    DrawSuit(suit, x + w / 2 + w * 0.08, y + h * 0.62, w * 0.5, col)
end

-- dessine une main ; retourne la position x de fin
local function DrawHand(cards, key, cx, y, w, h, maxWidth)
    local n = #cards
    if n == 0 then return end
    local spacing = n > 1 and math.min(w * 0.5, (maxWidth - w) / (n - 1)) or 0
    local total = w + (n - 1) * spacing
    local x0 = cx - total / 2

    for i, c in ipairs(cards) do
        local k = key .. "_" .. i
        CardTime[k] = CardTime[k] or CurTime()
        local t = math.Clamp((CurTime() - CardTime[k]) / 0.25, 0, 1)
        local off = -(1 - t) ^ 2 * 50
        DrawCard(x0 + (i - 1) * spacing, y + off, w, h, c)
    end
    return x0 + total
end

------------------------------------------------------------
-- Menu
------------------------------------------------------------
local function OpenMenu(ent)
    if IsValid(PULSE_POKER_MENU) then PULSE_POKER_MENU:Remove() end

    local FW, FH = 1100, 730
    local BX, BY, BW, BH = 30, 96, 1040, 430
    local SLOT_W, SLOT_H, SLOT_Y = 168, 212, 214

    local frame = vgui.Create("DFrame")
    PULSE_POKER_MENU = frame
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
        draw.RoundedBox(8, 15, 15, w - 30, h - 30, FELT)
        Vignette(15, 15, w - 30, h - 30, 28, 130)

        draw.SimpleText("POKER 3 CARTES", "PPK_Title", 38, 42, GOLD_HI, 0, 1)
        draw.SimpleText("PULSE CASINO   ·   ANTE + PAIR PLUS", "PPK_Sub", 40, 70, CREAM, 0, 1)
    end

    frame.Think = function(s)
        if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > (C.UseDistance + 80) ^ 2 then
            s:Remove()
        end
    end

    frame.OnRemove = function()
        if IsValid(ent) then
            net.Start("PulsePoker_Close")
            net.WriteEntity(ent)
            net.SendToServer()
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
    led:SetPos(330, 24)
    led:SetSize(600, 58)
    led.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, Color(6, 6, 8))
        draw.RoundedBoxEx(6, 2, 2, w - 4, (h - 4) * 0.4, Color(255, 255, 255, 10), true, true, false, false)
        if not IsValid(ent) then return end

        local ph = ent:GetPhase()
        local left = math.max(0, ent:GetEndTime() - CurTime())

        local function Bar(total)
            local frac = math.Clamp(left / total, 0, 1)
            surface.SetDrawColor(AMBER_DK)
            surface.DrawRect(20, h - 12, w - 40, 4)
            surface.SetDrawColor(AMBER)
            surface.DrawRect(20, h - 12, (w - 40) * frac, 4)
        end

        if ph == 0 then
            draw.SimpleText("POSEZ VOTRE ANTE", "PPK_LED", 20, h / 2, AMBER, 0, 1)
            draw.SimpleText("Placez une mise pour lancer la manche", "PPK_LEDSmall", w - 20, h / 2, Color(160, 112, 24), TEXT_ALIGN_RIGHT, 1)
        elseif ph == 1 then
            draw.SimpleText("FAITES VOS JEUX", "PPK_LED", 20, h / 2 - 5, AMBER, 0, 1)
            draw.SimpleText(string.format("%02d", math.ceil(left)), "PPK_LED", w - 20, h / 2 - 5, AMBER, TEXT_ALIGN_RIGHT, 1)
            Bar(C.BetTime)
        elseif ph == 2 then
            local mine = MySeat()
            local txt = (mine and mine.state == "deciding") and "JOUER OU SE COUCHER ?" or "LES JOUEURS DÉCIDENT"
            draw.SimpleText(txt, "PPK_LED", 20, h / 2 - 5, AMBER, 0, 1)
            draw.SimpleText(string.format("%02d", math.ceil(left)), "PPK_LED", w - 20, h / 2 - 5, AMBER, TEXT_ALIGN_RIGHT, 1)
            Bar(C.DecideTime)
        elseif ph == 3 then
            draw.SimpleText("LE CROUPIER RÉVÈLE", "PPK_LED", 20, h / 2, AMBER, 0, 1)
        else
            draw.SimpleText("RÉSULTAT", "PPK_LED", 20, h / 2, AMBER, 0, 1)
            local mine = MySeat()
            if mine and mine.result then
                local n = NetOf(mine)
                local txt
                if n > 0 then txt = "GAGNÉ  +" .. Money(n)
                elseif n < 0 then txt = "PERDU  -" .. Money(-n)
                else txt = "ÉGALITÉ  (mise rendue)" end
                draw.SimpleText(txt, "PPK_LED", w - 20, h / 2, AMBER, TEXT_ALIGN_RIGHT, 1)
            end
        end
    end

    -- plaque mise min / max
    local plaque = vgui.Create("DPanel", frame)
    plaque:SetPos(946, 24)
    plaque:SetSize(96, 58)
    plaque.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, GOLD_DIM)
        draw.RoundedBox(5, 2, 2, w - 4, h - 4, GOLD)
        draw.RoundedBoxEx(5, 2, 2, w - 4, (h - 4) * 0.45, Color(255, 255, 255, 40), true, true, false, false)
        draw.SimpleText("MIN  " .. Money(C.MinBet), "PPK_Sub", w / 2, h / 2 - 11, BTN_TXT, 1, 1)
        draw.SimpleText("MAX  " .. Money(C.MaxBet), "PPK_Sub", w / 2, h / 2 + 11, BTN_TXT, 1, 1)
    end

    ------------------------------------------------------------
    -- Actions réseau
    ------------------------------------------------------------
    local entry

    local function CanBet()
        if not IsValid(ent) then return false end
        local ph = ent:GetPhase()
        return ph == 0 or ph == 1
    end

    local function SendBet(kind)
        if not CanBet() then
            notification.AddLegacy("Manche en cours, attends la prochaine.", NOTIFY_ERROR, 2)
            surface.PlaySound("buttons/button10.wav")
            return
        end
        local amount = math.floor(tonumber(entry:GetValue()) or 0)
        if amount < C.MinBet then
            notification.AddLegacy("Mise minimum : " .. Money(C.MinBet), NOTIFY_ERROR, 3)
            surface.PlaySound("buttons/button10.wav")
            return
        end
        if kind == "plus" then
            local mine = MySeat()
            if not mine or mine.ante <= 0 then
                notification.AddLegacy("Pose d'abord ton ante.", NOTIFY_ERROR, 3)
                surface.PlaySound("buttons/button10.wav")
                return
            end
        end
        net.Start("PulsePoker_Bet")
        net.WriteEntity(ent)
        net.WriteString(kind)
        net.WriteUInt(amount, 32)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    local function UndoBet()
        if not CanBet() then return end
        local mine = MySeat()
        if not mine or mine.ante <= 0 then return end
        net.Start("PulsePoker_Undo")
        net.WriteEntity(ent)
        net.SendToServer()
        surface.PlaySound("garrysmod/ui_click.wav")
    end

    local function Act(act)
        net.Start("PulsePoker_Act")
        net.WriteEntity(ent)
        net.WriteString(act)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    local function CanPlay()
        if not IsValid(ent) or ent:GetPhase() ~= 2 then return false end
        local mine = MySeat()
        return mine ~= nil and mine.state == "deciding"
    end

    ------------------------------------------------------------
    -- Plateau (croupier + places des joueurs)
    ------------------------------------------------------------
    local board = vgui.Create("DPanel", frame)
    board:SetPos(BX, BY)
    board:SetSize(BW, BH)
    board.OnMousePressed = function(s, code)
        if code == MOUSE_RIGHT then UndoBet() end
    end

    local function StatusOf(seat, ph)
        if seat.result then
            local n = NetOf(seat)
            if seat.result == "fold" then return "COUCHÉ", RED_TX end
            if n > 0 then return "GAGNÉ  +" .. Short(n), GREEN_TX end
            if n < 0 then return "PERDU  -" .. Short(-n), RED_TX end
            return "ÉGALITÉ", CREAM
        end
        if seat.state == "played" then return "JOUE", GOLD_HI end
        if seat.state == "folded" then return "COUCHÉ", RED_TX end
        if seat.state == "deciding" and ph == 2 then return "DÉCIDE...", AMBER end
        return "", CREAM
    end

    board.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(0, 0, 0, 55))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        if not IsValid(ent) then return end
        local ph = ent:GetPhase()

        -- croupier
        draw.SimpleText("CROUPIER", "PPK_Label", w / 2, 16, GOLD, 1, 1)
        local dealer = PK.dealer
        if #dealer > 0 then
            DrawHand(dealer, "d", w / 2, 32, 70, 100, 320)
            local hn = HandName(dealer)
            if hn then
                local txt = hn
                if PK.qualified == false then txt = hn .. "  ·  NON QUALIFIÉ" end
                draw.SimpleText(txt, "PPK_Status", w / 2, 148, PK.qualified == false and RED_TX or GOLD_HI, 1, 1)
            end
        else
            for i = 0, 2 do
                draw.RoundedBox(6, w / 2 - 35 + (i - 1) * 35, 32, 70, 100, Color(0, 0, 0, 50))
            end
        end
        draw.SimpleText("Le croupier se qualifie avec Dame-haute ou mieux", "PPK_Sub", w / 2, 176, CREAM, 1, 1)
        draw.SimpleText("PAIR PLUS :  Paire 1:1  ·  Couleur 4:1  ·  Suite 6:1  ·  Brelan 30:1  ·  Quinte flush 40:1", "PPK_Sub", w / 2, 194, GOLD_DIM, 1, 1)

        -- places
        local x0 = (w - SLOT_W * C.MaxPlayers) / 2
        local me = LocalPlayer()
        for i = 1, C.MaxPlayers do
            local sx = x0 + (i - 1) * SLOT_W
            local seat = PK.seats[i]
            local cx = sx + SLOT_W / 2

            if not seat then
                draw.RoundedBox(10, sx + 8, SLOT_Y + 8, SLOT_W - 16, SLOT_H - 8, Color(0, 0, 0, 28))
                draw.SimpleText("LIBRE", "PPK_Sub", cx, SLOT_Y + SLOT_H / 2, Color(236, 228, 196, 70), 1, 1)
            else
                local mine = seat.ply == me
                local active = ph == 2 and seat.state == "deciding"

                draw.RoundedBox(10, sx + 8, SLOT_Y + 8, SLOT_W - 16, SLOT_H - 8, Color(0, 0, 0, 70))
                if mine then
                    surface.SetDrawColor(GOLD)
                    surface.DrawOutlinedRect(sx + 8, SLOT_Y + 8, SLOT_W - 16, SLOT_H - 8, 2)
                elseif active then
                    surface.SetDrawColor(255, 176, 32, 90 + 80 * math.abs(math.sin(CurTime() * 3)))
                    surface.DrawOutlinedRect(sx + 8, SLOT_Y + 8, SLOT_W - 16, SLOT_H - 8, 1)
                end

                local name = seat.name or "?"
                if #name > 16 then name = string.sub(name, 1, 15) .. "…" end
                draw.SimpleText(name, "PPK_Label", cx, SLOT_Y + 22, mine and GOLD_HI or CREAM, 1, 1)

                local key = "p" .. i .. "_" .. (IsValid(seat.ply) and seat.ply:EntIndex() or 0)
                if #seat.cards > 0 then
                    DrawHand(seat.cards, key, cx, SLOT_Y + 38, 50, 72, SLOT_W - 28)
                    local hn = HandName(seat.cards)
                    if hn then draw.SimpleText(hn, "PPK_Sub", cx, SLOT_Y + 124, GOLD_HI, 1, 1) end
                end

                local txt, col = StatusOf(seat, ph)
                if txt ~= "" then
                    draw.SimpleText(txt, "PPK_Status", cx, SLOT_Y + 146, col, 1, 1)
                end

                -- mises
                if seat.ante > 0 then
                    DrawChip(sx + 30, SLOT_Y + 170, 11, TierFor(seat.ante))
                    draw.SimpleText("ANTE " .. Short(seat.ante), "PPK_Sub", sx + 48, SLOT_Y + 170, GOLD_HI, 0, 1)
                    if (seat.playbet or 0) > 0 then
                        draw.SimpleText("+ PLAY", "PPK_Sub", sx + SLOT_W - 14, SLOT_Y + 170, CREAM, TEXT_ALIGN_RIGHT, 1)
                    end
                end
                if seat.plus > 0 then
                    DrawChip(sx + 30, SLOT_Y + 192, 11, TierFor(seat.plus))
                    draw.SimpleText("PLUS " .. Short(seat.plus), "PPK_Sub", sx + 48, SLOT_Y + 192, GOLD_HI, 0, 1)
                end
            end
        end
    end

    ------------------------------------------------------------
    -- Plateau de contrôle
    ------------------------------------------------------------
    local tray = vgui.Create("DPanel", frame)
    tray:SetPos(BX, 536)
    tray:SetSize(BW, 160)
    tray.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(24, 14, 8, 230))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("CHOISISSEZ VOTRE JETON", "PPK_Label", 18, 16, GOLD, 0, 1)
        draw.SimpleText("MONTANT", "PPK_Label", 620, 16, GOLD, 0, 1)
        draw.SimpleText("clic droit : annuler la dernière mise", "PPK_Sub", 620, 98, CREAM, 0, 1)

        local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0
        draw.SimpleText("SOLDE", "PPK_Label", w - 250, 126, GOLD, 0, 1)
        draw.SimpleText(Money(money), "PPK_Money", w - 18, 126, GOLD_HI, TEXT_ALIGN_RIGHT, 1)
    end

    entry = vgui.Create("DTextEntry", tray)
    entry:SetPos(620, 36)
    entry:SetSize(120, 48)
    entry:SetNumeric(true)
    entry:SetValue(tostring(C.MinBet))
    entry:SetFont("PPK_LED")
    entry.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(6, 6, 8))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(AMBER, GOLD_HI, AMBER)
    end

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
            DrawChip(w / 2, h / 2 + 2 - lift, 27, tier, Short(tier.v), "PPK_ChipBig")
        end
        b.DoClick = function()
            entry:SetValue(tostring(tier.v))
            surface.PlaySound("garrysmod/ui_click.wav")
        end
    end

    local function MakeButton(x, y, w, h, textFn, enabled, onClick, onRight)
        local b = vgui.Create("DButton", tray)
        b:SetPos(x, y)
        b:SetSize(w, h)
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = function(s, pw, ph)
            local on = enabled()
            local hot = on and s:IsHovered()
            local down = on and s:IsDown()
            draw.RoundedBox(8, 0, 0, pw, ph, on and GOLD_DIM or BTN_OFF)
            draw.RoundedBox(7, 2, 2, pw - 4, ph - 4, on and (hot and GOLD_HI or GOLD) or BTN_OFF2)
            if on then
                draw.RoundedBoxEx(7, 2, 2, pw - 4, (ph - 4) * 0.45, Color(255, 255, 255, 40), true, true, false, false)
            end
            local t = isfunction(textFn) and textFn() or textFn
            draw.SimpleText(t, "PPK_Button", pw / 2, ph / 2 + (down and 1 or 0), on and BTN_TXT or BTN_OFFT, 1, 1)
        end
        b.DoClick = function() if enabled() then onClick() end end
        if onRight then b.DoRightClick = function() onRight() end end
        return b
    end

    -- ante / pair plus / annuler
    MakeButton(752, 36, 130, 48, "ANTE", CanBet, function() SendBet("ante") end, UndoBet)
    MakeButton(892, 36, 130, 48, "PAIR PLUS", function()
        local mine = MySeat()
        return CanBet() and mine ~= nil and mine.ante > 0
    end, function() SendBet("plus") end, UndoBet)
    MakeButton(752, 94, 270, 30, "ANNULER LA DERNIÈRE MISE", function()
        local mine = MySeat()
        return CanBet() and mine ~= nil and mine.ante > 0
    end, UndoBet, UndoBet)

    -- décision : jouer (mise = ante) ou se coucher
    MakeButton(18, 108, 250, 40, function()
        local mine = MySeat()
        return "JOUER  " .. Money(mine and mine.ante or 0)
    end, CanPlay, function() Act("play") end)
    MakeButton(282, 108, 250, 40, "SE COUCHER", CanPlay, function() Act("fold") end)
end

net.Receive("PulsePoker_Open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then OpenMenu(ent) end
end)

