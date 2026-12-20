-- oink.industries
-- lua source: addons/pulse_roulette/lua/entities/pulse_blackjack/cl_init.lua
include("shared.lua")

local C = PULSE_BLACKJACK

------------------------------------------------------------
-- POLICES
------------------------------------------------------------
surface.CreateFont("PBJ_3D",       {font = "Roboto", size = 64, weight = 800})
surface.CreateFont("PBJ_3DSmall",  {font = "Roboto", size = 32, weight = 600})
surface.CreateFont("PBJ_Title",    {font = "Times New Roman", size = 30, weight = 700})
surface.CreateFont("PBJ_Serif",    {font = "Times New Roman", size = 22, weight = 700})
surface.CreateFont("PBJ_LED",      {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PBJ_LEDSmall", {font = "Roboto", size = 17, weight = 600})
surface.CreateFont("PBJ_Money",    {font = "Roboto", size = 30, weight = 800})
surface.CreateFont("PBJ_Label",    {font = "Roboto", size = 16, weight = 700})
surface.CreateFont("PBJ_Sub",      {font = "Roboto", size = 14, weight = 600})
surface.CreateFont("PBJ_Rank",     {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PBJ_RankBig",  {font = "Roboto", size = 28, weight = 800})
surface.CreateFont("PBJ_Total",    {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PBJ_Status",   {font = "Roboto", size = 20, weight = 800})
surface.CreateFont("PBJ_Button",   {font = "Roboto", size = 22, weight = 800})
surface.CreateFont("PBJ_Chip",     {font = "Roboto", size = 12, weight = 800})
surface.CreateFont("PBJ_ChipBig",  {font = "Roboto", size = 17, weight = 800})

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

local BJ = {dealer = {}, seats = {}}
local CardTime = {}

net.Receive("PulseBlackjack_State", function()
    local ent = net.ReadEntity()
    local data = net.ReadTable()
    BJ.ent = ent
    BJ.dealer = data.dealer or {}
    BJ.seats = data.seats or {}
    if #BJ.dealer == 0 then CardTime = {} end
end)

local function Money(n) return "$" .. string.Comma(math.floor(n)) end

local function Short(n)
    if n >= 1000000 then return math.floor(n / 100000) / 10 .. "M" end
    if n >= 1000 then return math.floor(n / 100) / 10 .. "k" end
    return tostring(n)
end

local function MySeat()
    for _, s in ipairs(BJ.seats) do
        if s.ply == LocalPlayer() then return s end
    end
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
        draw.SimpleText("Blackjack", "PBJ_3D", 0, 0, color_white, 1, 1)
        draw.SimpleText("[E] Pour jouer", "PBJ_3DSmall", 0, 56, color_white, 1, 1)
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
        draw.SimpleText(label, font or "PBJ_Chip", cx, cy, tier.txt, 1, 1)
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
    draw.SimpleText(RANKS[rank], "PBJ_Rank", x + 6, y + 3, col, 0, 0)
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

local function TotalPill(cx, cy, cards)
    local total = C.HandValue(cards)
    if total == 0 then return end
    local col = total > 21 and Color(170, 36, 32) or Color(10, 10, 12, 230)
    draw.RoundedBox(12, cx - 22, cy - 13, 44, 26, GOLD_DIM)
    draw.RoundedBox(11, cx - 20, cy - 11, 40, 22, col)
    draw.SimpleText(total, "PBJ_Total", cx, cy, color_white, 1, 1)
end

------------------------------------------------------------
-- Menu
------------------------------------------------------------
local function OpenMenu(ent)
    if IsValid(PULSE_BLACKJACK_MENU) then PULSE_BLACKJACK_MENU:Remove() end

    local FW, FH = 1100, 730
    local BX, BY, BW, BH = 30, 96, 1040, 430
    local SLOT_W, SLOT_H, SLOT_Y = 168, 212, 214

    local frame = vgui.Create("DFrame")
    PULSE_BLACKJACK_MENU = frame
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

        draw.SimpleText("BLACKJACK", "PBJ_Title", 38, 42, GOLD_HI, 0, 1)
        draw.SimpleText("PULSE CASINO   ·   PAIE 3 POUR 2", "PBJ_Sub", 40, 70, CREAM, 0, 1)
    end

    frame.Think = function(s)
        if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > (C.UseDistance + 80) ^ 2 then
            s:Remove()
        end
    end

    frame.OnRemove = function()
        if IsValid(ent) then
            net.Start("PulseBlackjack_Close")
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
            draw.SimpleText("FAITES VOS JEUX", "PBJ_LED", 20, h / 2, AMBER, 0, 1)
            draw.SimpleText("Placez une mise pour lancer la manche", "PBJ_LEDSmall", w - 20, h / 2, Color(160, 112, 24), TEXT_ALIGN_RIGHT, 1)
        elseif ph == 1 then
            draw.SimpleText("FAITES VOS JEUX", "PBJ_LED", 20, h / 2 - 5, AMBER, 0, 1)
            draw.SimpleText(string.format("%02d", math.ceil(left)), "PBJ_LED", w - 20, h / 2 - 5, AMBER, TEXT_ALIGN_RIGHT, 1)
            Bar(C.BetTime)
        elseif ph == 2 then
            local mine = MySeat()
            local txt = (mine and mine.state == "playing") and "A VOUS DE JOUER" or "LES JOUEURS JOUENT"
            draw.SimpleText(txt, "PBJ_LED", 20, h / 2 - 5, AMBER, 0, 1)
            draw.SimpleText(string.format("%02d", math.ceil(left)), "PBJ_LED", w - 20, h / 2 - 5, AMBER, TEXT_ALIGN_RIGHT, 1)
            Bar(C.TurnTime)
        elseif ph == 3 then
            draw.SimpleText("LE CROUPIER JOUE", "PBJ_LED", 20, h / 2, AMBER, 0, 1)
        else
            draw.SimpleText("RÉSULTAT", "PBJ_LED", 20, h / 2, AMBER, 0, 1)
            local mine = MySeat()
            if mine and mine.result then
                local net_ = (mine.payout or 0) - mine.bet
                local txt
                if mine.result == "lose" then txt = "PERDU  -" .. Money(mine.bet)
                elseif mine.result == "push" then txt = "ÉGALITÉ  (mise rendue)"
                elseif mine.result == "blackjack" then txt = "BLACKJACK  +" .. Money(net_)
                else txt = "GAGNÉ  +" .. Money(net_) end
                draw.SimpleText(txt, "PBJ_LED", w - 20, h / 2, AMBER, TEXT_ALIGN_RIGHT, 1)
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
        draw.SimpleText("MIN  " .. Money(C.MinBet), "PBJ_Sub", w / 2, h / 2 - 11, BTN_TXT, 1, 1)
        draw.SimpleText("MAX  " .. Money(C.MaxBet), "PBJ_Sub", w / 2, h / 2 + 11, BTN_TXT, 1, 1)
    end

    ------------------------------------------------------------
    -- Actions réseau
    ------------------------------------------------------------
    local entry -- défini plus bas

    local function CanBet()
        if not IsValid(ent) then return false end
        local ph = ent:GetPhase()
        return ph == 0 or ph == 1
    end

    local function SendBet()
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
        net.Start("PulseBlackjack_Bet")
        net.WriteEntity(ent)
        net.WriteUInt(amount, 32)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    -- annule le dernier jeton posé (clic droit)
    local function UndoBet()
        if not CanBet() then return end
        local mine = MySeat()
        if not mine or mine.bet <= 0 then return end
        net.Start("PulseBlackjack_Undo")
        net.WriteEntity(ent)
        net.SendToServer()
        surface.PlaySound("garrysmod/ui_click.wav")
    end

    local function Act(act)
        net.Start("PulseBlackjack_Act")
        net.WriteEntity(ent)
        net.WriteString(act)
        net.SendToServer()
        surface.PlaySound("buttons/button15.wav")
    end

    local function CanPlay()
        if not IsValid(ent) or ent:GetPhase() ~= 2 then return false end
        local mine = MySeat()
        return mine ~= nil and mine.state == "playing"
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
            local net_ = (seat.payout or 0) - seat.bet
            if seat.result == "win" then return "GAGNÉ  +" .. Short(net_), GREEN_TX end
            if seat.result == "blackjack" then return "BLACKJACK  +" .. Short(net_), GOLD_HI end
            if seat.result == "push" then return "ÉGALITÉ", CREAM end
            return "PERDU  -" .. Short(seat.bet), RED_TX
        end
        if seat.state == "blackjack" then return "BLACKJACK", GOLD_HI end
        if seat.state == "bust" then return "DÉPASSÉ", RED_TX end
        if seat.state == "stand" then return seat.doubled and "DOUBLÉ" or "RESTE", CREAM end
        if seat.state == "playing" and ph == 2 then return "A JOUER", AMBER end
        return "", CREAM
    end

    board.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, Color(0, 0, 0, 55))
        surface.SetDrawColor(GOLD_DIM)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        if not IsValid(ent) then return end
        local ph = ent:GetPhase()

        -- croupier
        draw.SimpleText("CROUPIER", "PBJ_Label", w / 2, 16, GOLD, 1, 1)
        local dealer = BJ.dealer
        if #dealer > 0 then
            local xEnd = DrawHand(dealer, "d", w / 2, 32, 70, 100, 320)
            TotalPill(xEnd + 38, 82, dealer)
        else
            draw.RoundedBox(6, w / 2 - 35, 32, 70, 100, Color(0, 0, 0, 50))
        end
        draw.SimpleText("LE BLACKJACK PAIE 3 POUR 2", "PBJ_Serif", w / 2, 160, GOLD_DIM, 1, 1)
        draw.SimpleText("Le croupier reste sur tous les 17", "PBJ_Sub", w / 2, 184, CREAM, 1, 1)

        -- places
        local x0 = (w - SLOT_W * C.MaxPlayers) / 2
        local me = LocalPlayer()
        for i = 1, C.MaxPlayers do
            local sx = x0 + (i - 1) * SLOT_W
            local seat = BJ.seats[i]
            local cx = sx + SLOT_W / 2

            if not seat then
                draw.RoundedBox(10, sx + 8, SLOT_Y, SLOT_W - 16, SLOT_H, Color(0, 0, 0, 28))
                draw.SimpleText("LIBRE", "PBJ_Sub", cx, SLOT_Y + SLOT_H / 2, Color(236, 228, 196, 70), 1, 1)
            else
                local mine = seat.ply == me
                local active = ph == 2 and seat.state == "playing"

                draw.RoundedBox(10, sx + 8, SLOT_Y, SLOT_W - 16, SLOT_H, Color(0, 0, 0, 70))
                if mine then
                    surface.SetDrawColor(GOLD)
                    surface.DrawOutlinedRect(sx + 8, SLOT_Y, SLOT_W - 16, SLOT_H, 2)
                elseif active then
                    surface.SetDrawColor(255, 176, 32, 90 + 80 * math.abs(math.sin(CurTime() * 3)))
                    surface.DrawOutlinedRect(sx + 8, SLOT_Y, SLOT_W - 16, SLOT_H, 1)
                end

                local name = seat.name or "?"
                if #name > 16 then name = string.sub(name, 1, 15) .. "…" end
                draw.SimpleText(name, "PBJ_Label", cx, SLOT_Y + 16, mine and GOLD_HI or CREAM, 1, 1)

                local key = "p" .. i .. "_" .. (IsValid(seat.ply) and seat.ply:EntIndex() or 0)
                if #seat.cards > 0 then
                    DrawHand(seat.cards, key, cx, SLOT_Y + 34, 56, 80, SLOT_W - 28)
                    TotalPill(cx, SLOT_Y + 134, seat.cards)
                end

                local txt, col = StatusOf(seat, ph)
                if txt ~= "" then
                    draw.SimpleText(txt, "PBJ_Status", cx, SLOT_Y + 158, col, 1, 1)
                end

                -- mise
                if seat.bet > 0 then
                    DrawChip(sx + 34, SLOT_Y + 190, 14, TierFor(seat.bet))
                    draw.SimpleText(Money(seat.bet), "PBJ_Label", sx + 56, SLOT_Y + 190, GOLD_HI, 0, 1)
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
        draw.SimpleText("CHOISISSEZ VOTRE JETON", "PBJ_Label", 18, 16, GOLD, 0, 1)
        draw.SimpleText("MISE PAR CLIC", "PBJ_Label", 620, 16, GOLD, 0, 1)
        draw.SimpleText("clic droit : annuler le dernier jeton", "PBJ_Sub", 620, 98, CREAM, 0, 1)

        local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0
        draw.SimpleText("SOLDE", "PBJ_Label", w - 250, 126, GOLD, 0, 1)
        draw.SimpleText(Money(money), "PBJ_Money", w - 18, 126, GOLD_HI, TEXT_ALIGN_RIGHT, 1)
    end

    entry = vgui.Create("DTextEntry", tray)
    entry:SetPos(620, 36)
    entry:SetSize(120, 48)
    entry:SetNumeric(true)
    entry:SetValue(tostring(C.MinBet))
    entry:SetFont("PBJ_LED")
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
            DrawChip(w / 2, h / 2 + 2 - lift, 27, tier, Short(tier.v), "PBJ_ChipBig")
        end
        b.DoClick = function()
            entry:SetValue(tostring(tier.v))
            surface.PlaySound("garrysmod/ui_click.wav")
        end
    end

    local function MakeButton(x, y, w, h, text, enabled, onClick, onRight)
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
            draw.SimpleText(text, "PBJ_Button", pw / 2, ph / 2 + (down and 1 or 0), on and BTN_TXT or BTN_OFFT, 1, 1)
        end
        b.DoClick = function() if enabled() then onClick() end end
        if onRight then b.DoRightClick = function() onRight() end end
        return b
    end

    -- miser / annuler
    MakeButton(752, 36, 130, 48, "MISER", CanBet, SendBet, UndoBet)
    MakeButton(892, 36, 130, 48, "ANNULER", function()
        local mine = MySeat()
        return CanBet() and mine ~= nil and mine.bet > 0
    end, UndoBet, UndoBet)

    -- actions de jeu
    MakeButton(18, 108, 170, 40, "TIRER", CanPlay, function() Act("hit") end)
    MakeButton(200, 108, 170, 40, "RESTER", CanPlay, function() Act("stand") end)
    MakeButton(382, 108, 170, 40, "DOUBLER", function()
        if not CanPlay() then return false end
        local mine = MySeat()
        return mine ~= nil and #mine.cards == 2
    end, function() Act("double") end)
end

net.Receive("PulseBlackjack_Open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then OpenMenu(ent) end
end)

