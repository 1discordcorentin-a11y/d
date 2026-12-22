-- oink.industries
-- lua source: addons/script_eventmenu/lua/eventmenu/cl_live.lua
local frame, picker, dialog, manager, state, draft
local phases = {draft = 'Настройка', collect = 'Сбор участников', running = 'Ивент идёт', none = 'Нет активного ивента'}

function eventmenu.SendWhenReady(channel, write)
	local timerName = channel .. '.Ready'
	local deadline = SysTime() + 5
	local function send()
		if util.NetworkStringToID(channel) ~= 0 then
			timer.Remove(timerName)
			net.Start(channel)
			if write then write() end
			net.SendToServer()
		elseif SysTime() >= deadline then
			timer.Remove(timerName)
			chat.AddText(ui.col.Red, '[Ивенты] ', ui.col.White, 'Меню ещё не синхронизировалось. Откройте его снова.')
		end
	end
	timer.Create(timerName, 0.1, 0, send)
	send()
end

local function action(name, write)
	local id = state and state.id or 0
	eventmenu.SendWhenReady('eventmenu.Action', function()
		net.WriteString(name)
		net.WriteUInt(id, 32)
		if write then write() end
	end)
end

local function targetAction(name, id)
	action(name, function() net.WriteUInt(id, 16) end)
end

local function label(parent, text, font, height, color)
	local item = ui.Create('DLabel', parent)
	item:Dock(TOP)
	item:SetTall(height or 24)
	item:SetFont(font or 'ui.18')
	item:SetTextColor(color or ui.col.OffWhite)
	item:SetText(text)
	return item
end

local function button(parent, text, callback, primary)
	local item = ui.Create('ui_button', parent)
	item:Dock(TOP)
	item:DockMargin(0, 0, 0, 6)
	item:SetTall(36)
	item:SetText(text)
	item.DoClick = callback
	if primary then
		local normal, hovered = Color(40, 76, 148), Color(53, 96, 180)
		item.Paint = function(self, w, h)
			if self:GetDisabled() then
				derma.SkinHook('Paint', 'Button', self, w, h)
			else
				draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and hovered or normal)
			end
		end
	end
	return item
end

local function entry(parent, value, placeholder)
	local item = ui.Create('DTextEntry', parent)
	item:Dock(TOP)
	item:DockMargin(0, 0, 0, 6)
	item:SetTall(32)
	item:SetFont('ui.18')
	item:SetText(value or '')
	item:SetPlaceholderText(placeholder or '')
	return item
end

local function section(parent)
	local item = ui.Create('ui_panel', parent)
	item:DockPadding(12, 8, 12, 8)
	return item
end

local function window(title, width, height)
	local panel = ui.Create('ui_frame')
	panel:SetTitle(title)
	panel:SetSize(math.min(width, ScrW() - 24), math.min(height, ScrH() - 24))
	panel:DockPadding(12, 38, 12, 10)
	panel:Center()
	panel:MakePopup()
	return panel
end

