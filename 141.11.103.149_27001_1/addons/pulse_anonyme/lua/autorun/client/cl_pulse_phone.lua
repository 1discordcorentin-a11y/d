-- oink.industries
-- lua source: addons/pulse_anonyme/lua/autorun/client/cl_pulse_phone.lua
--[[---------------------------------------------------------
    PULSE - Téléphone (CLIENT)
    Interface type iPhone XR : Contacts / Messages / Paramètres / Services
-----------------------------------------------------------]]

local PP  = PulsePhone
local cfg = PP.Config

PP.State = PP.State or { name = "iPhone", number = "", edit = "", lock = "", wall = 1, contacts = {}, convs = {}, loaded = false }
PP.ContactByID = PP.ContactByID or {}
PP.Banners = PP.Banners or {}
PP.AirdropList = {}
PP.Pending = nil
PP.Call = PP.Call or { state = "idle" }

local S = PP.State

---------------------------------------------------------
-- Fonction utilisée par le panneau vocal anonyme
-- Retourne le nom du contact si on l'a dans son répertoire, sinon nil
---------------------------------------------------------
function PP.GetDisplayName(ply)
    if not IsValid(ply) then return nil end
    return PP.ContactByID[ply:SteamID64()]
end

---------------------------------------------------------
-- Échelle / polices / couleurs
---------------------------------------------------------
local K = 1
local function u(n) return math.floor(n * K + 0.5) end

local fontCache = {}
local function F(size, weight)
    size = math.max(8, math.floor(size + 0.5))
    weight = weight or 500
    local name = "PPhone_" .. size .. "_" .. weight
    if not fontCache[name] then
        surface.CreateFont(name, { font = "Roboto", size = size, weight = weight, extended = true, antialias = true })
        fontCache[name] = true
    end
    return name
end

local C = {
    frame = Color(12, 12, 14),
    blue  = Color(10, 132, 255),
    green = Color(52, 199, 89),
    red   = Color(255, 59, 48),
    bg    = Color(242, 242, 247),
    white = Color(255, 255, 255),
    black = Color(0, 0, 0),
    grey  = Color(142, 142, 147),
    sep   = Color(209, 209, 214),
    bar   = Color(249, 249, 249),
}
local FocusCol = Color(255, 159, 10)

---------------------------------------------------------
-- Dessin : primitives
---------------------------------------------------------
-- Dessine un polygone (gère l'orientation, le 1er point reste le sommet de l'éventail)
local function Poly(pts, col)
    local area = 0
    for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        area = area + (a.x * b.y - b.x * a.y)
    end
    if area < 0 then
        local rev = { pts[1] }
        for i = #pts, 2, -1 do rev[#rev + 1] = pts[i] end
        pts = rev
    end

    -- Halo translucide autour de la forme = bords lissés (anti-crénelage)
    local n = #pts
    local cx, cy = 0, 0
    for _, p in ipairs(pts) do cx = cx + p.x cy = cy + p.y end
    cx, cy = cx / n, cy / n
    local rad = 0
    for _, p in ipairs(pts) do rad = rad + math.sqrt((p.x - cx) ^ 2 + (p.y - cy) ^ 2) end
    rad = rad / n
    if rad > 2 then
        local f = 1 + 0.9 / rad
        local halo = {}
        for i, p in ipairs(pts) do halo[i] = { x = cx + (p.x - cx) * f, y = cy + (p.y - cy) * f } end
        surface.SetDrawColor(col.r, col.g, col.b, (col.a or 255) * 0.30)
        draw.NoTexture()
        surface.DrawPoly(halo)
    end

    surface.SetDrawColor(col)
    draw.NoTexture()
    surface.DrawPoly(pts)
end

---------------------------------------------------------
-- RENDU HD / 4K
-- Les formes rondes ne sont plus des polygones crénelés : elles sont dessinées avec
-- des textures anti-crénelées haute résolution (512 px + mipmaps), générées une seule
-- fois dans data/pulse_phone/gfx/. Résultat net et lisse quelle que soit la définition
-- de l'écran (1080p, 1440p, 4K...). Sous-pixel exact (coordonnées flottantes).
--   disc = disque blanc  -> cercles, ellipses, coins arrondis
--   hole = disque inversé -> masque des coins de l'écran
--   ramp = dégradé d'opacité -> fonds d'écran sans bandes
-- Si la génération échoue, l'ancien rendu par polygones est utilisé.
---------------------------------------------------------
local GFX_DIR, GFX_VER = "pulse_phone/gfx", "v2"
local GFX = {}

