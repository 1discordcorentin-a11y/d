-- oink.industries
-- lua source: addons/pulse_radio/lua/pulse_radio/cl_radio.lua
--[[---------------------------------------------------------
    PULSE RADIO - Client (menu, HUD, rendu du talkie-walkie)
-----------------------------------------------------------]]

local C = PulseRadio.Config

local COL = {
    bg     = Color(18, 20, 24),
    panel  = Color(26, 29, 34),
    line   = Color(44, 48, 56),
    text   = Color(226, 230, 236),
    sub    = Color(125, 133, 146),
    accent = Color(64, 140, 230),
    ok     = Color(76, 175, 120),
    warn   = Color(220, 165, 60),
    bad    = Color(210, 80, 80),
}

surface.CreateFont("PulseRadio.Title",  { font = "Roboto", size = 22, weight = 700 })
surface.CreateFont("PulseRadio.Text",   { font = "Roboto", size = 17, weight = 500 })
surface.CreateFont("PulseRadio.Small",  { font = "Roboto", size = 14, weight = 500 })
surface.CreateFont("PulseRadio.Big",    { font = "Roboto", size = 68, weight = 700 })
surface.CreateFont("PulseRadio.Screen", { font = "Roboto", size = 64, weight = 700 })
surface.CreateFont("PulseRadio.ScreenS",{ font = "Roboto", size = 24, weight = 600 })
surface.CreateFont("PulseRadio.Logo",   { font = "Roboto", size = 34, weight = 800 })

-- ===== Utilitaires =====
function PulseRadio.GetState(ply)
    local on, conn = PulseRadio.IsOn(ply), PulseRadio.IsConnected(ply)
    return {
        on   = on,
        conn = conn,
        freq = PulseRadio.GetFreq(ply),
        tx   = on and conn and ply:IsSpeaking() or false,
    }
end

function PulseRadio.Rotate(ang, rot)
    local a = Angle(ang.p, ang.y, ang.r)
    a:RotateAroundAxis(a:Up(), rot.y)
    a:RotateAroundAxis(a:Right(), rot.p)
    a:RotateAroundAxis(a:Forward(), rot.r)
    return a
end

net.Receive("PulseRadio_Notify", function()
    local msg, bad = net.ReadString(), net.ReadBool()
    PulseRadio.LastMessage = { text = msg, bad = bad, time = CurTime() }
    notification.AddLegacy(msg, bad and NOTIFY_ERROR or NOTIFY_GENERIC, 3)
end)

local function Send(act, freq)
    net.Start("PulseRadio_Action")
        net.WriteUInt(act, 2)
        if freq then net.WriteUInt(freq, 10) end
    net.SendToServer()
end

