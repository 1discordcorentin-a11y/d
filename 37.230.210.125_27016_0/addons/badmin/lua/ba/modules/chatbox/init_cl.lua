-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/chatbox/init_cl.lua
local function ToggleChat()
	net.Start('ba.ToggleChat')
	net.SendToServer()
end
hook.Add('StartChat', 'ba.chat.StartChat', ToggleChat)
hook.Add('FinishChat', 'ba.chat.FinishChat', ToggleChat)

hook.Add('ChatText', function(plInd, plName, Text, Type)
	if (Type == 'joinleave') then return true end
	if (Type == 'namechange') then return true end
end)
