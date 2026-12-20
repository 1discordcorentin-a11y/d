-- oink.industries
-- lua source: addons/pulse_chat/lua/autorun/cl_newg_chat.lua
--[[---------------------------------------------------------
    PULSE - Chatbox propre (DarkRP)
    Emplacement : garrysmod/addons/pulse_chat/lua/autorun/cl_newg_chat.lua

    Touches :
      Y / U ............ ouvrir le chat (Y = tout le monde, U = équipe)
      Entrée ........... envoyer
      Echap ............ fermer sans envoyer
      Flèche HAUT/BAS .. rappeler tes derniers messages
      TAB .............. compléter une commande DarkRP (/ooc, /advert...)
      Molette .......... remonter dans l'historique du chat
-----------------------------------------------------------]]

if not CLIENT then return end

NEWG_CHAT = NEWG_CHAT or {}

---------------------------------------------------------
-- CONFIG
---------------------------------------------------------
local CFG = {
    Width        = 560,
    Height       = 300,      -- hauteur de la zone de messages
    PosX         = 24,
    BottomOffset = 190,      -- distance depuis le bas de l'écran (laisse la place à ton HUD)

    FadeAfter    = 10,       -- secondes avant que les messages disparaissent (chat fermé)
    FadeTime     = 2,        -- durée du fondu
    MaxMessages  = 150,
    MaxLen       = 200,      -- longueur max d'un message

    Timestamps   = false,    -- affiche [14:32] devant chaque message
    SaveHistory  = true,     -- garde tes derniers messages envoyés entre deux connexions
    HistorySize  = 50,
    Suggestions  = true,     -- suggestions de commandes DarkRP quand tu tapes "/"

    Accent       = Color(150, 90, 255),
    TeamColor    = Color(80, 210, 130),
}

---------------------------------------------------------
-- FONTS
---------------------------------------------------------
surface.CreateFont("NEWG_Chat_Msg",   { font = "Roboto", size = 20, weight = 500, extended = true })
surface.CreateFont("NEWG_Chat_Input", { font = "Roboto", size = 20, weight = 500, extended = true })
surface.CreateFont("NEWG_Chat_Label", { font = "Roboto", size = 17, weight = 700, extended = true })
surface.CreateFont("NEWG_Chat_Small", { font = "Roboto", size = 15, weight = 500, extended = true })

---------------------------------------------------------
-- ÉTAT
---------------------------------------------------------
NEWG_CHAT.Msgs = NEWG_CHAT.Msgs or {}
local Msgs = NEWG_CHAT.Msgs

local Chat, Input, Entry
local IsOpen, TeamMode = false, false
local Scroll, Unread = 0, false
local Hist, HistIdx, Draft = {}, 1, ""
local Sugg, SuggIdx, TabBase = {}, 0, nil
local LastSet

local PW = CFG.Width
local MsgH = CFG.Height
local InH = 40
local PH = MsgH + 8 + InH
local PX = CFG.PosX
local PY = ScrH() - PH - CFG.BottomOffset
local LINE_H = 24
local TEXT_W = PW - 36

---------------------------------------------------------
-- HISTORIQUE DES MESSAGES ENVOYÉS
---------------------------------------------------------
local HIST_FILE = "newg_chat_history.json"

