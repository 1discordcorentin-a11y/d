-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_school.lua
--[[-------------------------------------------------------------------------
    Menu de l'auto-école (/permis, /exampermis)
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

-- ===========================================================================
--  État d'une catégorie pour le joueur local
-- ===========================================================================
local function RequirementsOK(c)
    local ply = LocalPlayer()
    local req = c.requirements or {}
    local states = PulseDL.GetLicenseStates(ply)
    for _, need in ipairs(req.licenses or {}) do
        if states[need] ~= "valid" then return false, "Nécessite : " .. PulseDL.CategoryName(need) end
    end
    if req.jobs and #req.jobs > 0 then
        local cmd = PulseDL.GetJobCommand(ply)
        local ok = false
        for _, j in ipairs(req.jobs) do if j == cmd then ok = true end end
        if not ok then return false, "Réservé à certains métiers" end
    end
    if req.usergroups and #req.usergroups > 0 then
        local ok = false
        for _, g in ipairs(req.usergroups) do if g == ply:GetUserGroup() then ok = true end end
        if not ok then return false, "Réservé à certains grades" end
    end
    return true
end

-- Renvoie { label, color, step, action = { kind, label, enabled, reason } }
function PulseDL.CategoryState(c)
    local lic = PulseDL.MyLicense(c.id)
    local prog = PulseDL.MyProgress(c.id)
    if lic then
        if lic.status == "valid" then return { label = "Obtenu", color = UI.Col("Success"), step = 4 } end
        if lic.status == "expired" then
            return { label = "Expiré", color = UI.Col("Warning"), step = 4, action = { kind = "renew", label = "Renouveler (" .. PulseDL.FormatMoney(c.renewPrice) .. ")", enabled = true } }
        end
        return { label = "Suspendu", color = UI.Col("Danger"), step = 4 }
    end
    if not c.enabled then return { label = "Indisponible", color = UI.Col("TextDim"), step = 0 } end
    local ok, why = RequirementsOK(c)
    if not ok then return { label = "Conditions non remplies", color = UI.Col("TextDim"), step = 0, action = { kind = "none", label = why, enabled = false } } end

    if not c.theory.enabled and not c.practical.enabled then
        return { label = "Disponible", color = UI.Col("Accent"), step = 0, action = { kind = "theory", label = "Obtenir (" .. PulseDL.FormatMoney(c.price) .. ")", enabled = true } }
    end

    if c.theory.enabled and not prog.theory_passed then
        local wait = PulseDL.WaitRemaining(prog.theory_wait)
        if wait > 0 then
            return { label = "En attente", color = UI.Col("Warning"), step = 1, action = { kind = "theory", label = "Code dans " .. PulseDL.FormatDuration(wait), enabled = false } }
        end
        return { label = "Disponible", color = UI.Col("Accent"), step = 1, action = { kind = "theory", label = "Passer le code (" .. PulseDL.FormatMoney(c.price) .. ")", enabled = true } }
    end

    if c.practical.enabled then
        if PulseDL.My.routes and PulseDL.My.routes[c.id] == false then
            return { label = "Code validé", color = UI.Col("Info"), step = 2, action = { kind = "none", label = "Parcours à placer (admin)", enabled = false } }
        end
        local wait = PulseDL.WaitRemaining(prog.practical_wait)
        if wait > 0 then
            return { label = "Code validé", color = UI.Col("Info"), step = 2, action = { kind = "practical", label = "Conduite dans " .. PulseDL.FormatDuration(wait), enabled = false } }
        end
        local cost = c.practicalPrice + ((not c.theory.enabled) and c.price or 0)
        return { label = c.theory.enabled and "Code validé" or "Disponible", color = UI.Col("Info"), step = 2, action = { kind = "practical", label = "Passer la conduite" .. (cost > 0 and (" (" .. PulseDL.FormatMoney(cost) .. ")") or ""), enabled = true } }
    end
    return { label = "En cours", color = UI.Col("Info"), step = 2 }
end

-- ===========================================================================
--  Actions
-- ===========================================================================
function PulseDL.AskTheory(c)
    local txt
    if not c.theory.enabled and not c.practical.enabled then
        txt = string.format("Obtenir le %s pour %s ?", c.name, PulseDL.FormatMoney(c.price))
    else
        local tMin = math.min(PulseDL.Cfg("TheoryTimeEasy") or 15, PulseDL.Cfg("TheoryTimeMedium") or 20, PulseDL.Cfg("TheoryTimeHard") or 30)
        local tMax = math.max(PulseDL.Cfg("TheoryTimeEasy") or 15, PulseDL.Cfg("TheoryTimeMedium") or 20, PulseDL.Cfg("TheoryTimeHard") or 30)
        txt = string.format("Passer l'examen théorique du %s ?\n\nFrais d'inscription : %s\nQuestions : %d   •   %d à %d s par question   •   Réussite : %d %%\n\nQuestions dans l'ordre, sans retour en arrière. Sans réponse à temps, la question est comptée fausse.\nUn abandon ou une déconnexion compte comme un échec.",
            c.name, PulseDL.FormatMoney(c.price), c.theory.questions, tMin, tMax, c.theory.passPercent)
    end
    PulseDL.Confirm("Examen théorique", txt, "Commencer", function()
        PulseDL.Request("theory_start", { cat = c.id })
    end)
end

function PulseDL.AskPractical(c)
    local cost = c.practicalPrice + ((not c.theory.enabled) and c.price or 0)
    local txt = string.format("Passer l'examen de conduite du %s ?\n\nCoût : %s   •   Limite : %d km/h\nTemps : %s   •   Pénalités max : %d\n\nVous serez placé dans le véhicule d'examen.",
        c.name, PulseDL.FormatMoney(cost), c.practical.speedLimit, PulseDL.FormatDuration(PulseDL.PracticalTime(c)), c.practical.maxPenalty)
    PulseDL.Confirm("Examen pratique", txt, "Démarrer", function()
        if IsValid(PulseDL.SchoolFrame) then PulseDL.SchoolFrame:Close() end
        PulseDL.Request("practical_start", { cat = c.id })
    end)
end

function PulseDL.DoCategoryAction(c, action)
    if not action or not action.enabled then return end
    if action.kind == "theory" then PulseDL.AskTheory(c)
    elseif action.kind == "practical" then PulseDL.AskPractical(c)
    elseif action.kind == "renew" then
        PulseDL.Confirm("Renouvellement", "Renouveler votre " .. c.name .. " pour " .. PulseDL.FormatMoney(c.renewPrice) .. " ?", "Renouveler", function()
            PulseDL.Request("renew", { cat = c.id })
        end)
    end
end

-- ===========================================================================
--  Onglets
-- ===========================================================================
local function HomeTab(p)
    local ply = LocalPlayer()
    local hero = vgui.Create("DPanel", p)
    hero:Dock(TOP)
    hero:SetTall(S(150))
    hero.Paint = function(_, w, h)
        local acc = UI.Col("Accent")
        draw.RoundedBox(S(12), 0, 0, w, h, UI.Col("Panel"))
        UI.Gradient(0, 0, w, h, UI.Alpha(acc, 60), "right")
        draw.SimpleText("Bienvenue, " .. PulseDL.GetRPName(ply), "PulseDL.28b", S(24), S(28), UI.Col("Text"))
        draw.SimpleText(PulseDL.Config.AddonName .. " — " .. PulseDL.Config.ServerName, "PulseDL.16", S(24), S(66), UI.Col("TextDim"))
        draw.SimpleText("Passez vos examens, consultez vos permis et suivez vos points.", "PulseDL.16", S(24), S(92), UI.Col("TextDim"))
        UI.DrawIcon("car", w - S(130), h / 2 - S(50), S(100), UI.Alpha(acc, 120))
    end

    local tiles = vgui.Create("DPanel", p)
    tiles:Dock(TOP)
    tiles:SetTall(S(84))
    tiles:DockMargin(0, S(14), 0, 0)
    tiles.Paint = nil
    local function count(status)
        local n = 0
        for _, l in pairs(PulseDL.My.licenses) do if not status or l.status == status then n = n + 1 end end
        return n
    end
    local defs = {
        { "Permis obtenus", function() return count() end, "card", UI.Col("Accent") },
        { "Permis valides", function() return count("valid") end, "check", UI.Col("Success") },
        { "Permis suspendus", function() return count("suspended") end, "warning", UI.Col("Danger") },
    }
    local tileList = {}
    for _, d in ipairs(defs) do tileList[#tileList + 1] = PulseDL.StatTile(tiles, d[1], d[2], d[3], d[4]) end
    tiles.PerformLayout = function(_, w, h)
        local gap = S(12)
        local tw = (w - gap * (#tileList - 1)) / #tileList
        for i, t in ipairs(tileList) do
            t:SetPos((i - 1) * (tw + gap), 0)
            t:SetSize(tw, h)
        end
    end

    PulseDL.SectionTitle(p, "Actions rapides"):DockMargin(0, S(20), 0, S(10))
    local actions = vgui.Create("DPanel", p)
    actions:Dock(TOP)
    actions:SetTall(S(44))
    actions.Paint = nil
    local b1 = PulseDL.Button(actions, "Voir ma carte", "accent", "card", function() PulseDL.Request("card_mine", {}) end)
    b1:Dock(LEFT) b1:SetWide(S(200))
    local b2 = PulseDL.Button(actions, "Présenter ma carte", "ghost", "user", function() PulseDL.Request("card_present", {}) end)
    b2:Dock(LEFT) b2:DockMargin(S(10), 0, 0, 0) b2:SetWide(S(220))
    local b3 = PulseDL.Button(actions, "Passer un permis", "ghost", "book", function() PulseDL.SchoolFrame:SelectTab("catalog") end)
    b3:Dock(LEFT) b3:DockMargin(S(10), 0, 0, 0) b3:SetWide(S(220))

    if PulseDL.Practical then
        local warn = vgui.Create("DPanel", p)
        warn:Dock(TOP)
        warn:SetTall(S(64))
        warn:DockMargin(0, S(20), 0, 0)
        warn.Paint = function(_, w, h)
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Alpha(UI.Col("Warning"), 30))
            draw.SimpleText("Examen de conduite en cours : " .. (PulseDL.Practical.name or ""), "PulseDL.18b", S(18), h / 2, UI.Col("Warning"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local ab = PulseDL.Button(warn, "Abandonner", "danger", nil, function()
            PulseDL.Confirm("Abandon", "Abandonner l'examen de conduite ? Cela comptera comme un échec.", "Abandonner", function()
                PulseDL.Request("practical_abandon", {})
            end, "danger")
        end)
        ab:Dock(RIGHT)
        ab:DockMargin(0, S(12), S(12), S(12))
        ab:SetWide(S(140))
    end
end

local function CategoryCard(parent, c)
    local card = vgui.Create("DPanel", parent)
    card.Paint = function(_, w, h)
        local col = PulseDL.ToColor(c.color)
        local st = PulseDL.CategoryState(c)
        draw.RoundedBox(S(12), 0, 0, w, h, UI.Col("Panel"))
        UI.Gradient(0, 0, w, S(90), UI.Alpha(col, 35), "down")
        local is = S(52)
        draw.RoundedBox(S(12), S(18), S(18), is, is, UI.Alpha(col, 60))
        UI.DrawIcon(c.icon, S(18) + S(10), S(18) + S(10), is - S(20), color_white)
        draw.SimpleText(c.name, "PulseDL.22b", S(84), S(22), UI.Col("Text"))
        UI.Badge(st.label, S(84), S(50), st.color, "PulseDL.12b")
        draw.SimpleText(c.short, "PulseDL.40b", w - S(18), S(14), UI.Alpha(col, 160), TEXT_ALIGN_RIGHT)

        local lines = UI.Wrap(c.description or "", "PulseDL.14", w - S(36))
        for i = 1, math.min(3, #lines) do
            draw.SimpleText(lines[i], "PulseDL.14", S(18), S(86) + (i - 1) * S(18), UI.Col("TextDim"))
        end

        local chips = {
            "Prix : " .. PulseDL.FormatMoney(c.price),
            "Validité : " .. (c.validityDays > 0 and (c.validityDays .. " j") or "permanente"),
            "Points : " .. c.points,
        }
        if c.theory.enabled then chips[#chips + 1] = "Code : " .. c.theory.questions .. " q. / " .. c.theory.passPercent .. " %" end
        if c.practical.enabled then chips[#chips + 1] = "Conduite : " .. c.practical.speedLimit .. " km/h" end
        local cx, cy = S(18), S(146)
        for _, chip in ipairs(chips) do
            surface.SetFont("PulseDL.13")
            local tw = surface.GetTextSize(chip) + S(16)
            if cx + tw > w - S(18) then cx = S(18) cy = cy + S(26) end
            draw.RoundedBox(S(6), cx, cy, tw, S(22), Color(255, 255, 255, 10))
            draw.SimpleText(chip, "PulseDL.13", cx + tw / 2, cy + S(11), UI.Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cx = cx + tw + S(6)
        end
    end

    local btn = PulseDL.Button(card, "", "accent")
    btn:SetTall(S(38))
    btn.Think = function(b)
        local st = PulseDL.CategoryState(c)
        local a = st.action
        if a then
            b:SetVisible(true)
            b:SetLabel(a.label)
            b:SetEnabled(a.enabled)
            b:SetStyle(a.kind == "renew" and "warning" or (a.kind == "practical" and "success" or "accent"))
        else
            b:SetVisible(false)
        end
    end
    btn.DoClick = function()
        local st = PulseDL.CategoryState(c)
        PulseDL.DoCategoryAction(c, st.action)
    end
    card.PerformLayout = function(_, w, h)
        btn:SetPos(S(18), h - S(38) - S(16))
        btn:SetWide(w - S(36))
    end
    return card
end

local function CatalogTab(p)
    PulseDL.SectionTitle(p, "Catalogue des permis", "Choisissez un permis pour commencer votre formation.")
    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    local grid = vgui.Create("DIconLayout", scroll)
    grid:Dock(TOP)
    grid:SetSpaceX(S(14))
    grid:SetSpaceY(S(14))
    local cards = {}
    for _, c in ipairs(PulseDL.Categories) do
        if c.enabled or PulseDL.MyLicense(c.id) then cards[#cards + 1] = CategoryCard(grid, c) end
    end
    if #cards == 0 then PulseDL.EmptyState(scroll, "Aucun permis n'est disponible pour le moment.", "book") end
    grid.PerformLayout = function(g, w)
        local cw = math.floor((w - S(14) - S(8)) / 2)
        for _, cd in ipairs(cards) do cd:SetSize(cw, S(270)) end
        g:LayoutIcons_TOP()
        g:SizeToChildren(false, true)
    end
end

local STEPS = { "Inscription", "Code", "Conduite", "Permis" }

local function ExamsTab(p)
    PulseDL.SectionTitle(p, "Mes examens", "Suivez votre progression et vos délais d'attente.")
    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    local any = false
    for _, c in ipairs(PulseDL.Categories) do
        if c.enabled or PulseDL.MyLicense(c.id) then
            any = true
            local row = vgui.Create("DPanel", scroll)
            row:Dock(TOP)
            row:SetTall(S(118))
            row:DockMargin(0, 0, S(8), S(10))
            row.Paint = function(_, w, h)
                local col = PulseDL.ToColor(c.color)
                local st = PulseDL.CategoryState(c)
                local prog = PulseDL.MyProgress(c.id)
                draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
                draw.RoundedBoxEx(S(10), 0, 0, S(5), h, col, true, false, true, false)
                UI.DrawIcon(c.icon, S(22), S(18), S(28), col)
                local nw = draw.SimpleText(c.name, "PulseDL.20b", S(62), S(20), UI.Col("Text"))
                UI.Badge(st.label, S(62) + nw + S(12), S(22), st.color, "PulseDL.12b")
                draw.SimpleText(string.format("Tentatives : code %d • conduite %d • meilleur score %d %%", prog.theory_attempts or 0, prog.practical_attempts or 0, prog.best_theory or 0),
                    "PulseDL.13", S(62), S(46), UI.Col("TextDim"))

                -- frise de progression
                local sx, sy, sw = S(22), S(84), w - S(320)
                local n = #STEPS
                for i, label in ipairs(STEPS) do
                    local x = sx + (i - 1) * (sw / (n - 1))
                    local done = st.step >= i or (i == 1 and st.step >= 1)
                    if i < n then
                        local x2 = sx + i * (sw / (n - 1))
                        surface.SetDrawColor(done and st.step > i and col or Color(255, 255, 255, 25))
                        surface.DrawRect(x, sy - 1, x2 - x, S(3))
                    end
                    UI.Circle(x, sy, S(8), done and col or UI.Col("PanelLight"))
                    draw.SimpleText(label, "PulseDL.12", x, sy + S(12), done and UI.Col("Text") or UI.Col("TextDim"), TEXT_ALIGN_CENTER)
                end
            end
            local btn = PulseDL.Button(row, "", "accent")
            btn:SetSize(S(250), S(38))
            row.PerformLayout = function(_, w, h) btn:SetPos(w - S(250) - S(18), (h - S(38)) / 2) end
            btn.Think = function(b)
                local st = PulseDL.CategoryState(c)
                if st.action then
                    b:SetVisible(true)
                    b:SetLabel(st.action.label)
                    b:SetEnabled(st.action.enabled)
                    b:SetStyle(st.action.kind == "practical" and "success" or (st.action.kind == "renew" and "warning" or "accent"))
                else
                    b:SetVisible(false)
                end
            end
            btn.DoClick = function() PulseDL.DoCategoryAction(c, PulseDL.CategoryState(c).action) end
        end
    end
    if not any then PulseDL.EmptyState(scroll, "Aucun examen disponible.", "book") end
end

local function MyLicensesTab(p)
    PulseDL.SectionTitle(p, "Mes permis", "Points, validité et services de l'auto-école.")
    local scroll = PulseDL.Scroll(p)
    scroll:Dock(FILL)
    local list = {}
    for _, l in pairs(PulseDL.My.licenses) do list[#list + 1] = l end
    table.sort(list, function(a, b)
        local ca, cb = PulseDL.GetCategory(a.category), PulseDL.GetCategory(b.category)
        return (ca and ca.order or 99) < (cb and cb.order or 99)
    end)
    if #list == 0 then
        PulseDL.EmptyState(scroll, "Vous ne possédez encore aucun permis.", "card")
        return
    end
    for _, l in ipairs(list) do
        local c = PulseDL.GetCategory(l.category)
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(130))
        row:DockMargin(0, 0, S(8), S(10))
        row.Paint = function(_, w, h)
            local col = PulseDL.CategoryColor(l.category)
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(10), 0, 0, S(5), h, col, true, false, true, false)
            UI.DrawIcon(c and c.icon or "card", S(22), S(20), S(30), col)
            draw.SimpleText(PulseDL.CategoryName(l.category), "PulseDL.20b", S(66), S(18), UI.Col("Text"))
            draw.SimpleText("N° " .. l.number .. "   •   Délivré le " .. PulseDL.FormatDate(l.issued) .. "   •   " .. (l.expires > 0 and ("Expire le " .. PulseDL.FormatDate(l.expires)) or "Permanent"), "PulseDL.13", S(66), S(44), UI.Col("TextDim"))
            UI.Badge(PulseDL.StatusLabel(l.status), w - S(18), S(18), PulseDL.StatusColor(l.status), "PulseDL.13b", TEXT_ALIGN_RIGHT)
            if l.status == "suspended" then
                local untilTxt = l.suspended_until > 0 and ("jusqu'au " .. PulseDL.FormatDateTime(l.suspended_until)) or "durée indéterminée"
                draw.SimpleText("Suspendu " .. untilTxt .. (l.suspend_reason ~= "" and (" — " .. l.suspend_reason) or ""), "PulseDL.13", S(66), S(64), UI.Col("Danger"))
            end
            local frac = l.max_points > 0 and l.points / l.max_points or 0
            local bcol = frac <= 0.25 and UI.Col("Danger") or (frac <= 0.5 and UI.Col("Warning") or UI.Col("Success"))
            draw.SimpleText("Points : " .. l.points .. " / " .. l.max_points, "PulseDL.14b", S(66), S(88), UI.Col("Text"))
            UI.Bar(S(66), S(110), w * 0.4, S(8), frac, bcol)
        end
        local bar = vgui.Create("DPanel", row)
        bar.Paint = nil
        row.PerformLayout = function(_, w, h)
            bar:SetSize(S(470), S(36))
            bar:SetPos(w - S(470) - S(18), h - S(36) - S(16))
        end
        local view = PulseDL.Button(bar, "Voir la carte", "ghost", "card", function() PulseDL.Request("card_mine", {}) end)
        view:Dock(RIGHT)
        view:SetWide(S(150))
        if c and l.status == "expired" or (c and c.validityDays > 0 and l.status == "valid" and l.expires - os.time() < 3 * 86400) then
            local renew = PulseDL.Button(bar, "Renouveler", "warning", nil, function()
                PulseDL.DoCategoryAction(c, { kind = "renew", enabled = true })
            end)
            renew:Dock(RIGHT)
            renew:DockMargin(0, 0, S(8), 0)
            renew:SetWide(S(130))
        end
        if PulseDL.Cfg("PointCourseEnabled") and l.status == "valid" and l.points < l.max_points then
            local course = PulseDL.Button(bar, "", "accent", nil, function()
                PulseDL.Confirm("Stage de récupération", string.format("Suivre un stage de récupération de points sur votre %s ?\n\nCoût : %s\nPoints récupérés : +%d (dans la limite du maximum)",
                    PulseDL.CategoryName(l.category), PulseDL.FormatMoney(PulseDL.Cfg("PointCoursePrice")), PulseDL.Cfg("PointCoursePoints")), "Payer le stage", function()
                    PulseDL.Request("point_course", { cat = l.category })
                end)
            end)
            course.Think = function(b)
                local wait = PulseDL.WaitRemaining(PulseDL.My.courseWait)
                b:SetEnabled(wait <= 0)
                b:SetLabel(wait > 0 and ("Stage dans " .. PulseDL.FormatDuration(wait)) or ("Stage (+" .. PulseDL.Cfg("PointCoursePoints") .. " pts)"))
            end
            course:Dock(RIGHT)
            course:DockMargin(0, 0, S(8), 0)
            course:SetWide(S(170))
        end
    end
end

function PulseDL.HistoryList(parent, history, showPlayer)
    local scroll = PulseDL.Scroll(parent)
    scroll:Dock(FILL)
    if not history or #history == 0 then
        PulseDL.EmptyState(scroll, "Aucun historique.", "history")
        return scroll
    end
    for _, e in ipairs(history) do
        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:SetTall(S(54))
        row:DockMargin(0, 0, S(8), S(6))
        row.Paint = function(_, w, h)
            local negative = (e.points or 0) < 0 or e.type == "suspend" or e.type == "revoke" or string.find(e.type or "", "fail")
            local col = negative and UI.Col("Danger") or ((e.points or 0) > 0 and UI.Col("Success") or UI.Col("Accent"))
            draw.RoundedBox(S(8), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(8), 0, 0, S(4), h, col, true, false, true, false)
            local title = (PulseDL.HistoryLabels and PulseDL.HistoryLabels[e.type]) or e.type
            if e.category and e.category ~= "" then title = title .. " — " .. PulseDL.CategoryName(e.category) end
            if showPlayer and e.player then title = e.player .. " : " .. title end
            draw.SimpleText(UI.Ellipsis(title, "PulseDL.16b", w * 0.6), "PulseDL.16b", S(16), S(9), UI.Col("Text"))
            local sub = (e.reason ~= "" and e.reason or "—") .. ((e.actor and e.actor ~= "") and ("   •   par " .. e.actor) or "")
            draw.SimpleText(UI.Ellipsis(sub, "PulseDL.13", w * 0.7), "PulseDL.13", S(16), S(31), UI.Col("TextDim"))
            draw.SimpleText(PulseDL.FormatDateTime(e.date), "PulseDL.13", w - S(14), S(9), UI.Col("TextDim"), TEXT_ALIGN_RIGHT)
            if (e.points or 0) ~= 0 then
                draw.SimpleText((e.points > 0 and "+" or "") .. e.points .. " pt(s)", "PulseDL.16b", w - S(14), S(29), col, TEXT_ALIGN_RIGHT)
            end
        end
    end
    return scroll
end

-- Libellés partagés côté client
PulseDL.HistoryLabels = PulseDL.HistoryLabels or {
    grant = "Permis délivré", revoke = "Permis retiré", points_remove = "Retrait de points",
    points_add = "Ajout de points", points_set = "Points modifiés", suspend = "Suspension",
    reactivate = "Réactivation", recovery = "Récupération de points", course = "Stage de récupération",
    expire = "Expiration", renew = "Renouvellement", edit = "Modification",
    theory_pass = "Code réussi", theory_fail = "Code échoué",
    practical_pass = "Conduite réussie", practical_fail = "Conduite échouée", reset = "Progression réinitialisée",
}

local function HistoryTab(p)
    PulseDL.SectionTitle(p, "Mon historique", "Examens, infractions, points et décisions administratives.")
    PulseDL.HistoryList(p, PulseDL.My.history, false)
end

-- ===========================================================================
--  Ouverture
-- ===========================================================================
function PulseDL.OpenSchool(tab)
    if IsValid(PulseDL.SchoolFrame) then PulseDL.SchoolFrame:Remove() end
    local f = PulseDL.CreateTabbedFrame(1180, 760, PulseDL.Config.AddonName, "Auto-école — " .. PulseDL.Config.ServerName, "car")
    PulseDL.SchoolFrame = f
    f:AddTab("home", "Accueil", "home", HomeTab)
    f:AddTab("catalog", "Les permis", "book", CatalogTab)
    f:AddTab("exams", "Mes examens", "flag", ExamsTab)
    f:AddTab("licenses", "Mes permis", "card", MyLicensesTab)
    f:AddTab("history", "Historique", "history", HistoryTab)
    f:SelectTab(f.Tabs[tab] and tab or "home")
end

PulseDL.NetReceive("open_school", function(d)
    PulseDL.OpenSchool(d.tab)
end)

-- Rafraîchissement lorsque de nouvelles données arrivent
hook.Add("PulseDL_DataUpdated", "PulseDL_SchoolRefresh", function(kind)
    local f = PulseDL.SchoolFrame
    if IsValid(f) and not f.closing and (kind == "mydata" or kind == "categories") then
        timer.Create("PulseDL_SchoolRefresh", 0.1, 1, function()
            if IsValid(f) and not f.closing then f:RefreshTab() end
        end)
    end
end)