local function be32(n)
    return string.char(math.floor(n / 16777216) % 256, math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
end

local CRC_T
local function Crc32(s)
    local band, bxor, rshift = bit.band, bit.bxor, bit.rshift
    if not CRC_T then
        CRC_T = {}
        for i = 0, 255 do
            local c = i
            for _ = 1, 8 do
                if band(c, 1) == 1 then c = bxor(rshift(c, 1), 0xEDB88320) else c = rshift(c, 1) end
            end
            CRC_T[i] = c
        end
    end
    local c = -1
    local byte = string.byte
    for i = 1, #s do
        c = bxor(CRC_T[band(bxor(c, byte(s, i)), 0xFF)], rshift(c, 8))
    end
    c = bxor(c, -1)
    if c < 0 then c = c + 4294967296 end
    return c
end

local function Adler32(s)
    local a, b = 1, 0
    local byte = string.byte
    for i = 1, #s do
        a = (a + byte(s, i)) % 65521
        b = (b + a) % 65521
    end
    return b * 65536 + a
end

-- PNG RGBA blanc dont l'opacité vaut alphaAt(x, y) (0-255) ; zlib en blocs "stockés"
local PIX = {}
for a = 0, 255 do PIX[a] = "\255\255\255" .. string.char(a) end

local function WritePNG(path, w, h, alphaAt)
    local rows = {}
    for y = 0, h - 1 do
        local px = { "\0" }
        for x = 0, w - 1 do px[x + 2] = PIX[alphaAt(x, y)] end
        rows[y + 1] = table.concat(px)
    end
    local raw = table.concat(rows)

    local z, pos, n = { "\120\1" }, 1, #raw
    while pos <= n do
        local len = math.min(65535, n - pos + 1)
        local last = (pos + len > n) and 1 or 0
        local nlen = 65535 - len
        z[#z + 1] = string.char(last, len % 256, math.floor(len / 256), nlen % 256, math.floor(nlen / 256))
        z[#z + 1] = string.sub(raw, pos, pos + len - 1)
        pos = pos + len
    end
    z[#z + 1] = be32(Adler32(raw))

    local function Chunk(kind, data)
        return be32(#data) .. kind .. data .. be32(Crc32(kind .. data))
    end
    local ihdr = be32(w) .. be32(h) .. string.char(8, 6, 0, 0, 0)
    file.Write(path, "\137PNG\r\n\26\n" .. Chunk("IHDR", ihdr) .. Chunk("IDAT", table.concat(z)) .. Chunk("IEND", ""))
end

-- Disque de diamètre S texels, bord anti-crénelé sur 1 texel
local function DiscAlpha(x, y, S)
    local c = S / 2
    local dx, dy = x + 0.5 - c, y + 0.5 - c
    local cov = c + 0.5 - math.sqrt(dx * dx + dy * dy)
    return math.floor(math.Clamp(cov, 0, 1) * 255 + 0.5)
end

-- Plusieurs tailles exactes, sans mipmap : on prend toujours celle qui correspond à la
-- taille affichée (réduction <= x2) => bords nets, pas de flou de mipmap.
local DISC_SIZES = { 16, 32, 64, 128, 256, 512 }

local function LoadOne(name, w, h, alphaAt)
    local path = GFX_DIR .. "/" .. name .. "_" .. GFX_VER .. ".png"
    if not file.Exists(path, "DATA") then
        local ok, err = pcall(WritePNG, path, w, h, alphaAt)
        if not ok then print("[PulsePhone] texture HD '" .. name .. "' : " .. tostring(err)) return nil end
    end
    if not file.Exists(path, "DATA") then return nil end
    local m = Material("../data/" .. path, "smooth")
    if m and not m:IsError() then return m end
end

local function LoadGfx()
    file.CreateDir("pulse_phone")
    file.CreateDir(GFX_DIR)
    local disc, hole = {}, {}
    for _, S in ipairs(DISC_SIZES) do
        disc[S] = LoadOne("disc" .. S, S, S, function(x, y) return DiscAlpha(x, y, S) end)
        hole[S] = LoadOne("hole" .. S, S, S, function(x, y) return 255 - DiscAlpha(x, y, S) end)
        if not disc[S] or not hole[S] then disc, hole = nil, nil break end
    end
    GFX.disc, GFX.hole = disc, hole
    GFX.ramp = LoadOne("ramp", 4, 256, function(_, y) return y end)
    if not GFX.disc then print("[PulsePhone] rendu HD indisponible, rendu classique utilisé") end
end
LoadGfx()

-- Texture adaptée à une forme de "px" pixels de diamètre à l'écran
local function DiscMat(kind, px)
    local list = GFX[kind]
    for _, S in ipairs(DISC_SIZES) do
        if S >= px then return list[S] end
    end
    return list[DISC_SIZES[#DISC_SIZES]]
end

-- Quadrilatère texturé en coordonnées flottantes (couleur = surface.SetDrawColor)
local function TexQuad(mat, x0, y0, x1, y1, u0, v0, u1, v1)
    surface.SetMaterial(mat)
    surface.DrawPoly({
        { x = x0, y = y0, u = u0, v = v0 },
        { x = x1, y = y0, u = u1, v = v0 },
        { x = x1, y = y1, u = u1, v = v1 },
        { x = x0, y = y1, u = u0, v = v1 },
    })
end

-- Quadrilatère plein (sans texture), orientation corrigée
local function RawQuad(a, b, c, d)
    local area = (a.x * b.y - b.x * a.y) + (b.x * c.y - c.x * b.y) + (c.x * d.y - d.x * c.y) + (d.x * a.y - a.x * d.y)
    if area < 0 then a, b, c, d = a, d, c, b end
    surface.DrawPoly({ a, b, c, d })
end

-- Anciennes versions par polygones (secours)
local function EllipsePoly(x, y, rx, ry, col)
    local seg = math.Clamp(math.floor(math.max(rx, ry) * 1.6), 28, 160)
    local pts = {}
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * 360)
        pts[#pts + 1] = { x = x + math.cos(a) * rx, y = y + math.sin(a) * ry }
    end
    Poly(pts, col)
end

local function Ellipse(x, y, rx, ry, col)
    if rx <= 0 or ry <= 0 then return end
    if not GFX.disc then return EllipsePoly(x, y, rx, ry, col) end
    surface.SetDrawColor(col)
    TexQuad(DiscMat("disc", 2 * math.max(rx, ry)), x - rx, y - ry, x + rx, y + ry, 0, 0, 1, 1)
end

local function Circle(x, y, r, col) Ellipse(x, y, r, r, col) end

-- Moitié haute d'une ellipse
local function HalfEllipse(x, y, rx, ry, col)
    if GFX.disc then
        surface.SetDrawColor(col)
        TexQuad(DiscMat("disc", 2 * math.max(rx, ry)), x - rx, y - ry, x + rx, y, 0, 0, 1, 0.5)
        return
    end
    local pts = {}
    for i = 0, 16 do
        local a = math.rad(180 + i / 16 * 180)
        pts[#pts + 1] = { x = x + math.cos(a) * rx, y = y + math.sin(a) * ry }
    end
    Poly(pts, col)
end

-- Masque d'un coin arrondi : (x, y) = le coin, corner 1=HG 2=HD 3=BD 4=BG
local function CornerMask(x, y, r, corner, col)
    if GFX.hole then
        local m = DiscMat("hole", 2 * r)
        surface.SetDrawColor(col)
        if corner == 1 then TexQuad(m, x, y, x + r, y + r, 0, 0, 0.5, 0.5)
        elseif corner == 2 then TexQuad(m, x - r, y, x, y + r, 0.5, 0, 1, 0.5)
        elseif corner == 3 then TexQuad(m, x - r, y - r, x, y, 0.5, 0.5, 1, 1)
        else TexQuad(m, x, y - r, x + r, y, 0, 0.5, 0.5, 1) end
        return
    end
    local cx = (corner == 1 or corner == 4) and x + r or x - r
    local cy = (corner == 1 or corner == 2) and y + r or y - r
    local a0 = ({ 180, 270, 0, 90 })[corner]
    local pts = { { x = x, y = y } }
    for i = 0, 12 do
        local a = math.rad(a0 + i / 12 * 90)
        pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    Poly(pts, col)
end

-- Rectangle arrondi lissé (remplace draw.RoundedBox / draw.RoundedBoxEx, mêmes paramètres)
-- Les morceaux ne se chevauchent pas : les couleurs translucides restent uniformes.
local function RBoxEx(r, x, y, w, h, col, tl, tr, bl, br)
    if w <= 0 or h <= 0 then return end
    if not GFX.disc then return draw.RoundedBoxEx(math.floor(r or 0), x, y, w, h, col, tl, tr, bl, br) end
    r = math.min(r or 0, w / 2, h / 2)
    local m = DiscMat("disc", 2 * r)
    surface.SetDrawColor(col)
    if r < 0.5 then TexQuad(m, x, y, x + w, y + h, 0.5, 0.5, 0.5, 0.5) return end

    local x1, x2, x3 = x + r, x + w - r, x + w
    local y1, y2, y3 = y + r, y + h - r, y + h
    local function Corner(round, qx0, qy0, qx1, qy1, u0, v0)
        if round then TexQuad(m, qx0, qy0, qx1, qy1, u0, v0, u0 + 0.5, v0 + 0.5)
        else TexQuad(m, qx0, qy0, qx1, qy1, 0.5, 0.5, 0.5, 0.5) end
    end
    Corner(tl, x, y, x1, y1, 0, 0)
    Corner(tr, x2, y, x3, y1, 0.5, 0)
    Corner(br, x2, y2, x3, y3, 0.5, 0.5)
    Corner(bl, x, y2, x1, y3, 0, 0.5)
    if x2 - x1 > 0.01 then
        TexQuad(m, x1, y, x2, y1, 0.5, 0.5, 0.5, 0.5)
        TexQuad(m, x1, y2, x2, y3, 0.5, 0.5, 0.5, 0.5)
    end
    if y2 - y1 > 0.01 then
        TexQuad(m, x, y1, x3, y2, 0.5, 0.5, 0.5, 0.5)
    end
end

local function RBox(r, x, y, w, h, col)
    RBoxEx(r, x, y, w, h, col, true, true, true, true)
end

-- Anneau lissé (remplace surface.DrawCircle, crénelé et d'1 px)
local ringCache = {}
local function Ring(cx, cy, r, th, col)
    th = math.max(1, th or 1)
    local seg = math.Clamp(math.floor(r * 0.9), 32, 140)
    local trig = ringCache[seg]
    if not trig then
        trig = {}
        for i = 0, seg do
            local a = i / seg * math.pi * 2
            trig[i] = { math.cos(a), math.sin(a) }
        end
        ringCache[seg] = trig
    end
    local ri, ro = math.max(0, r - th / 2), r + th / 2
    local a = col.a or 255
    draw.NoTexture()
    local bands = { { math.max(0, ri - 1), ri, a * 0.4 }, { ri, ro, a }, { ro, ro + 1, a * 0.4 } }
    for _, bd in ipairs(bands) do
        local r0, r1 = bd[1], bd[2]
        surface.SetDrawColor(col.r, col.g, col.b, bd[3])
        for i = 0, seg - 1 do
            local p, q = trig[i], trig[i + 1]
            RawQuad(
                { x = cx + p[1] * r1, y = cy + p[2] * r1 },
                { x = cx + q[1] * r1, y = cy + q[2] * r1 },
                { x = cx + q[1] * r0, y = cy + q[2] * r0 },
                { x = cx + p[1] * r0, y = cy + p[2] * r0 })
        end
    end
end

local function GradRounded(x, y, w, h, r, c1, c2)
    x, y = math.floor(x + 0.5), math.floor(y + 0.5)
    w, h = math.floor(w + 0.5), math.floor(h + 0.5)
    draw.NoTexture()
    for i = 0, h - 1 do
        local t = i / math.max(1, h - 1)
        local inset = 0
        if i < r then
            local dy = r - (i + 0.5)
            inset = r - math.sqrt(math.max(0, r * r - dy * dy))
        elseif i > h - r - 1 then
            local dy = (i - (h - r)) + 0.5
            inset = r - math.sqrt(math.max(0, r * r - dy * dy))
        end
        local R, G, B = Lerp(t, c1.r, c2.r), Lerp(t, c1.g, c2.g), Lerp(t, c1.b, c2.b)
        local ix = math.floor(inset)
        local frac = 1 - (inset - ix)
        surface.SetDrawColor(R, G, B, 255)
        surface.DrawRect(x + ix + 1, y + i, w - (ix + 1) * 2, 1)
        surface.SetDrawColor(R, G, B, 255 * frac)
        surface.DrawRect(x + ix, y + i, 1, 1)
        surface.DrawRect(x + w - ix - 1, y + i, 1, 1)
    end
end

-- Combiné téléphonique (rot = rotation en degrés)
local function Handset(cx, cy, s, col, rot)
    local r = math.rad(rot or 0)
    local cr, sr = math.cos(r), math.sin(r)
    local function P(x, y)
        return { x = cx + x * cr - y * sr, y = cy + x * sr + y * cr }
    end
    local ox, oy = s * 0.16, -s * 0.16
    local rm, th = s * 0.30, s * 0.11
    local ro, ri = rm + th / 2, rm - th / 2
    local steps = 8
    local a0, a1 = 100, 175
    for i = 0, steps - 1 do
        local aa = math.rad(a0 + (a1 - a0) * i / steps)
        local bb = math.rad(a0 + (a1 - a0) * (i + 1) / steps)
        Poly({
            P(ox + math.cos(aa) * ro, oy + math.sin(aa) * ro),
            P(ox + math.cos(bb) * ro, oy + math.sin(bb) * ro),
            P(ox + math.cos(bb) * ri, oy + math.sin(bb) * ri),
            P(ox + math.cos(aa) * ri, oy + math.sin(aa) * ri),
        }, col)
    end
    for _, a in ipairs({ a0, a1 }) do
        local ar = math.rad(a)
        local p = P(ox + math.cos(ar) * rm, oy + math.sin(ar) * rm)
        Circle(p.x, p.y, th * 1.0, col)
    end
end

local matCache = {}
local function DrawWall(x, y, w, h, wall)
    if wall.material then
        matCache[wall.material] = matCache[wall.material] or Material(wall.material, "smooth mips")
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matCache[wall.material])
        surface.DrawTexturedRect(x, y, w, h)
        return
    end

    local cols = wall.colors

    -- HD : dégradé continu au pixel près (couleur A pleine + couleur B en fondu), sans bandes
    if GFX.ramp and #cols >= 2 then
        local n = #cols - 1
        local sh = h / n
        for i = 1, n do
            local a, b = cols[i], cols[i + 1]
            local y0, y1 = y + (i - 1) * sh, y + i * sh
            draw.NoTexture()
            surface.SetDrawColor(a.r, a.g, a.b, 255)
            RawQuad({ x = x, y = y0 }, { x = x + w, y = y0 }, { x = x + w, y = y1 }, { x = x, y = y1 })
            surface.SetDrawColor(b.r, b.g, b.b, 255)
            TexQuad(GFX.ramp, x, y0, x + w, y1, 0, 0.5 / 256, 1, 255.5 / 256)
        end
        return
    end

    draw.NoTexture()
    local steps = math.Clamp(math.floor(h / 3), 72, 400)
    local sh = h / steps
    for i = 0, steps - 1 do
        local t = i / (steps - 1)
        local seg = t * (#cols - 1)
        local idx = math.min(#cols - 2, math.floor(seg))
        local f = seg - idx
        local a, b = cols[idx + 1], cols[idx + 2]
        surface.SetDrawColor(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), 255)
        surface.DrawRect(x, y + i * sh, w, math.ceil(sh) + 1)
    end
end

local function CurrentWall() return cfg.Wallpapers[S.wall] or cfg.Wallpapers[1] end

---------------------------------------------------------
-- Icônes des applications
---------------------------------------------------------
local function DrawIcon(id, x, y, s)
    local r = s * 0.225
    local cx, cy = x + s / 2, y + s / 2

    if PP.Icons[id] then PP.Icons[id](x, y, s, r) return end

    if id == "phone" then
        GradRounded(x, y, s, s, r, Color(98, 228, 112), Color(30, 176, 62))
        Handset(cx, cy, s, C.white, 0)

    elseif id == "contacts" then
        GradRounded(x, y, s, s, r, Color(205, 207, 214), Color(140, 144, 156))
        Circle(cx, y + s * 0.35, s * 0.13, C.white)
        HalfEllipse(cx, y + s * 0.80, s * 0.27, s * 0.26, C.white)

    elseif id == "messages" then
        GradRounded(x, y, s, s, r, Color(103, 230, 114), Color(36, 190, 70))
        Ellipse(cx, cy - s * 0.04, s * 0.31, s * 0.23, C.white)
        Poly({
            { x = cx - s * 0.22, y = cy + s * 0.10 },
            { x = cx - s * 0.30, y = cy + s * 0.27 },
            { x = cx - s * 0.05, y = cy + s * 0.17 },
        }, C.white)

    elseif id == "settings" then
        GradRounded(x, y, s, s, r, Color(160, 162, 170), Color(100, 102, 112))
        local gear = Color(232, 232, 238)
        for i = 0, 7 do
            local a = math.rad(i * 45)
            local dx, dy = math.cos(a), math.sin(a)
            local tx, ty = -dy, dx
            local px, py = cx + dx * s * 0.30, cy + dy * s * 0.30
            local hw, hh = s * 0.075, s * 0.085
            Poly({
                { x = px - tx * hw - dx * hh, y = py - ty * hw - dy * hh },
                { x = px + tx * hw - dx * hh, y = py + ty * hw - dy * hh },
                { x = px + tx * hw + dx * hh, y = py + ty * hw + dy * hh },
                { x = px - tx * hw + dx * hh, y = py - ty * hw + dy * hh },
            }, gear)
        end
        Circle(cx, cy, s * 0.255, gear)
        Circle(cx, cy, s * 0.10, Color(125, 128, 138))

    elseif id == "services" then
        GradRounded(x, y, s, s, r, Color(255, 105, 95), Color(210, 30, 40))
        Poly({
            { x = cx - s * 0.20, y = cy - s * 0.22 },
            { x = cx + s * 0.20, y = cy - s * 0.22 },
            { x = cx + s * 0.20, y = cy + s * 0.04 },
            { x = cx,            y = cy + s * 0.27 },
            { x = cx - s * 0.20, y = cy + s * 0.04 },
        }, C.white)
        surface.SetDrawColor(Color(220, 40, 45))
        surface.DrawRect(cx - s * 0.04, cy - s * 0.15, s * 0.08, s * 0.26)
        surface.DrawRect(cx - s * 0.13, cy - s * 0.06, s * 0.26, s * 0.08)
    end
end

---------------------------------------------------------
-- Texte utilitaires
---------------------------------------------------------
local function Initials(name)
    local out = ""
    local n = 0
    for word in string.gmatch(name or "", "%S+") do
        local ch = string.match(word, utf8.charpattern)
        if ch then out = out .. string.upper(ch) n = n + 1 end
        if n >= 2 then break end
    end
    return out == "" and "?" or out
end

local function Ellip(text, font, maxw)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 do
        text = string.sub(text, 1, (utf8.offset(text, -1) or 2) - 1)
        if surface.GetTextSize(text .. "…") <= maxw then break end
    end
    return text .. "…"
end

local function Wrap(text, font, maxw)
    surface.SetFont(font)
    local lines, line = {}, ""
    for word in string.gmatch(text, "%S+") do
        local try = (line == "") and word or (line .. " " .. word)
        if surface.GetTextSize(try) <= maxw then
            line = try
        else
            if line ~= "" then lines[#lines + 1] = line line = "" end
            if surface.GetTextSize(word) > maxw then
                local cur = ""
                for ch in string.gmatch(word, utf8.charpattern) do
                    if surface.GetTextSize(cur .. ch) > maxw and cur ~= "" then
                        lines[#lines + 1] = cur
                        cur = ch
                    else
                        cur = cur .. ch
                    end
                end
                line = cur
            else
                line = word
            end
        end
    end
    if line ~= "" then lines[#lines + 1] = line end
    if #lines == 0 then lines[1] = "" end
    return lines
end

local function Digits(s) return (string.gsub(s or "", "%D", "")) end

-- Bruitages : sons synthétisés (cl_pulse_phone_apps.lua), sinon son GMod de secours
function PP.Snd(name, fallback)
    if PP.PlaySynth and PP.PlaySynth(name) then return end
    if fallback then surface.PlaySound(fallback) end
end

PP.Apps = {}
PP.Icons = PP.Icons or {}

---------------------------------------------------------
-- Notifications (bannières)
---------------------------------------------------------
function PP.Notify(title, text, kind)
    PP.Banners[#PP.Banners + 1] = { title = title, text = text, kind = kind or "messages", t = CurTime() }
    while #PP.Banners > 3 do table.remove(PP.Banners, 1) end
    PP.Snd("notif", "friends/message.wav")
end

local function DrawBanners(cx, y, unit)
    local now = CurTime()
    for i = #PP.Banners, 1, -1 do
        if now - PP.Banners[i].t > 4.5 then table.remove(PP.Banners, i) end
    end

    for _, b in ipairs(PP.Banners) do
        local age = now - b.t
        local a = 1
        if age < 0.25 then a = age / 0.25 elseif age > 4 then a = math.max(0, (4.5 - age) / 0.5) end

        local w, h = 380 * unit, 64 * unit
        local x = cx - w / 2
        local yy = y - (1 - math.min(age / 0.25, 1)) * 18 * unit

        surface.SetAlphaMultiplier(a)
        RBox(16 * unit, x, yy, w, h, Color(36, 36, 40, 240))
        DrawIcon(b.kind, x + 12 * unit, yy + 12 * unit, 40 * unit)
        local fb, fm = F(15 * unit, 700), F(14 * unit, 400)
        draw.SimpleText(Ellip(b.title, fb, w - 80 * unit), fb, x + 62 * unit, yy + 22 * unit, C.white, 0, 1)
        draw.SimpleText(Ellip(b.text, fm, w - 80 * unit), fm, x + 62 * unit, yy + 43 * unit, Color(190, 190, 196), 0, 1)
        surface.SetAlphaMultiplier(1)

        y = y + h + 8 * unit
    end
end

hook.Add("HUDPaint", "PulsePhone_Banners", function()
    if (IsValid(PP.Root) and (PP.ScreenOn or 0) > 0.05) or #PP.Banners == 0 then return end
    local sc = math.Clamp(ScrH() / 1080, 0.7, 4) -- 4K = x2 (avant : bloqué à x1.5)
    DrawBanners(ScrW() / 2, 16 * sc, sc)
end)

---------------------------------------------------------
-- Widgets (positions en unités logiques iPhone XR : 414 x 896)
---------------------------------------------------------
local function Text(parent, txt, x, y, w, h, size, col, weight, ax)
    local p = vgui.Create("DPanel", parent)
    p:SetPos(u(x), u(y))
    p:SetSize(u(w), u(h))
    p:SetMouseInputEnabled(false)
    p.Paint = function(_, pw, ph)
        local t = isfunction(txt) and txt() or txt
        local font = F(u(size), weight)
        local tx = (ax == TEXT_ALIGN_CENTER) and pw / 2 or (ax == TEXT_ALIGN_RIGHT) and pw or 0
        draw.SimpleText(Ellip(t, font, pw), font, tx, ph / 2, col, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return p
end

local function Btn(parent, x, y, w, h, paint, click)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.PPFocus = true
    b:SetPos(u(x), u(y))
    b:SetSize(u(w), u(h))
    b.Paint = paint
    b.DoClick = click
    return b
end

local function ListButton(parent, y, text, col, click)
    return Btn(parent, 16, y, 382, 48, function(s, w, h)
        RBox(u(12), 0, 0, w, h, s:IsDown() and Color(222, 222, 228) or C.white)
        draw.SimpleText(text, F(u(17)), w / 2, h / 2, col, 1, 1)
    end, click)
end

local function Entry(parent, x, y, w, h, placeholder, maxlen, digits, bg)
    local wrap = vgui.Create("DPanel", parent)
    wrap:SetPos(u(x), u(y))
    wrap:SetSize(u(w), u(h))
    wrap.Paint = function(_, pw, ph)
        if bg ~= false then RBox(u(10), 0, 0, pw, ph, bg or C.white) end
    end

    local e = vgui.Create("DTextEntry", wrap)
    e:SetPos(u(10), 0)
    e:SetSize(u(w - 20), u(h))
    e:SetFont(F(u(17)))
    e:SetDrawLanguageID(false)
    e:SetMouseInputEnabled(false)
    e:SetKeyboardInputEnabled(false)
    e.PPFocus, e.PPMax, e.PPDigits, e.PPHint, e.PPIsEntry = true, maxlen, digits, placeholder, true
    e.Paint = function(s, pw, ph)
        if s:GetText() == "" and placeholder then
            draw.SimpleText(placeholder, F(u(17)), u(3), ph / 2, Color(170, 170, 176), 0, 1)
        end
        s:DrawTextEntryText(C.black, C.blue, C.black)
    end
    e.AllowInput = function(s, ch)
        if digits and not string.match(ch, "[%d%-]") then return true end
        return (utf8.len(s:GetText()) or 0) >= maxlen
    end
    return e, wrap
end

local function Scroll(parent, x, y, w, h)
    local sp = vgui.Create("DScrollPanel", parent)
    sp:SetPos(u(x), u(y))
    sp:SetSize(u(w), u(h))
    local vbar = sp:GetVBar()
    vbar:SetWide(u(4))
    vbar.Paint = function() end
    vbar.btnUp.Paint = function() end
    vbar.btnDown.Paint = function() end
    vbar.btnGrip.Paint = function(_, bw, bh) RBox(u(2), 0, 0, bw, bh, Color(0, 0, 0, 70)) end
    return sp
end

local function NavBar(parent, title, backText, onBack)
    local bar = vgui.Create("DPanel", parent)
    bar:SetPos(0, 0)
    bar:SetSize(u(414), u(92))
    bar.Paint = function(_, w, h)
        surface.SetDrawColor(C.bar)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(C.sep)
        surface.DrawRect(0, h - 1, w, 1)
        local t = isfunction(title) and title() or title
        local f = F(u(17), 700)
        draw.SimpleText(Ellip(t, f, u(210)), f, w / 2, u(68), C.black, 1, 1)
    end

    if backText then
        Btn(parent, 6, 48, 130, 40, function(s, w, h)
            draw.SimpleText("‹", F(u(34), 400), u(6), h / 2 - u(2), s:IsDown() and Color(10, 132, 255, 140) or C.blue, 0, 1)
            draw.SimpleText(backText, F(u(17)), u(22), h / 2, s:IsDown() and Color(10, 132, 255, 140) or C.blue, 0, 1)
        end, onBack)
    end
    return bar
end

local function LargeTitle(parent, title)
    Text(parent, title, 18, 50, 260, 46, 32, C.black, 700)
end

local function PlusPaint(s, w, h)
    local col = s:IsDown() and Color(10, 132, 255, 140) or C.blue
    surface.SetDrawColor(col)
    surface.DrawRect(w / 2 - u(10), h / 2 - u(1.5), u(20), u(3))
    surface.DrawRect(w / 2 - u(1.5), h / 2 - u(10), u(3), u(20))
end

---------------------------------------------------------
-- Navigation / écrans (déclarés à l'avance)
---------------------------------------------------------
local BuildHome, BuildContacts, BuildContactDetail, BuildAddContact, BuildAirdrop
local BuildMessages, BuildNewMessage, BuildConversation, BuildSettings, BuildPhone, BuildCall

local function FindContact(sid)
    for _, c in ipairs(S.contacts) do
        if c.sid == sid then return c end
    end
end

local function SendStrings(name, ...)
    net.Start(name)
    for _, v in ipairs({ ... }) do net.WriteString(v) end
    net.SendToServer()
end

local function RequestConv(sid) SendStrings("PulsePhone_GetConv", sid) end

local function StartCall(sid, number)
    SendStrings("PulsePhone_CallStart", sid or "", number or "")
end

local function DoServices()
    timer.Simple(0.05, function()
        RunConsoleCommand("say", cfg.ServiceCommand)
    end)
end

local function TimeLabel(ts)
    if os.date("%Y%m%d", ts) == os.date("%Y%m%d") then return os.date("%H:%M", ts) end
    return os.date("%d/%m", ts)
end

local function UnreadTotal()
    local n = 0
    for _, c in ipairs(S.convs) do n = n + (c.unread or 0) end
    return n
end

---------------------------------------------------------
-- ÉCRAN D'ACCUEIL
---------------------------------------------------------
local FR_DAYS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local FR_MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

local function FrDate()
    local t = os.date("*t")
    return FR_DAYS[t.wday] .. " " .. t.day .. " " .. FR_MONTHS[t.month]
end

local function AppPaint(id, label)
    return function(s, w, h)
        local f = PP.Focus == s
        if f then RBox(u(20), 0, 0, w, h, Color(255, 255, 255, 60)) end
        local sz = u(60) * (f and 1.12 or 1)
        local ix = (w - sz) / 2
        local iy = label and (u(10) + (u(60) - sz) / 2) or (h - sz) / 2
        DrawIcon(id, ix, iy, sz)

        if label then
            local fnt = F(u(11), 500)
            draw.SimpleText(label, fnt, w / 2 + 1, u(82) + 1, Color(0, 0, 0, 130), 1, 1)
            draw.SimpleText(label, fnt, w / 2, u(82), C.white, 1, 1)
        end

        if id == "messages" then
            local n = UnreadTotal()
            if n > 0 then
                local bx, by = ix + sz - u(4), iy + u(2)
                Circle(bx, by, u(10), C.red)
                draw.SimpleText(n > 99 and "99+" or tostring(n), F(u(12), 700), bx, by, C.white, 1, 1)
            end
        end
    end
end

PP.Apps[#PP.Apps + 1] = { id = "services", label = "Services", fn = function() DoServices() end }

BuildHome = function(c, scr)
    c.Bg = nil
    scr.StatusCol = C.white

    -- Widget horloge
    local wg = vgui.Create("DPanel", c)
    wg:SetPos(u(16), u(58))
    wg:SetSize(u(382), u(170))
    wg:SetMouseInputEnabled(false)
    wg.Paint = function(_, w, h)
        RBox(u(26), 0, 0, w, h, Color(0, 0, 0, 70))
        draw.SimpleText(os.date("%H:%M"), F(u(72), 700), w / 2, u(66), C.white, 1, 1)
        draw.SimpleText(FrDate(), F(u(17), 500), w / 2, u(120), Color(235, 235, 240), 1, 1)
        if S.number ~= "" then
            draw.SimpleText("Mon numéro  " .. S.number, F(u(13), 500), w / 2, u(148), Color(215, 215, 222), 1, 1)
        end
    end

    -- Applications (grille)
    for i, app in ipairs(PP.Apps) do
        local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
        local b = Btn(c, 14 + col * 96.5, 250 + row * 104, 96.5, 96, AppPaint(app.id, app.label), function() app.fn(scr) end)
        b.PPNoOutline = true
    end

    -- Dock
    local dock = vgui.Create("DPanel", c)
    dock:SetPos(u(14), u(770))
    dock:SetSize(u(386), u(100))
    dock:SetMouseInputEnabled(false)
    dock.Paint = function(_, w, h)
        RBox(u(32), 0, 0, w, h, Color(255, 255, 255, 55))
    end

    local dockApps = {
        { id = "phone",    fn = function() scr:Go(BuildPhone) end, default = true },
        { id = "contacts", fn = function() scr:Go(BuildContacts) end },
        { id = "messages", fn = function() scr:Go(BuildMessages) end },
        { id = "settings", fn = function() scr:Go(BuildSettings) end },
    }
    for i, app in ipairs(dockApps) do
        local x = 14 + (i - 1) * 96.5 + (96.5 - 76) / 2
        local btn = Btn(c, x, 782, 76, 76, AppPaint(app.id, nil), app.fn)
        btn.PPNoOutline = true
        if app.default then btn.PPDefault = true end
    end

    c.OnSync = function() end -- le badge et le numéro se lisent dynamiquement
end

---------------------------------------------------------
-- CONTACTS
---------------------------------------------------------
BuildContacts = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    LargeTitle(c, "Contacts")

    -- AirDrop
    Btn(c, 318, 52, 44, 44, function(s, w, h)
        local col = s:IsDown() and Color(10, 132, 255, 140) or C.blue
        Circle(w / 2, h / 2, u(13), col)
        Circle(w / 2, h / 2, u(11), C.bg)
        Circle(w / 2, h / 2, u(8), col)
        Circle(w / 2, h / 2, u(6), C.bg)
        Circle(w / 2, h / 2, u(3), col)
    end, function() scr:Go(BuildAirdrop) end)

    -- Ajouter
    Btn(c, 362, 52, 44, 44, PlusPaint, function() scr:Go(BuildAddContact) end)

    local sp = Scroll(c, 0, 104, 414, 896 - 104 - 34)

    if #S.contacts == 0 then
        Text(c, "Aucun contact", 0, 300, 414, 30, 20, C.grey, 600, TEXT_ALIGN_CENTER)
        Text(c, "Utilisez AirDrop pour recevoir un contact.", 0, 332, 414, 24, 14, C.grey, 400, TEXT_ALIGN_CENTER)
    end

    for _, ct in ipairs(S.contacts) do
        local row = sp:Add("DButton")
        row:SetText("")
        row.PPFocus = true
        row:Dock(TOP)
        row:SetTall(u(64))
        row.Paint = function(s, w, h)
            surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
            surface.DrawRect(0, 0, w, h)
            Circle(u(40), h / 2, u(22), Color(190, 192, 200))
            draw.SimpleText(Initials(ct.name), F(u(15), 700), u(40), h / 2, C.white, 1, 1)
            local fn = F(u(17), 600)
            draw.SimpleText(Ellip(ct.name, fn, w - u(90)), fn, u(76), h / 2 - u(11), C.black, 0, 1)
            draw.SimpleText(ct.number, F(u(13)), u(76), h / 2 + u(12), C.grey, 0, 1)
            surface.SetDrawColor(C.sep)
            surface.DrawRect(u(76), h - 1, w - u(76), 1)
        end
        row.DoClick = function() scr:Go(BuildContactDetail, ct) end
    end

    c.OnSync = function() scr:Go(BuildContacts) end
end

BuildContactDetail = function(c, scr, ct)
    c.Bg = C.bg
    scr.StatusCol = C.black
    NavBar(c, "", "Contacts", function() scr:Go(BuildContacts) end)

    local av = vgui.Create("DPanel", c)
    av:SetPos(0, u(104))
    av:SetSize(u(414), u(110))
    av:SetMouseInputEnabled(false)
    av.Paint = function(_, w, h)
        Circle(w / 2, u(48), u(46), Color(190, 192, 200))
        draw.SimpleText(Initials(ct.name), F(u(32), 700), w / 2, u(48), C.white, 1, 1)
    end

    local e = Entry(c, 16, 224, 382, 48, "Nom Prénom", cfg.MaxNameLength)
    e:SetText(ct.name)

    Text(c, ct.number, 0, 280, 414, 28, 18, C.grey, 500, TEXT_ALIGN_CENTER)

    ListButton(c, 328, "Appeler", C.green, function()
        StartCall(ct.sid, ct.number)
    end)
    ListButton(c, 384, "Envoyer un message", C.blue, function()
        scr:Go(BuildConversation, { sid = ct.sid, number = ct.number })
    end)
    ListButton(c, 440, "Enregistrer le nom", C.blue, function()
        SendStrings("PulsePhone_RenameContact", ct.sid, e:GetText())
    end)
    ListButton(c, 496, "Supprimer le contact", C.red, function()
        SendStrings("PulsePhone_DelContact", ct.sid)
        scr:Go(BuildContacts)
    end)

    c.OnSync = function()
        if not FindContact(ct.sid) then scr:Go(BuildContacts) end
    end
end

BuildAddContact = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    NavBar(c, "Nouveau contact", "Annuler", function() scr:Go(BuildContacts) end)

    Text(c, "NOM PRÉNOM", 30, 108, 300, 24, 13, C.grey, 500)
    local eName = Entry(c, 16, 134, 382, 48, "Nom Prénom", cfg.MaxNameLength)

    Text(c, "NUMÉRO", 30, 198, 300, 24, 13, C.grey, 500)
    local eNum = Entry(c, 16, 224, 382, 48, cfg.NumberPrefix .. "-0000-000", 14, true)

    ListButton(c, 296, "Ajouter", C.blue, function()
        if Digits(eNum:GetText()) == "" then
            PP.Notify("Contacts", "Entre un numéro.", "contacts")
            return
        end
        SendStrings("PulsePhone_AddContact", eNum:GetText(), eName:GetText())
        scr:Go(BuildContacts)
    end)
end

BuildAirdrop = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    NavBar(c, "AirDrop", "Contacts", function() scr:Go(BuildContacts) end)

    local radar = vgui.Create("DPanel", c)
    radar:SetPos(0, u(100))
    radar:SetSize(u(414), u(230))
    radar:SetMouseInputEnabled(false)
    radar.Paint = function(_, w, h)
        local cx, cy = w / 2, h / 2
        for i = 0, 2 do
            local t = (CurTime() * 0.45 + i / 3) % 1
            local rr = u(24) + t * u(100)
            local a = (1 - t) * 160
            Ring(cx, cy, rr + 0.5, math.max(2, u(2)), Color(10, 132, 255, a))
        end
        Circle(cx, cy, u(26), C.blue)
        Circle(cx, cy, u(18), C.white)
        Circle(cx, cy, u(12), C.blue)
        Circle(cx, cy, u(6), C.white)
    end

    Text(c, "Personnes à proximité", 0, 338, 414, 26, 17, C.black, 700, TEXT_ALIGN_CENTER)

    local sp = Scroll(c, 0, 372, 414, 896 - 372 - 34)

    local function Fill()
        sp:Clear()
        if #PP.AirdropList == 0 then
            local row = sp:Add("DPanel")
            row:Dock(TOP)
            row:SetTall(u(60))
            row.Paint = function(_, w, h)
                draw.SimpleText("Recherche en cours...", F(u(15)), w / 2, h / 2, C.grey, 1, 1)
            end
            return
        end

        for _, p in ipairs(PP.AirdropList) do
            local row = sp:Add("DButton")
            row:SetText("")
        row.PPFocus = true
            row:Dock(TOP)
            row:SetTall(u(64))
            row.Paint = function(s, w, h)
                surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
                surface.DrawRect(0, 0, w, h)
                Circle(u(40), h / 2, u(22), C.blue)
                Circle(u(40), h / 2, u(13), C.white)
                Circle(u(40), h / 2, u(8), C.blue)
                local fn = F(u(17), 600)
                draw.SimpleText(Ellip(p.name, fn, w - u(90)), fn, u(76), h / 2 - u(10), C.black, 0, 1)
                draw.SimpleText("Appuyer pour envoyer ma carte", F(u(13)), u(76), h / 2 + u(12), C.grey, 0, 1)
                surface.SetDrawColor(C.sep)
                surface.DrawRect(u(76), h - 1, w - u(76), 1)
            end
            row.DoClick = function()
                net.Start("PulsePhone_AirdropSend")
                net.WriteUInt(p.uid, 16)
                net.SendToServer()
            end
        end
    end

    PP.AirdropList = {}
    Fill()

    c.OnAirdropList = Fill
    c.Think = function(s)
        if CurTime() >= (s.NextScan or 0) then
            s.NextScan = CurTime() + 1.5
            net.Start("PulsePhone_AirdropScan")
            net.SendToServer()
        end
    end
end

---------------------------------------------------------
-- TÉLÉPHONE (clavier) + ÉCRAN D'APPEL
---------------------------------------------------------
local KEYPAD = {
    { "1", "" },     { "2", "ABC" },  { "3", "DEF" },
    { "4", "GHI" },  { "5", "JKL" },  { "6", "MNO" },
    { "7", "PQRS" }, { "8", "TUV" },  { "9", "WXYZ" },
}

local function RoundBtn(parent, cx, cy, r, paintFn, click)
    local b = Btn(parent, cx - r, cy - r, r * 2, r * 2, function(s, w, h)
        local f = PP.Focus == s
        local down = s:IsDown() or (s.PPFlash or 0) > RealTime()
        if f then Circle(w / 2, h / 2, w / 2, FocusCol) end
        paintFn(s, w, h, down, f)
    end, click)
    b.PPNoOutline = true
    return b
end

BuildPhone = function(c, scr)
    c.Bg = C.white
    scr.StatusCol = C.black

    local pre = #cfg.NumberPrefix
    local maxd = pre + cfg.EditableDigits + cfg.LockedDigits
    local num = ""

    local function Fmt(d)
        local a = string.sub(d, 1, pre)
        local b = string.sub(d, pre + 1, pre + cfg.EditableDigits)
        local e = string.sub(d, pre + cfg.EditableDigits + 1)
        local out = a
        if b ~= "" then out = out .. "-" .. b end
        if e ~= "" then out = out .. "-" .. e end
        return out
    end

    local function AddDigit(d) if #num < maxd then num = num .. d PP.Snd("dtmf" .. d) end end
    local function DelDigit() num = string.sub(num, 1, -2) end

    PP.DigitHandler = { add = AddDigit, del = DelDigit, empty = function() return num == "" end }

    Text(c, function() return Fmt(num) end, 0, 98, 414, 56, 34, C.black, 400, TEXT_ALIGN_CENTER)
    Text(c, function()
        return num == "" and "Entrez un numéro" or ""
    end, 0, 150, 414, 24, 14, C.grey, 400, TEXT_ALIGN_CENTER)

    local R = 39
    for i, k in ipairs(KEYPAD) do
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        local d, letters = k[1], k[2]
        RoundBtn(c, 107 + col * 100, 236 + row * 90, R, function(s, w, h, down)
            Circle(w / 2, h / 2, w / 2 - u(3), down and Color(200, 200, 206) or Color(232, 232, 238))
            draw.SimpleText(d, F(u(34), 400), w / 2, h / 2 - (letters ~= "" and u(5) or 0), C.black, 1, 1)
            if letters ~= "" then draw.SimpleText(letters, F(u(10), 700), w / 2, h / 2 + u(21), C.black, 1, 1) end
        end, function() AddDigit(d) end)
    end

    RoundBtn(c, 207, 236 + 3 * 90, R, function(s, w, h, down)
        Circle(w / 2, h / 2, w / 2 - u(3), down and Color(200, 200, 206) or Color(232, 232, 238))
        draw.SimpleText("0", F(u(34), 400), w / 2, h / 2 - u(5), C.black, 1, 1)
        draw.SimpleText("+", F(u(14), 700), w / 2, h / 2 + u(21), C.black, 1, 1)
    end, function() AddDigit("0") end)

    -- Appeler
    local call = RoundBtn(c, 207, 236 + 4 * 90 + 6, R, function(s, w, h, down)
        Circle(w / 2, h / 2, w / 2 - u(3), down and Color(40, 160, 70) or C.green)
        Handset(w / 2, h / 2, u(56), C.white, 0)
    end, function()
        if num == "" then
            PP.Notify("Téléphone", "Entrez un numéro.", "phone")
            return
        end
        StartCall("", num)
    end)
    call.PPDefault = true

    -- Effacer
    RoundBtn(c, 307, 236 + 4 * 90 + 6, 30, function(s, w, h, down)
        local col = down and Color(150, 150, 156) or C.grey
        draw.SimpleText("⌫", F(u(30), 400), w / 2, h / 2, col, 1, 1)
    end, DelDigit)

    c.OnSync = function() end
end

BuildCall = function(c, scr)
    c.Bg = nil
    scr.StatusCol = C.white

    local cc = PP.Call

    local dim = vgui.Create("DPanel", c)
    dim:SetSize(u(414), u(896))
    dim:SetMouseInputEnabled(false)
    dim.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 165)
        surface.DrawRect(0, 0, w, h)
    end

    local function Name()
        return PP.ContactByID[cc.sid] or ((cc.number and cc.number ~= "") and cc.number or "Inconnu")
    end

    local function Status()
        if cc.state == "in" then return "appel entrant" end
        if cc.state == "out" then return "appel en cours…" end
        local t = math.max(0, math.floor(CurTime() - (cc.t0 or CurTime())))
        return string.format("%02d:%02d", math.floor(t / 60), t % 60)
    end

    local face = vgui.Create("DPanel", c)
    face:SetPos(0, u(90))
    face:SetSize(u(414), u(300))
    face:SetMouseInputEnabled(false)
    face.Paint = function(_, w, h)
        Circle(w / 2, u(66), u(58), Color(150, 152, 162))
        draw.SimpleText(Initials(Name()), F(u(40), 700), w / 2, u(66), C.white, 1, 1)
        local fn = F(u(34), 700)
        draw.SimpleText(Ellip(Name(), fn, w - u(40)), fn, w / 2, u(158), C.white, 1, 1)
        draw.SimpleText(Status(), F(u(19), 400), w / 2, u(200), Color(225, 225, 230), 1, 1)
        if PP.ContactByID[cc.sid] and cc.number and cc.number ~= "" then
            draw.SimpleText(cc.number, F(u(14), 400), w / 2, u(232), Color(190, 190, 198), 1, 1)
        end
    end

    local function CallBtn(x, col, label, rot, click)
        local b = Btn(c, x, 688, 100, 124, function(s, w, h)
            local f = PP.Focus == s
            if f then Circle(w / 2, u(42), u(46), FocusCol) end
            Circle(w / 2, u(42), u(41), col)
            Handset(w / 2, u(42), u(48), C.white, rot)
            draw.SimpleText(label, F(u(14), 500), w / 2, u(104), C.white, 1, 1)
        end, click)
        b.PPNoOutline = true
        return b
    end

    local function Answer(accept)
        net.Start("PulsePhone_CallAnswer")
        net.WriteBool(accept)
        net.SendToServer()
    end

    if cc.state == "in" then
        CallBtn(50, C.red, "Refuser", -45, function() Answer(false) end)
        local ok = CallBtn(264, C.green, "Accepter", 0, function() Answer(true) end)
        ok.PPDefault = true
    else
        local b = CallBtn(157, C.red, "Raccrocher", -45, function()
            net.Start("PulsePhone_CallHangup")
            net.SendToServer()
        end)
        b.PPDefault = true
    end

    c.OnSync = function() end
end

---------------------------------------------------------
-- MESSAGES
---------------------------------------------------------
BuildMessages = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    LargeTitle(c, "Messages")

    Btn(c, 362, 52, 44, 44, PlusPaint, function() scr:Go(BuildNewMessage) end)

    local sp = Scroll(c, 0, 104, 414, 896 - 104 - 34)

    if #S.convs == 0 then
        Text(c, "Aucune conversation", 0, 300, 414, 30, 20, C.grey, 600, TEXT_ALIGN_CENTER)
    end

    for _, cv in ipairs(S.convs) do
        local row = sp:Add("DButton")
        row:SetText("")
        row.PPFocus = true
        row:Dock(TOP)
        row:SetTall(u(70))
        row.Paint = function(s, w, h)
            surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
            surface.DrawRect(0, 0, w, h)

            local name = PP.ContactByID[cv.sid] or cv.number
            if cv.unread and cv.unread > 0 then Circle(u(14), h / 2, u(5), C.blue) end
            Circle(u(52), h / 2, u(24), Color(190, 192, 200))
            draw.SimpleText(PP.ContactByID[cv.sid] and Initials(name) or "#", F(u(16), 700), u(52), h / 2, C.white, 1, 1)

            local fn = F(u(17), 600)
            draw.SimpleText(Ellip(name, fn, w - u(170)), fn, u(90), h / 2 - u(12), C.black, 0, 1)
            draw.SimpleText(TimeLabel(cv.d), F(u(13)), w - u(14), h / 2 - u(12), C.grey, 2, 1)

            local fl = F(u(14))
            draw.SimpleText(Ellip((cv.m == 1 and "Vous : " or "") .. cv.last, fl, w - u(110)), fl, u(90), h / 2 + u(12), C.grey, 0, 1)

            surface.SetDrawColor(C.sep)
            surface.DrawRect(u(90), h - 1, w - u(90), 1)
        end
        row.DoClick = function() scr:Go(BuildConversation, { sid = cv.sid, number = cv.number }) end
    end

    c.OnSync = function() scr:Go(BuildMessages) end
end

BuildNewMessage = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    NavBar(c, "Nouveau message", "Annuler", function() scr:Go(BuildMessages) end)

    Text(c, "À :", 24, 100, 40, 48, 17, C.grey, 500)
    local e = Entry(c, 56, 104, 262, 40, cfg.NumberPrefix .. "-0000-000", 14, true)

    Btn(c, 326, 104, 76, 40, function(s, w, h)
        RBox(u(10), 0, 0, w, h, s:IsDown() and Color(10, 110, 220) or C.blue)
        draw.SimpleText("OK", F(u(16), 700), w / 2, h / 2, C.white, 1, 1)
    end, function()
        local d = Digits(e:GetText())
        if d == "" then return end
        scr:Go(BuildConversation, { number = e:GetText() })
    end)

    Text(c, "CONTACTS", 30, 160, 300, 24, 13, C.grey, 500)

    local sp = Scroll(c, 0, 186, 414, 896 - 186 - 34)
    for _, ct in ipairs(S.contacts) do
        local row = sp:Add("DButton")
        row:SetText("")
        row.PPFocus = true
        row:Dock(TOP)
        row:SetTall(u(56))
        row.Paint = function(s, w, h)
            surface.SetDrawColor(s:IsDown() and Color(226, 226, 232) or C.white)
            surface.DrawRect(0, 0, w, h)
            Circle(u(36), h / 2, u(18), Color(190, 192, 200))
            draw.SimpleText(Initials(ct.name), F(u(13), 700), u(36), h / 2, C.white, 1, 1)
            local fn = F(u(16), 600)
            draw.SimpleText(Ellip(ct.name, fn, w - u(90)), fn, u(66), h / 2 - u(8), C.black, 0, 1)
            draw.SimpleText(ct.number, F(u(12)), u(66), h / 2 + u(11), C.grey, 0, 1)
            surface.SetDrawColor(C.sep)
            surface.DrawRect(u(66), h - 1, w - u(66), 1)
        end
        row.DoClick = function() scr:Go(BuildConversation, { sid = ct.sid, number = ct.number }) end
    end
end

BuildConversation = function(c, scr, target)
    c.Bg = C.white
    scr.StatusCol = C.black
    PP.CurrentConv = target
    target.list = target.list or {}

    NavBar(c, function()
        return (target.sid and PP.ContactByID[target.sid]) or target.number or "Message"
    end, "Messages", function() scr:Go(BuildMessages) end)

    local sp = Scroll(c, 0, 92, 414, 808 - 92)

    local function Rebuild()
        sp:Clear()
        local font = F(u(16))
        local lh = u(21)

        for _, m in ipairs(target.list) do
          if m.p then
            local pw, ph = u(190), u(253)
            local prow = sp:Add("DButton")
            prow:SetText("")
            prow.PPFocus = true
            prow:Dock(TOP)
            prow:SetTall(ph + u(10))
            prow.Paint = function(s, w, h)
                local x = (m.m == 1) and (w - pw - u(12)) or u(12)
                RBox(u(16), x, u(5), pw, ph, Color(205, 205, 212))
                local mat = PP.PhotoMat and PP.PhotoMat(m.p)
                if mat then
                    surface.SetDrawColor(255, 255, 255)
                    surface.SetMaterial(mat)
                    surface.DrawTexturedRect(x + u(2), u(7), pw - u(4), ph - u(4))
                else
                    draw.SimpleText("Chargement…", F(u(13)), x + pw / 2, h / 2, C.grey, 1, 1)
                end
            end
            prow.DoClick = function() PP.OpenMessagePhoto(m, target) end
          else
            local lines = Wrap(m.t, font, u(250))
            surface.SetFont(font)
            local tw = 0
            for _, l in ipairs(lines) do tw = math.max(tw, (surface.GetTextSize(l))) end
            local bw, bh = tw + u(26), #lines * lh + u(12)

            local row = sp:Add("DPanel")
            row:Dock(TOP)
            row:SetTall(bh + u(6))
            row:SetMouseInputEnabled(false)
            row.Paint = function(_, w)
                local mine = m.m == 1
                local x = mine and (w - bw - u(12)) or u(12)
                RBox(u(18), x, u(3), bw, bh, mine and C.blue or Color(233, 233, 235))
                for i, l in ipairs(lines) do
                    draw.SimpleText(l, font, x + u(13), u(3) + u(6) + (i - 1) * lh + lh / 2, mine and C.white or C.black, 0, 1)
                end
            end
          end
        end

        timer.Simple(0.05, function()
            if not IsValid(sp) then return end
            sp:InvalidateLayout(true)
            local vb = sp:GetVBar()
            vb:SetScroll(vb.CanvasSize)
        end)
    end

    -- Barre de saisie
    local bar = vgui.Create("DPanel", c)
    bar:SetPos(0, u(808))
    bar:SetSize(u(414), u(54))
    bar.Paint = function(_, w, h)
        surface.SetDrawColor(C.bar)
        surface.DrawRect(0, 0, w, h)
        surface.SetDrawColor(C.sep)
        surface.DrawRect(0, 0, w, 1)
    end

    Btn(bar, 8, 11, 34, 34, function(s, w, h)
        Circle(w / 2, h / 2, u(15), s:IsDown() and Color(150, 150, 156) or Color(190, 190, 196))
        surface.SetDrawColor(C.white)
        surface.DrawRect(w / 2 - u(1.5), h / 2 - u(7), u(3), u(14))
        surface.DrawRect(w / 2 - u(7), h / 2 - u(1.5), u(14), u(3))
    end, function() scr:Go(PP.B.PhotoPicker, target) end)

    local e, wrap = Entry(bar, 48, 8, 294, 38, "iMessage", cfg.MaxMessageLength, false, Color(235, 235, 240))
    wrap:SetPos(u(48), u(8))

    local function Send()
        local txt = string.Trim(e:GetText())
        if txt == "" then return end
        net.Start("PulsePhone_Send")
        net.WriteString(target.sid or "")
        net.WriteString(target.number or "")
        net.WriteString(txt)
        net.SendToServer()
        PP.Snd("sent")
        e:SetText("")
    end
    e.OnEnter = Send
    e.PPAutoSend, e.PPDefault = true, true

    Btn(bar, 352, 11, 34, 34, function(s, w, h)
        Circle(w / 2, h / 2, u(16), s:IsDown() and Color(10, 110, 220) or C.blue)
        -- flèche vers le haut
        surface.SetDrawColor(C.white)
        surface.DrawRect(w / 2 - u(1.5), h / 2 - u(5), u(3), u(12))
        Poly({
            { x = w / 2,        y = h / 2 - u(9) },
            { x = w / 2 + u(6), y = h / 2 - u(2) },
            { x = w / 2 - u(6), y = h / 2 - u(2) },
        }, C.white)
    end, Send)

    c.OnConv = function(data)
        local same = (target.sid and target.sid == data.sid)
            or (not target.sid and Digits(target.number) == Digits(data.number))
        if not same then return end
        target.sid = data.sid
        target.number = data.number
        target.list = data.list or {}
        Rebuild()
    end

    if target.sid then RequestConv(target.sid) end
    Rebuild()
end

---------------------------------------------------------
-- PARAMÈTRES
---------------------------------------------------------
BuildSettings = function(c, scr)
    c.Bg = C.bg
    scr.StatusCol = C.black
    LargeTitle(c, "Paramètres")

    local sp = Scroll(c, 0, 104, 414, 896 - 104 - 34)

    local function Section(title, h, foot1, foot2)
        local wrap = sp:Add("DPanel")
        wrap:Dock(TOP)
        wrap:DockMargin(u(16), 0, u(16), u(10))
        wrap:SetTall(u(28 + h + (foot1 and 40 or 0)))
        wrap.Paint = function(_, w)
            draw.SimpleText(title, F(u(13)), u(14), u(14), C.grey, 0, 1)
            RBox(u(12), 0, u(28), w, u(h), C.white)
        end
        if foot1 then Text(wrap, foot1, 14, 28 + h + 4, 354, 16, 12, C.grey, 400) end
        if foot2 then Text(wrap, foot2, 14, 28 + h + 20, 354, 16, 12, C.grey, 400) end
        return wrap
    end

    local function SmallBtn(parent, x, y, text, click)
        return Btn(parent, x, y, 88, 40, function(s, w, h)
            draw.SimpleText(text, F(u(15), 600), w / 2, h / 2, s:IsDown() and Color(10, 132, 255, 140) or C.blue, 1, 1)
        end, click)
    end

    -- Nom du téléphone
    local sName = Section("NOM DU TÉLÉPHONE", 52)
    local eName = Entry(sName, 8, 34, 270, 40, "Nom du téléphone", cfg.MaxNameLength, false, false)
    eName:SetText(S.name)
    SmallBtn(sName, 286, 34, "Enregistrer", function()
        SendStrings("PulsePhone_SetName", eName:GetText())
    end)

    -- Numéro
    local sNum = Section("NUMÉRO DE TÉLÉPHONE", 100,
        "Les " .. cfg.LockedDigits .. " derniers chiffres sont attribués automatiquement",
        "et ne peuvent pas être modifiés.")
    Text(sNum, "Mon numéro", 14, 28, 120, 48, 16, C.grey, 500)
    Text(sNum, function() return S.number end, 150, 28, 220, 48, 17, C.black, 600, TEXT_ALIGN_RIGHT)

    Text(sNum, cfg.NumberPrefix .. "-", 14, 78, 44, 48, 17, C.black, 500)
    local eNum = Entry(sNum, 52, 82, 92, 40, string.rep("0", cfg.EditableDigits), cfg.EditableDigits, true, false)
    eNum:SetText(S.edit)
    Text(sNum, function() return "-" .. S.lock end, 150, 78, 70, 48, 17, C.grey, 500)
    SmallBtn(sNum, 286, 82, "Modifier", function()
        SendStrings("PulsePhone_SetNumber", Digits(eNum:GetText()))
    end)

    -- Fond d'écran
    local rows = math.ceil(#cfg.Wallpapers / 3)
    local sWall = Section("FOND D'ÉCRAN", rows * 164 + 14)
    for i, wall in ipairs(cfg.Wallpapers) do
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        Btn(sWall, 14 + col * 122, 28 + 14 + row * 164, 108, 150, function(s, w, h)
            DrawWall(0, 0, w, h, wall)
            local f = F(u(12), 600)
            draw.SimpleText(wall.name, f, w / 2 + 1, h - u(14) + 1, Color(0, 0, 0, 140), 1, 1)
            draw.SimpleText(wall.name, f, w / 2, h - u(14), C.white, 1, 1)
            if S.wall == i then
                surface.SetDrawColor(C.blue)
                for t = 0, u(3) - 1 do surface.DrawOutlinedRect(t, t, w - t * 2, h - t * 2) end
            end
        end, function()
            S.wall = i
            net.Start("PulsePhone_SetWallpaper")
            net.WriteUInt(i, 8)
            net.SendToServer()
        end)
    end

    local pad = sp:Add("DPanel")
    pad:Dock(TOP)
    pad:SetTall(u(20))
    pad.Paint = function() end

    c.OnSync = function() end -- les valeurs affichées se lisent dynamiquement
end

---------------------------------------------------------
-- Alerte AirDrop reçue
---------------------------------------------------------
function PP.ShowAirdropAlert()
    local scr = PP.Screen
    if not IsValid(scr) or not PP.Pending then return end
    if CurTime() - PP.Pending.t > cfg.AirdropTimeout then PP.Pending = nil return end
    if IsValid(scr.Alert) then scr.Alert:Remove() end

    local dim = vgui.Create("DPanel", scr)
    dim:SetPos(0, 0)
    dim:SetSize(scr:GetSize())
    dim:SetZPos(100)
    dim.Paint = function(_, w, h)
        surface.SetDrawColor(0, 0, 0, 140)
        surface.DrawRect(0, 0, w, h)
    end
    scr.Alert = dim

    local card = vgui.Create("DPanel", dim)
    card:SetSize(u(290), u(210))
    card:SetPos((dim:GetWide() - u(290)) / 2, u(300))
    card.Paint = function(_, w, h)
        RBox(u(18), 0, 0, w, h, Color(245, 245, 247))
        draw.SimpleText("AirDrop", F(u(19), 700), w / 2, u(30), C.black, 1, 1)

        local p = PP.Pending
        if not p then return end
        local f = F(u(15))
        draw.SimpleText(Ellip("« " .. p.name .. " »", F(u(16), 600), w - u(30)), F(u(16), 600), w / 2, u(66), C.black, 1, 1)
        draw.SimpleText("souhaite partager un contact", f, w / 2, u(90), Color(90, 90, 96), 1, 1)
        draw.SimpleText(p.number, F(u(14)), w / 2, u(116), C.grey, 1, 1)
        surface.SetDrawColor(C.sep)
        surface.DrawRect(0, h - u(54), w, 1)
        surface.DrawRect(w / 2, h - u(54), 1, u(54))
    end

    local function Reply(accept)
        net.Start("PulsePhone_AirdropReply")
        net.WriteBool(accept)
        net.SendToServer()
        PP.Pending = nil
        if IsValid(dim) then dim:Remove() end
    end

    local bw = u(290) / 2
    local refuse = vgui.Create("DButton", card)
    refuse:SetText("")
    refuse.PPFocus = true
    refuse:SetPos(0, u(210 - 54))
    refuse:SetSize(bw, u(54))
    refuse.Paint = function(s, w, h)
        draw.SimpleText("Refuser", F(u(17)), w / 2, h / 2, s:IsDown() and Color(10, 132, 255, 140) or C.blue, 1, 1)
    end
    refuse.DoClick = function() Reply(false) end

    local ok = vgui.Create("DButton", card)
    ok:SetText("")
    ok.PPFocus, ok.PPDefault = true, true
    ok:SetPos(bw, u(210 - 54))
    ok:SetSize(bw, u(54))
    ok.Paint = function(s, w, h)
        draw.SimpleText("Accepter", F(u(17), 700), w / 2, h / 2, s:IsDown() and Color(10, 132, 255, 140) or C.blue, 1, 1)
    end
    ok.DoClick = function() Reply(true) end
end

---------------------------------------------------------
-- Navigation au clavier (flèches) : le joueur continue de marcher
---------------------------------------------------------
local function Collect(panel, out)
    for _, ch in ipairs(panel:GetChildren()) do
        if IsValid(ch) and ch:IsVisible() then
            if ch.PPFocus then
                out[#out + 1] = ch
                if not ch.PPHooked then
                    ch.PPHooked = true
                    ch.PaintOver = function(s, w, h)
                        if PP.Focus ~= s or s.PPNoOutline then return end
                        if (s.PPFlash or 0) > RealTime() then
                            surface.SetDrawColor(255, 159, 10, 70)
                            surface.DrawRect(0, 0, w, h)
                        end
                        surface.SetDrawColor(FocusCol)
                        for t = 0, math.max(1, u(2)) - 1 do
                            surface.DrawOutlinedRect(t, t, w - t * 2, h - t * 2)
                        end
                    end
                end
            end
            Collect(ch, out)
        end
    end
end

local function Center(p)
    return p:LocalToScreen(p:GetWide() / 2, p:GetTall() / 2)
end

local function Focusables()
    local out = {}
    local scr = PP.Screen
    if not IsValid(scr) then return out end
    if IsValid(scr.Alert) then Collect(scr.Alert, out) else Collect(PP.Content, out) end
    local key = {}
    for _, p in ipairs(out) do
        local x, y = Center(p)
        key[p] = math.floor(y / 8) * 10000 + x
    end
    table.sort(out, function(a, b) return key[a] < key[b] end)
    return out
end

local function SetFocus(p)
    PP.Focus = p
    local par = p:GetParent()
    while IsValid(par) do
        if par.ScrollToChild then par:ScrollToChild(p) break end
        par = par:GetParent()
    end
end

local function Move(list, dir)
    local cur = PP.Focus
    if not IsValid(cur) then return end
    local cx, cy = Center(cur)
    local best, bs
    for _, p in ipairs(list) do
        if p ~= cur then
            local x, y = Center(p)
            local dx, dy = x - cx, y - cy
            local score
            if dir == "up" and dy < -2 then score = -dy + math.abs(dx) * 2
            elseif dir == "down" and dy > 2 then score = dy + math.abs(dx) * 2
            elseif dir == "left" and dx < -2 then score = -dx + math.abs(dy) * 3
            elseif dir == "right" and dx > 2 then score = dx + math.abs(dy) * 3 end
            if score and (not bs or score < bs) then best, bs = p, score end
        end
    end
    if best then SetFocus(best) end
end

-- Saisie de texte : fenêtre de saisie classique (le téléphone lui-même ne prend pas le clavier)
function PP.EditEntry(e)
    PP.Editing = true
    local function done() timer.Simple(0.25, function() PP.Editing = false end) end
    Derma_StringRequest("Téléphone", e.PPHint or "Saisir le texte", e:GetText(), function(txt)
        if e.PPDigits then txt = string.gsub(txt, "[^%d%-]", "") end
        local n = e.PPMax or 100
        if (utf8.len(txt) or #txt) > n then
            txt = string.sub(txt, 1, (utf8.offset(txt, n + 1) or (#txt + 1)) - 1)
        end
        if IsValid(e) then
            e:SetText(txt)
            if e.PPAutoSend and e.OnEnter then e:OnEnter() end
        end
        done()
    end, function() done() end, "OK", "Annuler")
end

local function Activate()
    local p = PP.Focus
    if not IsValid(p) then return end
    p.PPFlash = RealTime() + 0.12
    if p.PPIsEntry then PP.EditEntry(p)
    elseif p.DoClick then p:DoClick() end
end

local function Back()
    local scr = PP.Screen
    if not IsValid(scr) or IsValid(scr.Alert) then return end
    if PP.BackFn then PP.BackFn() return end
    local cur = scr.Current
    if cur == BuildHome or cur == BuildCall then return end
    if cur == BuildContactDetail or cur == BuildAddContact or cur == BuildAirdrop then scr:Go(BuildContacts)
    elseif cur == BuildNewMessage or cur == BuildConversation then scr:Go(BuildMessages)
    else scr:Go(BuildHome) end
end

local keyDown, nextRep = {}, {}
local function KeyEdge(key, repeatable)
    local down = input.IsKeyDown(key)
    local now = RealTime()
    local fire = false
    if down then
        if not keyDown[key] then
            fire = true
            nextRep[key] = now + 0.4
        elseif repeatable and now >= nextRep[key] then
            fire = true
            nextRep[key] = now + 0.09
        end
    end
    keyDown[key] = down
    return fire
end

hook.Add("StartChat", "PulsePhone_ChatOn", function() PP.ChatOpen = true end)
hook.Add("FinishChat", "PulsePhone_ChatOff", function() PP.ChatOpen = false end)

function PP.Interactive()
    return IsValid(PP.Root) and PP.Target == 1 and (PP.Anim or 0) > 0.6
end

local function MouseEdge(btn)
    local down = input.IsMouseDown(btn)
    local was = keyDown["m" .. btn]
    keyDown["m" .. btn] = down
    return down and not was
end

hook.Add("Think", "PulsePhone_Keys", function()
    if not IsValid(PP.Root) then return end

    local kUp, kDown = KeyEdge(KEY_UP, true), KeyEdge(KEY_DOWN, true)
    local kLeft, kRight = KeyEdge(KEY_LEFT, true), KeyEdge(KEY_RIGHT, true)
    local kEnter = KeyEdge(KEY_ENTER)
    if KeyEdge(KEY_PAD_ENTER) then kEnter = true end
    local kBack = KeyEdge(KEY_BACKSPACE)
    local kRClick = MouseEdge(MOUSE_RIGHT)

    if not PP.Interactive() then return end

    local list = Focusables()
    if not (IsValid(PP.Focus) and table.HasValue(list, PP.Focus)) then
        local first
        for _, p in ipairs(list) do
            if p.PPDefault then first = p break end
        end
        PP.Focus = first or list[1]
        if IsValid(PP.Focus) then SetFocus(PP.Focus) end
    end

    if PP.Editing or PP.ChatOpen or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end

    -- Le SEUL moyen de ranger le téléphone : clic droit
    if kRClick and not vgui.CursorVisible() then
        PP.Retract()
        return
    end

    if kUp then Move(list, "up") end
    if kDown then Move(list, "down") end
    if kLeft then Move(list, "left") end
    if kRight then Move(list, "right") end
    if kEnter then Activate() end
    if PP.ExtraKeys then PP.ExtraKeys(KeyEdge) end

    -- Clavier numérique : les chiffres du clavier composent le numéro
    local h = PP.DigitHandler
    if h then
        for d = 0, 9 do
            if KeyEdge(KEY_0 + d) then h.add(tostring(d))
            elseif KeyEdge(KEY_PAD_0 + d) then h.add(tostring(d)) end
        end
    end

    if kBack then
        if h and not h.empty() then h.del() else Back() end
    end
end)

-- Les flèches ne font pas avancer / tourner le joueur tant que le téléphone est ouvert
hook.Add("PlayerBindPress", "PulsePhone_BlockArrows", function(ply, bind)
    if not PP.Interactive() or PP.Editing then return end
    bind = string.lower(bind)
    if string.find(bind, "+forward", 1, true) and input.IsKeyDown(KEY_UP) then return true end
    if string.find(bind, "+back", 1, true) and input.IsKeyDown(KEY_DOWN) then return true end
    if (string.find(bind, "+left", 1, true) or string.find(bind, "+moveleft", 1, true)) and input.IsKeyDown(KEY_LEFT) then return true end
    if (string.find(bind, "+right", 1, true) or string.find(bind, "+moveright", 1, true)) and input.IsKeyDown(KEY_RIGHT) then return true end
    if string.find(bind, "+attack", 1, true) and (input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER)) then return true end
    if PP.DigitHandler and string.sub(bind, 1, 4) == "slot" then return true end
end)

---------------------------------------------------------
-- Téléphone en main = à moitié sorti, écran éteint ; clic = animation d'ouverture
---------------------------------------------------------
function PP.Close()
    if IsValid(PP.Root) then PP.Root:Remove() end
    PP.Root, PP.Screen, PP.Content, PP.CurrentConv, PP.Focus = nil, nil, nil, nil, nil
    PP.Anim, PP.Target, PP.Appear, PP.ScreenOn = 0, 0, 0, 0
end

-- Range le téléphone (retour en position "à moitié sorti, éteint")
function PP.Retract()
    if PP.Target == 1 then PP.Snd("lock") end
    PP.Target = 0
    PP.Focus = nil
end

-- Appelé quand le joueur clique avec le téléphone
function PP.Open()
    if not IsValid(PP.Root) then PP.Build() end
    PP.Target = 1
    PP.ShowAirdropAlert()
end

function PP.Build()
    if IsValid(PP.Root) then return end

    local sw, sh = ScrW(), ScrH()
    -- Échelle (plafond relevé pour la 4K et au-delà) : en 4K (2160p) le téléphone est rendu nativement à ~1340 px de haut
    K = math.Clamp(sh * 0.62 / 920, 0.45, 4)

    local bz = u(12)
    local scrW, scrH = u(414), u(896)
    local frameW, frameH = scrW + bz * 2, scrH + bz * 2
    local margin = math.max(12, u(24))
    local px = sw - frameW - margin
    local yOpen = sh - frameH - margin
    local yPeek = sh - math.floor(frameH * 0.40)

    PP.Anim, PP.Target, PP.Appear, PP.ScreenOn = 0, 0, 0, 0

    -- Panneau sans souris ni clavier : le joueur garde le contrôle de son personnage
    local root = vgui.Create("DPanel")
    root:SetSize(sw, sh)
    root:SetPos(0, 0)
    root:SetMouseInputEnabled(false)
    root:SetKeyboardInputEnabled(false)
    root:ParentToHUD()
    root.Paint = function() end
    PP.Root = root

    -- Cadre du téléphone
    local phone = vgui.Create("DPanel", root)
    phone:SetSize(frameW, frameH)
    phone:SetMouseInputEnabled(false)
    phone:SetPos(px, sh + u(10))
    phone.Paint = function(_, w, h)
        RBox(u(60), 0, 0, w, h, Color(78, 78, 84))
        RBox(u(57), u(2), u(2), w - u(4), h - u(4), C.frame)
    end

    local function ease(t) return -(math.cos(math.pi * t) - 1) / 2 end
    root.Think = function()
        local dt = math.min(FrameTime(), 0.1)
        PP.Appear = math.min(1, PP.Appear + dt / 0.35)
        if PP.Target == 1 then
            PP.Anim = math.min(1, PP.Anim + dt / 0.5)
        else
            PP.Anim = math.max(0, PP.Anim - dt / 0.4)
        end
        local base = Lerp(ease(PP.Appear), sh + u(10), yPeek)
        local y = Lerp(ease(PP.Anim), base, yOpen)
        phone:SetPos(px, math.floor(y + 0.5))
        PP.ScreenOn = math.Clamp((PP.Anim - 0.3) / 0.6, 0, 1)
    end

    -- Écran
    local scr = vgui.Create("DPanel", phone)
    scr:SetPos(bz, bz)
    scr:SetSize(scrW, scrH)
    scr:SetMouseInputEnabled(false)
    scr.StatusCol = C.white

    -- Coins de l'écran arrondis pour de vrai (stencil) : rien ne dépasse du cadre.
    -- Arc concentrique à l'intérieur du cadre (centre à u(59) du bord) => bordure régulière.
    local scrR = u(47)
    local maskPts = {}
    do
        local centers = { { scrR, scrR, 180 }, { scrW - scrR, scrR, 270 }, { scrW - scrR, scrH - scrR, 0 }, { scrR, scrH - scrR, 90 } }
        for _, c in ipairs(centers) do
            for i = 0, 16 do
                local a = math.rad(c[3] + i / 16 * 90)
                maskPts[#maskPts + 1] = { x = c[1] + math.cos(a) * scrR, y = c[2] + math.sin(a) * scrR }
            end
        end
    end

    scr.Paint = function()
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
        render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawPoly(maskPts)
        -- Tout le contenu de l'écran (enfants compris) ne s'affiche que dans la forme arrondie
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    end
    PP.Screen = scr

    local content = vgui.Create("DPanel", scr)
    content:SetPos(0, 0)
    content:SetSize(scrW, scrH)
    content:SetMouseInputEnabled(false)
    content.Paint = function(s, w, h)
        if s.Bg then
            surface.SetDrawColor(s.Bg)
            surface.DrawRect(0, 0, w, h)
        else
            DrawWall(0, 0, w, h, CurrentWall())
        end
    end
    PP.Content = content

    function scr:Go(builder, ...)
        content:Clear()
        content.Bg = nil
        content.OnSync, content.OnConv, content.OnAirdropList, content.Think = nil, nil, nil, nil
        PP.CurrentConv = nil
        PP.Focus = nil
        PP.DigitHandler = nil
        PP.BackFn, PP.ExtraKeys, PP.CamActive = nil, nil, false
        self.Current = builder
        builder(content, self, ...)
    end

    local DrawOverlay
    scr.PaintOver = function(s, w, h)
        local ok, err = pcall(DrawOverlay, s, w, h)
        render.SetStencilEnable(false)
        surface.SetAlphaMultiplier(1)
        if not ok then ErrorNoHalt("[PulsePhone] " .. tostring(err) .. "\n") end
    end

    DrawOverlay = function(s, w, h)
        local col = s.StatusCol
        local on = PP.ScreenOn or 0

        -- Écran éteint (fondu noir)
        if on < 1 then
            surface.SetDrawColor(6, 6, 8, 255 * (1 - on))
            surface.DrawRect(0, 0, w, h)
        end

        -- Barre d'état
        surface.SetAlphaMultiplier(on)
        draw.SimpleText(os.date("%H:%M"), F(u(15), 700), u(52), u(22), col, 1, 1)
        surface.SetDrawColor(col)
        for i = 1, 4 do
            local bh = u(3 + i * 2)
            surface.DrawRect(w - u(98) + (i - 1) * u(5), u(27) - bh, u(3), bh)
        end
        local bx = w - u(66)
        surface.DrawOutlinedRect(bx, u(16), u(22), u(11), math.max(1, u(1)))
        surface.DrawRect(bx + u(2), u(18), u(16), u(7))
        surface.DrawRect(bx + u(23), u(19), u(2), u(5))

        -- Barre d'accueil
        RBox(u(3), w / 2 - u(67), h - u(12), u(134), u(5), col)
        surface.SetAlphaMultiplier(1)

        -- Bannières
        if on > 0.05 then DrawBanners(w / 2, u(50), K) end

        -- Bord lissé des coins (dessiné dans le stencil : ne peut pas déborder du cadre) + encoche
        CornerMask(0, 0, scrR, 1, C.frame)
        CornerMask(w, 0, scrR, 2, C.frame)
        CornerMask(w, h, scrR, 3, C.frame)
        CornerMask(0, h, scrR, 4, C.frame)
        RBoxEx(u(20), w / 2 - u(104), 0, u(208), u(30), C.frame, false, false, true, true)
    end

    scr:Go(BuildHome)
end

-- Téléphone en main -> il apparaît ; rangé / mort -> il disparaît
hook.Add("Think", "PulsePhone_Hold", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local alive = lp:Alive()

    if alive and PP.IsHolding(lp) then
        PP.NotHold = nil
        if not IsValid(PP.Root) then
            PP.Build()
            -- Appel en cours / en attente : il s'affiche dès qu'on prend le téléphone
            local cs = PP.Call and PP.Call.state
            if cs == "in" or cs == "out" or cs == "active" then
                PP.Open()
                if IsValid(PP.Screen) then PP.Screen:Go(BuildCall) end
            end
        end
    elseif IsValid(PP.Root) then
        if not alive then PP.Close() return end
        PP.NotHold = PP.NotHold or CurTime()
        if CurTime() - PP.NotHold > 0.3 then
            local w = lp:GetActiveWeapon()
            print("[PulsePhone] téléphone rangé : arme en main = " .. (IsValid(w) and w:GetClass() or "aucune"))
            PP.Close()
        end
    end
end)

---------------------------------------------------------
-- Réseau
---------------------------------------------------------
local function ReadJSON()
    local len = net.ReadUInt(16)
    local raw = util.Decompress(net.ReadData(len) or "")
    return raw and util.JSONToTable(raw) or nil
end

net.Receive("PulsePhone_Sync", function()
    local d = ReadJSON()
    if not d then return end

    S.name     = d.name or "iPhone"
    S.number   = d.number or ""
    S.edit     = d.edit or ""
    S.lock     = d.lock or ""
    S.wall     = d.wall or 1
    S.contacts = d.contacts or {}
    S.convs    = d.convs or {}
    S.loaded   = true

    PP.ContactByID = {}
    for _, ct in ipairs(S.contacts) do PP.ContactByID[ct.sid] = ct.name end

    if IsValid(PP.Content) and PP.Content.OnSync then PP.Content.OnSync() end
end)

net.Receive("PulsePhone_Open", function() PP.Open() end)

net.Receive("PulsePhone_Conv", function()
    local d = ReadJSON()
    if d and IsValid(PP.Content) and PP.Content.OnConv then PP.Content.OnConv(d) end
end)

net.Receive("PulsePhone_AirdropList", function()
    local d = ReadJSON()
    PP.AirdropList = d or {}
    if IsValid(PP.Content) and PP.Content.OnAirdropList then PP.Content.OnAirdropList() end
end)

net.Receive("PulsePhone_AirdropIncoming", function()
    local sid, name, number = net.ReadString(), net.ReadString(), net.ReadString()
    PP.Pending = { from = sid, name = name, number = number, t = CurTime() }
    PP.Notify("AirDrop", name .. " souhaite partager un contact", "contacts")
    if IsValid(PP.Root) then PP.ShowAirdropAlert() end
end)

net.Receive("PulsePhone_Notify", function()
    PP.Notify(net.ReadString(), net.ReadString(), net.ReadString())
end)

net.Receive("PulsePhone_Incoming", function()
    local sid, number, text = net.ReadString(), net.ReadString(), net.ReadString()
    local name = PP.ContactByID[sid] or number
    PP.Notify(name, text, "messages")

    local cur = PP.CurrentConv
    if cur and cur.sid == sid then RequestConv(sid) end
end)

net.Receive("PulsePhone_CallState", function()
    local state, sid, number = net.ReadString(), net.ReadString(), net.ReadString()
    local c = PP.Call
    local prev = c.state
    c.state, c.sid, c.number = state, sid, number
    if state == "active" then c.t0 = CurTime() end
    PP.RingNext = 0
    if PP.StopRing then PP.StopRing() end

    if state == "idle" then
        if prev and prev ~= "idle" then PP.Snd("end") end
        if IsValid(PP.Screen) and PP.Screen.Current == BuildCall then PP.Screen:Go(BuildHome) end
        return
    end

    if state == "in" then
        local nm = PP.ContactByID[sid] or number
        PP.Notify("Appel entrant", nm, "phone")
    end

    -- Téléphone en main : on affiche l'écran d'appel
    if IsValid(PP.Root) then
        PP.Open()
        if IsValid(PP.Screen) then PP.Screen:Go(BuildCall) end
    end
end)

-- Sonnerie
hook.Add("Think", "PulsePhone_Ring", function()
    local c = PP.Call
    if not c or c.state == "idle" or c.state == "active" then return end
    if CurTime() < (PP.RingNext or 0) then return end
    if c.state == "in" then
        PP.Snd("ring", "ambient/alarms/warningbell1.wav")
        PP.RingNext = CurTime() + 4.0
    else
        PP.Snd("ringback", "buttons/blip1.wav")
        PP.RingNext = CurTime() + 5.0
    end
end)

-- Pastille d'appel quand le téléphone n'est pas ouvert
hook.Add("HUDPaint", "PulsePhone_CallHUD", function()
    local c = PP.Call
    if not c or c.state == "idle" or PP.Interactive() then return end

    local sc = math.Clamp(ScrH() / 1080, 0.7, 4)
    local nm = PP.ContactByID[c.sid] or ((c.number and c.number ~= "") and c.number or "Inconnu")
    local txt
    if c.state == "active" then
        local t = math.max(0, math.floor(CurTime() - (c.t0 or CurTime())))
        txt = string.format("En appel · %s · %02d:%02d  (/raccrocher)", nm, math.floor(t / 60), t % 60)
    elseif c.state == "in" then
        txt = "Appel entrant · " .. nm .. "  — équipez votre téléphone (ou /decrocher)"
    else
        txt = "Appel en cours · " .. nm .. "  (/raccrocher)"
    end

    local f = F(16 * sc, 600)
    surface.SetFont(f)
    local tw = surface.GetTextSize(txt)
    local w, h = tw + 44 * sc, 38 * sc
    local x, y = ScrW() / 2 - w / 2, ScrH() - 96 * sc
    RBox(h / 2, x, y, w, h, c.state == "active" and Color(52, 199, 89, 240) or Color(30, 30, 34, 240))
    draw.SimpleText(txt, f, ScrW() / 2, y + h / 2, C.white, 1, 1)
end)

-- Récupère les contacts dès l'arrivée sur le serveur (pour le nom dans le panneau vocal)
hook.Add("InitPostEntity", "PulsePhone_Init", function()
    timer.Simple(3, function()
        net.Start("PulsePhone_Request")
        net.SendToServer()
    end)
end)

---------------------------------------------------------
-- Exposition de l'UI pour cl_pulse_phone_apps.lua (Notes, Photos, Appareil photo, Calculatrice)
---------------------------------------------------------
PP.B = { Home = BuildHome, Messages = BuildMessages, Conversation = BuildConversation, Call = BuildCall }
PP.UI = {
    u = u, F = F, C = C, FocusCol = FocusCol,
    Text = Text, Btn = Btn, ListButton = ListButton, Entry = Entry, Scroll = Scroll,
    NavBar = NavBar, LargeTitle = LargeTitle, PlusPaint = PlusPaint,
    Circle = Circle, Ellipse = Ellipse, Poly = Poly, GradRounded = GradRounded,
    RBox = RBox, RBoxEx = RBoxEx, Ring = Ring,
    Wrap = Wrap, Ellip = Ellip, Initials = Initials, TimeLabel = TimeLabel,
    SendStrings = SendStrings, RequestConv = RequestConv,
}

