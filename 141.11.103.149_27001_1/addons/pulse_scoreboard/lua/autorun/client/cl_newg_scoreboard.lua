-- oink.industries
-- lua source: addons/pulse_scoreboard/lua/autorun/client/cl_newg_scoreboard.lua
--[[---------------------------------------------------------
    PULSE - Scoreboard (TAB) DarkRP - Noir & blanc + accent bleu sobre
    Dépendances : DarkRP + SAM (pour les boutons admin)
    Emplacement : garrysmod/addons/newg_scoreboard/lua/autorun/client/cl_newg_scoreboard.lua

    - Maintiens TAB pour afficher la liste, relâche pour fermer.
    - Recherche : maintiens TAB, clique dans la barre, puis écris.
      Le scoreboard reste alors ouvert (même si tu relâches TAB).
      Ferme avec Échap, la croix, ou en rappuyant sur TAB.
-----------------------------------------------------------]]

if not CLIENT then return end

NEWG_SB = NEWG_SB or {}
NEWG_SB.Filter = NEWG_SB.Filter or ""

---------------------------------------------------------
-- CONFIG
---------------------------------------------------------
local CFG
CFG = {
    ServerName = "PULSE",
    Subtitle   = "Liste des joueurs connectés",
    Slogan     = "Votre histoire commence ici.",
    Welcome    = "Bonne session de jeu",
    Currency   = "€",

    Radius     = 14,

    CanUseAdmin = function(ply)
        if not IsValid(ply) then return false end
        if ply:IsAdmin() or ply:IsSuperAdmin() then return true end
        return CFG and CFG.StaffRanks and CFG.StaffRanks[string.lower(ply:GetUserGroup() or "")] ~= nil
    end,

    -- Grades ayant accès au panneau staff (nom affiché dans le détail)
    StaffRanks = {
        helper     = "Helper",
        modojnr    = "Modérateur Junior",
        modo       = "Modérateur",
        modosnr    = "Modérateur Sénior",
        chefmodo   = "Chef Modérateur",
        admin      = "Administrateur",
        adminsnr   = "Administrateur Senior",
        respstaff  = "Responsable",
        directeur  = "Directeur Serveur",
        cofonda    = "Co-Fondateur",
        superadmin = "Fondateur",
    },

    Commands = {
        ["goto"]   = function(t) RunConsoleCommand("sam", "goto", t) end,
        bring      = function(t) RunConsoleCommand("sam", "bring", t) end,
        ["return"] = function(t) RunConsoleCommand("sam", "return", t) end,
        freeze     = function(t) RunConsoleCommand("sam", "freeze", t) end,
        unfreeze   = function(t) RunConsoleCommand("sam", "unfreeze", t) end,
        spectate   = function(nick) RunConsoleCommand("say", "!spectate '" .. nick .. "'") end,
        gag        = function(t) RunConsoleCommand("sam", "gag", t) end,
    },
}

---------------------------------------------------------
-- COULEURS
---------------------------------------------------------
local COL_BG        = Color(10, 10, 11)
local COL_BORDER    = Color(44, 44, 48)
local COL_PANEL     = Color(21, 21, 23)
local COL_LINE      = Color(34, 34, 38)
local COL_TEXT      = Color(255, 255, 255)
local COL_DIM       = Color(158, 158, 166)
local COL_FAINT     = Color(100, 100, 108)
local COL_BLACK     = Color(10, 10, 11)

-- Lignes joueurs : plus claires que le fond, en alternance légère
local COL_ROW_A     = Color(26, 26, 30)
local COL_ROW_B     = Color(31, 31, 36)
local COL_ROW_EDGE  = Color(48, 48, 54)
local COL_ROW_HOV   = Color(42, 42, 48)
local COL_ROW_SEL   = Color(46, 46, 54)

local COL_ACCENT    = Color(92, 140, 255)   -- bleu doux
local COL_GOOD      = Color(110, 200, 150)  -- vert discret
local COL_WARN      = Color(230, 180, 85)   -- ambre discret
local COL_BAD       = Color(235, 105, 105)  -- rouge discret

