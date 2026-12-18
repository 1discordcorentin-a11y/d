-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/chat/chats_sh.lua
if (CLIENT) then
	cvar.Register 'oocchat_enable'
		:SetDefault(true, true)
		:AddMetadata('Catagory', 'Чат')
		:AddMetadata('Menu', 'Отображать OOC чат')
		
	-- cvar.Register 'PMNotify'
	-- 	:SetDefault(false)
	-- 	:AddMetadata('Catagory', 'Чат')
	-- 	:AddMetadata('Menu', 'Play PM sounds')
end

local function writemsg(pl, v)
	net.WritePlayer(pl)
	net.WriteString(v)
end

local function readmsg(c, p)
	c = c or ''
	p = p or ''
	
	local pl = net.ReadPlayer()
	local msg = net.ReadString()
	if IsValid(pl) then
		return c, p, pl:GetJobColor(), pl:Name(), rp.col.White, ': ', msg
	else
		return c, p, rp.col.Gray, 'Unknown: ', rp.col.White, msg
	end
end

local col = rp.col

chat.Register 'Local'
	:Write(writemsg)
	:Read(readmsg)
	:SetLocal(250)

chat.Register 'Whisper'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Red, '[Шепот] ')
	end)
	:SetLocal(90)

chat.Register 'Yell'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Red, '[Крик] ')
	end)
	:SetLocal(600)

chat.Register 'Me'
	:Write(writemsg)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return pl:GetJobColor(), pl:Name() .. ' ' .. net.ReadString()
		end
	end)
	:SetLocal(250)
	

chat.Register 'notifcation'
	:Write(function(pl, targ, msg)
		net.WritePlayer(pl)
		net.WritePlayer(targ)
		net.WriteString(msg)
	end)
	:Read(function()

		local pl, targ = net.ReadPlayer(), net.ReadPlayer()

		local isTarget = (targ == LocalPlayer())
		local user = (isTarget and pl or targ)

		local prefix = "[Уведомление]"

		return ui.col.Yellow, prefix, pl:GetJobColor(), pl:Name(), ': ', ui.col.White, net.ReadString()

	
	end)
	:Filter(function(pl, targ, msg)
		return {targ}
	end)

chat.Register 'Ad'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Red, '[Реклама] ')
	end)
	
chat.Register 'rad'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Red, '[Радиовещание] ')
	end)

chat.Register 'Radio'
	:Write(function(channel, pl, message)
		net.WriteUInt(channel, 8)
		writemsg(pl, message)
	end)
	:Read(function()
		return readmsg(col.Grey, '[Канал ' .. net.ReadUInt(8) .. '] ')
	end)
	:Filter(function(channel, pl, message)
		return table.Filter(player.GetAll(), function(v)
			return v.RadioChannel and (v.RadioChannel == pl.RadioChannel)
		end)
	end)

chat.Register 'Broadcast'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Red, '[Мэр Города] ')
	end)

chat.Register 'Group'
	:Write(writemsg)
	:Read(function()
		return readmsg(col.Green, '[Группа] ')
	end)
	:Filter(function(pl)
		return table.Filter(player.GetAll(), function(v)
			return (rp.groupChats[v:GetJob()] and rp.groupChats[v:GetJob()][pl:GetJob()]) or (v == pl)
		end)
	end)

chat.Register 'OOC'
	:Write(writemsg)
	:Read(function()
		if cvar.GetValue('oocchat_enable') then
			return readmsg(col.OOC, '[OOC] ')
		end
	end)

chat.Register 'PM'
	:Write(function(pl, targ, msg)
		net.WritePlayer(pl)
		net.WritePlayer(targ)
		net.WriteString(msg)
	end)
	:Read(function()
		local pl, targ = net.ReadPlayer(), net.ReadPlayer()

		local isTarget = (targ == LocalPlayer())
		local user = (isTarget and pl or targ)

		-- if cvar.GetValue('PMNotify') and isTarget then
		-- 	surface.PlaySound('friends/message.wav')
		-- 	system.FlashWindow()
		-- end
		local prefix = "[PM" .. (isTarget and "] " or " > " .. targ:Name() .. "] ")

		return ui.col.Yellow, prefix, user:GetJobColor(), pl:Name(), ': ', ui.col.White, net.ReadString()

	--	return ui.col.Yellow, '[PM '.. (isTarget and 'ОТ' or 'К') .. '] ', user:GetJobColor(), user:Name(), ': ', ui.col.White, net.ReadString()
	end)
	:Filter(function(pl, targ, msg)
		return {targ, pl}
	end)
