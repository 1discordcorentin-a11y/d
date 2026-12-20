-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/extraf4tab/cl_fancytab.lua
--[[---------------------------------------------------------------------------
    F4 DARKRP - "TABLETTE" PULSE RP  (version iPad / iPadOS)
    Emplacement : garrysmod/addons/darkrpmodification/lua/darkrp_modules/extraf4tab/cl_fancytab.lua
    (+ le fichier serveur : sv_pulsecoins.lua dans le meme dossier)

    Applications : Emplois | Marché | Identité | Staff en ligne
    Centre       : BOUTIQUE (PULSE COINS) toute seule, entre les apps et le dock
    Dock         : Discord | Site | Workshop
    Fermer : F4, Echap, clic en dehors, bouton power (en haut), ou barre du bas

    Emplois : clic sur un métier -> volet avec le skin en grand + infos + bouton "Choisir ce métier"
    Boutique : grille défilante par catégories, onglets "Boutique" / "Mon inventaire"
-----------------------------------------------------------------------------]]
if not CLIENT then return end

---------------------------------------------------------------------------
-- CONFIGURATION
---------------------------------------------------------------------------
local CFG = {
    ServerName = "PULSE",
    Suffix     = "RP",
    OSName     = "PULSE-08",
    Currency   = "$",
    CoinName   = "PULSECOINS",
    Battery    = 87,

    -- { Nom, URL, icône }   icônes dispo : discord, bag, gear, link
    Links = {
        { "Discord",  "https://discord.gg/pulserp",                                "discord" },
        { "Site",     "https://pulse-rp.tebex.store/",                               "link" },
        { "Workshop", "https://steamcommunity.com/sharedfiles/filedetails/?id=3829749648", "gear" },
    },

    -- Boutique PULSE COINS (affichage). Les prix réels sont dans sv_pulsecoins.lua !
    -- Pour créer une catégorie : écris simplement un nouveau nom dans "category".
    Shop = {
        -- ===== CIGARETTES =====
        {
            id       = "cigarette_malbo",
            category = "Cigarettes",
            name     = "Cigarette Malboro Permanent",
            class    = "weapon_ciga",
            model    = "models/props/cigarettes/cigarettebox.mdl",
            price    = 300,
            desc     = "Cigarette Permanante Malboro 'Fumé Blanche'.",
        },
        {
            id       = "cigarette_camel",
            category = "Cigarettes",
            name     = "Cigarette Camel Permanent",
            class    = "weapon_cigarette_camel",
            model    = "models/props/cigarettes/cigarettebox.mdl",
            price    = 300,
            desc     = "Cigarette Permanante Camel 'Fumé Noir'.",
        },
                {
            id       = "cigarette_elecbasic",
            category = "Cigarettes",
            name     = "Cigarette Electronique",
            class    = "weapon_vape",
            model    = "models/swamponions/vape.mdl",
            price    = 300,
            desc     = "Cigarette Permanante Electronique 'Fumé blanche'.",
        },
        {
            id       = "ballons_eau",
            category = "Armes",
            name     = "Ballons d'eau 'Sans Dégats'",
            class    = "weapon_waterballoon",
            model    = "models/maxofs2d/balloon_classic.mdl",
            price    = 500,
            desc     = "Ballons d'eau 'Sans Dégats'",
        },
        {
            id       = "freespinner",
            category = "Armes",
            name     = "HandSpinner",
            class    = "freespinner",
            model    = "models/weapons/w_fidget_spinner.mdl",
            price    = 100,
            desc     = "Ballons d'eau 'Sans Dégats'",
        },
        {
            id       = "pistoletnerf",
            category = "Armes",
            name     = "Nerf",
            class    = "weapon_jolt",
            model    = "models/weapons/w_nerf_jolt.mdl",
            price    = 1000,
            desc     = "Pistolet Nerf 'Sans Dégats'",
        },
        {
            id       = "lancepierre",
            category = "Armes",
            name     = "Lance Pierre 'Sans Dégats'",
            class    = "tf2_weapon_slingshot",
            model    = "models/weapons/c_models/slingshot.mdl",
            price    = 1000,
            desc     = "Lance Pierre 'Sans Dégats'",
        },
        
        -- ===== EXEMPLE D'UNE AUTRE CATEGORIE (à copier / modifier) =====
        -- {
        --     id       = "mon_nouvel_objet",      -- unique, identique à sv_pulsecoins.lua
        --     category = "Armes",                 -- nouvelle catégorie = créée automatiquement
        --     name     = "Mon objet",
        --     class    = "weapon_xxx",
        --     model    = "models/...mdl",
        --     price    = 500,
        --     desc     = "Description.",
        -- },
    },

    StaffGroups = { ["modojnr"] = true, ["modostg"] = true, ["respstaff"] = true, ["admin"] = true, ["superadmin"] = true },
    IsOnDuty    = function(ply) return ply:GetNWBool("SunF4_Duty", false) end,

    VipJobs = {},   -- ex: VipJobs = { ["mayor"] = true }  (clé = commande du job)
}

---------------------------------------------------------------------------
-- PALETTE (couleurs système Apple)
---------------------------------------------------------------------------
local C = {
    wall1  = Color(66, 98, 255),
    wall2  = Color(190, 84, 222),
    bg     = Color(242, 242, 247),
    card   = Color(255, 255, 255),
    sep    = Color(60, 60, 67, 45),
    label  = Color(0, 0, 0),
    sub    = Color(60, 60, 67, 215),
    gray   = Color(142, 142, 147),
    fill   = Color(118, 118, 128, 38),
    blue   = Color(0, 122, 255),
    green  = Color(52, 199, 89),
    red    = Color(255, 59, 48),
    orange = Color(255, 149, 0),
    gold1  = Color(255, 208, 64),
    gold2  = Color(255, 140, 0),
    indigo = Color(88, 86, 214),
    purple = Color(175, 82, 222),
    white  = Color(255, 255, 255),
    bezel  = Color(8, 8, 10),
}

local function Mix(c1, c2, t)
    t = math.Clamp(t, 0, 1)
    return Color(math.floor(Lerp(t, c1.r, c2.r)), math.floor(Lerp(t, c1.g, c2.g)), math.floor(Lerp(t, c1.b, c2.b)))
end

---------------------------------------------------------------------------
-- POLICES
---------------------------------------------------------------------------
local function F(n, s, w, font, italic)
    surface.CreateFont("TF4." .. n, { font = font or "Roboto", size = s, weight = w or 500, italic = italic or false, extended = true, antialias = true })
end
F("Clock", 46, 700) F("Logo", 26, 900) F("LogoS", 20, 900) F("Big", 30, 800)
F("Title", 19, 700) F("Head", 18, 700)
F("Body", 15, 400) F("BodyB", 15, 600) F("Name", 16, 700) F("Small", 13, 500) F("Label", 14, 600)
F("Tiny", 11, 700) F("Val", 24, 700) F("Btn", 15, 500)

