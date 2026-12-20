-- oink.industries
-- lua source: addons/pulse_lockpick/lua/autorun/lockpick_simple.lua
--[[
    LOCKPICK SIMPLE v4
    Durée (serveur)          : lockpick_duration 7
    Tolérance (serveur)      : lockpick_tolerance 7   (plus grand = plus facile)
    Volume (client)          : lockpick_vol 0.7
    S'équiper (admin/solo)   : lockpick_give   ou   !crochet dans le chat
    Verrouiller une porte    : lockpick_lockdoor (admin, regarde la porte)
]]

AddCSLuaFile()

LockpickSimple = LockpickSimple or {}

CreateConVar("lockpick_duration", "7", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY),
    "Temps en secondes pour crocheter une porte", 3, 120)

CreateConVar("lockpick_tolerance", "7", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "Tolérance du crochet en degrés (plus grand = plus facile)", 2, 30)

LockpickSimple.Sounds = {
    insert  = "lockpick/insert.wav",
    click   = { "lockpick/click1.wav", "lockpick/click2.wav", "lockpick/click3.wav", "lockpick/click4.wav" },
    scratch = { "lockpick/scratch1.wav", "lockpick/scratch2.wav", "lockpick/scratch3.wav" },
    tension = { "lockpick/tension1.wav", "lockpick/tension2.wav" },
    rattle  = { "lockpick/rattle1.wav", "lockpick/rattle2.wav", "lockpick/rattle3.wav" },
    unlock  = "lockpick/unlock.wav",
    open    = "doors/door_latch1.wav",
}

local DOOR_CLASSES = {
    prop_door_rotating = true,
    func_door = true,
    func_door_rotating = true,
}

function LockpickSimple.IsDoor(ent)
    return IsValid(ent) and DOOR_CLASSES[ent:GetClass()] == true
end

----------------------------------------------------------------------
-- SERVEUR
----------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("LockpickSimple_Start")
    util.AddNetworkString("LockpickSimple_Success")

    -- Les sons personnalisés sont envoyés aux joueurs
    for _, name in ipairs({ "insert", "unlock" }) do
        resource.AddFile("sound/" .. LockpickSimple.Sounds[name])
    end
    for _, name in ipairs({ "click", "scratch", "tension", "rattle" }) do
        for _, f in ipairs(LockpickSimple.Sounds[name]) do
            resource.AddFile("sound/" .. f)
        end
    end

    function LockpickSimple.Begin(ply, door)
        ply.LP_Door = door
        ply.LP_Start = CurTime()
        net.Start("LockpickSimple_Start")
        net.WriteEntity(door)
        net.Send(ply)
    end

    net.Receive("LockpickSimple_Success", function(_, ply)
        local door = net.ReadEntity()

        if not LockpickSimple.IsDoor(door) or door ~= ply.LP_Door then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "weapon_lockpick_simple" then return end
        if ply:GetPos():Distance(door:GetPos()) > 300 then return end

        local minTime = GetConVar("lockpick_duration"):GetFloat() * 0.8
        if CurTime() - (ply.LP_Start or 0) < minTime then return end

        ply.LP_Door = nil

        door:Fire("Unlock")
        timer.Simple(0.1, function()
            if IsValid(door) then door:Fire("Open") end
        end)
        door:EmitSound(LockpickSimple.Sounds.open, 55, 100, 0.5)
    end)

    -- S'équiper du crochet
    local function GiveLockpick(ply)
        if not IsValid(ply) then return end
        if not (ply:IsAdmin() or game.SinglePlayer()) then
            ply:ChatPrint("Réservé aux admins.")
            return
        end
        ply:Give("weapon_lockpick_simple")
        ply:SelectWeapon("weapon_lockpick_simple")
        ply:ChatPrint("Crochet donné. Vise une porte VERROUILLÉE et fais clic gauche.")
    end

    concommand.Add("lockpick_give", GiveLockpick)

    hook.Add("PlayerSay", "LockpickSimple_Chat", function(ply, text)
        local t = string.lower(string.Trim(text))
        if t == "!crochet" or t == "!lockpick" then
            GiveLockpick(ply)
            return ""
        end
    end)

    -- Verrouiller la porte visée (pour tester)
    concommand.Add("lockpick_lockdoor", function(ply)
        if not IsValid(ply) or not (ply:IsAdmin() or game.SinglePlayer()) then return end
        local ent = ply:GetEyeTrace().Entity
        if LockpickSimple.IsDoor(ent) then
            ent:Fire("Close")
            ent:Fire("Lock")
            ply:ChatPrint("Porte verrouillée.")
        else
            ply:ChatPrint("Vise une porte.")
        end
    end)

    return
