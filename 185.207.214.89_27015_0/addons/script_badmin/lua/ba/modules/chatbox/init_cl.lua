-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/init_cl.lua
require 'texture'

cvar.Register 'ChatboxSize'

cvar.Register 'PMNotify'
	:SetDefault(false)
	:AddMetadata('Catagory', 'Чат')
	:AddMetadata('Menu', 'Проигрывать звук PM')

cvar.Register 'DisableEmotes'
	:SetDefault(false)
	:AddMetadata('Catagory', 'Чат')
	:AddMetadata('Menu', 'Выключить эмоции')

chat.OldAddText = chat.OldAddText or chat.AddText
function chat.AddText(...)
	if IsValid(LocalPlayer()) then
		CHATBOX = CHATBOX or ba.CreateChatBox()
		CHATBOX:AddMessage({...})
	end
	return chat.OldAddText(...)
end

function chat.EnableEmotes(enable)
	if IsValid(CHATBOX) then
		CHATBOX.DoEmotes = enable
	end
end

function chat.GetChatBoxSize(setup)
	if (setup or !IsValid(CHATBOX)) then
		local saved = cvar.GetValue('ChatboxSize')
		if (!saved) then
			return ScrW() * .4, ScrH() * .3
		else
			return math.Clamp(saved[1], 265, ScrW() - 20), math.Clamp(saved[2], 155, ScrH() - 20)
		end
	end

	return CHATBOX:GetSize()
end

function chat.GetChatBoxPos(w, h)
	local _, _h = chat.GetChatBoxSize()
	h = h or _h

	return chat.GetChatBoxLeftBound(), chat.GetChatBoxBottomBound() - h
end

function chat.GetChatBoxLeftBound()
	return 10
end

function chat.GetChatBoxBottomBound()
	return ScrH() - 250
end

function chat.IsOpen()
	return IsValid(CHATBOX) and CHATBOX._Open
end

function PLAYER:ChatPrint(...)
	chat.AddText(...)
end

hook.Add('HUDShouldDraw', 'HideDefaultChat', function(name)
	if (name == 'CHudChat') then
		return false
	end
end)

hook.Add('PlayerBindPress', 'OpenChatbox', function(ply, bind, pressed)
	if (!pressed) then return end

	CHATBOX = CHATBOX or ba.CreateChatBox()
	CHATBOX.ShowEmotes = true

	if (string.find(bind, 'messagemode2')) then
		CHATBOX:Open(true)

		if chat.TAB_GROUP then CHATBOX:SetChatTab(chat.TAB_GROUP) end

		return true
	elseif (string.find(bind, 'messagemode')) then
		CHATBOX:Open(false)
		return true
	end
end)

local function ToggleChat(b)
	net.Start('badmin.ToggleChat')
		net.WriteBool(b)
	net.SendToServer()
end
hook.Add('StartChat', 'badmin.chat.StartChat', function() ToggleChat(true) end)
hook.Add('FinishChat', 'badmin.chat.FinishChat', function() ToggleChat(false) end)


hook.Add('ChatText', function(plInd, plName, Text, Type)
	if (Type == 'joinleave') then return true end
end)


-- Other
net('badmin.chatbox.Clear', function()
	CHATBOX:Remove()
	CHATBOX = ba.CreateChatBox()
end)
