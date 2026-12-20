-- oink.industries
-- lua source: addons/pulse_mdt/lua/autorun/client/cl_mdt.lua
--[[---------------------------------------------------------
    PULSE RP - Tablette MDT : CLIENT (interface)
-----------------------------------------------------------]]

if not CLIENT then return end

MDT = MDT or {}
MDT.Roster = MDT.Roster or {}
MDT.Calls = MDT.Calls or {}
MDT.RecordList = MDT.RecordList or {}
MDT.Stats = MDT.Stats or { total = 0, byType = {}, recent = {}, rate = 0, done = 0, base = 0, today = 0, mine = 0 }
MDT.TimeOffset = 0
MDT.Toasts = MDT.Toasts or {}

local C = {
    bg     = Color(13, 16, 21),
    bg2    = Color(17, 21, 28),
    panel  = Color(22, 27, 35),
    panel2 = Color(33, 40, 52),
    line   = Color(48, 56, 70),
    text   = Color(226, 231, 239),
    sub    = Color(132, 142, 158),
    accent = Color(64, 120, 180),
    gold   = Color(201, 162, 75),     -- or : réservé au sceau et au badge
    navy   = Color(10, 17, 32),
    ok     = Color(72, 148, 102),
    warn   = Color(201, 152, 48),
    bad    = Color(178, 62, 58),
    urgent = Color(52, 24, 26),
}

surface.CreateFont("MDT.Logo",  { font = "Roboto", size = 26, weight = 900, extended = true })
surface.CreateFont("MDT.Huge",  { font = "Roboto", size = 44, weight = 800, extended = true })
surface.CreateFont("MDT.Title", { font = "Roboto", size = 26, weight = 800, extended = true })
surface.CreateFont("MDT.H2",    { font = "Roboto", size = 20, weight = 700, extended = true })
surface.CreateFont("MDT.Text",  { font = "Roboto", size = 17, weight = 500, extended = true })
surface.CreateFont("MDT.Small", { font = "Roboto", size = 14, weight = 600, extended = true })
surface.CreateFont("MDT.Big",   { font = "Roboto", size = 38, weight = 800, extended = true })
surface.CreateFont("MDT.Name",  { font = "Roboto", size = 28, weight = 800, extended = true })
surface.CreateFont("MDT.Agency",{ font = "Roboto", size = 21, weight = 900, extended = true })

local function noop() end

-- coins quasi carrés (style institutionnel) : rayon plafonné à 4 px
local function RB(r, ...) return draw.RoundedBox(math.min(r, 4), ...) end
local function RBx(r, ...) return draw.RoundedBoxEx(math.min(r, 4), ...) end

---------------------------------------------------------------
---------------------------------------------------------------
-- Données
---------------------------------------------------------------
function MDT.Me()
    local sid = MDT.SID(LocalPlayer())
    for _, e in ipairs(MDT.Roster) do
        if e.sid == sid then return e end
    end
end

function MDT.Refresh(kind)
    if IsValid(MDT.Frame) and IsValid(MDT.PageObj) and MDT.PageObj.OnData then
        MDT.PageObj:OnData(kind)
    end
end

local function AgeText(t)
    local s = (os.time() - MDT.TimeOffset) - t
    if s < 60 then return "à l'instant" end
    if s < 3600 then return "il y a " .. math.floor(s / 60) .. " min" end
    return "il y a " .. math.floor(s / 3600) .. " h"
end

function MDT.RequestRecords(filter, query)
    net.Start("MDT_ListRecords")
    net.WriteString(filter or "")
    net.WriteString(query or "")
    net.SendToServer()
end

function MDT.RequestRecord(id)
    net.Start("MDT_GetRecord")
    net.WriteUInt(id, 32)
    net.SendToServer()
end

function MDT.SendCall(text, urgent)
    net.Start("MDT_CreateCall")
    net.WriteString(text or "")
    net.WriteBool(urgent or false)
    net.SendToServer()
end

function MDT.PromptCall(urgent)
    Derma_StringRequest(
        urgent and "APPEL URGENT sur ma position" or "Appel sur ma position",
        "Décris la situation (les autres unités verront ta position) :",
        "",
        function(txt) MDT.SendCall(txt, urgent) end,
        nil, "Envoyer", "Annuler"
    )
end

function MDT.ToggleHidden()
    net.Start("MDT_ToggleHidden")
    net.SendToServer()
end

function MDT.VerifyLicense()
    MDT.Close()
    timer.Simple(0.1, function()
        if IsValid(LocalPlayer()) then LocalPlayer():ConCommand("say /verifierpermis") end
    end)
end

-- Donne ta carte (commande DarkRP !carte)
function MDT.GiveCard()
    if IsValid(LocalPlayer()) then LocalPlayer():ConCommand("say !carte") end
end