---------------------------------------------------------
-- FONTS
---------------------------------------------------------
surface.CreateFont("NEWG_SB_Title",  { font = "Roboto", size = 36, weight = 800, extended = true })
surface.CreateFont("NEWG_SB_Sub",    { font = "Roboto", size = 17, weight = 400, extended = true })
surface.CreateFont("NEWG_SB_FSub",   { font = "Roboto", size = 16, weight = 400, extended = true })
surface.CreateFont("NEWG_SB_Head",   { font = "Roboto", size = 13, weight = 600, extended = true })
surface.CreateFont("NEWG_SB_Tab",    { font = "Roboto", size = 17, weight = 600, extended = true })
surface.CreateFont("NEWG_SB_Row",    { font = "Roboto", size = 19, weight = 500, extended = true })
surface.CreateFont("NEWG_SB_Small",  { font = "Roboto", size = 15, weight = 500, extended = true })

---------------------------------------------------------
-- HELPERS
---------------------------------------------------------
local function FormatMoney(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(n))
    s = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return (n < 0 and "-" or "") .. s .. " " .. CFG.Currency
end

local function GetGroup(ply)
    return string.lower(ply:GetUserGroup() or "")
end

local function DrawPing(x, y, ping)
    local bars = ping < 60 and 4 or ping < 100 and 3 or ping < 150 and 2 or 1
    local col  = bars >= 3 and COL_GOOD or (bars == 2 and COL_WARN or COL_BAD)
    for i = 1, 4 do
        local h = 4 + i * 3
        if i <= bars then
            surface.SetDrawColor(col.r, col.g, col.b, 235)
        else
            surface.SetDrawColor(62, 62, 68)
        end
        surface.DrawRect(x + (i - 1) * 5, y + 16 - h, 4, h)
    end
    draw.SimpleText(ping .. " ms", "NEWG_SB_Small", x + 28, y + 8, COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- Recherche : tous les mots saisis doivent apparaître dans le nom (ordre libre)
local function MatchesFilter(nick, filter)
    filter = string.Trim(string.lower(filter or ""))
    if filter == "" then return true end
    nick = string.lower(nick)
    for word in string.gmatch(filter, "%S+") do
        if not string.find(nick, word, 1, true) then return false end
    end
    return true
end

-- Layout
local COLS = { money = 0.58, ping = 0.82 }
local HEADER_H, FOOTER_H = 96, 54
local LIST_PAD = 24
local NAME_X = 16
local SEARCH_Y, SEARCH_H = HEADER_H + 16, 42
local COL_Y = SEARCH_Y + SEARCH_H + 16
local LIST_Y = COL_Y + 28
local ROW_H, DETAIL_H = 48, 132

local CloseScoreboard

---------------------------------------------------------
-- PANNEAU ADMIN (sous un joueur)
---------------------------------------------------------
local function BuildDetail(parent, ply)
    local pnl = vgui.Create("DPanel", parent)
    pnl:Dock(TOP)
    pnl:SetTall(DETAIL_H)
    pnl:DockMargin(0, 3, 0, 0)
    pnl.Btns = {}
    pnl.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, COL_ROW_EDGE)
        draw.RoundedBox(9, 1, 1, w - 2, h - 2, COL_PANEL)
    end

    local sid   = ply:SteamID()
    local sid64 = ply:SteamID64() or "?"
    local group = CFG.StaffRanks[GetGroup(ply)] or ply:GetUserGroup()

    -- 2e valeur = true -> clic pour copier
    local tags = {
        { ply:Nick(), false },
        { group,      false },
        { sid,        true  },
        { sid64,      true  },
    }

    local ty = 10
    for _, tg in ipairs(tags) do
        local text, copyable = tg[1], tg[2]

        surface.SetFont("NEWG_SB_Small")
        local tw = surface.GetTextSize(text)
        local cw = surface.GetTextSize("Copié !")
        tw = math.max(tw, copyable and cw or 0)

        local tag = vgui.Create("DButton", pnl)
        tag:SetText("")
        tag:SetPos(14, ty)
        tag:SetSize(tw + 28, 22)
        tag.Hover = 0
        tag.CopiedUntil = 0

        if copyable then
            tag:SetCursor("hand")
            tag:SetTooltip("Cliquer pour copier")
            tag.DoClick = function(s)
                SetClipboardText(text)
                s.CopiedUntil = CurTime() + 1.5
                surface.PlaySound("buttons/button14.wav")
            end
        else
            tag:SetCursor("arrow")
        end

        tag.Paint = function(s, w, h)
            s.Hover = Lerp(FrameTime() * 12, s.Hover, (copyable and s:IsHovered()) and 1 or 0)
            local copied = s.CopiedUntil > CurTime()

            if copied then
                draw.RoundedBox(6, 0, 0, w, h, COL_ACCENT)
            else
                draw.RoundedBox(6, 0, 0, w, h, Color(40 + s.Hover * 20, 40 + s.Hover * 20, 44 + s.Hover * 20))
            end

            draw.SimpleText(copied and "Copié !" or text, "NEWG_SB_Small", w / 2, h / 2,
                copied and COL_TEXT or COL_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        ty = ty + 28
    end

    local target = "" .. sid
    local C = CFG.Commands

    local buttons = {
        { "Geler",            function() C.freeze(target) end },
        { "Dégeler",          function() C.unfreeze(target) end },
        { "Spectate",         function() C.spectate(ply:Nick()) end },

        { "Aller",            function() C["goto"](target) end },
        { "Amener",           function() C.bring(target) end },
        { "Retourner",        function() C["return"](target) end },

        { "Couper la voix",   function() C.gag(target) end },
        { "Ouvrir le profil", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. sid64) end },
        { "Copier le profil", function() SetClipboardText("https://steamcommunity.com/profiles/" .. sid64) end },
    }

    for _, b in ipairs(buttons) do
        local label, action = b[1], b[2]

        local btn = vgui.Create("DButton", pnl)
        btn:SetText("")
        btn:SetCursor("hand")
        btn.Hover = 0

        btn.Paint = function(s, w, h)
            s.Hover = Lerp(FrameTime() * 14, s.Hover, s:IsHovered() and 1 or 0)
            local hv = s.Hover
            local down = s:IsDown()

            draw.RoundedBox(8, 0, 0, w, h, Color(
                Lerp(hv, 60, COL_ACCENT.r), Lerp(hv, 60, COL_ACCENT.g), Lerp(hv, 66, COL_ACCENT.b)))

            local bg
            if down then
                bg = Color(66, 105, 205)
            else
                bg = Color(Lerp(hv, 26, COL_ACCENT.r), Lerp(hv, 26, COL_ACCENT.g), Lerp(hv, 29, COL_ACCENT.b))
            end
            draw.RoundedBox(7, 1, 1, w - 2, h - 2, bg)

            local tc = Lerp(hv, 215, 255)
            draw.SimpleText(label, "NEWG_SB_Small", w / 2, h / 2,
                Color(tc, tc, tc), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            surface.PlaySound("buttons/button14.wav")
            action()
        end
        pnl.Btns[#pnl.Btns + 1] = btn
    end

    pnl.PerformLayout = function(s, w, h)
        local startX = math.max(w * 0.36, 300)
        local cols, rows = 3, 3
        local gap = 6
        local bw = (w - startX - 10 - gap * (cols - 1)) / cols
        local bh = (h - 20 - gap * (rows - 1)) / rows

        for i, btn in ipairs(s.Btns) do
            local cx = (i - 1) % cols
            local cy = math.floor((i - 1) / cols)
            btn:SetPos(startX + cx * (bw + gap), 10 + cy * (bh + gap))
            btn:SetSize(bw, bh)
        end
    end

    return pnl
end

---------------------------------------------------------
-- LIGNE JOUEUR
---------------------------------------------------------
local function BuildRow(parent, ply, index, onToggle)
    local sid      = ply:SteamID()
    local canAdmin = CFG.CanUseAdmin(LocalPlayer())
    local base     = (index % 2 == 1) and COL_ROW_A or COL_ROW_B

    local cont = vgui.Create("DPanel", parent)
    cont:Dock(TOP)
    cont:DockMargin(0, 0, 0, 5)
    cont:SetTall(ROW_H)
    cont.Paint = function() end

    local row = vgui.Create("DButton", cont)
    row:SetText("")
    row:Dock(TOP)
    row:SetTall(ROW_H)
    row.Hover = 0

    row.Paint = function(s, w, h)
        if not IsValid(ply) then return end

        s.Hover = Lerp(FrameTime() * 12, s.Hover, s:IsHovered() and 1 or 0)
        local open = NEWG_SB.Expanded == sid

        local c = open and COL_ROW_SEL or base
        local r = Lerp(s.Hover, c.r, COL_ROW_HOV.r)
        local g = Lerp(s.Hover, c.g, COL_ROW_HOV.g)
        local b = Lerp(s.Hover, c.b, COL_ROW_HOV.b)

        -- fine bordure + fond : la ligne ressort du fond noir
        draw.RoundedBox(10, 0, 0, w, h, COL_ROW_EDGE)
        draw.RoundedBox(9, 1, 1, w - 2, h - 2, Color(r, g, b))

        if open then
            draw.RoundedBox(2, 0, 10, 3, h - 20, COL_ACCENT)
        end

        local nick = ply:Nick()
        draw.SimpleText(nick, "NEWG_SB_Row", NAME_X, h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local money = ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
        draw.SimpleText(FormatMoney(money), "NEWG_SB_Row", w * COLS.money, h / 2, COL_GOOD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        DrawPing(w * COLS.ping, h / 2 - 8, ply:Ping())

        -- Chevron (staff)
        if canAdmin then
            if open then
                surface.SetDrawColor(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 255)
            else
                surface.SetDrawColor(COL_FAINT.r + s.Hover * 80, COL_FAINT.g + s.Hover * 80, COL_FAINT.b + s.Hover * 80)
            end
            local cx, cy = w - 22, h / 2
            if open then
                surface.DrawLine(cx - 4, cy + 2, cx, cy - 2)
                surface.DrawLine(cx, cy - 2, cx + 4, cy + 2)
            else
                surface.DrawLine(cx - 4, cy - 2, cx, cy + 2)
                surface.DrawLine(cx, cy + 2, cx + 4, cy - 2)
            end
        end
    end

    row.DoClick = function()
        if not canAdmin then return end
        NEWG_SB.Expanded = (NEWG_SB.Expanded ~= sid) and sid or nil
        onToggle()
    end

    if canAdmin and NEWG_SB.Expanded == sid then
        cont.Detail = BuildDetail(cont, ply)
        cont:SetTall(ROW_H + DETAIL_H + 3)
    end

    return cont
end

---------------------------------------------------------
-- LISTE (recherche + tri A→Z)
---------------------------------------------------------
local function BuildList(scroll)
    if not IsValid(scroll) then return end

    local oldScroll = scroll:GetVBar():GetScroll()
    scroll:Clear()

    local plys = {}
    for _, p in ipairs(player.GetAll()) do
        if MatchesFilter(p:Nick(), NEWG_SB.Filter) then
            plys[#plys + 1] = p
        end
    end

    table.sort(plys, function(a, b)
        return string.lower(a:Nick()) < string.lower(b:Nick())
    end)

    local function toggle()
        BuildList(scroll)
    end

    for i, ply in ipairs(plys) do
        BuildRow(scroll, ply, i, toggle)
    end

    if #plys == 0 then
        local empty = vgui.Create("DPanel", scroll)
        empty:Dock(TOP)
        empty:SetTall(90)
        empty.Paint = function(_, w, h)
            draw.SimpleText("Aucun joueur trouvé", "NEWG_SB_Row", w / 2, h / 2, COL_FAINT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    timer.Simple(0, function()
        if IsValid(scroll) then scroll:GetVBar():SetScroll(oldScroll) end
    end)
end

local function Signature()
    local t = {}
    for _, p in ipairs(player.GetAll()) do
        t[#t + 1] = p:SteamID() .. ":" .. p:Nick() .. ":" .. p:GetUserGroup()
    end
    table.sort(t)
    return table.concat(t, "|")
end

---------------------------------------------------------
-- PEINTURE : EN-TÊTE / COLONNES / PIED
---------------------------------------------------------
local function PaintHeader(pw)
    draw.SimpleText(CFG.ServerName, "NEWG_SB_Title", LIST_PAD, 38, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(CFG.Subtitle, "NEWG_SB_Sub", LIST_PAD + 1, 68, COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local rx = pw - LIST_PAD - 34 - 20
    draw.SimpleText(#player.GetAll() .. " / " .. game.MaxPlayers(), "NEWG_SB_Tab", rx, 38, COL_ACCENT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("joueurs en ligne", "NEWG_SB_Small", rx, 60, COL_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(1, HEADER_H, pw - 2, 1)

    surface.SetDrawColor(COL_ACCENT)
    surface.DrawRect(LIST_PAD, HEADER_H, 48, 2)
end

local function PaintColumnBar(pw)
    local inner = pw - LIST_PAD * 2
    local cy = COL_Y + 10

    draw.SimpleText("NOM PRÉNOM", "NEWG_SB_Head", LIST_PAD + NAME_X, cy, COL_FAINT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("ARGENT", "NEWG_SB_Head", LIST_PAD + inner * COLS.money, cy, COL_FAINT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("PING", "NEWG_SB_Head", LIST_PAD + inner * COLS.ping, cy, COL_FAINT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(LIST_PAD, COL_Y + 22, inner, 1)
end

local function PaintFooter(pw, ph, locked)
    local y = ph - FOOTER_H

    surface.SetDrawColor(COL_LINE)
    surface.DrawRect(1, y, pw - 2, 1)

    draw.SimpleText(CFG.Slogan, "NEWG_SB_FSub", LIST_PAD, y + FOOTER_H / 2, COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    draw.SimpleText(locked and "Échap ou ✕ pour fermer" or CFG.Welcome, "NEWG_SB_FSub",
        pw - LIST_PAD, y + FOOTER_H / 2, locked and COL_ACCENT or COL_FAINT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

---------------------------------------------------------
-- BARRE DE RECHERCHE (saisie gérée à la main : ne dépend plus d'un DTextEntry)
---------------------------------------------------------
-- Le clavier n'est capturé que pendant la saisie : le reste du temps tu peux
-- te déplacer (ZQSD) normalement avec le scoreboard ouvert.
local function SetTyping(frame, on)
    if not IsValid(frame) then return end
    frame.Typing = on
    if on then frame.NeedKeyInit = true end
    frame:SetKeyboardInputEnabled(on)
end

local function BuildSearch(frame, scroll)
    local box = vgui.Create("DPanel", frame)
    box:SetPos(LIST_PAD, SEARCH_Y)
    box:SetSize(frame:GetWide() - LIST_PAD * 2, SEARCH_H)
    box:SetCursor("beam")
    box.Focus = 0
    frame.SearchBox = box

    -- Clic dans la barre : on verrouille l'ouverture (on peut relâcher TAB)
    box.OnMousePressed = function()
        frame.Locked = true
        SetTyping(frame, true)
    end

    -- Bouton effacer
    local clear = vgui.Create("DButton", box)
    clear:SetText("")
    clear:SetSize(26, 26)
    clear:SetCursor("hand")
    clear.Hover = 0
    clear.Paint = function(s, w, h)
        if (NEWG_SB.Filter or "") == "" then return end
        s.Hover = Lerp(FrameTime() * 12, s.Hover, s:IsHovered() and 1 or 0)
        draw.RoundedBox(h / 2, 0, 0, w, h, Color(40 + s.Hover * 40, 40 + s.Hover * 40, 44 + s.Hover * 40))
        surface.SetDrawColor(255, 255, 255, 220)
        surface.DrawLine(9, 9, w - 9, h - 9)
        surface.DrawLine(w - 9, 9, 9, h - 9)
    end
    clear.DoClick = function()
        if (NEWG_SB.Filter or "") == "" then return end
        NEWG_SB.Filter = ""
        frame.Locked = true
        SetTyping(frame, true)
        BuildList(scroll)
    end

    box.PerformLayout = function(s, w, h)
        clear:SetPos(w - 36, (h - 26) / 2)
    end

    box.Paint = function(s, w, h)
        local f = frame.Typing and 1 or 0
        s.Focus = Lerp(FrameTime() * 12, s.Focus, f)
        f = s.Focus

        draw.RoundedBox(11, 0, 0, w, h, Color(
            Lerp(f, 44, COL_ACCENT.r), Lerp(f, 44, COL_ACCENT.g), Lerp(f, 48, COL_ACCENT.b)))
        draw.RoundedBox(10, 1, 1, w - 2, h - 2, COL_PANEL)

        -- Texte saisi
        local txt   = NEWG_SB.Filter or ""
        local avail = w - 44 - 44
        local caretX = 44

        if txt == "" then
            draw.SimpleText("Cliquer ici pour rechercher un nom ou un prénom…", "NEWG_SB_Row", 44, h / 2, COL_FAINT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            surface.SetFont("NEWG_SB_Row")
            local tw = surface.GetTextSize(txt)
            local x = 44 - math.max(0, tw + 6 - avail)
            draw.SimpleText(txt, "NEWG_SB_Row", x, h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            caretX = x + tw + 2
        end

        -- Curseur clignotant
        if frame.Typing and math.floor(CurTime() * 2) % 2 == 0 then
            surface.SetDrawColor(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 255)
            surface.DrawRect(caretX, h / 2 - 9, 2, 18)
        end

        -- Loupe
        local cx, cy = 23, h / 2 - 1
        local lr, lg, lb = Lerp(f, 120, COL_ACCENT.r), Lerp(f, 120, COL_ACCENT.g), Lerp(f, 120, COL_ACCENT.b)
        surface.DrawCircle(cx, cy, 6, lr, lg, lb, 255)
        surface.SetDrawColor(lr, lg, lb, 255)
        surface.DrawLine(cx + 4, cy + 5, cx + 10, cy + 11)
        surface.DrawLine(cx + 5, cy + 4, cx + 11, cy + 10)
    end

    return box
end

---------------------------------------------------------
-- SAISIE CLAVIER (lecture directe des touches, fonctionne sur AZERTY)
---------------------------------------------------------
local LAST_KEY = 106

local function InitKeys(frame)
    frame.KeyPrev = {}
    frame.KeyRep  = {}
    for code = 1, LAST_KEY do
        frame.KeyPrev[code] = input.IsKeyDown(code)
    end
end

local function PollTyping(frame, scroll)
    local now = CurTime()
    local changed = false

    for code = 1, LAST_KEY do
        local down = input.IsKeyDown(code)
        local was  = frame.KeyPrev[code]
        local fire = false

        if down and not was then
            fire = true
            frame.KeyRep[code] = now + 0.4
        elseif down and was and code == KEY_BACKSPACE and now >= (frame.KeyRep[code] or 0) then
            fire = true
            frame.KeyRep[code] = now + 0.04
        end

        frame.KeyPrev[code] = down

        if fire then
            local f = NEWG_SB.Filter or ""

            if code == KEY_BACKSPACE then
                frame.Locked = true
                if f ~= "" then
                    local off = utf8.offset(f, -1)
                    NEWG_SB.Filter = off and string.sub(f, 1, off - 1) or ""
                    changed = true
                end
            elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
                SetTyping(frame, false)
            elseif code == KEY_SPACE then
                if f ~= "" and string.sub(f, -1) ~= " " then
                    frame.Locked = true
                    NEWG_SB.Filter = f .. " "
                    changed = true
                end
            else
                local name = input.GetKeyName(code)
                if name and utf8.len(name) == 1 then
                    frame.Locked = true
                    NEWG_SB.Filter = f .. string.lower(name)
                    changed = true
                end
            end
        end
    end

    if changed then BuildList(scroll) end
end

---------------------------------------------------------
-- FENÊTRE PRINCIPALE
---------------------------------------------------------
local function OpenScoreboard()
    if IsValid(NEWG_SB.Frame) then NEWG_SB.Frame:Remove() end

    local w = math.min(ScrW() * 0.68, 1240)
    local h = math.min(ScrH() * 0.90, 1060)
    local R = CFG.Radius

    local frame = vgui.Create("DPanel")
    frame:SetSize(w, h)
    frame:Center()
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.12, 0)
    frame:MakePopup()
    -- Clavier libre (déplacements ZQSD OK) ; il n'est capturé que pendant la
    -- saisie dans la recherche. La fermeture au relâchement de TAB est gérée plus bas.
    frame:SetKeyboardInputEnabled(false)
    frame.Locked  = false
    frame.Typing  = false
    frame.TabWas  = true  -- TAB est déjà enfoncé à l'ouverture
    frame.EscWas  = input.IsKeyDown(KEY_ESCAPE)
    NEWG_SB.Frame = frame

    frame.Paint = function(s, pw, ph)
        draw.RoundedBox(R, 0, 0, pw, ph, COL_BORDER)
        draw.RoundedBox(R - 1, 1, 1, pw - 2, ph - 2, COL_BG)

        PaintHeader(pw)
        PaintColumnBar(pw)
        PaintFooter(pw, ph, s.Locked)
    end

    -- Liste
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(LIST_PAD, LIST_Y)
    scroll:SetSize(w - LIST_PAD * 2, h - LIST_Y - FOOTER_H - 8)

    local bar = scroll:GetVBar()
    bar:SetWide(5)
    bar.Paint         = function() end
    bar.btnUp.Paint   = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(_, bw, bh) draw.RoundedBox(2, 0, 0, bw, bh, Color(255, 255, 255, 70)) end

    -- Bouton fermer
    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetCursor("hand")
    close:SetSize(34, 34)
    close:SetPos(w - LIST_PAD - 34, (HEADER_H - 34) / 2)
    close.Hover = 0
    close.Paint = function(s, bw, bh)
        s.Hover = Lerp(FrameTime() * 12, s.Hover, s:IsHovered() and 1 or 0)
        local hv = s.Hover
        draw.RoundedBox(9, 0, 0, bw, bh, COL_BORDER)
        draw.RoundedBox(8, 1, 1, bw - 2, bh - 2, Color(
            Lerp(hv, 21, COL_BAD.r), Lerp(hv, 21, COL_BAD.g), Lerp(hv, 23, COL_BAD.b)))
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawLine(12, 12, bw - 12, bh - 12)
        surface.DrawLine(bw - 12, 12, 12, bh - 12)
    end
    close.DoClick = function() CloseScoreboard() end

    BuildSearch(frame, scroll)
    BuildList(scroll)
    InitKeys(frame)

    local sig = Signature()
    frame.Think = function(s)
        local tab = input.IsKeyDown(KEY_TAB)
        local esc = input.IsKeyDown(KEY_ESCAPE)

        -- Échap : ferme
        if esc and not s.EscWas then
            gui.HideGameUI()
            CloseScoreboard()
            return
        end
        s.EscWas = esc

        if s.Locked then
            -- Verrouillé : un nouvel appui sur TAB ferme
            if tab and not s.TabWas then
                CloseScoreboard()
                return
            end
        else
            -- Non verrouillé : relâcher TAB ferme
            if not tab then
                CloseScoreboard()
                return
            end
        end
        s.TabWas = tab

        -- Un clic en dehors de la barre arrête la saisie
        local mouse = input.IsMouseDown(MOUSE_LEFT)
        if mouse and not s.MouseWas and s.Typing and IsValid(s.SearchBox)
            and not (s.SearchBox:IsHovered() or s.SearchBox:IsChildHovered()) then
            SetTyping(s, false)
        end
        s.MouseWas = mouse

        -- Saisie dans la recherche : seulement après un clic dans la barre
        if s.Typing then
            if s.NeedKeyInit then
                InitKeys(s)
                s.NeedKeyInit = false
            end
            PollTyping(s, scroll)
        end

        if (s.NextCheck or 0) > CurTime() then return end
        s.NextCheck = CurTime() + 1

        local now = Signature()
        if now ~= sig then
            sig = now
            BuildList(scroll)
        end
    end
end

function CloseScoreboard()
    if IsValid(NEWG_SB.Frame) then
        NEWG_SB.Frame:Remove()
    end
    NEWG_SB.Frame    = nil
    NEWG_SB.Expanded = nil
    NEWG_SB.Filter   = ""
end

hook.Add("ScoreboardShow", "NEWG_Scoreboard_Show", function()
    if IsValid(NEWG_SB.Frame) then
        -- Déjà verrouillé : rappuyer sur TAB ferme
        if NEWG_SB.Frame.Locked then CloseScoreboard() end
        return true
    end
    OpenScoreboard()
    return true -- bloque le scoreboard DarkRP par défaut
end)

hook.Add("ScoreboardHide", "NEWG_Scoreboard_Hide", function()
    -- La fermeture est gérée dans frame.Think (relâchement de TAB / verrouillage)
    return true
end)