-- =========================================================
-- MENU
-- =========================================================
local function StyledButton(parent, x, y, w, h, onClick, label, colFn)
    local b = vgui.Create("DButton", parent)
    b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
    b.DoClick = onClick
    b.Paint = function(s, bw, bh)
        local base = colFn and colFn() or COL.panel
        local c = s:IsHovered() and Color(math.min(base.r + 14, 255), math.min(base.g + 14, 255), math.min(base.b + 14, 255)) or base
        draw.RoundedBox(6, 0, 0, bw, bh, c)
        local txt = isfunction(label) and label() or label
        draw.SimpleText(txt, "PulseRadio.Text", bw / 2, bh / 2, COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

function PulseRadio.OpenMenu()
    if IsValid(PulseRadio.Menu) then return end

    local ply = LocalPlayer()
    local minF, maxF = C.MinFrequency, C.MaxFrequency
    local pending = PulseRadio.GetFreq(ply)
    local jobFreq = PulseRadio.GetJobFrequency(ply)

    local W = 400
    local H = jobFreq and 446 or 400

    local frame = vgui.Create("DFrame")
    PulseRadio.Menu = frame
    frame:SetSize(W, H)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(true)
    frame:MakePopup()

    local entry

    local function SetPending(v)
        pending = math.Clamp(math.floor(v + 0.5), minF, maxF)
        if IsValid(entry) and not entry:HasFocus() then entry:SetText(tostring(pending)) end
    end

    frame.Think = function(s)
        if not IsValid(ply) or not PulseRadio.InHand(ply) or gui.IsGameUIVisible() then s:Remove() end
    end

    frame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL.line)
        draw.RoundedBox(8, 1, 1, w - 2, h - 2, COL.bg)

        draw.SimpleText("RADIO", "PulseRadio.Title", 24, 22, COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Système de communication", "PulseRadio.Small", 24, 44, COL.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COL.line) surface.DrawRect(0, 62, w, 1)

        local on, conn, cur = PulseRadio.IsOn(ply), PulseRadio.IsConnected(ply), PulseRadio.GetFreq(ply)
        local label, col
        if not on then label, col = "ÉTEINTE", COL.sub
        elseif not conn then label, col = "HORS LIGNE", COL.warn
        else label, col = "CONNECTÉ  ·  " .. cur, COL.ok end

        draw.RoundedBox(4, 24, 79, 8, 8, col)
        draw.SimpleText(label, "PulseRadio.Text", 42, 83, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("[E] marche / arrêt", "PulseRadio.Small", w - 24, 83, COL.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        -- message serveur
        local m = PulseRadio.LastMessage
        if m and CurTime() - m.time < 4 then
            draw.SimpleText(m.text, "PulseRadio.Small", w / 2, h - 18, m.bad and COL.bad or COL.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Close
    local close = vgui.Create("DButton", frame)
    close:SetPos(W - 44, 14) close:SetSize(28, 28) close:SetText("")
    close.DoClick = function() frame:Remove() end
    close.Paint = function(s, w, h)
        draw.SimpleText("×", "PulseRadio.Title", w / 2, h / 2, s:IsHovered() and COL.text or COL.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Affichage fréquence
    local disp = vgui.Create("DPanel", frame)
    disp:SetPos(24, 104) disp:SetSize(W - 48, 112)
    disp.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, COL.panel)
        draw.SimpleText("FRÉQUENCE", "PulseRadio.Small", w / 2, 18, COL.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(tostring(pending), "PulseRadio.Big", w / 2, h / 2 + 6, COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if PulseRadio.IsConnected(ply) then
            draw.SimpleText("Active : " .. PulseRadio.GetFreq(ply), "PulseRadio.Small", w / 2, h - 14, COL.ok, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Slider
    local slider = vgui.Create("DPanel", frame)
    slider:SetPos(24, 230) slider:SetSize(W - 48, 28)
    slider.Paint = function(s, w, h)
        local frac = (pending - minF) / (maxF - minF)
        draw.RoundedBox(2, 0, h / 2 - 2, w, 4, COL.line)
        draw.RoundedBox(2, 0, h / 2 - 2, 8 + (w - 16) * frac, 4, COL.accent)
        draw.RoundedBox(7, 8 + (w - 16) * frac - 7, h / 2 - 7, 14, 14, COL.text)
    end
    slider.OnMousePressed = function(s, k)
        if k == MOUSE_LEFT then s.drag = true s:Think() end
    end
    slider.Think = function(s)
        if not s.drag then return end
        if input.IsMouseDown(MOUSE_LEFT) then
            local x = s:ScreenToLocal(gui.MouseX(), 0)
            local frac = math.Clamp((x - 8) / (s:GetWide() - 16), 0, 1)
            SetPending(minF + frac * (maxF - minF))
        else
            s.drag = false
        end
    end

    -- Ligne -10 / -1 / saisie / +1 / +10
    local y = 274
    StyledButton(frame, 24,  y, 56, 36, function() SetPending(pending - 10) end, "−10")
    StyledButton(frame, 88,  y, 56, 36, function() SetPending(pending - 1)  end, "−1")
    StyledButton(frame, 256, y, 56, 36, function() SetPending(pending + 1)  end, "+1")
    StyledButton(frame, 320, y, 56, 36, function() SetPending(pending + 10) end, "+10")

    entry = vgui.Create("DTextEntry", frame)
    entry:SetPos(152, y) entry:SetSize(96, 36)
    entry:SetNumeric(true)
    entry:SetFont("PulseRadio.Text")
    entry:SetText(tostring(pending))
    entry:SetPaintBackground(false)
    entry.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, COL.panel)
        if s:HasFocus() then
            surface.SetDrawColor(COL.accent) surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        s:DrawTextEntryText(COL.text, COL.accent, COL.text)
    end
    local function Commit() SetPending(tonumber(entry:GetValue()) or pending) entry:SetText(tostring(pending)) end
    entry.OnEnter = function() Commit() entry:KillFocus() end
    entry.OnLoseFocus = function() Commit() end

    local nextY = y + 52

    -- Fréquence de service
    if jobFreq then
        StyledButton(frame, 24, nextY, W - 48, 34, function() SetPending(jobFreq) end,
            "Fréquence de service  ·  " .. jobFreq, function() return COL.panel end)
        nextY = nextY + 46
    end

    -- Bouton principal
    local function MainLabel()
        local on, conn, cur = PulseRadio.IsOn(ply), PulseRadio.IsConnected(ply), PulseRadio.GetFreq(ply)
        if not on then return "Radio éteinte" end
        if conn and pending == cur then return "Se déconnecter" end
        if conn then return "Changer pour " .. pending end
        return "Se connecter à " .. pending
    end
    local function MainColor()
        local on, conn, cur = PulseRadio.IsOn(ply), PulseRadio.IsConnected(ply), PulseRadio.GetFreq(ply)
        if not on then return COL.panel end
        if conn and pending == cur then return Color(120, 48, 48) end
        return COL.accent
    end
    StyledButton(frame, 24, nextY, W - 48, 44, function()
        if not PulseRadio.IsOn(ply) then
            PulseRadio.LastMessage = { text = "Allume la radio avec [E].", bad = true, time = CurTime() }
            return
        end
        if PulseRadio.IsConnected(ply) and pending == PulseRadio.GetFreq(ply) then
            Send(2)
        else
            Send(1, pending)
        end
    end, MainLabel, MainColor)
end

-- =========================================================
-- HUD  (en haut à droite, avec marge)
-- =========================================================
hook.Add("HUDPaint", "PulseRadio_HUD", function()
    if not C.ShowHUD then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not ply:HasWeapon(PulseRadio.Class) then return end

    local st = PulseRadio.GetState(ply)
    if not st.on or not st.conn then return end

    local tx = PulseRadio.InHand(ply) and (C.PushToTalk and ply:KeyDown(C.PushToTalkKey) or (not C.PushToTalk and ply:IsSpeaking()))
    local label = "RADIO : " .. st.freq

    surface.SetFont("PulseRadio.Text")
    local tw = surface.GetTextSize(label)
    local w, h = tw + 54, 38
    local x, y = ScrW() - w - C.HUD.MarginX, C.HUD.MarginY

    draw.RoundedBox(6, x, y, w, h, Color(18, 20, 24, 220))
    draw.RoundedBox(4, x + 16, y + h / 2 - 4, 8, 8, tx and COL.accent or COL.ok)
    draw.SimpleText(label, "PulseRadio.Text", x + 34, y + h / 2, COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

-- Sécurité : rend le viewmodel visible si on tient autre chose que la radio
hook.Add("PreDrawViewModel", "PulseRadio_FixVM", function(vm, ply, wep)
    if IsValid(vm) and (not IsValid(wep) or wep:GetClass() ~= PulseRadio.Class) and vm:GetMaterial() == "engine/occlusionproxy" then
        vm:SetMaterial("")
    end
end)

-- =========================================================
-- TALKIE-WALKIE : modèle 3D généré en code (formes arrondies, aucun fichier à télécharger)
-- Repère : x = avant (loin du joueur), y = gauche, z = haut. L'écran est sur la face -X.
-- =========================================================
local MAT = CreateMaterial("PulseRadio_Mesh_v1", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexcolor"] = 1,
    ["$vertexalpha"] = 1,
    ["$nocull"]      = 1,
})

local LIGHT = Vector(-0.6, 0.35, 0.7):GetNormalized()
local FILL  = Vector(-0.2, -0.85, 0.3):GetNormalized()
local HALF  = (LIGHT + Vector(-1, 0, 0)):GetNormalized()

local function Shade(n, col, p, mm)
    local d    = math.max(0, n:Dot(LIGHT))
    local fill = math.max(0, n:Dot(FILL)) * 0.22
    local spec = math.max(0, n:Dot(HALF)) ^ 26 * 70
    local ao   = 0.88 + math.Clamp((p.z + 4.6) / 8.4, 0, 1) * 0.12
    local k    = (0.4 + 0.7 * d + fill) * ao * (mm or 1)
    return math.min(255, col.r * k + spec), math.min(255, col.g * k + spec), math.min(255, col.b * k + spec)
end

local function SPow(v, e) return (v < 0 and -1 or 1) * math.abs(v) ^ e end

-- Boîte aux bords arrondis (superellipsoïde). e petit = bords plus nets.
local function RBox(sx, sy, sz, e, N, M)
    N, M = N or 10, M or 32
    local a, b, c = sx / 2, sy / 2, sz / 2
    local function P(u, v)
        local cu, su, cv, sv = math.cos(u), math.sin(u), math.cos(v), math.sin(v)
        local pos = Vector(a * SPow(cu, e) * SPow(cv, e), b * SPow(cu, e) * SPow(sv, e), c * SPow(su, e))
        local n = Vector(SPow(cu, 2 - e) * SPow(cv, 2 - e) / a, SPow(cu, 2 - e) * SPow(sv, 2 - e) / b, SPow(su, 2 - e) / c)
        n:Normalize()
        return { p = pos, n = n }
    end
    local out = {}
    for i = 0, N - 1 do
        local u0, u1 = -math.pi / 2 + math.pi * i / N, -math.pi / 2 + math.pi * (i + 1) / N
        for j = 0, M - 1 do
            local v0, v1 = -math.pi + 2 * math.pi * j / M, -math.pi + 2 * math.pi * (j + 1) / M
            local p00, p01, p10, p11 = P(u0, v0), P(u0, v1), P(u1, v0), P(u1, v1)
            out[#out + 1] = p00 out[#out + 1] = p10 out[#out + 1] = p11
            out[#out + 1] = p00 out[#out + 1] = p11 out[#out + 1] = p01
        end
    end
    return out
end

-- Cylindre le long de X (de x=0 à x=len), rayon r0 -> r1. alt = effet moleté
local function Cyl(len, r0, r1, segs, alt)
    segs = segs or 16
    local out = {}
    local function V(p, n, m) out[#out + 1] = { p = p, n = n, m = m } end
    for k = 0, segs - 1 do
        local a0, a1 = 2 * math.pi * k / segs, 2 * math.pi * (k + 1) / segs
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        local n0, n1 = Vector(0, c0, s0), Vector(0, c1, s1)
        local A, B = Vector(0, r0 * c0, r0 * s0), Vector(0, r0 * c1, r0 * s1)
        local C2, D = Vector(len, r1 * c0, r1 * s0), Vector(len, r1 * c1, r1 * s1)
        local m = (alt and k % 2 == 1) and 0.62 or 1
        V(A, n0, m) V(C2, n0, m) V(D, n1, m)
        V(A, n0, m) V(D, n1, m) V(B, n1, m)
        local up, dn = Vector(1, 0, 0), Vector(-1, 0, 0)
        V(Vector(len, 0, 0), up) V(C2, up) V(D, up)
        V(Vector(0, 0, 0), dn) V(B, dn) V(A, dn)
    end
    return out
end

-- Ajoute une pièce (avec rotation / décalage / couleur) à la liste principale
local function Part(master, tris, col, off, ang, emissive)
    for i = 1, #tris do
        local p, n = Vector(tris[i].p), Vector(tris[i].n)
        if ang then p:Rotate(ang) n:Rotate(ang) end
        if off then p = p + off end
        local r, g, b
        if emissive then r, g, b = col.r, col.g, col.b else r, g, b = Shade(n, col, p, tris[i].m) end
        master[#master + 1] = { p = p, n = n, r = r, g = g, b = b }
    end
end

local UP_ANG = Angle(-90, 0, 0) -- X -> Z (pour les pièces verticales)

local function ToIMesh(list)
    local m = Mesh()
    mesh.Begin(m, MATERIAL_TRIANGLES, #list / 3)
    for i = 1, #list do
        local v = list[i]
        mesh.Position(v.p)
        mesh.Normal(v.n)
        mesh.Color(v.r, v.g, v.b, 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
    return m
end

local cache = {}
local function GetMesh(key, builder)
    if not IsValid(cache[key]) then cache[key] = ToIMesh(builder()) end
    return cache[key]
end

-- ---------- Pièces fixes de la radio ----------
local function BuildStatic()
    local L = {}
    local BODY, BAT, PLATE = Color(25, 26, 29), Color(31, 32, 36), Color(38, 40, 45)
    local RIM, SLOT, DARK = Color(54, 56, 62), Color(7, 7, 9), Color(12, 12, 14)
    local TEXT = Color(36, 37, 41)

    -- Corps (tête) + bloc batterie plus large en bas
    Part(L, RBox(1.9, 3.1, 8.4, 0.22, 14, 48), BODY, Vector(0, 0, -0.4))
    Part(L, RBox(2.3, 3.25, 5.2, 0.2, 12, 40), BAT, Vector(0.25, 0, -2.0))

    -- Joint entre la tête et la batterie
    Part(L, RBox(0.12, 3.3, 0.07, 0.6, 4, 16), Color(5, 5, 6), Vector(-0.9, 0, 0.62))
    Part(L, RBox(2.0, 0.07, 0.3, 0.6, 4, 12), Color(5, 5, 6), Vector(0.25, 1.64, 0.62))

    -- Face avant de la batterie : surface texturée
    Part(L, RBox(0.1, 2.9, 4.4, 0.3, 8, 24), TEXT, Vector(-0.87, 0, -2.05))
    for i = 0, 6 do   -- fines rainures horizontales
        Part(L, RBox(0.04, 2.7, 0.03, 0.8, 3, 8), Color(26, 27, 30), Vector(-0.92, 0, -2.75 - i * 0.22))
    end

    -- Plaque du haut + petit cadre
    Part(L, RBox(0.14, 2.3, 0.55, 0.3, 6, 16), PLATE, Vector(-0.93, 0, 3.0))

    -- Trois grilles en forme de pilule (rebord + fente sombre + nervure)
    for i = 0, 2 do
        local z = 2.15 - i * 0.72
        Part(L, RBox(0.16, 2.4, 0.5, 0.45, 6, 24), RIM, Vector(-0.93, 0, z))
        Part(L, RBox(0.16, 2.1, 0.26, 0.45, 6, 24), SLOT, Vector(-0.95, 0, z))
    end

    -- Antenne (côté droit vu du joueur) : embase, collier, tige
    Part(L, Cyl(0.35, 0.34, 0.3, 16), DARK, Vector(0, -0.95, 3.8), UP_ANG)
    Part(L, Cyl(0.16, 0.36, 0.36, 16), Color(20, 20, 23), Vector(0, -0.95, 4.0), UP_ANG)
    Part(L, Cyl(4.0, 0.22, 0.14, 16), Color(14, 14, 16), Vector(0, -0.95, 4.15), UP_ANG)
    Part(L, Cyl(0.1, 0.14, 0.08, 16), Color(14, 14, 16), Vector(0, -0.95, 8.15), UP_ANG)

    -- Bouton de canal (moleté) et bouton de volume (moleté, plus haut)
    Part(L, Cyl(0.15, 0.4, 0.4, 24), DARK, Vector(0, 1.05, 3.8), UP_ANG)
    Part(L, Cyl(0.65, 0.34, 0.34, 24, true), Color(24, 24, 27), Vector(0, 1.05, 3.95), UP_ANG)
    Part(L, Cyl(0.06, 0.3, 0.3, 24), Color(150, 152, 158), Vector(0, 1.05, 4.6), UP_ANG)

    Part(L, Cyl(0.15, 0.34, 0.34, 24), DARK, Vector(0, 0.2, 3.8), UP_ANG)
    Part(L, Cyl(0.95, 0.28, 0.28, 24, true), Color(24, 24, 27), Vector(0, 0.2, 3.95), UP_ANG)
    Part(L, Cyl(0.06, 0.25, 0.25, 24), Color(150, 152, 158), Vector(0, 0.2, 4.9), UP_ANG)
    Part(L, RBox(0.04, 0.06, 0.4, 0.6, 3, 8), Color(235, 235, 240), Vector(-0.2, 0.2, 4.6)) -- repère blanc

    -- Bouton orange d'urgence (dessus, entre le volume et l'antenne)
    Part(L, Cyl(0.14, 0.2, 0.2, 18), Color(225, 105, 20), Vector(0, -0.3, 3.8), UP_ANG)

    -- Boutons latéraux
    Part(L, RBox(0.5, 0.25, 0.6, 0.5, 6, 16), DARK, Vector(-0.1, 1.58, 2.0))
    Part(L, RBox(0.5, 0.25, 0.6, 0.5, 6, 16), DARK, Vector(-0.1, 1.58, 2.8))

    -- Trou de micro (bas de la tête, côté gauche)
    Part(L, Cyl(0.05, 0.1, 0.1, 10), Color(3, 3, 4), Vector(-0.96, 1.1, 0.95), Angle(0, 180, 0))
    return L
end

local function BuildPTT(tx)
    local L = {}
    Part(L, RBox(0.9, 0.3, 2.0, 0.5, 8, 16), tx and COL.accent or Color(14, 14, 16), Vector(-0.1, 1.64, 0.1))
    return L
end

local function ScreenColor(st)
    if not st.on then return Color(8, 9, 10) end
    if st.tx then return Color(10, 26, 52) end
    return st.conn and Color(10, 42, 34) or Color(48, 35, 10)
end

local function LedColor(st)
    if not st.on then return Color(30, 32, 36) end
    if st.tx then return Color(235, 70, 70) end
    return st.conn and Color(80, 220, 130) or Color(240, 180, 60)
end

local function BuildScreen(st)
    local L = {}
    Part(L, RBox(0.12, 2.5, 1.4, 0.3, 6, 20), Color(9, 9, 11), Vector(-0.9, 0, -1.2))
    Part(L, RBox(0.1, 2.3, 1.2, 0.3, 6, 20), ScreenColor(st), Vector(-0.93, 0, -1.2), nil, true)
    return L
end

local function BuildLed(st)
    local L = {}
    Part(L, RBox(0.12, 0.3, 0.3, 1.0, 6, 12), LedColor(st), Vector(-1.0, -0.95, 3.0), nil, true)
    return L
end

-- ---------- Dessin ----------
function PulseRadio.DrawRadio(pos, ang, st)
    local s = C.Scale or 1

    local m = Matrix()
    m:Translate(pos)
    m:Rotate(ang)
    m:Scale(Vector(s, s, s))

    render.SetMaterial(MAT)
    cam.PushModelMatrix(m)
        GetMesh("static", BuildStatic):Draw()
        GetMesh("ptt" .. (st.tx and 1 or 0), function() return BuildPTT(st.tx) end):Draw()

        local key = (not st.on and "off") or (st.tx and "tx") or (st.conn and "conn") or "warn"
        GetMesh("screen_" .. key, function() return BuildScreen(st) end):Draw()
        GetMesh("led_" .. key,    function() return BuildLed(st) end):Draw()

    cam.PopModelMatrix()

    -- Textes (logo + écran)
    local F, U = ang:Forward(), ang:Up()
    local tAng = ang:Right():AngleEx(F)

    cam.Start3D2D(pos - F * 1.02 * s + U * 3.0 * s, tAng, 0.01 * s)
        draw.SimpleText(C.Label or "RADIO", "PulseRadio.Logo", -22, 0, Color(190, 195, 205), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()

    if st.on then
        local fg = st.tx and Color(120, 190, 255) or (st.conn and Color(110, 235, 170) or Color(240, 190, 80))
        cam.Start3D2D(pos - F * 1.0 * s - U * 1.2 * s, tAng, 0.01 * s)
            draw.SimpleText(tostring(st.freq), "PulseRadio.Screen", 0, -8, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(st.tx and "ÉMISSION" or (st.conn and "EN LIGNE" or "HORS LIGNE"), "PulseRadio.ScreenS", 0, 40, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

