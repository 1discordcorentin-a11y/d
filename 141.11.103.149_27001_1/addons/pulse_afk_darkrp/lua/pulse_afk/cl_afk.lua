-- oink.industries
-- lua source: addons/pulse_afk_darkrp/lua/pulse_afk/cl_afk.lua
PulseAfk = PulseAfk or {}
local PA = PulseAfk

local function S(n) return math.floor(n * ScrH() / 1080 + 0.5) end

local COL = {
    night  = Color(18, 14, 43),
    panel  = Color(27, 21, 64),
    panel2 = Color(36, 28, 82),
    line   = Color(59, 47, 120),
    pulse  = Color(255, 79, 139),
    cyan   = Color(77, 227, 217),
    gold   = Color(255, 201, 92),
    money  = Color(120, 230, 150),
    text   = Color(242, 239, 255),
    muted  = Color(169, 163, 214),
    dark   = Color(26, 5, 16),
}
local function A(c, a) return Color(c.r, c.g, c.b, a) end

local function MakeFonts()
    local f = "Roboto"
    surface.CreateFont("PulseAfk.Title", { font = f, size = S(54), weight = 800, extended = true })
    surface.CreateFont("PulseAfk.Sub",   { font = f, size = S(24), weight = 400, extended = true })
    surface.CreateFont("PulseAfk.Clock", { font = f, size = S(66), weight = 800, extended = true })
    surface.CreateFont("PulseAfk.Body",  { font = f, size = S(26), weight = 500, extended = true })
    surface.CreateFont("PulseAfk.Small", { font = f, size = S(21), weight = 400, extended = true })
    surface.CreateFont("PulseAfk.Stat",  { font = f, size = S(46), weight = 800, extended = true })
    surface.CreateFont("PulseAfk.Btn",   { font = f, size = S(27), weight = 700, extended = true })
end
MakeFonts()
hook.Add("OnScreenSizeChanged", "PulseAfk.Fonts", MakeFonts)

-- ---------- Dessin ----------
local function DrawArc(cx, cy, r, thick, from, to, col)
    surface.SetDrawColor(col)
    draw.NoTexture()
    local n = math.max(2, math.ceil((to - from) / 4))
    local step, ri = (to - from) / n, r - thick
    for i = 0, n - 1 do
        local a0 = math.rad(from + step * i - 90)
        local a1 = math.rad(from + step * (i + 1) - 90 + 0.5)
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        surface.DrawPoly({
            { x = cx + c0 * r,  y = cy + s0 * r },
            { x = cx + c1 * r,  y = cy + s1 * r },
            { x = cx + c1 * ri, y = cy + s1 * ri },
            { x = cx + c0 * ri, y = cy + s0 * ri },
        })
    end
end