end

----------------------------------------------------------------------
-- CLIENT
----------------------------------------------------------------------
CreateClientConVar("lockpick_vol", "0.7", true, false,
    "Volume des sons du crochetage (0 à 1)", 0, 1)

local SND = LockpickSimple.Sounds

local function Snd(name, vol, pitch)
    local ply = LocalPlayer()
    if not IsValid(ply) or not name then return end
    if istable(name) then name = name[math.random(#name)] end
    local v = math.Clamp((vol or 1) * GetConVar("lockpick_vol"):GetFloat(), 0, 1)
    if v <= 0 then return end
    ply:EmitSound(name, 60, pitch or 100, v, CHAN_AUTO)
end

-- Petit générateur pseudo-aléatoire (ne touche pas au math.random du jeu)
local seed = 90210
local function rnd()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
end

---------------------------------------------------------------- Couleurs
local COL_STEEL   = Color(176, 182, 192)
local COL_STEEL_D = Color(62, 66, 74)
local COL_STEEL_L = Color(240, 244, 250)
local COL_RUBBER  = Color(24, 24, 28)
local COL_RIDGE   = Color(66, 66, 72)
local COL_WHITE   = Color(255, 255, 255)

---------------------------------------------------------------- Primitives de dessin
local SEG = 56
local unit = {}
for i = 1, SEG do
    local a = ((i - 1) / SEG) * math.pi * 2
    unit[i] = { c = math.cos(a), s = math.sin(a) }
end
local buf = {}
for i = 1, SEG do buf[i] = { x = 0, y = 0 } end

-- Disque plein (la couleur doit déjà être choisie, et draw.NoTexture() appelé)
local function Disc(x, y, r)
    for i = 1, SEG do
        local u, v = unit[i], buf[i]
        v.x = x + u.c * r
        v.y = y + u.s * r
    end
    surface.DrawPoly(buf)
end

local quad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

-- Arc épais (angles en degrés, 0 = droite, 90 = bas, 270 = haut, a1 > a0)
local function Arc(cx, cy, r0, r1, a0, a1, seg)
    local step = (a1 - a0) / seg
    for i = 0, seg - 1 do
        local s0 = math.rad(a0 + i * step)
        local s1 = math.rad(a0 + (i + 1) * step)
        local c0, n0, c1, n1 = math.cos(s0), math.sin(s0), math.cos(s1), math.sin(s1)
        quad[1].x, quad[1].y = cx + c0 * r1, cy + n0 * r1
        quad[2].x, quad[2].y = cx + c1 * r1, cy + n1 * r1
        quad[3].x, quad[3].y = cx + c1 * r0, cy + n1 * r0
        quad[4].x, quad[4].y = cx + c0 * r0, cy + n0 * r0
        surface.DrawPoly(quad)
    end
end

-- Dôme métallique : dégradé radial dont le reflet est décalé vers la lumière (haut-gauche)
local function Dome(cx, cy, r, c0, c1, steps, lx, ly)
    draw.NoTexture()
    for i = 0, steps do
        local t = i / steps
        local k = t * t * (3 - 2 * t)
        surface.SetDrawColor(
            c0.r + (c1.r - c0.r) * k,
            c0.g + (c1.g - c0.g) * k,
            c0.b + (c1.b - c0.b) * k, 255)
        Disc(cx + lx * r * t * 0.5, cy + ly * r * t * 0.5, r * (1 - t * 0.92))
    end
end

-- Rectangle tourné autour d'un centre (cx, cy), position locale (lx, ly), rotation t en degrés (sens horaire)
local function RR(cx, cy, lx, ly, w, h, t, col)
    local rt = math.rad(t)
    local c, s = math.cos(rt), math.sin(rt)
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawTexturedRectRotated(cx + lx * c - ly * s, cy + lx * s + ly * c, w, h, -t)
end

-- Barre le long d'une direction (a = 0 vers le haut, sens horaire), de la distance "from" à "to"
local function Beam(x, y, a, from, to, width, col, off)
    local rad = math.rad(a)
    local dx, dy = math.sin(rad), -math.cos(rad)
    local mid = (from + to) / 2
    local ox, oy = (off or 0) * math.cos(rad), (off or 0) * math.sin(rad)
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawTexturedRectRotated(x + dx * mid + ox, y + dy * mid + oy, width, to - from, -a)
end

local function HeatCol(h)
    if h < 0.5 then
        local k = h / 0.5
        return Lerp(k, 210, 255), Lerp(k, 55, 170), Lerp(k, 45, 40)
    end
    local k = (h - 0.5) / 0.5
    return Lerp(k, 255, 70), Lerp(k, 170, 228), Lerp(k, 40, 110)
end

---------------------------------------------------------------- Décor précalculé
local plateStreaks = {}
for i = 1, 320 do
    plateStreaks[i] = {
        x = rnd() * 1.1 - 0.1, y = rnd(), l = 0.05 + rnd() * 0.5,
        sl = (rnd() - 0.5) * 3, v = rnd() < 0.5 and 255 or 0, a = 4 + rnd() * 14,
    }
end

local brush = {}
for i = 1, 240 do
    brush[i] = {
        r = 0.12 + 0.8 * math.sqrt(rnd()), th = rnd() * math.pi * 2, l = 0.05 + rnd() * 0.2,
        v = rnd() < 0.55 and 255 or 0, a = 8 + rnd() * 22,
    }
end

-- Profil de la fente (rectangles : x, y, largeur, hauteur) pour S = 1
local KEYWAY = {
    { 0, 0, 22, 152 },
    { 17, -38, 14, 22 },
    { -17, 38, 14, 26 },
    { 15, 34, 8, 22 },
}

local matBlur = Material("pp/blurscreen")

local function BlurBG(w, h)
    surface.SetMaterial(matBlur)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        matBlur:SetFloat("$blur", i * 2)
        matBlur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, w, h)
    end
end

local function DrawPlate(w, h, S)
    draw.NoTexture()
    surface.SetDrawColor(40, 43, 38, 222)
    surface.DrawRect(0, 0, w, h)
    for i = 1, #plateStreaks do
        local s = plateStreaks[i]
        surface.SetDrawColor(s.v, s.v, s.v, s.a)
        local y = s.y * h
        surface.DrawLine(s.x * w, y, (s.x + s.l) * w, y + s.sl)
    end
    -- joint de porte sur la droite
    local sx = w * 0.81
    surface.SetDrawColor(0, 0, 0, 170)
    surface.DrawRect(sx, 0, 5 * S, h)
    surface.SetDrawColor(255, 255, 255, 26)
    surface.DrawRect(sx + 5 * S, 0, 2 * S, h)
end

local function Vignette(w, h)
    local steps = 48
    local sx, sy = (w * 0.36) / steps, (h * 0.42) / steps
    draw.NoTexture()
    for i = 0, steps - 1 do
        local a = (1 - i / steps) ^ 2.2 * 200
        surface.SetDrawColor(0, 0, 0, a)
        surface.DrawRect(i * sx, 0, sx + 1, h)
        surface.DrawRect(w - (i + 1) * sx, 0, sx + 1, h)
        surface.DrawRect(0, i * sy, w, sy + 1)
        surface.DrawRect(0, h - (i + 1) * sy, w, sy + 1)
    end
end

local function CreateFonts(S)
    surface.CreateFont("LPS_Title", { font = "Roboto", size = math.floor(26 * S), weight = 800, extended = true })
    surface.CreateFont("LPS_Status", { font = "Roboto", size = math.floor(30 * S), weight = 800, extended = true })
    surface.CreateFont("LPS_Bar", { font = "Roboto", size = math.floor(26 * S), weight = 900, extended = true })
    surface.CreateFont("LPS_Small", { font = "Roboto", size = math.floor(19 * S), weight = 500, extended = true })
end

local function TextShadow(txt, font, x, y, col, ax, ay, S)
    draw.SimpleText(txt, font, x + 2 * S, y + 2 * S, Color(0, 0, 0, 200), ax, ay)
    draw.SimpleText(txt, font, x, y, col, ax, ay)
end

---------------------------------------------------------------- Dessin de la serrure
local function DrawLock(cx, cy, S, turn, heat, pulse)
    local Rc, Rg, Rf = 250 * S, 198 * S, 184 * S

    -- ombre portée
    draw.NoTexture()
    for i = 1, 10 do
        surface.SetDrawColor(0, 0, 0, 16)
        Disc(cx + 10 * S, cy + 16 * S, Rc + i * 4 * S)
    end

    -- anneau de chaleur (rouge -> vert) autour de la serrure
    local hr, hg, hb = HeatCol(heat)
    local base = 120 + 120 * heat
    for k = 3, 1, -1 do
        surface.SetDrawColor(hr, hg, hb, (14 + 10 * heat) * pulse)
        Arc(cx, cy, Rc + (6 - k * 3) * S, Rc + (22 + k * 4) * S, 0, 360, 72)
    end
    surface.SetDrawColor(hr, hg, hb, base * pulse)
    Arc(cx, cy, Rc + 6 * S, Rc + 16 * S, 0, 360, 72)

    -- collerette en acier
    Dome(cx, cy, Rc, Color(26, 27, 30), Color(132, 135, 140), 28, -0.55, -0.65)
    surface.SetDrawColor(0, 0, 0, 70)
    surface.DrawCircle(cx, cy, Rc - 14 * S, 0, 0, 0, 90)
    surface.DrawCircle(cx, cy, Rc - 40 * S, 0, 0, 0, 70)
    surface.DrawCircle(cx, cy, Rc - 41 * S, 255, 255, 255, 18)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 80)
    Arc(cx, cy, Rc - 7 * S, Rc - 1 * S, 195, 265, 18)
    surface.SetDrawColor(0, 0, 0, 110)
    Arc(cx, cy, Rc - 7 * S, Rc - 1 * S, 15, 85, 18)

    -- deux vis
    for i = -1, 1, 2 do
        local sx = cx + i * 224 * S
        Dome(sx, cy, 13 * S, Color(44, 44, 48), Color(176, 178, 184), 8, -0.5, -0.6)
        RR(sx, cy, 0, 0, 18 * S, 3.5 * S, i * 28 + 20, Color(20, 20, 24, 255))
    end

    -- gorge sombre autour du cylindre
    draw.NoTexture()
    surface.SetDrawColor(8, 8, 9, 255)
    Disc(cx, cy, Rg + 8 * S)
    surface.SetDrawColor(0, 0, 0, 120)
    Arc(cx, cy, Rg - 2 * S, Rg + 8 * S, 195, 265, 18)

    -- face du cylindre (laiton) : dégradé fixe, détails qui tournent
    Dome(cx, cy, Rf, Color(86, 60, 30), Color(224, 186, 112), 30, -0.62, -0.7)

    -- usinage concentrique
    for r = 34, 176, 12 do
        surface.DrawCircle(cx, cy, r * S, 0, 0, 0, 34)
        surface.DrawCircle(cx, cy, r * S + 1, 255, 235, 190, 16)
    end

    -- brossage
    local rt = math.rad(turn)
    for i = 1, #brush do
        local b = brush[i]
        local th = b.th + rt
        local x0, y0 = cx + math.cos(th) * b.r * Rf, cy + math.sin(th) * b.r * Rf
        local tx, ty = -math.sin(th), math.cos(th)
        surface.SetDrawColor(b.v, b.v, b.v, b.a)
        surface.DrawLine(x0, y0, x0 + tx * b.l * Rf, y0 + ty * b.l * Rf)
    end

    -- liseré et reflets
    draw.NoTexture()
    surface.SetDrawColor(255, 240, 200, 90)
    Arc(cx, cy, Rf - 4 * S, Rf, 190, 262, 16)
    surface.SetDrawColor(0, 0, 0, 120)
    Arc(cx, cy, Rf - 4 * S, Rf, 10, 82, 16)
    for i = 1, 3 do
        surface.SetDrawColor(255, 255, 255, 9)
        Disc(cx - 0.42 * Rf, cy - 0.5 * Rf, (62 - i * 14) * S)
    end

    -- fente (tourne avec le cylindre)
    local dark = Color(4, 4, 5, 255)
    local soft = Color(0, 0, 0, 110)
    for _, k in ipairs(KEYWAY) do
        RR(cx, cy, k[1] * S, k[2] * S, (k[3] + 7) * S, (k[4] + 7) * S, turn, soft)
    end
    for _, k in ipairs(KEYWAY) do
        RR(cx, cy, k[1] * S, k[2] * S, k[3] * S, k[4] * S, turn, dark)
    end
    -- profondeur : goupilles entrevues au fond
    for i = 0, 3 do
        RR(cx, cy, 0, (-52 + i * 28) * S, 8 * S, 5 * S, turn, Color(176, 132, 62, 80))
    end
    RR(cx, cy, 9 * S, 0, 2 * S, 146 * S, turn, Color(255, 225, 160, 70))
