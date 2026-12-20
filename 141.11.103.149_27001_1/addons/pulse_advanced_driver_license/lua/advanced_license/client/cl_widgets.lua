-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_widgets.lua
--[[-------------------------------------------------------------------------
    Composants d'interface personnalisés (aucun élément Derma brut visible)
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

-- ===========================================================================
--  FENÊTRE PRINCIPALE (animation d'ouverture/fermeture, flou, en-tête)
-- ===========================================================================
local FRAME = {}

function FRAME:Init()
    self.Title, self.Subtitle, self.IconName = "", "", nil
    self.anim, self.closing = 0, false
    self.HeaderH = S(66)
    self:SetAlpha(0)
    self:DockPadding(0, self.HeaderH, 0, 0)

    self.CloseBtn = vgui.Create("DButton", self)
    self.CloseBtn:SetText("")
    self.CloseBtn.hover = 0
    self.CloseBtn.Paint = function(b, w, h)
        b.hover = Lerp(FrameTime() * 12, b.hover, b:IsHovered() and 1 or 0)
        draw.RoundedBox(S(8), 0, 0, w, h, UI.Alpha(UI.Col("Danger"), 30 + 200 * b.hover))
        local pad = math.floor(w * 0.32)
        surface.SetDrawColor(255, 255, 255, 180 + 75 * b.hover)
        for i = -1, 1 do
            surface.DrawLine(pad + i, pad, w - pad + i, h - pad)
            surface.DrawLine(w - pad + i, pad, pad + i, h - pad)
        end
    end
    self.CloseBtn.DoClick = function() UI.Sound("click") self:Close() end
end

function FRAME:SetHeader(title, subtitle, icon)
    self.Title, self.Subtitle, self.IconName = title or "", subtitle or "", icon
end

function FRAME:SetBaseSize(w, h)
    w, h = math.min(w, ScrW() - S(40)), math.min(h, ScrH() - S(40))
    self:SetSize(w, h)
    self.baseX, self.baseY = (ScrW() - w) / 2, (ScrH() - h) / 2
    self:SetPos(self.baseX, self.baseY + S(30))
end

function FRAME:PerformLayout(w, h)
    local s = S(34)
    self.CloseBtn:SetSize(s, s)
    self.CloseBtn:SetPos(w - s - S(16), (self.HeaderH - s) / 2)
end

function FRAME:Think()
    local target = self.closing and 0 or 1
    self.anim = math.Approach(self.anim, target, FrameTime() * 5)
    local e = self.closing and self.anim or (1 - (1 - self.anim) ^ 3)
    self:SetAlpha(e * 255)
    if self.baseX then self:SetPos(self.baseX, self.baseY + (1 - e) * S(30)) end
    if self.closing and self.anim <= 0 then self:Remove() return end

    if not self.closing and self.EscapeCloses ~= false and input.IsKeyDown(KEY_ESCAPE) and self:IsTopFrame()
        and RealTime() - (PulseDL.LastEscape or 0) > 0.35 then
        PulseDL.LastEscape = RealTime()
        gui.HideGameUI()
        self:Close()
    end
    if self.OnThink then self:OnThink() end
end

-- Seule la fenêtre la plus récente réagit à Échap
function FRAME:IsTopFrame()
    local stack = PulseDL.FrameStack or {}
    for i = #stack, 1, -1 do
        local f = stack[i]
        if IsValid(f) and not f.closing then return f == self end
    end
    return false
end

function FRAME:Close()
    if self.closing then return end
    if self.CanClose and self:CanClose() == false then return end
    self.closing = true
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    if self.OnClose then self:OnClose() end
end

function FRAME:Paint(w, h)
    UI.Blur(self, 6)
    local r = S(12)
    draw.RoundedBox(r, 0, 0, w, h, UI.Col("Background"))
    -- En-tête
    draw.RoundedBoxEx(r, 0, 0, w, self.HeaderH, UI.Col("Header"), true, true, false, false)
    local acc = UI.Col("Accent")
    UI.Gradient(0, 0, w * 0.6, self.HeaderH, UI.Alpha(acc, 35), "right")
    surface.SetDrawColor(acc.r, acc.g, acc.b, 255)
    surface.DrawRect(0, self.HeaderH - S(2), w * 0.25, S(2))
    surface.SetDrawColor(255, 255, 255, 8)
    surface.DrawRect(0, self.HeaderH - 1, w, 1)

    local x = S(20)
    if self.IconName then
        local is = S(36)
        draw.RoundedBox(S(8), x, (self.HeaderH - is) / 2, is, is, UI.Alpha(acc, 50))
        UI.DrawIcon(self.IconName, x + S(6), (self.HeaderH - is) / 2 + S(6), is - S(12), color_white)
        x = x + is + S(14)
    end
    local cy = self.HeaderH / 2
    if self.Subtitle ~= "" then
        draw.SimpleText(self.Title, "PulseDL.22b", x, cy + S(1), UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(self.Subtitle, "PulseDL.14", x, cy + S(1), UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    else
        draw.SimpleText(self.Title, "PulseDL.22b", x, cy, UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("PulseDL.Frame", FRAME, "EditablePanel")

function PulseDL.CreateFrame(w, h, title, subtitle, icon)
    local f = vgui.Create("PulseDL.Frame")
    f:SetBaseSize(S(w), S(h))
    f:SetHeader(title, subtitle, icon)
    f:MakePopup()
    PulseDL.FrameStack = PulseDL.FrameStack or {}
    for i = #PulseDL.FrameStack, 1, -1 do
        if not IsValid(PulseDL.FrameStack[i]) then table.remove(PulseDL.FrameStack, i) end
    end
    table.insert(PulseDL.FrameStack, f)
    return f
end

-- ===========================================================================
--  FENÊTRE À ONGLETS (barre latérale)
-- ===========================================================================
function PulseDL.CreateTabbedFrame(w, h, title, subtitle, icon)
    local f = PulseDL.CreateFrame(w, h, title, subtitle, icon)
    f.Tabs, f.TabOrder = {}, {}

    f.Sidebar = vgui.Create("DPanel", f)
    f.Sidebar:Dock(LEFT)
    f.Sidebar:SetWide(S(220))
    f.Sidebar:DockPadding(S(12), S(14), S(12), S(14))
    f.Sidebar.Paint = function(_, sw, sh)
        draw.RoundedBoxEx(S(12), 0, 0, sw, sh, UI.Col("Header"), false, false, true, false)
    end

    f.Content = vgui.Create("DPanel", f)
    f.Content:Dock(FILL)
    f.Content:DockPadding(S(20), S(18), S(20), S(18))
    f.Content.Paint = nil

    function f:AddTab(id, label, icon2, builder, opts)
        local btn = vgui.Create("DButton", self.Sidebar)
        btn:Dock(opts and opts.bottom and BOTTOM or TOP)
        btn:DockMargin(0, 0, 0, S(6))
        btn:SetTall(S(42))
        btn:SetText("")
        btn.hover, btn.active = 0, 0
        btn.Paint = function(b, bw, bh)
            local isActive = self.ActiveTab == id
            b.hover = Lerp(FrameTime() * 12, b.hover, b:IsHovered() and 1 or 0)
            b.active = Lerp(FrameTime() * 12, b.active, isActive and 1 or 0)
            local acc = UI.Col("Accent")
            draw.RoundedBox(S(8), 0, 0, bw, bh, Color(255, 255, 255, 6 * b.hover))
            if b.active > 0.01 then
                draw.RoundedBox(S(8), 0, 0, bw, bh, UI.Alpha(acc, 45 * b.active))
                draw.RoundedBox(S(2), 0, bh * 0.25, S(3), bh * 0.5, UI.Alpha(acc, 255 * b.active))
            end
            local col = UI.LerpColor(math.max(b.active, b.hover * 0.6), UI.Col("TextDim"), UI.Col("Text"))
            local is = S(18)
            UI.DrawIcon(icon2, S(14), (bh - is) / 2, is, col)
            draw.SimpleText(label, "PulseDL.16b", S(44), bh / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if b.Count and b.Count > 0 then
                UI.Badge(tostring(b.Count), bw - S(10), bh / 2 - S(10), acc, "PulseDL.12b", TEXT_ALIGN_RIGHT)
            end
        end
        btn.DoClick = function() UI.Sound("click") self:SelectTab(id) end
        self.Tabs[id] = { button = btn, builder = builder }
        self.TabOrder[#self.TabOrder + 1] = id
        return btn
    end

    function f:SelectTab(id, ...)
        local tab = self.Tabs[id]
        if not tab then return end
        self.ActiveTab = id
        self.TabArgs = { ... }
        self.Content:Clear()
        self.Content.fade = 0
        local inner = vgui.Create("DPanel", self.Content)
        inner:Dock(FILL)
        inner.Paint = nil
        inner:SetAlpha(0)
        inner:AlphaTo(255, 0.18, 0)
        self.CurrentPage = inner
        tab.builder(inner, ...)
    end

    function f:RefreshTab()
        if self.ActiveTab then self:SelectTab(self.ActiveTab, unpack(self.TabArgs or {})) end
    end

    return f
end

-- ===========================================================================
--  BOUTON
-- ===========================================================================
local BTN = {}

function BTN:Init()
    self:SetText("")
    self.Label, self.Style, self.IconName = "", "accent", nil
    self.hover = 0
    self.Font = "PulseDL.16b"
    self:SetTall(S(38))
    self:SetCursor("hand")
end

function BTN:SetLabel(t) self.Label = t or "" end
function BTN:SetStyle(s) self.Style = s or "accent" end
function BTN:SetIcon(i) self.IconName = i end

function BTN:BaseColor()
    local st = self.Style
    if st == "danger" then return UI.Col("Danger") end
    if st == "success" then return UI.Col("Success") end
    if st == "warning" then return UI.Col("Warning") end
    if st == "ghost" then return UI.Col("PanelLight") end
    if st == "dark" then return UI.Col("Panel") end
    if isstring(st) then return UI.Col("Accent") end
    return st -- couleur personnalisée
end

function BTN:OnDepressed() UI.Sound("click") end

function BTN:Paint(w, h)
    local enabled = self:IsEnabled()
    self.hover = Lerp(FrameTime() * 12, self.hover, (enabled and self:IsHovered()) and 1 or 0)
    local col = UI.Lighten(self:BaseColor(), 22 * self.hover)
    if self:IsDown() then col = UI.Lighten(self:BaseColor(), -10) end
    if not enabled then col = UI.Alpha(col, 70) end
    draw.RoundedBox(S(8), 0, 0, w, h, col)
    if self.hover > 0.01 then
        UI.Gradient(0, 0, w, h, Color(255, 255, 255, 18 * self.hover), "up")
    end
    local textCol = enabled and color_white or Color(255, 255, 255, 120)
    surface.SetFont(self.Font)
    local tw = surface.GetTextSize(self.Label)
    local is = self.IconName and math.floor(h * 0.45) or 0
    local gap = (self.IconName and self.Label ~= "") and S(8) or 0
    local total = tw + is + gap
    local x = (w - total) / 2
    if self.IconName then
        UI.DrawIcon(self.IconName, x, (h - is) / 2, is, textCol)
    end
    draw.SimpleText(self.Label, self.Font, x + is + gap, h / 2, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function BTN:SizeToLabel(pad)
    surface.SetFont(self.Font)
    local tw = surface.GetTextSize(self.Label)
    self:SetWide(tw + (pad or S(20)) * 2 + (self.IconName and S(26) or 0))
end

vgui.Register("PulseDL.Button", BTN, "DButton")

function PulseDL.Button(parent, label, style, icon, onClick)
    local b = vgui.Create("PulseDL.Button", parent)
    b:SetLabel(label)
    b:SetStyle(style)
    b:SetIcon(icon)
    if onClick then b.DoClick = onClick end
    return b
end

-- ===========================================================================
--  CHAMP DE SAISIE
-- ===========================================================================
local TE = {}

function TE:Init()
    self:SetFont("PulseDL.16")
    self:SetTextColor(UI.Col("Text"))
    self:SetCursorColor(UI.Col("Text"))
    self:SetDrawLanguageID(false)
    self:SetTall(S(38))
    self.Placeholder = ""
    self.focus = 0
end

function TE:SetPlaceholder(t) self.Placeholder = t or "" end

function TE:Paint(w, h)
    self.focus = Lerp(FrameTime() * 12, self.focus, self:HasFocus() and 1 or 0)
    local acc = UI.Col("Accent")
    draw.RoundedBox(S(8), 0, 0, w, h, UI.LerpColor(self.focus, Color(255, 255, 255, 25), acc))
    draw.RoundedBox(S(7), 1, 1, w - 2, h - 2, UI.Col("PanelLight"))
    if self:GetText() == "" and self.Placeholder ~= "" then
        draw.SimpleText(self.Placeholder, self:GetFont(), S(8), self:IsMultiline() and S(8) or h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, self:IsMultiline() and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
    end
    self:DrawTextEntryText(UI.Col("Text"), UI.Alpha(acc, 120), UI.Col("Text"))
end

vgui.Register("PulseDL.TextEntry", TE, "DTextEntry")

function PulseDL.TextEntry(parent, placeholder, value, numeric)
    local t = vgui.Create("PulseDL.TextEntry", parent)
    t:SetPlaceholder(placeholder)
    if numeric then t:SetNumeric(true) end
    if value ~= nil then t:SetValue(tostring(value)) end
    return t
end

-- ===========================================================================
--  LISTE DÉROULANTE
-- ===========================================================================
local CB = {}

function CB:Init()
    self:SetText("")
    self.Choices, self.Value, self.Selected = {}, nil, nil
    self.PlaceholderText = "Choisir..."
    self.hover = 0
    self:SetTall(S(38))
end

function CB:AddChoice(label, value, select)
    self.Choices[#self.Choices + 1] = { label = label, value = value == nil and label or value }
    if select then self:SetValue(value == nil and label or value) end
end

function CB:Clear()
    self.Choices, self.Value, self.Selected = {}, nil, nil
end

function CB:SetValue(v)
    for _, c in ipairs(self.Choices) do
        if c.value == v then
            self.Value, self.Selected = c.value, c.label
            return
        end
    end
    self.Value, self.Selected = v, v ~= nil and tostring(v) or nil
end

function CB:GetValue() return self.Value end

function CB:Paint(w, h)
    self.hover = Lerp(FrameTime() * 12, self.hover, (self:IsHovered() or IsValid(self.Popup)) and 1 or 0)
    draw.RoundedBox(S(8), 0, 0, w, h, UI.LerpColor(self.hover, Color(255, 255, 255, 25), UI.Col("Accent")))
    draw.RoundedBox(S(7), 1, 1, w - 2, h - 2, UI.Col("PanelLight"))
    local txt = self.Selected or self.PlaceholderText
    draw.SimpleText(UI.Ellipsis(txt, "PulseDL.16", w - S(36)), "PulseDL.16", S(10), h / 2, self.Selected and UI.Col("Text") or UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local ax, ay, s = w - S(18), h / 2, S(4)
    draw.NoTexture()
    surface.SetDrawColor(UI.Col("TextDim"))
    surface.DrawPoly({ { x = ax - s, y = ay - s / 2 }, { x = ax + s, y = ay - s / 2 }, { x = ax, y = ay + s } })
end

function CB:DoClick()
    UI.Sound("click")
    if IsValid(self.Popup) then self.Popup:Remove() return end
    local x, y = self:LocalToScreen(0, self:GetTall() + S(4))
    local rowH = S(32)
    local h = math.min(#self.Choices * rowH + S(8), S(280))
    if y + h > ScrH() then y = y - h - self:GetTall() - S(8) end

    local pop = vgui.Create("DPanel")
    pop:SetPos(x, y)
    pop:SetSize(math.max(self:GetWide(), S(160)), h)
    pop:SetDrawOnTop(true)
    pop:MakePopup()
    pop:SetKeyboardInputEnabled(false)
    pop.opened = SysTime()
    pop.Paint = function(_, w2, h2)
        UI.Shadow(S(8), 0, 0, w2, h2, 4)
        draw.RoundedBox(S(8), 0, 0, w2, h2, UI.Col("PanelLight"))
    end
    self.Popup = pop

    local scroll = PulseDL.Scroll(pop)
    scroll:Dock(FILL)
    scroll:DockMargin(S(4), S(4), S(4), S(4))
    for _, c in ipairs(self.Choices) do
        local row = vgui.Create("DButton", scroll)
        row:Dock(TOP)
        row:SetTall(rowH)
        row:SetText("")
        row.Paint = function(r, w2, h2)
            local sel = c.value == self.Value
            if r:IsHovered() then draw.RoundedBox(S(6), 0, 0, w2, h2, UI.Alpha(UI.Col("Accent"), 80))
            elseif sel then draw.RoundedBox(S(6), 0, 0, w2, h2, Color(255, 255, 255, 10)) end
            draw.SimpleText(UI.Ellipsis(c.label, "PulseDL.16", w2 - S(16)), "PulseDL.16", S(8), h2 / 2, sel and UI.Col("Accent") or UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            self.Value, self.Selected = c.value, c.label
            pop:Remove()
            if self.OnSelect then self:OnSelect(c.value, c.label) end
        end
    end

    local owner = self
    pop.Think = function(p)
        if not IsValid(owner) then p:Remove() return end
        if SysTime() - p.opened > 0.15 and (input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT)) then
            if not (p:IsHovered() or p:IsChildHovered() or owner:IsHovered()) then p:Remove() end
        end
    end
end

function CB:OnRemove()
    if IsValid(self.Popup) then self.Popup:Remove() end
end

vgui.Register("PulseDL.Combo", CB, "DButton")

function PulseDL.Combo(parent, placeholder)
    local c = vgui.Create("PulseDL.Combo", parent)
    c.PlaceholderText = placeholder or "Choisir..."
    return c
end

-- ===========================================================================
--  INTERRUPTEUR
-- ===========================================================================
local TG = {}

function TG:Init()
    self:SetText("")
    self.Value, self.anim = false, 0
    self:SetSize(S(46), S(24))
end

function TG:SetValue(v) self.Value = v == true end
function TG:GetValue() return self.Value end

function TG:DoClick()
    UI.Sound("click")
    self.Value = not self.Value
    if self.OnChange then self:OnChange(self.Value) end
end

function TG:Paint(w, h)
    self.anim = Lerp(FrameTime() * 14, self.anim, self.Value and 1 or 0)
    draw.RoundedBox(h / 2, 0, 0, w, h, UI.LerpColor(self.anim, Color(255, 255, 255, 30), UI.Col("Accent")))
    local r = h / 2 - S(3)
    UI.Circle(h / 2 + (w - h) * self.anim, h / 2, r, color_white)
end

vgui.Register("PulseDL.Toggle", TG, "DButton")

function PulseDL.Toggle(parent, value, onChange)
    local t = vgui.Create("PulseDL.Toggle", parent)
    t:SetValue(value)
    t.OnChange = onChange
    t.FixedWidth = S(46)
    return t
end

-- ===========================================================================
--  DÉFILEMENT
-- ===========================================================================
function PulseDL.Scroll(parent)
    local sp = vgui.Create("DScrollPanel", parent)
    local bar = sp:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) draw.RoundedBox(w / 2, 0, 0, w, h, Color(255, 255, 255, 8)) end
    bar.btnGrip.Paint = function(g, w, h)
        draw.RoundedBox(w / 2, 0, 0, w, h, g:IsHovered() and UI.Col("Accent") or Color(255, 255, 255, 40))
    end
    return sp
end

-- ===========================================================================
--  PANNEAUX ET TEXTES
-- ===========================================================================
function PulseDL.Panel(parent, col, radius)
    local p = vgui.Create("DPanel", parent)
    p.Paint = function(_, w, h) draw.RoundedBox(radius or S(10), 0, 0, w, h, col or UI.Col("Panel")) end
    return p
end

function PulseDL.Label(parent, text, font, col, wrap)
    local l = vgui.Create("DLabel", parent)
    l:SetFont(font or "PulseDL.16")
    l:SetTextColor(col or UI.Col("Text"))
    l:SetText(text or "")
    if wrap then
        l:SetWrap(true)
        l:SetAutoStretchVertical(true)
    else
        l:SizeToContents()
    end
    return l
end

-- Titre de section
function PulseDL.SectionTitle(parent, text, sub)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:SetTall(sub and S(48) or S(32))
    p:DockMargin(0, 0, 0, S(10))
    p.Paint = function(_, w, h)
        draw.SimpleText(text, "PulseDL.24b", 0, 0, UI.Col("Text"))
        if sub then draw.SimpleText(sub, "PulseDL.14", 0, S(28), UI.Col("TextDim")) end
    end
    return p
end

-- Ligne de formulaire : libellé à gauche, contrôle à droite
function PulseDL.FormRow(parent, label, control, help, height)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, S(8))
    row:SetTall(height or S(40))
    row.Paint = function(_, w, h)
        draw.SimpleText(label, "PulseDL.16b", 0, help and h / 2 - S(1) or h / 2, UI.Col("Text"), TEXT_ALIGN_LEFT, help and TEXT_ALIGN_BOTTOM or TEXT_ALIGN_CENTER)
        if help then draw.SimpleText(help, "PulseDL.13", 0, h / 2 + S(1), UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
    end
    if IsValid(control) then
        control:SetParent(row)
        row.PerformLayout = function(_, w, h)
            local cw = control.FixedWidth or math.floor(w * 0.55)
            local ch = math.min(control:GetTall(), h)
            control:SetPos(w - cw, (h - ch) / 2)
            control:SetWide(cw)
        end
    end
    return row
end

-- Ligne vide (liste) avec message
function PulseDL.EmptyState(parent, text, icon)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:SetTall(S(140))
    p.Paint = function(_, w, h)
        UI.DrawIcon(icon or "card", w / 2 - S(24), S(20), S(48), UI.Alpha(UI.Col("TextDim"), 120))
        draw.SimpleText(text, "PulseDL.16", w / 2, S(86), UI.Col("TextDim"), TEXT_ALIGN_CENTER)
    end
    return p
end

-- ===========================================================================
--  BOÎTES DE DIALOGUE
-- ===========================================================================
function PulseDL.Confirm(title, text, yesLabel, onYes, style)
    -- hauteur adaptée à la longueur du texte (évite que le texte passe sous les boutons)
    local k = math.max(0.01, S(100) / 100)
    local lines = UI.Wrap(text, "PulseDL.16", S(480 - 40))
    local textH = #lines * UI.TextHeight("PulseDL.16") / k
    local f = PulseDL.CreateFrame(480, math.max(240, math.ceil(textH + 190)), title, nil, "shield")
    local lbl = PulseDL.Label(f, text, "PulseDL.16", UI.Col("Text"), true)
    lbl:Dock(TOP)
    lbl:DockMargin(S(20), S(18), S(20), 0)
    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(40))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local yes = PulseDL.Button(bar, yesLabel or "Confirmer", style or "accent", nil, function()
        f:Close()
        if onYes then onYes() end
    end)
    yes:Dock(RIGHT)
    yes:SetWide(S(150))
    local no = PulseDL.Button(bar, "Annuler", "ghost", nil, function() f:Close() end)
    no:Dock(RIGHT)
    no:DockMargin(0, 0, S(10), 0)
    no:SetWide(S(120))
    return f
end

-- opts : title, text, placeholder, default, numeric, presets (liste), confirm, style, onSubmit(value)
function PulseDL.Prompt(opts)
    local f = PulseDL.CreateFrame(500, opts.presets and 320 or 270, opts.title or "Saisie", nil, opts.icon or "card")
    local lbl = PulseDL.Label(f, opts.text or "", "PulseDL.16", UI.Col("Text"), true)
    lbl:Dock(TOP)
    lbl:DockMargin(S(20), S(16), S(20), S(10))

    local entry = PulseDL.TextEntry(f, opts.placeholder or "", opts.default, opts.numeric)
    if opts.presets then
        local combo = PulseDL.Combo(f, "Motifs prédéfinis...")
        combo:Dock(TOP)
        combo:DockMargin(S(20), 0, S(20), S(8))
        for _, p in ipairs(opts.presets) do combo:AddChoice(p) end
        combo.OnSelect = function(_, v) entry:SetValue(v) end
    end
    entry:Dock(TOP)
    entry:DockMargin(S(20), 0, S(20), 0)
    entry:RequestFocus()

    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(40))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local function Submit()
        local v = string.Trim(entry:GetValue() or "")
        if opts.required and v == "" then
            PulseDL.Notify("Ce champ est obligatoire.", "error")
            return
        end
        f:Close()
        if opts.onSubmit then opts.onSubmit(v) end
    end
    entry.OnEnter = Submit
    local yes = PulseDL.Button(bar, opts.confirm or "Valider", opts.style or "accent", nil, Submit)
    yes:Dock(RIGHT)
    yes:SetWide(S(150))
    local no = PulseDL.Button(bar, "Annuler", "ghost", nil, function() f:Close() end)
    no:Dock(RIGHT)
    no:DockMargin(0, 0, S(10), 0)
    no:SetWide(S(120))
    return f
end

-- Petite tuile statistique
function PulseDL.StatTile(parent, label, value, icon, col)
    local p = vgui.Create("DPanel", parent)
    p.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
        local c = col or UI.Col("Accent")
        local is = S(40)
        draw.RoundedBox(S(10), S(14), (h - is) / 2, is, is, UI.Alpha(c, 40))
        UI.DrawIcon(icon, S(14) + S(9), (h - is) / 2 + S(9), is - S(18), c)
        draw.SimpleText(isfunction(value) and value() or tostring(value), "PulseDL.24b", S(68), h / 2 + S(2), UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(label, "PulseDL.14", S(68), h / 2 + S(2), UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return p
end