local function T(txt, font, x, y, col, ax, ay)
    draw.SimpleText(txt, "TF4." .. font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
end

---------------------------------------------------------------------------
-- MOTEUR DE DESSIN LISSÉ (mesh + bord dégradé = anti-aliasing)
---------------------------------------------------------------------------
local SX, SY = 0, 0
local vec = Vector(0, 0, 0)

local function V(x, y, r, g, b, a, am)
    vec.x, vec.y = x + SX, y + SY
    mesh.Position(vec)
    mesh.Color(r, g, b, a * am)
    mesh.AdvanceVertex()
end

local function MeshStart(n)
    render.SetColorMaterial()
    render.CullMode(MATERIAL_CULLMODE_NONE)
    mesh.Begin(MATERIAL_TRIANGLES, n)
end
local function MeshEnd()
    mesh.End()
    render.CullMode(MATERIAL_CULLMODE_CCW)
end

-- Remplace Paint : fixe l'origine ET découpe tout ce qui dépasse
-- (le parent "IsClipPanel" le plus proche ; ClipSelf = se découpe lui-même)
local function SetP(p, fn, over)
    local key = over and "PaintOver" or "Paint"
    p[key] = function(s, w, h)
        SX, SY = s:LocalToScreen(0, 0)
        local cp = s._cp
        if cp == nil then
            cp = false
            if s.ClipSelf then
                cp = s
            else
                local par = s:GetParent()
                while IsValid(par) do
                    if par.IsClipPanel then cp = par break end
                    par = par:GetParent()
                end
            end
            s._cp = cp
        end
        if cp and IsValid(cp) then
            local x, y = cp:LocalToScreen(0, 0)
            render.SetScissorRect(x, y, x + cp:GetWide(), y + cp:GetTall(), true)
        end
        fn(s, w, h)
        if cp then render.SetScissorRect(0, 0, 0, 0, false) end
    end
end

local function RRPoints(x, y, w, h, r, seg)
    r = math.max(math.min(r, w / 2, h / 2), 1)
    seg = seg or 6
    local pts = {}
    local cs = { { x + w - r, y + r, -90 }, { x + w - r, y + h - r, 0 }, { x + r, y + h - r, 90 }, { x + r, y + r, 180 } }
    for _, c in ipairs(cs) do
        for i = 0, seg do
            local a = math.rad(c[3] + i * 90 / seg)
            pts[#pts + 1] = { x = c[1] + math.cos(a) * r, y = c[2] + math.sin(a) * r }
        end
    end
    return pts
end

local function CircPts(cx, cy, rx, ry)
    ry = ry or rx
    local n = math.Clamp(math.ceil(math.max(rx, ry) * 1.4), 18, 56)
    local pts = {}
    for i = 0, n - 1 do
        local a = math.rad(i / n * 360)
        pts[#pts + 1] = { x = cx + math.cos(a) * rx, y = cy + math.sin(a) * ry }
    end
    return pts
end

-- Polygone convexe rempli (dégradé vertical c1 -> c2) + bord adouci
local function Fill(pts, c1, c2, f)
    local n = #pts
    if n < 3 then return end
    f = f or 1.3
    local hf = f * 0.5
    local am = surface.GetAlphaMultiplier()
    local minY, maxY, cx, cy = 1e9, -1e9, 0, 0
    for i = 1, n do
        local p = pts[i]
        if p.y < minY then minY = p.y end
        if p.y > maxY then maxY = p.y end
        cx, cy = cx + p.x, cy + p.y
    end
    cx, cy = cx / n, cy / n
    local span = math.max(maxY - minY, 1)

    local ix, iy, ox, oy, cr, cg, cb, ca = {}, {}, {}, {}, {}, {}, {}, {}
    for i = 1, n do
        local a, b, c = pts[(i - 2) % n + 1], pts[i], pts[i % n + 1]
        local d1x, d1y, d2x, d2y = b.x - a.x, b.y - a.y, c.x - b.x, c.y - b.y
        local l1 = math.sqrt(d1x * d1x + d1y * d1y) + 1e-6
        local l2 = math.sqrt(d2x * d2x + d2y * d2y) + 1e-6
        local nx, ny = d1y / l1 + d2y / l2, -(d1x / l1 + d2x / l2)
        local nl = math.sqrt(nx * nx + ny * ny) + 1e-6
        nx, ny = nx / nl, ny / nl
        ix[i], iy[i], ox[i], oy[i] = b.x - nx * hf, b.y - ny * hf, b.x + nx * hf, b.y + ny * hf
        if c2 then
            local t = math.Clamp((b.y - minY) / span, 0, 1)
            cr[i], cg[i], cb[i], ca[i] = c1.r + (c2.r - c1.r) * t, c1.g + (c2.g - c1.g) * t, c1.b + (c2.b - c1.b) * t, c1.a + (c2.a - c1.a) * t
        else
            cr[i], cg[i], cb[i], ca[i] = c1.r, c1.g, c1.b, c1.a
        end
    end
    local tc = c2 and math.Clamp((cy - minY) / span, 0, 1) or 0
    local mr, mg, mb, ma
    if c2 then mr, mg, mb, ma = c1.r + (c2.r - c1.r) * tc, c1.g + (c2.g - c1.g) * tc, c1.b + (c2.b - c1.b) * tc, c1.a + (c2.a - c1.a) * tc
    else mr, mg, mb, ma = c1.r, c1.g, c1.b, c1.a end

    MeshStart(n * 3)
    for i = 1, n do
        local j = i % n + 1
        V(cx, cy, mr, mg, mb, ma, am)
        V(ix[i], iy[i], cr[i], cg[i], cb[i], ca[i], am)
        V(ix[j], iy[j], cr[j], cg[j], cb[j], ca[j], am)

        V(ix[i], iy[i], cr[i], cg[i], cb[i], ca[i], am)
        V(ox[i], oy[i], cr[i], cg[i], cb[i], 0, am)
        V(ox[j], oy[j], cr[j], cg[j], cb[j], 0, am)

        V(ix[i], iy[i], cr[i], cg[i], cb[i], ca[i], am)
        V(ox[j], oy[j], cr[j], cg[j], cb[j], 0, am)
        V(ix[j], iy[j], cr[j], cg[j], cb[j], ca[j], am)
    end
    MeshEnd()
end

local function RR(x, y, w, h, r, c1, c2, f) Fill(RRPoints(x, y, w, h, r), c1, c2, f) end
local function Circ(cx, cy, r, c1, c2) Fill(CircPts(cx, cy, r), c1, c2) end

-- Rectangle arrondi avec liseré
local function Box(x, y, w, h, r, c1, c2, border, bw)
    if border then
        bw = bw or 1.4
        RR(x, y, w, h, r, border)
        RR(x + bw, y + bw, w - bw * 2, h - bw * 2, math.max(r - bw, 1), c1, c2)
    else
        RR(x, y, w, h, r, c1, c2)
    end
end

-- Ombre douce
local function Shadow(x, y, w, h, r, a, blur)
    blur = blur or 16
    Fill(RRPoints(x, y + blur * 0.4, w, h, r), Color(0, 0, 0, a), nil, blur)
end

-- Halo radial doux
local function Glow(cx, cy, rx, col, ry)
    ry = ry or rx
    local am = surface.GetAlphaMultiplier()
    local n = 36
    MeshStart(n)
    for i = 0, n - 1 do
        local a1, a2 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
        V(cx, cy, col.r, col.g, col.b, col.a, am)
        V(cx + math.cos(a1) * rx, cy + math.sin(a1) * ry, col.r, col.g, col.b, 0, am)
        V(cx + math.cos(a2) * rx, cy + math.sin(a2) * ry, col.r, col.g, col.b, 0, am)
    end
    MeshEnd()
end

-- Arc / anneau lissé (angles en degrés, 0 = droite, sens horaire)
local function Arc(cx, cy, r, th, a0, a1, col)
    th = math.max(th, 1.4)
    local am = surface.GetAlphaMultiplier()
    local h = 0.6
    local rs = { r + h, r - h, r - th + h, r - th - h }
    local al = { 0, col.a, col.a, 0 }
    local seg = math.max(8, math.ceil(math.abs(a1 - a0) / 360 * math.Clamp(r * 1.5 + 10, 20, 64)))
    MeshStart(seg * 18)
    for i = 0, seg - 1 do
        local t1, t2 = math.rad(a0 + (a1 - a0) * i / seg), math.rad(a0 + (a1 - a0) * (i + 1) / seg)
        local c1x, c1y, c2x, c2y = math.cos(t1), math.sin(t1), math.cos(t2), math.sin(t2)
        for k = 1, 3 do
            local ra, rb = math.max(rs[k], 0), math.max(rs[k + 1], 0)
            V(cx + c1x * ra, cy + c1y * ra, col.r, col.g, col.b, al[k], am)
            V(cx + c1x * rb, cy + c1y * rb, col.r, col.g, col.b, al[k + 1], am)
            V(cx + c2x * ra, cy + c2y * ra, col.r, col.g, col.b, al[k], am)
            V(cx + c1x * rb, cy + c1y * rb, col.r, col.g, col.b, al[k + 1], am)
            V(cx + c2x * rb, cy + c2y * rb, col.r, col.g, col.b, al[k + 1], am)
            V(cx + c2x * ra, cy + c2y * ra, col.r, col.g, col.b, al[k], am)
        end
    end
    MeshEnd()
end

-- Trait lissé
local function Line(x1, y1, x2, y2, w, col, cap)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.01 then return end
    dx, dy = dx / l, dy / l
    local nx, ny = -dy, dx
    local hw, f = math.max(w, 1.2) / 2, 0.6
    local am = surface.GetAlphaMultiplier()
    local off = { -(hw + f), -(hw - f), hw - f, hw + f }
    local al = { 0, col.a, col.a, 0 }
    MeshStart(18)
    for k = 1, 3 do
        local a, b = off[k], off[k + 1]
        V(x1 + nx * a, y1 + ny * a, col.r, col.g, col.b, al[k], am)
        V(x1 + nx * b, y1 + ny * b, col.r, col.g, col.b, al[k + 1], am)
        V(x2 + nx * a, y2 + ny * a, col.r, col.g, col.b, al[k], am)
        V(x1 + nx * b, y1 + ny * b, col.r, col.g, col.b, al[k + 1], am)
        V(x2 + nx * b, y2 + ny * b, col.r, col.g, col.b, al[k + 1], am)
        V(x2 + nx * a, y2 + ny * a, col.r, col.g, col.b, al[k], am)
    end
    MeshEnd()
    if cap and w >= 2 then Circ(x1, y1, w / 2, col) Circ(x2, y2, w / 2, col) end
end

-- Coin arrondi (cache les angles carrés d'un écran / avatar)
local function CornerPatch(cx, cy, r, sx, sy, col)
    local a0 = (sx > 0 and sy > 0 and 0) or (sx < 0 and sy > 0 and 90) or (sx < 0 and sy < 0 and 180) or 270
    local am = surface.GetAlphaMultiplier()
    local seg = 14
    local kx, ky = cx + sx * (r + 2), cy + sy * (r + 2)
    MeshStart(seg * 3)
    for i = 0, seg - 1 do
        local t1, t2 = math.rad(a0 + 90 * i / seg), math.rad(a0 + 90 * (i + 1) / seg)
        local c1x, c1y, c2x, c2y = math.cos(t1), math.sin(t1), math.cos(t2), math.sin(t2)
        local x1, y1, x2, y2 = cx + c1x * r, cy + c1y * r, cx + c2x * r, cy + c2y * r
        local xi1, yi1, xi2, yi2 = cx + c1x * (r - 1.3), cy + c1y * (r - 1.3), cx + c2x * (r - 1.3), cy + c2y * (r - 1.3)
        V(kx, ky, col.r, col.g, col.b, col.a, am)
        V(x1, y1, col.r, col.g, col.b, col.a, am)
        V(x2, y2, col.r, col.g, col.b, col.a, am)

        V(x1, y1, col.r, col.g, col.b, col.a, am)
        V(xi1, yi1, col.r, col.g, col.b, 0, am)
        V(xi2, yi2, col.r, col.g, col.b, 0, am)
    end
    MeshEnd()
end
local function Corners(w, h, r, col)
    CornerPatch(r, r, r, -1, -1, col) CornerPatch(w - r, r, r, 1, -1, col)
    CornerPatch(r, h - r, r, -1, 1, col) CornerPatch(w - r, h - r, r, 1, 1, col)
end

---------------------------------------------------------------------------
-- ICÔNES VECTORIELLES (nettes à toutes les tailles)
---------------------------------------------------------------------------
local Icons = {}
Icons.jobs = function(X, Y, u, c, bg)
    Line(X(9), Y(9), X(9), Y(6), 2 * u, c, true) Line(X(9), Y(6), X(15), Y(6), 2 * u, c, true) Line(X(15), Y(6), X(15), Y(9), 2 * u, c, true)
    RR(X(3), Y(8), 18 * u, 13 * u, 3 * u, c)
    Line(X(3), Y(14), X(21), Y(14), 1.5 * u, bg)
    RR(X(10.5), Y(12.5), 3 * u, 3 * u, 1, bg)
end
Icons.shop = function(X, Y, u, c, bg)
    Line(X(2), Y(4), X(5), Y(4), 2 * u, c, true) Line(X(5), Y(4), X(8), Y(15), 2 * u, c, true)
    Fill({ { x = X(6), y = Y(7) }, { x = X(21), y = Y(7) }, { x = X(19), y = Y(14) }, { x = X(8), y = Y(14) } }, c)
    Circ(X(10), Y(19), 2 * u, c) Circ(X(17), Y(19), 2 * u, c)
end
Icons.id = function(X, Y, u, c, bg)
    RR(X(2), Y(5), 20 * u, 14 * u, 3 * u, c)
    Circ(X(8.5), Y(11), 2.3 * u, bg) RR(X(5), Y(14.2), 7 * u, 3 * u, 1.5 * u, bg)
    Line(X(14), Y(10), X(19), Y(10), 1.5 * u, bg) Line(X(14), Y(14), X(18), Y(14), 1.5 * u, bg)
end
Icons.staff = function(X, Y, u, c, bg)
    local d = Color(c.r, c.g, c.b, c.a * 0.55)
    Circ(X(17), Y(9), 2.8 * u, d) RR(X(14), Y(14), 8 * u, 7 * u, 3.5 * u, d)
    Circ(X(9), Y(8), 3.6 * u, c) RR(X(3), Y(13), 12 * u, 8 * u, 4 * u, c)
end
Icons.discord = function(X, Y, u, c, bg)
    RR(X(2), Y(5), 20 * u, 14 * u, 6 * u, c)
    Circ(X(8.5), Y(11.5), 2.2 * u, bg) Circ(X(15.5), Y(11.5), 2.2 * u, bg)
    Line(X(9), Y(15.5), X(15), Y(15.5), 1.4 * u, bg, true)
end
Icons.bag = function(X, Y, u, c, bg)
    Arc(X(12), Y(9), 4.6 * u, 1.9 * u, 180, 360, c)
    RR(X(4), Y(8), 16 * u, 14 * u, 3 * u, c)
    Line(X(9), Y(13), X(15), Y(13), 1.5 * u, bg, true)
end
Icons.gear = function(X, Y, u, c, bg)
    for k = 0, 7 do
        local a = math.rad(k * 45)
        Line(X(12) + math.cos(a) * 6 * u, Y(12) + math.sin(a) * 6 * u, X(12) + math.cos(a) * 10 * u, Y(12) + math.sin(a) * 10 * u, 3.4 * u, c)
    end
    Circ(X(12), Y(12), 7 * u, c) Circ(X(12), Y(12), 2.8 * u, bg)
end
Icons.coin = function(X, Y, u, c, bg)
    Circ(X(12), Y(12), 10 * u, c)
    Circ(X(12), Y(12), 7.6 * u, Color(bg.r, bg.g, bg.b, 90))
    T(CFG.Currency, "Small", X(12), Y(12), c, TEXT_ALIGN_CENTER)
end
Icons.pcoin = function(X, Y, u, c, bg)
    Circ(X(12), Y(12), 10 * u, c)
    Circ(X(12), Y(12), 7.6 * u, Color(bg.r, bg.g, bg.b, 110))
    T("P", "Label", X(12), Y(12), c, TEXT_ALIGN_CENTER)
end
Icons.bank = function(X, Y, u, c, bg)
    Fill({ { x = X(12), y = Y(2.5) }, { x = X(21.5), y = Y(8) }, { x = X(2.5), y = Y(8) } }, c)
    RR(X(4.5), Y(10), 3 * u, 8 * u, 1, c) RR(X(10.5), Y(10), 3 * u, 8 * u, 1, c) RR(X(16.5), Y(10), 3 * u, 8 * u, 1, c)
    RR(X(3), Y(19.5), 18 * u, 2.5 * u, 1, c)
end
Icons.chev = function(X, Y, u, c, bg)
    Line(X(9), Y(5), X(16), Y(12), 2.8 * u, c, true) Line(X(16), Y(12), X(9), Y(19), 2.8 * u, c, true)
end
Icons.back = function(X, Y, u, c, bg)
    Line(X(15), Y(5), X(8), Y(12), 2.8 * u, c, true) Line(X(8), Y(12), X(15), Y(19), 2.8 * u, c, true)
end
Icons.close = function(X, Y, u, c, bg)
    Line(X(6), Y(6), X(18), Y(18), 2.6 * u, c, true) Line(X(18), Y(6), X(6), Y(18), 2.6 * u, c, true)
end
Icons.search = function(X, Y, u, c, bg)
    Arc(X(10), Y(10), 7 * u, 2.2 * u, 0, 360, c) Line(X(15), Y(15), X(21), Y(21), 2.6 * u, c, true)
end
Icons.gun = function(X, Y, u, c, bg)
    RR(X(2), Y(7), 19 * u, 6 * u, 2 * u, c) RR(X(6), Y(11), 5 * u, 9 * u, 1.8 * u, c)
end
Icons.door = function(X, Y, u, c, bg)
    RR(X(6), Y(2.5), 12 * u, 19 * u, 2.5 * u, c) Circ(X(15), Y(12.5), 1.4 * u, bg)
end
Icons.box = function(X, Y, u, c, bg)
    RR(X(3), Y(6), 18 * u, 15 * u, 3 * u, c) Line(X(3), Y(11), X(21), Y(11), 1.6 * u, bg) RR(X(10), Y(11), 4 * u, 5 * u, 1, bg)
end
Icons.ammo = function(X, Y, u, c, bg)
    RR(X(8), Y(2), 8 * u, 14 * u, 4 * u, c) RR(X(6), Y(15), 12 * u, 6 * u, 1.6 * u, c)
end
Icons.link = function(X, Y, u, c, bg)
    Arc(X(8.5), Y(12), 5 * u, 2.2 * u, 0, 360, c) Arc(X(15.5), Y(12), 5 * u, 2.2 * u, 0, 360, c)
end

local function Ico(name, cx, cy, s, col, bg)
    local fn = Icons[name]
    if not fn then return end
    bg = bg or C.bg
    local u = s / 24
    local ox, oy = cx - s / 2, cy - s / 2
    fn(function(v) return ox + v * u end, function(v) return oy + v * u end, u, col, bg)
end

-- Icône d'application façon iOS (carré arrondi dégradé + glyphe blanc)
local function AppIcon(cx, cy, s, c1, c2, ico, shadowA)
    local x, y, r = cx - s / 2, cy - s / 2, s * 0.225
    if shadowA then Shadow(x, y + 2, s, s, r, shadowA, 16) end
    RR(x, y, s, s, r, c1, c2)
    RR(x + 1, y + 1, s - 2, s * 0.5, r * 0.9, Color(255, 255, 255, 36), Color(255, 255, 255, 0))
    Ico(ico, cx, cy, s * 0.54, color_white, c2)
end

local function Tint(col) return Mix(col, color_white, 0.28), col end

---------------------------------------------------------------------------
-- OUTILS
---------------------------------------------------------------------------
local mats = {}
local function M(p) if not mats[p] then mats[p] = Material(p) end return mats[p] end

local function FmtN(n) return string.Replace(string.Comma(math.floor(n or 0)), ",", " ") end
local function Fmt(n) return FmtN(n) .. " " .. CFG.Currency end
local function GetMoney(ply) return (ply.getDarkRPVar and ply:getDarkRPVar("money")) or 0 end
local function GetSalary(ply) return (ply.getDarkRPVar and ply:getDarkRPVar("salary")) or 0 end

-- Argent en banque (CH ATM) : essaie l'API de l'addon, puis les variables réseau connues
local function GetBank(ply)
    if CH_ATM and isfunction(CH_ATM.GetMoney) then
        local ok, v = pcall(CH_ATM.GetMoney, ply)
        if ok and tonumber(v) then return tonumber(v) end
    end
    for _, k in ipairs({ "CH_ATM_Bank_Account", "CH_ATM_Bank_Money", "CH_ATM_BankMoney", "CH_ATM_Money", "ch_atm_bank" }) do
        local v = ply:GetNWInt(k, -1)
        if v and v >= 0 then return v end
    end
    return 0
end

local function GetCoins(ply) return ply:GetNWInt("PulseCoins", 0) end
local function Owned(ply, id)
    return string.find("," .. ply:GetNWString("PulseOwned", "") .. ",", "," .. id .. ",", 1, true) ~= nil
end
-- "Off" = objet possédé mais rangé (non équipé)
local function Off(ply, id)
    return string.find("," .. ply:GetNWString("PulseOff", "") .. ",", "," .. id .. ",", 1, true) ~= nil
end

local function Trunc(txt, font, maxw)
    txt = tostring(txt or "")
    surface.SetFont("TF4." .. font)
    if surface.GetTextSize(txt) <= maxw then return txt end
    while #txt > 1 and surface.GetTextSize(txt .. "…") > maxw do
        local off = utf8.offset(txt, -1)
        txt = string.sub(txt, 1, (off or #txt) - 1)
    end
    return txt .. "…"
end

local function Wrap(txt, font, maxw)
    surface.SetFont(font)
    local lines, cur = {}, ""
    for word in string.gmatch(txt or "", "%S+") do
        local try = cur == "" and word or (cur .. " " .. word)
        if surface.GetTextSize(try) > maxw and cur ~= "" then lines[#lines + 1] = cur cur = word else cur = try end
    end
    if cur ~= "" then lines[#lines + 1] = cur end
    return lines
end

local DAYS = { "Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi" }
local MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }
local function FrDate() local d = os.date("*t") return DAYS[d.wday] .. " " .. d.day .. " " .. MONTHS[d.month] end

-- mode : nil (gauche) / "center" / "right"
local function LogoDraw(font, x, y, mode, c1, c2)
    surface.SetFont("TF4." .. font)
    local w1 = surface.GetTextSize(CFG.ServerName)
    local w2 = surface.GetTextSize(CFG.Suffix)
    local gap = 6
    local tw = w1 + gap + w2
    local sx = x
    if mode == "center" then sx = x - tw / 2 elseif mode == "right" then sx = x - tw end
    T(CFG.ServerName, font, sx, y, c1 or C.label)
    T(CFG.Suffix, font, sx + w1 + gap, y, c2 or C.blue)
    return tw
end

-- Bouton de base : appui animé
local function NewBtn(parent, x, y, w, h, fn)
    local b = vgui.Create("DButton", parent)
    b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
    b.hv, b.pr = 0, 0
    b.Think = function(s)
        local dt = FrameTime() * 14
        s.hv = Lerp(dt, s.hv, (s:IsHovered() and not s.lock) and 1 or 0)
        s.pr = Lerp(dt * 1.5, s.pr, (s:IsDown() and not s.lock) and 1 or 0)
    end
    b.DoClick = function(s)
        if s.lock then surface.PlaySound("buttons/button10.wav") return end
        surface.PlaySound("garrysmod/ui_click.wav")
        fn(s)
    end
    return b
end

-- Étiquette arrondie (capsule colorée claire)
local function Chip(x, y, txt, col)
    surface.SetFont("TF4.Tiny")
    local tw = surface.GetTextSize(txt) + 18
    RR(x, y, tw, 20, 10, Color(col.r, col.g, col.b, 40))
    T(txt, "Tiny", x + tw / 2, y + 10, col, TEXT_ALIGN_CENTER)
    return tw
end

local function Scroll(parent)
    local sp = vgui.Create("DScrollPanel", parent)
    sp.IsClipPanel = true
    local vb = sp:GetVBar() vb:SetWide(6) vb:SetHideButtons(true)
    vb.Paint = function() end
    SetP(vb.btnGrip, function(_, w, h) RR(0, 0, w, h, w / 2, Color(60, 60, 67, 100)) end)
    return sp
end

-- Avatar rond lissé (plate = couleur du fond derrière l'avatar)
local function AvatarCircle(parent, x, y, s, ply, plate)
    local c = vgui.Create("DPanel", parent) c:SetPos(x, y) c:SetSize(s, s)
    c.Paint = function() end
    local av = vgui.Create("AvatarImage", c) av:SetSize(s, s) av:SetPlayer(ply, 184)
    SetP(c, function(_, w, h)
        Corners(w, h, w / 2, plate or C.card)
        Arc(w / 2, h / 2, w / 2 - 0.5, 1.5, 0, 360, Color(0, 0, 0, 28))
    end, true)
    return c
end

-- Liste groupée façon "Réglages" : rows = { {label, ico, couleur, fn}, ... }
local function ListGroup(parent, x, y, w, rowH, rows)
    local g = vgui.Create("DPanel", parent) g:SetPos(x, y) g:SetSize(w, rowH * #rows)
    SetP(g, function(_, pw, ph) RR(0, 0, pw, ph, 14, C.card) end)
    for i, r in ipairs(rows) do
        local b = NewBtn(g, 0, (i - 1) * rowH, w, rowH, r[4])
        local c1, c2 = Tint(r[3])
        SetP(b, function(s, bw, bh)
            if s.pr > 0.02 then RR(3, 1, bw - 6, bh - 2, 11, Color(0, 0, 0, 18 * s.pr)) end
            AppIcon(32, bh / 2, 30, c1, c2, r[2])
            T(r[1], "BodyB", 60, bh / 2, C.label)
            Ico("chev", bw - 22, bh / 2, 13, C.gray)
            if i < #rows then Line(60, bh, bw, bh, 1, C.sep) end
        end)
    end
    return g
end

---------------------------------------------------------------------------
-- ÉTAT
---------------------------------------------------------------------------
local frame, tab, scr, ui
local S = { app = nil }
local Pages = {}
local ShowHome, ShowApp

local function Close()
    if not IsValid(frame) or frame.closing then return end
    frame.closing = true
    surface.PlaySound("buttons/lightswitch2.wav")
    if IsValid(tab) then
        tab:MoveTo(tab.px, ScrH() + 20, 0.3, 0, 2.5, function()
            if IsValid(frame) then frame:Remove() end
        end)
    else
        frame:Remove()
    end
end

hook.Add("PreRender", "TabletF4_Escape", function()
    if IsValid(frame) and not frame.closing and input.IsKeyDown(KEY_ESCAPE) then
        gui.HideGameUI()
        Close()
    end
end)

---------------------------------------------------------------------------
-- MODÈLES 3D
---------------------------------------------------------------------------
local function FitModel(m, zoom)
    local ent = m.Entity
    if not IsValid(ent) then return end
    local mn, mx = ent:GetRenderBounds()
    local c = (mn + mx) * 0.5
    local rad = math.max((mx - mn):Length() * 0.5, 4)
    local fov = m:GetFOV()
    local aw, ah = m:GetSize()
    local asp = math.max(aw / math.max(ah, 1), 1)
    local dist = rad / math.tan(math.rad(fov * 0.5)) * asp * (zoom or 1.05)
    m:SetLookAt(c)
    m:SetCamPos(c + Vector(dist, 0, rad * 0.12))
    m.fitC = c
end

local function ModelLights(m)
    m:SetAmbientLight(Color(70, 70, 80))
    m:SetDirectionalLight(BOX_TOP, Color(210, 210, 210))
    m:SetDirectionalLight(BOX_FRONT, Color(170, 170, 175))
    m:SetDirectionalLight(BOX_RIGHT, Color(120, 120, 130))
    m:SetDirectionalLight(BOX_LEFT, Color(90, 90, 100))
end

local function SpinLayout(m)
    m.yaw = 150
    m.LayoutEntity = function(s, ent)
        if s.autoRot and s.autoRot() and not s.drag then s.yaw = s.yaw + FrameTime() * 40 end
        local ang = Angle(0, s.yaw, 0)
        ent:SetAngles(ang)
        if s.fitC then
            local v = Vector(s.fitC.x, s.fitC.y, s.fitC.z)
            v:Rotate(ang)
            ent:SetPos(s.fitC - v)
        end
    end
end

local function ClipModel(m, clipPanel)
    local base = vgui.GetControlTable("DModelPanel").Paint
    m.Paint = function(s, w, h)
        local x, y = clipPanel:LocalToScreen(0, 0)
        render.SetScissorRect(x, y, x + clipPanel:GetWide(), y + clipPanel:GetTall(), true)
        if base then base(s, w, h) end
        render.SetScissorRect(0, 0, 0, 0, false)
    end
end

---------------------------------------------------------------------------
-- CARTE (grille : tout est visible côte à côte, on fait défiler)
-- it = { name, model, color, ico, desc, l1, l1col, l2, tag, tagcol, disabled, onclick }
---------------------------------------------------------------------------
local function ItemCard(parent, x, y, w, h, it, clipP)
    local col = it.color or C.blue
    local b = NewBtn(parent, x, y, w, h, function() if it.onclick then it.onclick() end end)
    b.lock = it.disabled and true or false
    if it.desc and it.desc ~= "" then b:SetTooltip(it.desc) end
    local mw = math.floor(h * 0.84)

    local mdl
    local m = it.model
    if isstring(m) and m ~= "" then
        util.PrecacheModel(m)
        if util.IsValidModel(m) or file.Exists(m, "GAME") then
            mdl = vgui.Create("DModelPanel", b)
            mdl:SetPos(10, 10) mdl:SetSize(mw, h - 20) mdl:SetMouseInputEnabled(false)
            mdl:SetModel(m) mdl:SetFOV(28)
            ModelLights(mdl) SpinLayout(mdl)
            mdl.yaw = 35
            mdl.autoRot = function() return b:IsHovered() end
            FitModel(mdl, 1.0)
            mdl.Think = function(s)
                if (s.fits or 0) < 4 then s.fits = (s.fits or 0) + 1 FitModel(s, 1.0) end
            end
            if clipP then ClipModel(mdl, clipP) end
        end
    end

    SetP(b, function(s, pw, ph)
        RR(0, 0, pw, ph, 16, C.card)
        RR(10, 10, mw, ph - 20, 12, Color(col.r, col.g, col.b, 60), Color(col.r, col.g, col.b, 18))
        if not mdl then
            local c1, c2 = Tint(col)
            AppIcon(10 + mw / 2, ph / 2, 44, c1, c2, it.ico or "box")
        end
        local tx = mw + 22
        local tw = pw - tx - 12
        local sp = (ph - 100) * 0.12
        T(Trunc(it.name, "Name", tw), "Name", tx, ph / 2 - 20 - sp, C.label)
        T(Trunc(it.l1 or "", "BodyB", tw), "BodyB", tx, ph / 2 + 1, it.l1col or C.blue)
        T(Trunc(it.l2 or "", "Small", tw), "Small", tx, ph / 2 + 21 + sp, C.gray)
        if it.tag then
            surface.SetFont("TF4.Tiny")
            local tagW = surface.GetTextSize(it.tag) + 18
            Chip(pw - 10 - tagW, 8, it.tag, it.tagcol or C.blue)
        end
        if s.lock then RR(0, 0, pw, ph, 16, Color(242, 242, 247, 150)) end
        if s.pr > 0.02 then RR(0, 0, pw, ph, 16, Color(0, 0, 0, 20 * s.pr)) end
    end)
    return b
end

local function BuildGrid(scroll, sections, aw, opts)
    opts = opts or {}
    scroll:Clear()
    local inner = vgui.Create("DPanel", scroll) inner:SetWide(aw) inner.Paint = function() end
    scroll:AddItem(inner)

    local P = 6
    local y, any = 6, false
    for _, sec in ipairs(sections) do
        if #sec.items > 0 then
            any = true
            local g, minW, ch = 12, opts.minW or 250, opts.ch or 100
            local cols = math.max(1, math.floor((aw - 2 * P + g) / (minW + g)))
            local cw = math.floor((aw - 2 * P - g * (cols - 1)) / cols)

            local sp = vgui.Create("DPanel", inner) sp:SetPos(P, y) sp:SetSize(aw - 2 * P, 28)
            SetP(sp, function(_, pw, ph)
                T(sec.title, "Head", 4, ph / 2, C.label)
                surface.SetFont("TF4.Head")
                local tw = surface.GetTextSize(sec.title)
                T(tostring(#sec.items), "Small", 4 + tw + 10, ph / 2 + 1, C.gray)
            end)
            y = y + 38

            for i, it in ipairs(sec.items) do
                local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
                ItemCard(inner, P + col * (cw + g), y + row * (ch + g), cw, ch, it, scroll)
            end
            y = y + math.ceil(#sec.items / cols) * (ch + g) + 10
        end
    end

    if not any then
        local e = vgui.Create("DPanel", inner) e:SetPos(0, 40) e:SetSize(aw, 60)
        e.Paint = function(_, pw, ph) T("Aucun résultat", "Body", pw / 2, ph / 2, C.gray, TEXT_ALIGN_CENTER) end
        y = 120
    end
    inner:SetTall(y + 10)
end

-- Recherche + filtres (capsules)
local function Toolbar(p, w, labels, get, set, onsearch)
    local sb = vgui.Create("DPanel", p) sb:SetPos(0, 2) sb:SetSize(math.min(360, w), 36)
    SetP(sb, function(_, pw, ph)
        RR(0, 0, pw, ph, 12, C.fill)
        Ico("search", 20, ph / 2, 15, C.gray)
    end)
    local te = vgui.Create("DTextEntry", sb) te:SetPos(38, 0) te:SetSize(sb:GetWide() - 46, 36) te:SetFont("TF4.Body")
    te.Paint = function(s, tw, th)
        if s:GetValue() == "" and not s:HasFocus() then T("Rechercher", "Body", 0, th / 2, C.gray) end
        s:DrawTextEntryText(C.label, C.blue, C.label)
    end
    te.OnChange = function(s) onsearch(string.lower(s:GetValue())) end

    local x, y = 0, 50
    for _, l in ipairs(labels) do
        surface.SetFont("TF4.Small")
        local tw = surface.GetTextSize(l.label)
        local pw = tw + (l.count and 52 or 30)
        if x + pw > w then x = 0 y = y + 40 end
        local b = NewBtn(p, x, y, pw, 32, function() set(l.id) end)
        SetP(b, function(s, bw, bh)
            local on = get() == l.id
            if on then RR(0, 0, bw, bh, 16, Color(0, 122, 255, 255 - 50 * s.pr))
            else RR(0, 0, bw, bh, 16, Color(118, 118, 128, 38 + 30 * s.pr)) end
            T(l.label, "Small", 15, bh / 2, on and color_white or C.sub)
            if l.count then T(tostring(l.count), "Tiny", bw - 13, bh / 2, on and Color(255, 255, 255, 200) or C.gray, TEXT_ALIGN_RIGHT) end
        end)
        x = x + pw + 8
    end
    return y + 32 + 12
end

---------------------------------------------------------------------------
-- VOLET MÉTIER : skin en grand + infos + bouton "Choisir ce métier"
-- it = { name, model, color, desc, salary, places, placesLbl, tag, tagcol, btn, dis, choose }
---------------------------------------------------------------------------
local function JobDrawer(p, w, h, it)
    local col = it.color or C.blue
    local c1, c2 = Tint(col)

    -- fond assombri (clic = fermer)
    local dim = vgui.Create("DPanel", p) dim:SetPos(0, 0) dim:SetSize(w, h)
    dim.IsClipPanel = true
    dim.a = 0
    dim.Paint = function(s, pw, ph)
        s.a = Lerp(FrameTime() * 12, s.a, s.closing and 0 or 1)
        surface.SetDrawColor(0, 0, 0, 110 * s.a)
        surface.DrawRect(0, 0, pw, ph)
    end

    local dw = math.Clamp(math.floor(w * 0.46), 340, 470)
    local pad = 16
    local sw = dw - pad * 2
    local dr = vgui.Create("DPanel", dim) dr:SetSize(dw, h) dr:SetPos(w, 0)
    dr:MoveTo(w - dw, 0, 0.28, 0, 0.3)

    local function CloseD()
        if dim.closing then return end
        dim.closing = true
        dr:MoveTo(w, 0, 0.22, 0, 0.5, function() if IsValid(dim) then dim:Remove() end end)
    end
    dim.OnMousePressed = CloseD

    -- zones
    local mh    = math.Clamp(math.floor(h * 0.34), 120, 240)
    local nameY = pad + mh + 22
    local stY   = nameY + 22
    local stH   = 52
    local descY = stY + stH + 12
    local bh    = 46
    local btnY  = h - pad - bh
    local descH = math.max(btnY - 10 - descY, 30)

    SetP(dr, function(_, pw, ph)
        Shadow(0, 0, pw, ph, 22, 70, 26)
        RR(0, 0, pw + 30, ph, 22, C.bg)

        RR(pad, pad, sw, mh, 18, Color(col.r, col.g, col.b, 70), Color(col.r, col.g, col.b, 20))
        if not dr.mdl then AppIcon(pad + sw / 2, pad + mh / 2, math.min(mh - 40, 110), c1, c2, it.ico or "jobs") end
        if it.tag then Chip(pad + 12, pad + 12, it.tag, it.tagcol or C.blue) end

        T(Trunc(it.name, "Big", sw), "Big", pad, nameY, C.label)

        local bw2 = math.floor((sw - 10) / 2)
        local stats = { { "SALAIRE", it.salary, C.green }, { it.placesLbl or "PLACES", it.places, C.blue } }
        for i, s in ipairs(stats) do
            local x = pad + (i - 1) * (bw2 + 10)
            RR(x, stY, bw2, stH, 14, C.card)
            T(s[1], "Tiny", x + 14, stY + 15, C.gray)
            T(Trunc(s[2] or "", "Val", bw2 - 28), "Val", x + 14, stY + 36, s[3])
        end
    end)

    -- skin en grand (tourne en continu)
    local m = it.model
    if isstring(m) and m ~= "" then
        util.PrecacheModel(m)
        if util.IsValidModel(m) or file.Exists(m, "GAME") then
            local mdl = vgui.Create("DModelPanel", dr)
            mdl:SetPos(pad, pad) mdl:SetSize(sw, mh) mdl:SetMouseInputEnabled(false)
            mdl:SetModel(m) mdl:SetFOV(30)
            ModelLights(mdl) SpinLayout(mdl)
            mdl.yaw = 35
            mdl.autoRot = function() return true end
            FitModel(mdl, 1.0)
            mdl.Think = function(s)
                if (s.fits or 0) < 4 then s.fits = (s.fits or 0) + 1 FitModel(s, 1.0) end
            end
            ClipModel(mdl, dim)
            dr.mdl = mdl
        end
    end

    -- description complète (défilante)
    local lines = (it.desc and it.desc ~= "") and Wrap(it.desc, "TF4.Body", sw - 10) or { "Aucune description pour ce métier." }
    local sc = Scroll(dr) sc:SetPos(pad, descY) sc:SetSize(sw, descH)
    local di = vgui.Create("DPanel", sc) di:SetWide(sw - 8) di:SetTall(#lines * 21 + 6)
    SetP(di, function()
        for k, l in ipairs(lines) do T(l, "Body", 4, 12 + (k - 1) * 21, C.sub) end
    end)
    sc:AddItem(di)

    -- bouton fermer (croix)
    local cb = NewBtn(dr, dw - pad - 40, pad + 8, 32, 32, CloseD)
    SetP(cb, function(s, bw, bh2)
        Circ(bw / 2, bh2 / 2, 16, Color(255, 255, 255, 190 - 40 * s.pr))
        Ico("close", bw / 2, bh2 / 2, 14, C.sub)
    end)

    -- bouton CHOISIR CE MÉTIER
    local btn = NewBtn(dr, pad, btnY, sw, bh, function() if it.choose then it.choose() end end)
    btn.lock = it.dis and true or false
    SetP(btn, function(s, bw, bh2)
        if s.lock then
            RR(0, 0, bw, bh2, bh2 / 2, Color(229, 229, 234))
            T(it.btn or "Indisponible", "Btn", bw / 2, bh2 / 2, C.gray, TEXT_ALIGN_CENTER)
        else
            RR(0, 0, bw, bh2, bh2 / 2, Color(0, 122, 255, 255 - 70 * s.pr))
            T(it.btn or "Choisir ce métier", "Btn", bw / 2, bh2 / 2, color_white, TEXT_ALIGN_CENTER)
        end
    end)
end

---------------------------------------------------------------------------
-- APPLICATION : EMPLOIS
---------------------------------------------------------------------------
--Pages.jobs = function(p, w, h)
--    local me = LocalPlayer()
 --   local cats, order, ids = {}, {}, {}
--    for id in pairs(RPExtraTeams or {}) do ids[#ids + 1] = id end
--    table.sort(ids)
----    for _, id in ipairs(ids) do
 --       local j = RPExtraTeams[id]
--        local c = j.category or "Autre"
-----        if not cats[c] then cats[c] = {} order[#order + 1] = c end
--        cats[c][#cats[c] + 1] = { id = id, job = j }
--    end

------    local sel, search = "Tous", ""
--    local scroll
--    local aw = w - 12

 --   local function JobItem(id, j)
 --       local cur = me:Team() == id
 --       local nb = team.NumPlayers(id)
 --       local full = j.max and j.max > 0 and nb >= j.max
 --       local denied = isfunction(j.customCheck) and not j.customCheck(me)
 --       local limited = j.max and j.max > 0
 --       local it = {
    --        name = j.name,
     --       model = istable(j.model) and j.model[1] or j.model,
  ----          color = j.color,
    ---        ico = "jobs",
     --       desc = j.description,
   --         l1 = "Salaire : " .. Fmt(j.salary or 0),
      --      l2 = limited and (nb .. " / " .. j.max .. " places") or (nb .. " en service"),
  ---          salary = Fmt(j.salary or 0),
    --        places = limited and (nb .. " / " .. j.max) or tostring(nb),
  --         placesLbl = limited and "PLACES" or "EN SERVICE",
   --         btn = j.vote and "Lancer le vote" or "Choisir ce métier",
   --         dis = cur or full or denied,   -- bloque seulement le bouton du volet (la carte reste cliquable)
   --         choose = function()
  --              if j.vote then RunConsoleCommand("darkrp", "vote" .. j.command)
   --            else RunConsoleCommand("darkrp", j.command) end
  --              Close()
     --       end,
  --      }
    --    if cur then it.tag, it.tagcol, it.btn = "ACTUEL", C.green, "Métier actuel"
    --    elseif full then it.tag, it.tagcol, it.btn = "COMPLET", C.red, "Complet"
    --    elseif denied then it.tag, it.tagcol, it.btn = "VIP", C.red, "Indisponible"
   --     elseif CFG.VipJobs[j.command] then it.tag, it.tagcol = "VIP", C.orange
  --      elseif j.vote then it.tag, it.tagcol = "VOTE", C.indigo end
--
   --     it.onclick = function() JobDrawer(p, w, h, it) end
  --      return it
 --   end
--
  --  local function Refresh()
 --       local sections = {}
   --     for _, c in ipairs(order) do
 --           if sel == "Tous" or sel == c then
  --              local items = {}
  --              for _, e in ipairs(cats[c]) do
    --                if search == "" or string.find(string.lower(e.job.name), search, 1, true) then
  ----                      items[#items + 1] = JobItem(e.id, e.job)
   --                 end
    --            end
    --            sections[#sections + 1] = { title = c, items = items }
   --         end
   --     end
 --       BuildGrid(scroll, sections, aw)
--    end
---
---    local labels = { { id = "Tous", label = "Tous", count = #ids } }
 --   for _, c in ipairs(order) do labels[#labels + 1] = { id = c, label = c, count = #cats[c] } end
--
 --   local th = Toolbar(p, w, labels, function() return sel end, function(id) sel = id Refresh() end,
 --       function(s) search = s Refresh() end)
--
  --  scroll = Scroll(p) scroll:SetPos(0, th) scroll:SetSize(w, h - th)
 --   Refresh()
--end

---------------------------------------------------------------------------
-- APPLICATION : MARCHÉ (entités, armes, munitions)
---------------------------------------------------------------------------
Pages.shop = function(p, w, h)
    local me = LocalPlayer()
    local sel, search = "all", ""
    local scroll
    local aw = w - 12

    local function Allowed(d)
        if istable(d.allowed) and #d.allowed > 0 and not table.HasValue(d.allowed, me:Team()) then return false end
        if isfunction(d.customCheck) and not d.customCheck(me) then return false end
        return true
    end
    local function Match(d) return search == "" or string.find(string.lower(d.name or ""), search, 1, true) end
    local function PriceCol(price) return GetMoney(me) >= (price or 0) and C.blue or C.red end
    local function Mdl(d) return istable(d.model) and d.model[1] or d.model end

    local function Collect()
        local ents, ships, ammo = {}, {}, {}
        for _, d in pairs(DarkRPEntities or {}) do
            if d.cmd and Allowed(d) and Match(d) then
                ents[#ents + 1] = {
                    name = d.name, model = Mdl(d), ico = "box", l1 = Fmt(d.price), l1col = PriceCol(d.price), l2 = "Entité",
                    desc = d.description, btn = "Acheter",
                    onclick = function() RunConsoleCommand("darkrp", d.cmd) end,
                }
            end
        end
        for _, d in pairs(CustomShipments or {}) do
            if Allowed(d) and Match(d) then
                if not d.noship then
                    ships[#ships + 1] = {
                        name = d.name, model = Mdl(d), ico = "gun", l1 = Fmt(d.price), l1col = PriceCol(d.price),
                        l2 = "Caisse de " .. (d.amount or 1), tag = "CAISSE", tagcol = C.indigo, btn = "Acheter la caisse",
                        onclick = function() RunConsoleCommand("darkrp", "buyshipment", d.name) end,
                    }
                end
                if d.separate and d.pricesep then
                    ships[#ships + 1] = {
                        name = d.name, model = Mdl(d), ico = "gun", l1 = Fmt(d.pricesep), l1col = PriceCol(d.pricesep),
                        l2 = "À l'unité", btn = "Acheter",
                        onclick = function() RunConsoleCommand("darkrp", "buy", d.name) end,
                    }
                end
            end
        end
        if GAMEMODE and istable(GAMEMODE.AmmoTypes) then
            for k, d in pairs(GAMEMODE.AmmoTypes) do
                if Match(d) then
                    ammo[#ammo + 1] = {
                        name = d.name, model = Mdl(d), ico = "ammo", l1 = Fmt(d.price), l1col = PriceCol(d.price), l2 = "Munitions",
                        btn = "Acheter",
                        onclick = function() RunConsoleCommand("darkrp", "buyammo", d.ammoType or k) end,
                    }
                end
            end
        end
        return ents, ships, ammo
    end

    local function Refresh()
        local ents, ships, ammo = Collect()
        local sections = {}
        if sel == "all" or sel == "ents" then sections[#sections + 1] = { title = "Entités", items = ents } end
        if sel == "all" or sel == "guns" then sections[#sections + 1] = { title = "Armes", items = ships } end
        if sel == "all" or sel == "ammo" then sections[#sections + 1] = { title = "Munitions", items = ammo } end
        BuildGrid(scroll, sections, aw)
    end

    local labels = { { id = "all", label = "Tout" }, { id = "ents", label = "Entités" }, { id = "guns", label = "Armes" }, { id = "ammo", label = "Munitions" } }
    local th = Toolbar(p, w, labels, function() return sel end, function(id) sel = id Refresh() end, function(s) search = s Refresh() end)

    scroll = Scroll(p) scroll:SetPos(0, th) scroll:SetSize(w, h - th)
    Refresh()
end

---------------------------------------------------------------------------
-- APPLICATION : BOUTIQUE PULSE COINS
-- Grille défilante par catégories + onglets "Boutique" / "Mon inventaire"
---------------------------------------------------------------------------
Pages.store = function(p, w, h)
    local me = LocalPlayer()
    local view, sel, search = "shop", "all", ""
    local scroll
    local sig = ""
    local aw = w - 12
    local Refresh

    -- catégories (dans l'ordre d'apparition dans CFG.Shop)
    local cats, order = {}, {}
    for _, d in ipairs(CFG.Shop) do
        local c = d.category or "Divers"
        if not cats[c] then cats[c] = 0 order[#order + 1] = c end
        cats[c] = cats[c] + 1
    end

    local function OwnedCount()
        local n = 0
        for _, d in ipairs(CFG.Shop) do if Owned(me, d.id) then n = n + 1 end end
        return n
    end

    -- bandeau PULSE COINS + onglets Boutique / Mon inventaire
    local cc = vgui.Create("DPanel", p) cc:SetPos(0, 2) cc:SetSize(w, 84)
    SetP(cc, function(_, pw, ph)
        RR(0, 0, pw, ph, 22, C.gold1, C.gold2)
        RR(0, 0, pw, ph * 0.5, 22, Color(255, 255, 255, 40), Color(255, 255, 255, 0))
        Circ(46, ph / 2, 25, Color(255, 255, 255, 70))
        Ico("pcoin", 46, ph / 2, 32, color_white, C.gold2)
        T(CFG.CoinName, "Tiny", 88, 26, Color(255, 255, 255, 235))
        T(FmtN(GetCoins(me)), "Big", 86, 54, color_white)
    end)

    local function TabBtn(rightX, id, label, countFn)
        surface.SetFont("TF4.Small")
        local tw = surface.GetTextSize(label) + (countFn and 58 or 34)
        local b = NewBtn(cc, rightX - tw, 25, tw, 34, function()
            if view ~= id then view = id Refresh() end
        end)
        SetP(b, function(s, bw, bh)
            local on = view == id
            if on then RR(0, 0, bw, bh, 17, Color(255, 255, 255, 255 - 40 * s.pr))
            else RR(0, 0, bw, bh, 17, Color(255, 255, 255, 70 + 40 * s.pr)) end
            T(label, "Small", 16, bh / 2, on and C.gold2 or color_white)
            if countFn then
                T(tostring(countFn()), "Tiny", bw - 14, bh / 2, on and C.gold2 or Color(255, 255, 255, 220), TEXT_ALIGN_RIGHT)
            end
        end)
        return tw
    end
    local w2 = TabBtn(w - 20, "inv", "Mon inventaire", OwnedCount)
    TabBtn(w - 20 - w2 - 8, "shop", "Boutique")

    -- recherche + filtres par catégorie
    local labels = { { id = "all", label = "Tout", count = #CFG.Shop } }
    for _, c in ipairs(order) do labels[#labels + 1] = { id = c, label = c, count = cats[c] } end

    local tb = vgui.Create("DPanel", p) tb:SetPos(0, 94) tb:SetSize(w, 200) tb.Paint = function() end
    local th = Toolbar(tb, w, labels, function() return sel end,
        function(id) sel = id Refresh() end,
        function(s) search = s Refresh() end)
    tb:SetTall(th)

    scroll = Scroll(p) scroll:SetPos(0, 94 + th) scroll:SetSize(w, h - 94 - th)

    -- fenêtre de confirmation d'achat (définitif)
    local function ConfirmBuy(d)
        local dim = vgui.Create("DPanel", p) dim:SetPos(0, 0) dim:SetSize(w, h)
        dim.IsClipPanel = true
        dim.a = 0
        dim.Paint = function(s, pw, ph)
            s.a = Lerp(FrameTime() * 12, s.a, 1)
            surface.SetDrawColor(0, 0, 0, 130 * s.a)
            surface.DrawRect(0, 0, pw, ph)
        end
        local function CloseC() if IsValid(dim) then dim:Remove() end end
        dim.OnMousePressed = CloseC

        local cw, chh = math.min(440, w - 40), 300
        local card = vgui.Create("DPanel", dim) card:SetSize(cw, chh) card:SetPos(math.floor((w - cw) / 2), math.floor((h - chh) / 2))
        card.OnMousePressed = function() end

        local after = math.max(GetCoins(me) - d.price, 0)
        local lines = Wrap("Cet achat est DÉFINITIF : aucun retour en arrière ni remboursement possible.", "TF4.Body", cw - 48)

        SetP(card, function(_, pw, ph)
            Shadow(0, 0, pw, ph, 22, 70, 26)
            RR(0, 0, pw, ph, 22, C.bg)
            T("Confirmer l'achat", "Title", pw / 2, 34, C.label, TEXT_ALIGN_CENTER)
            T(Trunc(d.name, "Name", pw - 48), "Name", pw / 2, 64, C.blue, TEXT_ALIGN_CENTER)

            local bw2 = math.floor((pw - 48 - 10) / 2)
            RR(24, 88, bw2, 64, 14, C.card)
            T("PRIX", "Tiny", 38, 106, C.gray)
            T(Trunc(FmtN(d.price), "Val", bw2 - 28), "Val", 38, 132, C.orange)
            RR(24 + bw2 + 10, 88, bw2, 64, 14, C.card)
            T("SOLDE APRÈS", "Tiny", 38 + bw2 + 10, 106, C.gray)
            T(Trunc(FmtN(after), "Val", bw2 - 28), "Val", 38 + bw2 + 10, 132, C.label)

            for k, l in ipairs(lines) do
                T(l, "Body", pw / 2, 176 + (k - 1) * 20, C.red, TEXT_ALIGN_CENTER)
            end
        end)

        local bh = 44
        local by = chh - 20 - bh
        local bw = math.floor((cw - 48 - 10) / 2)

        local cancel = NewBtn(card, 24, by, bw, bh, CloseC)
        SetP(cancel, function(s, pw, ph)
            RR(0, 0, pw, ph, ph / 2, Color(118, 118, 128, 38 + 34 * s.pr))
            T("Annuler", "Btn", pw / 2, ph / 2, C.label, TEXT_ALIGN_CENTER)
        end)

        local ok = NewBtn(card, 24 + bw + 10, by, bw, bh, function()
            net.Start("TabletF4_ShopBuy")
            net.WriteString(d.id)
            net.SendToServer()
            CloseC()
        end)
        SetP(ok, function(s, pw, ph)
            RR(0, 0, pw, ph, ph / 2, Color(0, 122, 255, 255 - 70 * s.pr))
            T("Confirmer l'achat", "Btn", pw / 2, ph / 2, color_white, TEXT_ALIGN_CENTER)
        end)
    end

    -- cartes
    local function ShopItem(d)
        local owned  = Owned(me, d.id)
        local afford = GetCoins(me) >= d.price
        return {
            name = d.name, model = d.model, ico = "bag", color = C.orange, desc = d.desc,
            l1 = FmtN(d.price) .. " " .. CFG.CoinName, l1col = afford and C.orange or C.red,
            l2 = owned and "Déjà dans votre inventaire" or (afford and "Cliquez pour acheter" or "Solde insuffisant"),
            tag = owned and "POSSÉDÉ" or nil, tagcol = C.green,
            disabled = owned or not afford,
            onclick = function() ConfirmBuy(d) end,
        }
    end

    local function InvItem(d)
        local off = Off(me, d.id)
        return {
            name = d.name, model = d.model, ico = "bag", color = off and C.gray or C.green, desc = d.desc,
            l1 = "Objet permanent", l1col = C.green,
            l2 = off and "Cliquez pour équiper" or "Cliquez pour déséquiper",
            tag = off and "RANGÉ" or "ÉQUIPÉ", tagcol = off and C.gray or C.green,
            onclick = function()
                net.Start("TabletF4_ShopEquip")
                net.WriteString(d.id)
                net.WriteBool(off)   -- true = équiper, false = déséquiper
                net.SendToServer()
            end,
        }
    end

    Refresh = function(keep)
        if not IsValid(scroll) then return end
        sig = me:GetNWString("PulseOwned", "") .. "|" .. me:GetNWString("PulseOff", "") .. "|" .. GetCoins(me)
        local pos = keep and scroll:GetVBar():GetScroll() or 0

        local sections = {}
        for _, c in ipairs(order) do
            if sel == "all" or sel == c then
                local items = {}
                for _, d in ipairs(CFG.Shop) do
                    if (d.category or "Divers") == c
                        and (search == "" or string.find(string.lower(d.name), search, 1, true))
                        and (view == "shop" or Owned(me, d.id)) then
                        items[#items + 1] = (view == "shop") and ShopItem(d) or InvItem(d)
                    end
                end
                sections[#sections + 1] = { title = c, items = items }
            end
        end
        BuildGrid(scroll, sections, aw, { ch = 150, minW = 330 })

        if pos > 0 then
            timer.Simple(0, function() if IsValid(scroll) then scroll:GetVBar():SetScroll(pos) end end)
        end
    end
    Refresh()

    -- met à jour en direct (achat, équiper/déséquiper, solde)
    p.Think = function()
        local s = me:GetNWString("PulseOwned", "") .. "|" .. me:GetNWString("PulseOff", "") .. "|" .. GetCoins(me)
        if s ~= sig then Refresh(true) end
    end
end

---------------------------------------------------------------------------
-- APPLICATION : IDENTITÉ
---------------------------------------------------------------------------
Pages.id = function(p, w, h)
    local me = LocalPlayer()
    local lw = math.floor(w * 0.52)
    local ch = math.min(h - 8, 360)
    local idnum = string.format("%010d", tonumber(util.CRC(me:SteamID() or "0")) or 0)
    local g1, g2 = Color(98, 96, 236), Color(176, 82, 222)

    -- carte d'identité (dégradé façon Wallet)
    local card = vgui.Create("DPanel", p) card:SetPos(0, 4) card:SetSize(lw, ch)
    SetP(card, function(_, pw, ph)
        RR(0, 0, pw, ph, 26, g1, g2)
        T("CARTE D'IDENTITÉ", "Tiny", 26, 28, Color(255, 255, 255, 210))
        T(CFG.ServerName .. " " .. CFG.Suffix, "Head", pw - 26, 28, color_white, TEXT_ALIGN_RIGHT)

        local arrested = me.getDarkRPVar and me:getDarkRPVar("arrested")
        local wanted = me.getDarkRPVar and me:getDarkRPVar("wanted")
        local status, scol = "Libre", C.green
        if arrested then status, scol = "Arrêté", C.red elseif wanted then status, scol = "Recherché", C.red end
        local lic = me.getDarkRPVar and me:getDarkRPVar("HasGunlicense")

        local tx, mw = 156, pw - 156 - 24
        local rows = {
            { "NOM RP", Trunc(me:Nick(), "Name", mw) },
            { "MÉTIER", Trunc(team.GetName(me:Team()), "Name", mw) },
            { "STATUT", status, scol },
            { "PORT D'ARME", lic and "Autorisé" or "Aucun", lic and C.green or nil },
        }
        for i, r in ipairs(rows) do
            local ry = 66 + (i - 1) * 46
            T(r[1], "Tiny", tx, ry, Color(255, 255, 255, 190))
            if r[3] then
                Circ(tx + 5, ry + 21, 4.5, r[3])
                T(r[2], "Name", tx + 16, ry + 21, color_white)
            else
                T(r[2], "Name", tx, ry + 21, color_white)
            end
        end

        Line(26, ph - 62, pw - 26, ph - 62, 1.2, Color(255, 255, 255, 70))
        T("N° D'IDENTIFICATION", "Tiny", 26, ph - 42, Color(255, 255, 255, 190))
        T(idnum, "Head", 26, ph - 22, color_white)
    end)
    AvatarCircle(card, 28, 66, 104, me, Mix(g1, g2, (66 + 52) / ch))

    -- colonne de droite : portefeuille + banque + PULSECOINS
    local rx = lw + 20
    local rw = w - rx
    local wh = 122
    local wal = vgui.Create("DPanel", p) wal:SetPos(rx, 4) wal:SetSize(rw, wh)
    SetP(wal, function(_, pw, ph)
        RR(0, 0, pw, ph, 20, C.card)
        local hx = math.floor(pw / 2)
        local cw = hx - 28

        local g1c, g2c = Tint(C.green)
        AppIcon(38, 30, 28, g1c, g2c, "coin")
        T("PORTEFEUILLE", "Tiny", 60, 30, C.gray)
        T(Trunc(Fmt(GetMoney(me)), "Val", cw), "Val", 20, 62, C.label)

        Line(hx, 16, hx, 78, 1, C.sep)

        local b1c, b2c = Tint(C.blue)
        AppIcon(hx + 26, 30, 28, b1c, b2c, "bank")
        T("BANQUE", "Tiny", hx + 48, 30, C.gray)
        T(Trunc(Fmt(GetBank(me)), "Val", cw), "Val", hx + 18, 62, C.label)

        Line(20, ph - 38, pw - 20, ph - 38, 1, C.sep)
        T("Salaire : " .. Fmt(GetSalary(me)), "Small", 20, ph - 19, C.green)
        T(FmtN(GetCoins(me)) .. " " .. CFG.CoinName, "Small", pw - 20, ph - 19, C.orange, TEXT_ALIGN_RIGHT)
    end)

    local acts = {
        { "Changer de nom RP",  "id",   C.indigo, function() Derma_StringRequest("Nom RP", "Entrez votre nouveau nom RP :", me:Nick(), function(t) RunConsoleCommand("darkrp", "rpname", t) end) end },
        { "Donner de l'argent", "coin", C.green,  function() Derma_StringRequest("Donner de l'argent", "Montant à donner au joueur que vous visez :", "", function(t) RunConsoleCommand("darkrp", "give", t) end) end },
        { "Jeter de l'argent",  "coin", C.orange, function() Derma_StringRequest("Jeter de l'argent", "Montant à jeter :", "", function(t) RunConsoleCommand("darkrp", "dropmoney", t) end) end },
        { "Jeter mon arme",     "gun",  C.red,    function() RunConsoleCommand("darkrp", "drop") Close() end },
        { "Vendre mes portes",  "door", C.blue,   function() RunConsoleCommand("darkrp", "unownalldoors") end },
    }
    local ay = 4 + wh + 16
    local rowH = math.Clamp(math.floor((h - ay - 4) / #acts), 36, 52)
    ListGroup(p, rx, ay, rw, rowH, acts)
end

---------------------------------------------------------------------------
-- APPLICATION : STAFF EN LIGNE
---------------------------------------------------------------------------
Pages.staff = function(p, w, h)
    local scroll = Scroll(p) scroll:SetPos(0, 0) scroll:SetSize(w, h)
    local aw = w - 12
    local sig = nil

    local function Rebuild()
        local list = {}
        for _, pl in ipairs(player.GetAll()) do
            if pl:IsAdmin() or pl:IsSuperAdmin() or CFG.StaffGroups[pl:GetUserGroup()] then list[#list + 1] = pl end
        end
        local s = ""
        for _, pl in ipairs(list) do s = s .. pl:SteamID() .. (CFG.IsOnDuty(pl) and "1" or "0") end
        if s == sig then return end
        sig = s

        scroll:Clear()
        local inner = vgui.Create("DPanel", scroll) inner:SetWide(aw) inner.Paint = function() end
        scroll:AddItem(inner)

        if #list == 0 then
            inner:SetTall(220)
            inner.Paint = function(_, pw, ph) T("Aucun membre du staff connecté", "Body", pw / 2, 90, C.gray, TEXT_ALIGN_CENTER) end
            return
        end

        local P, g, ch = 6, 14, 84
        local cols = math.max(1, math.floor((aw - 2 * P + g) / (320 + g)))
        local cw = math.floor((aw - 2 * P - g * (cols - 1)) / cols)
        for i, pl in ipairs(list) do
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            local c = vgui.Create("DPanel", inner) c:SetPos(P + col * (cw + g), P + row * (ch + g)) c:SetSize(cw, ch)
            local duty = CFG.IsOnDuty(pl)
            local lbl = duty and "EN SERVICE" or "HORS SERVICE"
            local lcol = duty and C.green or C.red
            SetP(c, function(_, pw, ph)
                RR(0, 0, pw, ph, 18, C.card)
                if not IsValid(pl) then return end
                surface.SetFont("TF4.Tiny")
                local tw = surface.GetTextSize(lbl) + 18
                T(Trunc(pl:Nick(), "Name", pw - tw - 96), "Name", 80, ph / 2 - 10, C.label)
                T(pl:GetUserGroup(), "Small", 80, ph / 2 + 12, C.gray)
                Chip(pw - tw - 14, ph / 2 - 10, lbl, lcol)
            end)
            AvatarCircle(c, 16, 14, 56, pl, C.card)
        end
        inner:SetTall(P + math.ceil(#list / cols) * (ch + g) + P)
    end
    Rebuild()
    local nxt = 0
    p.Think = function() if CurTime() > nxt then nxt = CurTime() + 3 Rebuild() end end
end

---------------------------------------------------------------------------
-- LISTE DES APPLICATIONS
---------------------------------------------------------------------------
local function AppDef(id, name, ico, col, extra)
    local c1, c2 = Tint(col)
    local a = { id = id, name = name, ico = ico, c1 = c1, c2 = c2 }
    for k, v in pairs(extra or {}) do a[k] = v end
    return a
end

local Apps = {
 --   AppDef("jobs",  "Emplois",        "jobs",  C.blue),
    AppDef("shop",  "Marché",         "shop",  C.orange),
    AppDef("id",    "Identité",       "id",    C.indigo),
    AppDef("staff", "Staff en ligne", "staff", C.green, {
        badge = function()
            local n = 0
            for _, pl in ipairs(player.GetAll()) do
                if pl:IsAdmin() or pl:IsSuperAdmin() or CFG.StaffGroups[pl:GetUserGroup()] then n = n + 1 end
            end
            return n
        end,
    }),
}

-- La boutique n'est pas dans la grille : bouton doré seul au centre de l'accueil
local StoreApp = AppDef("store", "Boutique", "bag", C.gold2)

local LinkCols = {
    discord = C.indigo,
    bag     = C.orange,
    gear    = C.gray,
    link    = C.blue,
}

---------------------------------------------------------------------------
-- ÉCRAN D'ACCUEIL
---------------------------------------------------------------------------
ShowHome = function()
    S.app = nil
    ui:Clear()
    local uw, uh = ui:GetSize()
    local me = LocalPlayer()

    local pg = vgui.Create("DPanel", ui) pg:SetPos(0, 14) pg:SetSize(uw, uh)

    local pad  = math.Clamp(math.floor(uw * 0.045), 24, 56)
    local wy   = 62
    local gap  = 16
    local wh   = math.Clamp(math.floor(uh * 0.27), 100, 160)
    local ww   = math.floor((uw - pad * 2 - gap * 2) / 3)
    local ds   = 56
    local dockH = ds + 20
    local dockTop = uh - dockH - 12
    local is   = math.Clamp(math.floor(uh * 0.15), 60, 88)
    local cell = is + 56
    local ix0  = math.floor((uw - cell * #Apps) / 2)

    -- bloc central : rangée d'apps + bouton BOUTIQUE seul en dessous
    local shW, shH = 280, 58
    local shGap = 14
    local top = wy + wh
    local blockH = (is + 32) + shGap + shH
    local iy = top + math.max(math.floor((dockTop - top - blockH) / 2), 4)
    local sy = iy + is + 32 + shGap

    -- dock : Discord | Site | Workshop
    local entries = {}
    for _, l in ipairs(CFG.Links) do entries[#entries + 1] = { l = l, w = ds } end
    local dgap = 14
    local dw = 28 - dgap
    for _, e in ipairs(entries) do dw = dw + e.w + dgap end
    local dx = math.floor((uw - dw) / 2)

    SetP(pg, function(_, w, h)
        -- en-tête
        surface.SetFont("TF4.Big")
        local hello = "Bonjour, "
        local hw = surface.GetTextSize(hello)
        T(hello, "Big", pad, 30, color_white)
        T(Trunc(me:Nick(), "Big", uw * 0.5 - hw), "Big", pad + hw, 30, Color(255, 255, 255, 215))
        LogoDraw("Logo", uw - pad, 30, "right", color_white, Color(255, 255, 255, 190))

        -- widgets
        local tcol = team.GetColor(me:Team())
        for i = 0, 2 do
            local x = pad + i * (ww + gap)
            Shadow(x, wy, ww, wh, 22, 42, 18)
            RR(x, wy, ww, wh, 22, Color(255, 255, 255, 235))
        end

        -- 1. heure / date
        local x1 = pad
        local d = os.date("*t")
        T(string.upper(DAYS[d.wday]), "Tiny", x1 + 20, wy + 22, C.red)
        T(os.date("%H:%M"), "Clock", x1 + 18, wy + wh / 2 + 2, C.label)
        T(d.day .. " " .. MONTHS[d.month], "Small", x1 + 20, wy + wh - 20, C.gray)

        -- 2. portefeuille
        local x2 = pad + (ww + gap)
        local g1, g2 = Tint(C.green)
        AppIcon(x2 + 34, wy + 30, 30, g1, g2, "coin")
        T("Portefeuille", "Label", x2 + 56, wy + 30, C.gray)
        T(Trunc(Fmt(GetMoney(me)), "Val", ww - 36), "Val", x2 + 20, wy + wh / 2 + 8, C.label)
        T("Salaire : " .. Fmt(GetSalary(me)), "Small", x2 + 20, wy + wh - 20, C.green)

        -- 3. métier
        local x3 = pad + 2 * (ww + gap)
        local b1, b2 = Tint(C.blue)
        AppIcon(x3 + 34, wy + 30, 30, b1, b2, "jobs")
        T("Métier actuel", "Label", x3 + 56, wy + 30, C.gray)
        Circ(x3 + 26, wy + wh / 2 + 8, 5, tcol)
        T(Trunc(team.GetName(me:Team()), "Val", ww - 62), "Val", x3 + 40, wy + wh / 2 + 8, C.label)
        T(#player.GetAll() .. " / " .. game.MaxPlayers() .. " en ligne", "Small", x3 + 20, wy + wh - 20, C.gray)

        -- dock
        Shadow(dx, dockTop, dw, dockH, 28, 40, 18)
        Box(dx, dockTop, dw, dockH, 28, Color(255, 255, 255, 80), nil, Color(255, 255, 255, 110), 1.2)
    end)

    -- icônes d'applications
    for i, a in ipairs(Apps) do
        local b = NewBtn(pg, ix0 + (i - 1) * cell, iy, cell, is + 32, function() ShowApp(a.id) end)
        SetP(b, function(s, bw, bh)
            local sz = is * (1 - 0.07 * s.pr)
            local cx, cy = bw / 2, is / 2
            AppIcon(cx, cy, sz, a.c1, a.c2, a.ico, 70)
            if s.pr > 0.02 then RR(cx - sz / 2, cy - sz / 2, sz, sz, sz * 0.225, Color(0, 0, 0, 55 * s.pr)) end

            if a.badge then
                local nb = a.badge()
                if nb > 0 then
                    local bx, by = cx + sz / 2 - 3, cy - sz / 2 + 3
                    Circ(bx, by, 11, C.red)
                    Arc(bx, by, 11, 1.4, 0, 360, Color(255, 255, 255, 200))
                    T(tostring(nb), "Tiny", bx, by, color_white, TEXT_ALIGN_CENTER)
                end
            end

            T(a.name, "Label", bw / 2 + 1, is + 19, Color(0, 0, 0, 80), TEXT_ALIGN_CENTER)
            T(a.name, "Label", bw / 2, is + 18, color_white, TEXT_ALIGN_CENTER)
        end)
    end

    -- BOUTIQUE : bouton doré tout seul, au milieu (entre les apps et le dock)
    local sb = NewBtn(pg, math.floor((uw - shW) / 2), sy, shW, shH, function() ShowApp("store") end)
    sb:SetTooltip("Boutique " .. CFG.CoinName)
    SetP(sb, function(s, bw, bh)
        local k = 1 - 0.04 * s.pr
        local x, y, rw, rh = bw * (1 - k) / 2, bh * (1 - k) / 2, bw * k, bh * k
        Shadow(x, y + 2, rw, rh, 20, 60, 18)
        RR(x, y, rw, rh, 20, C.gold1, C.gold2)
        RR(x + 1, y + 1, rw - 2, rh * 0.5, 19, Color(255, 255, 255, 60), Color(255, 255, 255, 0))
        Circ(36, bh / 2, 19, Color(255, 255, 255, 60))
        Arc(36, bh / 2, 19, 1.4, 0, 360, Color(255, 255, 255, 150))
        Ico("bag", 36, bh / 2, 22, color_white, C.gold2)
        T("Boutique", "Name", 66, bh / 2 - 9, color_white)
        T(FmtN(GetCoins(me)) .. " " .. CFG.CoinName, "Small", 66, bh / 2 + 11, Color(255, 255, 255, 235))
        Ico("chev", bw - 26, bh / 2, 14, Color(255, 255, 255, 220))
        if s.pr > 0.02 then RR(x, y, rw, rh, 20, Color(0, 0, 0, 40 * s.pr)) end
    end)

    -- dock : liens
    local cx = dx + 14
    for _, e in ipairs(entries) do
        local l = e.l
        local c1, c2 = Tint(LinkCols[l[3]] or C.blue)
        local lb = NewBtn(pg, cx, dockTop + 10, ds, ds, function() gui.OpenURL(l[2]) end)
        lb:SetTooltip(l[1])
        SetP(lb, function(s, bw, bh)
            local sz = ds * (1 - 0.08 * s.pr)
            AppIcon(bw / 2, bh / 2, sz, c1, c2, l[3])
            if s.pr > 0.02 then RR(bw / 2 - sz / 2, bh / 2 - sz / 2, sz, sz, sz * 0.225, Color(0, 0, 0, 55 * s.pr)) end
        end)
        cx = cx + e.w + dgap
    end

    pg:SetAlpha(0) pg:AlphaTo(255, 0.22, 0) pg:MoveTo(0, 0, 0.22, 0, 0.4)
end

---------------------------------------------------------------------------
-- OUVERTURE D'UNE APPLICATION
---------------------------------------------------------------------------
ShowApp = function(id)
    local app
    for _, a in ipairs(Apps) do if a.id == id then app = a end end
    if id == "store" then app = StoreApp end
    if not app then return end
    S.app = id
    ui:Clear()
    local uw, uh = ui:GetSize()

    local pg = vgui.Create("DPanel", ui) pg:SetPos(0, 14) pg:SetSize(uw, uh)
    SetP(pg, function(_, w, h)
        T(app.name, "Title", w / 2, 27, C.label, TEXT_ALIGN_CENTER)
        Line(0, 54, w, 54, 1, C.sep)
    end)

    -- bouton retour (comme "< Accueil" sur iPad)
    local back = NewBtn(pg, 12, 8, 120, 40, function() ShowHome() end)
    SetP(back, function(s, w, h)
        local col = Color(0, 122, 255, 255 - 150 * s.pr)
        Ico("back", 18, h / 2, 20, col)
        T("Accueil", "Btn", 34, h / 2, col)
    end)

    local content = vgui.Create("DPanel", pg)
    content:SetPos(22, 66) content:SetSize(uw - 44, uh - 66 - 6) content.Paint = function() end
    Pages[id](content, content:GetWide(), content:GetTall())

    pg:SetAlpha(0) pg:AlphaTo(255, 0.22, 0) pg:MoveTo(0, 0, 0.22, 0, 0.4)
end

---------------------------------------------------------------------------
-- LA TABLETTE
---------------------------------------------------------------------------
local function Open()
    if IsValid(frame) then frame:Remove() end
    local me = LocalPlayer()
    S.app = nil

    local MG, BZ = 40, 18
    local TH = math.Clamp(math.floor(ScrH() * 0.84), 560, 960)
    local TW = math.min(math.floor(TH * 1.42), math.floor(ScrW() * 0.94))
    local FW, FH = TW + MG * 2, TH + MG * 2
    local SW, SH = TW - BZ * 2, TH - BZ * 2
    local SBH, GBH = 34, 28

    frame = vgui.Create("DPanel")
    frame:SetSize(ScrW(), ScrH()) frame:SetPos(0, 0)
    frame:MakePopup() frame:SetKeyboardInputEnabled(true)
    frame.a = 0
    frame.Paint = function(s, w, h)
        s.a = Lerp(FrameTime() * 10, s.a, s.closing and 0 or 1)
        surface.SetDrawColor(0, 0, 0, 130 * s.a) surface.DrawRect(0, 0, w, h)
    end
    frame.OnMousePressed = function() Close() end
    frame.OnKeyCodePressed = function(_, k)
        if k == KEY_F4 or k == KEY_ESCAPE then Close() if k == KEY_ESCAPE then gui.HideGameUI() end end
    end

    tab = vgui.Create("DPanel", frame)
    tab:SetSize(FW, FH)
    tab.px = math.floor((ScrW() - FW) / 2)
    tab.py = math.floor((ScrH() - FH) / 2)
    tab:SetPos(tab.px, ScrH() + 20)
    tab:MoveTo(tab.px, tab.py, 0.45, 0, 0.3)
    surface.PlaySound("buttons/lightswitch2.wav")

    tab.OnMousePressed = function(s)
        local mx, my = s:CursorPos()
        if mx < MG or mx > MG + TW or my < MG or my > MG + TH then Close() end
    end

    SetP(tab, function(_, w, h)
        -- ombre portée
        Fill(RRPoints(MG + 10, MG + 22, TW - 20, TH - 10, 40), Color(0, 0, 0, 150), nil, 70)
        -- boutons (power en haut, volume sur le côté)
        RR(MG + TW - 120, MG - 4, 52, 6, 3, Color(170, 170, 180))
        RR(MG + TW - 2, MG + 90, 6, 38, 3, Color(170, 170, 180))
        RR(MG + TW - 2, MG + 138, 6, 38, 3, Color(170, 170, 180))
        -- cadre aluminium
        RR(MG, MG, TW, TH, 36, Color(214, 214, 220), Color(150, 150, 160))
        -- bordure noire
        RR(MG + 3, MG + 3, TW - 6, TH - 6, 33, C.bezel)
        -- caméra
        local cx, cy = MG + TW / 2, MG + BZ / 2 + 1
        Circ(cx, cy, 3.6, Color(26, 28, 40))
        Circ(cx - 0.8, cy - 0.8, 1.2, Color(120, 130, 200, 150))
    end)

    -- bouton power (haut de la tablette)
    local pwb = NewBtn(tab, MG + TW - 126, MG - 10, 64, 18, Close)
    pwb:SetTooltip("Éteindre")
    pwb.Paint = function() end

    ---------------- ÉCRAN ----------------
    scr = vgui.Create("DPanel", tab) scr:SetPos(MG + BZ, MG + BZ) scr:SetSize(SW, SH)
    -- TOUT ce qui est dessiné dans l'écran est découpé à ses bords (plus de couleurs qui dépassent)
    scr.IsClipPanel = true
    scr.ClipSelf = true

    SetP(scr, function(_, w, h)
        local app = S.app ~= nil
        if app then
            surface.SetDrawColor(C.bg) surface.DrawRect(0, 0, w, h)
        else
            -- fond d'écran dégradé
            surface.SetDrawColor(C.wall1) surface.DrawRect(0, 0, w, h)
            surface.SetMaterial(M("gui/gradient_up")) surface.SetDrawColor(C.wall2.r, C.wall2.g, C.wall2.b, 255)
            surface.DrawTexturedRect(0, 0, w, h)
            draw.NoTexture()
            Glow(w * 0.15, h * 0.1, 360, Color(255, 255, 255, 40), 260)
            Glow(w * 0.85, h * 0.18, 300, Color(90, 210, 255, 60), 220)
            Glow(w * 0.8, h * 0.95, 380, Color(255, 140, 170, 70), 240)
        end

        -- barre d'état (heure + date à gauche, batterie à droite)
        local tc = app and C.label or color_white
        surface.SetFont("TF4.Label")
        local tm = os.date("%H:%M")
        local tw = surface.GetTextSize(tm)
        T(tm, "Label", 24, SBH / 2, tc)
        T(FrDate(), "Small", 24 + tw + 12, SBH / 2, Color(tc.r, tc.g, tc.b, 200))

        local bx = w - 24 - 30
        local pct = CFG.Battery
        RR(bx, 10, 26, 13, 4, Color(tc.r, tc.g, tc.b, 90))
        RR(bx + 2, 12, math.max(22 * pct / 100, 2), 9, 2.5, pct > 20 and tc or C.red)
        RR(bx + 27, 14, 2, 5, 1, Color(tc.r, tc.g, tc.b, 120))
        T(pct .. "%", "Small", bx - 8, SBH / 2, tc, TEXT_ALIGN_RIGHT)
        -- signal
        local ping = me:Ping()
        local bars = ping < 60 and 4 or (ping < 100 and 3 or (ping < 150 and 2 or 1))
        local sx = bx - 70 - 24
        for i = 1, 4 do
            RR(sx + (i - 1) * 6, 23 - i * 3.5, 4, i * 3.5, 1.5, i <= bars and tc or Color(tc.r, tc.g, tc.b, 60))
        end
        T(CFG.OSName, "Small", sx - 10, SBH / 2, Color(tc.r, tc.g, tc.b, 200), TEXT_ALIGN_RIGHT)
    end)

    SetP(scr, function(_, w, h)
        Corners(w, h, 20, C.bezel)
    end, true)

    ui = vgui.Create("DPanel", scr) ui:SetPos(0, SBH) ui:SetSize(SW, SH - SBH - GBH) ui.Paint = function() end
    ui.IsClipPanel = true   -- les pages ne dépassent pas de la zone de contenu

    -- barre d'accueil (indicateur en bas)
    local gb = NewBtn(scr, SW / 2 - 120, SH - GBH, 240, GBH, function() if S.app then ShowHome() end end)
    SetP(gb, function(s, w, h)
        local col = S.app and Color(0, 0, 0, 80 + 120 * s.hv) or Color(255, 255, 255, 170 + 80 * s.hv)
        RR(w / 2 - 70, h / 2 - 2.5, 140, 5, 2.5, col)
    end)

    ShowHome()

    ---------------- DÉMARRAGE ----------------
    local boot = vgui.Create("DPanel", scr) boot:SetPos(0, 0) boot:SetSize(SW, SH)
    local t0, dur = CurTime(), 1.15
    SetP(boot, function(s, w, h)
        surface.SetDrawColor(0, 0, 0, 255) surface.DrawRect(0, 0, w, h)
        local f = math.Clamp((CurTime() - t0) / dur, 0, 1)
        LogoDraw("Big", w / 2, h / 2 - 16, "center", color_white, Color(255, 255, 255, 170))
        RR(w / 2 - 70, h / 2 + 30, 140, 4, 2, Color(255, 255, 255, 40))
        RR(w / 2 - 70, h / 2 + 30, math.max(140 * f, 4), 4, 2, color_white)
        Corners(w, h, 20, C.bezel)
    end)
    boot.Think = function(s)
        if CurTime() - t0 >= dur and not s.fading then
            s.fading = true
            s:AlphaTo(0, 0.35, 0, function(_, pnl) if IsValid(pnl) then pnl:Remove() end end)
        end
    end
end

---------------------------------------------------------------------------
-- REMPLACE LE F4 DE DARKRP
---------------------------------------------------------------------------
local function Override()
    if not DarkRP then return end
    DarkRP.openF4Menu   = Open
    DarkRP.closeF4Menu  = Close
    DarkRP.toggleF4Menu = function() if IsValid(frame) and not frame.closing then Close() else Open() end end
end
hook.Add("InitPostEntity", "TabletF4_Override", Override)
Override()

concommand.Add("tabletf4_open", Open)