end

local function DrawTools(cx, cy, S, turn, pickAng)
    -- clé de tension (L) : tourne avec le cylindre
    local ws = Color(0, 0, 0, 90)
    RR(cx + 7 * S, cy + 9 * S, 0, 150 * S, 10 * S, 220 * S, turn, ws)
    RR(cx + 7 * S, cy + 9 * S, 46 * S, 256 * S, 100 * S, 10 * S, turn, ws)
    RR(cx, cy, 0, 150 * S, 9 * S, 220 * S, turn, COL_STEEL_D)
    RR(cx, cy, 0, 150 * S, 5 * S, 220 * S, turn, COL_STEEL)
    RR(cx, cy, 46 * S, 256 * S, 100 * S, 9 * S, turn, COL_STEEL_D)
    RR(cx, cy, 46 * S, 256 * S, 100 * S, 5 * S, turn, COL_STEEL)
    RR(cx, cy, -1.5 * S, 150 * S, 1.5 * S, 220 * S, turn, Color(255, 255, 255, 90))

    -- crochet
    local px, py = cx, cy - 6 * S
    local a = pickAng
    local shaft, hl = 300 * S, 305 * S
    local s = Color(0, 0, 0, 100)
    Beam(px + 9 * S, py + 12 * S, a, 0, shaft, 9 * S, s)
    Beam(px + 9 * S, py + 12 * S, a, hl, hl + 120 * S, 19 * S, s)
    Beam(px, py, a + 160, 0, 15 * S, 7 * S, COL_STEEL_D)
    Beam(px, py, a + 160, 0, 15 * S, 4 * S, COL_STEEL)
    Beam(px, py, a, 0, shaft, 8 * S, COL_STEEL_D)
    Beam(px, py, a, 0, shaft, 5 * S, COL_STEEL)
    Beam(px, py, a, 0, shaft, 1.6 * S, COL_STEEL_L, -1.2 * S)
    Beam(px, py, a, shaft - 4 * S, hl + 4 * S, 12 * S, COL_STEEL_D)
    Beam(px, py, a, hl, hl + 120 * S, 18 * S, COL_RUBBER)
    Beam(px, py, a, hl, hl + 120 * S, 3 * S, Color(255, 255, 255, 40), -5 * S)
    for k = 1, 8 do
        Beam(px, py, a, hl + k * 13 * S, hl + k * 13 * S + 2 * S, 18 * S, COL_RIDGE)
    end
