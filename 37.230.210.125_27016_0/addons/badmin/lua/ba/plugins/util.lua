-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/util.lua
-------------------------------------------------
-- Bots
-------------------------------------------------
ba.cmd.Create('Bots', function(pl, args)
	for i = 1, tonumber(args.number) do
		RunConsoleCommand('bot')
	end
end)
:AddParam('string', 'number')
:SetFlag '*'
:SetHelp 'Заспавнить роботов'

ba.cmd.Create('KickBots', function(pl)
	for k, v in ipairs(player.GetBots()) do
		v:Kick()
	end
end)
:SetFlag '*'
:SetHelp 'Кикнуть всех роботов'


ba.cmd.Create('PO')
:RunOnClient(function(args)
		ba.ui.OpenURL('https://fastrp.ru/bans?q=' .. ba.InfoTo32(args.target))
 
end)
:AddParam('player_steamid', 'target')
:SetFlag('m')
:SetHelp('Show\'s a players previous bans')

-------------------------------------------------
-- Lookup
-------------------------------------------------
if (SERVER) then
	util.AddNetworkString('ba.Lookup')
end

local fr
local ranks = {
	['user'] = 'icon16/user.png',
	['vip'] = 'icon16/heart.png',
	['dmoderator'] = 'icon16/heart_add.png',
	['dadmin'] = 'icon16/star.png',
	['sadmind'] = 'icon16/award_star_silver_2.png',
	['helper'] = 'icon16/user_add.png',
	['moderator'] = 'icon16/shield.png',
	['admin'] = 'icon16/shield_add.png',
	['stadmin'] = 'icon16/award_star_gold_3.png',
	['operator'] = 'icon16/award_star_add.png',
	['sponsor'] = 'icon16/money_dollar.png',
	['superadmin'] = 'icon16/lightning_add.png',
	['globaladmin'] = 'icon16/world.png',
	['sudoroot'] = 'icon16/tux.png',
    ['root'] = 'icon16/user.png',
}

ba.cmd.Create('lookup', function(pl, args)
	local tbl = {
		name = args.target:Name(),
		stm = args.target:SteamID(),
		group = args.target:GetRank(),
		time = ba.str.FormatTime(args.target:GetPlayTime())
	}
	
	local data = util.TableToJSON(tbl)
	local size = #data
 	net.Start('ba.Lookup')
		net.WriteUInt(size, 16)
		net.WriteString(data)
	net.Send(pl)
end)
:AddParam('player_entity', 'target')
:SetFlag('u')
:SetHelp('Показывает информацию об игроке\n/lookup <Ник/SteamID>')
:AddAlias('l')

:RunOnClient(function(args)
	net.Receive('ba.Lookup', function(len)
 		local size = net.ReadUInt(16)
		local columns = util.JSONToTable(net.ReadString())
		if (IsValid(fr)) then fr:Remove() end

		fr = ui.Create('ui_frame', function(self)
			self:SetSize(427.5, 208)
			self:SetTitle("Информация об игроке")
			self:Center()
			self:SetDraggable(true)
			self:MakePopup()
		end)

		local info = ui.Create('ui_scrollpanel', function(self, p)
			self:Dock(FILL)
			self:SetSize(610, 120)
		end, fr)

		local player = ui.Create('ui_panel')
		player:SetSkin('SUP')
		player:SetSize(fr:GetWide(), fr:GetTall() - 35)

		local line = {columns.name .. ' (' .. columns.stm .. ')'}
	 
		local time = os.time() + 10800
   	 	local date = os.date("!%H:%M:%S - %d/%m/%Y", time)

		local j = ui.Label('Ник: ' .. columns.name, 'ui.22', 25, 5,  player)
		local h = ui.Label('SteamID: ' .. columns.stm, 'ui.22', 25, 27,  player)
		local f = ui.Label('Привилегия: ' .. columns.group, 'ui.22', 25, 48,  player)
		local a = ui.Label('Наигранное время: ' .. columns.time, 'ui.22', 25, 69,  player)
		local dat = ui.Label('[MSK] Дата: ' .. date, 'ui.22', 25, 91,  player)
		local x = ui.Create('DImage', function(self)
			self:SetPos(5, 8)
			self:SetImage('icon16/user_red.png')
			self:SetSize(16, 16)
		end, player)
		local w = ui.Create('DImage', function(self)
			self:SetPos(5, 73.5)
			self:SetImage('icon16/application_form.png')
			self:SetSize(16, 16)
		end, player)
			local i = ui.Create('DImage', function(self)
			self:SetPos(5, 51)
			self:SetImage((ranks[columns.group] or 'icon16/user.png'))
			self:SetSize(16, 16)
		end, player)
			local q = ui.Create('DImage', function(self)
			self:SetPos(5, 30.5)
			self:SetImage('icon16/user_edit.png')
			self:SetSize(16, 16)
		end, player)
			local da = ui.Create('DImage', function(self)
			self:SetPos(5, 95.5)
			self:SetImage('icon16/clock.png')
			self:SetSize(16, 16)
		end, player)
			local b = ui.Create('DButton', function(self)
			self:SetSize(172, 30)
			self:SetPos(0, 115)
			self:SetText('Скопировать SteamID')
			self.DoClick = function()
				SetClipboardText(columns.stm)
				LocalPlayer():ChatPrint('Скопирован STEAMID — ' .. unpack(line))
			end
		end, player)
			local ws = ui.Create('DButton', function(self)
			self:SetSize(246, 30)
			self:SetPos(171, 115)
			self:SetText('Скопировать ссылку на профиль')
			self.DoClick = function()
				SetClipboardText('https://steamcommunity.com/profiles/' .. util.SteamIDTo64(columns.stm))
				LocalPlayer():ChatPrint('Скопирована ссылка на профиль Steam.')
			end
		end, player)
			local gs = ui.Create('DButton', function(self)
			self:SetSize(417, 30)
			self:SetPos(0, 143)
			self:SetText('Скопировать Ник и SteamID')
			self.DoClick = function()
				SetClipboardText(columns.name .. '(' .. columns.stm .. ')')
				LocalPlayer():ChatPrint('Строка скопирована — ' .. unpack(line))
			end
		end, player)
		info:AddItem(player)
	end)
end)