function MDT.SetUnit(unitId, sids)
    sids = sids or {}
    net.Start("MDT_SetUnit")
    net.WriteString(unitId)
    net.WriteUInt(#sids, 8)
    for _, s in ipairs(sids) do net.WriteString(s) end
    net.SendToServer()
end

---------------------------------------------------------------
-- Signatures (obligatoires pour valider un dossier) - stockées côté client
---------------------------------------------------------------
local SIG_FILE = "pulse_mdt_signatures.txt"
local SigFields = {
    { "prenom",    "Prénom" },
    { "nom",       "Nom" },
    { "matricule", "Matricule / Badge" },
    { "grade",     "Grade" },
    { "service",   "Service / Unité" },
    { "tel",       "Téléphone" },
}
local SigRequired = {}
for _, f in ipairs(MDT.Config.SignatureRequired or {}) do SigRequired[f[1]] = true end

-- Grade en direct (police_progression)
function MDT.MyRank()
    return MDT.GetRank(LocalPlayer())
end

-- Force le grade automatique dans toutes les signatures en mémoire
function MDT.SyncGrade()
    if not MDT.Sigs then return end
    local g, bd = MDT.MyRank(), MDT.GetBadge(LocalPlayer())
    for _, s in ipairs(MDT.Sigs.list) do
        if g ~= "" then s.grade = g end
        if bd ~= "" then s.matricule = bd end     -- badge unique attribué automatiquement
    end
end

-- force = true : relit le fichier. Sinon on garde la version en mémoire (évite les copies périmées)
function MDT.LoadSigs(force)
    if MDT.Sigs and not force then MDT.SyncGrade() return end
    local raw = file.Read(SIG_FILE, "DATA")
    local t = raw and util.JSONToTable(raw)
    if t and istable(t.list) and #t.list > 0 then
        MDT.Sigs = t
    else
        MDT.Sigs = { default = 1, list = { { name = "Ma signature" } } }
    end
    MDT.Sigs.default = math.Clamp(tonumber(MDT.Sigs.default) or 1, 1, #MDT.Sigs.list)
    MDT.SyncGrade()
end

function MDT.SaveSigs()
    file.Write(SIG_FILE, util.TableToJSON(MDT.Sigs))
end

local function BuildSigText(sig)
    if not sig then return "" end
    local lines = {}
    local full = string.Trim((sig.prenom or "") .. " " .. (sig.nom or ""))
    if full ~= "" then lines[#lines + 1] = "Agent : " .. full end
    if (sig.matricule or "") ~= "" then lines[#lines + 1] = "Matricule : " .. sig.matricule end
    if (sig.grade or "") ~= "" then lines[#lines + 1] = "Grade : " .. sig.grade end
    if (sig.service or "") ~= "" then lines[#lines + 1] = "Service : " .. sig.service end
    if (sig.tel or "") ~= "" then lines[#lines + 1] = "Téléphone : " .. sig.tel end
    if (sig.extra or "") ~= "" then lines[#lines + 1] = sig.extra end
    return table.concat(lines, "\n")
end

---------------------------------------------------------------
-- Réception réseau
---------------------------------------------------------------
net.Receive("MDT_Roster", function()
    MDT.Roster = net.ReadTable()
    MDT.Refresh("roster")
end)

net.Receive("MDT_Calls", function()
    local t = net.ReadTable()
    MDT.Calls = t.calls or {}
    MDT.TimeOffset = os.time() - (t.now or os.time())
    MDT.Refresh("calls")
end)

net.Receive("MDT_Records", function()
    local len = net.ReadUInt(32)
    local data = net.ReadData(len)
    local json = util.Decompress(data)
    local t = json and util.JSONToTable(json) or {}
    MDT.RecordList = t.list or {}
    MDT.RecordsCapped = t.capped
    MDT.Refresh("records")
end)

net.Receive("MDT_Record", function()
    MDT.CurrentRecord = net.ReadTable()
    MDT.Refresh("record")
end)

net.Receive("MDT_Stats", function()
    MDT.Stats = net.ReadTable()
    MDT.Refresh("stats")
end)

net.Receive("MDT_Dirty", function()
    MDT.Refresh("dirty")
end)

net.Receive("MDT_Msg", function()
    local text = net.ReadString()
    local bad = net.ReadBool()
    chat.AddText(bad and C.bad or C.accent, "[MDT] ", color_white, text)
end)

net.Receive("MDT_Alert", function()
    local a = net.ReadTable()
    local label = a.urgent and "APPEL URGENT" or "Nouvel appel"
    chat.AddText(a.urgent and C.bad or C.accent, "[MDT] ", color_white, string.format("%s #%d de %s : %s", label, a.id, a.caller, a.text))
    surface.PlaySound(a.urgent and "ambient/alarms/warningbell1.wav" or "buttons/button17.wav")
    MDT.Toasts[#MDT.Toasts + 1] = { t = CurTime(), urgent = a.urgent, title = string.format("%s #%d — %s", label, a.id, a.caller), text = a.text }
end)

---------------------------------------------------------------
-- HUD : alertes + point de navigation vers les appels pris
---------------------------------------------------------------
hook.Add("HUDPaint", "MDT_HUD", function()
    local me = LocalPlayer()
    if not IsValid(me) or not MDT.IsCop(me) then return end
    local sid = MDT.SID(me)

    -- Points d'appel pris
    for _, c in ipairs(MDT.Calls) do
        if c.takers and c.takers[sid] and c.pos then
            local sp = (c.pos + Vector(0, 0, 70)):ToScreen()
            local x = math.Clamp(sp.x, 50, ScrW() - 50)
            local y = math.Clamp(sp.y, 50, ScrH() - 50)
            local col = c.urgent and C.bad or C.warn
            draw.NoTexture()
            surface.SetDrawColor(col)
            surface.DrawPoly({ { x = x, y = y - 14 }, { x = x + 14, y = y }, { x = x, y = y + 14 }, { x = x - 14, y = y } })
            local meters = math.floor(me:GetPos():Distance(c.pos) * 0.01905)
            draw.SimpleTextOutlined("APPEL #" .. c.id, "MDT.Small", x, y - 28, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
            draw.SimpleTextOutlined(meters .. " m", "MDT.Small", x, y + 26, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        end
    end

    -- Notifications
    local y = 90
    for i = #MDT.Toasts, 1, -1 do
        local t = MDT.Toasts[i]
        local age = CurTime() - t.t
        if age > 8 then
            table.remove(MDT.Toasts, i)
        else
            local alpha = age > 7 and (1 - (age - 7)) or 1
            local w, h = 380, 78
            local x = ScrW() - w - 20
            RB(12, x, y, w, h, ColorAlpha(t.urgent and C.urgent or C.panel, 235 * alpha))
            RB(4, x + 8, y + 10, 5, h - 20, ColorAlpha(t.urgent and C.bad or C.accent, 255 * alpha))
            draw.SimpleText(t.title, "MDT.H2", x + 24, y + 12, ColorAlpha(C.text, 255 * alpha))
            draw.SimpleText(string.sub(t.text, 1, 46), "MDT.Text", x + 24, y + 38, ColorAlpha(C.sub, 255 * alpha))
            draw.SimpleText("Ouvre la tablette pour prendre l'appel", "MDT.Small", x + 24, y + 58, ColorAlpha(C.sub, 200 * alpha))
            y = y + h + 8
        end
    end
end)

---------------------------------------------------------------
-- Widgets de base
---------------------------------------------------------------
local function ValueOf(v)
    if isfunction(v) then return v() end
    return v
end

-- Dégradés dessinés à la main (pas de dépendance à des matériaux)
local function GradH(x, y, w, h, col, a0, a1, steps)
    steps = steps or 28
    draw.NoTexture()
    local sw = w / steps
    for i = 0, steps - 1 do
        surface.SetDrawColor(col.r, col.g, col.b, a0 + (a1 - a0) * (i / (steps - 1)))
        surface.DrawRect(x + i * sw, y, math.ceil(sw) + 1, h)
    end
end

local function GradV(x, y, w, h, col, a0, a1, steps)
    steps = steps or 28
    draw.NoTexture()
    local sh = h / steps
    for i = 0, steps - 1 do
        surface.SetDrawColor(col.r, col.g, col.b, a0 + (a1 - a0) * (i / (steps - 1)))
        surface.DrawRect(x, y + i * sh, w, math.ceil(sh) + 1)
    end
end

-- Anneau (jauge circulaire) : frac de 0 à 1, démarre en haut, sens horaire
local function DrawRing(cx, cy, radius, thick, frac, col)
    if frac <= 0 then return end
    frac = math.min(frac, 1)
    draw.NoTexture()
    surface.SetDrawColor(col)
    local n = math.max(2, math.floor(72 * frac))
    local step = (360 * frac) / n
    local ro, ri = radius, radius - thick
    for i = 0, n - 1 do
        local a = math.rad(-90 + i * step)
        local b = math.rad(-90 + (i + 1) * step)
        surface.DrawPoly({
            { x = cx + math.cos(a) * ro, y = cy + math.sin(a) * ro },
            { x = cx + math.cos(b) * ro, y = cy + math.sin(b) * ro },
            { x = cx + math.cos(b) * ri, y = cy + math.sin(b) * ri },
            { x = cx + math.cos(a) * ri, y = cy + math.sin(a) * ri },
        })
    end
end

local iconCache = {}
local function DrawIcon(path, x, y, size, col)
    local m = iconCache[path]
    if not m then m = Material(path) iconCache[path] = m end
    surface.SetMaterial(m)
    surface.SetDrawColor(col or color_white)
    surface.DrawTexturedRect(x, y, size, size)
end

-- Polygones convexes uniquement (limite de surface.DrawPoly) : cercle et pointes d'étoile
local function Circle(cx, cy, r, col, seg)
    seg = seg or 28
    draw.NoTexture()
    surface.SetDrawColor(col)
    local pts = {}
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * 360)
        pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    surface.DrawPoly(pts)
end

local function Star(cx, cy, R, r, n, rot, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    local step = 360 / n
    for k = 0, n - 1 do
        local a = rot + k * step
        local function P(ang, rad) return { x = cx + math.cos(math.rad(ang)) * rad, y = cy + math.sin(math.rad(ang)) * rad } end
        surface.DrawPoly({ { x = cx, y = cy }, P(a - step / 2, r), P(a, R), P(a + step / 2, r) })
    end
end

-- Sceau du Sheriff : anneau or, étoile à 6 branches à boules, médaillon central.
-- (si Config.Branding.Logo est défini, ton propre PNG est utilisé à la place)
local logoMat
local function DrawSeal(cx, cy, R)
    local B = MDT.Config.Branding or {}
    if B.Logo then
        logoMat = logoMat or Material(B.Logo, "smooth")
        surface.SetMaterial(logoMat)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(cx - R, cy - R, R * 2, R * 2)
        return
    end
    local gold, dark = C.gold, Color(7, 12, 24)
    Circle(cx, cy, R, gold, 40)
    Circle(cx, cy, R - math.max(2, R * 0.09), dark, 40)
    Circle(cx, cy, R - math.max(3, R * 0.17), gold, 40)
    Circle(cx, cy, R - math.max(4, R * 0.22), Color(13, 24, 46), 40)
    local SR = R * 0.74
    Star(cx, cy, SR * 1.05, SR * 0.52, 6, -90, Color(92, 70, 24))   -- ombre / contour
    Star(cx, cy, SR, SR * 0.5, 6, -90, gold)
    for k = 0, 5 do
        local a = math.rad(-90 + k * 60)
        Circle(cx + math.cos(a) * SR, cy + math.sin(a) * SR, math.max(1.6, R * 0.085), Color(236, 204, 120), 12)
    end
    Circle(cx, cy, SR * 0.34, dark, 24)
    Circle(cx, cy, SR * 0.27, gold, 24)
    Star(cx, cy, SR * 0.2, SR * 0.09, 5, -90, dark)
end

local function Fit(text, font, maxw)
    surface.SetFont(font)
    text = tostring(text or "")
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. "…") > maxw do text = string.sub(text, 1, #text - 1) end
    return text .. "…"
end

local function CardBG(w, h, r)
    RB(4, 0, 0, w, h, C.line)
    RB(3, 1, 1, w - 2, h - 2, C.panel)
end

-- bandeau de titre de carte (style formulaire officiel)
local function CardHead(w, title, right)
    draw.SimpleText(string.upper(title), "MDT.Small", 16, 18, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if right then draw.SimpleText(right, "MDT.Small", w - 16, 18, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
    draw.NoTexture()
    surface.SetDrawColor(C.line)
    surface.DrawRect(0, 36, w, 1)
end

-- label et col peuvent être des fonctions (valeurs dynamiques)
local function Btn(parent, label, col, fn, font)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Label = label
    b.Col = col or C.accent
    b.Font = font or "MDT.Text"
    b.Paint = function(s, w, h)
        local c = ValueOf(s.Col)
        if s:IsDown() then
            c = Color(c.r * 0.8, c.g * 0.8, c.b * 0.8)
        elseif s:IsHovered() then
            c = Color(math.min(c.r + 22, 255), math.min(c.g + 22, 255), math.min(c.b + 22, 255))
        end
        RB(4, 0, 0, w, h, c)
        draw.SimpleText(ValueOf(s.Label), s.Font, w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        if fn then fn(b) end
    end
    return b
end

local function StyleScroll(sc)
    local bar = sc:GetVBar()
    bar:SetWide(6)
    bar:SetHideButtons(true)
    bar.Paint = function(s, w, h) RB(3, 0, 0, w, h, Color(255, 255, 255, 10)) end
    bar.btnGrip.Paint = function(s, w, h) RB(3, 0, 0, w, h, Color(255, 255, 255, 60)) end
end

local function StyleEntry(e)
    e:SetFont("MDT.Text")
    e:SetTextColor(C.text)
    e:SetCursorColor(color_white)
    e:SetHighlightColor(C.accent)
    e:SetKeyboardInputEnabled(true)
    e:SetMouseInputEnabled(true)
    e.Paint = function(s, w, h)
        RB(10, 0, 0, w, h, s:HasFocus() and C.accent or C.line)
        RB(9, 1, 1, w - 2, h - 2, C.bg2)
        if s.PH and s:GetValue() == "" then
            draw.SimpleText(s.PH, "MDT.Text", 8, 9, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        s:DrawTextEntryText(C.text, C.accent, color_white)
    end
end

local function StyleCombo(cb)
    cb:SetFont("MDT.Text")
    cb:SetTextColor(C.text)
    cb.Paint = function(s, w, h)
        RB(10, 0, 0, w, h, C.line)
        RB(9, 1, 1, w - 2, h - 2, C.bg2)
    end
end

local function Page(parent)
    local p = vgui.Create("DPanel", parent)
    p:Dock(FILL)
    p.Paint = noop
    return p
end

-- Ligne horizontale qui répartit ses enfants
local function Row(parent, h, gap, ml, mt, mr, mb)
    local r = vgui.Create("DPanel", parent)
    r:Dock(TOP)
    r:SetTall(h)
    r:DockMargin(ml or 0, mt or 0, mr or 0, mb or 12)
    r.Paint = noop
    r.Items = {}
    r.Gap = gap or 10
    function r:AddItem(pnl, weight)
        pnl:SetParent(self)
        self.Items[#self.Items + 1] = { p = pnl, w = weight or 1 }
        self:InvalidateLayout()
        return pnl
    end
    function r:PerformLayout(w, hh)
        local total = 0
        for _, i in ipairs(self.Items) do total = total + i.w end
        if total == 0 then return end
        local avail = w - self.Gap * (#self.Items - 1)
        local x = 0
        for _, i in ipairs(self.Items) do
            local iw = avail * i.w / total
            i.p:SetPos(x, 0)
            i.p:SetSize(iw, hh)
            x = x + iw + self.Gap
        end
    end
    return r
end

local function Section(parent, title, h)
    local s = vgui.Create("DPanel", parent)
    s:Dock(TOP)
    s:SetTall(h)
    s:DockMargin(0, 0, 0, 12)
    s.Paint = function(self, w, hh)
        CardBG(w, hh, 16)
        draw.SimpleText(title, "MDT.Small", 18, 14, C.sub)
    end
    return s
end

local function AddText(parent, text, font, col, mt)
    local l = parent:Add("DLabel")
    l:Dock(TOP)
    l:DockMargin(0, mt or 0, 0, 0)
    l:SetFont(font)
    l:SetTextColor(col)
    l:SetWrap(true)
    l:SetAutoStretchVertical(true)
    l:SetText(text)
    return l
end

local function AddLabel(parent, text)
    local l = parent:Add("DLabel")
    l:Dock(TOP)
    l:DockMargin(0, 8, 0, 2)
    l:SetText(text)
    l:SetFont("MDT.Small")
    l:SetTextColor(C.sub)
    l:SetTall(18)
    return l
end

-- Champs de signature (labels + entrées), marqués * quand obligatoires
local function AddSigFields(parent, entries, onChange)
    for _, f in ipairs(SigFields) do
        AddLabel(parent, f[2] .. (SigRequired[f[1]] and "  *" or ""))
        local e = parent:Add("DTextEntry")
        e:Dock(TOP)
        e:SetTall(32)
        StyleEntry(e)
        if onChange then e.OnChange = onChange end
        if f[1] == "matricule" and MDT.GetBadge(LocalPlayer()) ~= "" then
            e:SetEnabled(false)
            e:SetTooltip("Automatique : numéro de badge unique attribué par le serveur")
            e:SetValue(MDT.GetBadge(LocalPlayer()))
        end
        if f[1] == "grade" then
            -- grade automatique (police_progression) : non modifiable à la main
            e:SetEnabled(false)
            e:SetTooltip("Automatique : vient de ton grade police_progression")
            e:SetValue(MDT.MyRank())
        end
        entries[f[1]] = e
    end
end

local function UnitColor(id)
    local u = MDT.UnitByID[id]
    return u and u.color or C.sub
end

---------------------------------------------------------------
-- PAGE : Tableau de bord
---------------------------------------------------------------
local function V(s) return (s ~= nil and s ~= "") and s or "—" end

local function PageHome(parent)
    local p = Page(parent)

    local welcome = vgui.Create("DPanel", p)
    local stat    = vgui.Create("DPanel", p)
    local chart   = vgui.Create("DPanel", p)
    local feed    = vgui.Create("DPanel", p)

    p.PerformLayout = function(s, w, h)
        local gap = 14
        local topH = math.floor((h - gap) * 0.58)
        local botH = h - gap - topH
        local lw = math.floor((w - gap) * 0.62)
        local rw = w - gap - lw
        welcome:SetPos(0, 0)               welcome:SetSize(lw, topH)
        stat:SetPos(lw + gap, 0)           stat:SetSize(rw, topH)
        chart:SetPos(0, topH + gap)        chart:SetSize(lw, botH)
        feed:SetPos(lw + gap, topH + gap)  feed:SetSize(rw, botH)
    end

    ---------------------------------------------------------
    -- FICHE AGENT : identité, statut de service, actions
    ---------------------------------------------------------
    local acts = Row(welcome, 42, 8, 16, 0, 16, 16)
    acts:Dock(BOTTOM)
    acts:AddItem(Btn(nil, "APPEL POSITION", C.panel2, function() MDT.PromptCall(false) end, "MDT.Small"))
    acts:AddItem(Btn(nil, "APPEL URGENT", C.bad, function() MDT.PromptCall(true) end, "MDT.Small"))
    acts:AddItem(Btn(nil, "VÉRIF. PERMIS", C.panel2, function() MDT.VerifyLicense() end, "MDT.Small"))
    acts:AddItem(Btn(nil, "DONNER MA CARTE", C.accent, function() MDT.GiveCard() end, "MDT.Small"), 1.2)
    acts:AddItem(Btn(nil,
        function() local m = MDT.Me() return (m and m.hidden) and "ACTIVER POSITION" or "COUPER POSITION" end,
        function() local m = MDT.Me() return (m and m.hidden) and C.ok or C.panel2 end,
        function() MDT.ToggleHidden() end, "MDT.Small"))

    local stRow = Row(welcome, 38, 8, 16, 0, 16, 32)
    stRow:Dock(BOTTOM)
    for _, st in ipairs(MDT.Config.Statuses) do
        local b = vgui.Create("DButton")
        b:SetText("")
        b.Paint = function(s, bw, bh)
            local me = MDT.Me()
            local active = me and me.status == st.id
            RB(4, 0, 0, bw, bh, active and st.color or (s:IsHovered() and C.panel2 or C.bg2))
            if not active then
                RB(0, 0, 0, 3, bh, st.color)
            end
            draw.SimpleText(string.upper(st.name), "MDT.Small", bw / 2, bh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("ui/buttonclick.wav")
            net.Start("MDT_SetStatus")
            net.WriteString(st.id)
            net.SendToServer()
        end
        stRow:AddItem(b)
    end

    -- Portrait : le MODÈLE du joueur (plus d'avatar Steam)
    local portrait = vgui.Create("DModelPanel", welcome)
    portrait:SetModel(LocalPlayer():GetModel())
    portrait:SetFOV(28)
    portrait:SetAmbientLight(Color(120, 120, 130))
    portrait.LayoutEntity = function() end
    local function FrameHead()
        local ent = portrait.Entity
        if not IsValid(ent) then return end
        local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
        local pos = bone and ent:GetBonePosition(bone) or (ent:GetPos() + Vector(0, 0, 64))
        pos = pos - Vector(0, 0, 2)
        portrait:SetLookAt(pos)
        portrait:SetCamPos(pos + Vector(32, 0, 1))
    end
    FrameHead()
    portrait.Think = function(s)
        local m = LocalPlayer():GetModel()
        if s.LastModel ~= m then s.LastModel = m s:SetModel(m) FrameHead() end
    end

    local PX, PY = 18, 70
    local function PortraitSize(h)
        local ph = math.Clamp(h - 254, 96, 150)
        return math.floor(ph * 0.8), ph
    end
    welcome.PerformLayout = function(s, w, h)
        local pw, ph = PortraitSize(h)
        portrait:SetPos(PX + 2, PY + 2)
        portrait:SetSize(pw - 4, ph - 4)
    end

    local function IdentityOf()
        MDT.LoadSigs()
        local sg = MDT.Sigs.list[MDT.Sigs.default or 1] or {}
        local prenom, nom = string.Trim(sg.prenom or ""), string.Trim(sg.nom or "")
        local complete = (prenom ~= "" and nom ~= "")
        if not complete then
            -- repli : le pseudo RP "Prénom Nom"
            local nick = LocalPlayer():Nick()
            local f, l = string.match(nick, "^(%S+)%s+(.+)$")
            if f then prenom, nom = (prenom ~= "" and prenom or f), (nom ~= "" and nom or l)
            else prenom = (prenom ~= "" and prenom or nick) end
        end
        return sg, prenom, nom, complete
    end

    welcome.Paint = function(s, w, h)
        CardBG(w, h)
        local B = MDT.Config.Branding or {}

        -- bandeau officiel
        GradH(1, 3, w - 2, 50, C.accent, 150, 8)
        draw.NoTexture()
        surface.SetDrawColor(C.gold)
        surface.DrawRect(1, 52, w - 2, 2)
        DrawSeal(38, 28, 21)
        draw.SimpleText(B.agency or "SHERIFF'S DEPARTMENT", "MDT.Agency", 68, 20, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("CARTE D'IDENTIFICATION PROFESSIONNELLE", "MDT.Small", 68, 39, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Circle(w - 108, 22, 4, C.ok, 12)
        draw.SimpleText("HABILITATION ACTIVE", "MDT.Small", w - 18, 22, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(os.date("%d/%m/%Y"), "MDT.Small", w - 18, 39, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        local sg, prenom, nom, complete = IdentityOf()
        local rank = MDT.MyRank() ~= "" and MDT.MyRank() or (sg.grade or "")
        local pw, ph = PortraitSize(h)

        -- cadre photo + plaque de matricule
        draw.NoTexture()
        surface.SetDrawColor(C.gold)
        surface.DrawOutlinedRect(PX, PY, pw, ph, 2)
        surface.SetDrawColor(C.bg2)
        surface.DrawRect(PX + 2, PY + 2, pw - 4, ph - 4)
        RB(2, PX, PY + ph + 6, pw, 24, C.gold)
        draw.SimpleText("BADGE  " .. V(sg.matricule), "MDT.Small", PX + pw / 2, PY + ph + 18, C.navy, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- état civil / service
        local m = MDT.Me()
        local unit = "Aucune"
        if m and m.unit then
            local def = MDT.UnitByID[m.unit]
            unit = def and def.name or m.unit
            local names = {}
            if m.leader then
                for _, e in ipairs(MDT.Roster) do if e.sid == m.leader then names[#names + 1] = e.name end end
            else
                for _, pr in ipairs(m.partners or {}) do names[#names + 1] = pr.name end
            end
            if #names > 0 then unit = unit .. " (" .. table.concat(names, ", ") .. ")" end
        end

        local x0 = PX + pw + 26
        local cw = (w - x0 - 18) / 2
        local cells = {
            { "NOM",       string.upper(nom),    "MDT.Name", 0, 0 },
            { "PRÉNOM",    prenom,               "MDT.Name", 1, 0 },
            { "GRADE",     V(rank),              "MDT.Title", 0, 1 },
            { "MATRICULE", V(sg.matricule),      "MDT.Title", 1, 1 },
            { "SERVICE",   V(sg.service ~= "" and sg.service or team.GetName(LocalPlayer():Team())), "MDT.H2", 0, 2 },
            { "UNITÉ DE PATROUILLE", unit,       "MDT.H2", 1, 2 },
        }
        for _, c in ipairs(cells) do
            local x, y = x0 + c[4] * cw, PY + c[5] * 56
            draw.SimpleText(c[1], "MDT.Small", x, y, C.gold)
            draw.SimpleText(Fit(V(c[2]), c[3], cw - 14), c[3], x, y + 15, C.text)
        end

        draw.SimpleText("STATUT DE SERVICE", "MDT.Small", 18, h - 16 - 42 - 32 - 38 - 20, C.sub)
        if not complete then
            draw.SimpleText("Complète ta signature (onglet Signatures) pour personnaliser ton badge", "MDT.Small", w - 18, h - 16 - 42 - 32 - 38 - 20, C.warn, TEXT_ALIGN_RIGHT)
        end
    end

    ---------------------------------------------------------
    -- Indicateurs
    ---------------------------------------------------------
    stat.Paint = function(s, w, h)
        CardBG(w, h)
        CardHead(w, "Taux de traitement")
        local st = MDT.Stats
        s.Disp = Lerp(math.min(FrameTime() * 4, 1), s.Disp or 0, (st.rate or 0) / 100)

        draw.SimpleText(math.Round(s.Disp * 100) .. " %", "MDT.Huge", 18, 48, C.text)
        draw.SimpleText((st.done or 0) .. " / " .. (st.base or 0) .. " dossiers clôturés (plaintes et rapports)", "MDT.Small", 18, 100, C.sub)

        RB(2, 18, 124, w - 36, 8, C.bg2)
        if s.Disp > 0.003 then RB(2, 18, 124, math.max((w - 36) * math.min(s.Disp, 1), 4), 8, C.accent) end

        local n = 0
        for _, c in ipairs(MDT.Calls) do if c then n = n + 1 end end
        local cells = {
            { "DOSSIERS / 24 H", st.today or 0 },
            { "MES DOSSIERS", st.mine or 0 },
            { "APPELS ACTIFS", n },
        }
        local cwid = (w - 36) / #cells
        surface.SetDrawColor(C.line)
        surface.DrawRect(0, h - 76, w, 1)
        for i, c in ipairs(cells) do
            local x = 18 + (i - 1) * cwid
            draw.SimpleText(c[1], "MDT.Small", x, h - 62, C.sub)
            draw.SimpleText(tostring(c[2]), "MDT.Title", x, h - 42, C.text)
        end
    end

    ---------------------------------------------------------
    -- Répartition des dossiers
    ---------------------------------------------------------
    chart.Paint = function(s, w, h)
        CardBG(w, h)
        local st = MDT.Stats
        CardHead(w, "Répartition des dossiers", (st.total or 0) .. " au total")
        s.Disp = s.Disp or {}
        local total = math.max(st.total or 0, 1)
        for i, t in ipairs(MDT.Config.RecordTypes) do
            local v = (st.byType or {})[t.id] or 0
            s.Disp[t.id] = Lerp(math.min(FrameTime() * 5, 1), s.Disp[t.id] or 0, v / total)
            local y = 54 + (i - 1) * 50
            RB(0, 18, y + 2, 3, 14, t.color)
            draw.SimpleText(string.upper(t.plural or t.name), "MDT.Small", 28, y + 9, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(v .. "   (" .. math.Round(v * 100 / total) .. " %)", "MDT.Text", w - 18, y + 9, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            RB(2, 18, y + 24, w - 36, 8, C.bg2)
            if s.Disp[t.id] > 0.003 then
                RB(2, 18, y + 24, math.max((w - 36) * s.Disp[t.id], 4), 8, t.color)
            end
        end
    end

    ---------------------------------------------------------
    -- Activité récente (tableau)
    ---------------------------------------------------------
    feed.Paint = function(s, w, h)
        CardBG(w, h)
        CardHead(w, "Dernières entrées")
        local recent = MDT.Stats.recent or {}
        if #recent == 0 then
            draw.SimpleText("Aucun dossier enregistré", "MDT.Text", w / 2, h / 2 + 18, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        local rowH = 44
        local n = math.min(#recent, math.floor((h - 38) / rowH))
        for i = 1, n do
            local r = recent[i]
            local t = MDT.TypeByID[r.type] or { name = "?", color = C.accent }
            local y = 38 + (i - 1) * rowH
            if i % 2 == 0 then RB(0, 1, y, w - 2, rowH, Color(255, 255, 255, 5)) end
            RB(0, 1, y, 3, rowH, t.color)
            draw.SimpleText("#" .. r.id .. "  " .. string.upper(t.name), "MDT.Small", 16, y + 8, t.color)
            draw.SimpleText(AgeText(r.created or 0), "MDT.Small", w - 14, y + 8, C.sub, TEXT_ALIGN_RIGHT)
            draw.SimpleText(string.sub(r.title or "", 1, 30) .. "  —  " .. (r.author or "?"), "MDT.Small", 16, y + 25, C.text)
        end
    end
    local all = Btn(feed, "VOIR TOUT", C.panel2, function() MDT.SetPage("records") end, "MDT.Small")
    feed.PerformLayout = function(s, w, h) all:SetPos(w - 92, 5) all:SetSize(80, 26) end

    return p
end

---------------------------------------------------------------
-- Sélecteur de collègues (Adam / Tango / Xray)
---------------------------------------------------------------
function MDT.PartnerPicker(def)
    if IsValid(MDT.Picker) then MDT.Picker:Remove() end
    local f = vgui.Create("DFrame")
    f:SetSize(400, 480)
    f:Center()
    f:SetTitle("")
    f:MakePopup()
    f:ShowCloseButton(true)
    f.Paint = function(s, w, h)
        RB(14, 0, 0, w, h, C.bg)
        draw.SimpleText("Patrouille " .. def.name, "MDT.H2", 16, 12, C.text)
        draw.SimpleText("Choisis tes collègues (max " .. def.maxPartners .. ")", "MDT.Small", 16, 38, C.sub)
    end
    MDT.Picker = f

    local me = MDT.Me()
    local current = {}
    if me and me.unit == def.id then
        for _, pr in ipairs(me.partners or {}) do current[pr.sid] = true end
    end

    local ok = Btn(f, "Valider la patrouille", C.ok, nil)
    ok:Dock(BOTTOM)
    ok:SetTall(44)
    ok:DockMargin(16, 8, 16, 16)

    local sc = vgui.Create("DScrollPanel", f)
    sc:Dock(FILL)
    sc:DockMargin(16, 62, 16, 0)
    StyleScroll(sc)

    local boxes, busy = {}, false
    local mysid = MDT.SID(LocalPlayer())
    for _, e in ipairs(MDT.Roster) do
        if e.sid ~= mysid then
            local cb = sc:Add("DCheckBoxLabel")
            cb:Dock(TOP)
            cb:DockMargin(4, 6, 0, 6)
            cb:SetText(((e.rank and e.rank ~= "") and (e.rank .. " - ") or "") .. e.name .. (e.unit and ("   [" .. e.unit .. "]") or ""))
            cb:SetFont("MDT.Text")
            cb:SetTextColor(C.text)
            cb:SetValue(current[e.sid] and true or false)
            cb.sid = e.sid
            cb.OnChange = function(s, val)
                if busy or not val then return end
                local n = 0
                for _, b in ipairs(boxes) do if b:GetChecked() then n = n + 1 end end
                if n > def.maxPartners then
                    busy = true
                    s:SetValue(false)
                    busy = false
                end
            end
            boxes[#boxes + 1] = cb
        end
    end

    ok.DoClick = function()
        local sids = {}
        for _, b in ipairs(boxes) do if b:GetChecked() then sids[#sids + 1] = b.sid end end
        MDT.SetUnit(def.id, sids)
        f:Remove()
    end
end

---------------------------------------------------------------
-- PAGE : Effectif
---------------------------------------------------------------
local function PageRoster(parent)
    local p = Page(parent)

    local hdr = Section(p, "MA PATROUILLE  (clique pour changer d'unité)", 112)
    local row = Row(hdr, 52, 8, 14, 40, 14, 0)
    for _, def in ipairs(MDT.Config.Units) do
        local b = vgui.Create("DButton")
        b:SetText("")
        b.Paint = function(s2, bw, bh)
            local m = MDT.Me()
            local active = m and m.unit == def.id
            local allowed = MDT.CanUseUnit(LocalPlayer(), def)
            local col = def.color
            local bg = active and col or (allowed and ColorAlpha(col, s2:IsHovered() and 95 or 60) or C.bg2)
            RB(4, 0, 0, bw, bh, bg)
            surface.SetDrawColor(255, 255, 255, 22)
            surface.DrawRect(1, 1, bw - 2, 1)
            -- case à cocher
            local bx, by = 12, bh / 2 - 8
            draw.NoTexture()
            surface.SetDrawColor(allowed and color_white or C.line)
            surface.DrawOutlinedRect(bx, by, 16, 16, 2)
            if active then
                surface.SetDrawColor(color_white)
                surface.DrawRect(bx + 4, by + 4, 8, 8)
            end
            local tc = allowed and color_white or C.sub
            draw.SimpleText(def.name, "MDT.Text", bw / 2 + 8, bh / 2 - (allowed and 0 or 7), tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if not allowed then
                -- cadenas + mention
                surface.SetDrawColor(C.sub)
                surface.DrawRect(bw - 26, bh / 2 - 2, 12, 9)
                surface.DrawOutlinedRect(bw - 24, bh / 2 - 8, 8, 8, 2)
                draw.SimpleText("RÉSERVÉ " .. string.gsub(def.teams and def.teams[1] or "", "^TEAM_", ""), "MDT.Small", bw / 2 + 8, bh / 2 + 9, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            if not MDT.CanUseUnit(LocalPlayer(), def) then
                surface.PlaySound("buttons/button10.wav")
                chat.AddText(C.bad, "[MDT] ", color_white, "L'unité " .. def.name .. " est réservée au job " .. string.gsub(def.teams and def.teams[1] or "", "^TEAM_", "") .. ".")
                return
            end
            surface.PlaySound("ui/buttonclick.wav")
            local m = MDT.Me()
            if def.maxPartners > 0 then
                MDT.PartnerPicker(def)
            elseif m and m.unit == def.id then
                MDT.SetUnit("")      -- décocher
            else
                MDT.SetUnit(def.id)
            end
        end
        row:AddItem(b)
    end
    row:AddItem(Btn(nil, "Aucune", C.panel2, function() MDT.SetUnit("") end), 0.8)

    local sc = vgui.Create("DScrollPanel", p)
    sc:Dock(FILL)
    StyleScroll(sc)

    local function Header(text, col)
        local h = sc:Add("DPanel")
        h:Dock(TOP)
        h:SetTall(30)
        h:DockMargin(0, 6, 8, 4)
        h.Paint = function(s, w, hh)
            RB(4, 0, 8, 4, hh - 14, col)
            draw.SimpleText(text, "MDT.H2", 14, hh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local function Card(e, withPartners)
        local card = sc:Add("DPanel")
        card:Dock(TOP)
        card:SetTall(58)
        card:DockMargin(0, 0, 8, 6)
        local sub = ((e.badge and e.badge ~= "") and ("Badge " .. e.badge .. "  •  ") or "") .. ((e.rank and e.rank ~= "") and (e.rank .. "  •  ") or "") .. (e.job or "")
        if withPartners and #(e.partners or {}) > 0 then
            local names = {}
            for _, pr in ipairs(e.partners) do names[#names + 1] = pr.name end
            sub = "Avec : " .. table.concat(names, ", ")
        end
        card.Paint = function(s, w, h)
            local st = MDT.StatusByID[e.status] or MDT.Config.Statuses[1]
            RB(12, 0, 0, w, h, C.panel)
            RB(6, 16, h / 2 - 6, 12, 12, st.color)
            draw.SimpleText(e.name .. (e.chief and "   ★ CHEF" or ""), "MDT.Text", 40, 12, C.text)
            draw.SimpleText(sub, "MDT.Small", 40, h - 22, C.sub)
            draw.SimpleText(st.name, "MDT.Small", w - 16, 14, st.color, TEXT_ALIGN_RIGHT)
            if e.hidden then
                draw.SimpleText("POSITION COUPÉE", "MDT.Small", w - 16, h - 22, C.bad, TEXT_ALIGN_RIGHT)
            end
        end
    end

    function p:Populate()
        sc:Clear()
        local byUnit, none = {}, {}
        for _, e in ipairs(MDT.Roster) do
            if e.unit and not e.leader then
                byUnit[e.unit] = byUnit[e.unit] or {}
                table.insert(byUnit[e.unit], e)
            elseif not e.unit then
                none[#none + 1] = e
            end
        end
        for _, def in ipairs(MDT.Config.Units) do
            local list = byUnit[def.id]
            if list then
                table.sort(list, function(a, b) return a.name < b.name end)
                Header(string.format("%s  —  %s  (%d)", string.upper(def.name), def.desc, #list), def.color)
                for _, e in ipairs(list) do Card(e, true) end
            end
        end
        if #none > 0 then
            table.sort(none, function(a, b) return a.name < b.name end)
            Header("SANS UNITÉ  (" .. #none .. ")", C.sub)
            for _, e in ipairs(none) do Card(e, false) end
        end
    end

    -- On ne reconstruit que si quelque chose a changé (pas à chaque tick de position)
    local function Signature()
        local t = {}
        for _, e in ipairs(MDT.Roster) do
            local pn = {}
            for _, pr in ipairs(e.partners or {}) do pn[#pn + 1] = pr.sid end
            t[#t + 1] = table.concat({ e.sid, e.status, tostring(e.unit), tostring(e.leader), tostring(e.hidden), table.concat(pn, ",") }, "|")
        end
        return table.concat(t, ";")
    end

    function p:OnData(kind)
        if kind ~= "roster" then return end
        local sig = Signature()
        if sig ~= self.LastSig then
            self.LastSig = sig
            self:Populate()
        end
    end

    p.LastSig = Signature()
    p:Populate()
    return p
end

---------------------------------------------------------------
-- PAGE : Appels
---------------------------------------------------------------
local function PageCalls(parent)
    local p = Page(parent)

    local top = Row(p, 52, 12)
    top:AddItem(Btn(nil, "Appel sur ma position", C.accent, function() MDT.PromptCall(false) end))
    top:AddItem(Btn(nil, "APPEL URGENT (renfort)", C.bad, function() MDT.PromptCall(true) end))

    local sc = vgui.Create("DScrollPanel", p)
    sc:Dock(FILL)
    StyleScroll(sc)

    local function CallCard(c)
        local mysid = MDT.SID(LocalPlayer())
        local mine = c.takers and c.takers[mysid]
        local names = {}
        for _, n in pairs(c.takers or {}) do names[#names + 1] = n end
        local takersText = #names > 0 and ("Sur l'appel : " .. table.concat(names, ", ")) or "Personne n'a pris cet appel"

        local card = sc:Add("DPanel")
        card:Dock(TOP)
        card:SetTall(106)
        card:DockMargin(0, 0, 8, 8)
        card.Paint = function(s, w, h)
            RB(14, 0, 0, w, h, c.urgent and C.urgent or C.panel)
            RB(4, 8, 12, 5, h - 24, c.urgent and C.bad or C.accent)
            draw.SimpleText(string.format("%s #%d — %s", c.urgent and "URGENT" or "APPEL", c.id, c.caller), "MDT.H2", 26, 12, C.text)
            local meters = math.floor(LocalPlayer():GetPos():Distance(c.pos) * 0.01905)
            draw.SimpleText(meters .. " m  •  " .. AgeText(c.time), "MDT.Small", 26, 36, C.sub)
            draw.SimpleText(takersText, "MDT.Small", 26, h - 24, mine and C.ok or C.sub)
        end

        local lbl = vgui.Create("DLabel", card)
        lbl:SetFont("MDT.Text")
        lbl:SetTextColor(C.text)
        lbl:SetWrap(true)
        lbl:SetText(c.text)

        local b1 = Btn(card, mine and "Quitter l'appel" or "Prendre l'appel", mine and C.panel2 or C.ok, function()
            net.Start("MDT_CallAction")
            net.WriteUInt(c.id, 32)
            net.WriteString(mine and "leave" or "take")
            net.SendToServer()
        end)
        local b2 = Btn(card, "Clôturer", C.panel2, function()
            net.Start("MDT_CallAction")
            net.WriteUInt(c.id, 32)
            net.WriteString("close")
            net.SendToServer()
        end)

        card.PerformLayout = function(s, w, h)
            lbl:SetPos(26, 56)
            lbl:SetSize(w - 250, 26)
            b1:SetPos(w - 200, 14) b1:SetSize(186, 36)
            b2:SetPos(w - 200, h - 50) b2:SetSize(186, 36)
        end
    end

    function p:Populate()
        sc:Clear()
        if #MDT.Calls == 0 then
            local e = sc:Add("DPanel")
            e:Dock(TOP)
            e:SetTall(120)
            e:DockMargin(0, 0, 8, 0)
            e.Paint = function(s, w, h)
                RB(14, 0, 0, w, h, C.panel)
                draw.SimpleText("Aucun appel en cours", "MDT.H2", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end
        for _, c in ipairs(MDT.Calls) do CallCard(c) end
    end

    function p:OnData(kind)
        if kind == "calls" then self:Populate() end
    end

    p:Populate()
    return p
end

---------------------------------------------------------------
-- PAGE : Carte (radar des agents et des appels)
---------------------------------------------------------------
local function PageMap(parent)
    local p = Page(parent)
    local BG = MDT.MapBG

    local view = vgui.Create("DPanel", p)
    view:Dock(FILL)
    view.Scale = 0.03
    local pos = LocalPlayer():GetPos()
    view.CX, view.CY = pos.x, pos.y

    local function ToScreen(s, w, h, x, y)
        return w / 2 + (x - s.CX) * s.Scale, h / 2 - (y - s.CY) * s.Scale
    end
    local function ToWorld(s, w, h, mx, my)
        return s.CX + (mx - w / 2) / s.Scale, s.CY - (my - h / 2) / s.Scale
    end

    local STREET_COL, OUT_COL = Color(20, 28, 48), Color(255, 255, 255, 235)

    view.Paint = function(s, w, h)
        RB(14, 0, 0, w, h, BG.Colors[0])

        -- fond de carte (routes, bâtiments... ou image fixe)
        local mat, bmins, bmaxs, balpha = BG.Get()
        if mat and bmins and bmaxs then
            local x1, y1 = ToScreen(s, w, h, bmins.x, bmaxs.y)
            local x2, y2 = ToScreen(s, w, h, bmaxs.x, bmins.y)
            surface.SetDrawColor(255, 255, 255, balpha or 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(x1, y1, x2 - x1, y2 - y1)
        else
            -- grille de secours pendant l'analyse
            local step = 1000
            while step * s.Scale < 40 do step = step * 2 end
            local halfW, halfH = (w / 2) / s.Scale, (h / 2) / s.Scale
            surface.SetDrawColor(255, 255, 255, 14)
            for x = math.floor((s.CX - halfW) / step) * step, s.CX + halfW, step do
                local sx = ToScreen(s, w, h, x, 0)
                surface.DrawLine(sx, 0, sx, h)
            end
            for y = math.floor((s.CY - halfH) / step) * step, s.CY + halfH, step do
                local _, sy = ToScreen(s, w, h, 0, y)
                surface.DrawLine(0, sy, w, sy)
            end
            if BG.Failed then
                draw.SimpleText("Carte indisponible (voir la console)", "MDT.H2", w / 2, h / 2, C.bad, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("Analyse de la map en cours...", "MDT.H2", w / 2, h / 2 - 12, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(BG.Status or "", "MDT.Text", w / 2, h / 2 + 16, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- numéros de bâtiments (en zoomant)
        if BG.Buildings and s.Scale >= 0.035 then
            for _, b in pairs(BG.Buildings) do
                local sx, sy = ToScreen(s, w, h, b.x, b.y)
                if sx > -20 and sx < w + 20 and sy > -20 and sy < h + 20 then
                    if b.num then
                        draw.SimpleTextOutlined(tostring(b.num), "MDT.Text", sx, sy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(90, 45, 10))
                    elseif s.Scale >= 0.08 then
                        draw.SimpleTextOutlined("B" .. b.id, "MDT.Small", sx, sy, Color(255, 235, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(90, 45, 10))
                    end
                end
            end
        end

        -- noms de rues
        local seen = {}
        for _, st in ipairs(MDT.Streets or {}) do
            local sx, sy = ToScreen(s, w, h, st.x, st.y)
            if sx > -120 and sx < w + 120 and sy > -20 and sy < h + 20 then
                if s.Scale >= 0.03 or not seen[st.name] then
                    seen[st.name] = true
                    draw.SimpleTextOutlined(st.name, "MDT.Text", sx, sy, STREET_COL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, OUT_COL)
                end
            end
        end

        -- appels
        for _, c in ipairs(MDT.Calls) do
            local sx, sy = ToScreen(s, w, h, c.pos.x, c.pos.y)
            local size = 20 + 5 * math.sin(CurTime() * 6)
            local col = c.urgent and C.bad or C.warn
            RB(4, sx - size / 2 - 2, sy - size / 2 - 2, size + 4, size + 4, color_black)
            RB(4, sx - size / 2, sy - size / 2, size, size, ColorAlpha(col, 190))
            RB(3, sx - 7, sy - 7, 14, 14, col)
            draw.SimpleTextOutlined("#" .. c.id, "MDT.Text", sx + 14, sy - 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black)
        end

        -- agents : flèche de direction, grosse et cerclée de noir
        local mysid = MDT.SID(LocalPlayer())
        for _, e in ipairs(MDT.Roster) do
            if e.pos then
                local sx, sy = ToScreen(s, w, h, e.pos.x, e.pos.y)
                local st = MDT.StatusByID[e.status] or MDT.Config.Statuses[1]
                if e.sid == mysid then
                    surface.DrawCircle(sx, sy, 18, 255, 255, 255, 230)
                    surface.DrawCircle(sx, sy, 19, 0, 0, 0, 230)
                end
                local yaw = math.rad(e.yaw or 0)
                local fx, fy = math.cos(yaw), -math.sin(yaw)
                local rx, ry = -fy, fx
                local L, Wd = 14, 9
                draw.NoTexture()
                surface.SetDrawColor(0, 0, 0, 255)
                surface.DrawPoly({
                    { x = sx + fx * (L + 3),           y = sy + fy * (L + 3) },
                    { x = sx - fx * 8 + rx * (Wd + 3), y = sy - fy * 8 + ry * (Wd + 3) },
                    { x = sx - fx * 8 - rx * (Wd + 3), y = sy - fy * 8 - ry * (Wd + 3) },
                })
                surface.SetDrawColor(st.color)
                surface.DrawPoly({
                    { x = sx + fx * L,        y = sy + fy * L },
                    { x = sx - fx * 6 + rx * Wd, y = sy - fy * 6 + ry * Wd },
                    { x = sx - fx * 6 - rx * Wd, y = sy - fy * 6 - ry * Wd },
                })
                local label = (e.unit and (string.upper(e.unit) .. "  ") or "") .. e.name
                draw.SimpleTextOutlined(label, "MDT.Text", sx + 18, sy - 12, e.unit and UnitColor(e.unit) or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black)
                if e.rank and e.rank ~= "" then
                    draw.SimpleTextOutlined(e.rank, "MDT.Small", sx + 18, sy + 6, Color(220, 226, 236), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black)
                end
            end
        end

        -- point sélectionné
        if s.Sel then
            local sx, sy = ToScreen(s, w, h, s.Sel.x, s.Sel.y)
            surface.DrawCircle(sx, sy, 10, 0, 0, 0, 255)
            surface.DrawCircle(sx, sy, 8, 255, 40, 80, 255)
            surface.DrawCircle(sx, sy, 6, 255, 255, 255, 255)
        end

        -- légende
        local legend = {
            { "Route", MDT.MapBG.Colors[2] }, { "Trottoir", MDT.MapBG.Colors[3] }, { "Bâtiment", MDT.MapBG.Colors[6] },
            { "Herbe", MDT.MapBG.Colors[4] }, { "Eau", MDT.MapBG.Colors[5] },
        }
        local lw = 16
        surface.SetFont("MDT.Small")
        for _, it in ipairs(legend) do lw = lw + 22 + surface.GetTextSize(it[1]) + 14 end
        RB(8, 10, 10, lw, 28, Color(8, 10, 16, 215))
        local lx = 22
        for _, it in ipairs(legend) do
            surface.SetDrawColor(it[2])
            surface.DrawRect(lx, 18, 14, 12)
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawOutlinedRect(lx, 18, 14, 12)
            local tw = draw.SimpleText(it[1], "MDT.Small", lx + 20, 24, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            lx = lx + 22 + (tw or 40) + 14
        end
        draw.SimpleTextOutlined("Molette : zoom   •   Clic : choisir un point   •   Clic droit : désélectionner   •   Glisser : déplacer", "MDT.Small", 14, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)

        local hiddenN = 0
        for _, e in ipairs(MDT.Roster) do if e.hidden then hiddenN = hiddenN + 1 end end
        if hiddenN > 0 then
            draw.SimpleTextOutlined(hiddenN .. " agent(s) avec position coupée", "MDT.Small", w - 14, h - 24, C.bad, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black)
        end

        -- fiche du point sélectionné
        if s.Sel then
            local sel = s.Sel
            local cw, ch = 380, 168
            local cx, cy = 14, h - ch - 14
            RB(12, cx, cy, cw, ch, Color(8, 10, 16, 235))
            RB(12, cx + 1, cy + 1, cw - 2, ch - 2, Color(24, 30, 42, 245))

            local kind = BG.Names[sel.cls or 0] or "Hors carte"
            local title = kind
            if sel.building then
                title = "Bâtiment" .. (sel.building.num and (" n° " .. sel.building.num) or (" B" .. sel.building.id))
            end
            draw.SimpleText(title, "MDT.H2", cx + 16, cy + 12, color_white)
            local addr = sel.street and (((sel.building and sel.building.num) and (sel.building.num .. ", ") or "") .. sel.street) or "Rue non nommée"
            draw.SimpleText(addr, "MDT.Text", cx + 16, cy + 40, sel.street and C.ok or C.sub)
            draw.SimpleText(string.format("X %d     Y %d", sel.x, sel.y), "MDT.Small", cx + 16, cy + 64, C.sub)
            if sel.tex then
                draw.SimpleText("Texture : " .. string.sub(sel.tex.name, 1, 46), "MDT.Small", cx + 16, cy + 82, C.sub)
            end
        end
    end

    -- interactions : déplacer / zoomer / choisir un point
    view.OnMouseWheeled = function(s, d)
        s.Scale = math.Clamp(s.Scale * (1.15 ^ d), 0.006, 0.6)
    end
    view.OnMousePressed = function(s, code)
        s.Drag = true
        s.LX, s.LY = s:CursorPos()
        s.PX, s.PY = s.LX, s.LY
        s:MouseCapture(true)
    end
    view.OnMouseReleased = function(s, code)
        s.Drag = false
        s:MouseCapture(false)
        local mx, my = s:CursorPos()
        if code == MOUSE_RIGHT then
            s.Sel = nil
        elseif math.abs(mx - (s.PX or mx)) + math.abs(my - (s.PY or my)) < 6 then
            local w, h = s:GetSize()
            local wx, wy = ToWorld(s, w, h, mx, my)
            s.Sel = BG.Pick(wx, wy)
        end
    end
    view.Think = function(s)
        if s.Drag then
            local mx, my = s:CursorPos()
            s.CX = s.CX - (mx - s.LX) / s.Scale
            s.CY = s.CY + (my - s.LY) / s.Scale
            s.LX, s.LY = mx, my
        end
        local has = s.Sel ~= nil
        local chief = MDT.IsChief(LocalPlayer())
        if IsValid(s.BtnName) then s.BtnName:SetVisible(has and chief) end
        if IsValid(s.BtnDel)  then s.BtnDel:SetVisible(has and chief) end
        if IsValid(s.BtnCal)  then s.BtnCal:SetVisible(has) end
    end

    -- boutons de la fiche
    view.BtnName = Btn(view, "Nommer la rue ici", C.accent, function()
        local sel = view.Sel
        if not sel then return end
        Derma_StringRequest("Nommer la rue", "Nom de la rue (un repère est posé à cet endroit, pose-en plusieurs le long de la rue) :", sel.street or "",
            function(txt)
                txt = string.Trim(txt or "")
                if txt ~= "" then BG.AddStreet(txt, sel.x, sel.y) end
            end, nil, "Valider", "Annuler")
    end, "MDT.Small")

    view.BtnDel = Btn(view, "Retirer le repère", C.panel2, function()
        local sel = view.Sel
        if not sel then return end
        local _, idx = BG.NearestStreet(sel.x, sel.y)
        if idx then BG.DelStreet(idx) else chat.AddText(C.bad, "[MDT] ", color_white, "Aucun repère de rue à proximité.") end
    end, "MDT.Small")

    view.BtnCal = Btn(view, "Calibrer", C.panel2, function()
        local sel = view.Sel
        local tex = sel and sel.tex and sel.tex.name
        if not tex then
            local pk = BG.Pick(LocalPlayer():GetPos().x, LocalPlayer():GetPos().y)
            tex = pk.tex and pk.tex.name
        end
        if not tex then return end
        local m = DermaMenu()
        m:AddOption("C'est une ROUTE",    function() BG.SetTexClass(tex, "road") end)
        m:AddOption("C'est un TROTTOIR",  function() BG.SetTexClass(tex, "sidewalk") end)
        m:AddOption("C'est de l'HERBE / terrain", function() BG.SetTexClass(tex, "grass") end)
        m:AddOption("C'est de l'EAU",     function() BG.SetTexClass(tex, "water") end)
        m:AddOption("C'est du sol neutre", function() BG.SetTexClass(tex, "ground") end)
        m:AddOption("Oublier mon réglage", function() BG.SetTexClass(tex, nil) end)
        m:Open()
    end, "MDT.Small")

    local re = Btn(view, "Me recentrer", C.panel2, function()
        local pp = LocalPlayer():GetPos()
        view.CX, view.CY = pp.x, pp.y
    end)
    local regen = Btn(view, "Régénérer", C.panel2, function()
        BG.Co = nil
        BG.Request("full")
    end)

    view.PerformLayout = function(s, w, h)
        re:SetPos(w - 150, 12) re:SetSize(136, 36)
        regen:SetPos(w - 150 - 10 - 120, 12) regen:SetSize(120, 36)
        local cy = h - 168 - 14
        s.BtnName:SetPos(14 + 16, cy + 168 - 46) s.BtnName:SetSize(150, 32)
        s.BtnDel:SetPos(14 + 16 + 158, cy + 168 - 46) s.BtnDel:SetSize(112, 32)
        s.BtnCal:SetPos(14 + 16 + 158 + 120, cy + 168 - 46) s.BtnCal:SetSize(70, 32)
    end

    return p
end

---------------------------------------------------------------
-- Éditeur de dossier
---------------------------------------------------------------
---------------------------------------------------------------
-- Popup rapide : compléter / modifier une signature
---------------------------------------------------------------
function MDT.QuickSig(idx, onDone)
    MDT.LoadSigs()
    local sg = MDT.Sigs.list[idx]
    if not sg then return end
    if IsValid(MDT.SigPopup) then MDT.SigPopup:Remove() end

    local f = vgui.Create("DFrame")
    f:SetSize(480, math.min(600, ScrH() - 40))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(true)
    f:DockPadding(22, 74, 22, 18)
    f:MakePopup()
    f:MoveToFront()
    f.Paint = function(s, w, h)
        RB(18, 0, 0, w, h, C.line)
        RB(17, 1, 1, w - 2, h - 2, C.bg2)
        draw.SimpleText("Ma signature", "MDT.H2", 22, 24, C.text)
        draw.SimpleText("Les champs marqués * sont obligatoires pour valider un dossier", "MDT.Small", 22, 48, C.sub)
    end
    MDT.SigPopup = f

    -- ordre de dock : boutons (BOTTOM) d'abord, puis les champs (TOP)
    local bar = f:Add("DPanel")
    bar:Dock(BOTTOM)
    bar:SetTall(44)
    bar:DockMargin(0, 12, 0, 0)
    bar.Paint = noop

    local entries = {}
    AddSigFields(f, entries, nil)
    for k, e in pairs(entries) do e:SetValue(sg[k] or "") end
    timer.Simple(0.05, function()
        if IsValid(entries.prenom) then entries.prenom:RequestFocus() end
    end)

    local save = Btn(bar, "Enregistrer", C.ok, function()
        for k, e in pairs(entries) do sg[k] = string.Trim(e:GetValue()) end
        local miss = MDT.SigMissing(sg)
        if #miss > 0 then
            chat.AddText(C.bad, "[MDT] ", color_white, "Il manque : " .. table.concat(miss, ", ") .. ".")
            surface.PlaySound("buttons/button10.wav")
            return
        end
        MDT.SaveSigs()
        f:Remove()
        if onDone then onDone() end
    end)
    save:Dock(RIGHT)
    save:SetWide(180)
    local cancel = Btn(bar, "Annuler", C.panel2, function() f:Remove() end)
    cancel:Dock(RIGHT)
    cancel:SetWide(130)
    cancel:DockMargin(0, 0, 10, 0)
end

---------------------------------------------------------------
-- Éditeur de dossier (signature OBLIGATOIRE pour valider)
---------------------------------------------------------------
function MDT.OpenEditor(rec)
    if IsValid(MDT.Editor) then MDT.Editor:Remove() end
    MDT.LoadSigs()

    local f = vgui.Create("DFrame")
    f:SetSize(math.min(880, ScrW() - 60), math.min(820, ScrH() - 50))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(true)
    f:DockPadding(22, 70, 22, 18)
    f:MakePopup()
    f.Paint = function(s, w, h)
        RB(18, 0, 0, w, h, C.line)
        RB(17, 1, 1, w - 2, h - 2, C.bg2)
        RBx(17, 1, 1, w - 2, 58, C.panel, true, true, false, false)
        draw.SimpleText(rec and ("Modifier le dossier #" .. rec.id) or "Nouveau dossier", "MDT.H2", 24, 30, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    MDT.Editor = f

    local closeBtn = Btn(f, "X", C.panel2, function() f:Remove() end)
    local baseLayout = f.PerformLayout
    f.PerformLayout = function(s, pw, ph)
        if baseLayout then baseLayout(s, pw, ph) end
        closeBtn:SetPos(pw - 56, 11)
        closeBtn:SetSize(38, 38)
    end

    local sigIdx = math.Clamp(MDT.Sigs.default or 1, 1, #MDT.Sigs.list)
    local function CurSig() return MDT.Sigs.list[sigIdx] or {} end
    local function SigOK() return #MDT.SigMissing(CurSig()) == 0 end

    -- 1) éléments docqués en BAS (avant le FILL)
    local bar = f:Add("DPanel")
    bar:Dock(BOTTOM)
    bar:SetTall(46)
    bar:DockMargin(0, 12, 0, 0)
    bar.Paint = noop

    local sigCard = f:Add("DPanel")
    sigCard:Dock(BOTTOM)
    sigCard:SetTall(104)
    sigCard:DockMargin(0, 12, 0, 0)
    sigCard.Paint = function(s, w, h)
        local miss = MDT.SigMissing(CurSig())
        local good = #miss == 0
        RB(14, 0, 0, w, h, good and C.ok or C.bad)
        RB(13, 1, 1, w - 2, h - 2, C.panel)
        draw.SimpleText("SIGNATURE  (obligatoire pour valider le dossier)", "MDT.Small", 16, 12, C.sub)
        if good then
            local sg = CurSig()
            local full = string.Trim((sg.prenom or "") .. " " .. (sg.nom or ""))
            draw.SimpleText(full, "MDT.H2", 264, 38, C.text)
            local l2 = { "Matricule " .. (sg.matricule or "") }
            if (sg.grade or "") ~= "" then l2[#l2 + 1] = sg.grade end
            if (sg.service or "") ~= "" then l2[#l2 + 1] = sg.service end
            draw.SimpleText(table.concat(l2, "  •  "), "MDT.Small", 264, 66, C.sub)
            RB(5, w - 150, 13, 10, 10, C.ok)
            draw.SimpleText("Signature valide", "MDT.Small", w - 134, 18, C.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Signature incomplète", "MDT.H2", 264, 38, C.bad)
            draw.SimpleText("Il manque : " .. table.concat(miss, ", "), "MDT.Small", 264, 66, C.sub)
            RB(5, w - 168, 13, 10, 10, C.bad)
            draw.SimpleText("Signature requise", "MDT.Small", w - 152, 18, C.bad, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local sigCb = vgui.Create("DComboBox", sigCard)
    StyleCombo(sigCb)
    local function FillSigCombo()
        sigCb:Clear()
        for i, sg in ipairs(MDT.Sigs.list) do
            sigCb:AddChoice(sg.name or ("Modèle " .. i), i)
        end
        sigCb:ChooseOptionID(math.min(sigIdx, #MDT.Sigs.list))
    end
    sigCb.OnSelect = function(s, idx, val, data) sigIdx = data end
    FillSigCombo()

    local sigEdit = Btn(sigCard, "Compléter / modifier", C.accent, function()
        MDT.QuickSig(sigIdx, FillSigCombo)
    end, "MDT.Small")
    sigCard.PerformLayout = function(s, w, h)
        sigCb:SetPos(16, 36)   sigCb:SetSize(230, 30)
        sigEdit:SetPos(16, 70) sigEdit:SetSize(230, 28)
    end

    -- 2) champs du haut
    AddLabel(f, "Type")
    local typeCb = f:Add("DComboBox")
    typeCb:Dock(TOP)
    typeCb:SetTall(32)
    StyleCombo(typeCb)

    AddLabel(f, "Titre")
    local title = f:Add("DTextEntry")
    title:Dock(TOP)
    title:SetTall(34)
    StyleEntry(title)

    AddLabel(f, "Personne concernée (nom prénom)")
    local subject = f:Add("DTextEntry")
    subject:Dock(TOP)
    subject:SetTall(34)
    StyleEntry(subject)

    AddLabel(f, "Statut")
    local statusCb = f:Add("DComboBox")
    statusCb:Dock(TOP)
    statusCb:SetTall(32)
    StyleCombo(statusCb)

    AddLabel(f, "Contenu")
    -- 3) le FILL en dernier
    local content = f:Add("DTextEntry")
    content:Dock(FILL)
    content:SetMultiline(true)
    StyleEntry(content)

    local function FillStatuses(typeId, select)
        statusCb:Clear()
        local t = MDT.TypeByID[typeId]
        if not t then return end
        local idx = 1
        for i, st in ipairs(t.statuses) do
            statusCb:AddChoice(st)
            if st == select then idx = i end
        end
        statusCb:ChooseOptionID(idx)
    end

    local chosenType
    typeCb.OnSelect = function(s, idx, val, data)
        chosenType = data
        FillStatuses(data, nil)
    end
    for i, t in ipairs(MDT.Config.RecordTypes) do
        typeCb:AddChoice(t.name, t.id)
    end
    if rec then
        for i, t in ipairs(MDT.Config.RecordTypes) do
            if t.id == rec.type then typeCb:ChooseOptionID(i) end
        end
        chosenType = rec.type
        typeCb:SetEnabled(false)
        title:SetValue(rec.title or "")
        subject:SetValue(rec.subject or "")
        content:SetValue(rec.content or "")
        FillStatuses(rec.type, rec.status)
    else
        typeCb:ChooseOptionID(1)
    end

    -- Boutons
    local function Submit()
        if string.Trim(title:GetValue()) == "" then
            chat.AddText(C.bad, "[MDT] ", color_white, "Ajoute un titre au dossier.")
            title:RequestFocus()
            return
        end
        local miss = MDT.SigMissing(CurSig())
        if #miss > 0 then
            chat.AddText(C.bad, "[MDT] ", color_white, "Signature obligatoire : il manque " .. table.concat(miss, ", ") .. ".")
            surface.PlaySound("buttons/button10.wav")
            MDT.QuickSig(sigIdx, FillSigCombo)
            return
        end
        net.Start("MDT_SaveRecord")
        net.WriteTable({
            id = rec and rec.id or 0,
            type = chosenType or (rec and rec.type) or "rapport",
            title = title:GetValue(),
            subject = subject:GetValue(),
            status = statusCb:GetValue(),
            content = content:GetValue(),
            signature = table.Copy(CurSig()),
        })
        net.SendToServer()
        f:Remove()
    end

    local save = Btn(bar,
        function() return SigOK() and "Valider et publier" or "Signature requise" end,
        function() return SigOK() and C.ok or Color(80, 92, 128) end,
        Submit)
    save:Dock(RIGHT)
    save:SetWide(230)
    local cancel = Btn(bar, "Annuler", C.panel2, function() f:Remove() end)
    cancel:Dock(RIGHT)
    cancel:SetWide(140)
    cancel:DockMargin(0, 0, 10, 0)

    -- si la signature est déjà incomplète à l'ouverture, on prévient
    if not SigOK() then
        timer.Simple(0.2, function()
            chat.AddText(C.warn, "[MDT] ", color_white, "Ta signature est incomplète : complète-la pour pouvoir valider le dossier.")
        end)
    end
end

---------------------------------------------------------------
-- PAGE : Dossiers
---------------------------------------------------------------
local function PageRecords(parent)
    local p = Page(parent)
    p.Filter = ""
    p.Query = ""
    p.Sel = nil

    local top = Row(p, 44, 8)
    local filters = { { "", "Tous" } }
    for _, t in ipairs(MDT.Config.RecordTypes) do filters[#filters + 1] = { t.id, t.plural or t.name } end
    for _, fl in ipairs(filters) do
        local id = fl[1]
        top:AddItem(Btn(nil, fl[2],
            function() return p.Filter == id and C.accent or C.panel2 end,
            function() p.Filter = id MDT.RequestRecords(p.Filter, p.Query) end))
    end

    -- IMPORTANT : le champ doit être créé AVEC son parent (sinon il ne reçoit pas le clavier)
    local search = vgui.Create("DTextEntry", top)
    StyleEntry(search)
    search:SetUpdateOnType(true)
    search.PH = "Rechercher : nom, prénom, titre, n°, agent..."
    local function Fire()
        timer.Remove("MDT_Search")
        if IsValid(p) then
            p.Query = search:GetValue()
            MDT.RequestRecords(p.Filter, p.Query)
        end
    end
    search.OnChange = function()
        p.Query = search:GetValue()
        timer.Create("MDT_Search", 0.3, 1, function()
            if IsValid(p) then MDT.RequestRecords(p.Filter, p.Query) end
        end)
    end
    search.OnEnter = Fire
    top:AddItem(search, 2.8)
    timer.Simple(0.1, function() if IsValid(search) then search:RequestFocus() end end)
    top:AddItem(Btn(nil, "+ Nouveau dossier", C.ok, function() MDT.OpenEditor(nil) end), 1.5)
    p.OnRemove = function() timer.Remove("MDT_Search") end

    -- (BOTTOM / LEFT avant les FILL)
    local body = vgui.Create("DPanel", p)
    body:Dock(FILL)
    body.Paint = noop

    local left = vgui.Create("DScrollPanel", body)
    left:Dock(LEFT)
    left:SetWide(430)
    left:DockMargin(0, 0, 12, 0)
    StyleScroll(left)

    local right = vgui.Create("DPanel", body)
    right:Dock(FILL)
    right.Paint = function(s, w, h)
        CardBG(w, h, 16)
        if not p.Sel then
            draw.SimpleText("Sélectionne un dossier", "MDT.H2", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local bar = vgui.Create("DPanel", right)
    bar:Dock(BOTTOM)
    bar:SetTall(54)
    bar:DockMargin(18, 0, 18, 14)
    bar.Paint = noop

    local det = vgui.Create("DScrollPanel", right)
    det:Dock(FILL)
    det:DockMargin(18, 16, 14, 8)
    StyleScroll(det)

    function p:ShowRecord(rec)
        det:Clear()
        bar:Clear()
        if not rec then return end
        local t = MDT.TypeByID[rec.type] or { name = "?", color = C.accent }

        AddText(det, string.upper(t.name) .. "  #" .. rec.id .. "   •   " .. (rec.status or ""), "MDT.Small", t.color)
        AddText(det, rec.title or "", "MDT.Title", C.text, 4)
        if (rec.subject or "") ~= "" then
            AddText(det, "Personne concernée : " .. rec.subject, "MDT.Text", C.text, 8)
        end
        local meta = "Rédigé par " .. (rec.author or "?") .. " le " .. os.date("%d/%m/%Y à %H:%M", rec.created or 0)
        if rec.editor then meta = meta .. "  (modifié par " .. rec.editor .. " le " .. os.date("%d/%m/%Y %H:%M", rec.updated or 0) .. ")" end
        AddText(det, meta, "MDT.Small", C.sub, 6)
        AddText(det, (rec.content or "") ~= "" and rec.content or "(Aucun contenu)", "MDT.Text", C.text, 16)

        -- bloc signature
        local sg = rec.signature
        local box = det:Add("DPanel")
        box:Dock(TOP)
        box:SetTall(sg and 112 or 44)
        box:DockMargin(0, 20, 8, 12)
        box.Paint = function(s, w, h)
            RB(12, 0, 0, w, h, C.bg2)
            if not sg then
                draw.SimpleText("Dossier non signé (ancien dossier)", "MDT.Small", 16, h / 2, C.warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                return
            end
            RB(2, 10, 14, 4, h - 28, C.ok)
            draw.SimpleText("SIGNÉ PAR", "MDT.Small", 26, 12, C.sub)
            draw.SimpleText(string.Trim((sg.prenom or "") .. " " .. (sg.nom or "")), "MDT.H2", 26, 30, C.text)
            local l2 = {}
            if (sg.matricule or "") ~= "" then l2[#l2 + 1] = "Matricule " .. sg.matricule end
            if (sg.grade or "") ~= "" then l2[#l2 + 1] = sg.grade end
            if (sg.service or "") ~= "" then l2[#l2 + 1] = sg.service end
            if (sg.tel or "") ~= "" then l2[#l2 + 1] = "Tél. " .. sg.tel end
            draw.SimpleText(string.sub(table.concat(l2, "  •  "), 1, 90), "MDT.Small", 26, 62, C.sub)
            if (sg.extra or "") ~= "" then
                draw.SimpleText(string.sub(sg.extra, 1, 90), "MDT.Small", 26, 82, C.sub)
            end
            draw.SimpleText(os.date("%d/%m/%Y à %H:%M", rec.signedAt or rec.updated or 0), "MDT.Small", w - 16, 12, C.sub, TEXT_ALIGN_RIGHT)
        end

        if rec.canEdit then
            local del = Btn(bar, "Supprimer", C.bad, function()
                Derma_Query("Supprimer définitivement le dossier #" .. rec.id .. " ?", "Confirmation",
                    "Supprimer", function()
                        net.Start("MDT_DeleteRecord")
                        net.WriteUInt(rec.id, 32)
                        net.SendToServer()
                        p.Sel = nil
                        p:ShowRecord(nil)
                    end,
                    "Annuler", noop)
            end)
            del:Dock(RIGHT)
            del:SetWide(150)
            local edit = Btn(bar, "Modifier", C.accent, function() MDT.OpenEditor(rec) end)
            edit:Dock(RIGHT)
            edit:SetWide(150)
            edit:DockMargin(0, 0, 10, 0)
        end
    end

    function p:Populate()
        left:Clear()

        if string.Trim(self.Query or "") ~= "" then
            local h = left:Add("DPanel")
            h:Dock(TOP)
            h:SetTall(26)
            h:DockMargin(0, 0, 8, 4)
            local n = #MDT.RecordList
            h.Paint = function(s, w, hh)
                draw.SimpleText(n .. " résultat(s) pour « " .. string.sub(p.Query, 1, 30) .. " »", "MDT.Small", 4, hh / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        if #MDT.RecordList == 0 then
            local e = left:Add("DPanel")
            e:Dock(TOP)
            e:SetTall(80)
            e:DockMargin(0, 0, 8, 0)
            e.Paint = function(s, w, h)
                CardBG(w, h, 14)
                draw.SimpleText("Aucun dossier", "MDT.Text", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end
        for _, r in ipairs(MDT.RecordList) do
            local t = MDT.TypeByID[r.type] or { name = "?", color = C.accent }
            local card = left:Add("DButton")
            card:Dock(TOP)
            card:SetTall(66)
            card:DockMargin(0, 0, 8, 6)
            card:SetText("")
            card.Paint = function(s, w, h)
                local selected = p.Sel == r.id
                RB(12, 0, 0, w, h, selected and C.accent or C.line)
                RB(11, 1, 1, w - 2, h - 2, selected and C.panel2 or (s:IsHovered() and Color(20, 31, 66) or C.panel))
                RB(2, 9, 12, 4, h - 24, t.color)
                draw.SimpleText(string.upper(t.name) .. "  #" .. r.id, "MDT.Small", 22, 10, t.color)
                draw.SimpleText(string.sub(r.title or "", 1, 38), "MDT.Text", 22, 26, C.text)
                local sub = ((r.subject or "") ~= "" and (r.subject .. "  •  ") or "") .. (r.status or "")
                draw.SimpleText(string.sub(sub, 1, 52), "MDT.Small", 22, h - 20, C.sub)
                draw.SimpleText(os.date("%d/%m/%y", r.created or 0), "MDT.Small", w - 12, 10, C.sub, TEXT_ALIGN_RIGHT)
            end
            card.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                p.Sel = r.id
                MDT.RequestRecord(r.id)
            end
        end
        if MDT.RecordsCapped then
            local e = left:Add("DPanel")
            e:Dock(TOP)
            e:SetTall(40)
            e:DockMargin(0, 0, 8, 0)
            e.Paint = function(s, w, h)
                draw.SimpleText("Résultats limités : affine ta recherche", "MDT.Small", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    function p:OnData(kind)
        if kind == "records" then
            self:Populate()
        elseif kind == "record" then
            local rec = MDT.CurrentRecord
            if rec and rec.id == self.Sel then self:ShowRecord(rec) end
        elseif kind == "dirty" then
            MDT.RequestRecords(self.Filter, self.Query)
            if self.Sel then MDT.RequestRecord(self.Sel) end
        end
    end

    MDT.RequestRecords("", "")
    p:Populate()
    return p
end

---------------------------------------------------------------
-- PAGE : Signatures
---------------------------------------------------------------
local function PageSigs(parent)
    local p = Page(parent)
    MDT.LoadSigs()
    local function S() return MDT.Sigs end
    p.Sel = math.Clamp(S().default or 1, 1, #S().list)

    local entries = {}
    local CurrentFromForm

    ---------------------------------------------------------
    -- Colonne gauche : liste des modèles
    ---------------------------------------------------------
    local left = vgui.Create("DPanel", p)
    left:Dock(LEFT)
    left:SetWide(270)
    left:DockMargin(0, 0, 14, 0)
    left.Paint = function(s, w, h) CardBG(w, h, 16) end

    local newBtn = Btn(left, "+ Nouveau modèle", C.ok, function()
        table.insert(S().list, { name = "Nouveau modèle" })
        MDT.SaveSigs()
        p:Select(#S().list)
    end)
    newBtn:Dock(BOTTOM)
    newBtn:SetTall(44)
    newBtn:DockMargin(12, 0, 12, 12)

    local list = vgui.Create("DScrollPanel", left)
    list:Dock(FILL)
    list:DockMargin(12, 12, 12, 8)
    StyleScroll(list)

    ---------------------------------------------------------
    -- Colonne droite
    -- ATTENTION à l'ordre : les panneaux docqués en BAS doivent
    -- être créés AVANT le panneau FILL, sinon ils recouvrent les
    -- derniers champs (et on ne peut plus y écrire).
    ---------------------------------------------------------
    local right = vgui.Create("DPanel", p)
    right:Dock(FILL)
    right.Paint = function(s, w, h)
        CardBG(w, h, 16)
        draw.SimpleText("MES INFOS POLICIER  (champs * obligatoires pour valider un dossier)", "MDT.Small", 18, 14, C.sub)
        local miss = MDT.SigMissing(CurrentFromForm and CurrentFromForm() or {})
        if #miss == 0 then
            RB(5, w - 150, 14, 10, 10, C.ok)
            draw.SimpleText("Signature valide", "MDT.Small", w - 134, 19, C.ok, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            RB(5, w - 160, 14, 10, 10, C.bad)
            draw.SimpleText("Incomplète", "MDT.Small", w - 144, 19, C.bad, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- 1) zone du bas (boutons + aperçu)
    local bottom = vgui.Create("DPanel", right)
    bottom:Dock(BOTTOM)
    bottom:SetTall(170)
    bottom:DockMargin(18, 8, 18, 14)
    bottom.Paint = noop

    local btns = vgui.Create("DPanel", bottom)
    btns:Dock(BOTTOM)
    btns:SetTall(42)
    btns:DockMargin(0, 8, 0, 0)
    btns.Paint = noop

    local prev = vgui.Create("DPanel", bottom)
    prev:Dock(FILL)
    prev.Paint = function(s, w, h)
        RB(10, 0, 0, w, h, C.bg2)
        draw.SimpleText("APERÇU", "MDT.Small", 12, 8, C.sub)
    end
    local prevLbl = vgui.Create("DLabel", prev)
    prevLbl:Dock(FILL)
    prevLbl:DockMargin(12, 28, 12, 8)
    prevLbl:SetFont("MDT.Small")
    prevLbl:SetTextColor(C.text)
    prevLbl:SetContentAlignment(7)
    prevLbl:SetWrap(true)

    -- 2) formulaire (FILL) en dernier
    local form = vgui.Create("DScrollPanel", right)
    form:Dock(FILL)
    form:DockMargin(18, 38, 18, 0)
    StyleScroll(form)

    local function OnEdit() p:UpdatePreview() end

    AddLabel(form, "Nom du modèle (ex : Standard, ACU banalisé...)")
    local nameE = form:Add("DTextEntry")
    nameE:Dock(TOP)
    nameE:SetTall(32)
    StyleEntry(nameE)
    nameE.OnChange = OnEdit
    entries.name = nameE

    AddSigFields(form, entries, OnEdit)

    AddLabel(form, "Texte additionnel (optionnel)")
    local extraE = form:Add("DTextEntry")
    extraE:Dock(TOP)
    extraE:SetTall(72)
    extraE:SetMultiline(true)
    StyleEntry(extraE)
    extraE.OnChange = OnEdit
    entries.extra = extraE

    CurrentFromForm = function()
        local sg = {}
        for k, e in pairs(entries) do sg[k] = string.Trim(e:GetValue()) end
        return sg
    end

    function p:UpdatePreview()
        local t = BuildSigText(CurrentFromForm())
        prevLbl:SetText(t ~= "" and t or "(vide)")
    end

    function p:RefreshList()
        list:Clear()
        for i, sg in ipairs(S().list) do
            local b = list:Add("DButton")
            b:Dock(TOP)
            b:SetTall(48)
            b:DockMargin(0, 0, 0, 6)
            b:SetText("")
            b.Paint = function(s, w, h)
                RB(10, 0, 0, w, h, p.Sel == i and C.accent or (s:IsHovered() and C.panel2 or C.bg2))
                draw.SimpleText(string.sub(sg.name or ("Modèle " .. i), 1, 18), "MDT.Text", 14, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if S().default == i then
                    draw.SimpleText("DÉFAUT", "MDT.Small", w - 12, h / 2, p.Sel == i and color_white or C.ok, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
            b.DoClick = function() p:Select(i) end
        end
    end

    function p:Select(i)
        self.Sel = i
        local sg = S().list[i] or {}
        for k, e in pairs(entries) do e:SetValue(sg[k] or "") end
        self:RefreshList()
        self:UpdatePreview()
    end

    local save = Btn(btns, "Enregistrer", C.ok, function()
        local cur = CurrentFromForm()
        if cur.name == "" then cur.name = "Modèle " .. p.Sel end
        S().list[p.Sel] = cur
        MDT.SaveSigs()
        p:RefreshList()
        local miss = MDT.SigMissing(cur)
        if #miss > 0 then
            chat.AddText(C.warn, "[MDT] ", color_white, "Signature enregistrée mais incomplète (il manque : " .. table.concat(miss, ", ") .. ").")
        else
            chat.AddText(C.accent, "[MDT] ", color_white, "Signature enregistrée.")
        end
    end)
    save:Dock(LEFT)
    save:SetWide(150)
    local def = Btn(btns, "Par défaut", C.accent, function()
        S().default = p.Sel
        MDT.SaveSigs()
        p:RefreshList()
    end)
    def:Dock(LEFT)
    def:SetWide(130)
    def:DockMargin(8, 0, 0, 0)
    local del = Btn(btns, "Supprimer", C.bad, function()
        if #S().list <= 1 then return end
        table.remove(S().list, p.Sel)
        if S().default > #S().list then S().default = 1 end
        MDT.SaveSigs()
        p:Select(1)
    end)
    del:Dock(RIGHT)
    del:SetWide(130)

    p:Select(p.Sel)
    return p
end

---------------------------------------------------------------
-- Fenêtre principale (terminal)
---------------------------------------------------------------
---------------------------------------------------------------
-- PAGE : Mandats de perquisition
---------------------------------------------------------------
MDT.Warrants = MDT.Warrants or {}

net.Receive("MDT_WarrantList", function()
    MDT.Warrants = net.ReadTable() or {}
    MDT.Refresh("warrants")
end)

net.Receive("MDT_DoorInfo", function()
    MDT.DoorPending = nil
    local info = net.ReadTable() or { status = "nodoor" }
    MDT.ShowDoorPopup(info)
end)

function MDT.QueryDoor()
    MDT.DoorPending = CurTime()
    net.Start("MDT_DoorQuery")
    net.SendToServer()
    local t = MDT.DoorPending
    timer.Simple(2, function()
        if MDT.DoorPending == t then
            MDT.DoorPending = nil
            chat.AddText(C.bad, "[MDT] ", color_white, "Pas de réponse du serveur. Vérifie que sv_mdt_warrants.lua est bien dans autorun/server, ou utilise « Choisir un joueur ».")
        end
    end)
end

local function SplitName(nick)
    local f, l = string.match(nick or "", "^(%S+)%s+(.+)$")
    if f then return f, l end
    return nick or "?", ""
end

-- Fenêtre : motif du mandat (obligatoire)
function MDT.PromptWarrant(info)
    if IsValid(MDT.WarrantPrompt) then MDT.WarrantPrompt:Remove() end
    local minLen = (MDT.Config.Warrant and MDT.Config.Warrant.MinReason) or 5
    local f = vgui.Create("DFrame")
    f:SetSize(520, 250)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    f.Err = false
    f.Paint = function(s2, w, h)
        RB(6, 0, 0, w, h, C.line)
        RB(5, 1, 1, w - 2, h - 2, C.bg)
        draw.SimpleText("MANDAT DE PERQUISITION", "MDT.H2", 20, 18, C.text)
        draw.SimpleText("Visé : " .. (info.ownerName or "?"), "MDT.Text", 20, 48, C.sub)
        draw.SimpleText("MOTIF DU MANDAT  *", "MDT.Small", 20, 84, C.sub)
        if s2.Err then draw.SimpleText("Le motif est obligatoire (" .. minLen .. " caractères minimum).", "MDT.Small", 20, 148, C.bad) end
        draw.SimpleText("Commande envoyée : /wanted " .. (info.ownerName or "?") .. " <motif>", "MDT.Small", 20, h - 76, C.sub)
    end
    MDT.WarrantPrompt = f

    local e = vgui.Create("DTextEntry", f)
    e:SetPos(20, 104)
    e:SetSize(480, 36)
    StyleEntry(e)
    e:SetUpdateOnType(true)
    e:RequestFocus()

    local function Send()
        local reason = string.Trim(e:GetValue())
        if #reason < minLen then f.Err = true surface.PlaySound("buttons/button10.wav") return end
        net.Start("MDT_WarrantAdd")
        net.WriteString(info.ownerSid or "")
        net.WriteString(reason)
        net.WriteBool(info.manual and true or false)
        net.SendToServer()
        if IsValid(MDT.DoorPopup) then MDT.DoorPopup:Remove() end
        f:Remove()
    end
    e.OnEnter = Send

    local cancel = Btn(f, "ANNULER", C.panel2, function() f:Remove() end, "MDT.Small")
    cancel:SetPos(20, 196) cancel:SetSize(150, 40)
    local ok = Btn(f, "ENVOYER LE MANDAT", C.bad, Send, "MDT.Small")
    ok:SetPos(300, 196) ok:SetSize(200, 40)
end

-- Petite fenêtre : propriétaire de la porte visée
function MDT.ShowDoorPopup(info)
    if IsValid(MDT.DoorPopup) then MDT.DoorPopup:Remove() end
    local f = vgui.Create("DFrame")
    local owned = info.status == "owned"
    f:SetSize(480, owned and 330 or 210)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    MDT.DoorPopup = f

    local msgs = {
        nodoor   = "Aucune porte visée. Place-toi face à une porte (moins de " .. math.floor((info.range or 200) * 0.01905) .. " m) puis réessaie.",
        nodarkrp = "Gestion des portes DarkRP introuvable sur cette porte.",
        unowned  = "Cette porte n'appartient à personne.",
        jobowned = "Porte attribuée à : " .. table.concat(info.teams or {}, ", ") .. (info.group and (" " .. info.group) or "") .. " (aucun propriétaire joueur).",
    }

    f.Paint = function(s2, w, h)
        RB(6, 0, 0, w, h, C.line)
        RB(5, 1, 1, w - 2, h - 2, C.bg)
        draw.SimpleText("PORTE VISÉE", "MDT.H2", 20, 20, C.text)
        if info.id and info.title ~= nil then
            draw.SimpleText("n°" .. tostring(info.id) .. (info.title ~= "" and ("  —  " .. info.title) or ""), "MDT.Small", w - 20, 24, C.sub, TEXT_ALIGN_RIGHT)
        end
        surface.SetDrawColor(C.line)
        surface.DrawRect(20, 50, w - 40, 1)

        if owned then
            local pre, nom = SplitName(info.ownerName)
            draw.SimpleText("PROPRIÉTAIRE", "MDT.Small", 20, 68, C.gold)
            draw.SimpleText("PRÉNOM", "MDT.Small", 20, 94, C.sub)
            draw.SimpleText(Fit(pre, "MDT.Name", 200), "MDT.Name", 20, 110, C.text)
            draw.SimpleText("NOM", "MDT.Small", 250, 94, C.sub)
            draw.SimpleText(Fit(string.upper(nom ~= "" and nom or "—"), "MDT.Name", 210), "MDT.Name", 250, 110, C.text)
            local co = #(info.coowners or {}) > 0 and table.concat(info.coowners, ", ") or "Aucun"
            draw.SimpleText("COLOCATAIRES", "MDT.Small", 20, 158, C.sub)
            draw.SimpleText(Fit(co, "MDT.Text", w - 40), "MDT.Text", 20, 176, C.text)
        end
    end
    if not owned then
        local l = vgui.Create("DLabel", f)
        l:SetPos(20, 64) l:SetSize(440, 72)
        l:SetFont("MDT.Text") l:SetTextColor(C.text) l:SetWrap(true)
        l:SetText(msgs[info.status] or "?")
    end

    if owned then
        local b = Btn(f, "DEMANDER UN MANDAT DE PERQUISITION", C.bad, function() MDT.PromptWarrant(info) end, "MDT.Small")
        b:SetPos(20, 226) b:SetSize(440, 42)
    end
    local c = Btn(f, "FERMER", C.panel2, function() f:Remove() end, "MDT.Small")
    c:SetPos(20, owned and 276 or 150) c:SetSize(440, 36)
end

local function PageWarrants(parent)
    local p = Page(parent)
    p.View = "main"

    local main = vgui.Create("DPanel", p)
    main:Dock(FILL)
    local hist = vgui.Create("DPanel", p)
    hist:Dock(FILL)
    hist:SetVisible(false)
    local pick = vgui.Create("DPanel", p)
    pick:Dock(FILL)
    pick:SetVisible(false)

    local function Show(v)
        p.View = v
        main:SetVisible(v == "main")
        hist:SetVisible(v == "history")
        pick:SetVisible(v == "pick")
        if v == "pick" and p.PopulatePick then p:PopulatePick() end
    end

    -----------------------------------------------------------
    -- Vue principale
    -----------------------------------------------------------
    main.Paint = function(s, w, h)
        CardBG(w, h)
        CardHead(w, "Mandats de perquisition")
        draw.SimpleText("1.  Place-toi face à la porte et vise-la (à moins de 4 mètres).", "MDT.Text", 24, 62, C.text)
        draw.SimpleText("2.  Clique sur « Qui possède la porte visée ? » : le nom et le prénom du propriétaire s'affichent.", "MDT.Text", 24, 88, C.text)
        draw.SimpleText("3.  Demande le mandat : le motif est obligatoire, la commande /wanted est lancée pour toi.", "MDT.Text", 24, 114, C.text)

        draw.SimpleText("DERNIERS MANDATS", "MDT.Small", 24, 230, C.gold)
        local list = MDT.Warrants
        if #list == 0 then
            draw.SimpleText("Aucun mandat enregistré", "MDT.Text", 24, 258, C.sub)
        end
        for i = 1, math.min(#list, 5) do
            local r = list[i]
            local y = 252 + (i - 1) * 40
            RB(0, 24, y, w - 48, 36, i % 2 == 0 and Color(255, 255, 255, 5) or C.bg2)
            draw.SimpleText("#" .. r.id .. "  " .. os.date("%d/%m %H:%M", r.time or 0), "MDT.Small", 34, y + 10, C.sub)
            draw.SimpleText(Fit((r.officer and r.officer.name or "?") .. "  →  " .. (r.target and r.target.name or "?"), "MDT.Small", 330), "MDT.Small", 190, y + 10, C.text)
            draw.SimpleText(Fit(r.reason or "", "MDT.Small", w - 600), "MDT.Small", 540, y + 10, C.sub)
        end
    end
    local b1 = Btn(main, "QUI POSSÈDE LA PORTE VISÉE ?", C.accent, function() MDT.QueryDoor() end, "MDT.H2")
    b1:SetPos(24, 150) b1:SetSize(340, 60)
    local b3 = Btn(main, "CHOISIR UN JOUEUR", C.accent, function() Show("pick") end, "MDT.H2")
    b3:SetPos(376, 150) b3:SetSize(250, 60)
    local b2 = Btn(main, function() return "HISTORIQUE  (" .. #MDT.Warrants .. ")" end, C.panel2, function() Show("history") end, "MDT.H2")
    b2:SetPos(638, 150) b2:SetSize(250, 60)

    -----------------------------------------------------------
    -- Choix manuel d'un joueur (sans passer par la porte)
    -----------------------------------------------------------
    pick.Paint = function(s, w, h)
        CardBG(w, h)
        CardHead(w, "Choisir le joueur visé par le mandat", "clique sur un nom")
    end
    local pback = Btn(pick, "← RETOUR", C.panel2, function() Show("main") end, "MDT.Small")
    local psearch = vgui.Create("DTextEntry", pick)
    StyleEntry(psearch)
    psearch.PH = "Rechercher un joueur..."
    psearch:SetUpdateOnType(true)
    local psc = vgui.Create("DScrollPanel", pick)
    StyleScroll(psc)
    pick.PerformLayout = function(s, w, h)
        pback:SetPos(w - 110, 5) pback:SetSize(98, 26)
        psearch:SetPos(16, 46) psearch:SetSize(w - 32, 32)
        psc:SetPos(12, 88) psc:SetSize(w - 24, h - 100)
    end
    function p:PopulatePick()
        psc:Clear()
        local q = string.lower(psearch:GetValue())
        local me = LocalPlayer()
        local list = {}
        for _, pl in ipairs(player.GetAll()) do
            if pl ~= me and (q == "" or string.find(string.lower(pl:Nick()), q, 1, true)) then list[#list + 1] = pl end
        end
        table.sort(list, function(a, b) return a:Nick() < b:Nick() end)
        for _, pl in ipairs(list) do
            local b = psc:Add("DButton")
            b:Dock(TOP)
            b:SetTall(46)
            b:DockMargin(0, 0, 8, 4)
            b:SetText("")
            b.Paint = function(s2, w, h)
                RB(4, 0, 0, w, h, s2:IsHovered() and C.panel2 or C.bg2)
                RB(0, 0, 0, 3, h, C.accent)
                if not IsValid(pl) then return end
                draw.SimpleText(pl:Nick(), "MDT.Text", 16, 9, C.text)
                draw.SimpleText(team.GetName(pl:Team()), "MDT.Small", 16, 28, C.sub)
                draw.SimpleText("DEMANDER UN MANDAT  →", "MDT.Small", w - 16, h / 2, C.bad, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                if IsValid(pl) then MDT.PromptWarrant({ ownerName = pl:Nick(), ownerSid = MDT.SID(pl), manual = true }) end
            end
        end
        if #list == 0 then
            local l = psc:Add("DLabel")
            l:Dock(TOP) l:SetTall(40) l:SetFont("MDT.Text") l:SetTextColor(C.sub) l:SetText("Aucun joueur trouvé")
        end
    end
    psearch.OnChange = function() p:PopulatePick() end

    -----------------------------------------------------------
    -- Historique
    -----------------------------------------------------------
    hist.Paint = function(s, w, h)
        CardBG(w, h)
        CardHead(w, "Historique des mandats de perquisition", #MDT.Warrants .. " enregistrés")
    end
    local back = Btn(hist, "← RETOUR", C.panel2, function() Show("main") end, "MDT.Small")
    local search = vgui.Create("DTextEntry", hist)
    StyleEntry(search)
    search.PH = "Rechercher (agent, personne visée, motif...)"
    search:SetUpdateOnType(true)
    local sc = vgui.Create("DScrollPanel", hist)
    StyleScroll(sc)
    hist.PerformLayout = function(s, w, h)
        back:SetPos(w - 110, 5) back:SetSize(98, 26)
        search:SetPos(16, 46) search:SetSize(w - 32, 32)
        sc:SetPos(12, 88) sc:SetSize(w - 24, h - 100)
    end

    local function Fold(t) return string.lower(tostring(t or "")) end
    function p:Populate()
        sc:Clear()
        local q = Fold(search:GetValue())
        local shown = 0
        for _, r in ipairs(MDT.Warrants) do
            local o, t = r.officer or {}, r.target or {}
            local hay = Fold(table.concat({ o.name or "", o.rank or "", o.badge or "", t.name or "", r.reason or "", r.id or "" }, " "))
            if q == "" or string.find(hay, q, 1, true) then
                shown = shown + 1
                local card = sc:Add("DPanel")
                card:Dock(TOP)
                card:SetTall(96)
                card:DockMargin(0, 0, 8, 6)
                card.Paint = function(s2, w, h)
                    RB(4, 0, 0, w, h, C.bg2)
                    RB(0, 0, 0, 3, h, C.bad)
                    draw.SimpleText("MANDAT #" .. r.id, "MDT.Small", 16, 10, C.gold)
                    draw.SimpleText(os.date("%d/%m/%Y  %H:%M", r.time or 0), "MDT.Small", w - 14, 10, C.sub, TEXT_ALIGN_RIGHT)
                    draw.SimpleText("AGENT", "MDT.Small", 16, 32, C.sub)
                    draw.SimpleText(Fit((o.name or "?") .. "   —   " .. V(o.rank) .. "   —   Badge " .. V(o.badge), "MDT.Text", w - 110), "MDT.Text", 90, 30, C.text)
                    draw.SimpleText("VISÉ", "MDT.Small", 16, 54, C.sub)
                    draw.SimpleText(Fit((t.name or "?") .. ((r.door and r.door.title and r.door.title ~= "") and ("   (" .. r.door.title .. ")") or ""), "MDT.Text", w - 110), "MDT.Text", 90, 52, C.text)
                    draw.SimpleText("MOTIF", "MDT.Small", 16, 76, C.sub)
                    draw.SimpleText(Fit(r.reason or "", "MDT.Text", w - 110), "MDT.Text", 90, 74, C.text)
                end
            end
        end
        if shown == 0 then
            local l = sc:Add("DLabel")
            l:Dock(TOP)
            l:SetTall(40)
            l:SetFont("MDT.Text")
            l:SetTextColor(C.sub)
            l:SetText("Aucun mandat" .. (q ~= "" and " ne correspond à la recherche" or " enregistré"))
        end
    end
    search.OnChange = function() p:Populate() end

    function p:OnData(kind)
        if kind == "warrants" then self:Populate() end
    end

    net.Start("MDT_WarrantReq")
    net.SendToServer()
    p:Populate()
    return p
end

local PageDefs = {
    { id = "home",    name = "Tableau de bord", build = PageHome },
    { id = "roster",  name = "Effectif",        build = PageRoster },
    { id = "calls",   name = "Appels",          build = PageCalls,
      badge = function() return #MDT.Calls end },
    { id = "map",     name = "Carte",           build = PageMap },
    { id = "records", name = "Dossiers",        build = PageRecords },
    { id = "sigs",    name = "Signatures",      build = PageSigs },
    { id = "warrants", name = "Mandats perquisition", build = PageWarrants },
}

function MDT.SetPage(id)
    if not IsValid(MDT.Content) then return end
    if IsValid(MDT.PageObj) then MDT.PageObj:Remove() end
    MDT.PageID = id
    for _, pg in ipairs(PageDefs) do
        if pg.id == id then MDT.PageObj = pg.build(MDT.Content) end
    end
end

function MDT.Close()
    if IsValid(MDT.Frame) then MDT.Frame:Remove() end
end

function MDT.Open()
    local ply = LocalPlayer()
    if not MDT.IsCop(ply) then
        chat.AddText(C.bad, "[MDT] ", color_white, "Cette tablette est réservée à la police.")
        return
    end
    if IsValid(MDT.Frame) then MDT.Frame:Remove() end
    MDT.LoadSigs(true)

    net.Start("MDT_Open")
    net.SendToServer()

    local w = math.min(1400, ScrW() - 30)
    local h = math.min(830, ScrH() - 30)
    local SIDE = 228

    -- DFrame (et non un simple DPanel) : garantit la saisie clavier dans tous les champs
    local f = vgui.Create("DFrame")
    f:SetSize(w, h)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:SetSizable(false)
    f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    f:SetMouseInputEnabled(true)
    f.Paint = function(s, pw, ph)
        RB(6, 0, 0, pw, ph, C.line)
        RB(5, 1, 1, pw - 2, ph - 2, C.bg)
    end
    f.OnRemove = function()
        if IsValid(LocalPlayer()) then
            net.Start("MDT_Close")
            net.SendToServer()
        end
    end
    f.Think = function(s)
        if not LocalPlayer():Alive() or not MDT.IsCop(LocalPlayer()) then MDT.Close() end
    end
    MDT.Frame = f

    ---------------------------------------------------------
    -- Barre latérale
    ---------------------------------------------------------
    local side = vgui.Create("DPanel", f)
    side:SetPos(1, 1)
    side:SetSize(SIDE, h - 2)
    side:DockPadding(0, 124, 0, 14)
    side.Paint = function(s, sw, sh)
        RBx(5, 0, 0, sw, sh, Color(10, 13, 18), true, false, true, false)
        surface.SetDrawColor(C.line)
        surface.DrawRect(sw - 1, 0, 1, sh)

        local B = MDT.Config.Branding or {}
        DrawSeal(43, 45, 24)
        local first, rest = string.match(B.agency or "SHERIFF'S DEPARTMENT", "^(%S+)%s*(.*)$")
        draw.SimpleText(first or "", "MDT.Small", 78, 28, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(rest or "", "MDT.Small", 78, 45, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(B.county or "", "MDT.Small", 78, 62, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        surface.SetDrawColor(C.line)
        surface.DrawRect(20, 88, sw - 40, 1)
        draw.SimpleText("NAVIGATION", "MDT.Small", 20, 104, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local footer = vgui.Create("DPanel", side)
    footer:Dock(BOTTOM)
    footer:SetTall(200)
    footer:DockMargin(16, 0, 16, 0)
    footer.Paint = function(s, fw, fh)
        MDT.LoadSigs()
        local sg = MDT.Sigs.list[MDT.Sigs.default or 1] or {}
        local nm = string.Trim((sg.prenom or "") .. " " .. (sg.nom or ""))
        if nm == "" then nm = LocalPlayer():Nick() end
        local rank = MDT.MyRank() ~= "" and MDT.MyRank() or (sg.grade or "")
        draw.NoTexture()
        surface.SetDrawColor(C.line)
        surface.DrawRect(0, 0, fw, 1)
        surface.SetDrawColor(C.accent)
        surface.DrawRect(0, 0, 3, 52)
        draw.SimpleText(Fit(nm, "MDT.Text", fw - 14), "MDT.Text", 12, 10, C.text)
        draw.SimpleText(Fit(V(rank), "MDT.Small", fw - 14), "MDT.Small", 12, 30, C.text)
        draw.SimpleText("Badge " .. V(sg.matricule), "MDT.Small", 12, 46, C.sub)
        draw.SimpleText("SESSION SÉCURISÉE  •  " .. os.date("%H:%M"), "MDT.Small", 0, fh - 4, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
    local lic = Btn(footer, "VÉRIFICATION PERMIS", C.panel2, function() MDT.VerifyLicense() end, "MDT.Small")
    local pos = Btn(footer,
        function() local m = MDT.Me() return (m and m.hidden) and "POSITION : COUPÉE" or "POSITION : ACTIVE" end,
        function() local m = MDT.Me() return (m and m.hidden) and C.bad or C.panel2 end,
        function() MDT.ToggleHidden() end, "MDT.Small")
    local card = Btn(footer, "DONNER MA CARTE", C.accent, function() MDT.GiveCard() end, "MDT.Small")
    footer.PerformLayout = function(s, fw, fh)
        card:SetPos(0, 66) card:SetSize(fw, 34)
        lic:SetPos(0, 106) lic:SetSize(fw, 34)
        pos:SetPos(0, 146) pos:SetSize(fw, 34)
    end

    for _, pg in ipairs(PageDefs) do
        local b = vgui.Create("DButton", side)
        b:Dock(TOP)
        b:SetTall(40)
        b:DockMargin(0, 0, 0, 2)
        b:SetText("")
        b.Paint = function(s, bw, bh)
            local active = MDT.PageID == pg.id
            if active then
                RB(0, 0, 0, bw, bh, C.panel)
                RB(0, 0, 0, 3, bh, C.accent)
            elseif s:IsHovered() then
                RB(0, 0, 0, bw, bh, ColorAlpha(C.panel, 140))
            end
            draw.SimpleText(string.upper(pg.name), "MDT.Small", 22, bh / 2, active and color_white or Color(170, 178, 192), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local n = pg.badge and pg.badge() or 0
            if n > 0 then
                RB(3, bw - 40, bh / 2 - 9, 26, 18, C.bad)
                draw.SimpleText(tostring(n), "MDT.Small", bw - 27, bh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            surface.PlaySound("ui/buttonclick.wav")
            MDT.SetPage(pg.id)
        end
    end

    ---------------------------------------------------------
    -- Zone principale : bandeau + contenu
    ---------------------------------------------------------
    local main = vgui.Create("DPanel", f)
    main:SetPos(SIDE + 18, 18)
    main:SetSize(w - SIDE - 36, h - 36)
    main.Paint = noop

    local hdr = vgui.Create("DPanel", main)
    hdr:Dock(TOP)
    hdr:SetTall(52)
    hdr:DockMargin(0, 0, 0, 14)
    hdr.Paint = function(s, pw, ph)
        CardBG(pw, ph)
        local name = ""
        for _, pg in ipairs(PageDefs) do if pg.id == MDT.PageID then name = pg.name end end
        draw.SimpleText(string.upper(name), "MDT.H2", 18, ph / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetFont("MDT.H2")
        local tw = surface.GetTextSize(string.upper(name))
        draw.SimpleText("Terminal mobile de données  •  Accès réservé aux forces de l'ordre", "MDT.Small", 18 + tw + 18, ph / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local m = MDT.Me()
        local x = pw - 70
        draw.SimpleText(os.date("%H:%M"), "MDT.H2", x, ph / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        if m then
            local st = MDT.StatusByID[m.status] or MDT.Config.Statuses[1]
            draw.SimpleText(string.upper(st.name) .. (m.unit and ("  •  " .. string.upper(m.unit)) or ""), "MDT.Small", x - 74, ph / 2, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            surface.SetFont("MDT.Small")
            local sw2 = surface.GetTextSize(string.upper(st.name) .. (m.unit and ("  •  " .. string.upper(m.unit)) or ""))
            RB(0, x - 74 - sw2 - 16, ph / 2 - 5, 10, 10, st.color)
        end
    end
    local closeBtn = Btn(hdr, "X", C.panel2, function() MDT.Close() end)
    hdr.PerformLayout = function(s, pw, ph) closeBtn:SetPos(pw - 48, 8) closeBtn:SetSize(38, 36) end

    local content = vgui.Create("DPanel", main)
    content:Dock(FILL)
    content.Paint = noop
    MDT.Content = content

    MDT.SetPage("home")
end

concommand.Add("mdt_open", function() MDT.Open() end)
concommand.Add("mdt_close", function() MDT.Close() end)

