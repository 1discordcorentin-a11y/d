-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/init_sh.lua
-- PMs
term.Add('NoPMResponder', 'Там некому ответить!')

nw.Register 'IsTyping'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()
	:SetNoSync()

function PLAYER:IsTyping()
	return (self:GetNetVar('IsTyping') == true)
end

chat.Register 'PM'
	:Write(function(pl, targ, msg)
		net.WritePlayer(pl)
		net.WritePlayer(targ)
		net.WriteString(msg)
	end)
	:Read(function()
		local pl, targ = net.ReadPlayer(), net.ReadPlayer()

		if (not IsValid(pl)) or (not IsValid(targ)) or (pl:IsMuted()) then return end

		local isTarget = (targ == LocalPlayer())
		local user = (isTarget and pl or targ)
		local msg = net.ReadString()

		if cvar.GetValue('PMNotify') and isTarget then
			surface.PlaySound('friends/message.wav')
			system.FlashWindow()
		end

		if chat.SetTab then
			local author = (isTarget and pl or LocalPlayer())

			chat.SetTab(chat.TAB_PM, user, msg, {author:GetJobColor(), author:Name(), ui.col.White, ': ', msg})
		end

		return ui.col.Yellow, '[PM '.. (isTarget and 'ОТ' or 'К') .. '] ', user:GetJobColor(), user:Name(), ': ', ui.col.White, msg
	end)
	:Filter(function(pl, targ, msg)
		return {targ, pl}
	end)

-- Other
ba.cmd.Create('clearchat', function(pl)
	net.Start 'badmin.chatbox.Clear'
	net.Broadcast()
end)
:SetHelp('Очищает окно чата/консоли для всех. Используйте в критических ситуациях!')
:SetFlag 'D'