end

---------------------------------------------------------------- Interface de crochetage
local function OpenLockpick(door)
    if IsValid(LockpickSimple.Panel) then LockpickSimple.Panel:Remove() end

    CreateFonts(ScrH() / 1080)

    local total    = GetConVar("lockpick_duration"):GetFloat()
    local tol      = GetConVar("lockpick_tolerance"):GetFloat()
    local sweet    = math.Rand(-55, 55)
    local progress = 0
    local pickAng, lastAng, jitter = 0, 0, 0
    local turn, heatS = 0, 0
    local holding, wasHolding = false, false
    local inZone, wasLocked = false, false
    local done, doneAt = false, 0
    local nextScratch, nextRattle, nextTension = 0, 0, 0
    local pinAt = { 0.2, 0.4, 0.6, 0.8 }
    local nextPin = 1

    local pnl = vgui.Create("DPanel")
    LockpickSimple.Panel = pnl
    pnl:SetSize(ScrW(), ScrH())
    pnl:SetPos(0, 0)
    pnl:MakePopup()
    pnl:SetKeyboardInputEnabled(true)

    local function Close(success)
        if not IsValid(pnl) then return end
        pnl:Remove()
        if success then
            net.Start("LockpickSimple_Success")
            net.WriteEntity(door)
            net.SendToServer()
        end
    end

    pnl.OnKeyCodePressed = function(_, key)
        if key == KEY_E or key == KEY_ESCAPE then Close(false) end
    end

    pnl.OnMousePressed = function(_, code)
        if code == MOUSE_RIGHT then Close(false) end
    end

    Snd(SND.insert, 0.9)

    pnl.Think = function()
        local ply = LocalPlayer()
        if not IsValid(door) or not IsValid(ply) or not ply:Alive()
            or ply:GetPos():Distance(door:GetPos()) > 300 then
            Close(false)
            return
        end
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "weapon_lockpick_simple" then
            Close(false)
            return
        end

        local dt, now = FrameTime(), CurTime()

        -- animation finale : le cylindre tourne à fond puis la porte s'ouvre
        if done then
            turn = Lerp(math.Clamp(dt * 7, 0, 1), turn, 95)
            if now - doneAt > 0.7 then Close(true) end
            return
        end

        pickAng = Lerp(math.Clamp(gui.MouseX() / ScrW(), 0, 1), -80, 80)

        local moved = math.abs(pickAng - lastAng)
        if moved > 0.6 and now > nextScratch then
            Snd(SND.scratch, holding and 0.5 or 0.8, math.random(94, 108))
            nextScratch = now + 0.16
        end
        lastAng = pickAng

        wasHolding = holding
        holding = input.IsMouseDown(MOUSE_LEFT) or input.IsKeyDown(KEY_SPACE)
        inZone = math.abs(pickAng - sweet) <= tol

        -- proximité du bon angle (1 = dans la zone)
        local dist = math.abs(pickAng - sweet)
        local heat = 1 - math.Clamp((dist - tol) / 38, 0, 1)
        heatS = Lerp(math.Clamp(dt * 12, 0, 1), heatS, heat)

        local target = 0
        jitter = 0

        if holding and inZone then
            progress = progress + dt / total
            target = 5 + 28 * progress

            if not wasLocked then
                Snd(SND.click, 1, math.random(96, 104))
                nextTension = now + 0.2
            end
            wasLocked = true

            if now > nextTension then
                Snd(SND.tension, 0.45, math.random(96, 104))
                nextTension = now + 0.85
            end

            -- les goupilles se calent une à une
            if nextPin <= #pinAt and progress >= pinAt[nextPin] then
                Snd(SND.click, 0.85, math.random(104, 118))
                nextPin = nextPin + 1
            end
        elseif holding then
            wasLocked = false
            progress = progress - dt / total * 0.7
            target = 2.5
            jitter = math.Rand(-1.2, 1.2)
            if now > nextRattle then
                Snd(SND.rattle, 0.8, math.random(94, 108))
                nextRattle = now + 0.22
            end
        else
            wasLocked = false
            progress = progress - dt / total * 0.3
        end

        if holding and not wasHolding and not inZone then
            Snd(SND.tension, 0.35, math.random(100, 110))
        end

        while nextPin > 1 and progress < pinAt[nextPin - 1] - 0.03 do
            nextPin = nextPin - 1
        end

        progress = math.Clamp(progress, 0, 1)
        turn = Lerp(math.Clamp(dt * 9, 0, 1), turn, target)

        if progress >= 1 then
            done, doneAt = true, now
            Snd(SND.unlock, 1)
        end
    end

    pnl.Paint = function(_, w, h)
        local S = h / 1080
        local now = CurTime()
        local cx, cy = w / 2, h / 2 - 30 * S
        local Rc = 250 * S

        BlurBG(w, h)
        DrawPlate(w, h, S)
        Vignette(w, h)

        local pulse = 1
        if inZone or done then pulse = 0.82 + 0.18 * math.sin(now * 9) end

        local drawHeat = done and 1 or heatS
        DrawLock(cx, cy, S, turn + (turn > 2 and math.Rand(-0.15, 0.15) or 0), drawHeat, pulse)
        DrawTools(cx, cy, S, turn, pickAng + jitter)

        -- message d'état
        local hr, hg, hb = HeatCol(drawHeat)
        local msg
        if done then
            msg = "DÉVERROUILLÉ"
        elseif inZone and holding then
            msg = "ÇA TOURNE... NE LÂCHE PAS"
        elseif inZone then
            msg = "POINT TROUVÉ — maintiens le clic gauche"
        elseif holding then
            msg = "Mauvais angle !"
        elseif heatS > 0.75 then
            msg = "Très chaud..."
        elseif heatS > 0.45 then
            msg = "Tu chauffes"
        elseif heatS > 0.2 then
            msg = "Tiède"
        else
            msg = "Froid — bouge la souris pour chercher"
        end
        TextShadow(msg, "LPS_Status", cx, cy + Rc + 62 * S, Color(hr, hg, hb, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, S)

        -- grosse barre de progression
        local bw, bh = math.floor(w * 0.42), math.floor(42 * S)
        local bx, by = math.floor(w / 2 - bw / 2), math.floor(h - 112 * S)
        local rad = math.floor(bh / 2)
        local fr, fg, fb = Lerp(progress, 255, 70), Lerp(progress, 150, 230), Lerp(progress, 30, 110)

        if holding and inZone then
            draw.RoundedBox(rad + 6, bx - 6, by - 6, bw + 12, bh + 12, Color(fr, fg, fb, 40 + 30 * math.sin(now * 9)))
        end
        draw.RoundedBox(rad + 3, bx - 3, by - 3, bw + 6, bh + 6, Color(0, 0, 0, 215))
        draw.RoundedBox(rad, bx, by, bw, bh, Color(30, 31, 34, 255))

        local fw = bw * progress
        if fw > 1 then
            render.SetScissorRect(bx, by, bx + fw, by + bh, true)
            draw.RoundedBox(rad, bx, by, bw, bh, Color(fr, fg, fb, 255))
            draw.NoTexture()
            surface.SetDrawColor(255, 255, 255, 55)
            surface.DrawRect(bx, by + 3 * S, bw, bh * 0.38)
            surface.SetDrawColor(0, 0, 0, 50)
            surface.DrawRect(bx, by + bh * 0.72, bw, bh * 0.28)
            render.SetScissorRect(0, 0, 0, 0, false)
        end

        draw.NoTexture()
        surface.SetDrawColor(0, 0, 0, 90)
        for i = 1, 9 do
            surface.DrawRect(bx + bw * i / 10 - 1, by + 5 * S, 2, bh - 10 * S)
        end

        TextShadow(string.format("%d%%", math.floor(progress * 100 + 0.5)), "LPS_Bar",
            bx + bw / 2, by + bh / 2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, S)
        TextShadow("CROCHETAGE", "LPS_Title", bx, by - 10 * S, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, S)
        TextShadow(string.format("%.1f s", total * (1 - progress)), "LPS_Title", bx + bw, by - 10 * S,
            COL_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, S)

        draw.SimpleText("Souris : bouger le crochet   |   Clic gauche / Espace : forcer   |   Clic droit / E : annuler",
            "LPS_Small", w / 2, h - 36 * S, Color(210, 210, 210, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

net.Receive("LockpickSimple_Start", function()
    OpenLockpick(net.ReadEntity())
end)