-------------------------------------------------
-- Cloaked
-------------------------------------------------
function CloakThink()
	local active = false
	for _, pl in ipairs(player.GetHumans()) do
		if pl:GetNWInt('cloaked', 0) ~= 1 then continue end
		active = true
		local wep = pl:GetActiveWeapon()
		if not IsValid(wep) or wep == pl.bAdmin_CloakWeapon then continue end
		pl.bAdmin_CloakWeapon = wep
		wep:SetNoDraw(true)
		if wep:GetClass() == 'weapon_physgun' then
			for _, beam in ipairs(ents.FindByClass('physgun_beam')) do
				if beam:GetParent() == pl then beam:SetNoDraw(true) end
			end
		end
	end
	if not active then hook.Remove('Think', 'bAdmin_Cloak') end
end

term.Add('PlayerEnableCloak', '# сделал себе невидимым.')
term.Add('PlayerDisableCloak', '# сделал себе видимым.')

local function manualCloak(pl, hide)
	pl:SetNoDraw(hide)
	pl:SetNWInt('cloaked', hide and 1 or 0)
	pl.bAdmin_CloakWeapon = nil
	pl.ExtraFlagCloak = hide and not pl:HasFlag('*') or nil
	for _, wep in ipairs(pl:GetWeapons()) do wep:SetNoDraw(hide) end
	for _, beam in ipairs(ents.FindByClass('physgun_beam')) do
		if beam:GetParent() == pl then beam:SetNoDraw(hide) end
	end
	if hide then hook.Add('Think', 'bAdmin_Cloak', CloakThink) end
end

hook.Add('ExtraFlags_Loaded', 'ba.RevokeManualCloak', function()
	for _, pl in ipairs(player.GetHumans()) do
		if pl.ExtraFlagCloak and not rp.ExtraFlags.Has(pl, 'dev_commands') then
			if pl.NoclipCloak then pl.ExtraFlagCloak = nil else manualCloak(pl, false) end
		end
	end
end)

ba.cmd.Create('Cloak', function(pl, args)
	manualCloak(pl, true)
	return ba.notify_staff(term.Get('PlayerEnableCloak'), pl)
end)
 :SetFlag '*'
 :SetHelp 'Enable Cloaked.'

ba.cmd.Create('UnCloak', function(pl, args)
	manualCloak(pl, false)
	return ba.notify_staff(term.Get('PlayerDisableCloak'), pl)
end)
 :SetFlag '*'
 :SetHelp 'Disable Cloaked.'



