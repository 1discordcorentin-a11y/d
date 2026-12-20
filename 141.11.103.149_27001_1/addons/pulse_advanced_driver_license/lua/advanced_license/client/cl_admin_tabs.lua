-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_admin_tabs.lua
--[[-------------------------------------------------------------------------
    Panel d'administration : éditeurs de catégories et de questions
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S
local AS = PulseDL.AdminState

local function GetPath(t, path)
    local cur = t
    for part in string.gmatch(path, "[^%.]+") do
        if not istable(cur) then return nil end
        cur = cur[part]
    end
    return cur
end

local function SetPath(t, path, value)
    local parts = string.Explode(".", path)
    local cur = t
    for i = 1, #parts - 1 do
        cur[parts[i]] = istable(cur[parts[i]]) and cur[parts[i]] or {}
        cur = cur[parts[i]]
    end
    cur[parts[#parts]] = value
end

local function ListPanel(parent)
    local left = PulseDL.Panel(parent, UI.Col("Panel"))
    left:Dock(LEFT)
    left:SetWide(S(320))
    left:DockPadding(S(10), S(10), S(10), S(10))
    return left
end

local function ListButton(parent, title, sub, col, selected, onClick)
    local b = vgui.Create("DButton", parent)
    b:Dock(TOP)
    b:SetTall(S(56))
    b:DockMargin(0, 0, S(6), S(6))
    b:SetText("")
    b.Paint = function(btn, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, selected() and UI.Alpha(UI.Col("Accent"), 70) or (btn:IsHovered() and Color(255, 255, 255, 14) or Color(255, 255, 255, 6)))
        if col then draw.RoundedBoxEx(S(8), 0, 0, S(4), h, col, true, false, true, false) end
        draw.SimpleText(UI.Ellipsis(title, "PulseDL.16b", w - S(24)), "PulseDL.16b", S(14), S(9), UI.Col("Text"))
        draw.SimpleText(UI.Ellipsis(sub, "PulseDL.12", w - S(24)), "PulseDL.12", S(14), S(32), UI.Col("TextDim"))
    end
    b.DoClick = function() UI.Sound("click") onClick() end
    return b
end

-- ===========================================================================
--  CATÉGORIES
-- ===========================================================================
function PulseDL.AdminCategoriesTab(p)
    local left = ListPanel(p)
    local newBtn = PulseDL.Button(left, "Nouvelle catégorie", "success", "plus", function()
        AS.catNew = table.Copy(PulseDL.Config.CategoryTemplate)
        AS.catSel = nil
        PulseDL.AdminFrame:RefreshTab()
    end)
    newBtn:Dock(TOP)
    newBtn:DockMargin(0, 0, 0, S(10))
    local list = PulseDL.Scroll(left)
    list:Dock(FILL)
    for _, c in ipairs(PulseDL.Categories) do
        ListButton(list, c.name, c.id .. "  •  " .. PulseDL.FormatMoney(c.price) .. "  •  " .. (c.enabled and "activé" or "désactivé"), PulseDL.ToColor(c.color),
            function() return AS.catSel == c.id and not AS.catNew end,
            function()
                AS.catSel = c.id
                AS.catNew = nil
                PulseDL.AdminFrame:RefreshTab()
            end)
    end

    local right = vgui.Create("DPanel", p)
    right:Dock(FILL)
    right:DockMargin(S(14), 0, 0, 0)
    right.Paint = nil

    local isNew = AS.catNew ~= nil
    local cat = AS.catNew or (AS.catSel and PulseDL.GetCategory(AS.catSel))
    if not cat then
        PulseDL.EmptyState(right, "Sélectionnez une catégorie ou créez-en une nouvelle.", "card")
        return
    end
    cat = table.Copy(cat)

    local bar = vgui.Create("DPanel", right)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(0, S(10), 0, 0)
    bar.Paint = nil

    local scroll = PulseDL.Scroll(right)
    scroll:Dock(FILL)
    local getters = {}

    local function Section(title)
        local t = PulseDL.SectionTitle(scroll, title)
        t:DockMargin(0, S(14), S(10), S(4))
    end
    local function Row(label, ctrl, help, h)
        local r = PulseDL.FormRow(scroll, label, ctrl, help, h or S(46))
        r:DockMargin(0, 0, S(10), S(6))
        return r
    end
    local function Text(path, label, help, placeholder)
        local e = PulseDL.TextEntry(nil, placeholder or "", GetPath(cat, path))
        Row(label, e, help)
        getters[path] = function() return e:GetValue() end
        return e
    end
    local function Num(path, label, help)
        local e = PulseDL.TextEntry(nil, "", GetPath(cat, path) or 0, true)
        e.FixedWidth = S(180)
        Row(label, e, help)
        getters[path] = function() return tonumber(e:GetValue()) or 0 end
    end
    local function Bool(path, label, help)
        local t = PulseDL.Toggle(nil, GetPath(cat, path) == true)
        Row(label, t, help)
        getters[path] = function() return t:GetValue() end
    end
    local function Picker(path, label, choices, append, help)
        local v = GetPath(cat, path)
        if istable(v) then v = table.concat(v, ", ") end
        local pk = PulseDL.TextWithPicker(v or "", choices, append)
        Row(label, pk, help)
        getters[path] = function()
            if append then return PulseDL.SplitList(pk:GetValue()) end
            return pk:GetValue()
        end
    end

    Section(isNew and "Nouvelle catégorie" or ("Modifier : " .. cat.name))
    if isNew then
        Text("id", "Identifiant unique", "Lettres minuscules, chiffres et _ (ex. taxi)", "ex. taxi")
    else
        local idLbl = PulseDL.Label(nil, cat.id, "PulseDL.16b", UI.Col("Accent"))
        Row("Identifiant", idLbl, "Non modifiable")
        getters.id = function() return cat.id end
    end
    Text("name", "Nom", nil, "Permis B")
    Text("short", "Abréviation", "4 caractères max, affichée sur la carte")
    local desc = PulseDL.TextEntry(nil, "Description", cat.description)
    desc:SetMultiline(true)
    desc:SetTall(S(70))
    Row("Description", desc, nil, S(76))
    getters.description = function() return desc:GetValue() end

    local icon = PulseDL.Combo(nil)
    for _, i in ipairs(PulseDL.Config.Icons) do icon:AddChoice(i, i, i == cat.icon) end
    icon.FixedWidth = S(220)
    Row("Icône", icon)
    getters.icon = function() return icon:GetValue() end

    local colorP = PulseDL.ColorPicker(cat.color)
    colorP.FixedWidth = S(470)
    Row("Couleur", colorP)
    getters.color = function() return colorP:GetValue() or cat.color end

    Num("order", "Ordre d'affichage")
    Bool("enabled", "Catégorie activée", "Visible et passable par les joueurs")

    Section("Tarifs, validité et points")
    Num("price", "Prix d'inscription", "Débité au lancement du code")
    Num("practicalPrice", "Prix de l'examen pratique", "Débité à chaque tentative de conduite")
    Num("renewPrice", "Prix du renouvellement")
    Num("validityDays", "Validité (jours)", "0 = permanent")
    Num("points", "Points du permis", "Nombre initial et maximum")

    Section("Véhicules")
    Picker("vehicle", "Véhicule d'examen", AS.vehicles, false, "Nom GMod, simfphys ou classe d'entité")
    Picker("vehicles", "Véhicules nécessitant ce permis", AS.vehicles, true, "Séparés par des virgules (nom, classe ou modèle)")

    Section("Conditions d'obtention")
    local catChoices = {}
    for _, c in ipairs(PulseDL.Categories) do
        if c.id ~= cat.id then catChoices[#catChoices + 1] = { id = c.id, label = c.name } end
    end
    Picker("requirements.licenses", "Permis requis", catChoices, true, "Identifiants séparés par des virgules")
    Picker("requirements.jobs", "Métiers autorisés", AS.jobs, true, "Vide = tous les métiers")
    Picker("requirements.usergroups", "Grades autorisés", {}, true, "Vide = tout le monde (ex. vip, admin)")

    Section("Examen théorique")
    Bool("theory.enabled", "Examen théorique activé")
    Num("theory.questions", "Nombre de questions")
    Num("theory.passPercent", "Note minimale (%)")
    local tInfo = PulseDL.Label(nil, string.format("%d s / %d s / %d s", PulseDL.Cfg("TheoryTimeEasy") or 15, PulseDL.Cfg("TheoryTimeMedium") or 20, PulseDL.Cfg("TheoryTimeHard") or 30), "PulseDL.14b", UI.Col("Accent"))
    Row("Chrono par question", tInfo, "Simple / moyenne / complexe — réglable dans Paramètres")
    Num("theory.cooldown", "Attente après échec (secondes)")

    Section("Examen pratique")
    Bool("practical.enabled", "Examen pratique activé")
    Num("practical.speedLimit", "Limitation de vitesse (km/h)", "Peut être modifiée par point de passage")
    Num("practical.maxPenalty", "Pénalités maximum", "Au-delà : échec")
    do -- durée en minutes (stockée en secondes), décimales acceptées (ex. 7.5)
        local e = PulseDL.TextEntry(nil, "", math.Round((GetPath(cat, "practical.timeLimit") or 480) / 60, 2), true)
        e.FixedWidth = S(180)
        local global = tonumber(PulseDL.Cfg("PracticalDurationMin")) or 0
        Row("Durée max. de l'examen (minutes)", e, global > 0 and ("Remplacée par le réglage global : " .. global .. " min (Paramètres)") or "Saisie libre, ex. 5, 8, 10, 15")
        getters["practical.timeLimit"] = function()
            local m = tonumber((string.gsub(e:GetValue() or "", ",", "."))) or 8
            return math.floor(math.Clamp(m, 1, 120) * 60)
        end
    end
    Num("practical.cooldown", "Attente après échec (secondes)")
    Num("practical.radius", "Rayon des points de passage")

    local save = PulseDL.Button(bar, isNew and "Créer la catégorie" or "Enregistrer", "success", "check", function()
        local out = table.Copy(cat)
        for path, fn in pairs(getters) do SetPath(out, path, fn()) end
        if isNew and (not out.id or out.id == "") then return PulseDL.Notify("L'identifiant est obligatoire.", "error") end
        PulseDL.Request("admin_cat_save", { cat = out, isNew = isNew })
    end)
    save:Dock(RIGHT)
    save:SetWide(S(240))
    if not isNew then
        local del = PulseDL.Button(bar, "Supprimer", "danger", "trash", function()
            PulseDL.Confirm("Supprimer la catégorie", "Supprimer « " .. cat.name .. " » ? Son parcours sera supprimé et ses questions deviendront communes. Les permis déjà délivrés restent en base.", "Supprimer", function()
                PulseDL.Request("admin_cat_delete", { id = cat.id })
                AS.catSel = nil
            end, "danger")
        end)
        del:Dock(LEFT)
        del:SetWide(S(180))
    end
end

PulseDL.NetReceive("admin_cat_saved", function(d)
    if d.id then
        AS.catSel = d.id
        AS.catNew = nil
    end
    local f = PulseDL.AdminFrame
    if IsValid(f) and f.ActiveTab == "categories" then
        timer.Simple(0.2, function() if IsValid(f) then f:RefreshTab() end end)
    end
end)

-- ===========================================================================
--  QUESTIONS
-- ===========================================================================
local function QuestionEditor(parent, q)
    local isNew = not q.id or q.id == 0
    local bar = vgui.Create("DPanel", parent)
    bar:Dock(BOTTOM)
    bar:SetTall(S(42))
    bar:DockMargin(0, S(10), 0, 0)
    bar.Paint = nil

    local scroll = PulseDL.Scroll(parent)
    scroll:Dock(FILL)

    local t = PulseDL.SectionTitle(scroll, isNew and "Nouvelle question" or ("Question n° " .. q.id))
    t:DockMargin(0, 0, S(10), S(8))

    local catCombo = PulseDL.Combo(nil)
    catCombo:AddChoice("Toutes les catégories", "*", q.category == "*" or not q.category)
    for _, c in ipairs(PulseDL.Categories) do catCombo:AddChoice(c.name, c.id, q.category == c.id) end
    PulseDL.FormRow(scroll, "Catégorie", catCombo):DockMargin(0, 0, S(10), S(8))

    local text = PulseDL.TextEntry(nil, "Énoncé de la question", q.question)
    text:SetMultiline(true)
    text:SetTall(S(80))
    PulseDL.FormRow(scroll, "Énoncé", text, nil, S(86)):DockMargin(0, 0, S(10), S(8))

    local t2 = PulseDL.SectionTitle(scroll, "Réponses", "Cochez la ou les bonnes réponses (plusieurs = question à choix multiples).")
    t2:DockMargin(0, S(10), S(10), S(6))

    local answersHolder = vgui.Create("DPanel", scroll)
    answersHolder:Dock(TOP)
    answersHolder:DockMargin(0, 0, S(10), 0)
    answersHolder.Paint = nil

    local rows = {}
    local correctSet = {}
    for _, ci in ipairs(q.correct or {}) do correctSet[ci] = true end

    local function Relayout()
        answersHolder:SetTall(#rows * S(46))
    end

    local function AddAnswer(value, correct)
        if #rows >= 6 then return PulseDL.Notify("6 réponses maximum.", "error") end
        local row = vgui.Create("DPanel", answersHolder)
        row:Dock(TOP)
        row:SetTall(S(40))
        row:DockMargin(0, 0, 0, S(6))
        row.Paint = nil
        local tg = PulseDL.Toggle(row, correct == true)
        tg:Dock(LEFT)
        tg:DockMargin(0, S(8), S(10), S(8))
        local del = PulseDL.Button(row, "", "danger", "trash", nil)
        del:Dock(RIGHT)
        del:SetWide(S(40))
        del:DockMargin(S(8), 0, 0, 0)
        local e = PulseDL.TextEntry(row, "Texte de la réponse", value)
        e:Dock(FILL)
        local entry = { row = row, toggle = tg, entry = e }
        rows[#rows + 1] = entry
        del.DoClick = function()
            if #rows <= 2 then return PulseDL.Notify("2 réponses minimum.", "error") end
            for i, r in ipairs(rows) do
                if r == entry then table.remove(rows, i) break end
            end
            row:Remove()
            Relayout()
        end
        Relayout()
    end

    for i, a in ipairs(q.answers or {}) do AddAnswer(a, correctSet[i]) end
    while #rows < 2 do AddAnswer("", #rows == 0) end

    local addBtn = PulseDL.Button(scroll, "Ajouter une réponse", "ghost", "plus", function() AddAnswer("", false) end)
    addBtn:Dock(TOP)
    addBtn:DockMargin(0, S(4), S(10), S(10))

    local expl = PulseDL.TextEntry(nil, "Affichée au candidat en cas d'erreur", q.explanation)
    expl:SetMultiline(true)
    expl:SetTall(S(70))
    PulseDL.FormRow(scroll, "Explication", expl, nil, S(76)):DockMargin(0, 0, S(10), S(8))

    local img = PulseDL.TextEntry(nil, "URL https://... ou chemin de material (facultatif)", q.image)
    PulseDL.FormRow(scroll, "Image illustrative", img, "Facultatif"):DockMargin(0, 0, S(10), S(8))

    local diffCombo = PulseDL.Combo(nil)
    local curDiff = tonumber(q.difficulty) or 0
    local auto = PulseDL.EstimateDifficulty(q)
    diffCombo:AddChoice("Automatique (actuellement : " .. string.lower(PulseDL.DifficultyNames[auto]) .. ")", 0, curDiff == 0)
    local keys = { "TheoryTimeEasy", "TheoryTimeMedium", "TheoryTimeHard" }
    for lvl = 1, 3 do
        diffCombo:AddChoice(PulseDL.DifficultyNames[lvl] .. " — " .. (PulseDL.Cfg(keys[lvl]) or 0) .. " s", lvl, curDiff == lvl)
    end
    diffCombo.FixedWidth = S(360)
    PulseDL.FormRow(scroll, "Difficulté", diffCombo, "Fixe le temps de réponse"):DockMargin(0, 0, S(10), S(8))

    local save = PulseDL.Button(bar, isNew and "Créer la question" or "Enregistrer", "success", "check", function()
        local answers, correct = {}, {}
        for _, r in ipairs(rows) do
            local v = string.Trim(r.entry:GetValue() or "")
            if v ~= "" then
                answers[#answers + 1] = v
                if r.toggle:GetValue() then correct[#correct + 1] = #answers end
            end
        end
        if string.Trim(text:GetValue() or "") == "" then return PulseDL.Notify("L'énoncé est obligatoire.", "error") end
        if #answers < 2 then return PulseDL.Notify("Il faut au moins 2 réponses remplies.", "error") end
        if #correct == 0 then return PulseDL.Notify("Cochez au moins une bonne réponse.", "error") end
        PulseDL.Request("admin_q_save", { q = {
            id = q.id or 0, category = catCombo:GetValue() or "*", question = text:GetValue(),
            answers = answers, correct = correct, explanation = expl:GetValue(), image = img:GetValue(),
            difficulty = tonumber(diffCombo:GetValue()) or 0,
        } })
        AS.qNew = nil
    end)
    save:Dock(RIGHT)
    save:SetWide(S(240))
    if not isNew then
        local del = PulseDL.Button(bar, "Supprimer", "danger", "trash", function()
            PulseDL.Confirm("Supprimer la question", "Supprimer définitivement cette question ?", "Supprimer", function()
                PulseDL.Request("admin_q_delete", { id = q.id })
                AS.qSel = nil
            end, "danger")
        end)
        del:Dock(LEFT)
        del:SetWide(S(180))
    end
end

function PulseDL.AdminQuestionsTab(p)
    if not AS.questions then
        PulseDL.EmptyState(p, "Chargement des questions...", "book")
        PulseDL.Request("admin_questions", {})
        return
    end
    local left = ListPanel(p)
    left:SetWide(S(380))

    local newBtn = PulseDL.Button(left, "Nouvelle question", "success", "plus", function()
        AS.qNew = { id = 0, category = (AS.qFilter and AS.qFilter ~= "") and AS.qFilter or "*", question = "", answers = { "", "" }, correct = { 1 }, explanation = "", image = "" }
        AS.qSel = nil
        PulseDL.AdminFrame:RefreshTab()
    end)
    newBtn:Dock(TOP)

    local filter = PulseDL.Combo(left, "Filtrer par catégorie")
    filter:Dock(TOP)
    filter:DockMargin(0, S(8), 0, 0)
    filter:AddChoice("Toutes les questions", "", (AS.qFilter or "") == "")
    filter:AddChoice("Communes (*)", "*", AS.qFilter == "*")
    for _, c in ipairs(PulseDL.Categories) do filter:AddChoice(c.name, c.id, AS.qFilter == c.id) end

    local search = PulseDL.TextEntry(left, "Rechercher dans les énoncés...", AS.qSearch)
    search:Dock(TOP)
    search:DockMargin(0, S(8), 0, 0)

    local countLbl = vgui.Create("DPanel", left)
    countLbl:Dock(TOP)
    countLbl:SetTall(S(26))
    countLbl:DockMargin(0, S(6), 0, 0)

    local list = PulseDL.Scroll(left)
    list:Dock(FILL)
    list:DockMargin(0, S(4), 0, 0)

    local shown = 0
    local function Fill()
        list:Clear()
        shown = 0
        local q = string.lower(AS.qSearch or "")
        for _, item in ipairs(AS.questions) do
            local okCat = (AS.qFilter or "") == "" or item.category == AS.qFilter
            local okSearch = q == "" or string.find(string.lower(item.question), q, 1, true)
            if okCat and okSearch then
                shown = shown + 1
                local catName = item.category == "*" and "Toutes catégories" or PulseDL.CategoryName(item.category)
                ListButton(list, item.question, catName .. "  •  " .. #item.answers .. " réponses" .. (#item.correct > 1 and "  •  choix multiple" or ""),
                    item.category == "*" and UI.Col("TextDim") or PulseDL.CategoryColor(item.category),
                    function() return AS.qSel == item.id and not AS.qNew end,
                    function()
                        AS.qSel = item.id
                        AS.qNew = nil
                        PulseDL.AdminFrame:RefreshTab()
                    end)
            end
        end
    end
    countLbl.Paint = function(_, w, h)
        draw.SimpleText(shown .. " question(s) affichée(s) sur " .. #AS.questions, "PulseDL.13", 0, h / 2, UI.Col("TextDim"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    filter.OnSelect = function(_, v) AS.qFilter = v Fill() end
    search.OnChange = function() AS.qSearch = search:GetValue() Fill() end
    Fill()

    local right = vgui.Create("DPanel", p)
    right:Dock(FILL)
    right:DockMargin(S(14), 0, 0, 0)
    right.Paint = nil

    local current = AS.qNew
    if not current and AS.qSel then
        for _, item in ipairs(AS.questions) do
            if item.id == AS.qSel then current = item break end
        end
    end
    if not current then
        PulseDL.EmptyState(right, "Sélectionnez une question ou créez-en une nouvelle.", "book")
        return
    end
    QuestionEditor(right, table.Copy(current))
end

PulseDL.NetReceive("admin_questions", function(d)
    AS.questions = d.list or {}
    hook.Run("PulseDL_DataUpdated", "questions")
end)