local function DrawDisc(cx, cy, r, col)
    surface.SetDrawColor(col)
    draw.NoTexture()
    local poly = {}
    for i = 0, 31 do
        local a = math.rad(i * 360 / 32)
        poly[#poly + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    surface.DrawPoly(poly)
end

local function Box(x, y, w, h, col)
    draw.RoundedBox(S(26), x, y, w, h, COL.line)
    draw.RoundedBox(S(26), x + 1, y + 1, w - 2, h - 2, col)
end

local function Fmt(s)
    s = math.max(0, math.floor(s))
    return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
end

-- ---------- Mini-jeu d'aim ----------
local GAME_TIME = 30
local G = {
    run = false, score = 0, hits = 0, miss = 0, combo = 0,
    left = GAME_TIME, endAt = 0, target = nil, floats = {}, result = nil,
    best = cookie.GetNumber("pulse_afk_best", 0),
}

local function Spawn(w, h)
    local r = S(math.max(19, 37 - G.hits * 0.4))
    local m = r + S(10)
    G.target = {
        x = math.Rand(m, w - m), y = math.Rand(m, h - m), r = r,
        born = SysTime(), life = math.max(0.65, 1.5 - G.hits * 0.018),
    }
end

local function Accuracy()
    local shots = G.hits + G.miss
    if shots > 0 then return math.Round(G.hits / shots * 100) end
    return G.run and 100 or 0
end

local function EndGame()
    G.run, G.target, G.left = false, nil, 0
    local acc = Accuracy()
    local record = G.score > G.best
    if record then
        G.best = G.score
        cookie.Set("pulse_afk_best", tostring(G.best))
    end
    G.result = {
        title = record and ("Nouveau record : " .. G.score .. " points !") or (G.score .. " points"),
        text  = G.hits .. " cibles touchées, " .. acc .. "% de précision." .. (record and " Tu as battu ton record." or (" Ton record est de " .. G.best .. " points.")),
    }
end

local function StartGame(arena)
    G.run, G.score, G.hits, G.miss, G.combo, G.result = true, 0, 0, 0, 0, nil
    G.left, G.endAt, G.floats = GAME_TIME, SysTime() + GAME_TIME, {}
    Spawn(arena:GetSize())
end

-- Annule la partie en cours (rien n'est compté, le record ne change pas)
local function CancelGame()
    G.run, G.target, G.result = false, nil, nil
    G.score, G.hits, G.miss, G.combo = 0, 0, 0, 0
    G.left, G.floats = GAME_TIME, {}
end

local function PaintArena(self, w, h)
    draw.RoundedBox(S(12), 0, 0, w, h, Color(21, 15, 53))

    surface.SetDrawColor(A(COL.line, 90))
    local g = S(56)
    for x = 0, w, g do surface.DrawLine(x, 0, x, h) end
    for y = 0, h, g do surface.DrawLine(0, y, w, y) end

    local t = G.target
    if G.run and t then
        local p = math.Clamp((SysTime() - t.born) / t.life, 0, 1)
        DrawDisc(t.x, t.y, t.r, COL.pulse)
        DrawDisc(t.x, t.y, t.r * 0.74, color_white)
        DrawDisc(t.x, t.y, t.r * 0.48, COL.pulse)
        DrawDisc(t.x, t.y, t.r * 0.2, color_white)
        DrawArc(t.x, t.y, t.r * (2.2 - 1.2 * p) + S(3), S(3), 0, 360, A(COL.cyan, 60 + 195 * p))
    end

    for i = #G.floats, 1, -1 do
        local f = G.floats[i]
        local age = SysTime() - f.born
        if age > 0.7 then
            table.remove(G.floats, i)
        else
            draw.SimpleText(f.text, "PulseAfk.Body", f.x, f.y - age * S(50), A(COL.cyan, 255 * (1 - age / 0.7)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    if not G.run then
        surface.SetDrawColor(18, 14, 43, 228)
        surface.DrawRect(0, 0, w, h)
        local title = G.result and G.result.title or "Prêt à viser ?"
        local text = G.result and G.result.text or "Clique sur les cibles avant qu'elles disparaissent. Tu as 30 secondes."
        draw.SimpleText(title, "PulseAfk.Stat", w / 2, h / 2 - S(70), COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(text, "PulseAfk.Sub", w / 2, h / 2 - S(10), COL.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- ---------- Compteurs ----------
-- Temps restant avant le prochain paiement. Si on arrive à 0, le compteur
-- repart tout de suite (le serveur confirme juste après avec les vrais chiffres).
local function Remaining(st, key)
    local total = math.max(1, st[key .. "Total"])
    local ends = st[key .. "EndsAt"]
    local r = ends - SysTime()
    while r <= 0 do
        ends = ends + total
        r = ends - SysTime()
    end
    st[key .. "EndsAt"] = ends
    return r, total
end

-- ---------- Ecran principal ----------
local function PaintMain(self, w, h)
    local st = PA.State
    if not st then return end

    surface.SetDrawColor(COL.night)
    surface.DrawRect(0, 0, w, h)
    DrawDisc(w * 0.22, h * 0.3, h * 0.55, Color(49, 33, 122, 70))
    DrawDisc(w * 0.9, h * 0.95, h * 0.5, Color(120, 30, 100, 45))

    -- En-tête
    draw.SimpleText("Zone AFK", "PulseAfk.Title", S(60), S(40), COL.text)
    draw.SimpleText("Tu es invisible et en sécurité. Ton temps ici te rapporte des PulseCoins et de l'argent.", "PulseAfk.Sub", S(62), S(105), COL.muted)

    surface.SetFont("PulseAfk.Small")
    local jobTxt = "Métier actuel : " .. st.job
    local jw = surface.GetTextSize(jobTxt)
    local jx = w - S(60) - jw - S(40)
    draw.RoundedBox(S(20), jx, S(52), jw + S(40), S(40), COL.line)
    draw.RoundedBox(S(20), jx + 1, S(53), jw + S(38), S(38), COL.panel)
    draw.SimpleText(jobTxt, "PulseAfk.Small", jx + S(20), S(72), COL.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Panneau compteurs
    local lx, ly, lw, lh = unpack(self.LRect)
    Box(lx, ly, lw, lh, COL.panel)

    local coinLeft, coinTotal = Remaining(st, "coin")
    local frac = 1 - coinLeft / coinTotal
    local cx, cy, R, T = lx + lw / 2, ly + S(185), S(145), S(15)

    for i = 0, 1 do
        local p = (SysTime() * 0.3 + i * 0.5) % 1
        DrawArc(cx, cy, R * (0.92 + 0.3 * p), S(3), 0, 360, A(COL.pulse, 130 * (1 - p)))
    end
    DrawArc(cx, cy, R, T, 0, 360, COL.panel2)
    if frac > 0.002 then
        DrawArc(cx, cy, R + S(4), T + S(8), 0, 360 * frac, A(COL.pulse, 45))
        DrawArc(cx, cy, R, T, 0, 360 * frac, COL.pulse)
    end

    draw.SimpleText(Fmt(math.ceil(coinLeft)), "PulseAfk.Clock", cx, cy - S(14), COL.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("avant ton prochain PulseCoin", "PulseAfk.Small", cx, cy + S(36), COL.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Gain PulseCoins par heure
    local py = ly + S(350)
    draw.RoundedBox(S(16), lx + S(30), py, lw - S(60), S(56), COL.panel2)
    DrawDisc(lx + S(62), py + S(28), S(11), COL.gold)
    local rt = "+" .. st.coinAmount .. " PulseCoin" .. (st.coinAmount > 1 and "s" or "") .. " par heure"
    draw.SimpleText(rt, "PulseAfk.Body", lx + S(88), py + S(28), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if st.vip then
        draw.RoundedBox(S(14), lx + lw - S(115), py + S(12), S(70), S(32), COL.gold)
        draw.SimpleText("VIP", "PulseAfk.Small", lx + lw - S(80), py + S(28), COL.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Compteur argent
    local moneyLeft, moneyTotal = Remaining(st, "money")
    local my = py + S(68)
    draw.RoundedBox(S(16), lx + S(30), my, lw - S(60), S(78), COL.panel2)
    draw.SimpleText("Prochains " .. st.moneyAmount .. "$ dans", "PulseAfk.Small", lx + S(52), my + S(26), COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(Fmt(math.ceil(moneyLeft)), "PulseAfk.Body", lx + lw - S(52), my + S(26), COL.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    local bw = lw - S(104)
    draw.RoundedBox(S(4), lx + S(52), my + S(54), bw, S(8), COL.panel)
    draw.RoundedBox(S(4), lx + S(52), my + S(54), math.max(S(8), bw * (1 - moneyLeft / moneyTotal)), S(8), COL.money)

    -- Statistiques de la session
    local sy = ly + S(535)
    draw.SimpleText("Temps passé en AFK", "PulseAfk.Small", lx + S(40), sy, COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(Fmt(SysTime() - st.start), "PulseAfk.Body", lx + lw - S(40), sy, COL.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("PulseCoins gagnés", "PulseAfk.Small", lx + S(40), sy + S(46), COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(tostring(st.coinsEarned), "PulseAfk.Body", lx + lw - S(40), sy + S(46), COL.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Argent gagné", "PulseAfk.Small", lx + S(40), sy + S(92), COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(st.moneyEarned .. "$", "PulseAfk.Body", lx + lw - S(40), sy + S(92), COL.money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- Panneau jeu
    local rx, ry, rw, rh = unpack(self.RRect)
    Box(rx, ry, rw, rh, COL.panel)
    draw.SimpleText("Entraînement à l'aim", "PulseAfk.Body", rx + S(30), ry + S(62), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local stats = {
        { tostring(G.score), "points", COL.cyan },
        { Accuracy() .. "%", "précision", COL.text },
        { tostring(math.ceil(math.max(0, G.left))), "secondes", COL.text },
        { tostring(G.best), "record", COL.gold },
    }
    for i, s in ipairs(stats) do
        local x = rx + rw - S(30) - (i - 1) * S(150)
        draw.SimpleText(s[1], "PulseAfk.Stat", x, ry + S(48), s[3], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(s[2], "PulseAfk.Small", x, ry + S(88), COL.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- Notification de gain
    local tt = PA.Toast
    if tt and SysTime() < tt.untilT then
        surface.SetFont("PulseAfk.Body")
        local tw = surface.GetTextSize(tt.text)
        local slide = (1 - math.min(1, (SysTime() - tt.born) / 0.35)) * -S(40)
        draw.RoundedBox(S(20), w / 2 - tw / 2 - S(30), S(30) + slide, tw + S(60), S(62), COL.gold)
        draw.SimpleText(tt.text, "PulseAfk.Body", w / 2, S(61) + slide, COL.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PA.OpenPanel()
    if IsValid(PA.Frame) then PA.Frame:Remove() end
    CancelGame()

    local W, H = ScrW(), ScrH()
    local f = vgui.Create("DFrame")
    PA.Frame = f
    f:SetSize(W, H)
    f:SetPos(0, 0)
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:MakePopup()

    local lx, ly, lw = S(60), S(170), S(540)
    local lh = H - ly - S(60)
    local rx = lx + lw + S(40)
    local rw = W - rx - S(60)
    f.LRect = { lx, ly, lw, lh }
    f.RRect = { rx, ly, rw, lh }
    f.Paint = PaintMain

    -- Bouton quitter
    local leave = vgui.Create("DButton", f)
    leave:SetText("")
    leave:SetPos(lx + S(30), ly + lh - S(30) - S(64))
    leave:SetSize(lw - S(60), S(64))
    leave.Paint = function(s, bw, bh)
        local hov = s:IsHovered()
        draw.RoundedBox(S(16), 0, 0, bw, bh, COL.pulse)
        if not hov then draw.RoundedBox(S(16), 2, 2, bw - 4, bh - 4, COL.panel) end
        draw.SimpleText("Quitter la zone AFK", "PulseAfk.Btn", bw / 2, bh / 2, hov and COL.dark or COL.pulse, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    leave.DoClick = function(s)
        s:SetEnabled(false)
        net.Start("PulseAfk.Leave")
        net.SendToServer()
    end

    -- Arène
    local aw, ah = rw - S(60), lh - S(210)
    local arena = vgui.Create("DPanel", f)
    arena:SetPos(rx + S(30), ly + S(120))
    arena:SetSize(aw, ah)
    arena.Paint = PaintArena

    arena.Think = function(self)
        if not G.run then return end
        G.left = G.endAt - SysTime()
        if G.left <= 0 then return EndGame() end
        local t = G.target
        if t and SysTime() - t.born > t.life then
            G.miss, G.combo = G.miss + 1, 0
            Spawn(self:GetSize())
        end
    end

    arena.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT or not G.run then return end
        local mx, my = self:CursorPos()
        local t = G.target
        if t and (mx - t.x) ^ 2 + (my - t.y) ^ 2 <= (t.r * 1.1) ^ 2 then
            local rt = SysTime() - t.born
            G.combo, G.hits = G.combo + 1, G.hits + 1
            local pts = math.floor((10 + 10 * math.max(0, 1 - rt / t.life)) * (1 + math.min(G.combo, 10) / 10))
            G.score = G.score + pts
            G.floats[#G.floats + 1] = { text = "+" .. pts, x = t.x, y = t.y - t.r, born = SysTime() }
            surface.PlaySound("garrysmod/ui_click.wav")
            Spawn(self:GetSize())
        else
            G.miss, G.combo = G.miss + 1, 0
        end
    end

    local start = vgui.Create("DButton", arena)
    start:SetText("")
    start:SetSize(S(300), S(66))
    start:SetPos((aw - S(300)) / 2, ah / 2 + S(50))
    start.Think = function(s) s:SetVisible(not G.run) end
    start.Paint = function(s, bw, bh)
        draw.RoundedBox(S(16), 0, 0, bw, bh, s:IsHovered() and Color(255, 110, 160) or COL.pulse)
        draw.SimpleText(G.result and "Rejouer" or "Lancer la partie", "PulseAfk.Btn", bw / 2, bh / 2, COL.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    start.DoClick = function() StartGame(arena) end

    -- Boutons sous l'arène : "Recommencer" est toujours là (même en pleine partie),
    -- "Annuler la partie" apparaît seulement pendant une partie
    local function SmallButton(label, x, onClick, accent, onlyInGame)
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetSize(S(230), S(50))
        b:SetPos(x, ly + S(120) + ah + S(12))
        if onlyInGame then b.Think = function(s) s:SetVisible(G.run) end end
        b.Paint = function(s, bw, bh)
            local hov = s:IsHovered()
            draw.RoundedBox(S(12), 0, 0, bw, bh, accent)
            if not hov then draw.RoundedBox(S(12), 2, 2, bw - 4, bh - 4, COL.panel) end
            draw.SimpleText(label, "PulseAfk.Small", bw / 2, bh / 2, hov and COL.dark or accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = onClick
        return b
    end
    local bx = rx + rw - S(30) - S(230)
    SmallButton("Recommencer (R)", bx, function() StartGame(arena) end, COL.cyan, false)
    SmallButton("Annuler la partie", bx - S(250), CancelGame, COL.pulse, true)

    -- Raccourci clavier : R = recommencer à tout moment
    f.OnKeyCodePressed = function(self, key)
        if key == KEY_R then StartGame(arena) end
    end

    -- Confirme au serveur que l'écran est bien ouvert
    net.Start("PulseAfk.Ack")
    net.SendToServer()
end

-- ---------- Réseau ----------
-- L'ordre de lecture doit être identique à SendState (sv_afk.lua)
local function ReadState()
    local st = {}
    st.coinTotal   = net.ReadUInt(32)
    st.coinEndsAt  = SysTime() + net.ReadUInt(32)
    st.moneyTotal  = net.ReadUInt(32)
    st.moneyEndsAt = SysTime() + net.ReadUInt(32)
    st.vip         = net.ReadBool()
    st.coinAmount  = net.ReadUInt(16)
    st.moneyAmount = net.ReadUInt(32)
    st.coinsEarned = net.ReadUInt(32)
    st.moneyEarned = net.ReadUInt(32)
    st.job         = net.ReadString()
    return st
end

net.Receive("PulseAfk.Open", function()
    PA.State = ReadState()
    PA.State.start = SysTime()
    PA.OpenPanel()
end)

net.Receive("PulseAfk.Reward", function()
    local start = PA.State and PA.State.start or SysTime()
    PA.State = ReadState()
    PA.State.start = start

    local coins = net.ReadUInt(16)
    local money = net.ReadUInt(32)

    local parts = {}
    if coins > 0 then parts[#parts + 1] = "+" .. coins .. " PulseCoin" .. (coins > 1 and "s" or "") end
    if money > 0 then parts[#parts + 1] = "+" .. money .. "$" end
    if #parts == 0 then return end

    PA.Toast = {
        text = table.concat(parts, " et ") .. " reçu" .. ((coins > 1 or (coins > 0 and money > 0)) and "s" or "") .. " !",
        born = SysTime(), untilT = SysTime() + 6,
    }
    surface.PlaySound("garrysmod/content_downloaded.wav")
end)

net.Receive("PulseAfk.Close", function()
    if IsValid(PA.Frame) then PA.Frame:Remove() end
    CancelGame()
    PA.State, PA.Toast = nil, nil
end)