local function prompt(title, message, choices)
	if IsValid(dialog) then dialog:Remove() end
	local panel = window(title, 420, 98 + #choices * 42)
	dialog = panel
	panel:SetZPos(20)
	local heading = label(panel, message, 'ui.18', 40)
	heading:SetWrap(true)
	for index, choice in ipairs(choices) do
		button(panel, choice[1], function()
			panel:Close()
			if choice[2] then choice[2]() end
		end, index == 1)
	end
end

local function weaponName(class, stored)
	if eventmenu.NativeWeapons[class] then return eventmenu.NativeWeapons[class] end
	stored = stored or weapons.GetStored(class)
	local name = stored and stored.PrintName
	return isstring(name) and name ~= '' and language.GetPhrase(name) or class
end

local function weaponCatalog()
	local catalog = {}
	for class, name in pairs(eventmenu.NativeWeapons) do catalog[#catalog + 1] = {class = class, name = name} end
	for _, stored in ipairs(weapons.GetList()) do
		local class = stored.ClassName
		if class and class ~= eventmenu.Hands and not eventmenu.NativeWeapons[class] and eventmenu.IsEventWeapon(class, stored) then
			catalog[#catalog + 1] = {class = class, name = weaponName(class, stored)}
		end
	end
	return catalog
end

local function openPicker(title, heading, placeholder, catalog, addRow)
	if IsValid(picker) then picker:Remove() end
	picker = window(title, 640, 550)
	picker:SetZPos(30)
	label(picker, heading, 'ui.22', 30, ui.col.White)
	local search = entry(picker, '', placeholder)
	local count = label(picker, '')
	button(picker, 'Готово', function() picker:Close() end, true):Dock(BOTTOM)
	local list = ui.Create('DScrollPanel', picker)
	list:Dock(FILL)
	table.sort(catalog, function(a, b) return utf8.lower(a.name) < utf8.lower(b.name) end)

	local function rebuild()
		list:Clear()
		local query = utf8.lower(string.Trim(search:GetValue()))
		local found = 0
		for _, item in ipairs(catalog) do
			if utf8.lower(item.name):find(query, 1, true) or item.class:lower():find(query, 1, true) then
				found = found + 1
				addRow(list, item, count)
			end
		end
		if found == 0 then label(list, 'Ничего не найдено') end
	end
	search.OnChange = rebuild
	rebuild()
	search:RequestFocus()
	return count
end

local function pickWeapons(onChange)
	local function updateCount(count)
		count:SetText(('Выбрано %d из %d  •  Пустые руки входят в комплект'):format(#draft.weapons, eventmenu.WeaponLimit))
	end
	local count = openPicker('Оружие ивента', 'Поиск по названию или Lua-классу',
		'Например, монтировка или crowbar', weaponCatalog(), function(list, item, status)
			local row = ui.Create('DCheckBoxLabel', list)
			row:Dock(TOP)
			row:SetFont('ui.18')
			row:SetText(item.name .. '   ·   ' .. item.class)
			row:SetTall(32)
			row:SetValue(table.HasValue(draft.weapons, item.class) and 1 or 0)
			row.OnChange = function(self, enabled)
				if enabled then
					if #draft.weapons >= eventmenu.WeaponLimit then
						self:SetChecked(false)
						return
					end
					draft.weapons[#draft.weapons + 1] = item.class
				else
					table.RemoveByValue(draft.weapons, item.class)
				end
				updateCount(status)
				onChange()
			end
		end)
	updateCount(count)
end

local function drawDraft(body, footer)
	local left = section(body)
	left:Dock(LEFT)
	left:SetWide(math.floor((frame:GetWide() - 32) / 2))
	left:DockMargin(0, 0, 8, 0)
	local fields = ui.Create('DScrollPanel', left)
	fields:Dock(FILL)
	label(fields, 'Параметры', 'ui.22', 32, ui.col.White)

	local function field(parent, key, title, hint)
		label(parent, title)
		local item = entry(parent, tostring(draft[key]), hint)
		item.OnChange = function(self) draft[key] = self:GetValue() end
		if key ~= 'name' then item:SetNumeric(true) end
	end
	field(fields, 'name', 'Название ивента', 'Например, Турнир на арене')
	local numbers = ui.Create('DPanel', fields)
	numbers:Dock(TOP)
	numbers:SetTall(64)
	numbers.Paint = nil
	for i, spec in ipairs({{'hp', 'Начальное HP'}, {'armor', 'Броня'}, {'limit', 'Лимит игроков'}}) do
		local cell = ui.Create('DPanel', numbers)
		cell.Paint = nil
		cell:Dock(i == 3 and FILL or LEFT)
		cell:SetWide(math.floor((left:GetWide() - 52) / 3))
		if i ~= 3 then cell:DockMargin(0, 0, 6, 0) end
		field(cell, spec[1], spec[2])
	end

	local function check(key, text, onChange)
		local item = ui.Create('DCheckBoxLabel', fields)
		item:Dock(TOP)
		item:SetText(text)
		item:SetFont('ui.18')
		item:SetTall(28)
		item:SetValue(draft[key] and 1 or 0)
		item.OnChange = function(_, value)
			draft[key] = value
			if onChange then onChange(value) end
		end
	end
	check('resetSkin', 'Сбросить скины')
	check('noEffects', 'Выключить эффекты и баффы')
	local respawns
	local function showRespawns(visible)
		respawns:SetVisible(visible == true)
		respawns:SetTall(visible and 64 or 0)
	end
	check('allowRespawn', 'Разрешить респавн', showRespawns)
	respawns = ui.Create('DPanel', fields)
	respawns:Dock(TOP)
	respawns.Paint = nil
	field(respawns, 'respawns', 'Количество респавнов  ·  0 без лимита')
	showRespawns(draft.allowRespawn)

	local selected
	local function updateWeapons()
		if not IsValid(selected) then return end
		selected:Clear()
		label(selected, 'Пустые руки', 'ui.18', 24)
		for _, class in ipairs(draft.weapons) do label(selected, weaponName(class), 'ui.18', 24) end
	end
	button(fields, 'Выбрать оружие', function() pickWeapons(updateWeapons) end)
	selected = ui.Create('DScrollPanel', fields)
	selected:Dock(TOP)
	selected:SetTall(76)
	updateWeapons()

	local right = section(body)
	right:Dock(FILL)
	label(right, ('Точки спавна  ·  %d'):format(#state.spawns), 'ui.22', 32, ui.col.White)
	local hint = label(right, 'Встаньте в нужном месте и нажмите кнопку.', 'ui.18', 40)
	hint:SetWrap(true)
	button(right, '+ Добавить спавн', function() action('spawn') end)
	local list = ui.Create('DScrollPanel', right)
	list:Dock(FILL)
	if #state.spawns == 0 then label(list, 'Добавьте хотя бы одну точку для сбора.') end
	for index, spawn in ipairs(state.spawns) do
		local row = ui.Create('DPanel', list)
		row:Dock(TOP)
		row:SetTall(36)
		row.Paint = nil
		local remove = button(row, 'Убрать', function()
			action('unspawn', function() net.WriteUInt(index, 6) end)
		end)
		remove:Dock(RIGHT)
		remove:SetWide(74)
		local pos = spawn.pos
		label(row, ('%02d    %.0f, %.0f, %.0f'):format(index, pos.x, pos.y, pos.z)):Dock(FILL)
	end

	local function submit(command)
		local name = string.Trim(draft.name)
		local hp, armor, limit = tonumber(draft.hp), tonumber(draft.armor), tonumber(draft.limit)
		local respawns = 0
		if draft.allowRespawn then respawns = tonumber(draft.respawns) end
		if name == '' or #name > eventmenu.NameLimit or not hp or hp < 1 or hp > 10000
			or not armor or armor < 0 or armor > 10000 or not limit or limit < 1 or limit > game.MaxPlayers()
			or not respawns or respawns < 0 or respawns > 10000 then
			prompt('Настройки ивента', 'Проверьте название и числовые параметры.', {{'Понятно'}})
			return
		end
		action(command, function()
			net.WriteString(name)
			net.WriteUInt(math.floor(hp), 16)
			net.WriteUInt(math.floor(armor), 16)
			net.WriteUInt(math.floor(limit), 16)
			net.WriteBool(draft.resetSkin == true)
			net.WriteBool(draft.noEffects == true)
			net.WriteBool(draft.allowRespawn == true)
			net.WriteUInt(math.floor(respawns), 16)
			net.WriteUInt(#draft.weapons, 5)
			for _, class in ipairs(draft.weapons) do net.WriteString(class) end
		end)
	end

	local collect = button(footer, 'Начать сбор', function() submit('collect') end, true)
	collect:Dock(RIGHT)
	collect:SetWide(150)
	collect:SetDisabled(#state.spawns == 0)
	local save = button(footer, 'Сохранить', function() submit('save') end)
	save:Dock(RIGHT)
	save:DockMargin(0, 0, 6, 6)
	save:SetWide(108)
end

local function playerTitle(info)
	return info.name .. (info.organizer and '  ·  Организатор' or '')
end

local function scoreLine(info)
	return ('Убийства %d  ·  Смерти %d  ·  Респавны %d'):format(info.kills, info.deaths, info.respawns)
end

local function managePlayer(id, info)
	if IsValid(manager) then manager:Remove() end
	manager = window('Управление участником', 480, 430)
	manager:SetZPos(12)
	manager.UserID = id
	label(manager, playerTitle(info), 'ui.22', 28, ui.col.White)
	manager.Score = label(manager, scoreLine(info))
	local target = Player(id)
	local eventID = state.id

	local function edit(kind, value)
		if not state.admin or state.id ~= eventID or not state.players[id] then return end
		action('edit', function()
			net.WriteUInt(id, 16)
			net.WriteString(kind)
			if kind == 'hp' or kind == 'armor' then
				net.WriteUInt(value, 16)
			elseif kind == 'scale' then
				net.WriteUInt(math.Round(value * 100), 8)
			elseif value ~= nil then
				net.WriteString(value)
			end
		end)
	end

	local function numberRow(title, key, value, min, max)
		local row = ui.Create('DPanel', manager)
		row:Dock(TOP)
		row:SetTall(46)
		row.Paint = nil
		local apply = button(row, 'Установить', function()
			local number = tonumber((row.Input:GetValue():gsub(',', '.')))
			if not number or number < min or number > max then
				prompt(title, ('Введите значение от %s до %s.'):format(min, max), {{'Понятно'}})
				return
			end
			edit(key, key == 'scale' and number or math.floor(number))
		end)
		apply:Dock(RIGHT)
		apply:SetWide(106)
		row.Input = entry(row, tostring(value))
		row.Input:Dock(RIGHT)
		row.Input:DockMargin(6, 0, 6, 6)
		row.Input:SetWide(76)
		label(row, title):Dock(FILL)
	end

	numberRow('Здоровье (HP)', 'hp', IsValid(target) and math.max(1, target:Health()) or state.settings.hp, 1, 10000)
	numberRow('Броня', 'armor', IsValid(target) and target:Armor() or state.settings.armor, 0, 10000)
	numberRow('Размер  ·  0,5–2', 'scale', math.Round(info.scale, 2), 0.5, 2)

	local function choose(title, heading, placeholder, catalog, kind)
		local status = openPicker(title, heading, placeholder, catalog, function(list, item)
			local row = button(list, item.name .. '   ·   ' .. item.class, function()
				picker:Close()
				edit(kind, item.class)
			end)
			if kind ~= 'model' then return end

			row:SetText('')
			row:SetTall(60)
			row:DockPadding(64, 8, 8, 8)
			row:SetTooltip(item.class)
			label(row, item.name, 'ui.18', 22, ui.col.White)
			label(row, item.class, 'ui.16', 20)
			row.PaintOver = function(self)
				local y = self:GetY() + list:GetCanvas():GetY()
				if y >= list:GetTall() or y + self:GetTall() <= 0 then return end
				self.PaintOver = nil
				if not file.Exists(item.class, 'GAME') then
					local placeholderIcon = vgui.Create('DImage', self)
					placeholderIcon:SetPos(22, 22)
					placeholderIcon:SetSize(16, 16)
					placeholderIcon:SetImage('icon16/user.png')
					return
				end
				local preview = vgui.Create('SpawnIcon', self)
				preview:SetPos(6, 6)
				preview:SetSize(48, 48)
				preview:SetMouseInputEnabled(false)
				preview:SetKeyboardInputEnabled(false)
				preview:SetModel(item.class)
			end
		end)
		status:SetText('Нажмите на нужный вариант, чтобы выдать его игроку.')
	end

	button(manager, 'Выдать оружие', function()
		choose('Выдача оружия', 'Поиск по названию или Lua-классу', 'Название или класс оружия', weaponCatalog(), 'weapon')
	end, true)
	button(manager, 'Забрать всё оружие', function() edit('strip') end)
	button(manager, 'Выдать скин', function()
		local catalog = {}
		for path, name in pairs(eventmenu.GetModels()) do catalog[#catalog + 1] = {class = path, name = name} end
		choose('Выдача скина', 'Поиск по названию или пути модели', 'Название или путь модели', catalog, 'model')
	end)
	button(manager, 'Убрать с ивента', function()
		prompt('Участник ивента', 'Убрать игрока из состава?', {
			{'Подтвердить', function()
				if state.admin and state.id == eventID then targetAction('remove', id) end
			end},
			{'Отмена'}
		})
	end)
end

local function drawPlayers(body, footer)
	local members = section(body)
	members:Dock(LEFT)
	members:DockMargin(0, 0, 8, 0)
	members:SetWide(math.floor((frame:GetWide() - 32) / 2))
	label(members, ('Участники  ·  %d / %d'):format(state.count, state.limit), 'ui.22', 32, ui.col.White)
	label(members, 'Нажмите на игрока, чтобы открыть управление.')
	local list = ui.Create('DScrollPanel', members)
	list:Dock(FILL)
	if state.count == 0 then label(list, 'Пока никто не участвует.') end
	for id, info in SortedPairs(state.players) do
		local row = button(list, '', function() managePlayer(id, info) end)
		row:SetTall(60)
		row:DockPadding(10, 5, 10, 5)
		label(row, playerTitle(info), 'ui.19', 24, ui.col.White)
		label(row, scoreLine(info) .. (info.dead and '  ·  Мёртв' or ''), 'ui.16', 22)
	end

	local requests = section(body)
	requests:Dock(FILL)
	if not state.joined then
		local organizer = button(requests, 'Войти как организатор', function() action('organize') end)
		organizer:SetDisabled(state.count >= state.limit)
	end
	if state.phase == 'collect' then
		label(requests, ('Заявки  ·  %d'):format(table.Count(state.requests)), 'ui.22', 32, ui.col.White)
		local combo = ui.Create('DComboBox', requests)
		combo:Dock(TOP)
		combo:SetTall(32)
		combo:DockMargin(0, 0, 0, 8)
		combo:SetValue('Добавить игрока с сервера')
		for _, pl in ipairs(player.GetAll()) do
			if not state.players[pl:UserID()] then combo:AddChoice(pl:Nick(), pl:UserID()) end
		end
		combo.OnSelect = function(_, _, _, id) targetAction('add', id) end
		combo:SetDisabled(state.count >= state.limit)
		local queue = ui.Create('DScrollPanel', requests)
		queue:Dock(FILL)
		if not next(state.requests) then label(queue, 'Заявок пока нет. Команда для игроков — /event.') end
		for id, name in SortedPairsByValue(state.requests) do
			local row = ui.Create('DPanel', queue)
			row:Dock(TOP)
			row:SetTall(40)
			row.Paint = nil
			local reject = button(row, 'Отклонить', function() targetAction('reject', id) end)
			reject:Dock(RIGHT)
			reject:SetWide(96)
			local approve = button(row, 'Принять', function() targetAction('add', id) end, true)
			approve:Dock(RIGHT)
			approve:DockMargin(0, 0, 6, 6)
			approve:SetWide(76)
			approve:SetDisabled(state.count >= state.limit)
			label(row, name):Dock(FILL)
		end
		local start = button(footer, 'Запустить ивент', function()
			local id = state.id
			local function startFrom(respawn)
				if state.id == id and state.phase == 'collect' then
					action('start', function() net.WriteBool(respawn) end)
				end
			end
			prompt('Запуск ивента', 'Где должны начать участники?', {
				{'С текущих позиций', function() startFrom(false) end},
				{'Переспавнить по точкам', function() startFrom(true) end},
				{'Отмена'}
			})
		end, true)
		start:Dock(RIGHT)
		start:SetWide(168)
		start:SetDisabled(state.count == 0)
	else
		label(requests, 'Ивент запущен', 'ui.22', 32, ui.col.White)
		label(requests, 'Сбор заявок закрыт.')
		local settings = state.settings
		local respawns = settings.respawns == 0 and 'без лимита' or tostring(settings.respawns)
		label(requests, settings.allowRespawn and ('Респавны на игрока  ·  ' .. respawns) or 'Респавн выключен')
	end
end

local function drawAdmin()
	local header = section(frame.content)
	header:Dock(TOP)
	header:SetTall(64)
	header:DockMargin(0, 0, 0, 8)
	if eventmenu.CanOpen(LocalPlayer()) then
		local roles = button(header, 'Доступы', function()
			frame:Close()
			RunConsoleCommand('eventaccess')
		end)
		roles:Dock(RIGHT)
		roles:SetWide(100)
	end
	label(header, phases[state.phase], 'ui.22', 24, ui.col.White)
	label(header, state.id == 0 and 'Создайте ивент, чтобы настроить правила и открыть сбор.' or ('Ведущий  ·  ' .. state.owner))

	local footer = ui.Create('DPanel', frame.content)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, 8, 0, 0)
	footer:SetTall(42)
	footer.Paint = nil
	local body = ui.Create('DPanel', frame.content)
	body:Dock(FILL)
	body.Paint = nil

	if state.id == 0 then
		button(body, 'Создать ивент', function() action('create') end, true)
		if state.results then
			local results = section(body)
			results:Dock(FILL)
			label(results, 'Результаты  ·  ' .. state.results.name, 'ui.22', 32, ui.col.White)
			local rows = ui.Create('DScrollPanel', results)
			rows:Dock(FILL)
			for _, info in SortedPairs(state.results.scores) do
				label(rows, playerTitle(info), 'ui.19', 26, ui.col.White)
				label(rows, scoreLine(info), 'ui.16', 24)
			end
		end
		return
	end
	local ending = state.phase == 'draft' and 'Удалить черновик' or 'Завершить ивент'
	local finish = button(footer, ending, function()
		local id = state.id
		prompt('Меню ивентов', ending .. '?', {
			{'Подтвердить', function() if state.id == id then action('finish') end end},
			{'Отмена'}
		})
	end)
	finish:Dock(LEFT)
	finish:SetWide(165)

	if state.phase == 'draft' then
		drawDraft(body, footer)
	else
		label(body, state.name, 'ui.26', 36, ui.col.White)
		drawPlayers(body, footer)
	end
end

local function drawPublic()
	local card = section(frame.content)
	card:Dock(FILL)
	label(card, phases[state.phase], 'ui.18', 26, ui.col.OffWhite)
	local title = label(card, state.name or 'Сейчас нет открытого ивента', 'ui.26', 56, ui.col.White)
	title:SetWrap(true)
	local hint = label(card, '', 'ui.18', 52)
	hint:SetWrap(true)
	if state.joined then
		hint:SetText('Вы участвуете. При выходе вернутся ваше снаряжение и обычные настройки.')
		button(card, 'Выйти из ивента', function() action('leave') end):Dock(BOTTOM)
	elseif state.requested then
		hint:SetText('Заявка отправлена. Организатор перенесёт вас после одобрения.')
		button(card, 'Отозвать заявку', function() action('leave') end):Dock(BOTTOM)
	elseif state.phase == 'collect' then
		hint:SetText(('Занято мест: %d из %d. После одобрения вас перенесёт на точку спавна.'):format(state.count, state.limit))
		local join = button(card, state.count < state.limit and 'Присоединиться' or 'Все места заняты',
			function() action('join') end, true)
		join:Dock(BOTTOM)
		join:SetDisabled(state.count >= state.limit)
	else
		hint:SetText(state.phase == 'running' and 'Сбор заявок закрыт.' or 'Когда начнётся сбор, в чате появится объявление.')
	end
end

net.Receive('eventmenu.State', function()
	local incoming = net.ReadTable()
	if not incoming.open and (not IsValid(frame) or not state or state.admin ~= incoming.admin) then return end
	local reset = incoming.open or not state or incoming.id ~= state.id or incoming.phase ~= state.phase or not incoming.admin
	state = incoming
	if reset then
		if IsValid(picker) then picker:Remove() end
		if IsValid(dialog) then dialog:Remove() end
		if IsValid(manager) then manager:Remove() end
		draft = state.settings and table.Copy(state.settings)
	end
	if incoming.open then
		if IsValid(frame) then frame:Remove() end
		frame = incoming.admin and window('Меню ивентов', 860, 640) or window('Ивент', 485, 278)
		frame.OnClose = function()
			if IsValid(picker) then picker:Remove() end
			if IsValid(dialog) then dialog:Remove() end
			if IsValid(manager) then manager:Remove() end
		end
	end
	if IsValid(manager) then
		local info = state.players[manager.UserID]
		if info then
			manager.Score:SetText(scoreLine(info))
		else
			manager:Remove()
			if IsValid(picker) then picker:Remove() end
		end
	elseif state.phase == 'draft' and IsValid(picker) then
		picker:Remove()
	end
	if IsValid(frame.content) then frame.content:Remove() end
	frame.content = ui.Create('DPanel', frame)
	frame.content:Dock(FILL)
	frame.content.Paint = nil
	if state.admin then drawAdmin() else drawPublic() end
end)

concommand.Add('eventmenu', function()
	eventmenu.SendWhenReady('eventmenu.Action', function()
		net.WriteString('open')
		net.WriteBool(true)
	end)
end)

