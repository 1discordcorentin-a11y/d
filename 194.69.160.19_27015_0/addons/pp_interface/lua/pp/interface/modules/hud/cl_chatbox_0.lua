-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_chatbox.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.Chat = PP.HUD.Chat or { messages = {}, panel = nil, input = nil, visibleUntil = 0 }

local UI = PP.UI
local C = PP.HUD.Chat

local function LayoutChatPanel(panel)
    UI.LayoutArchivedChat(panel,PP.HUD.Config.ChatBox,(PP.HUD.Config.Layout or {}).SafeZone)
end

local function AddChatMessage(prefix, text, col, speaker)
    local cfg = PP.HUD.Config.ChatBox or {}
    prefix = string.sub(string.gsub(tostring(prefix or cfg.PrefixSystem or "SYSTÈME"), "%c", " "), 1, 64)
    text = string.sub(string.gsub(tostring(text or ""), "%c", " "), 1, 1024)
    if text == "" then return false end
    table.insert(C.messages, {
        prefix = prefix,
        text = text,
        color = col or UI.Color("text"),
        speaker = speaker,
        time = CurTime()
    })
    while #C.messages > (cfg.MaxMessages or 120) do table.remove(C.messages, 1) end
    C.visibleUntil = CurTime() + (cfg.FadeDelay or 9)
    return true
end
PP.HUD.AddChatMessage = AddChatMessage

local function CreateChatPanel()
    if IsValid(C.panel) then return C.panel end
    local panel = UI.ArchivedChat(C,{
        enabled=function() return PP.HUD.IsCustomEnabled("ChatBox") end,
        config=function() return PP.HUD.Config.ChatBox end
    })
    C.panel = panel
    LayoutChatPanel(panel)
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel.PP_ChatInputOpen = false
    return panel
end

local function CloseChat()
    local wasOpen = C.isOpen == true
    if IsValid(C.input) then C.input:Remove() end
    C.input = nil
    C.isOpen = false
    C.visibleUntil = CurTime() + ((PP.HUD.Config.ChatBox or {}).FadeDelay or 9)
    if IsValid(C.panel) then
        C.panel.PP_ChatInputOpen = false
        C.panel:SetMouseInputEnabled(false)
        C.panel:SetKeyboardInputEnabled(false)
    end
    gui.EnableScreenClicker(C.restoreScreenClicker == true)
    C.restoreScreenClicker = nil
    if wasOpen then hook.Run("FinishChat") end
end

function PP.HUD.OpenChat(teamChat)
    if teamChat == true then return end
    if not PP.HUD.IsCustomEnabled("ChatBox") then return end
    if C.isOpen then CloseChat() end
    local panel = CreateChatPanel()
    LayoutChatPanel(panel)
    panel.PP_ChatInputOpen = true
    panel:SetMouseInputEnabled(true)
    panel:SetKeyboardInputEnabled(true)
    C.visibleUntil = CurTime() + 9999

    C.restoreScreenClicker = vgui.CursorVisible()
    C.isOpen = true
    C.teamChat = false
    if IsValid(C.input) then C.input:Remove() end
    local input = UI.ArchivedChatEntry(panel)
    C.input = input

    panel:MakePopup()
    input:RequestFocus()
    input.OnEnter = function(self)
        local txt = string.Trim(self:GetText() or "")
        if txt ~= "" then RunConsoleCommand("say", txt) end
        CloseChat()
    end
    input.OnKeyCodeTyped = function(self, code)
        if code == KEY_ESCAPE then CloseChat() return true end
    end
    gui.EnableScreenClicker(true)
    hook.Run("StartChat", false)
end

hook.Add("PlayerBindPress", "PP.HUD.ChatBinds", function(ply, bind, pressed)
    bind = string.lower(bind or "")
    if bind == "messagemode2" then return true end
    if not pressed or not PP.HUD.IsCustomEnabled("ChatBox") then return end
    if bind == "messagemode" then PP.HUD.OpenChat(false) return true end
end)

