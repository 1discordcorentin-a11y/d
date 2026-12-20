-- oink.industries
-- lua source: addons/pulse_tablette_vendeurarme/lua/autorun/client/cl_tablette_vendeur.lua
if not CLIENT then return end
local TV = TabletteVendeur

local cart, root, screen, current, tabletEnt = {}, nil, nil, nil, nil

local function F(n, s, w) surface.CreateFont(n, { font = "Roboto", size = s, weight = w, extended = true }) end
F("TV_Huge", 72, 300) F("TV_Large", 44, 800) F("TV_Title", 26, 700) F("TV_Text", 24, 600)
F("TV_Sub", 18, 400) F("TV_Btn", 19, 700) F("TV_Time", 21, 700) F("TV_Icon", 56, 800) F("TV_Dock", 21, 800) F("TV_Label", 19, 500)

local C = {
    bg    = Color(0, 0, 0),      row  = Color(28, 28, 30),   sep   = Color(58, 58, 60),
    blue  = Color(10, 132, 255), blue2 = Color(10, 90, 190), gray  = Color(152, 152, 157),
    pill  = Color(58, 58, 60),   red   = Color(255, 69, 58), bezel = Color(10, 10, 12),
}

local function Money(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or ("$" .. string.Comma(n)) end
local function Parse(key) local c, i = key:match("^(%d+):(%d+)$") return tonumber(c), tonumber(i) end
local function CartCount() local n = 0 for _, q in pairs(cart) do n = n + q end return n end
local function CartTotal()
    local t = 0
    for key, q in pairs(cart) do
        local c, i = Parse(key)
        t = t + TV.Categories[c].items[i].price * q
    end
    return t
end
local function AddQty(c, i, d)
    local key = c .. ":" .. i
    local q = math.Clamp((cart[key] or 0) + d, 0, TV.MaxQty)
    cart[key] = q > 0 and q or nil
end

local function Close() if IsValid(root) then root:Remove() end end

-- ---------- dessin ----------
local function Tri(a, b, c, col)
    local area = (a.x * b.y - b.x * a.y) + (b.x * c.y - c.x * b.y) + (c.x * a.y - a.x * c.y)
    local pts = area < 0 and { c, b, a } or { a, b, c }
    surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly(pts)
end
local function Mask(px, py, cx, cy, r, a0, a1, col)
    local corner, prev = { x = px, y = py }, nil
    for a = a0, a1, 9 do
        local p = { x = cx + math.cos(math.rad(a)) * r, y = cy + math.sin(math.rad(a)) * r }
        if prev then Tri(corner, prev, p, col) end
        prev = p
    end
end

-- ---------- icônes dessinées (armes) ----------
local DARK = Color(0, 0, 0, 70)

local function Glyph(kind, ox, oy, s)
    local u = s / 100 * 0.84
    ox, oy = ox + s * 0.08, oy + s * 0.08
    local W = color_white
    local function B(x, y, w, h, r, col) draw.RoundedBox(r * u, ox + x * u, oy + y * u, w * u, h * u, col or W) end
    local function P(p) return { x = ox + p[1] * u, y = oy + p[2] * u } end
    local function Q(a, b, c, d, col) Tri(P(a), P(b), P(c), col or W) Tri(P(a), P(c), P(d), col or W) end

    if kind == "pistol" then
        B(24, 30, 6, 4, 1)
        B(18, 34, 66, 15, 3)
        B(84, 37, 7, 9, 1)
        B(18, 49, 46, 6, 2)
        Q({24, 49}, {42, 49}, {38, 80}, {22, 80})
        B(42, 57, 22, 3, 1) B(62, 49, 3, 11, 1)
        B(26, 38, 40, 2, 0, DARK)

    elseif kind == "rifle" then
        B(4, 40, 12, 17, 3)
        B(14, 40, 48, 12, 2)
        B(26, 35, 26, 5, 1)
        B(60, 39, 20, 10, 2)
        B(78, 42, 15, 5, 1) B(91, 40, 5, 9, 1)
        Q({36, 52}, {48, 52}, {54, 76}, {42, 76})
        Q({20, 52}, {29, 52}, {26, 72}, {17, 72})
        B(60, 44, 18, 2, 0, DARK)

    elseif kind == "smg" then
        B(10, 40, 14, 3, 1) B(10, 40, 3, 14, 1) B(10, 51, 14, 3, 1)
        B(24, 38, 40, 14, 3)
        B(30, 33, 18, 5, 1)
        B(64, 42, 16, 6, 1) B(78, 40, 6, 10, 1)
        B(40, 52, 9, 28, 1)
        Q({28, 52}, {37, 52}, {34, 74}, {25, 74})
        B(28, 44, 30, 2, 0, DARK)

    elseif kind == "sniper" then
        Q({4, 42}, {34, 46}, {34, 58}, {6, 64})
        B(30, 43, 28, 11, 2)
        B(58, 46, 38, 4, 1)
        B(94, 44, 4, 8, 1)
        B(34, 28, 30, 8, 4) B(62, 26, 7, 12, 3)
        B(38, 36, 3, 7, 0) B(54, 36, 3, 7, 0)
        B(40, 54, 7, 11, 1)
        Q({70, 50}, {73, 50}, {66, 70}, {63, 70})
        Q({78, 50}, {81, 50}, {88, 70}, {85, 70})

    elseif kind == "shotgun" then
        Q({4, 46}, {28, 42}, {28, 56}, {8, 64})
        B(26, 40, 22, 14, 2)
        B(48, 42, 46, 5, 1)
        B(48, 50, 40, 5, 2)
        B(58, 47, 20, 10, 3)
        Q({30, 54}, {37, 54}, {34, 68}, {27, 68})
        B(60, 51, 16, 2, 0, DARK)

    elseif kind == "ammo" then
        for k = 0, 2 do
            local x = 14 + k * 26
            B(x, 12, 20, 32, 10)
            B(x, 40, 20, 38, 2, Color(255, 255, 255, 215))
            B(x, 41, 20, 2, 0, DARK)
            B(x - 1, 78, 22, 6, 1)
        end

    elseif kind == "kevlar" then
        Q({28, 16}, {43, 16}, {45, 40}, {26, 40})
        Q({57, 16}, {72, 16}, {74, 40}, {55, 40})
        B(26, 34, 48, 48, 9)
        B(49, 40, 2, 40, 0, DARK)
        B(33, 52, 34, 2, 0, DARK)
        B(33, 62, 34, 2, 0, DARK)
        B(32, 69, 14, 9, 2, DARK) B(54, 69, 14, 9, 2, DARK)
    end
end

local function AppIcon(x, y, s, cat, down)
    local r = s * 0.225
    draw.RoundedBox(r, x, y, s, s, cat.c2)
    draw.RoundedBoxEx(r, x, y, s, s * 0.5, Color(cat.c1.r, cat.c1.g, cat.c1.b, 150), true, true, false, false)
    if cat.icon then Glyph(cat.icon, x, y, s) end
    if cat.text then draw.SimpleText(cat.text, s > 80 and "TV_Dock" or "TV_Btn", x + s / 2, y + s / 2, color_white, 1, 1) end
    if down then draw.RoundedBox(r, x, y, s, s, Color(0, 0, 0, 80)) end
end


local function Chevron(x, y, col)
    surface.SetDrawColor(col)
    for o = 0, 2 do
        surface.DrawLine(x + 10 + o, y - 11, x + o, y)
        surface.DrawLine(x + o, y, x + 10 + o, y + 11)
    end
end

local function Capsule(parent, x, y, w, h, label, onclick)
    local b = vgui.Create("DButton", parent)
    b:SetText("") b:SetPos(x, y) b:SetSize(w, h)
    b.Paint = function(s, bw, bh)
        draw.RoundedBox(bh / 2, 0, 0, bw, bh, s:IsDown() and Color(80, 80, 85) or C.pill)
        draw.SimpleText(label, "TV_Btn", bw / 2, bh / 2, C.blue, 1, 1)
    end
    b.DoClick = onclick
    return b
end

-- ---------- navigation ----------
local Go, HomePage, CategoryPage, CartPage

local function Nav(p, backText, backFn, showCart)
    local sw = p:GetWide()
    local back = vgui.Create("DButton", p)
    back:SetText("") back:SetPos(24, 50) back:SetSize(260, 46)
    back.Paint = function(s, w, h)
        local col = s:IsDown() and C.blue2 or C.blue
        Chevron(8, h / 2, col)
        draw.SimpleText(backText, "TV_Text", 32, h / 2, col, 0, 1)
    end
    back.DoClick = backFn
    if showCart then
        local cb = vgui.Create("DButton", p)
        cb:SetText("") cb:SetSize(240, 46) cb:SetPos(sw - 264, 50)
        cb.Paint = function(s, w, h)
            local n = CartCount()
            draw.SimpleText(n > 0 and ("Panier (" .. n .. ")") or "Panier", "TV_Text", w - 8, h / 2, s:IsDown() and C.blue2 or C.blue, 2, 1)
        end
        cb.DoClick = function() Go(CartPage) end
    end
end

local function ListScroll(p, x, y, w, h)
    local sc = vgui.Create("DScrollPanel", p)
    sc:SetPos(x, y) sc:SetSize(w, h)
    local vb = sc:GetVBar()
    vb:SetWide(6) vb:SetHideButtons(true)
    vb.Paint = nil
    vb.btnGrip.Paint = function(s, bw, bh) draw.RoundedBox(3, 0, 0, bw, bh, Color(120, 120, 125, 160)) end
    return sc
end

local function BuildRow(sc, c, i, idx, n, onChange, isCart)
    local cat, item, key = TV.Categories[c], TV.Categories[c].items[i], c .. ":" .. i
    local row = vgui.Create("DPanel", sc)
    row:Dock(TOP) row:SetTall(96)
    row.Paint = function(s, w, h)
        local top, bot = idx == 1, idx == n
        draw.RoundedBoxEx(20, 0, 0, w, h, C.row, top, top, bot, bot)
        if not bot then surface.SetDrawColor(C.sep) surface.DrawRect(100, h - 1, w - 100, 1) end
        AppIcon(18, 16, 64, cat, false)
        draw.SimpleText(item.name, "TV_Text", 100, 34, color_white, 0, 1)
        local q = cart[key]
        draw.SimpleText(isCart and (Money(item.price) .. "  ×" .. (q or 0)) or cat.name, "TV_Sub", 100, 62, C.gray, 0, 1)
        draw.SimpleText(Money(isCart and item.price * (q or 0) or item.price), "TV_Btn", w - 185, h / 2, color_white, 2, 1)
    end

    local function changed() if onChange then timer.Simple(0, onChange) end end
    local add = Capsule(row, 0, 26, 132, 44, "AJOUTER", function() AddQty(c, i, 1) changed() end)
    local minus = Capsule(row, 0, 26, 44, 44, "−", function() AddQty(c, i, -1) changed() end)
    local plus  = Capsule(row, 0, 26, 44, 44, "+", function() AddQty(c, i, 1) changed() end)
    local qtyShow = false
    row.PerformLayout = function(s, w, h)
        add:SetPos(w - 150, 26) minus:SetPos(w - 170, 26) plus:SetPos(w - 62, 26)
    end
    local oldPaint = row.Paint
    row.Paint = function(s, w, h)
        oldPaint(s, w, h)
        local q = cart[key]
        if q then draw.SimpleText(q, "TV_Btn", w - 94, h / 2, color_white, 1, 1) end
    end
    row.Think = function()
        local q = cart[key]
        add:SetVisible(not q) minus:SetVisible(q ~= nil) plus:SetVisible(q ~= nil)
    end
    return row
end

-- ---------- pages ----------
function HomePage(p)
    p.IsHome = true
    p.Paint = nil
    local sw, sh = p:GetSize()

    local wg = vgui.Create("DPanel", p)
    wg:SetPos(40, 76) wg:SetSize(sw - 80, 150)
    wg.Paint = function(s, w, h)
        draw.RoundedBox(30, 0, 0, w, h, Color(255, 255, 255, 45))
        draw.SimpleText(os.date("%H:%M"), "TV_Huge", 34, 12, color_white, 0, 0)
        draw.SimpleText(os.date("%d/%m/%Y"), "TV_Sub", 38, 112, Color(255, 255, 255, 200), 0, 0)
        draw.SimpleText("Tablette Vendeur", "TV_Title", w - 34, 52, color_white, 2, 1)
        draw.SimpleText("Boutique d'armes", "TV_Sub", w - 34, 84, Color(255, 255, 255, 200), 2, 1)
    end

    local size = 118
    local gap = (sw - 4 * size) / 5
    for ci, cat in ipairs(TV.Categories) do
        local col, rw = (ci - 1) % 4, math.floor((ci - 1) / 4)
        local b = vgui.Create("DButton", p)
        b:SetText("") b:SetSize(size, size + 36)
        b:SetPos(gap + col * (size + gap), 252 + rw * 186)
        b.Paint = function(s, w, h)
            AppIcon(0, 0, size, cat, s:IsDown())
            draw.SimpleTextOutlined(cat.name, "TV_Label", w / 2, size + 20, color_white, 1, 1, 1, Color(0, 0, 0, 70))
        end
        b.DoClick = function() Go(CategoryPage, ci) end
    end

    local dw, dh = 380, 128
    local dock = vgui.Create("DPanel", p)
    dock:SetSize(dw, dh) dock:SetPos((sw - dw) / 2, sh - dh - 40)
    dock.Paint = function(s, w, h) draw.RoundedBox(38, 0, 0, w, h, Color(255, 255, 255, 55)) end

    local cartCat  = { text = "Panier", c1 = Color(90, 230, 130), c2 = Color(40, 170, 80) }
    local closeCat = { text = "Fermer", c1 = Color(255, 110, 100), c2 = Color(210, 40, 40) }

    local bc = vgui.Create("DButton", dock)
    bc:SetText("") bc:SetSize(96, 96) bc:SetPos(46, 16)
    bc.Paint = function(s, w, h)
        AppIcon(0, 0, 96, cartCat, s:IsDown())
        local n = CartCount()
        if n > 0 then
            draw.RoundedBox(13, w - 22, -6, 28, 28, C.red)
            draw.SimpleText(n, "TV_Btn", w - 8, 8, color_white, 1, 1)
        end
    end
    bc.DoClick = function() Go(CartPage) end

    local bx = vgui.Create("DButton", dock)
    bx:SetText("") bx:SetSize(96, 96) bx:SetPos(dw - 46 - 96, 16)
    bx.Paint = function(s) AppIcon(0, 0, 96, closeCat, s:IsDown()) end
    bx.DoClick = Close
end

function CategoryPage(p, ci)
    local cat = TV.Categories[ci]
    local sw, sh = p:GetSize()
    p.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.bg)
        draw.SimpleText(cat.name, "TV_Large", 38, 112, color_white, 0, 0)
    end
    Nav(p, "Boutique", function() Go(HomePage) end, true)
    local sc = ListScroll(p, 36, 176, sw - 72, sh - 176 - 44)
    for idx = 1, #cat.items do BuildRow(sc, ci, idx, idx, #cat.items, nil, false) end
