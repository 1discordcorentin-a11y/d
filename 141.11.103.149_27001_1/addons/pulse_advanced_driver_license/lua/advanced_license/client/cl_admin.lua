-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_admin.lua
--[[-------------------------------------------------------------------------
    Panel d'administration (/adminpermis)
    Fenêtre, tableau de bord, joueurs, paramètres, parcours, journal.
    (Catégories et questions : cl_admin_tabs.lua)
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

PulseDL.AdminState = PulseDL.AdminState or {}
local AS = PulseDL.AdminState

-- ===========================================================================
--  Contrôles réutilisables pour les formulaires
-- ===========================================================================

-- Champ texte + liste de suggestions (remplace ou ajoute à une liste "a, b, c")
function PulseDL.TextWithPicker(value, choices, append, placeholder)
    local p = vgui.Create("DPanel")
    p:SetTall(S(38))
    p.Paint = nil
    local entry = PulseDL.TextEntry(p, placeholder or "", value)
    entry:Dock(FILL)
    local combo = PulseDL.Combo(p, "Ajouter...")
    combo:Dock(RIGHT)
    combo:DockMargin(S(6), 0, 0, 0)
    combo:SetWide(S(150))
    for _, c in ipairs(choices or {}) do combo:AddChoice(c.label, c.id) end
    combo.OnSelect = function(_, v)
        if append then
            local cur = string.Trim(entry:GetValue() or "")
            entry:SetValue(cur == "" and v or (cur .. ", " .. v))
        else
            entry:SetValue(v)
        end
        combo.Value, combo.Selected = nil, nil
    end
    p.GetValue = function() return entry:GetValue() end
    p.Entry = entry
    return p
end

function PulseDL.SplitList(s)
    local out = {}
    for part in string.gmatch(tostring(s or ""), "[^,;]+") do
        local v = string.Trim(part)
        if v ~= "" then out[#out + 1] = v end
    end
    return out
end

local SWATCHES = {
    Color(56, 132, 255), Color(235, 77, 75), Color(46, 204, 113), Color(245, 166, 35),
    Color(155, 89, 182), Color(26, 188, 156), Color(241, 196, 15), Color(230, 126, 34), Color(149, 165, 166),
}

function PulseDL.ColorPicker(value)
    local p = vgui.Create("DPanel")
    p:SetTall(S(38))
    p.Paint = nil
    local entry = PulseDL.TextEntry(p, "#RRGGBB", PulseDL.ColorToHex(PulseDL.ToColor(value)))
    entry:Dock(LEFT)
    entry:SetWide(S(110))
    local preview = vgui.Create("DPanel", p)
    preview:Dock(LEFT)
    preview:DockMargin(S(6), 0, S(6), 0)
    preview:SetWide(S(38))
    preview.Paint = function(_, w, h)
        local c = PulseDL.HexToColor(entry:GetValue()) or Color(80, 80, 80)
        draw.RoundedBox(S(8), 0, 0, w, h, c)
    end
    for _, c in ipairs(SWATCHES) do
        local b = vgui.Create("DButton", p)
        b:Dock(LEFT)
        b:DockMargin(0, S(7), S(4), S(7))
        b:SetWide(S(24))
        b:SetText("")
        b.Paint = function(btn, w, h)
            draw.RoundedBox(S(6), 0, 0, w, h, btn:IsHovered() and UI.Lighten(c, 30) or c)
        end
        b.DoClick = function() entry:SetValue(PulseDL.ColorToHex(c)) end
    end
    p.GetValue = function()
        local c = PulseDL.HexToColor(entry:GetValue())
        if not c then return nil end
        return { c.r, c.g, c.b }
    end
    return p
end

-- ===========================================================================
--  Tableau de bord
-- ===========================================================================
local function DashboardTab(p)
    local st = AS.stats or {}
    PulseDL.SectionTitle(p, "Tableau de bord", "Carte : " .. (AS.map or game.GetMap()))
    local tiles = vgui.Create("DPanel", p)
    tiles:Dock(TOP)
    tiles:SetTall(S(84))
    tiles.Paint = nil
    local defs = {
        { "Joueurs enregistrés", st.players or 0, "user", UI.Col("Accent") },
        { "Permis délivrés", st.licenses or 0, "card", UI.Col("Success") },
        { "Permis suspendus", st.suspended or 0, "warning", UI.Col("Danger") },
        { "Questions", st.questions or 0, "book", UI.Col("Info") },
        { "Joueurs en ligne", st.online or 0, "flag", UI.Col("Warning") },
    }
    local list = {}
    for _, d in ipairs(defs) do list[#list + 1] = PulseDL.StatTile(tiles, d[1], d[2], d[3], d[4]) end
    tiles.PerformLayout = function(_, w, h)
        local gap = S(10)
        local tw = (w - gap * (#list - 1)) / #list
        for i, t in ipairs(list) do t:SetPos((i - 1) * (tw + gap), 0) t:SetSize(tw, h) end
    end

    local t = PulseDL.SectionTitle(p, "État des catégories")
    t:DockMargin(0, S(20), 0, S(8))
    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    for _, c in ipairs(PulseDL.Categories) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(52))
        row:DockMargin(0, 0, S(8), S(6))
        row.Paint = function(_, w, h)
            local col = PulseDL.ToColor(c.color)
            draw.RoundedBox(S(8), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(8), 0, 0, S(4), h, col, true, false, true, false)
            UI.DrawIcon(c.icon, S(16), h / 2 - S(12), S(24), col)
            draw.SimpleText(c.name .. "  (" .. c.id .. ")", "PulseDL.16b", S(52), h / 2, UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(PulseDL.FormatMoney(c.price) .. "  •  " .. c.vehicle, "PulseDL.14", w * 0.4, h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local src = AS.routes and AS.routes[c.id]
            local x = w - S(14)
            local bw = UI.Badge(c.enabled and "Activé" or "Désactivé", x, h / 2 - S(10), c.enabled and UI.Col("Success") or UI.Col("TextDim"), "PulseDL.12b", TEXT_ALIGN_RIGHT)
            if c.practical.enabled then
                local label, col
                if src == true or src == c.id then label, col = "Parcours OK", UI.Col("Success")
                elseif isstring(src) then label, col = "Parcours de " .. PulseDL.CategoryName(src), UI.Col("Info")
                else label, col = "Parcours à placer", UI.Col("Warning") end
                UI.Badge(label, x - bw - S(8), h / 2 - S(10), col, "PulseDL.12b", TEXT_ALIGN_RIGHT)
            end
        end
    end
end

-- ===========================================================================
--  Joueurs
-- ===========================================================================
local function PointsDialog(sid, lic)
    local f = PulseDL.CreateFrame(540, 400, "Modifier les points", PulseDL.CategoryName(lic.category), "star")
    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(20), S(16), S(20), 0)
    body.Paint = nil
    local mode = PulseDL.Combo(nil)
    mode:AddChoice("Retirer des points", "remove", true)
    mode:AddChoice("Ajouter / réattribuer des points", "add")
    mode:AddChoice("Définir le solde exact", "set")
    PulseDL.FormRow(body, "Opération", mode)
    local amount = PulseDL.TextEntry(nil, "Nombre de points", 1, true)
    PulseDL.FormRow(body, "Points", amount, "Solde actuel : " .. lic.points .. " / " .. lic.max_points)
    local reason = PulseDL.TextEntry(nil, "Motif obligatoire")
    PulseDL.FormRow(body, "Motif", reason)
    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local ok = PulseDL.Button(bar, "Appliquer", "accent", nil, function()
        if string.Trim(reason:GetValue()) == "" then return PulseDL.Notify("Le motif est obligatoire.", "error") end
        PulseDL.Request("admin_points", { sid = sid, cat = lic.category, mode = mode:GetValue(), amount = tonumber(amount:GetValue()) or 0, reason = reason:GetValue() })
        f:Close()
    end)
    ok:Dock(RIGHT) ok:SetWide(S(160))
end

local function SuspendDialog(sid, lic)
    local f = PulseDL.CreateFrame(540, 340, "Suspendre le permis", PulseDL.CategoryName(lic.category), "warning")
    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(20), S(16), S(20), 0)
    body.Paint = nil
    local hours = PulseDL.Combo(nil)
    hours:AddChoice("Durée indéterminée", 0, true)
    for _, h in ipairs(PulseDL.Config.SuspendDurations) do hours:AddChoice(h .. " heure(s)", h) end
    hours:AddChoice("30 jours", 720)
    PulseDL.FormRow(body, "Durée", hours)
    local reason = PulseDL.TextEntry(nil, "Motif obligatoire")
    PulseDL.FormRow(body, "Motif", reason)
    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local ok = PulseDL.Button(bar, "Suspendre", "danger", nil, function()
        if string.Trim(reason:GetValue()) == "" then return PulseDL.Notify("Le motif est obligatoire.", "error") end
        PulseDL.Request("admin_suspend", { sid = sid, cat = lic.category, hours = hours:GetValue() or 0, reason = reason:GetValue() })
        f:Close()
    end)
    ok:Dock(RIGHT) ok:SetWide(S(160))
end

local function EditLicenseDialog(sid, lic)
    local f = PulseDL.CreateFrame(560, 420, "Modifier le permis", lic.number, "card")
    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(20), S(16), S(20), 0)
    body.Paint = nil
    local holder = PulseDL.TextEntry(nil, "Nom du titulaire", lic.holder)
    PulseDL.FormRow(body, "Titulaire (carte)", holder)
    local days = PulseDL.TextEntry(nil, "Vide = inchangé, 0 = permanent", nil, true)
    PulseDL.FormRow(body, "Validité (jours)", days, "Actuel : " .. (lic.expires > 0 and PulseDL.FormatDate(lic.expires) or "permanent"))
    local maxp = PulseDL.TextEntry(nil, "Points maximum", lic.max_points, true)
    PulseDL.FormRow(body, "Points maximum", maxp)
    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(S(20), 0, S(20), S(18))
    bar.Paint = nil
    local ok = PulseDL.Button(bar, "Enregistrer", "accent", nil, function()
        PulseDL.Request("admin_edit_license", {
            sid = sid, cat = lic.category, holder = holder:GetValue(),
            expiresDays = days:GetValue() ~= "" and tonumber(days:GetValue()) or nil,
            max_points = tonumber(maxp:GetValue()),
        })
        f:Close()
    end)
    ok:Dock(RIGHT) ok:SetWide(S(160))
end

local function BuildPlayerDetail(parent)
    parent:Clear()
    local d = AS.player
    if not d then
        PulseDL.EmptyState(parent, "Recherchez puis sélectionnez un joueur.", "search")
        return
    end
    local perms = AS.perms or {}

    local head = vgui.Create("DPanel", parent)
    head:Dock(TOP)
    head:SetTall(S(104))
    head.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
        draw.SimpleText(d.rpname ~= "" and d.rpname or d.name, "PulseDL.24b", S(104), S(14), UI.Col("Text"))
        draw.SimpleText("Steam : " .. (d.name or "") .. "   •   " .. d.sid, "PulseDL.14", S(104), S(46), UI.Col("TextDim"))
        draw.SimpleText("Première connexion : " .. PulseDL.FormatDate(d.first_seen) .. "   •   Dernière : " .. PulseDL.FormatDateTime(d.last_seen), "PulseDL.13", S(104), S(70), UI.Col("TextDim"))
        UI.Badge(d.online and ("En ligne" .. (d.job ~= "" and (" — " .. d.job) or "")) or "Hors ligne", w - S(16), S(14), d.online and UI.Col("Success") or UI.Col("TextDim"), "PulseDL.13b", TEXT_ALIGN_RIGHT)
    end
    local av = vgui.Create("AvatarImage", head)
    av:SetPos(S(18), S(18))
    av:SetSize(S(68), S(68))
    av:SetSteamID(d.sid, 184)
    if perms.edit then
        local edit = PulseDL.Button(head, "Modifier le nom RP", "ghost", nil, function()
            PulseDL.Prompt({ title = "Nom du titulaire", text = "Nouveau nom RP inscrit sur toutes les cartes de ce joueur :", default = d.rpname, required = true,
                onSubmit = function(v) PulseDL.Request("admin_edit_player", { sid = d.sid, rpname = v }) end })
        end)
        head.PerformLayout = function(_, w, h) edit:SetSize(S(190), S(32)) edit:SetPos(w - S(206), h - S(46)) end
    end

    local scroll = PulseDL.Scroll(parent)
    scroll:Dock(FILL)
    scroll:DockMargin(0, S(12), 0, 0)

    -- Donner un permis
    if perms.give then
        local give = PulseDL.Panel(scroll, UI.Col("Panel"))
        give:Dock(TOP)
        give:SetTall(S(60))
        give:DockMargin(0, 0, S(8), S(10))
        give:DockPadding(S(12), S(11), S(12), S(11))
        local combo = PulseDL.Combo(give, "Catégorie de permis...")
        combo:Dock(FILL)
        for _, c in ipairs(PulseDL.Categories) do combo:AddChoice(c.name, c.id) end
        local b2 = PulseDL.Button(give, "Valider le code", "ghost", nil, function()
            if not combo:GetValue() then return PulseDL.Notify("Choisissez une catégorie.", "error") end
            PulseDL.Request("admin_pass_theory", { sid = d.sid, cat = combo:GetValue() })
        end)
        b2:Dock(RIGHT) b2:DockMargin(S(8), 0, 0, 0) b2:SetWide(S(150))
        local b = PulseDL.Button(give, "Donner le permis", "success", "plus", function()
            if not combo:GetValue() then return PulseDL.Notify("Choisissez une catégorie.", "error") end
            PulseDL.Request("admin_give", { sid = d.sid, cat = combo:GetValue() })
        end)
        b:Dock(RIGHT) b:DockMargin(S(8), 0, 0, 0) b:SetWide(S(190))
    end

    local t1 = PulseDL.SectionTitle(scroll, "Permis (" .. #(d.licenses or {}) .. ")")
    t1:DockMargin(0, S(4), 0, S(8))
    if #(d.licenses or {}) == 0 then PulseDL.EmptyState(scroll, "Aucun permis.", "card") end
    for _, lic in ipairs(d.licenses or {}) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(118))
        row:DockMargin(0, 0, S(8), S(8))
        row.Paint = function(_, w, h)
            local col = PulseDL.CategoryColor(lic.category)
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(10), 0, 0, S(5), h, col, true, false, true, false)
            draw.SimpleText(PulseDL.CategoryName(lic.category), "PulseDL.18b", S(20), S(12), UI.Col("Text"))
            UI.Badge(PulseDL.StatusLabel(lic.status), w - S(16), S(12), PulseDL.StatusColor(lic.status), "PulseDL.13b", TEXT_ALIGN_RIGHT)
            draw.SimpleText("N° " .. lic.number .. "   •   Code " .. lic.code .. "   •   Titulaire : " .. lic.holder, "PulseDL.13", S(20), S(38), UI.Col("TextDim"))
            local exp = "Délivré le " .. PulseDL.FormatDate(lic.issued) .. "   •   " .. (lic.expires > 0 and ("Expire le " .. PulseDL.FormatDate(lic.expires)) or "Permanent")
            if lic.status == "suspended" then exp = exp .. "   •   Suspendu " .. (lic.suspended_until > 0 and ("jusqu'au " .. PulseDL.FormatDateTime(lic.suspended_until)) or "sans limite") end
            draw.SimpleText(exp, "PulseDL.13", S(20), S(56), UI.Col("TextDim"))
            draw.SimpleText(lic.points .. " / " .. lic.max_points .. " points", "PulseDL.14b", S(20), S(82), UI.Col("Text"))
            UI.Bar(S(140), S(88), w * 0.2, S(7), lic.max_points > 0 and lic.points / lic.max_points or 0, UI.Col("Success"))
        end
        local bar = vgui.Create("DPanel", row)
        bar.Paint = nil
        row.PerformLayout = function(_, w, h)
            bar:SetSize(w * 0.62, S(34))
            bar:SetPos(w - w * 0.62 - S(14), h - S(34) - S(12))
        end
        local function Add(label, style, fn)
            local b = PulseDL.Button(bar, label, style, nil, fn)
            b.Font = "PulseDL.14b"
            b:Dock(RIGHT)
            b:DockMargin(S(6), 0, 0, 0)
            b:SizeToLabel(S(12))
        end
        if perms.revoke then
            Add("Retirer", "danger", function()
                PulseDL.Prompt({ title = "Retirer le permis", text = "Motif du retrait du " .. PulseDL.CategoryName(lic.category) .. " :", required = true, style = "danger", confirm = "Retirer",
                    onSubmit = function(v) PulseDL.Request("admin_revoke", { sid = d.sid, cat = lic.category, reason = v }) end })
            end)
        end
        if perms.suspend then
            if lic.status == "valid" then
                Add("Suspendre", "warning", function() SuspendDialog(d.sid, lic) end)
            else
                Add("Réactiver", "success", function()
                    PulseDL.Request("admin_reactivate", { sid = d.sid, cat = lic.category, reason = "Réactivation administrative" })
                end)
            end
        end
        if perms.points then Add("Points", "accent", function() PointsDialog(d.sid, lic) end) end
        if perms.edit then Add("Modifier", "ghost", function() EditLicenseDialog(d.sid, lic) end) end
        Add("Carte", "ghost", function()
            PulseDL.OpenCard({ sid = d.sid, holder = lic.holder, server = PulseDL.Config.ServerName, country = PulseDL.Config.CardCountry, licenses = { lic }, verifiedAt = os.time(), presentedBy = "Registre (administration)" })
        end)
    end

    local t2 = PulseDL.SectionTitle(scroll, "Progression des examens")
    t2:DockMargin(0, S(10), 0, S(8))
    if #(d.progress or {}) == 0 then PulseDL.EmptyState(scroll, "Aucun examen passé.", "book") end
    for _, pr in ipairs(d.progress or {}) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(54))
        row:DockMargin(0, 0, S(8), S(6))
        row.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, UI.Col("Panel"))
            draw.SimpleText(PulseDL.CategoryName(pr.category), "PulseDL.16b", S(16), S(8), UI.Col("Text"))
            local txt = string.format("Code : %s (%d essai(s), meilleur %d %%)   •   Conduite : %d essai(s)",
                pr.theory_passed and "réussi" or "non obtenu", pr.theory_attempts, pr.best_theory, pr.practical_attempts)
            draw.SimpleText(txt, "PulseDL.13", S(16), S(30), UI.Col("TextDim"))
            local waits = {}
            if pr.theory_wait > 0 then waits[#waits + 1] = "code " .. PulseDL.FormatDuration(pr.theory_wait) end
            if pr.practical_wait > 0 then waits[#waits + 1] = "conduite " .. PulseDL.FormatDuration(pr.practical_wait) end
            if #waits > 0 then draw.SimpleText("Attente : " .. table.concat(waits, ", "), "PulseDL.13", w * 0.55, h / 2, UI.Col("Warning"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        end
        if perms.edit then
            local rb = PulseDL.Button(row, "Réinitialiser", "ghost", nil, function()
                PulseDL.Confirm("Réinitialiser", "Réinitialiser la progression et les délais pour " .. PulseDL.CategoryName(pr.category) .. " ?", "Réinitialiser", function()
                    PulseDL.Request("admin_reset_progress", { sid = d.sid, cat = pr.category })
                end)
            end)
            rb.Font = "PulseDL.14b"
            row.PerformLayout = function(_, w, h) rb:SetSize(S(130), S(32)) rb:SetPos(w - S(144), (h - S(32)) / 2) end
        end
    end

    if perms.history then
        local t3 = PulseDL.SectionTitle(scroll, "Historique complet")
        t3:DockMargin(0, S(10), 0, S(8))
        local holder = vgui.Create("DPanel", scroll)
        holder:Dock(TOP)
        holder:SetTall(math.max(S(140), math.min(#(d.history or {}), 10) * S(60) + S(10)))
        holder.Paint = nil
        PulseDL.HistoryList(holder, d.history, false)
    end
end

local function PlayersTab(p)
    local left = PulseDL.Panel(p, UI.Col("Panel"))
    left:Dock(LEFT)
    left:SetWide(S(330))
    left:DockPadding(S(10), S(10), S(10), S(10))
    local search = PulseDL.TextEntry(left, "Nom, nom RP ou SteamID64...")
    search:Dock(TOP)
    local go = PulseDL.Button(left, "Rechercher", "accent", "search", function()
        PulseDL.Request("admin_search", { query = search:GetValue() })
    end)
    go:Dock(TOP)
    go:DockMargin(0, S(8), 0, 0)
    search.OnEnter = function() go:DoClick() end

    local list = PulseDL.Scroll(left)
    list:Dock(FILL)
    list:DockMargin(0, S(10), 0, 0)
    AS.resultsList = list

    local right = vgui.Create("DPanel", p)
    right:Dock(FILL)
    right:DockMargin(S(14), 0, 0, 0)
    right.Paint = nil
    AS.detailPanel = right

    function AS.FillResults()
        if not IsValid(list) then return end
        list:Clear()
        if #(AS.results or {}) == 0 then PulseDL.EmptyState(list, "Aucun résultat.", "search") return end
        for _, r in ipairs(AS.results) do
            local b = vgui.Create("DButton", list)
            b:Dock(TOP)
            b:SetTall(S(58))
            b:DockMargin(0, 0, S(6), S(6))
            b:SetText("")
            b.Paint = function(btn, w, h)
                local sel = AS.player and AS.player.sid == r.sid
                draw.RoundedBox(S(8), 0, 0, w, h, sel and UI.Alpha(UI.Col("Accent"), 70) or (btn:IsHovered() and Color(255, 255, 255, 14) or Color(255, 255, 255, 6)))
                local name = r.rpname ~= "" and r.rpname or r.name
                draw.SimpleText(UI.Ellipsis(name, "PulseDL.16b", w - S(80)), "PulseDL.16b", S(12), S(9), UI.Col("Text"))
                draw.SimpleText(r.sid, "PulseDL.12", S(12), S(33), UI.Col("TextDim"))
                draw.SimpleText(r.count .. " permis", "PulseDL.12b", w - S(10), S(10), UI.Col("Accent"), TEXT_ALIGN_RIGHT)
                if r.online then UI.Circle(w - S(16), S(40), S(5), UI.Col("Success")) end
            end
            b.DoClick = function()
                UI.Sound("click")
                PulseDL.Request("admin_player", { sid = r.sid })
            end
        end
    end
    AS.FillResults()
    BuildPlayerDetail(right)
    if not AS.results then PulseDL.Request("admin_search", { query = "" }) end
end

-- ===========================================================================
--  Parcours et moniteurs
-- ===========================================================================
local function RoutesTab(p)
    PulseDL.SectionTitle(p, "Parcours d'examen — " .. (AS.map or game.GetMap()), "Placez-vous (à pied ou au volant) puis utilisez les boutons, ou prenez l'outil de placement.")
    AS.routeCat = AS.routeCat or (PulseDL.Categories[1] and PulseDL.Categories[1].id)

    local topBar = vgui.Create("DPanel", p)
    topBar:Dock(TOP)
    topBar:SetTall(S(40))
    topBar.Paint = nil
    local combo = PulseDL.Combo(topBar, "Catégorie")
    combo:Dock(LEFT)
    combo:SetWide(S(260))
    for _, c in ipairs(PulseDL.Categories) do combo:AddChoice(c.name, c.id, c.id == AS.routeCat) end
    combo.OnSelect = function(_, v)
        AS.routeCat = v
        RunConsoleCommand("pulse_license_route_cat", v)
        PulseDL.AdminFrame:RefreshTab()
    end
    local show = PulseDL.Toggle(topBar, PulseDL.ShowRoutes, function(_, v) PulseDL.ShowRoutes = v end)
    show:Dock(LEFT)
    show:DockMargin(S(16), S(8), S(8), S(8))
    local lbl = PulseDL.Label(topBar, "Afficher les parcours en jeu", "PulseDL.14", UI.Col("TextDim"))
    lbl:Dock(LEFT)
    local tool = PulseDL.Button(topBar, "Prendre l'outil de placement", "accent", "map", function()
        PulseDL.Request("admin_give_tool", { cat = AS.routeCat })
        PulseDL.AdminFrame:Close()
    end)
    tool:Dock(RIGHT)
    tool:SetWide(S(280))

    local cat = AS.routeCat
    local route = PulseDL.RoutePreview[cat] or { cps = {} }
    local function Op(op, index, value)
        PulseDL.Request("admin_route", { cat = cat, op = op, index = index, value = value })
    end

    local actions = vgui.Create("DIconLayout", p)
    actions:Dock(TOP)
    actions:DockMargin(0, S(12), 0, 0)
    actions:SetSpaceX(S(8))
    actions:SetSpaceY(S(8))
    local speedEntry
    local function A(label, style, icon, fn)
        local b = PulseDL.Button(actions, label, style, icon, fn)
        b.Font = "PulseDL.14b"
        b:SizeToLabel(S(14))
        b:SetTall(S(36))
    end
    A("Définir le départ ici", "success", "flag", function() Op("start") end)
    A("Ajouter un point ici", "accent", "plus", function() Op("add", 0, tonumber(speedEntry and speedEntry:GetValue()) or 0) end)
    A("Annuler le dernier point", "ghost", nil, function() Op("undo") end)
    A("Point de retour ici", "warning", "home", function() Op("return") end)
    A("Supprimer le retour", "ghost", nil, function() Op("return_clear") end)
    A("Aller au départ", "ghost", nil, function() Op("start_teleport") end)
    A("Tout effacer", "danger", "trash", function()
        PulseDL.Confirm("Effacer le parcours", "Supprimer le départ, le retour et tous les points de ce parcours ?", "Effacer", function() Op("clear") end, "danger")
    end)
    actions:InvalidateLayout(true)
    actions:SizeToChildren(false, true)
    actions.PerformLayout = function(s)
        s:LayoutIcons_TOP()
        s:SizeToChildren(false, true)
    end

    speedEntry = PulseDL.TextEntry(nil, "0 = limite de la catégorie", 0, true)
    local sr = PulseDL.FormRow(p, "Limite des nouveaux points (km/h)", speedEntry)
    sr:DockMargin(0, S(10), 0, S(4))

    -- Copie du parcours d'une autre catégorie (puis ajustable indépendamment)
    local copyBar = vgui.Create("DPanel", p)
    copyBar:Dock(TOP)
    copyBar:SetTall(S(36))
    copyBar:DockMargin(0, S(4), 0, S(4))
    copyBar.Paint = nil
    local copyCombo = PulseDL.Combo(copyBar, "Copier le parcours de...")
    copyCombo:Dock(LEFT)
    copyCombo:SetWide(S(260))
    for _, c in ipairs(PulseDL.Categories) do
        if c.id ~= cat then copyCombo:AddChoice(c.name, c.id) end
    end
    local copyBtn = PulseDL.Button(copyBar, "Copier dans ce parcours", "ghost", nil, function()
        local src = copyCombo:GetValue()
        if not src then return PulseDL.Notify("Choisissez la catégorie à copier.", "error") end
        PulseDL.Confirm("Copier un parcours", "Remplacer le parcours de « " .. PulseDL.CategoryName(cat) .. " » par une copie de celui de « " .. PulseDL.CategoryName(src) .. " » ?", "Copier", function() Op("copy_from", 0, src) end)
    end)
    copyBtn:Dock(LEFT)
    copyBtn:DockMargin(S(8), 0, 0, 0)
    copyBtn:SetWide(S(220))

    local info = vgui.Create("DPanel", p)
    info:Dock(TOP)
    info:SetTall(S(30))
    info.Paint = function(_, w, h)
        local own = route.start ~= nil and #(route.cps or {}) > 0
        local txt = (route.start and "Départ défini" or "Aucun départ") .. "   •   " .. #(route.cps or {}) .. " point(s) de passage   •   " .. (route.ret and "Point de retour défini" or "Retour : position initiale du candidat")
        local src = AS.routes and AS.routes[cat]
        if not own and isstring(src) and src ~= cat then
            txt = txt .. "   •   Examen actuel : parcours de secours de " .. PulseDL.CategoryName(src)
        end
        draw.SimpleText(txt, "PulseDL.14b", 0, h / 2, own and UI.Col("Success") or UI.Col("Warning"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- Moniteurs
    local npc = vgui.Create("DPanel", p)
    npc:Dock(BOTTOM)
    npc:SetTall(S(40))
    npc:DockMargin(0, S(10), 0, 0)
    npc.Paint = nil
    local function N(label, style, op)
        local b = PulseDL.Button(npc, label, style, nil, function() PulseDL.Request("admin_npc", { op = op }) end)
        b.Font = "PulseDL.14b"
        b:Dock(LEFT)
        b:DockMargin(0, 0, S(8), 0)
        b:SizeToLabel(S(12))
    end
    N("Placer un moniteur (visée)", "accent", "spawn")
    N("Supprimer le moniteur visé", "danger", "remove")
    N("Enregistrer les moniteurs", "success", "save")
    N("Recharger", "ghost", "respawn")

    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    scroll:DockMargin(0, S(8), 0, 0)
    if #(route.cps or {}) == 0 then PulseDL.EmptyState(scroll, "Aucun point de passage pour ce parcours.", "map") end
    for i, c in ipairs(route.cps or {}) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(46))
        row:DockMargin(0, 0, S(8), S(6))
        row.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, UI.Col("Panel"))
            draw.SimpleText("Point " .. i, "PulseDL.16b", S(14), h / 2, UI.Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.format("%.0f, %.0f, %.0f", c[1], c[2], c[3]), "PulseDL.13", S(100), h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local bar = vgui.Create("DPanel", row)
        bar.Paint = nil
        row.PerformLayout = function(_, w, h) bar:SetSize(S(560), S(32)) bar:SetPos(w - S(574), (h - S(32)) / 2) end
        local function B(label, style, fn, wide)
            local b = PulseDL.Button(bar, label, style, nil, fn)
            b.Font = "PulseDL.13b"
            b:Dock(RIGHT)
            b:DockMargin(S(6), 0, 0, 0)
            b:SetWide(wide or S(90))
        end
        B("Suppr.", "danger", function() Op("cp_delete", i) end)
        B("TP", "ghost", function() Op("cp_teleport", i) end, S(50))
        B("Déplacer ici", "ghost", function() Op("cp_move", i) end, S(110))
        B("Monter", "ghost", function() Op("cp_up", i) end)
        local sp = PulseDL.TextEntry(bar, "km/h", tonumber(c[4]) or 0, true)
        sp:SetTall(S(32))
        sp:Dock(RIGHT)
        sp:SetWide(S(70))
        sp.OnEnter = function() Op("cp_speed", i, tonumber(sp:GetValue()) or 0) end
        local spl = PulseDL.Label(bar, "Limite (Entrée) :", "PulseDL.13", UI.Col("TextDim"))
        spl:Dock(RIGHT)
        spl:DockMargin(0, 0, S(6), 0)
    end
end

-- ===========================================================================
--  Paramètres
-- ===========================================================================
local function SettingsTab(p)
    PulseDL.SectionTitle(p, "Paramètres généraux", "Ces valeurs remplacent celles du fichier sh_config.lua et sont sauvegardées en base.")
    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    local getters = {}
    local lastGroup
    for _, def in ipairs(PulseDL.Config.SettingsSchema) do
        if def.group ~= lastGroup then
            lastGroup = def.group
            local g = PulseDL.SectionTitle(scroll, def.group)
            g:DockMargin(0, S(12), S(10), S(4))
        end
        local cur = PulseDL.Cfg(def.key)
        local ctrl
        if def.type == "bool" then
            ctrl = PulseDL.Toggle(nil, cur == true)
            getters[def.key] = function() return ctrl:GetValue() end
        elseif def.type == "number" then
            ctrl = PulseDL.TextEntry(nil, "", cur, true)
            ctrl.FixedWidth = S(160)
            getters[def.key] = function() return tonumber(ctrl:GetValue()) end
        elseif def.type == "choice" then
            ctrl = PulseDL.Combo(nil)
            for k, label in SortedPairs(def.choices) do ctrl:AddChoice(label, k, k == cur) end
            ctrl.FixedWidth = S(260)
            getters[def.key] = function() return ctrl:GetValue() end
        elseif def.type == "color" then
            ctrl = PulseDL.ColorPicker(cur)
            ctrl.FixedWidth = S(470)
            getters[def.key] = function() local c = ctrl:GetValue() return c and { r = c[1], g = c[2], b = c[3] } or nil end
        else
            ctrl = PulseDL.TextEntry(nil, "", cur)
            getters[def.key] = function() return ctrl:GetValue() end
        end
        local row = PulseDL.FormRow(scroll, def.label, ctrl, def.help or (def.min and ("Entre " .. def.min .. " et " .. def.max) or nil), S(46))
        row:DockMargin(0, 0, S(10), S(6))
    end

    local bar = vgui.Create("DPanel", p)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(0, S(10), 0, 0)
    bar.Paint = nil
    local save = PulseDL.Button(bar, "Enregistrer les paramètres", "success", "check", function()
        local out = {}
        for k, fn in pairs(getters) do
            local v = fn()
            if v ~= nil then out[k] = v end
        end
        PulseDL.Request("admin_settings_save", { settings = out })
    end)
    save:Dock(RIGHT)
    save:SetWide(S(280))
    local reset = PulseDL.Button(bar, "Valeurs du fichier de config", "ghost", nil, function()
        PulseDL.Confirm("Réinitialiser", "Supprimer toutes les surcharges et revenir aux valeurs de sh_config.lua ?", "Réinitialiser", function()
            PulseDL.Request("admin_settings_reset", {})
        end, "danger")
    end)
    reset:Dock(RIGHT)
    reset:DockMargin(0, 0, S(10), 0)
    reset:SetWide(S(260))
end

-- ===========================================================================
--  Journal
-- ===========================================================================
local function LogsTab(p)
    PulseDL.SectionTitle(p, "Journal des actions", "200 dernières entrées, tous joueurs confondus.")
    local top = vgui.Create("DPanel", p)
    top:Dock(TOP)
    top:SetTall(S(40))
    top:DockMargin(0, 0, 0, S(10))
    top.Paint = nil
    local filter = PulseDL.Combo(top, "Tous les types")
    filter:Dock(LEFT)
    filter:SetWide(S(280))
    filter:AddChoice("Tous les types", "", AS.logFilter == nil or AS.logFilter == "")
    for k, label in SortedPairsByValue(PulseDL.HistoryLabels) do filter:AddChoice(label, k, AS.logFilter == k) end
    filter.OnSelect = function(_, v)
        AS.logFilter = v
        PulseDL.Request("admin_logs", { type = v })
    end
    local holder = vgui.Create("DPanel", p)
    holder:Dock(FILL)
    holder.Paint = nil
    if AS.logs then
        PulseDL.HistoryList(holder, AS.logs, true)
    else
        PulseDL.EmptyState(holder, "Chargement...", "history")
        PulseDL.Request("admin_logs", { type = AS.logFilter or "" })
    end
end

-- ===========================================================================
--  Ouverture et réception des données
-- ===========================================================================
function PulseDL.OpenAdminFrame()
    if IsValid(PulseDL.AdminFrame) then PulseDL.AdminFrame:Remove() end
    local perms = AS.perms or {}
    local f = PulseDL.CreateTabbedFrame(1360, 840, "Administration des permis", "Pulse RP - Advanced Driver License v" .. PulseDL.Version, "gear")
    PulseDL.AdminFrame = f
    f:AddTab("dashboard", "Tableau de bord", "home", DashboardTab)
    f:AddTab("players", "Joueurs", "user", PlayersTab)
    if perms.config then
        f:AddTab("categories", "Catégories", "card", PulseDL.AdminCategoriesTab)
        f:AddTab("questions", "Questions", "book", PulseDL.AdminQuestionsTab)
        f:AddTab("routes", "Parcours", "map", RoutesTab)
        f:AddTab("settings", "Paramètres", "gear", SettingsTab)
    end
    if perms.history then f:AddTab("logs", "Journal", "history", LogsTab) end
    f:SelectTab("dashboard")
    if perms.config then PulseDL.Request("admin_routes", {}) end
end

PulseDL.NetReceive("admin_open", function(d)
    AS.perms = d.perms or {}
    AS.vehicles = d.vehicles or {}
    AS.jobs = d.jobs or {}
    AS.stats = d.stats or {}
    AS.map = d.map
    AS.routes = d.routes or {}
    AS.results, AS.player, AS.logs, AS.questions = nil, nil, nil, nil
    if d.settings then PulseDL.Settings = d.settings end
    PulseDL.OpenAdminFrame()
end)

PulseDL.NetReceive("admin_search_result", function(d)
    AS.results = d.results or {}
    if AS.FillResults then AS.FillResults() end
end)

PulseDL.NetReceive("admin_player_data", function(d)
    AS.player = d
    if IsValid(AS.detailPanel) then BuildPlayerDetail(AS.detailPanel) end
    if AS.FillResults then AS.FillResults() end
end)

PulseDL.NetReceive("admin_logs", function(d)
    AS.logs = d.list or {}
    local f = PulseDL.AdminFrame
    if IsValid(f) and f.ActiveTab == "logs" then f:RefreshTab() end
end)

hook.Add("PulseDL_DataUpdated", "PulseDL_AdminRefresh", function(kind)
    local f = PulseDL.AdminFrame
    if not IsValid(f) or f.closing then return end
    if kind == "routes" then
        local function own(cat)
            local r = PulseDL.RoutePreview[cat]
            return r ~= nil and r.start ~= nil and #(r.cps or {}) > 0
        end
        AS.routes = {}
        for _, c in ipairs(PulseDL.Categories) do AS.routes[c.id] = PulseDL.ResolveRouteSource(c.id, own) or false end
        if f.ActiveTab == "routes" or f.ActiveTab == "dashboard" then f:RefreshTab() end
    elseif kind == "categories" and (f.ActiveTab == "categories" or f.ActiveTab == "dashboard") then
        f:RefreshTab()
    elseif kind == "questions" and f.ActiveTab == "questions" then
        f:RefreshTab()
    elseif kind == "settings" and f.ActiveTab == "settings" then
        f:RefreshTab()
    end
end)

