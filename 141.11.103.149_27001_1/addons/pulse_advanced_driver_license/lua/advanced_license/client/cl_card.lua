-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_card.lua
--[[-------------------------------------------------------------------------
    Carte de permis 2D + moteur de rendu partagé avec la carte 3D (SWEP)
    Les données affichées proviennent exclusivement du serveur.
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

local cardBg = Material("pulse_license/card_bg.png", "smooth mips")
local gradLeft = Material("vgui/gradient-l")

-- ===========================================================================
--  Rendu d'une carte (utilisable en 2D et en 3D2D)
--  card : { holder, sid, server, country, licenses = {...} }
--  lic  : entrée de card.licenses à afficher
--  opts : { fonts = {big, mid, small, tiny}, noPhoto, scissor = {sx, sy}, time }
-- ===========================================================================
function PulseDL.CardPhotoRect(w, h)
    return math.floor(w * 0.045), math.floor(h * 0.27), math.floor(w * 0.25), math.floor(h * 0.50)
end

function PulseDL.PaintCard(w, h, card, lic, opts)
    opts = opts or {}
    local f = opts.fonts or { big = "PulseDL.24b", mid = "PulseDL.16b", small = "PulseDL.14", tiny = "PulseDL.12", label = "PulseDL.12b" }
    local catCol = PulseDL.CategoryColor(lic and lic.category)
    local acc = PulseDL.GetAccent()
    local r = math.floor(h * 0.06)

    -- Fond
    draw.RoundedBox(r, 0, 0, w, h, Color(236, 240, 247))
    if cardBg and not cardBg:IsError() then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(cardBg)
        surface.DrawTexturedRect(0, 0, w, h)
    end
    surface.SetDrawColor(catCol.r, catCol.g, catCol.b, 40)
    surface.SetMaterial(UI.GradRight)
    surface.DrawTexturedRect(w * 0.3, 0, w * 0.7, h)

    -- Motif de sécurité (ondes fines)
    surface.SetDrawColor(catCol.r, catCol.g, catCol.b, 35)
    local step = math.max(3, math.floor(w / 60))
    for k = 0, 5 do
        local base = h * (0.3 + k * 0.11)
        local px, py = 0, base
        for x = step, w, step do
            local y = base + math.sin(x / w * math.pi * 4 + k) * h * 0.03
            surface.DrawLine(px, py, x, y)
            px, py = x, y
        end
    end

    -- Bandeau supérieur
    local bandH = math.floor(h * 0.2)
    draw.RoundedBoxEx(r, 0, 0, w, bandH, catCol, true, true, false, false)
    surface.SetDrawColor(0, 0, 0, 50)
    surface.SetMaterial(UI.GradDown)
    surface.DrawTexturedRect(0, 0, w, bandH)
    draw.SimpleText(card.country or PulseDL.Config.CardCountry, f.tiny, w * 0.045, bandH * 0.32, Color(255, 255, 255, 210), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("PERMIS DE CONDUIRE", f.big, w * 0.045, bandH * 0.68, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Pastille de catégorie
    local bs = math.floor(bandH * 0.78)
    local bx, by = w - bs - w * 0.035, (bandH - bs) / 2
    draw.RoundedBox(math.floor(bs * 0.22), bx, by, bs, bs, Color(255, 255, 255, 235))
    local cat = lic and PulseDL.GetCategory(lic.category)
    draw.SimpleText(cat and cat.short or (lic and string.upper(lic.category or "?") or "?"), f.big, bx + bs / 2, by + bs / 2, catCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(card.server or PulseDL.Config.ServerName, f.label, bx - w * 0.02, bandH / 2, Color(255, 255, 255, 220), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- Cadre photo
    local px, py, pw, ph = PulseDL.CardPhotoRect(w, h)
    draw.RoundedBox(math.floor(r * 0.6), px - 2, py - 2, pw + 4, ph + 4, Color(255, 255, 255, 255))
    if opts.noPhoto then
        draw.RoundedBox(math.floor(r * 0.5), px, py, pw, ph, Color(200, 206, 218))
        UI.Circle(px + pw / 2, py + ph * 0.38, pw * 0.2, Color(150, 158, 175))
        draw.RoundedBoxEx(math.floor(pw * 0.3), px + pw * 0.18, py + ph * 0.62, pw * 0.64, ph * 0.38, Color(150, 158, 175), true, true, false, false)
    end

    -- Champs
    local fx = px + pw + w * 0.04
    local fy = py - h * 0.01
    local lineH = h * 0.125
    local dark, dim = Color(25, 30, 42), Color(100, 108, 125)
    local function Field(label, value, x, y, font)
        draw.SimpleText(label, f.label, x, y, dim)
        draw.SimpleText(value, font or f.mid, x, y + h * 0.045, dark)
    end
    surface.SetFont(f.mid)
    Field("1. NOM / PRÉNOM", UI.Ellipsis(lic and lic.holder ~= "" and lic.holder or card.holder or "—", f.mid, w - fx - w * 0.04), fx, fy)
    Field("2. N° DE PERMIS", lic and lic.number or "••••••••", fx, fy + lineH)
    Field("3. DÉLIVRÉ LE", lic and PulseDL.FormatDate(lic.issued) or "—", fx, fy + lineH * 2)
    Field("4. EXPIRE LE", lic and ((lic.expires or 0) > 0 and PulseDL.FormatDate(lic.expires) or "Permanent") or "—", fx + w * 0.24, fy + lineH * 2)
    Field("5. CATÉGORIE", cat and cat.name or PulseDL.CategoryName(lic and lic.category), fx, fy + lineH * 3)
    Field("6. STEAMID64", card.sid or "—", fx, fy + lineH * 4, f.small)

    -- Points
    local by2 = h * 0.86
    if lic and lic.max_points then
        draw.SimpleText("POINTS", f.label, px, by2, dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetFont(f.label)
        local lw = surface.GetTextSize("POINTS ")
        local dotsX = px + lw + w * 0.01
        local maxP = math.max(1, lic.max_points)
        local dotW = math.min(w * 0.022, (w * 0.42) / maxP)
        for i = 1, maxP do
            local filled = i <= (lic.points or 0)
            local col = filled and (lic.points <= maxP * 0.25 and Color(235, 77, 75) or catCol) or Color(190, 196, 208)
            draw.RoundedBox(math.floor(dotW * 0.3), dotsX + (i - 1) * (dotW * 1.25), by2 - dotW * 0.5, dotW, dotW, col)
        end
        draw.SimpleText((lic.points or 0) .. "/" .. maxP, f.mid, dotsX + maxP * dotW * 1.25 + w * 0.01, by2, dark, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if lic and lic.code then
        draw.SimpleText("CODE " .. lic.code, f.label, w - w * 0.035, by2, dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- Statut (bandeau si non valide)
    if lic and lic.status and lic.status ~= "valid" then
        local col = PulseDL.StatusColor(lic.status)
        local sy = h * 0.5 - h * 0.08
        surface.SetDrawColor(col.r, col.g, col.b, 200)
        surface.DrawRect(0, sy, w, h * 0.16)
        draw.SimpleText(string.upper(PulseDL.StatusLabel(lic.status)), f.big, w / 2, sy + h * 0.08, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Reflet holographique (2D uniquement)
    if opts.scissor then
        local t = (opts.time or RealTime()) % 4 / 4
        local sx, sy = opts.scissor[1], opts.scissor[2]
        render.SetScissorRect(sx, sy, sx + w, sy + h, true)
        local hx = -w * 0.5 + t * w * 2
        surface.SetDrawColor(255, 255, 255, 40)
        surface.SetMaterial(UI.GradRight)
        surface.DrawTexturedRect(hx, 0, w * 0.15, h)
        surface.SetMaterial(gradLeft)
        surface.DrawTexturedRect(hx + w * 0.15, 0, w * 0.15, h)
        render.SetScissorRect(0, 0, 0, 0, false)
    end
end

-- ===========================================================================
--  Panneau carte 2D avec photo (avatar Steam ou modèle)
-- ===========================================================================
local CARD = {}

function CARD:Init()
    self.Card, self.Index = nil, 1
    self.slide = 0
end

function CARD:SetCard(card, index)
    self.Card = card
    self.Index = index or 1
    if IsValid(self.Photo) then self.Photo:Remove() end
    if PulseDL.Cfg("CardPhoto") == "model" and card.model then
        local mp = vgui.Create("DModelPanel", self)
        mp:SetModel(card.model)
        mp:SetMouseInputEnabled(false)
        mp:SetFOV(22)
        mp.LayoutEntity = function() end
        local ent = mp:GetEntity()
        if IsValid(ent) then
            local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
            local head = bone and ent:GetBonePosition(bone) or Vector(0, 0, 64)
            mp:SetLookAt(head)
            mp:SetCamPos(head + Vector(40, 0, 2))
            ent:SetEyeTarget(head + Vector(40, 0, 2))
        end
        self.Photo = mp
    else
        local av = vgui.Create("AvatarImage", self)
        av:SetSteamID(card.sid or "0", 184)
        av:SetMouseInputEnabled(false)
        self.Photo = av
    end
    self:InvalidateLayout(true)
end

function CARD:GetLicense()
    return self.Card and self.Card.licenses and self.Card.licenses[self.Index]
end

function CARD:PerformLayout(w, h)
    if IsValid(self.Photo) then
        local px, py, pw, ph = PulseDL.CardPhotoRect(w, h)
        self.Photo:SetPos(px, py)
        self.Photo:SetSize(pw, ph)
    end
end

function CARD:Paint(w, h)
    if not self.Card then return end
    UI.Shadow(math.floor(h * 0.06), 0, 0, w, h, 6)
    local sx, sy = self:LocalToScreen(0, 0)
    PulseDL.PaintCard(w, h, self.Card, self:GetLicense(), {
        scissor = { sx, sy },
        fonts = { big = UI.Font(26 * w / S(600), true), mid = UI.Font(17 * w / S(600), true), small = UI.Font(14 * w / S(600)), tiny = UI.Font(12 * w / S(600)), label = UI.Font(12 * w / S(600), true) },
    })
end

vgui.Register("PulseDL.CardPanel", CARD, "DPanel")

-- ===========================================================================
--  Fenêtre d'affichage de la carte
-- ===========================================================================
function PulseDL.OpenCard(card)
    if IsValid(PulseDL.CardFrame) then PulseDL.CardFrame:Remove() end
    local own = card.sid == LocalPlayer():SteamID64() and not card.presentedBy
    local sub = card.presentedBy and ("Présenté par " .. card.presentedBy) or "Votre carte de permis de conduire"
    local f = PulseDL.CreateFrame(720, 660, "Permis de conduire", sub, "card")
    PulseDL.CardFrame = f

    -- Sélecteur de catégorie
    local tabs = vgui.Create("DPanel", f)
    tabs:Dock(TOP)
    tabs:SetTall(S(40))
    tabs:DockMargin(S(24), S(16), S(24), 0)
    tabs.Paint = nil

    -- Barre d'actions et bandeau d'authenticité ancrés en bas,
    -- la carte occupe l'espace restant (jamais coupée ni superposée)
    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(24), S(12), S(24), S(20))
    bar.Paint = nil

    local auth = vgui.Create("DPanel", f)
    auth:Dock(BOTTOM)
    auth:SetTall(S(64))
    auth:DockMargin(S(24), S(12), S(24), 0)

    local holder = vgui.Create("DPanel", f)
    holder:Dock(FILL)
    holder:DockMargin(S(24), S(12), S(24), 0)
    holder.Paint = nil

    local cp = vgui.Create("PulseDL.CardPanel", holder)
    cp:SetCard(card, 1)
    holder.PerformLayout = function(_, w, h)
        local cw = math.min(w - S(20), (h - S(10)) * 1.585)
        local ch = cw / 1.585
        cp:SetSize(cw, ch)
        cp:SetPos((w - cw) / 2 + (cp.offset or 0), (h - ch) / 2)
    end

    local function Select(i)
        if i == cp.Index then return end
        cp.Index = i
        cp.offset = (i > (cp.lastIndex or 1)) and S(40) or -S(40)
        cp.lastIndex = i
        cp:SetAlpha(0)
        cp:AlphaTo(255, 0.25)
    end
    cp.Think = function(p)
        if p.offset and math.abs(p.offset) > 0.5 then
            p.offset = Lerp(FrameTime() * 10, p.offset, 0)
            holder:InvalidateLayout()
        end
    end

    for i, l in ipairs(card.licenses) do
        local c = PulseDL.GetCategory(l.category)
        local b = PulseDL.Button(tabs, c and c.short or string.upper(l.category), "ghost", nil, function() Select(i) end)
        b:Dock(LEFT)
        b:DockMargin(0, 0, S(8), 0)
        b:SetWide(S(64))
        local basePaint = b.Paint
        b.Paint = function(btn, w, h)
            btn.Style = (cp.Index == i) and PulseDL.CategoryColor(l.category) or "ghost"
            basePaint(btn, w, h)
        end
    end

    -- Bandeau d'authenticité
    auth.Paint = function(_, w, h)
        local col = UI.Col("Success")
        draw.RoundedBox(S(10), 0, 0, w, h, UI.Alpha(col, 25))
        draw.RoundedBox(S(10), 0, 0, S(4), h, col)
        UI.DrawIcon("shield", S(18), h / 2 - S(14), S(28), col)
        draw.SimpleText("Document authentique", "PulseDL.18b", S(60), h / 2 - S(2), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("Données certifiées par le registre de " .. (card.server or "") .. " le " .. PulseDL.FormatDateTime(card.verifiedAt), "PulseDL.14", S(60), h / 2 + S(2), UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local l = cp:GetLicense()
        if l then
            UI.Badge(PulseDL.StatusLabel(l.status), w - S(16), h / 2 - S(11), PulseDL.StatusColor(l.status), "PulseDL.14b", TEXT_ALIGN_RIGHT)
        end
    end

    -- Actions
    local close = PulseDL.Button(bar, "Fermer", "ghost", nil, function() f:Close() end)
    close:Dock(RIGHT)
    close:SetWide(S(130))

    if own then
        local present = PulseDL.Button(bar, "Présenter au joueur visé", "accent", "user", function()
            PulseDL.Request("card_present", {})
            f:Close()
        end)
        present:Dock(LEFT)
        present:SetWide(S(250))
    end
    if card.canVerify then
        local verify = PulseDL.Button(bar, "Vérifier l'authenticité", "success", "shield", function()
            local l = cp:GetLicense()
            if l then PulseDL.Request("police_verify", { number = l.number, code = l.code }) end
        end)
        verify:Dock(LEFT)
        verify:DockMargin(own and S(10) or 0, 0, 0, 0)
        verify:SetWide(S(230))
    end
    return f
end

PulseDL.NetReceive("open_card", function(card)
    if not istable(card.licenses) or #card.licenses == 0 then return end
    PulseDL.OpenCard(card)
end)

-- Résultat d'une vérification d'authenticité (police / admin)
PulseDL.NetReceive("police_verify_result", function(d)
    local f = PulseDL.CreateFrame(520, 400, "Vérification d'un permis", "N° " .. tostring(d.query or ""), "shield")
    local p = vgui.Create("DPanel", f)
    p:Dock(FILL)
    p:DockMargin(S(20), S(16), S(20), S(16))
    p.Paint = function(_, w, h)
        local ok = d.found and d.authentic
        local col = ok and UI.Col("Success") or UI.Col("Danger")
        draw.RoundedBox(S(10), 0, 0, w, S(80), UI.Alpha(col, 30))
        UI.DrawIcon(ok and "check" or "cross", S(20), S(22), S(36), col)
        local title = not d.found and "Permis inconnu du registre" or (d.authentic and "Carte authentique" or "Carte FALSIFIÉE")
        local sub = not d.found and "Ce numéro ne correspond à aucun permis délivré." or (d.authentic and "Le code de sécurité correspond au registre." or "Le code de sécurité ne correspond pas au registre.")
        draw.SimpleText(title, "PulseDL.22b", S(72), S(40), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sub, "PulseDL.14", S(72), S(42), UI.Col("TextDim"))
        if d.found then
            local y = S(100)
            local function Line(label, value, vcol)
                draw.SimpleText(label, "PulseDL.16", 0, y, UI.Col("TextDim"))
                draw.SimpleText(value, "PulseDL.16b", w, y, vcol or UI.Col("Text"), TEXT_ALIGN_RIGHT)
                y = y + S(28)
            end
            Line("Titulaire", d.holder or "—")
            Line("Catégorie", PulseDL.CategoryName(d.category))
            Line("Statut", PulseDL.StatusLabel(d.status), PulseDL.StatusColor(d.status))
            Line("Points", (d.points or 0) .. " / " .. (d.max_points or 0))
            Line("Délivré le", PulseDL.FormatDate(d.issued))
            Line("Expire le", (d.expires or 0) > 0 and PulseDL.FormatDate(d.expires) or "Permanent")
        end
    end
end)