end

local function Checkout()
    if CartCount() == 0 or not IsValid(tabletEnt) then return end
    local lines = {}
    for key, q in pairs(cart) do
        local c, i = Parse(key)
        lines[#lines + 1] = { c, i, q }
    end
    net.Start("TV_Checkout")
        net.WriteEntity(tabletEnt)
        net.WriteUInt(#lines, 6)
        for _, l in ipairs(lines) do
            net.WriteUInt(l[1], 4) net.WriteUInt(l[2], 6) net.WriteUInt(l[3], 6)
        end
    net.SendToServer()
    cart = {}
    Close()
end

function CartPage(p)
    local sw, sh = p:GetSize()
    local footerH = 190
    p.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.bg)
        draw.SimpleText("Panier", "TV_Large", 38, 112, color_white, 0, 0)
        if CartCount() == 0 then
            draw.SimpleText("Votre panier est vide", "TV_Title", w / 2, h / 2 - 40, C.gray, 1, 1)
        end
    end
    Nav(p, "Boutique", function() Go(HomePage) end, false)

    local sc = ListScroll(p, 36, 176, sw - 72, sh - 176 - footerH - 56)
    local function Fill()
        if not IsValid(sc) then return end
        sc:Clear()
        local entries = {}
        for key in SortedPairs(cart) do local c, i = Parse(key) entries[#entries + 1] = { c, i } end
        for idx, e in ipairs(entries) do BuildRow(sc, e[1], e[2], idx, #entries, Fill, true) end
    end
    Fill()

    local ft = vgui.Create("DPanel", p)
    ft:SetPos(36, sh - footerH - 44) ft:SetSize(sw - 72, footerH)
    ft.Paint = function(s, w, h)
        draw.RoundedBox(20, 0, 0, w, 100, C.row)
        surface.SetDrawColor(C.sep) surface.DrawRect(20, 49, w - 20, 1)
        draw.SimpleText("Total", "TV_Text", 24, 25, color_white, 0, 1)
        draw.SimpleText(Money(CartTotal()), "TV_Text", w - 24, 25, color_white, 2, 1)
        draw.SimpleText("Votre solde", "TV_Sub", 24, 75, C.gray, 0, 1)
        draw.SimpleText(Money(LocalPlayer():getDarkRPVar("money") or 0), "TV_Sub", w - 24, 75, C.gray, 2, 1)
    end
    local pay = vgui.Create("DButton", ft)
    pay:SetText("") pay:SetPos(0, 116) pay:SetSize(sw - 72, 70)
    pay.Paint = function(s, w, h)
        local n, tot = CartCount(), CartTotal()
        local poor = tot > (LocalPlayer():getDarkRPVar("money") or 0)
        local ok = n > 0 and not poor
        draw.RoundedBox(20, 0, 0, w, h, ok and (s:IsDown() and C.blue2 or C.blue) or C.pill)
        local label = n == 0 and "Panier vide" or (poor and "Solde insuffisant" or ("Payer  " .. Money(tot)))
        draw.SimpleText(label, "TV_Title", w / 2, h / 2, ok and color_white or C.gray, 1, 1)
    end
    pay.DoClick = function()
        if CartCount() > 0 and CartTotal() <= (LocalPlayer():getDarkRPVar("money") or 0) then Checkout() end
    end
end

function Go(builder, ...)
    if IsValid(current) then current:Remove() end
    current = vgui.Create("DPanel", screen)
    current:SetSize(screen:GetSize())
    current:SetAlpha(0) current:AlphaTo(255, 0.18, 0)
    builder(current, ...)
    if IsValid(screen.ind) then screen.ind:MoveToFront() end
end

-- ---------- fenêtre ----------
local function OpenTablet(ent)
    if IsValid(root) then root:Remove() end
    tabletEnt = ent

    local W = math.min(ScrW() - 80, 1100)
    local H = math.floor(W * 0.74)
    if H > ScrH() - 60 then H = ScrH() - 60 W = math.floor(H / 0.74) end
    local bz, R = 26, 26

    root = vgui.Create("DPanel")
    root:SetSize(ScrW(), ScrH()) root:SetPos(0, 0) root:MakePopup()
    root:SetAlpha(0) root:AlphaTo(255, 0.2, 0)
    root.Paint = function(s, w, h) surface.SetDrawColor(0, 0, 0, 110) surface.DrawRect(0, 0, w, h) end
    root.OnMousePressed = function() Close() end

    local tab = vgui.Create("DPanel", root)
    tab:SetSize(W, H) tab:SetPos((ScrW() - W) / 2, (ScrH() - H) / 2)
    tab.Paint = function(s, w, h)
        draw.RoundedBox(52, 0, 0, w, h, Color(75, 75, 80))
        draw.RoundedBox(50, 2, 2, w - 4, h - 4, C.bezel)
        draw.RoundedBox(4, w / 2 - 4, 9, 8, 8, Color(30, 30, 45))
    end
    root.OnKeyCodePressed = function(s, key) if key == KEY_ESCAPE then gui.HideGameUI() Close() end end
    root.Think = function()
        if not IsValid(tabletEnt) or tabletEnt:GetPos():DistToSqr(LocalPlayer():GetPos()) > (TV.UseDistance + 50) ^ 2 then Close() end
    end

    screen = vgui.Create("DPanel", tab)
    screen:SetPos(bz, bz) screen:SetSize(W - bz * 2, H - bz * 2)
    screen.Paint = function(s, w, h)
        local c1, c2 = Color(60, 50, 190), Color(235, 80, 130)
        for y = 0, h, 4 do
            local f = y / h
            surface.SetDrawColor(Lerp(f, c1.r, c2.r), Lerp(f, c1.g, c2.g), Lerp(f, c1.b, c2.b), 255)
            surface.DrawRect(0, y, w, 4)
        end
    end
    screen.PaintOver = function(s, w, h)
        -- barre d'état
        draw.SimpleText(os.date("%H:%M"), "TV_Time", 46, 24, color_white, 0, 1)
        local x = w - 150
        for i = 1, 3 do draw.RoundedBox(1, x + (i - 1) * 8, 30 - i * 4 - 1, 5, i * 4 + 1, color_white) end
        local bx = w - 100
        draw.RoundedBox(5, bx, 14, 36, 17, Color(255, 255, 255, 90))
        draw.RoundedBox(3, bx + 2, 16, 32, 13, color_white)
        draw.RoundedBox(1, bx + 37, 19, 3, 7, Color(255, 255, 255, 120))
        -- indicateur d'accueil
        draw.RoundedBox(3, w / 2 - 90, h - 16, 180, 6, Color(255, 255, 255, 230))
        -- coins arrondis de l'écran
        Mask(0, 0, R, R, R, 180, 270, C.bezel)
        Mask(w, 0, w - R, R, R, 270, 360, C.bezel)
        Mask(w, h, w - R, h - R, R, 0, 90, C.bezel)
        Mask(0, h, R, h - R, R, 90, 180, C.bezel)
    end

    local w, h = screen:GetSize()
    local ind = vgui.Create("DButton", screen)
    ind:SetText("") ind:SetSize(260, 34) ind:SetPos(w / 2 - 130, h - 34)
    ind.Paint = nil
    ind.DoClick = function()
        if IsValid(current) and current.IsHome then Close() else Go(HomePage) end
    end
    screen.ind = ind

    Go(HomePage)
end

net.Receive("TV_Open", function() OpenTablet(net.ReadEntity()) end)