if CFG.SaveHistory then
    local raw = file.Read(HIST_FILE, "DATA")
    local t = raw and util.JSONToTable(raw)
    if istable(t) then
        for _, v in ipairs(t) do
            if isstring(v) then Hist[#Hist + 1] = v end
        end
    end
end
HistIdx = #Hist + 1

local function SaveHist()
    if CFG.SaveHistory then file.Write(HIST_FILE, util.TableToJSON(Hist)) end
end

local function PushHist(text)
    if Hist[#Hist] ~= text then
        Hist[#Hist + 1] = text
        while #Hist > CFG.HistorySize do table.remove(Hist, 1) end
        SaveHist()
    end
end

---------------------------------------------------------
-- DÉCOUPAGE DES LIGNES (retour à la ligne propre)
---------------------------------------------------------
local function BuildLines(parts, maxW)
    surface.SetFont("NEWG_Chat_Msg")
    local lines, cur, curW = {}, {}, 0

    local function newline()
        lines[#lines + 1] = cur
        cur, curW = {}, 0
    end

    local function push(col, str)
        if str == "" then return end
        local w = surface.GetTextSize(str)
        cur[#cur + 1] = { col = col, text = str, w = w }
        curW = curW + w
    end

    for _, p in ipairs(parts) do
        for word, spaces in string.gmatch(p.text, "(%S*)(%s*)") do
            if word ~= "" or spaces ~= "" then
                local ww = surface.GetTextSize(word)
                if curW + ww > maxW and curW > 0 then newline() end

                if ww > maxW then
                    -- mot trop long : on le coupe caractère par caractère
                    local chunk = ""
                    for ch in string.gmatch(word, utf8.charpattern) do
                        if chunk ~= "" and surface.GetTextSize(chunk .. ch) + curW > maxW then
                            push(p.col, chunk)
                            newline()
                            chunk = ""
                        end
                        chunk = chunk .. ch
                    end
                    push(p.col, chunk .. spaces)
                else
                    push(p.col, word .. spaces)
                end
            end
        end
    end

    if #cur > 0 or #lines == 0 then newline() end
    return lines
end

---------------------------------------------------------
-- AJOUT D'UN MESSAGE
---------------------------------------------------------
local function AddMessage(parts)
    if CFG.Timestamps then
        table.insert(parts, 1, { col = Color(120, 120, 135), text = os.date("[%H:%M] ") })
    end

    local m = { time = RealTime(), parts = parts }
    m.lines = BuildLines(parts, TEXT_W)

    Msgs[#Msgs + 1] = m
    while #Msgs > CFG.MaxMessages do table.remove(Msgs, 1) end

    -- si on a remonté le chat, on garde la vue stable
    if IsOpen and Scroll > 0 then
        Scroll = Scroll + #m.lines
        Unread = true
    end
end

local function Parse(...)
    local parts, col = {}, color_white
    local n = select("#", ...)
    local args = { ... }

    for i = 1, n do
        local a = args[i]
        if istable(a) and a.r and a.g and a.b then
            col = Color(a.r, a.g, a.b)
        elseif isstring(a) then
            parts[#parts + 1] = { col = col, text = a }
        elseif isentity(a) and IsValid(a) and a:IsPlayer() then
            parts[#parts + 1] = { col = team.GetColor(a:Team()), text = a:Nick() }
        elseif a ~= nil then
            parts[#parts + 1] = { col = col, text = tostring(a) }
        end
    end
    return parts
end

-- On récupère tous les chat.AddText (DarkRP, ULX, addons...)
NEWG_CHAT.OrigAddText = NEWG_CHAT.OrigAddText or chat.AddText
function chat.AddText(...)
    AddMessage(Parse(...))
end

function chat.GetChatBoxPos() return PX, PY end
function chat.GetChatBoxSize() return PW, MsgH end

hook.Add("OnPlayerChat", "NEWG_Chat_Player", function(ply, text, isTeam, isDead)
    local parts = {}
    if isDead then parts[#parts + 1] = { col = Color(255, 90, 90), text = "*MORT* " } end
    if isTeam then parts[#parts + 1] = { col = CFG.TeamColor, text = "(ÉQUIPE) " } end

    if IsValid(ply) then
        parts[#parts + 1] = { col = team.GetColor(ply:Team()), text = ply:Nick() }
    else
        parts[#parts + 1] = { col = Color(200, 200, 210), text = "Console" }
    end

    parts[#parts + 1] = { col = Color(150, 150, 165), text = ": " }
    parts[#parts + 1] = { col = color_white, text = text }
    AddMessage(parts)
    return true
end)

hook.Add("ChatText", "NEWG_Chat_Text", function(_, _, text, kind)
    if kind == "chat" then return true end
    AddMessage({ { col = Color(165, 165, 180), text = text } })
    return true
end)

hook.Add("HUDShouldDraw", "NEWG_Chat_HideDefault", function(name)
    if name == "CHudChat" then return false end
end)

---------------------------------------------------------
-- SUGGESTIONS DE COMMANDES DARKRP
---------------------------------------------------------
local function UpdateSugg(text)
    Sugg, SuggIdx = {}, 0
    if not CFG.Suggestions or not DarkRP or not DarkRP.getChatCommands then return end
    if string.sub(text, 1, 1) ~= "/" or string.find(text, " ", 1, true) then return end

    local low = string.lower(text)
    for name, data in pairs(DarkRP.getChatCommands()) do
        local cmd = "/" .. name
        if string.sub(cmd, 1, #low) == low then
            Sugg[#Sugg + 1] = { cmd = cmd, desc = istable(data) and tostring(data.description or "") or "" }
        end
    end

    table.sort(Sugg, function(a, b) return a.cmd < b.cmd end)
    for i = #Sugg, 7, -1 do Sugg[i] = nil end
end

---------------------------------------------------------
-- OUVERTURE / FERMETURE / ENVOI
---------------------------------------------------------
local function SetEntryText(txt)
    if not IsValid(Entry) then return end
    LastSet = txt
    Entry:SetText(txt)
    Entry:SetCaretPos(utf8.len(txt) or #txt)
end

local function CloseChat()
    if not IsOpen then return end
    IsOpen = false
    Scroll, Unread = 0, false
    Sugg, SuggIdx, TabBase = {}, 0, nil

    if IsValid(Input) then Input:Remove() end
    Input, Entry = nil, nil
    if IsValid(Chat) then
        Chat:SetKeyboardInputEnabled(false)
        Chat:SetMouseInputEnabled(false)
    end

    hook.Run("FinishChat")
    hook.Run("ChatTextChanged", "")
end

local function SendChat()
    if not IsValid(Entry) then return CloseChat() end
    local text = string.Trim(Entry:GetText())
    local isTeam = TeamMode
    CloseChat()

    if text == "" then return end

    -- PULSE : chat bloqué, seules les commandes (/me, /report, /911, ///...) passent
    local lock = PULSE_CHATLOCK
    if lock and lock.Enabled and not lock.IsAllowed(text, LocalPlayer()) then
        AddMessage({ { col = Color(255, 90, 90), text = lock.BlockedMessage } })
        return
    end

    PushHist(text)
    RunConsoleCommand(isTeam and "say_team" or "say", text)
end

local function HistoryMove(dir)
    if #Hist == 0 then return end
    if HistIdx == #Hist + 1 then Draft = Entry:GetText() end

    HistIdx = math.Clamp(HistIdx + dir, 1, #Hist + 1)
    SetEntryText(HistIdx == #Hist + 1 and Draft or Hist[HistIdx])
    Sugg, SuggIdx, TabBase = {}, 0, nil
end

local function CycleSugg()
    if not TabBase then
        TabBase = Entry:GetText()
        UpdateSugg(TabBase)
    end
    if #Sugg == 0 then return end

    SuggIdx = SuggIdx % #Sugg + 1
    SetEntryText(Sugg[SuggIdx].cmd)
end

-- La zone de saisie est recréée à chaque ouverture et détruite à la fermeture :
-- ça évite que la souris / le clavier restent bloqués après avoir fermé le chat.
local function BuildInput(ex)
    if IsValid(Input) then Input:Remove() end

    Input = vgui.Create("EditablePanel")
    Input:SetPos(PX, PY + MsgH + 8)
    Input:SetSize(PW, InH)
    Input.Paint = nil
    Input:MakePopup()

    Entry = vgui.Create("DTextEntry", Input)
    Entry:SetPos(ex, 6)
    Entry:SetSize(PW - ex - 70, InH - 12)
    Entry:SetFont("NEWG_Chat_Input")
    Entry:SetAllowNonAsciiCharacters(true)

    Entry.Paint = function(s, w, h)
        if s:GetText() == "" then
            draw.SimpleText("Commandes RP (/me, /report...) ou @message", "NEWG_Chat_Input", 2, h / 2,
                Color(110, 110, 125), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        s:DrawTextEntryText(color_white, CFG.Accent, color_white)
    end

    Entry.OnChange = function(s)
        local txt = s:GetText()
        if txt == LastSet then return end
        LastSet = nil

        if (utf8.len(txt) or #txt) > CFG.MaxLen then
            txt = string.sub(txt, 1, (utf8.offset(txt, CFG.MaxLen + 1) or (#txt + 1)) - 1)
            SetEntryText(txt)
        end

        TabBase = nil
        UpdateSugg(txt)
    end

    Entry.OnKeyCodeTyped = function(s, code)
        if code == KEY_ESCAPE then
            CloseChat()
            gui.HideGameUI()
        elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
            SendChat()
        elseif code == KEY_UP then
            HistoryMove(-1)
        elseif code == KEY_DOWN then
            HistoryMove(1)
        elseif code == KEY_TAB then
            CycleSugg()
        end
    end

end

---------------------------------------------------------
-- CRÉATION DU PANNEAU
---------------------------------------------------------
local function MsgAlpha(m, now)
    local age = now - m.time
    if age < CFG.FadeAfter then return 255 end
    return math.Clamp(255 * (1 - (age - CFG.FadeAfter) / CFG.FadeTime), 0, 255)
end

local tmpCol = Color(255, 255, 255, 255)
local shadow = Color(0, 0, 0, 255)

local function CreatePanel()
    if IsValid(NEWG_CHAT.Panel) then NEWG_CHAT.Panel:Remove() end

    Chat = vgui.Create("DPanel")
    NEWG_CHAT.Panel = Chat
    Chat:SetPos(PX, PY)
    Chat:SetSize(PW, PH)
    Chat:SetKeyboardInputEnabled(false)
    Chat:SetMouseInputEnabled(false)

    -- Molette : remonter dans le chat
    Chat.OnMouseWheeled = function(s, delta)
        if not IsOpen then return end
        Scroll = math.max(0, Scroll + delta * 3)
        if Scroll == 0 then Unread = false end
    end

    -- Clic sur "Nouveaux messages"
    Chat.OnMousePressed = function(s, mc)
        if not IsOpen or Scroll <= 0 then return end
        local _, my = s:CursorPos()
        if my > MsgH - 40 and my < MsgH then
            Scroll, Unread = 0, false
        end
    end

    Chat.Paint = function(s, w, h)
        local now = RealTime()
        local areaTop, areaBot = 10, MsgH - 10
        local maxLines = math.floor((areaBot - areaTop) / LINE_H)

        -- nombre total de lignes (pour la molette) quand le chat est ouvert
        local total = 0
        if IsOpen then
            for i = 1, #Msgs do total = total + #Msgs[i].lines end
            Scroll = math.Clamp(Scroll, 0, math.max(0, total - maxLines))
            if Scroll == 0 then Unread = false end
        end

        -- on récupère les lignes à afficher (de bas en haut)
        local list, n = {}, 0
        local skip = IsOpen and Scroll or 0
        local full = false

        for i = #Msgs, 1, -1 do
            local m = Msgs[i]
            local a = IsOpen and 255 or MsgAlpha(m, now)
            if a <= 0 then break end

            for l = #m.lines, 1, -1 do
                if skip > 0 then
                    skip = skip - 1
                else
                    if n >= maxLines then full = true break end
                    n = n + 1
                    list[n] = { m.lines[l], a }
                end
            end
            if full then break end
        end

        -- fond de la zone de messages
        if IsOpen then
            draw.RoundedBox(10, 0, 0, w, MsgH, Color(14, 12, 20, 235))
            surface.SetDrawColor(CFG.Accent)
            surface.DrawRect(12, 0, w - 24, 2)
        elseif n > 0 then
            local bh = n * LINE_H + 20
            draw.RoundedBox(10, 0, MsgH - bh, w, bh, Color(14, 12, 20, math.floor(120 * list[1][2] / 255)))
        end

        -- texte
        for k = 1, n do
            local line, a = list[k][1], list[k][2]
            local y = areaBot - k * LINE_H + 1
            local x = 14
            shadow.a = a * 0.75
            for _, seg in ipairs(line) do
                draw.SimpleText(seg.text, "NEWG_Chat_Msg", x + 1, y + 1, shadow)
                tmpCol.r, tmpCol.g, tmpCol.b, tmpCol.a = seg.col.r, seg.col.g, seg.col.b, a
                draw.SimpleText(seg.text, "NEWG_Chat_Msg", x, y, tmpCol)
                x = x + seg.w
            end
        end

        if not IsOpen then return end

        -- barre de défilement
        if total > maxLines then
            local trackH = areaBot - areaTop
            local thumbH = math.max(24, trackH * maxLines / total)
            local frac = Scroll / math.max(1, total - maxLines)
            local ty = areaBot - thumbH - frac * (trackH - thumbH)
            draw.RoundedBox(3, w - 8, areaTop, 4, trackH, Color(40, 36, 52, 200))
            draw.RoundedBox(3, w - 8, ty, 4, thumbH, CFG.Accent)
        end

        -- bouton "nouveaux messages"
        if Scroll > 0 and Unread then
            local txt = "↓  Nouveaux messages"
            surface.SetFont("NEWG_Chat_Small")
            local tw = surface.GetTextSize(txt)
            draw.RoundedBox(12, w / 2 - tw / 2 - 14, MsgH - 38, tw + 28, 26, CFG.Accent)
            draw.SimpleText(txt, "NEWG_Chat_Small", w / 2, MsgH - 25, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- suggestions de commandes
        if #Sugg > 0 then
            local rowH = 26
            local bw = math.min(w - 20, 520)
            local bh = #Sugg * rowH + 10
            local by = MsgH - bh - 6
            draw.RoundedBox(8, 10, by, bw, bh, Color(24, 21, 34, 250))
            surface.SetDrawColor(CFG.Accent)
            surface.DrawOutlinedRect(10, by, bw, bh, 1)

            for i, sg in ipairs(Sugg) do
                local ry = by + 5 + (i - 1) * rowH
                if i == SuggIdx then
                    draw.RoundedBox(5, 14, ry, bw - 8, rowH - 2, Color(60, 45, 100, 255))
                end
                draw.SimpleText(sg.cmd, "NEWG_Chat_Small", 22, ry + rowH / 2 - 1, CFG.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                surface.SetFont("NEWG_Chat_Small")
                local cw = surface.GetTextSize(sg.cmd)
                draw.SimpleText(sg.desc, "NEWG_Chat_Small", 22 + cw + 12, ry + rowH / 2 - 1, Color(150, 150, 165), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            draw.SimpleText("TAB pour compléter", "NEWG_Chat_Small", bw, by - 10, Color(120, 120, 135), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- barre de saisie
        local iy = MsgH + 8
        draw.RoundedBox(10, 0, iy, w, InH, Color(14, 12, 20, 245))
        surface.SetDrawColor(TeamMode and CFG.TeamColor or CFG.Accent)
        surface.DrawOutlinedRect(0, iy, w, InH, 1)

        local label = TeamMode and "ÉQUIPE" or "DIRE"
        surface.SetFont("NEWG_Chat_Label")
        local lw = surface.GetTextSize(label)
        draw.RoundedBox(6, 8, iy + 8, lw + 18, InH - 16, TeamMode and CFG.TeamColor or CFG.Accent)
        draw.SimpleText(label, "NEWG_Chat_Label", 8 + (lw + 18) / 2, iy + InH / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local etxt = IsValid(Entry) and Entry:GetText() or ""
        local len = utf8.len(etxt) or #etxt
        draw.SimpleText(len .. "/" .. CFG.MaxLen, "NEWG_Chat_Small", w - 12, iy + InH / 2,
            len > CFG.MaxLen * 0.9 and Color(255, 120, 120) or Color(120, 120, 135), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

local function OpenChat(isTeam)
    if not IsValid(Chat) then CreatePanel() end

    IsOpen = true
    TeamMode = isTeam and true or false
    Scroll, Unread = 0, false
    Sugg, SuggIdx, TabBase = {}, 0, nil
    HistIdx, Draft = #Hist + 1, ""

    -- position de la zone de saisie selon la largeur du label
    surface.SetFont("NEWG_Chat_Label")
    local lw = surface.GetTextSize(TeamMode and "ÉQUIPE" or "DIRE")
    local ex = 8 + lw + 18 + 12
    BuildInput(ex)

    Chat:SetMouseInputEnabled(true)

    SetEntryText("")
    Entry:RequestFocus()
end

hook.Add("StartChat", "NEWG_Chat_Start", function(isTeam)
    OpenChat(isTeam)
    return true -- bloque le chat par défaut
end)

hook.Add("InitPostEntity", "NEWG_Chat_Init", function()
    PY = ScrH() - PH - CFG.BottomOffset
    CreatePanel()
end)

-- Rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then CreatePanel() end

-- Commande de secours si jamais le chat reste bloqué : tape  newg_chat_reset  dans la console
concommand.Add("newg_chat_reset", function()
    IsOpen = true
    CloseChat()
    CreatePanel()
end)

