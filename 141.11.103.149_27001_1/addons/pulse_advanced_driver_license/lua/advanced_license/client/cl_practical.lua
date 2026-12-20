-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_practical.lua
--[[-------------------------------------------------------------------------
    Examen pratique : HUD, points de passage 3D, résultats,
    et aperçu des parcours pour les administrateurs.
    (Affichage uniquement : toute l'évaluation est faite par le serveur.)
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

local beamMat = Material("trails/laser")
local glowMat = Material("sprites/light_glow02_add")
local ringMat = Material("effects/select_ring")

local function Vec(t) return Vector(tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0) end

-- ===========================================================================
--  Navigation (style GPS) : manœuvre à effectuer à chaque point de passage
-- ===========================================================================
local NAV_LOOK = 500 -- distance (unités) utilisée pour lisser les virages (points rapprochés)

local NAV_TEXT = {
    straight = "Continuez tout droit",
    slight_left = "Serrez à gauche", slight_right = "Serrez à droite",
    left = "Tournez à gauche", right = "Tournez à droite",
    uturn_left = "Faites demi-tour", uturn_right = "Faites demi-tour",
    finish = "Arrivée",
}

-- Point situé à au moins "dist" unités le long du tracé, en partant de pts[i]
-- dans le sens "step" (+1 vers l'avant, -1 vers l'arrière)
local function AlongRoute(pts, i, step, dist)
    local acc, j = 0, i
    while pts[j + step] do
        acc = acc + pts[j]:Distance(pts[j + step])
        j = j + step
        if acc >= dist then break end
    end
    return pts[j]
end

-- Calcule, pour chaque point de passage, la direction à prendre une fois
-- le point atteint (à partir des points suivants définis par l'administrateur)
local function ComputeTurns(startPos, cps)
    local pts = { [0] = startPos }
    for i, c in ipairs(cps) do pts[i] = c.pos end
    local turns = {}
    for i = 1, #cps do
        if i == #cps then
            turns[i] = { kind = "finish", angle = 0 }
        else
            local back = AlongRoute(pts, i, -1, NAV_LOOK)
            local ahead = AlongRoute(pts, i, 1, NAV_LOOK)
            local inD, outD = pts[i] - back, ahead - pts[i]
            inD.z, outD.z = 0, 0
            local kind, diff = "straight", 0
            if inD:LengthSqr() > 1 and outD:LengthSqr() > 1 then
                -- yaw GMod : un angle positif = virage à gauche
                diff = math.NormalizeAngle(outD:Angle().y - inD:Angle().y)
                local a, side = math.abs(diff), diff > 0 and "left" or "right"
                if a <= 25 then kind = "straight"
                elseif a <= 60 then kind = "slight_" .. side
                elseif a <= 140 then kind = side
                else kind = "uturn_" .. side end
            end
            turns[i] = { kind = kind, angle = diff }
        end
    end
    return turns
end

-- Polygone toujours dans le bon sens (surface.DrawPoly ignore l'autre)
local function Poly(pts)
    local area = 0
    for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        area = area + (a.x * b.y - b.x * a.y)
    end
    if area < 0 then
        local r = {}
        for i = #pts, 1, -1 do r[#r + 1] = pts[i] end
        pts = r
    end
    surface.DrawPoly(pts)
end

local function Seg(cx, cy, s, x1, y1, x2, y2, th)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len <= 0 then return end
    local nx, ny = -dy / len * th / 2, dx / len * th / 2
    -- léger prolongement pour des jointures propres
    local ex, ey = dx / len * th * 0.25, dy / len * th * 0.25
    x1, y1, x2, y2 = cx + (x1 - ex) * s, cy + (y1 - ey) * s, cx + (x2 + ex) * s, cy + (y2 + ey) * s
    nx, ny = nx * s, ny * s
    Poly({ { x = x1 + nx, y = y1 + ny }, { x = x2 + nx, y = y2 + ny }, { x = x2 - nx, y = y2 - ny }, { x = x1 - nx, y = y1 - ny } })
end

local function Head(cx, cy, s, x, y, ang, size)
    local r = math.rad(ang)
    local fx, fy = math.cos(r), math.sin(r)
    local px, py = -fy, fx
    Poly({
        { x = cx + (x + fx * size) * s, y = cy + (y + fy * size) * s },
        { x = cx + (x - fx * size * 0.15 + px * size) * s, y = cy + (y - fy * size * 0.15 + py * size) * s },
        { x = cx + (x - fx * size * 0.15 - px * size) * s, y = cy + (y - fy * size * 0.15 - py * size) * s },
    })
end

-- Pictogramme de manœuvre (style GPS), centré en (cx, cy), taille s
function PulseDL.DrawTurnIcon(cx, cy, s, kind, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    local th = 0.24
    local m = (kind == "left" or kind == "slight_left" or kind == "uturn_left") and -1 or 1
    if kind == "finish" then
        Seg(cx, cy, s, -0.35, 0.8, -0.35, -0.8, 0.14)
        Poly({ { x = cx - 0.3 * s, y = cy - 0.8 * s }, { x = cx + 0.55 * s, y = cy - 0.5 * s }, { x = cx - 0.3 * s, y = cy - 0.15 * s } })
    elseif kind == "left" or kind == "right" then
        Seg(cx, cy, s, -0.25 * m, 0.85, -0.25 * m, -0.2, th)
        Seg(cx, cy, s, -0.25 * m, -0.2, 0.3 * m, -0.2, th)
        Head(cx, cy, s, 0.3 * m, -0.2, m > 0 and 0 or 180, 0.42)
    elseif kind == "slight_left" or kind == "slight_right" then
        Seg(cx, cy, s, -0.1 * m, 0.85, -0.1 * m, 0.1, th)
        Seg(cx, cy, s, -0.1 * m, 0.1, 0.3 * m, -0.3, th)
        Head(cx, cy, s, 0.3 * m, -0.3, m > 0 and -45 or -135, 0.42)
    elseif kind == "uturn_left" or kind == "uturn_right" then
        Seg(cx, cy, s, 0.3 * -m, 0.85, 0.3 * -m, -0.3, th)
        Seg(cx, cy, s, 0.3 * -m, -0.3, 0.12 * -m, -0.62, th)
        Seg(cx, cy, s, 0.12 * -m, -0.62, 0.12 * m, -0.62, th)
        Seg(cx, cy, s, 0.12 * m, -0.62, 0.3 * m, -0.3, th)
        Seg(cx, cy, s, 0.3 * m, -0.3, 0.3 * m, 0.25, th)
        Head(cx, cy, s, 0.3 * m, 0.25, 90, 0.4)
    else -- tout droit
        Seg(cx, cy, s, 0, 0.85, 0, -0.25, th)
        Head(cx, cy, s, 0, -0.25, -90, 0.45)
    end
end

-- Cap du véhicule (et non du regard du joueur). Les sièges GMod, simfphys
-- et LVS orientent le conducteur vers +Y local : cap = yaw du siège + 90.
-- En mouvement, la direction réelle de déplacement est privilégiée.
local function VehicleHeading(ply)
    local veh = ply:GetVehicle()
    if not IsValid(veh) then return ply:EyeAngles().y end
    local yaw = veh:GetAngles().y + 90
    local base = IsValid(veh:GetParent()) and veh:GetParent() or veh
    local vel = base:GetVelocity()
    vel.z = 0
    if vel:Length() > 120 then
        local vy = vel:Angle().y
        if math.abs(math.NormalizeAngle(vy - yaw)) < 90 then yaw = vy end -- en marche avant
    end
    return yaw
end

-- ===========================================================================
--  Réception des événements
-- ===========================================================================
PulseDL.NetReceive("practical_begin", function(d)
    local cps = {}
    for i, c in ipairs(d.cps or {}) do cps[i] = { pos = Vec(c), speed = tonumber(c[4]) or 0 } end
    PulseDL.Practical = {
        cat = d.cat, name = d.name, cps = cps, current = 1, radius = tonumber(d.radius) or 250,
        speedLimit = tonumber(d.speedLimit) or 50, maxPenalty = tonumber(d.maxPenalty) or 10,
        total = 0, started = CurTime(), timeLimit = tonumber(d.timeLimit) or 480, feed = {},
    }
    local startPos = istable(d.start) and Vec(d.start) or (cps[1] and cps[1].pos or vector_origin)
    PulseDL.Practical.turns = ComputeTurns(startPos, cps)
    if IsValid(PulseDL.SchoolFrame) then PulseDL.SchoolFrame:Remove() end
    surface.PlaySound("buttons/blip1.wav")
end)

PulseDL.NetReceive("practical_cp", function(d)
    local p = PulseDL.Practical
    if not p then return end
    p.current = tonumber(d.index) or p.current
    p.cpFlash = CurTime()
    surface.PlaySound("buttons/button17.wav")
end)

PulseDL.NetReceive("practical_penalty", function(d)
    local p = PulseDL.Practical
    if not p then return end
    p.total = tonumber(d.total) or p.total
    table.insert(p.feed, 1, { reason = d.reason, points = d.points, born = CurTime() })
    if #p.feed > 4 then table.remove(p.feed) end
    surface.PlaySound("buttons/button10.wav")
end)

PulseDL.NetReceive("practical_result", function(d)
    PulseDL.Practical = nil
    timer.Simple(0.5, function() PulseDL.OpenPracticalResult(d) end)
end)

concommand.Add("pulse_dl_abandon", function()
    if PulseDL.Practical then PulseDL.Request("practical_abandon", {}) end
end)

-- ===========================================================================
--  Rendu 3D des points de passage
-- ===========================================================================
local function DrawCheckpoint(pos, radius, col, label, sub, alpha, turn)
    alpha = alpha or 255
    local c = Color(col.r, col.g, col.b, alpha)
    render.SetMaterial(ringMat)
    render.DrawQuadEasy(pos + Vector(0, 0, 4), Vector(0, 0, 1), radius * 2, radius * 2, c, (CurTime() * 40) % 360)
    render.SetMaterial(beamMat)
    render.DrawBeam(pos, pos + Vector(0, 0, 700), 50, 0, 1, Color(col.r, col.g, col.b, alpha * 0.8))
    render.SetMaterial(glowMat)
    render.DrawSprite(pos + Vector(0, 0, 700), 220, 220, c)

    if label then
        local eye = EyePos()
        local ang = (eye - pos):Angle()
        ang = Angle(0, ang.y + 90, 90)
        local dist = eye:Distance(pos)
        local scale = math.Clamp(dist / 900, 0.4, 4)
        cam.Start3D2D(pos + Vector(0, 0, 180 + 40 * scale), ang, scale)
            if turn then
                -- pictogramme de la manœuvre à faire à ce point (comme les courses GTA)
                UI.Circle(0, -110, 62, Color(0, 0, 0, alpha * 0.55))
                UI.Circle(0, -110, 56, Color(col.r, col.g, col.b, alpha * 0.9))
                PulseDL.DrawTurnIcon(0, -110, 40, turn, Color(255, 255, 255, alpha))
            end
            draw.SimpleTextOutlined(label, "PulseDL.3D", 0, 0, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, alpha * 0.8))
            if sub then draw.SimpleTextOutlined(sub, "PulseDL.3Dsmall", 0, 56, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, alpha * 0.8)) end
        cam.End3D2D()
    end
end

hook.Add("PostDrawTranslucentRenderables", "PulseDL_Checkpoints", function(depth, sky)
    if sky or depth then return end
    local p = PulseDL.Practical
    if p then
        local acc = PulseDL.GetAccent()
        local cur = p.cps[p.current]
        if cur then
            local last = p.current == #p.cps
            local sub = cur.speed > 0 and (cur.speed .. " km/h") or nil
            local turn = p.turns and p.turns[p.current]
            DrawCheckpoint(cur.pos, p.radius, last and UI.Col("Success") or acc, last and "ARRIVÉE" or ("POINT " .. p.current), sub, 255, turn and turn.kind)
        end
        local nxt = p.cps[p.current + 1]
        if nxt then DrawCheckpoint(nxt.pos, p.radius * 0.7, acc, nil, nil, 70) end
    end
    if PulseDL.DrawRoutePreview then PulseDL.DrawRoutePreview() end
end)

-- ===========================================================================
--  HUD de l'examen
-- ===========================================================================
local function DrawArrow(cx, cy, size, angle, col)
    local rad = math.rad(angle)
    local function R(x, y)
        return { x = cx + x * math.cos(rad) - y * math.sin(rad), y = cy + x * math.sin(rad) + y * math.cos(rad) }
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly({ R(0, -size), R(size * 0.65, size * 0.6), R(0, size * 0.25), R(-size * 0.65, size * 0.6) })
end

hook.Add("HUDPaint", "PulseDL_PracticalHUD", function()
    local p = PulseDL.Practical
    if not p then return end
    local ply = LocalPlayer()
    local veh = ply:GetVehicle()
    local acc = PulseDL.GetAccent()

    local w, h = S(560), S(118)
    local x, y = (ScrW() - w) / 2, S(20)
    UI.Shadow(S(12), x, y, w, h, 4)
    draw.RoundedBox(S(12), x, y, w, h, UI.Col("Background"))
    draw.RoundedBoxEx(S(12), x, y, w, S(30), UI.Alpha(acc, 60), true, true, false, false)
    draw.SimpleText("EXAMEN DE CONDUITE — " .. string.upper(p.name or ""), "PulseDL.14b", x + S(14), y + S(15), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local remain = math.max(0, p.timeLimit - (CurTime() - p.started))
    draw.SimpleText(string.format("%d:%02d", math.floor(remain / 60), math.floor(remain % 60)), "PulseDL.16b", x + w - S(14), y + S(15), remain < 60 and UI.Col("Danger") or color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- Vitesse
    local cur = p.cps[p.current]
    local limit = (cur and cur.speed > 0) and cur.speed or p.speedLimit
    local speed = 0
    if IsValid(veh) then
        local base = IsValid(veh:GetParent()) and veh:GetParent() or veh
        speed = math.floor(base:GetVelocity():Length() * 0.06858)
    end
    local over = speed > limit
    local col1 = over and UI.Col("Danger") or UI.Col("Text")
    draw.SimpleText(tostring(speed), "PulseDL.40b", x + S(70), y + S(70), col1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("km/h", "PulseDL.12", x + S(70), y + S(96), UI.Col("TextDim"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    -- Panneau de limitation
    UI.Circle(x + S(150), y + S(74), S(26), UI.Col("Danger"))
    UI.Circle(x + S(150), y + S(74), S(20), color_white)
    draw.SimpleText(tostring(limit), "PulseDL.18b", x + S(150), y + S(74), Color(20, 20, 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Progression
    local px = x + S(200)
    draw.SimpleText("Point " .. math.min(p.current, #p.cps) .. " / " .. #p.cps, "PulseDL.16b", px, y + S(44), UI.Col("Text"))
    UI.Bar(px, y + S(66), S(160), S(6), (p.current - 1) / math.max(1, #p.cps), acc)
    draw.SimpleText("Pénalités " .. p.total .. " / " .. p.maxPenalty, "PulseDL.16b", px, y + S(78), p.total > p.maxPenalty * 0.7 and UI.Col("Danger") or UI.Col("Text"))
    UI.Bar(px, y + S(100), S(160), S(6), p.total / math.max(1, p.maxPenalty), UI.Col("Danger"))

    -- Flèche GPS : direction du prochain point de passage par rapport au
    -- cap du véhicule (gauche / droite / tout droit), mise à jour en continu
    local navY = y + h
    if cur then
        local origin = IsValid(veh) and veh:GetPos() or ply:GetPos()
        local dir = (cur.pos - origin):Angle().y
        local rel = math.NormalizeAngle(VehicleHeading(ply) - dir)
        p.arrowAng = p.arrowAng and (p.arrowAng + math.NormalizeAngle(rel - p.arrowAng) * math.min(1, FrameTime() * 10)) or rel
        local ax, ay = x + w - S(70), y + S(68)
        UI.Circle(ax, ay, S(30), UI.Col("PanelLight"))
        DrawArrow(ax, ay, S(18), p.arrowAng, acc)
        local distU = origin:Distance(cur.pos)
        local dist = math.floor(distU * 0.01905)
        draw.SimpleText(dist .. " m", "PulseDL.14b", ax - S(42), ay, UI.Col("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        -- Indication de la manœuvre à effectuer au prochain point (style GPS)
        local turn = p.turns and p.turns[p.current]
        if turn then
            local near = distU <= (tonumber(PulseDL.Cfg("NavTurnDistance")) or 900)
            if near and p.announced ~= p.current then
                p.announced = p.current
                surface.PlaySound("buttons/blip1.wav")
            end
            local text = NAV_TEXT[turn.kind] or NAV_TEXT.straight
            local sub = turn.kind == "finish" and ("Fin du parcours dans " .. dist .. " m")
                or ("Au point " .. p.current .. ", dans " .. dist .. " m")
            surface.SetFont("PulseDL.18b")
            local tw = surface.GetTextSize(text)
            surface.SetFont("PulseDL.14")
            tw = math.max(tw, (surface.GetTextSize(sub)))
            local bh = S(56)
            local bw = bh + S(14) + tw + S(20)
            local bx, by = (ScrW() - bw) / 2, y + h + S(8)
            local boxCol = turn.kind == "finish" and UI.Col("Success") or acc
            UI.Shadow(S(10), bx, by, bw, bh, 3)
            draw.RoundedBox(S(10), bx, by, bw, bh, UI.Col("Background"))
            local pulse = near and (0.75 + 0.25 * math.abs(math.sin(RealTime() * 4))) or 1
            draw.RoundedBoxEx(S(10), bx, by, bh, bh, UI.Alpha(boxCol, near and 255 * pulse or 170), true, false, true, false)
            PulseDL.DrawTurnIcon(bx + bh / 2, by + bh / 2, S(19), turn.kind, color_white)
            draw.SimpleText(text, "PulseDL.18b", bx + bh + S(14), by + S(9), near and UI.Col("Text") or UI.Alpha(UI.Col("Text"), 200))
            draw.SimpleText(sub, "PulseDL.14", bx + bh + S(14), by + S(32), UI.Col("TextDim"))
            navY = by + bh
        end
    end

    -- Avertissement véhicule
    if not IsValid(veh) then
        draw.SimpleTextOutlined("Remontez dans le véhicule d'examen !", "PulseDL.24b", ScrW() / 2, navY + S(30), UI.Col("Warning"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
    end

    -- Flux des pénalités
    local fy = navY + S(62)
    for i = #p.feed, 1, -1 do
        if CurTime() - p.feed[i].born > 5 then table.remove(p.feed, i) end
    end
    for _, e in ipairs(p.feed) do
        local a = math.Clamp(5 - (CurTime() - e.born), 0, 1)
        surface.SetAlphaMultiplier(a)
        local txt = "-" .. (e.points or 0) .. "  " .. (e.reason or "")
        surface.SetFont("PulseDL.16b")
        local tw = surface.GetTextSize(txt) + S(30)
        draw.RoundedBox(S(8), (ScrW() - tw) / 2, fy, tw, S(32), UI.Alpha(UI.Col("Danger"), 220))
        draw.SimpleText(txt, "PulseDL.16b", ScrW() / 2, fy + S(16), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
        fy = fy + S(38)
    end

    -- Validation d'un point
    if p.cpFlash and CurTime() - p.cpFlash < 1.2 then
        local a = 1 - (CurTime() - p.cpFlash) / 1.2
        draw.SimpleTextOutlined("Point validé !", "PulseDL.28b", ScrW() / 2, ScrH() * 0.3, UI.Alpha(UI.Col("Success"), 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200 * a))
    end

    draw.SimpleText("Abandon : /exampermis ou console « pulse_dl_abandon »", "PulseDL.12", ScrW() / 2, ScrH() - S(16), UI.Alpha(UI.Col("TextDim"), 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

-- ===========================================================================
--  Résultats
-- ===========================================================================
function PulseDL.OpenPracticalResult(d)
    local passed = d.passed
    local f = PulseDL.CreateFrame(860, 640, passed and "Examen de conduite réussi !" or "Examen de conduite échoué", d.name or "", passed and "check" or "cross")

    local head = vgui.Create("DPanel", f)
    head:Dock(TOP)
    head:SetTall(S(160))
    head:DockMargin(S(24), S(16), S(24), 0)
    local anim = 0
    head.Paint = function(_, w, h)
        anim = math.Approach(anim, 1, FrameTime() * 1.2)
        local col = passed and UI.Col("Success") or UI.Col("Danger")
        draw.RoundedBox(S(12), 0, 0, w, h, UI.Col("Panel"))
        UI.Gradient(0, 0, w, h, UI.Alpha(col, 40), "right")
        local cx, cy, r = S(90), h / 2, S(56)
        UI.Arc(cx, cy, r, S(8), 1, Color(255, 255, 255, 15))
        UI.Arc(cx, cy, r, S(8), (d.rating or 0) / 100 * anim, col)
        draw.SimpleText(math.floor((d.rating or 0) * anim), "PulseDL.28b", cx, cy - S(4), UI.Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("/ 100", "PulseDL.12", cx, cy + S(18), UI.Col("TextDim"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local x = S(180)
        draw.SimpleText(d.appreciation or "", "PulseDL.24b", x, S(24), col)
        draw.SimpleText(d.reason or "", "PulseDL.16", x, S(62), UI.Col("Text"))
        draw.SimpleText(string.format("Pénalités : %d / %d   •   Points de passage : %d / %d   •   Durée : %s",
            d.total or 0, d.max or 0, d.checkpoints or 0, d.totalCheckpoints or 0, PulseDL.FormatDuration(d.duration or 0)), "PulseDL.14", x, S(92), UI.Col("TextDim"))
        local info = passed and (d.granted and "Votre permis a été délivré ! Consultez-le avec /monpermis." or "")
            or ("Nouvelle tentative possible dans " .. PulseDL.FormatDuration(d.cooldown or 0) .. ".")
        draw.SimpleText(info, "PulseDL.14b", x, S(118), passed and UI.Col("Success") or UI.Col("Warning"))
    end

    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(44))
    bar:DockMargin(S(24), S(10), S(24), S(20))
    bar.Paint = nil
    local close = PulseDL.Button(bar, "Fermer", "ghost", nil, function() f:Close() end)
    close:Dock(RIGHT)
    close:SetWide(S(140))
    if passed and d.granted then
        local card = PulseDL.Button(bar, "Voir ma carte", "success", "card", function()
            f:Close()
            PulseDL.Request("card_mine", {})
        end)
        card:Dock(RIGHT)
        card:DockMargin(0, 0, S(10), 0)
        card:SetWide(S(200))
    end

    local t = PulseDL.SectionTitle(f, "Détail des pénalités")
    t:DockMargin(S(24), S(16), S(24), S(6))
    local scroll = PulseDL.Scroll(f)
    scroll:Dock(FILL)
    scroll:DockMargin(S(24), 0, S(24), 0)
    if not d.penalties or #d.penalties == 0 then
        PulseDL.EmptyState(scroll, "Aucune pénalité : conduite exemplaire !", "check")
    else
        for _, pen in ipairs(d.penalties) do
            local row = vgui.Create("DPanel", scroll)
            row:Dock(TOP)
            row:SetTall(S(44))
            row:DockMargin(0, 0, S(8), S(6))
            row.Paint = function(_, w, h)
                draw.RoundedBox(S(8), 0, 0, w, h, UI.Col("Panel"))
                draw.SimpleText(PulseDL.FormatDuration(pen.time or 0), "PulseDL.14", S(16), h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(pen.reason or "", "PulseDL.16b", S(110), h / 2, UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("-" .. (pen.points or 0), "PulseDL.18b", w - S(16), h / 2, UI.Col("Danger"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end
end

-- ===========================================================================
--  Aperçu des parcours (administrateurs)
-- ===========================================================================
PulseDL.RoutePreview = PulseDL.RoutePreview or {}
PulseDL.ShowRoutes = PulseDL.ShowRoutes or false

local function ToolActive()
    local wep = LocalPlayer():GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return false end
    local mode = GetConVar("gmod_toolmode")
    return mode and mode:GetString() == "pulse_license_route"
end

function PulseDL.DrawRoutePreview()
    local toolOn = ToolActive()
    if not PulseDL.ShowRoutes and not toolOn then return end
    local only = toolOn and GetConVar("pulse_license_route_cat") and GetConVar("pulse_license_route_cat"):GetString() or nil
    for cat, r in pairs(PulseDL.RoutePreview) do
        if not only or only == cat then
            local col = PulseDL.CategoryColor(cat)
            render.SetColorMaterial()
            local prev = r.start and Vec(r.start) or nil
            if r.start then
                local sp = Vec(r.start)
                render.DrawSphere(sp + Vector(0, 0, 20), 24, 12, 12, Color(46, 204, 113, 180))
                local yaw = tonumber(r.start[4]) or 0
                local fwd = Angle(0, yaw, 0):Forward()
                render.DrawLine(sp + Vector(0, 0, 20), sp + Vector(0, 0, 20) + fwd * 120, Color(46, 204, 113), true)
                local a = (EyePos() - sp):Angle()
                cam.Start3D2D(sp + Vector(0, 0, 90), Angle(0, a.y + 90, 90), 0.6)
                    draw.SimpleTextOutlined("DÉPART " .. string.upper(cat), "PulseDL.3Dsmall", 0, 0, Color(46, 204, 113), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                cam.End3D2D()
            end
            if r.ret then
                local rp = Vec(r.ret)
                render.DrawSphere(rp + Vector(0, 0, 20), 18, 12, 12, Color(245, 166, 35, 180))
                local a = (EyePos() - rp):Angle()
                cam.Start3D2D(rp + Vector(0, 0, 70), Angle(0, a.y + 90, 90), 0.5)
                    draw.SimpleTextOutlined("RETOUR", "PulseDL.3Dsmall", 0, 0, Color(245, 166, 35), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                cam.End3D2D()
            end
            for i, c in ipairs(r.cps or {}) do
                local pos = Vec(c)
                if prev then render.DrawLine(prev + Vector(0, 0, 30), pos + Vector(0, 0, 30), col, true) end
                render.SetColorMaterial()
                render.DrawSphere(pos + Vector(0, 0, 30), 20, 10, 10, Color(col.r, col.g, col.b, 160))
                local a = (EyePos() - pos):Angle()
                cam.Start3D2D(pos + Vector(0, 0, 90), Angle(0, a.y + 90, 90), 0.5)
                    draw.SimpleTextOutlined(tostring(i) .. ((tonumber(c[4]) or 0) > 0 and (" (" .. c[4] .. " km/h)") or ""), "PulseDL.3Dsmall", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
                cam.End3D2D()
                prev = pos
            end
        end
    end
end

PulseDL.NetReceive("admin_routes", function(d)
    PulseDL.RoutePreview = {}
    for _, e in ipairs(d.routes or {}) do PulseDL.RoutePreview[e.cat] = e.route end
    hook.Run("PulseDL_DataUpdated", "routes")
end)

