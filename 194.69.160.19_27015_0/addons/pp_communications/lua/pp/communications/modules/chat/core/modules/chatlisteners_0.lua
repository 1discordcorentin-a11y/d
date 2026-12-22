-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/modules/chatlisteners.lua
local presentation = PPGM.Library.Presentation
if CLIENT then

local receivers
local currentChatText = {}
local receiverConfigs = {}
local currentConfig = {text = "", hearFunc = function() end}
local textConfig
local textFinding = false
local voiceFinding = false
local FIND_HOOK = "DarkRP_chatRecipients"
local DRAW_HOOK = "DarkRP_DrawChatReceivers"
local START_TEXT_HOOK = "DarkRP_StartFindChatReceivers"
local STOP_TEXT_HOOK = "DarkRP_StopFindChatReceivers"
local CHANGE_TEXT_HOOK = "DarkRP_FindChatRecipients"
local START_VOICE_HOOK = "DarkRP_VoiceChatReceiverFinder"
local STOP_VOICE_HOOK = "DarkRP_VoiceChatReceiverFinder"
local previousAddChatReceiver
local previousRemoveChatReceiver

local function addChatReceiver(prefix, text, hearFunc)
    receiverConfigs[prefix] = {
        text = text,
        hearFunc = hearFunc
    }
end

local function removeChatReceiver(prefix)
    receiverConfigs[prefix] = nil
end

