-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/management_cl.lua
local frame
local pending
local released = true
local receivedConfig = false

net.Receive('rp.doors.Config', function()
	local compressed = net.ReadData(net.ReadUInt(16))
	local json = util.Decompress(compressed)
	local config = json and util.JSONToTable(json)
	if not istable(config) then return end
	rp.doors.BaseConfig = rp.doors.BaseConfig or table.Copy(rp.cfg.Doors)
	rp.doors.ServerConfig = config
	rp.doors.Setup()
	receivedConfig = true
	timer.Remove('rp.doors.RequestConfig')
end)

local function requestConfig()
	if receivedConfig or not IsValid(LocalPlayer()) or util.NetworkStringToID('rp.doors.Config') == 0 then return end
	net.Start('rp.doors.Config')
	net.SendToServer()
end
hook.Add('InitPostEntity', 'rp.doors.RequestConfig', requestConfig)
timer.Create('rp.doors.RequestConfig', 5, 0, requestConfig)
requestConfig()

local function label(parent, text)
	local panel = ui.Create('DLabel', parent)
	panel:Dock(TOP)
	panel:DockMargin(0, 8, 0, 5)
	panel:SetFont('ui.18')
	panel:SetTextColor(ui.col.White)
	panel:SetText(text)
	panel:SetTall(24)
	return panel
end

local function combo(parent)
	local panel = ui.Create('DComboBox', parent)
	panel:Dock(TOP)
	panel:SetTall(32)
	panel:SetFont('ui.18')
	panel:SetSortItems(false)
	panel.OpenMenu = function(self)
		self:CloseMenu()
		CloseDermaMenus()
		local menu = ui.Create('EditablePanel')
		self.Menu = menu
		menu.m_bIsMenuComponent = true
		menu.GetDeleteSelf = function() return true end
		RegisterDermaMenuForClose(menu)
		menu:SetSize(self:GetWide(), math.min(320, ScrH() * 0.4))
		menu:DockPadding(6, 6, 6, 6)
		menu.Paint = function(s, w, h) derma.SkinHook('Paint', 'Menu', s, w, h) end
		local search = ui.Create('DTextEntry', menu)
		search:Dock(TOP)
		search:DockMargin(0, 0, 0, 6)
		search:SetTall(32)
		search:SetPlaceholderText('Поиск по названию...')
		search:SetEditable(true)
		search:SetKeyboardInputEnabled(true)
		search:SetMouseInputEnabled(true)
		local list = ui.Create('DScrollPanel', menu)
		list:Dock(FILL)
		local function lower(text)
			return string.lower((string.gsub(text, '[%z\1-\127\194-\244][\128-\191]*', utf8_uc_lc or {})))
		end
		local function filter(text)
			list:Clear()
			local count = 0
			local query = lower(string.Trim(text))
			for id, text in ipairs(self.Choices) do
				if string.find(lower(text), query, 1, true) then
					local option = ui.Create('ui_button', list)
					option:Dock(TOP)
					option:SetText(text)
					option:SetTall(28)
					option.DoClick = function() self:ChooseOptionID(id) end
					count = count + 1
				end
			end
			if count == 0 then
				local option = ui.Create('ui_button', list)
				option:Dock(TOP)
				option:SetText('Ничего не найдено')
				option:SetTall(28)
				option:SetEnabled(false)
			end
			list:GetVBar():SetScroll(0)
		end
		search.OnValueChange = function(_, text) filter(text) end
		filter('')
		local x, y = self:LocalToScreen(0, self:GetTall())
		if y + menu:GetTall() > ScrH() then y = y - self:GetTall() - menu:GetTall() end
		menu:SetPos(math.Clamp(x, 0, ScrW() - menu:GetWide()), math.max(0, y))
		menu:MakePopup()
		menu:SetKeyboardInputEnabled(true)
		menu:SetMouseInputEnabled(true)
		timer.Simple(0, function()
			if IsValid(search) then search:RequestFocus() end
		end)
	end
	panel.OnRemove = function(self) self:CloseMenu() end
	return panel
end

