-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_police.lua
--[[-------------------------------------------------------------------------
    Menu police (/policepermis, /verifierpermis)
    Les permissions affichées ne sont qu'indicatives : le serveur les
    revérifie à chaque action.
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

PulseDL.PoliceState = PulseDL.PoliceState or { players = {}, data = nil, perms = {}, reasons = {} }
local PS = PulseDL.PoliceState

-- ===========================================================================
--  Dialogues de sanction
-- ===========================================================================
local function RemovePointsDialog(data, lic)
    local perms = PS.perms or {}
    local maxP = math.max(1, perms.maxPoints or 1)
    local f = PulseDL.CreateFrame(540, 420, "Retrait de points", PulseDL.CategoryName(lic.category) .. " — " .. (data.name or ""), "shield")
    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(20), S(16), S(20), 0)
    body.Paint = nil

    local reasonCombo = PulseDL.Combo(nil, "Choisir un motif prédéfini...")
    for _, r in ipairs(PS.reasons or {}) do reasonCombo:AddChoice(r[1] .. " (" .. r[2] .. " pt)", r[1]) end
    PulseDL.FormRow(body, "Motif prédéfini", reasonCombo)

    local reasonEntry = PulseDL.TextEntry(nil, "Motif obligatoire (ex. excès de vitesse)")
    PulseDL.FormRow(body, "Motif", reasonEntry)

    local amount = PulseDL.Combo(nil, "Points")
    for i = 1, maxP do amount:AddChoice(i .. " point(s)", i, i == 1) end
    PulseDL.FormRow(body, "Points à retirer", amount, "Maximum autorisé : " .. maxP)

    reasonCombo.OnSelect = function(_, v)
        reasonEntry:SetValue(v)
        for _, r in ipairs(PS.reasons or {}) do
            if r[1] == v then amount:SetValue(math.min(maxP, r[2])) end
        end
    end

    local info = vgui.Create("DPanel", body)
    info:Dock(TOP)
    info:SetTall(S(40))
    info.Paint = function(_, w, h)
        draw.SimpleText("Solde actuel : " .. lic.points .. " / " .. lic.max_points .. " points", "PulseDL.14", 0, h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local ok = PulseDL.Button(bar, "Retirer les points", "danger", nil, function()
        local reason = string.Trim(reasonEntry:GetValue() or "")
        if #reason < 3 then return PulseDL.Notify("Le motif est obligatoire.", "error") end
        PulseDL.Request("police_remove_points", { sid = data.sid, cat = lic.category, amount = amount:GetValue() or 1, reason = reason })
        f:Close()
    end)
    ok:Dock(RIGHT)
    ok:SetWide(S(200))
    local cancel = PulseDL.Button(bar, "Annuler", "ghost", nil, function() f:Close() end)
    cancel:Dock(RIGHT)
    cancel:DockMargin(0, 0, S(10), 0)
    cancel:SetWide(S(120))
end

local function SuspendDialog(data, lic)
    local perms = PS.perms or {}
    local maxH = math.max(1, perms.maxSuspendH or 1)
    local f = PulseDL.CreateFrame(540, 360, "Suspension de permis", PulseDL.CategoryName(lic.category) .. " — " .. (data.name or ""), "warning")
    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(20), S(16), S(20), 0)
    body.Paint = nil

    local dur = PulseDL.Combo(nil, "Durée")
    local first = true
    for _, h in ipairs(PulseDL.Config.SuspendDurations) do
        if h <= maxH then
            dur:AddChoice(h .. " heure(s)", h, first)
            first = false
        end
    end
    if first then dur:AddChoice(maxH .. " heure(s)", maxH, true) end
    PulseDL.FormRow(body, "Durée", dur, "Maximum autorisé : " .. maxH .. " h")
    local reasonEntry = PulseDL.TextEntry(nil, "Motif obligatoire")
    PulseDL.FormRow(body, "Motif", reasonEntry)

    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local ok = PulseDL.Button(bar, "Suspendre le permis", "danger", nil, function()
        local reason = string.Trim(reasonEntry:GetValue() or "")
        if #reason < 3 then return PulseDL.Notify("Le motif est obligatoire.", "error") end
        PulseDL.Request("police_suspend", { sid = data.sid, cat = lic.category, hours = dur:GetValue() or 1, reason = reason })
        f:Close()
    end)
    ok:Dock(RIGHT)
    ok:SetWide(S(220))
    local cancel = PulseDL.Button(bar, "Annuler", "ghost", nil, function() f:Close() end)
    cancel:Dock(RIGHT)
    cancel:DockMargin(0, 0, S(10), 0)
    cancel:SetWide(S(120))
end

-- ===========================================================================
--  Fiche conducteur
-- ===========================================================================
local function BuildDetail(parent)
    parent:Clear()
    local data = PS.data
    if not data then
        PulseDL.EmptyState(parent, "Sélectionnez un conducteur dans la liste.", "user")
        return
    end
    local perms = PS.perms or {}

    local head = vgui.Create("DPanel", parent)
    head:Dock(TOP)
    head:SetTall(S(96))
    head.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
        draw.SimpleText(data.name or "", "PulseDL.24b", S(100), S(16), UI.Col("Text"))
        draw.SimpleText((data.job or "") .. "   •   " .. (data.nick or ""), "PulseDL.14", S(100), S(48), UI.Col("TextDim"))
        draw.SimpleText("SteamID64 : " .. (data.sid or ""), "PulseDL.13", S(100), S(68), UI.Col("TextDim"))
        if data.near then
            UI.Badge("À proximité", w - S(16), S(16), UI.Col("Success"), "PulseDL.13b", TEXT_ALIGN_RIGHT)
        else
            UI.Badge("Hors de portée", w - S(16), S(16), UI.Col("Warning"), "PulseDL.13b", TEXT_ALIGN_RIGHT)
        end
    end
    local av = vgui.Create("AvatarImage", head)
    av:SetPos(S(16), S(16))
    av:SetSize(S(64), S(64))
    av:SetSteamID(data.sid or "0", 64)

    local scroll = PulseDL.Scroll(parent)
    scroll:Dock(FILL)
    scroll:DockMargin(0, S(12), 0, 0)

    local t1 = PulseDL.SectionTitle(scroll, "Permis de conduire")
    t1:DockMargin(0, 0, 0, S(8))
    if #(data.licenses or {}) == 0 then
        local none = vgui.Create("DPanel", scroll)
        none:Dock(TOP)
        none:SetTall(S(56))
        none.Paint = function(_, w, h)
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Alpha(UI.Col("Danger"), 30))
            draw.SimpleText("Ce conducteur ne possède AUCUN permis.", "PulseDL.18b", S(16), h / 2, UI.Col("Danger"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    for _, lic in ipairs(data.licenses or {}) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(112))
        row:DockMargin(0, 0, S(8), S(8))
        row.Paint = function(_, w, h)
            local col = PulseDL.CategoryColor(lic.category)
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(10), 0, 0, S(5), h, col, true, false, true, false)
            draw.SimpleText(PulseDL.CategoryName(lic.category), "PulseDL.18b", S(20), S(14), UI.Col("Text"))
            UI.Badge(PulseDL.StatusLabel(lic.status), w - S(16), S(14), PulseDL.StatusColor(lic.status), "PulseDL.13b", TEXT_ALIGN_RIGHT)
            draw.SimpleText("N° " .. lic.number .. "   •   Code " .. (lic.code or "—"), "PulseDL.13", S(20), S(40), UI.Col("TextDim"))
            local valid = lic.status == "valid"
            local exp = lic.expires > 0 and ("Expire le " .. PulseDL.FormatDate(lic.expires)) or "Permanent"
            if lic.status == "suspended" then
                exp = "Suspendu " .. (lic.suspended_until > 0 and ("jusqu'au " .. PulseDL.FormatDateTime(lic.suspended_until)) or "sans limite") .. (lic.suspend_reason ~= "" and (" — " .. lic.suspend_reason) or "")
            end
            draw.SimpleText(exp, "PulseDL.13", S(20), S(58), valid and UI.Col("TextDim") or UI.Col("Danger"))
            local frac = lic.max_points > 0 and lic.points / lic.max_points or 0
            draw.SimpleText(lic.points .. " / " .. lic.max_points .. " pts", "PulseDL.14b", S(20), S(80), UI.Col("Text"))
            UI.Bar(S(110), S(86), w * 0.3, S(7), frac, frac <= 0.25 and UI.Col("Danger") or UI.Col("Success"))
        end
        local bar = vgui.Create("DPanel", row)
        bar.Paint = nil
        row.PerformLayout = function(_, w, h)
            bar:SetSize(S(380), S(34))
            bar:SetPos(w - S(380) - S(16), h - S(34) - S(14))
        end
        if perms.suspend and lic.status ~= "suspended" then
            local sb = PulseDL.Button(bar, "Suspendre", "warning", nil, function() SuspendDialog(data, lic) end)
            sb:Dock(RIGHT)
            sb:SetWide(S(150))
        end
        if perms.removePoints then
            local pb = PulseDL.Button(bar, "Retirer des points", "danger", nil, function() RemovePointsDialog(data, lic) end)
            pb:Dock(RIGHT)
            pb:DockMargin(0, 0, S(8), 0)
            pb:SetWide(S(190))
        end
    end

    if perms.history then
        local t2 = PulseDL.SectionTitle(scroll, "Infractions et sanctions précédentes")
        t2:DockMargin(0, S(14), 0, S(8))
        local holder = vgui.Create("DPanel", scroll)
        holder:Dock(TOP)
        holder:SetTall(math.max(S(140), math.min(#(data.history or {}), 8) * S(60) + S(10)))
        holder.Paint = nil
        PulseDL.HistoryList(holder, data.history, false)
    end
end

-- ===========================================================================
--  Onglets
-- ===========================================================================
local function ControlTab(p)
    local left = PulseDL.Panel(p, UI.Col("Panel"))
    left:Dock(LEFT)
    left:SetWide(S(320))
    left:DockPadding(S(10), S(10), S(10), S(10))

    local search = PulseDL.TextEntry(left, "Rechercher un joueur...")
    search:Dock(TOP)

    local refresh = PulseDL.Button(left, "Actualiser", "ghost", nil, function() PulseDL.Request("police_list", {}) end)
    refresh:Dock(BOTTOM)
    refresh:DockMargin(0, S(8), 0, 0)

    local list = PulseDL.Scroll(left)
    list:Dock(FILL)
    list:DockMargin(0, S(8), 0, 0)

    local right = vgui.Create("DPanel", p)
    right:Dock(FILL)
    right:DockMargin(S(14), 0, 0, 0)
    right.Paint = nil
    PS.detailPanel = right

    local function Fill()
        list:Clear()
        local q = string.lower(search:GetValue() or "")
        for _, pl in ipairs(PS.players or {}) do
            if q == "" or string.find(string.lower(pl.name .. " " .. pl.nick .. " " .. pl.sid), q, 1, true) then
                local b = vgui.Create("DButton", list)
                b:Dock(TOP)
                b:SetTall(S(58))
                b:DockMargin(0, 0, S(6), S(6))
                b:SetText("")
                b.Paint = function(btn, w, h)
                    local sel = PS.data and PS.data.sid == pl.sid
                    draw.RoundedBox(S(8), 0, 0, w, h, sel and UI.Alpha(UI.Col("Accent"), 70) or (btn:IsHovered() and Color(255, 255, 255, 14) or Color(255, 255, 255, 6)))
                    draw.SimpleText(UI.Ellipsis(pl.name, "PulseDL.16b", w - S(90)), "PulseDL.16b", S(12), S(10), UI.Col("Text"))
                    draw.SimpleText(UI.Ellipsis(pl.job, "PulseDL.13", w - S(90)), "PulseDL.13", S(12), S(32), UI.Col("TextDim"))
                    draw.SimpleText(math.floor(pl.dist * 0.01905) .. " m", "PulseDL.13b", w - S(10), S(10), pl.near and UI.Col("Success") or UI.Col("TextDim"), TEXT_ALIGN_RIGHT)
                    local letters = {}
                    for _, l in ipairs(pl.licenses or {}) do
                        local c = PulseDL.GetCategory(l.cat)
                        letters[#letters + 1] = (c and c.short or l.cat) .. (l.status ~= "valid" and "!" or "")
                    end
                    draw.SimpleText(#letters > 0 and table.concat(letters, " ") or "Aucun", "PulseDL.13b", w - S(10), S(32), #letters > 0 and UI.Col("Accent") or UI.Col("Danger"), TEXT_ALIGN_RIGHT)
                end
                b.DoClick = function()
                    UI.Sound("click")
                    PulseDL.Request("police_lookup", { sid = pl.sid })
                end
            end
        end
    end
    search.OnChange = Fill
    PS.fillList = Fill
    Fill()
    BuildDetail(right)
end

local function VerifyTab(p)
    PulseDL.SectionTitle(p, "Vérifier l'authenticité d'un permis", "Saisissez le numéro et le code de sécurité inscrits sur la carte.")
    local form = PulseDL.Panel(p, UI.Col("Panel"))
    form:Dock(TOP)
    form:SetTall(S(170))
    form:DockPadding(S(18), S(18), S(18), S(18))
    local num = PulseDL.TextEntry(nil, "Ex. PRP-B-AB12CD34")
    PulseDL.FormRow(form, "Numéro de permis", num)
    local code = PulseDL.TextEntry(nil, "Code de sécurité (10 caractères)")
    PulseDL.FormRow(form, "Code de sécurité", code)
    local btn = PulseDL.Button(form, "Vérifier dans le registre", "success", "shield", function()
        PulseDL.Request("police_verify", { number = num:GetValue(), code = code:GetValue() })
    end)
    btn:Dock(TOP)
end

-- ===========================================================================
--  Ouverture / réception
-- ===========================================================================
function PulseDL.OpenPolice()
    if IsValid(PulseDL.PoliceFrame) then PulseDL.PoliceFrame:Remove() end
    local f = PulseDL.CreateTabbedFrame(1220, 780, "Contrôle des permis", "Forces de l'ordre — " .. PulseDL.Config.ServerName, "shield")
    PulseDL.PoliceFrame = f
    f:AddTab("control", "Contrôle", "user", ControlTab)
    if PS.perms and PS.perms.verify then f:AddTab("verify", "Vérification", "shield", VerifyTab) end
    f:SelectTab("control")
end

PulseDL.NetReceive("police_open", function(d)
    PS.perms = d.perms or {}
    PS.reasons = d.reasons or {}
    PS.data = nil
    PulseDL.OpenPolice()
end)

PulseDL.NetReceive("police_list", function(d)
    PS.players = d.players or {}
    if PS.fillList and IsValid(PulseDL.PoliceFrame) then PS.fillList() end
end)

PulseDL.NetReceive("police_data", function(d)
    PS.data = d
    PS.perms = d.perms or PS.perms
    if IsValid(PS.detailPanel) then BuildDetail(PS.detailPanel) end
    if PS.fillList and IsValid(PulseDL.PoliceFrame) then PS.fillList() end
end)

