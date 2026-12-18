-- oink.industries
-- lua source: addons/badmin/lua/ba/plugins/viewstaff.lua
ba.cmd.Create('viewstaff', function(pl)
	local data = {}
	for _, v in ipairs(player.GetAll()) do
		if v:IsAdmin() and not v:IsRoot() then
			local stat = (v:IsAFK() and 'АФК ' or 'Активен ') .. ba.str.FormatTime(v:AFKTime())
			data[#data + 1] = {v:Name(), v:SteamID(), v:GetRank(), stat}
		end
	end

	local send = util.Compress(pon.encode(data))
	local size = send:len()

	net.Start('ba.ViewStaff')
		net.WriteUInt(size, 16)
		net.WriteData(send, size)
	net.Send(pl)
end)
:SetIcon('icon16/calculator_add.png')
:SetHelp('Список администрации онлайн')

if SERVER then util.AddNetworkString('ba.ViewStaff') return end

net.Receive('ba.ViewStaff', function()
	local size = net.ReadUInt(16)
	local data = pon.decode(util.Decompress(net.ReadData(size)))

	local translate = {
		['dmoderator'] = 'Донатный модератор',
		['dadmin'] = 'Донатный админ',
		['sadmind'] = 'Донатный суперадмин',
		['sponsor'] = 'Спонсор',
		['helper'] = 'Персонал проекта',
		['moderator'] = 'Персонал проекта',
		['admin'] = 'Персонал проекта',
		['stadmin'] = 'Персонал проекта',
		['operator'] = 'Персонал проекта',
		['superadmin'] = 'Персонал проекта',
		['sudoroot'] = 'Персонал проекта'
	}

	local menu = ui.Create('ui_frame', function(self)
		self:SetSize(800, 600)
		self:SetTitle("Администрация онлайн")
		self:Center()
		self:MakePopup()
	end)

	local lblsearch = ui.Create('DLabel', function(self, p)
		self:SetPos(10, p:GetTall() - 29)
		self:SetZPos(10)
		self:SetText('Поиск:')
	end, menu)

	local admlist = ui.Create('DListView', function(self, p)
		self:DockMargin(0,0,0, 32)
		self:Dock(FILL)
		self:SetSize(p:GetWide(), p:GetTall() - 35)
		self:SetMultiSelect(false)
		self:AddColumn('Ник и SteamID')
		self:AddColumn('Привилегия'):SetFixedWidth(210)
		self:AddColumn('Активность'):SetFixedWidth(130)
		self:SetHeaderHeight(26)
	end, menu)

	local searchbox = ui.Create('DTextEntry', function(self, p)
		self:SetPos(70, p:GetTall() - 30)
		self:SetSize(p:GetWide() - 90, 25)
		self:SetFont('ui.22')
	end, menu)

	admlist.OnRowSelected = function(p, line)
		local color_green = Color(175, 255, 175)
		local color_grey = Color(190, 190, 190)
		local row = admlist:GetLine(line)
		local log = row:GetColumnText(1) .. ' | ' ..  row:GetColumnText(2) .. ' | ' .. row:GetColumnText(3)
		local menu = ba.ui.DermaMenu()

		if (admlist:GetLine(1):GetColumnText(1) ~= 'Поиск не дал результатов!') and (admlist:GetLine(1):GetColumnText(1) ~= 'Никого из админов нет в сети =(') then
			menu:AddOption('Скопировать', function() 
				SetClipboardText(log)
				chat.AddText(color_white, 'Строка скопирована: ', color_green, row:GetColumnText(1), color_white, ' | ', color_green, row:GetColumnText(2), color_white, ' | ', color_grey, row:GetColumnText(3))
			end)

			for k, v in SortedPairs(row.Copy or {}) do
				menu:AddOption('Скопировать ' .. k, function() 
					SetClipboardText(v)
					chat.AddText(color_white, 'Скопировано: ', color_green, k, color_grey, ' (', v, ')')
				end)
			end
		else
			local red = Color(255, 0, 0)
			menu:AddOption('Скопировать', function() 
				chat.AddText(red, 'Что ты собрался копировать чувак?? Вызвать дурку?')
			end)
		end
		menu:Open()
	end

	admlist.LastSearch = ''
	admlist.Clear = function()
		for k, v in ipairs(admlist:GetLines()) do
			admlist:RemoveLine(k)
		end
	end

 	admlist.Search = function(self, find)
		for k, v in ipairs(data) do
			local line = {v[1] .. ' (' .. v[2] .. ')'}
			line[2] = translate[v[3]] .. ' (' .. v[3] .. ')'
			line[3] = v[4]

			if string.find(line[1]:lower(), find:lower(), 1, true) then
				admlist:AddLine(unpack(line)).Copy = {SteamID = v[2]}
			elseif string.find(line[2]:lower(), find:lower(), 1, true) then
				admlist:AddLine(unpack(line)).Copy = {SteamID = v[2]}
			elseif string.find(line[3]:lower(), find:lower(), 1, true) then
				admlist:AddLine(unpack(line)).Copy = {SteamID = v[2]}
			end
		end

		if (!admlist:GetLine(1)) then
			admlist:AddLine('Поиск не дал результатов!')
		end
	end

 	admlist.Think = function(self)
		local tosearch = string.Trim(searchbox:GetValue())
		if (tosearch ~= '') and (tosearch ~= self.LastSearch) then
			self:Clear()
			self:Search(tosearch)
			self.LastSearch = tosearch
		elseif (tosearch == '') and (tosearch ~= self.LastSearch) then
			self:Clear()
			self.Full(true)
			self.LastSearch = tosearch
		end
	end 

	admlist.Full = function(self, find)
		for k, v in pairs(data) do
			local line = {v[1] .. ' (' .. v[2] .. ')', translate[v[3]] .. ' (' .. v[3] .. ')', v[4]}
			admlist:AddLine(unpack(line)).Copy = {SteamID = v[2]}
		end

		if table.IsEmpty(data) then admlist:AddLine('Никого из админов нет в сети =(') end
	end
	admlist.Full()
end)