local white = Color(200,200,200)
ba.cmd.Create('Who', function(pl, args)
	--ba.notify(pl, term.Get('SeeConsole'))
end)
:RunOnClient(function(args)
	MsgC(white, '--------------------------------------------------------\n')
	MsgC(white, '          SteamID      |      Name      |      Rank\n')
	MsgC(white, '--------------------------------------------------------\n')

	for k, v in ipairs(player.GetAll()) do
		local id 	= v:SteamID()
		local nick 	= v:Name()
		local text 	= string.format("%s%s %s%s ", id, string.rep(" ", 2 - id:len()), nick, string.rep(" ", 20 - nick:len()))
		text 		= text .. v:GetRank()
		MsgC(white, text .. '\n')
	end
end)
:SetHelp('Show\'s the ranks for all users online')
-------------------------------------------------
-- Godded
-------------------------------------------------
-- term.Add('AdminGoddedSelf', '# включил себе бессмертие.')
-- term.Add('PlayerIsGodSelf', 'Бессмертие уже включено.')
-- term.Add('AdminDisableGodPlayer', '# выключил # бессмертие.')
-- term.Add('PlayerIsNotGodded', 'У # бессмертие уже выключено.')
-- term.Add('AdminUnGoddedSelf', '# выключил себе бессмертие.')
-- term.Add('PlayerIsNotGodSelf', 'Бессмертие уже выключено.')

-- ba.cmd.Create('god', function(pl, args)
-- 	if (not pl:HasGodMode()) then
-- 		pl:GodEnable()
-- 		return ba.notify_staff(term.Get('AdminGoddedSelf'), pl)
-- 	end
-- 	return ba.notify_err(pl, term.Get('PlayerIsGodSelf'))
-- end)
-- :SetFlag 'A'
-- :SetHelp 'Enable godmode.'

-- ba.cmd.Create('ungod', function(pl, args)
-- 	if (args.targets == nil) then
-- 		if pl:HasGodMode() then
-- 			pl:GodDisable()
-- 			return ba.notify_staff(term.Get('AdminUnGoddedSelf'), pl)
-- 		end
-- 		return ba.notify_err(pl, term.Get('PlayerIsNotGodSelf'))
-- 	end

-- 	for k, v in ipairs(args.targets) do
-- 		if pl:HasGodMode() then
-- 			v:GodDisable()
-- 			return ba.notify_staff(term.Get('AdminDisableGodPlayer'), pl, v)
-- 		end
-- 		return ba.notify_err(pl, term.Get('PlayerIsNotGodded'), v)
-- 	end
-- end)
-- :AddParam('player_entity_multi', 'targets', 'optional')
-- :SetFlag 'A'
-- :SetHelp 'Disable godmode.'
-------------------------------------------------
-- Cloaked
-------------------------------------------------
-- function CloakThink()
--     for _, v in ipairs(player.GetAll()) do
--         local ActiveWeapon = v:GetActiveWeapon()
--         if ActiveWeapon:IsValid() and ActiveWeapon ~= v.bAdmin_CloakWeapon then
--             v.bAdmin_CloakWeapon = ActiveWeapon
--             ActiveWeapon:SetNoDraw(true)

            -- if ActiveWeapon:GetClass() == 'weapon_physgun' then
            --     for a,b in ipairs(ents.FindByClass('physgun_beam')) do
            --         if b:GetParent() == v then
            --             b:SetNoDraw(true)
            --         end
            --     end
            -- end
--         end
--     end
-- end

-- term.Add('PlayerEnableCloak', '# сделал себе невидимым.')
-- term.Add('PlayerDisableCloak', '# сделал себе видимым.')

	-- ba.cmd.Create('Cloak', function(pl, args)
	-- 	pl:SetNoDraw(true)
	-- 	pl:SetNWInt('cloaked', 1)

	-- 	for _, v in ipairs(pl:GetWeapons()) do
	-- 		v:SetNoDraw(true)
	-- 	end

		-- for _, v in ipairs(ents.FindByClass('physgun_beam')) do
		-- 	if v:GetParent() == pl then
		-- 		v:SetNoDraw(true)
		-- 	end
		-- end

	-- 	hook.Add('Think', 'bAdmin_Cloak', CloakThink)

	-- 	return ba.notify_staff(term.Get('PlayerEnableCloak'), pl)
	-- end)
	-- :SetFlag 'A'
	-- :SetHelp 'Enable Cloaked.'

	-- ba.cmd.Create('UnCloak', function(pl, args)
	-- 	pl:SetNoDraw(false)
	-- 	pl:SetNWInt('cloaked', 0)

	-- 	for _, v in pairs(pl:GetWeapons()) do
	-- 		v:SetNoDraw(false)
	-- 	end

		-- for _, v in pairs(ents.FindByClass('physgun_beam')) do
		-- 	if v:GetParent() == pl then
		-- 		v:SetNoDraw(false)
		-- 	end
		-- end

	-- 	pl.bAdmin_CloakWeapon = nil

	-- 	hook.Remove('Think', 'bAdmin_Cloak')

	-- 	return ba.notify_staff(term.Get('PlayerEnableCloak'), pl)
	-- end)
	-- :SetFlag 'A'
	-- :SetHelp 'Disable Cloaked.'
