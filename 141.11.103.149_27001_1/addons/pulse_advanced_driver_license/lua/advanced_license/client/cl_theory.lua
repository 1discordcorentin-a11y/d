-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_theory.lua
--[[-------------------------------------------------------------------------
    Interface de l'examen théorique
    Le client n'a jamais connaissance des bonnes réponses avant la correction.
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S
local LETTERS = { "A", "B", "C", "D", "E", "F" }

local function ImagePanel(parent, src)
    if not src or src == "" then return nil end
    if string.match(src, "^https?://") then
        local html = vgui.Create("DHTML", parent)
        local safe = string.gsub(src, "[\"'<>]", "")
        html:SetHTML([[<html><body style="margin:0;background:transparent;display:flex;align-items:center;justify-content:center;height:100vh;overflow:hidden">
            <img src="]] .. safe .. [[" style="max-width:100%;max-height:100%;border-radius:8px"></body></html>]])
        html:SetMouseInputEnabled(false)
        return html
    end
    local mat = Material(src, "smooth mips")
    if mat:IsError() then return nil end
    local p = vgui.Create("DPanel", parent)
    p.Paint = function(_, w, h)
        local iw, ih = mat:Width(), mat:Height()
        local sc = math.min(w / math.max(1, iw), h / math.max(1, ih))
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect((w - iw * sc) / 2, (h - ih * sc) / 2, iw * sc, ih * sc)
    end
    return p
end

-- ===========================================================================
--  Questionnaire
-- ===========================================================================
function PulseDL.OpenTheory(d)
    if IsValid(PulseDL.SchoolFrame) then PulseDL.SchoolFrame:Remove() end
    if IsValid(PulseDL.TheoryFrame) then PulseDL.TheoryFrame:Remove() end

    -- Déroulement imposé : une question à la fois, dans l'ordre, sans retour
    -- possible. Chaque question a son propre chronomètre ; une réponse validée
    -- est envoyée immédiatement au serveur et ne peut plus être modifiée.
    local state = {
        token = d.token, questions = d.questions or {}, answers = {}, status = {}, current = 1,
        qStart = CurTime(), qDeadline = CurTime() + 20, qTime = 20, submitted = false, nextAllowed = 0,
    }
    for i = 1, #state.questions do state.answers[i] = {} end

    local f = PulseDL.CreateFrame(1120, 740, "Examen théorique — " .. (d.name or ""), "Réussite à partir de " .. (d.passPercent or 0) .. " % de bonnes réponses", "book")
    f.EscapeCloses = false
    PulseDL.TheoryFrame = f

    local ShowQuestion

    -- Envoie la réponse de la question en cours puis passe à la suivante
    local function Commit(expired)
        if state.submitted or CurTime() < state.nextAllowed then return end
        local i = state.current
        local sel = {}
        if not expired then
            for idx in pairs(state.answers[i]) do sel[#sel + 1] = idx end
            table.sort(sel)
            if #sel == 0 then return end
        end
        state.nextAllowed = CurTime() + 0.35
        state.status[i] = expired and "expired" or "done"
        PulseDL.Request("theory_answer", { token = state.token, index = i, answers = sel, expired = expired == true })
        if expired then
            UI.Sound("error")
            PulseDL.Notify("Temps écoulé : la question " .. i .. " est comptée fausse.", "warning")
        else
            UI.Sound("click")
        end
        if i >= #state.questions then
            -- dernière question : la copie est corrigée par le serveur
            state.submitted = true
            f.CanClose = nil
            f:Close()
        else
            ShowQuestion(i + 1)
        end
    end

    f.CanClose = function()
        if state.submitted then return true end
        PulseDL.Confirm("Abandonner l'examen", "Voulez-vous vraiment abandonner ? L'examen sera compté comme un échec.", "Abandonner", function()
            if state.submitted then return end
            state.submitted = true
            PulseDL.Request("theory_abandon", { token = state.token })
            f.CanClose = nil
            f:Close()
        end, "danger")
        return false
    end

    -- Barre supérieure : progression + chrono
    local top = vgui.Create("DPanel", f)
    top:Dock(TOP)
    top:SetTall(S(84))
    top:DockMargin(S(24), S(16), S(24), 0)
    local function TimerColor(frac)
        return frac < 0.25 and UI.Col("Danger") or (frac < 0.5 and UI.Col("Warning") or UI.Col("Accent"))
    end

    top.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
        local n = #state.questions
        local done = state.current - 1
        draw.SimpleText("Question " .. state.current .. " / " .. n, "PulseDL.22b", S(20), S(16), UI.Col("Text"))
        local q = state.questions[state.current]
        local diff = q and PulseDL.DifficultyNames[tonumber(q.difficulty) or 0]
        draw.SimpleText((diff and diff ~= "Automatique" and ("Question " .. string.lower(diff) .. "  •  ") or "") .. (q and (q.time or state.qTime) or 0) .. " s pour répondre",
            "PulseDL.14", S(20), S(46), UI.Col("TextDim"))
        UI.Bar(S(300), h / 2 - S(4), w - S(300) - S(130), S(8), n > 0 and done / n or 0, UI.Col("Accent"))

        -- chronomètre de la question en cours
        local remain = math.max(0, state.qDeadline - CurTime())
        local frac = remain / math.max(1, state.qTime)
        local col = TimerColor(frac)
        local cx, cy, r = w - S(56), h / 2, S(34)
        if frac < 0.25 and remain > 0 then
            local pulse = math.abs(math.sin(RealTime() * 6))
            UI.Circle(cx, cy, r + S(4) * pulse, UI.Alpha(col, 40 * pulse))
        end
        UI.Arc(cx, cy, r, S(6), 1, Color(255, 255, 255, 15))
        UI.Arc(cx, cy, r, S(6), frac, col)
        draw.SimpleText(math.ceil(remain), "PulseDL.24b", cx, cy - S(4), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("sec", "PulseDL.12", cx, cy + S(14), UI.Col("TextDim"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Pastilles de navigation
    local dots = vgui.Create("DPanel", f)
    dots:Dock(TOP)
    dots:SetTall(S(36))
    dots:DockMargin(S(24), S(10), S(24), 0)
    dots.Paint = nil

    local body = vgui.Create("DPanel", f)
    body:Dock(FILL)
    body:DockMargin(S(24), S(10), S(24), 0)
    body.Paint = nil

    local bottom = vgui.Create("DPanel", f)
    bottom:Dock(BOTTOM)
    bottom:SetTall(S(44))
    bottom:DockMargin(S(24), S(10), S(24), S(20))
    bottom.Paint = nil

    local dotButtons = {}
    dots.PerformLayout = function(_, w, h)
        local n = #dotButtons
        if n == 0 then return end
        local gap = S(6)
        local bw = math.min(S(36), math.floor((w - gap * (n - 1)) / n))
        for i, b in ipairs(dotButtons) do
            b:SetPos((i - 1) * (bw + gap), 0)
            b:SetSize(bw, h)
        end
    end
    -- Pastilles d'avancement (non cliquables : aucun retour en arrière)
    for i = 1, #state.questions do
        local b = vgui.Create("DPanel", dots)
        dotButtons[i] = b
        b.Paint = function(_, w, h)
            local st = state.status[i]
            local col
            if state.current == i and not st then col = UI.Col("Accent")
            elseif st == "done" then col = UI.Alpha(UI.Col("Success"), 150)
            elseif st == "expired" then col = UI.Alpha(UI.Col("Danger"), 150)
            else col = UI.Col("PanelLight") end
            draw.RoundedBox(S(6), 0, 0, w, h, col)
            draw.SimpleText(tostring(i), "PulseDL.14b", w / 2, h / 2, st and Color(255, 255, 255, 170) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    ShowQuestion = function(i)
        state.current = math.Clamp(i, 1, #state.questions)
        body:Clear()
        local q = state.questions[state.current]
        if not q then return end
        state.qTime = math.Clamp(tonumber(q.time) or 20, 5, 300)
        state.qStart = CurTime()
        state.qDeadline = CurTime() + state.qTime

        local card = vgui.Create("DPanel", body)
        card:Dock(FILL)
        card:DockPadding(S(24), S(26), S(24), S(20))
        card:SetAlpha(0)
        card:AlphaTo(255, 0.2)
        card.Paint = function(_, w, h)
            draw.RoundedBox(S(12), 0, 0, w, h, UI.Col("Panel"))
            -- barre de temps qui se vide en haut de la question
            local frac = math.Clamp((state.qDeadline - CurTime()) / state.qTime, 0, 1)
            draw.RoundedBoxEx(S(12), 0, 0, w, S(6), Color(255, 255, 255, 10), true, true, false, false)
            if frac > 0 then
                draw.RoundedBoxEx(S(12), 0, 0, math.max(S(12), w * frac), S(6), TimerColor(frac), true, frac > 0.98, false, false)
            end
        end

        local qText = PulseDL.Label(card, q.text, "PulseDL.24b", UI.Col("Text"), true)
        qText:Dock(TOP)

        if q.multi then
            local hint = vgui.Create("DPanel", card)
            hint:Dock(TOP)
            hint:SetTall(S(30))
            hint:DockMargin(0, S(8), 0, 0)
            hint.Paint = function() UI.Badge("Plusieurs réponses possibles", 0, S(4), UI.Col("Warning"), "PulseDL.13b") end
        end

        local content = vgui.Create("DPanel", card)
        content:Dock(FILL)
        content:DockMargin(0, S(16), 0, 0)
        content.Paint = nil

        local img = ImagePanel(content, q.image)
        if IsValid(img) then
            img:Dock(RIGHT)
            img:SetWide(S(320))
            img:DockMargin(S(16), 0, 0, 0)
        end

        local list = PulseDL.Scroll(content)
        list:Dock(FILL)
        for ai, text in ipairs(q.answers or {}) do
            local a = vgui.Create("DButton", list)
            a:Dock(TOP)
            a:DockMargin(0, 0, S(8), S(10))
            a:SetText("")
            a.hover = 0
            local lines = UI.Wrap(text, "PulseDL.18", S(600))
            a:SetTall(math.max(S(56), #lines * UI.TextHeight("PulseDL.18") + S(26)))
            a.PerformLayout = function(btn, w)
                lines = UI.Wrap(text, "PulseDL.18", w - S(100))
                btn:SetTall(math.max(S(56), #lines * UI.TextHeight("PulseDL.18") + S(26)))
            end
            a.Paint = function(btn, w, h)
                local sel = state.answers[state.current][ai] == true
                btn.hover = Lerp(FrameTime() * 12, btn.hover, btn:IsHovered() and 1 or 0)
                local acc = UI.Col("Accent")
                draw.RoundedBox(S(10), 0, 0, w, h, sel and UI.Alpha(acc, 70) or Color(255, 255, 255, 8 + 10 * btn.hover))
                if sel then draw.RoundedBox(S(10), 0, 0, S(4), h, acc) end
                local bs = S(34)
                local bx, by = S(16), (h - bs) / 2
                if q.multi then
                    draw.RoundedBox(S(6), bx, by, bs, bs, sel and acc or UI.Col("PanelLight"))
                else
                    UI.Circle(bx + bs / 2, by + bs / 2, bs / 2, sel and acc or UI.Col("PanelLight"))
                end
                draw.SimpleText(LETTERS[ai] or "?", "PulseDL.16b", bx + bs / 2, by + bs / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                local lh = UI.TextHeight("PulseDL.18")
                local ty = (h - #lines * lh) / 2
                for li, line in ipairs(lines) do
                    draw.SimpleText(line, "PulseDL.18", S(66), ty + (li - 1) * lh, UI.Col("Text"))
                end
            end
            a.DoClick = function()
                UI.Sound("click")
                local set = state.answers[state.current]
                if q.multi then
                    set[ai] = (not set[ai]) or nil
                else
                    state.answers[state.current] = { [ai] = true }
                end
            end
        end
    end

    -- Boutons du bas : abandon, ou validation de la réponse (définitive)
    local quit = PulseDL.Button(bottom, "Abandonner", "danger", nil, function() f:Close() end)
    quit:Dock(LEFT)
    quit:SetWide(S(150))

    local hint = PulseDL.Label(bottom, "Une réponse validée est définitive : pas de retour en arrière.", "PulseDL.13", UI.Col("TextDim"))
    hint:Dock(LEFT)
    hint:DockMargin(S(16), 0, 0, 0)
    hint:SetWide(S(420))

    local validate = PulseDL.Button(bottom, "Valider la réponse", "success", "check", function() Commit(false) end)
    validate:Dock(RIGHT)
    validate:SetWide(S(260))

    f.OnThink = function()
        if state.submitted then return end
        local isLast = state.current >= #state.questions
        if validate.isLast ~= isLast then
            validate.isLast = isLast
            validate:SetLabel(isLast and "Valider et terminer" or "Valider la réponse")
        end
        validate:SetEnabled(next(state.answers[state.current] or {}) ~= nil)
        if CurTime() >= state.qDeadline then Commit(true) end
    end

    ShowQuestion(1)
end

PulseDL.NetReceive("theory_begin", function(d)
    PulseDL.OpenTheory(d)
end)

-- ===========================================================================
--  Résultats
-- ===========================================================================
function PulseDL.OpenTheoryResult(d)
    if IsValid(PulseDL.TheoryFrame) then PulseDL.TheoryFrame:Remove() end
    local passed = d.passed
    local f = PulseDL.CreateFrame(1000, 720, passed and "Examen réussi !" or "Examen échoué", d.name or "", passed and "check" or "cross")

    local head = vgui.Create("DPanel", f)
    head:Dock(TOP)
    head:SetTall(S(150))
    head:DockMargin(S(24), S(16), S(24), 0)
    local anim = 0
    head.Paint = function(_, w, h)
        anim = math.Approach(anim, 1, FrameTime() * 1.2)
        local col = passed and UI.Col("Success") or UI.Col("Danger")
        draw.RoundedBox(S(12), 0, 0, w, h, UI.Col("Panel"))
        UI.Gradient(0, 0, w, h, UI.Alpha(col, 40), "right")
        local cx, cy, r = S(90), h / 2, S(54)
        UI.Arc(cx, cy, r, S(8), 1, Color(255, 255, 255, 15))
        UI.Arc(cx, cy, r, S(8), (d.percent or 0) / 100 * anim, col)
        draw.SimpleText(math.floor((d.percent or 0) * anim) .. " %", "PulseDL.24b", cx, cy, UI.Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local x = S(180)
        draw.SimpleText(passed and "Félicitations, vous avez réussi l'examen théorique !" or "Vous n'avez pas obtenu le score requis.", "PulseDL.24b", x, S(30), col)
        local sub = string.format("Score : %d / %d bonnes réponses  •  Requis : %d %%", d.score or 0, d.total or 0, d.need or 0)
        if d.timedOut then sub = sub .. "  •  Temps écoulé" end
        if d.abandoned then sub = sub .. "  •  Abandon" end
        draw.SimpleText(sub, "PulseDL.16", x, S(70), UI.Col("Text"))
        local info
        if passed then
            info = d.granted and "Votre permis a été délivré : consultez-le avec /monpermis." or (d.practical and "Prochaine étape : l'examen de conduite." or "")
        else
            info = "Vous pourrez repasser l'examen dans " .. PulseDL.FormatDuration(d.cooldown or 0) .. "."
        end
        draw.SimpleText(info, "PulseDL.16", x, S(100), UI.Col("TextDim"))
    end

    local bar = vgui.Create("DPanel", f)
    bar:Dock(BOTTOM)
    bar:SetTall(S(44))
    bar:DockMargin(S(24), S(10), S(24), S(20))
    bar.Paint = nil
    local close = PulseDL.Button(bar, "Fermer", "ghost", nil, function() f:Close() end)
    close:Dock(RIGHT)
    close:SetWide(S(140))
    if passed and d.practical and not d.granted then
        local go = PulseDL.Button(bar, "Aller à l'examen de conduite", "success", "flag", function()
            f:Close()
            PulseDL.Request("sync_request", {})
            timer.Simple(0.3, function() PulseDL.OpenSchool("exams") end)
        end)
        go:Dock(RIGHT)
        go:DockMargin(0, 0, S(10), 0)
        go:SetWide(S(300))
    end

    local title = PulseDL.SectionTitle(f, "Correction détaillée", "Les explications sont affichées pour chaque erreur.")
    title:DockMargin(S(24), S(16), S(24), S(6))

    local scroll = PulseDL.Scroll(f)
    scroll:Dock(FILL)
    scroll:DockMargin(S(24), 0, S(24), 0)
    for i, q in ipairs(d.details or {}) do
        local givenSet, correctSet = {}, {}
        for _, v in ipairs(q.given or {}) do givenSet[v] = true end
        for _, v in ipairs(q.correct or {}) do correctSet[v] = true end

        local row = vgui.Create("DPanel", scroll)
        row:Dock(TOP)
        row:DockMargin(0, 0, S(8), S(10))
        row:DockPadding(S(18), S(14), S(18), S(14))
        row.Paint = function(_, w, h)
            local col = q.ok and UI.Col("Success") or UI.Col("Danger")
            draw.RoundedBox(S(10), 0, 0, w, h, UI.Col("Panel"))
            draw.RoundedBoxEx(S(10), 0, 0, S(4), h, col, true, false, true, false)
        end
        local qt = PulseDL.Label(row, i .. ". " .. (q.text or ""), "PulseDL.18b", UI.Col("Text"), true)
        qt:Dock(TOP)
        if q.expired and not q.ok then
            local exp = PulseDL.Label(row, "Temps écoulé : aucune réponse validée.", "PulseDL.14b", UI.Col("Warning"), true)
            exp:Dock(TOP)
            exp:DockMargin(S(8), S(4), 0, 0)
        end
        for ai, text in ipairs(q.answers or {}) do
            local isCorrect, isGiven = correctSet[ai], givenSet[ai]
            local col = isCorrect and UI.Col("Success") or (isGiven and UI.Col("Danger") or UI.Col("TextDim"))
            local suffix = ""
            if isCorrect and isGiven then suffix = "   — votre réponse (correcte)"
            elseif isCorrect then suffix = "   — bonne réponse"
            elseif isGiven then suffix = "   — votre réponse (fausse)" end
            local l = PulseDL.Label(row, (LETTERS[ai] or "?") .. ". " .. text .. suffix, isCorrect and "PulseDL.16b" or "PulseDL.16", col, true)
            l:Dock(TOP)
            l:DockMargin(S(8), S(6), 0, 0)
        end
        if not q.ok and q.explanation and q.explanation ~= "" then
            local ex = PulseDL.Label(row, "Explication : " .. q.explanation, "PulseDL.14", UI.Col("Info"), true)
            ex:Dock(TOP)
            ex:DockMargin(0, S(10), 0, 0)
        end
        row:InvalidateLayout(true)
        row:SizeToChildren(false, true)
        row.PerformLayout = function(p)
            p:SizeToChildren(false, true)
            p:SetTall(p:GetTall() + S(14))
        end
    end
end

PulseDL.NetReceive("theory_result", function(d)
    PulseDL.OpenTheoryResult(d)
end)