--[[

[CHAT_PM] = function()
	local numArgs = net.ReadUInt(5)
	wasteUInt()
	local prefixCol = readFuncs[3]()[1]
	wasteUInt()
	local plFrom = net.ReadPlayer()
	wasteUInt()
	local plTo = net.ReadPlayer()
	wasteUInt()
	local msg = net.ReadString()
	if (not IsValid(plFrom) or not IsValid(plTo)) then return end
	local prefix = "[PM" .. (plTo == LocalPlayer() and "] " or " > " .. plTo:Name() .. "] ")

	if (IsValid(CHATBOX)) then
		CHATBOX.DoEmotes = plFrom:IsVIP()
	end

	chat.AddText(prefixCol, prefix, plFrom:GetJobColor(), plFrom:Name(), color_white, ': ', msg)
	hook.Call("ChatRoomMessage", GAMEMODE, CHAT_PM, plFrom, plTo, msg)
end,
]]
chat.Register '911'
:Write(writemsg)
:Read(function()
       return readmsg(col.Yellow, '[911] ')
end)
	:Filter(function(pl, message)
 		return table.Filter(player.GetAll(), function(v)
 			return v:IsCP() or (v == pl)
 		end)
 	end)

chat.Register 'org'
:Write(writemsg)
:Read(function()
       return readmsg(col.Yellow, '[ORG] ')
end)
	:Filter(function(pl, message)
 		return table.Filter(player.GetAll(), function(v)
 			return (pl:GetOrgID() and v:GetOrgID() == pl:GetOrgID()) or (v == pl)
 		end)
 	end)

chat.Register 'Roll'
	:Write(function(pl, num)
		net.WritePlayer(pl)
		net.WriteUInt(num, 8)
		hook.Call('rpusedgame', GAMEMODE, pl, "roll", num)
	end)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return col.Red, '[', col.Pink, 'Рулетка', col.Red, '] ', pl:GetJobColor(), pl:Name() .. ' ', rp.col.White, 'кинул и выпало ', col.Pink, tostring(net.ReadUInt(8)), col.White, ' из 100.'
		end
	end)
	:SetLocal(250)

chat.Register 'Dice'
	:Write(function(pl, num1, num2)
		net.WritePlayer(pl)
		net.WriteUInt(num1, 8)
		net.WriteUInt(num2, 8)
		hook.Call('rpusedgame', GAMEMODE, pl, "Dice", num1..num2)
	end)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return col.Red, '[', col.Pink, 'Кости', col.Red, '] ', pl:GetJobColor(), pl:Name() .. ' ', rp.col.White, 'кинул и выпало ', col.Pink, tostring(net.ReadUInt(8)), col.White, ' и ', col.Pink, tostring(net.ReadUInt(8)), '.'
		end
	end)
	:SetLocal(250)

chat.Register 'Cards'
	:Write(function(pl, card)
		net.WritePlayer(pl)
		net.WriteString(card)
		hook.Call('rpusedgame', GAMEMODE, pl, "Cards", card)
	end)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return col.Red, '[', col.Pink, 'Карты', col.Red, '] ', pl:GetJobColor(), pl:Name() .. ' ', rp.col.White, 'вытянул ', col.Pink, net.ReadString(), col.White, '.'
		end
	end)
	:SetLocal(250)

chat.Register 'try'
	:Write(function(pl, text, card)
		net.WritePlayer(pl)
		net.WriteString(text)
		net.WriteString(card)
	end)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return col.Red,  pl:GetJobColor(), pl:Name() .. ' ', rp.col.White, ' ', col.Pink, net.ReadString() , ' [ ', net.ReadString(), ' ] ', col.White, '.'
		end
	end)
	:SetLocal(250)
	
	chat.Register 'Coin'
	:Write(function(pl, card)
		net.WritePlayer(pl)
		net.WriteString(card)
		hook.Call('rpusedgame', GAMEMODE, pl, "Coin", card)
	end)
	:Read(function()
		local pl = net.ReadPlayer()
		if IsValid(pl) then
			return col.Red, '[', col.Pink, 'Монетка', col.Red, '] ', pl:GetJobColor(), pl:Name() .. ' ', rp.col.White, 'подбросил и выпало ', col.Pink, net.ReadString(), col.White, '.'
		end
	end)
	:SetLocal(250)