local function on(bg)
    local locply = LocalPlayer()
    local clr = echat.addon:GetColors()

    if DarkRP.addChatReceiver ~= addChatReceiver then previousAddChatReceiver = DarkRP.addChatReceiver end
    DarkRP.addChatReceiver = addChatReceiver

    if DarkRP.removeChatReceiver ~= removeChatReceiver then previousRemoveChatReceiver = DarkRP.removeChatReceiver end
    DarkRP.removeChatReceiver = removeChatReceiver

    local listcfg = echat.config.chatlisteners_access_control
    local function drawChatReceivers()
        if not receivers or not currentConfig then return end

        if listcfg.enabled then
            local have_access = false

            local job = locply:getDarkRPVar("job") or "???"
            local ug = locply:GetUserGroup() or "???"

            local jobs_inversed = listcfg.jobs["__inversed__"]
            local ug_inversed = listcfg.usergroups["__inversed__"]

            if jobs_inversed then
                if listcfg.jobs[job] ~= true then have_access = true end
            else
                if listcfg.jobs[job] == true then have_access = true end
            end

            if ug_inversed then
                if listcfg.usergroups[ug] ~= true then have_access = true end
            else
                if listcfg.usergroups[ug] == true then have_access = true end
            end

            if not have_access then return end
        end

        local font = echat:AdaptiveFont("echat", 18, 500)
        local fontHeight = draw.GetFontHeight(font)

        local x, y = chat.GetChatBoxPos()
        x = x + 6
        y = y - fontHeight - 5

        local receiversCount = #receivers

        if receiversCount == 0 then
			presentation.draw:ShadowText(DarkRP.getPhrase("hear_noone",
				currentConfig.text), font, x, y, clr.default.red, nil, nil, 1)
            return

        elseif receiversCount == player.GetCount() - 1 then
			presentation.draw:ShadowText(DarkRP.getPhrase("hear_everyone"), font, x, y, clr.default.green, nil, nil, 1)
            return
        end

		presentation.draw:ShadowText(DarkRP.getPhrase("hear_certain_persons", currentConfig.text),
			font, x, y - (receiversCount * (fontHeight + 4)), clr.default.green, nil, nil, 1)
        for i = 1, receiversCount, 1 do
            if not IsValid(receivers[i]) then
                receivers[i] = receivers[#receivers]
                receivers[#receivers] = nil
                continue
            end

			presentation.draw:ShadowText("- "..receivers[i]:Nick(), font, x,
				y - (i - 1) * (fontHeight + 4), clr.default.white, nil, nil, 1)
        end

    end

    local function chatGetRecipients()
        if not currentConfig or not isfunction(currentConfig.hearFunc) then return end

        receivers = {}
        for _, ply in ipairs(player.GetAll()) do
            local hidePly = hook.Run("chatHideRecipient", ply)
            if not IsValid(ply) or ply == LocalPlayer() or ply:GetNoDraw() or hidePly then continue end

            local ok, val = pcall(currentConfig.hearFunc, ply, currentChatText)
            if not ok then
                receivers = nil
                return
            end

            if val == nil then
                receivers = nil
                return
            elseif val == true then
                table.insert(receivers, ply)
            end
        end
    end

    local function refreshRecipientHooks()
        if textFinding then
            currentConfig = textConfig or receiverConfigs[""]
        elseif voiceFinding then
            currentConfig = receiverConfigs["speak"]
        else
            currentConfig = nil
        end

        if currentConfig and isfunction(currentConfig.hearFunc) then
            hook.Add("Think", FIND_HOOK, chatGetRecipients)
            hook.Add("HUDPaint", DRAW_HOOK, drawChatReceivers)
        else
            receivers = nil
            hook.Remove("Think", FIND_HOOK)
            hook.Remove("HUDPaint", DRAW_HOOK)
        end
    end

    local function startFind()
        local shouldDraw = hook.Call("HUDShouldDraw", GAMEMODE, "DarkRP_ChatReceivers")
        textFinding = shouldDraw ~= false
        textConfig = receiverConfigs[""]
        currentChatText = {}
        refreshRecipientHooks()
    end
    hook.Remove("StartChat", START_TEXT_HOOK)
    hook.Add("StartChat", START_TEXT_HOOK, startFind)

    local function stopFind()
        textFinding = false
        textConfig = nil
        currentChatText = {}
        refreshRecipientHooks()
    end
    hook.Remove("FinishChat", STOP_TEXT_HOOK)
    hook.Add("FinishChat", STOP_TEXT_HOOK, stopFind)

    local function findConfig(text)
        local split = string.Explode(' ', tostring(text or ""))
        local prefix = string.lower(split[1] or "")

        currentChatText = split

        textConfig = receiverConfigs[prefix] or receiverConfigs[""]
        if textFinding then refreshRecipientHooks() end
    end
    hook.Remove("ChatTextChanged", CHANGE_TEXT_HOOK)
    hook.Add("ChatTextChanged", CHANGE_TEXT_HOOK, findConfig)

    local function loadChatReceivers()

        DarkRP.addChatReceiver("", DarkRP.getPhrase("talk"), function(ply)
            if GAMEMODE.Config.alltalk then return nil end

            return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) <
                GAMEMODE.Config.talkDistance * GAMEMODE.Config.talkDistance
        end)

        DarkRP.addChatReceiver("/ooc", DarkRP.getPhrase("speak_in_ooc"), function(ply)
            return true
        end)
        DarkRP.addChatReceiver("//", DarkRP.getPhrase("speak_in_ooc"), function(ply) return true end)
        DarkRP.addChatReceiver("/a", DarkRP.getPhrase("speak_in_ooc"), function(ply) return true end)
        DarkRP.addChatReceiver("/w", DarkRP.getPhrase("whisper"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.whisperDistance * GAMEMODE.Config.whisperDistance end)
        DarkRP.addChatReceiver("/y", DarkRP.getPhrase("yell"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.yellDistance * GAMEMODE.Config.yellDistance end)
        DarkRP.addChatReceiver("/me", DarkRP.getPhrase("perform_your_action"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.meDistance * GAMEMODE.Config.meDistance end)
        DarkRP.addChatReceiver("/g", DarkRP.getPhrase("talk_to_your_group"), function(ply)
            for _, func in pairs(GAMEMODE.DarkRPGroupChats) do
                if func(LocalPlayer()) and func(ply) then
                    return true
                end
            end
            return false
        end)

        DarkRP.addChatReceiver("/pm", "PM", function(ply, text)
            if not isstring(text[2]) then return false end
            text[2] = string.lower(tostring(text[2]))

            return string.find(string.lower(ply:Nick()), text[2], 1, true) ~= nil or
                string.find(string.lower(tostring(ply:SteamName() or "")), text[2], 1, true) ~= nil or
                string.lower(ply:SteamID()) == text[2]
        end)

        local voiceDistance = GAMEMODE.Config.voiceDistance * GAMEMODE.Config.voiceDistance
        DarkRP.addChatReceiver("speak", DarkRP.getPhrase("speak"), function(ply)
            if not LocalPlayer().DRPIsTalking then return nil end
            if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > voiceDistance then return false end

            return not GAMEMODE.Config.dynamicvoice or ply:isInRoom()
        end)
    end

    loadChatReceivers()

    local function startFindVoice(ply)
        if ply ~= LocalPlayer() then return end

        local shouldDraw = hook.Call("HUDShouldDraw", GAMEMODE, "DarkRP_ChatReceivers")
        voiceFinding = shouldDraw ~= false
        if voiceFinding and not textFinding then currentChatText = {} end
        refreshRecipientHooks()
    end
    hook.Remove("PlayerStartVoice", START_VOICE_HOOK)
    hook.Add("PlayerStartVoice", START_VOICE_HOOK, startFindVoice)

    local function stopFindVoice(ply)
        if ply ~= LocalPlayer() then return end

        voiceFinding = false
        refreshRecipientHooks()
    end
    hook.Remove("PlayerEndVoice", STOP_VOICE_HOOK)
    hook.Add("PlayerEndVoice", STOP_VOICE_HOOK, stopFindVoice)

end

local function off(bg)
    textFinding = false
    voiceFinding = false
    textConfig = nil
    currentConfig = nil
    currentChatText = {}
    receivers = nil
    hook.Remove("Think", FIND_HOOK)
    hook.Remove("HUDPaint", DRAW_HOOK)
    hook.Remove("StartChat", START_TEXT_HOOK)
    hook.Remove("FinishChat", STOP_TEXT_HOOK)
    hook.Remove("ChatTextChanged", CHANGE_TEXT_HOOK)
    hook.Remove("PlayerStartVoice", START_VOICE_HOOK)
    hook.Remove("PlayerEndVoice", STOP_VOICE_HOOK)
    if DarkRP then
        if DarkRP.addChatReceiver == addChatReceiver then DarkRP.addChatReceiver = previousAddChatReceiver end
        if DarkRP.removeChatReceiver == removeChatReceiver then DarkRP.removeChatReceiver = previousRemoveChatReceiver end
    end
end

local function custom_check(bg)
    return DarkRP ~= nil
end

echat:Module("ChatListeners", on, off, custom_check)

end

