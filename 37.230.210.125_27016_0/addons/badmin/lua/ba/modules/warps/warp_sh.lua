-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/warps/warp_sh.lua
term.Add('setpostp', '# установил точку телепорта.')
term.Add('admopentppos', '# открыл точку телепорта. Для телепортации используйте — #.')
term.Add('admclosetppos', '# закрыл точку телепорта.')
term.Add('limit', 'Количество активаций исчерпано. Точка телепорта закрыта автоматически.')
term.Add('limitpl', 'Набор участников закончен. Точка телепорта закрыта!')
term.Add('tplimit', 'Вы уже были телепортированы ранее!')
term.Add('tptowarp', 'Вы были телепортированы.')
term.Add('warpcl', 'Точка телепорта закрыта.')
term.Add('plsclwarp', 'Сначала закройте точку телепорта!')
term.Add('plsaddwarp', 'Сначала установите точку телепорта!')
term.Add('warpname', 'Название телепорта — #')

local fr
ba.cmd.Create('warpsettings')
:RunOnClient(function(pl) 
	if IsValid(fr) then fr:Remove() end
	local ply = LocalPlayer()

	fr = ui.Create('ui_frame', function(self)
		self:SetSize(380, 366.5)
		self:SetTitle('Настройки точки телепорта')
		self:Center()
		self:MakePopup()
	end)

	local setpos = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 29.8)
		self:SetText('Установить точку телепорта')
		self.DoClick = function(self)
			RunConsoleCommand('ba', 'settppos')
		end
	end, fr)	

	local iventstart = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 58)
		self:SetText('Открыть точку телепорта')
		self.DoClick = function(self)
			RunConsoleCommand('ba', 'opentppos')
		end
	end, fr)

	local delpos = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 87)
		self:SetText('Удалить точку телепорта')
		self.DoClick = function(self)
			RunConsoleCommand('ba', 'closetppos')
		end
	end, fr)

	local clearsettings = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 116)
		self:SetText('Очистить доп. настройки')
		self.DoClick = function(self)
 			net.Start('setprp')
				net.WriteString('remove')
				net.WriteBool(true)
			net.SendToServer() 

			ply:ChatPrint('Доп. настройки очищены.')
		end
	end, fr)	

	local limituse = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 250)
		self:SetText('Ограничение на исп. одним игроком')
		self.DoClick = function(self)
			ply:ChatPrint('Ограничение включено!')

 			net.Start('setprp')
				net.WriteString('ogr')
				net.WriteBool(true)
			net.SendToServer() 
		end
	end, fr)

	local opov = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 279)
		self:SetText('Включить улучшенное оповещение игроков')
		self.DoClick = function(self)
			ply:ChatPrint('Оповещение включено!')

			net.Start('setprp')
				net.WriteString('opov')
				net.WriteBool(true)
			net.SendToServer()
		end
	end, fr)

	local settings = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 307.5)
		self:SetText('Показать активные настройки')
		self.DoClick = function(self)
			RunConsoleCommand('ba', 'viewset')
		end
	end, fr)

	local clear = ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 336)
		self:SetText('Открыть лист участников')
		self.DoClick = function(self)
			RunConsoleCommand('ba', 'members')
		end
	end, fr)

	local wep = ui.Create('DButton', function(self)
		self:SetSize(270, 30)
		self:SetPos(379.5, 29.8)
		self:SetText('Забрать все оружие (доп.)')
		self.DoClick = function(self)
			ply:ChatPrint('Оружие автоматически забирается!')

			net.Start('setprp')
				net.WriteString('weap')
				net.WriteBool(true)
			net.SendToServer()
		end
	end, fr)

	local mute = ui.Create('DButton', function(self)
		self:SetSize(270, 30)
		self:SetPos(379.5, 58)
		self:SetText('Мут голос. чата (доп.)')
		self.DoClick = function(self)
			ply:ChatPrint('Мут голосового чата включен!')

			net.Start('setprp')
				net.WriteString('mute')
				net.WriteBool(true)
			net.SendToServer()
		end
	end, fr)

	local rhp = ui.Create('DButton', function(self)
		self:SetSize(270, 30)
		self:SetPos(379.5, 86.2)
		self:SetText('Выдать HP в радиусе (доп.)')
		self.DoClick = function(r)
			ui.StringRequest('Выдать HP в радиусе', 'Укажите радиус (в цифрах)', '', function(r)
				if (!isnumber(tonumber(r))) then ply:ChatPrint('Используйте только числа!') return end
				ui.StringRequest('Выдать HP в радиусе', 'Укажите HP (в цифрах)', '', function(h)
					if (!isnumber(tonumber(h))) then ply:ChatPrint('Используйте только числа!') return end
					RunConsoleCommand('ba', 'rsethp', r, h)
				end)
			end)
		end
	end, fr)

	local rharm = ui.Create('DButton', function(self)
		self:SetSize(270, 30)
		self:SetPos(379.5, 114.2)
		self:SetText('Выдать ARM в радиусе (доп.)')
		self.DoClick = function(r)
			ui.StringRequest('Выдать ARM в радиусе', 'Укажите радиус (в цифрах)', '', function(r)
				if (!isnumber(tonumber(r))) then ply:ChatPrint('Используйте только числа!') return end
				ui.StringRequest('Выдать ARM в радиусе', 'Укажите ARM (в цифрах)', '', function(a)
					if (!isnumber(tonumber(a))) then ply:ChatPrint('Используйте только числа!') return end
					RunConsoleCommand('ba', 'rsetarm', r, a)
				end)
			end)
		end
	end, fr)
	
	

	local dop = ui.Create('DButton', function(self)
		self.go = false
		self:SetSize(29, 336)
		self:SetPos(350, 29)
		self:SetText('>')
		self.DoClick = function(self)
			if self.go then
				fr:SizeTo(650, 366.5, 0.175, 0, 0.25)
				self.go = false
			else
				fr:SizeTo(380, 366.5, 0.175, 0, 0.25)
				self.go = true
			end
		end
	end, fr)

	local info = ui.Create('DLabel', function(self, p)
		self:SetPos(70, 149)
		self:SetZPos(110)
		self:SetText('Доп. настройки телепорта')
		self:SizeToContents()
	end, fr)

	local hpset = ui.Create('DTextEntry', function(self, p)
		self:SetSize(110, 30)
		self:SetPos(9.1, 179)
		self:SetPlaceholderText('HP SET')
		self:SetPlaceholderColor(Color(179, 30, 48, 175))
		self:SetFont('ui.22')
		self.OnEnter = function(self)
			if (!isnumber(tonumber(self:GetValue()))) then
				ply:ChatPrint('Используйте только числа!')
				return
			elseif tonumber(self:GetValue()) > 300 or tonumber(self:GetValue()) <= 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 300%! Минимальное значение: 1%!')
				return
			else
				ply:ChatPrint('SetHP при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('hp')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
 
			end
		end
		self.OnLoseFocus = function(self)
			if (!isnumber(tonumber(self:GetValue()))) then
				return
			elseif tonumber(self:GetValue()) > 300 or tonumber(self:GetValue()) <= 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 300%! Минимальное значение: 1%!')
				return
			else
				ply:ChatPrint('SetHP при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('hp')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end
		end
	end, fr)

	local armset = ui.Create('DTextEntry', function(self, p)
		self:SetSize(110, 30)
		self:SetPos(119.1, 179)
		self:SetPlaceholderText('ARM SET')
		self:SetPlaceholderColor(Color(0, 0, 255, 175))
		self:SetFont('ui.22')
		self.OnEnter = function(self, pl)
			if (!isnumber(tonumber(self:GetValue()))) then
				ply:ChatPrint('Используйте только числа!')
				return
			elseif tonumber(self:GetValue()) > 500 or tonumber(self:GetValue()) < 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 500%! Минимальное значение: 0%!')
				return
			else
				ply:ChatPrint('SetARM при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('arm')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end 
		end
		self.OnLoseFocus = function(self)
			if (!isnumber(tonumber(self:GetValue()))) then
				return
			elseif tonumber(self:GetValue()) > 300 or tonumber(self:GetValue()) < 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 300%! Минимальное значение: 0%!')
				return
			else
				ply:ChatPrint('SetARM при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('arm')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end
		end
	end, fr)

	local foodset = ui.Create('DTextEntry', function(self, p)
		self:SetSize(110, 30)
		self:SetPos(229.1, 179)
		self:SetPlaceholderText('FOOD SET')
		self:SetPlaceholderColor(Color(31, 122, 50, 175))
		self:SetFont('ui.22')
		self.OnEnter = function(self, pl)
			if (!isnumber(tonumber(self:GetValue()))) then
				ply:ChatPrint('Используйте только числа!')
				return
			elseif tonumber(self:GetValue()) > 100 or tonumber(self:GetValue()) <= 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 100%! Минимальное значение: 1%!')
				return
			else
				ply:ChatPrint('SetFOOD при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('food')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end
		end
		self.OnLoseFocus = function(self)
			if (!isnumber(tonumber(self:GetValue()))) then
				return
			elseif tonumber(self:GetValue()) > 300 or tonumber(self:GetValue()) <= 0 and not ply:HasAccess('*') then
				ply:ChatPrint('Максимальное значение: 300%! Минимальное значение: 1%!')
				return
			else
				ply:ChatPrint('SetFOOD при тп установлено на ' .. self:GetValue() .. '%')

				net.Start('setprp')
					net.WriteString('food')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end
		end
	end, fr)

	local limitset = ui.Create('DTextEntry', function(self, p)
		self:SetSize(110, 30)
		self:SetPos(9.1, 209)
		self:SetPlaceholderText('LIMIT SET')
		self:SetFont('ui.22')
		self.OnEnter = function(self, pl)
			if (!isnumber(tonumber(self:GetValue()))) then
				ply:ChatPrint('Используйте только числа!')
				return
			else
				ply:ChatPrint('Количество активаций команды установлено на ' .. self:GetValue() .. ' раз(а)')

				net.Start('setprp')
					net.WriteString('limit')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()
			end
		end
		self.OnLoseFocus = function(self)
			if (!isnumber(tonumber(self:GetValue()))) then
				return
			else
				ply:ChatPrint('Количество активаций команды установлено на ' .. self:GetValue() .. ' раз(а)')

				net.Start('setprp')
					net.WriteString('limit')
					net.WriteBool(false)
					net.WriteUInt(self:GetValue(), 16)
				net.SendToServer()		
			end
		end
	end, fr)

	local namepos = ui.Create('DTextEntry', function(self, p)
		self:SetSize(220, 30)
		self:SetPos(119.1, 209)
		self:SetPlaceholderText('NAME SET')
		self:SetFont('ui.22')
		self.OnEnter = function(self, pl)
			if #self:GetValue() < 1 then return end
			ply:ChatPrint('Название точки телепорта: ' .. self:GetValue())

			net.Start('setprp') 
				net.WriteString(self:GetValue())
				net.WriteBool(true)
			net.SendToServer()
		end
		self.OnLoseFocus = function(self)
			if #self:GetValue() < 1 then return end
			ply:ChatPrint('Название точки телепорта: ' .. self:GetValue())

			net.Start('setprp') 
				net.WriteString(self:GetValue())
				net.WriteBool(false)
			net.SendToServer()
		end
	end, fr)

end)
:SetFlag('j')
:SetHelp('Открыть меню настроек точки телепорта')
:AddAlias('ws')

net.Receive('dmitriybenzovoz', function()
	local pl = LocalPlayer()
	local cr = cr or 0 
	local scrw, scrh = ScrW(), ScrH()
	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('Открыта точка телепорта!')
		self:SetSize(350.6, 60)
		self:SetPos(scrw / 2.5, scrh / 80)
		self:ShowCloseButton(true)
	end)

	ui.Create('DButton', function(self)
		self:SetSize(350, 30)
		self:SetPos(0, 30)
		self:SetText('Телепортироваться')
		self.DoClick = function(self)
			if (CurTime() > cr + 1.5) then
				RunConsoleCommand('ba', 'tppos')
				cr = CurTime()
			end
		end
	end, fr)
end)

net.Receive('memlist', function()
	if IsValid(fr) then fr:Remove() end
	local size = net.ReadUInt(16)
	local memlist = pon.decode(util.Decompress(net.ReadData(size)))

	local scrw, scrh = ScrW(), ScrH()
	fr = ui.Create('ui_frame', function(self)
		self:SetSize(529.2, 525)
		self:SetTitle('Участники')
		self:Center()
		self:MakePopup()
	end)

	local list = ui.Create('DListView', function(self, p)
		self:DockMargin(0,0,0, 32)
		self:Dock(FILL)
		self:SetSize(p:GetWide(), p:GetTall() - 35)
		self:SetMultiSelect(false)
		self:AddColumn('Данные')
		self:SetHeaderHeight(25)
	end, fr)

	local lbl = ui.Create('DLabel', function(self, p)
		self:SetPos(10, fr:GetTall() - 29)
		self:SetZPos(10)
		self:SetText('Поиск:')
	end, fr)

	local txt = ui.Create('DTextEntry', function(self, p)
		self:SetPos(70, p:GetTall() - 30)
		self:SetSize(p:GetWide() - 90, 25)
		self:SetFont('ui.22')
	end, fr)

 	list.OnRowSelected = function(parent, line)
	local row 		= list:GetLine(line)
	local log 		= row:GetColumnText(1)
	local menu 		= ui.DermaMenu()

	for k, v in SortedPairs(row.Copy or {}) do
		menu:AddOption('Кикнуть с ивента ' .. v, function()
			net.Start('setprp') 
				net.WriteString(v)
				net.WriteBool(false)
			net.SendToServer()

			list:Clear()
			memlist[v] = nil
			list:Full()
		end)
		menu:AddOption('Скопировать SteamID ' .. v, function()
			SetClipboardText(v)
			LocalPlayer():ChatPrint(k .. ' (' .. v .. ') скопирован.')
		end)
	end
		menu:Open()
	end 

	list.LastSearch = ''
	list.Clear = function(self)
		for k, v in ipairs(list:GetLines()) do
			list:RemoveLine(k)
		end
	end
	list.Search = function(self, find)
		for k, v in SortedPairs(memlist) do
			local line = {v.Nick .. ' (' .. v.SteamID .. ')'}
			if string.find(line[1]:lower(), find:lower(), 1, true) then
				list:AddLine(unpack(line)).Copy = {SteamID = v.SteamID}
			end	
		end
		if (!list:GetLine(1)) then
			list:AddLine('Поиск не дал результатов :(')
		end
	end
	list.Think = function(self)
		local tosearch = string.Trim(txt:GetValue())
		if (tosearch ~= '') and (tosearch ~= self.LastSearch) then
			self:Clear()
			self:Search(tosearch)
			self.LastSearch = tosearch
		elseif (tosearch == '') and (tosearch ~= self.LastSearch) then
			self:Clear()
			self.Full()
			self.LastSearch = tosearch
		end
	end
	list.Full = function(self)
		for k, v in pairs(memlist) do
			local line = {v.Nick .. ' (' .. v.SteamID .. ')'}
			list:AddLine(unpack(line)).Copy = {SteamID = v.SteamID}
		end
	end

	if table.IsEmpty(memlist) then
		list:AddLine('Лист участников пуст :(')
	end

	list:Full()
end)