hook.Add("OnPlayerChat", "PP.HUD.CapturePlayerChat", function(ply, text, teamChat, isDead)
    if teamChat == true then return true end
    if PP.HUD.IsCustomEnabled("ChatBox") then
        local speaker = IsValid(ply) and ply:Nick() or "Console"
        local prefix = teamChat and PP.HUD.Config.ChatBox.PrefixTeam or PP.HUD.Config.ChatBox.PrefixGlobal
        if isDead then prefix = "MORT" end
        local col = teamChat and UI.Color("secondary") or UI.Color("secondary")
        AddChatMessage(prefix, speaker .. ": " .. tostring(text), col, ply)
    end
    if PP.HUD.ShouldSuppressLuaElement("ChatBox", "ChatBox") then return true end
end)

local function CoreSpeakerName(ply, kind)
    if not IsValid(ply) then return "Système" end
    if kind ~= "ooc" and kind ~= "looc" and PPChar.GetPresentationIdentity then
        local projected = PPChar.GetPresentationIdentity(ply, LocalPlayer())
        if projected then return projected.display_name end
    end
    local name = PPChar.ReadPlayerState(ply, "PPChar_DisplayName", "")
    if name == "" then name = ply:GetNWString("PP_RPName", "") end
    if name == "" then name = ply:Nick() end
    return name
end

hook.Add("PP_Core.ChatMessageReceived", "PP.HUD.CaptureCoreChat", function(kind, speaker, text, label, teamChat)
    if teamChat == true then return true end
    if not PP.HUD.IsCustomEnabled("ChatBox") then return end

    kind = tostring(kind or "local")
    text = tostring(text or "")
    local name = CoreSpeakerName(speaker, kind)
    local prefix = tostring(label or "")
    local message = name .. " : " .. text
    local color = UI.Color("secondary")

    if kind == "local" then
        prefix = prefix ~= "" and prefix or "LOCAL"
        if teamChat then prefix = "ÉQUIPE / " .. prefix end
        color = teamChat and UI.Color("amber") or UI.Color("secondary")
    elseif kind == "ooc" then
        prefix = "HRP"
    elseif kind == "looc" then
        prefix = "HRP LOCAL"
    elseif kind == "me" then
        prefix = "ACTION"
        message = name .. " " .. text
    elseif kind == "do" then
        prefix = "NARRATION"
        message = text
    elseif kind == "na" then
        prefix = "NARRATION GLOBALE"
        message = text
        color = UI.Color("amber")
    elseif kind == "advert" then
        prefix = "ANNONCE"
        color = UI.Color("amber")
    elseif kind == "ano" then
        prefix = "ANNONCE ANONYME"
        message = text
        color = UI.Color("amber")
    elseif kind == "staff" then
        prefix = "ADMINISTRATION"
        color = UI.Color("danger")
    elseif kind == "radio" then
        prefix = prefix ~= "" and prefix or "RADIO"
        color = UI.Color("secondary")
    end

    AddChatMessage(prefix, message, color, speaker)
    return true
end)

hook.Add("ChatText", "PP.HUD.CaptureSystemChat", function(index, name, text, typeName)
    if typeName == "joinleave" then return end
    if PP.HUD.IsCustomEnabled("ChatBox") then
        AddChatMessage(PP.HUD.Config.ChatBox.PrefixSystem, text, UI.Color("secondary"))
    end
    if PP.HUD.ShouldSuppressLuaElement("ChatBox", "ChatBox") then return true end
end)

hook.Add("HUDPaint", "PP.HUD.PaintChatBox", function()
    if not PP.HUD.IsCustomEnabled("ChatBox") then
        if C.isOpen then CloseChat() end
        if IsValid(C.panel) then C.panel:SetVisible(false) end
        return
    end

    local panel = CreateChatPanel()
    panel:SetVisible(true)
end)

hook.Add("OnScreenSizeChanged", "PP.HUD.LayoutChatBox", function()
    timer.Simple(0, function()
        if IsValid(C.panel) then LayoutChatPanel(C.panel) end
    end)
end)

return true