net.Receive('rp.doors.Manage', function()
	local ent = net.ReadEntity()
	local revision = net.ReadUInt(32)
	local current = net.ReadString()
	local blocked = net.ReadBool()
	local overridden = net.ReadBool()
	local groups = net.ReadTable()
	local status = net.ReadString()
	local mapID = net.ReadUInt(32)
	if not IsValid(ent) or not LocalPlayer():IsServerStaff() then return end
	if IsValid(frame) then frame:Remove() end
	frame = ui.Create('ui_frame')
	local window = frame
	window:SetTitle('Админ настройка дверей')
	window:SetSize(math.min(650, ScrW() - 40), math.min(630, ScrH() - 40))
	window:DockPadding(16, 38, 16, 16)
	window:Center()
	window:MakePopup()
	window.Think = function(self)
		local pl = LocalPlayer()
		if not IsValid(ent) or not pl:IsServerStaff() or pl:GetPos():DistToSqr(ent:NearestPoint(pl:GetPos())) >= 13225 then self:Close() end
	end
	local content = ui.Create('DScrollPanel', window)
	content:Dock(FILL)
	label(content, 'Карта: ' .. game.GetMap() .. '  |  ID двери: ' .. mapID)
	label(content, 'Текущая группа: ' .. (current ~= '' and current or 'без группы'))
	label(content, overridden and 'Источник двери: ручная настройка JSON' or 'Источник двери: основной конфиг')
	local availability = label(content, status)
	availability:SetWrap(true)
	availability:SetTall(40)
	label(content, 'Группа дверей')
	local groupChoice = combo(content)
	groupChoice:AddChoice('Без группы', '', current == '')
	for _, data in ipairs(rp.cfg.Doors) do
		groupChoice:AddChoice(data.Name .. ' (' .. data.DoorCount .. ' дверей)', data.Name, data.Name == current)
	end
	local create = ui.Create('ui_button', content)
	create:Dock(TOP)
	create:DockMargin(0, 6, 0, 0)
	create:SetTall(30)
	create:SetText('Создать новый дом')
	create.DoClick = function()
		ui.StringRequest('Новый дом', 'Введите название дома. Текущая дверь будет добавлена в него.', '', function(name)
			if not IsValid(window) or not IsValid(ent) then return end
			net.Start('rp.doors.Create')
				net.WriteEntity(ent)
				net.WriteUInt(revision, 32)
				net.WriteBool(false)
				net.WriteString(name)
				net.WriteBool(false)
				net.WriteString('private')
			net.SendToServer()
		end)
	end
	label(content, 'Категория выбранной группы — применяется ко всем её дверям')
	local categoryChoice = combo(content)
	local categories = rp.doors.GetCategories()
	local originalLabel = label(content, '')
	local forbid = ui.Create('ui_checkbox', content)
	forbid:Dock(TOP)
	forbid:DockMargin(0, 18, 0, 12)
	forbid:SetText('Запретить игрокам владеть этой дверью')
	forbid:SetTextColor(ui.col.White)
	forbid:SizeToContents()
	local hint = label(content, '')
	hint:SetWrap(true)
	hint:SetTall(44)
	local personalBlocked = blocked
	local updating = false
	local function refreshRestriction()
		local _, selected = categoryChoice:GetSelected()
		updating = true
		forbid:SetValue((personalBlocked or selected == 'blocked') and 1 or 0)
		updating = false
		if personalBlocked then hint:SetText('Покупка запрещена индивидуальной настройкой двери.')
		elseif window.GroupName == '' then hint:SetText('Покупка запрещена: дверь без группы.')
		elseif selected ~= 'private' then hint:SetText('Выбранная категория запрещает покупку игроками.')
		else hint:SetText('Выбранные настройки разрешают покупку. Изменения применятся после сохранения.') end
	end
	categoryChoice.OnSelect = refreshRestriction
	groupChoice.OnSelect = function(_, _, _, name)
		window.GroupName = name
		categoryChoice:Clear()
		categoryChoice:SetEnabled(name ~= '')
		local original = rp.doors.GetCategoryID(rp.doors.GetBaseGroup(name))
		local baseCategory = rp.doors.FindCategory(original)
		originalLabel:SetText(baseCategory and ('В конфиге: ' .. baseCategory.Name) or (name ~= '' and 'Дом создан вручную в JSON' or 'В конфиге: без группы'))
		local selected = groups[name] and groups[name].Category or original or 'private'
		if selected == 'config' then selected = original end
		for id, category in ipairs(categories) do
			local text = category.Name .. (category.ID == original and ' (Установлено в конфиге)' or '')
			categoryChoice:AddChoice(text, category.ID, category.ID == selected)
		end
		refreshRestriction()
	end
	forbid.OnChange = function(_, value)
		if updating then return end
		personalBlocked = value
		local _, selected = categoryChoice:GetSelected()
		if not value and selected == 'blocked' then
			for id, category in ipairs(categories) do
				if category.ID == 'private' then categoryChoice:ChooseOptionID(id) end
			end
		end
		refreshRestriction()
	end
	groupChoice:OnSelect(nil, nil, current)
	local function save(reset)
		if not IsValid(ent) then return end
		local _, category = categoryChoice:GetSelected()
		net.Start('rp.doors.Save')
			net.WriteEntity(ent)
			net.WriteUInt(revision, 32)
			net.WriteBool(reset)
			net.WriteString(window.GroupName)
			net.WriteBool(personalBlocked)
			net.WriteString(category or 'config')
		net.SendToServer()
	end
	local apply = ui.Create('ui_button', content)
	apply:Dock(TOP)
	apply:SetTall(36)
	apply:SetText('Сохранить настройки')
	apply.DoClick = function() save(false) end
	local reset = ui.Create('ui_button', content)
	reset:Dock(TOP)
	reset:DockMargin(0, 8, 0, 0)
	reset:SetTall(32)
	reset:SetText('Вернуть привязку и запрет двери к конфигу')
	reset:SetEnabled(overridden)
	reset.DoClick = function() save(true) end
end)

function rp.doors.BeginManagement(fallback)
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl.IsServerStaff or not pl:IsServerStaff() then return false end
	if pending or IsValid(frame) then return true end
	if not released then return true end
	if not input.IsKeyDown(KEY_F2) then return false end
	local ent = pl:GetEyeTrace().Entity
	if not IsValid(ent) or not ent:IsDoor() or pl:GetPos():DistToSqr(ent:NearestPoint(pl:GetPos())) >= 13225 then return false end
	released = false
	pending = {Entity = ent, Started = RealTime(), Fallback = fallback}
	return true
end

hook.Add('Think', 'rp.doors.ManagementHold', function()
	if not pending then
		if not input.IsKeyDown(KEY_F2) then released = true end
		return
	end
	local state = pending
	local pl = LocalPlayer()
	if not IsValid(pl) or not pl:IsServerStaff() or not IsValid(state.Entity) or pl:GetEyeTrace().Entity ~= state.Entity or pl:GetPos():DistToSqr(state.Entity:NearestPoint(pl:GetPos())) >= 13225 then
		pending = nil
		return
	end
	if not input.IsKeyDown(KEY_F2) then
		pending = nil
		state.Fallback()
	elseif RealTime() - state.Started >= 0.7 then
		pending = nil
		net.Start('rp.doors.Manage')
			net.WriteEntity(state.Entity)
		net.SendToServer()
	end
end)

