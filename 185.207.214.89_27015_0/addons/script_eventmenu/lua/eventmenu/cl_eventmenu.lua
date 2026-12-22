-- oink.industries
-- lua source: addons/script_eventmenu/lua/eventmenu/cl_eventmenu.lua
local ROW = {}

function ROW:Init()
	self:SetText('')
	self:SetTall(44)

	self.Avatar = ui.Create('AvatarImage', self)
	self.Avatar:SetMouseInputEnabled(false)

	self.Name = ui.Create('DLabel', self)
	self.Name:SetFont('ui.20')
	self.Name:SetTextColor(ui.col.White)

	self.Info = ui.Create('DLabel', self)
	self.Info:SetFont('ui.15')
	self.Info:SetTextColor(ui.col.LightGrey)

	self.Badge = ui.Create('DLabel', self)
	self.Badge:SetFont('ui.17')
	self.Badge:SetContentAlignment(6)
end

function ROW:SetEntry(steamid64, name, role, pl)
	self.SteamID64 = steamid64
	self.PlayerName = name

	if IsValid(pl) then
		self.Avatar:SetPlayer(pl, 64)
	else
		self.Avatar:SetSteamID(steamid64, 64)
	end

	self.Name:SetText(name)
	self.Info:SetText(util.SteamIDFrom64(steamid64))

	self.Badge:SetText((role ~= eventmenu.ROLE_NONE) and eventmenu.RoleNames[role] or '')
	self.Badge:SetTextColor(eventmenu.RoleColors[role])
end

function ROW:PerformLayout()
	local w, h = self:GetSize()
	local size = h - 12

	self.Avatar:SetPos(6, 6)
	self.Avatar:SetSize(size, size)

	local x = size + 14

	self.Name:SetPos(x, 5)
	self.Name:SetSize(w - x - 130, 20)

	self.Info:SetPos(x, 24)
	self.Info:SetSize(w - x - 130, 16)

	self.Badge:SetPos(w - 126, 0)
	self.Badge:SetSize(118, h)
end

function ROW:PaintOver(w, h)
	if not self.Selected then return end

	RNDX.DrawOutlined(8, 0, 0, w, h, ui.col.SUP, 2, RNDX.SHAPE_FIGMA)
end

vgui.Register('eventmenu_row', ROW, 'ui_button')


local frame
local entries = {}
local selected

local function roleOf(steamid64)
	local entry = steamid64 and entries[steamid64]

	return (entry and entry.role) or eventmenu.ROLE_NONE
end

local function canSet(steamid64, role)
	local pl = LocalPlayer()

	if eventmenu.IsStaff(pl) then return true end
	if not steamid64 then return false end

	if (role == eventmenu.ROLE_MASTER) then return false end
	if (roleOf(steamid64) == eventmenu.ROLE_MASTER) then return false end
	if (steamid64 == pl:SteamID64()) then return false end

	return true
end

local function sendSet(steamid64, role)
	if not steamid64 then return end

	eventmenu.SendWhenReady('eventmenu.Set', function()
		net.WriteString(steamid64)
		net.WriteUInt(role, 2)
	end)
end

local function niceDate(at)
	at = tonumber(at) or 0

	if (at <= 0) then return '' end

	return os.date('%d.%m.%Y %H:%M', at)
end

local function open()
	if IsValid(frame) then
		frame:Rebuild()
		return
	end

	frame = ui.Create('ui_frame', function(self)
		self:SetTitle('Доступы к ивентам')
		self:SetSize(880, 560)
		self:Center()
		self:MakePopup()
	end)

	local left = ui.Create('ui_panel', function(self)
		self:Dock(LEFT)
		self:SetWide(430)
		self:DockMargin(0, 0, 5, 0)
		self:DockPadding(5, 5, 5, 5)
	end, frame)

	local search = ui.Create('DTextEntry', function(self)
		self:Dock(TOP)
		self:SetTall(26)
		self:DockMargin(0, 0, 0, 5)
		self:SetPlaceholderText('Поиск по нику или SteamID...')

		self.OnChange = function(s)
			frame:Rebuild()
		end
	end, left)

	local list = ui.Create('ui_scrollpanel', function(self)
		self:Dock(FILL)
		self:SetSpacing(3)
	end, left)

	local right = ui.Create('ui_panel', function(self)
		self:Dock(FILL)
		self:DockPadding(10, 10, 10, 10)
	end, frame)

	local head = ui.Create('DPanel', function(self)
		self:Dock(TOP)
		self:SetTall(80)
		self.Paint = function() end
	end, right)

	local avatar = ui.Create('AvatarImage', function(self)
		self:SetPos(0, 0)
		self:SetSize(72, 72)
	end, head)

	local nick = ui.Create('DLabel', function(self)
		self:SetFont('ui.28')
		self:SetTextColor(ui.col.White)
		self:SetPos(84, 12)
		self:SetSize(320, 30)
	end, head)

	local steamid = ui.Create('DLabel', function(self)
		self:SetFont('ui.18')
		self:SetTextColor(ui.col.LightGrey)
		self:SetPos(84, 42)
		self:SetSize(320, 20)
	end, head)

	local actions = ui.Create('DPanel', function(self)
		self:Dock(TOP)
		self:SetTall(26)
		self:DockMargin(0, 6, 0, 0)
		self.Paint = function() end
	end, right)

	local copy = ui.Create('ui_button', function(self)
		self:Dock(LEFT)
		self:SetWide(200)
		self:SetText('Скопировать SteamID')

		self.DoClick = function()
			if not selected then return end

			SetClipboardText(util.SteamIDFrom64(selected))
			surface.PlaySound 'sup/ui/beep.ogg'
		end
	end, actions)

	local profile = ui.Create('ui_button', function(self)
		self:Dock(LEFT)
		self:SetWide(180)
		self:DockMargin(6, 0, 0, 0)
		self:SetText('Открыть профиль')

		self.DoClick = function()
			if not selected then return end

			gui.OpenURL('https://steamcommunity.com/profiles/' .. selected)
		end
	end, actions)

	local granted = ui.Create('DLabel', function(self)
		self:Dock(TOP)
		self:SetTall(22)
		self:SetFont('ui.18')
		self:SetTextColor(ui.col.LightGrey)
		self:DockMargin(0, 6, 0, 0)
	end, right)

	local buttons = {}

	for _, role in ipairs({eventmenu.ROLE_MASTER, eventmenu.ROLE_EVENTER, eventmenu.ROLE_NONE}) do
		buttons[role] = ui.Create('ui_button', function(self)
			self:Dock(TOP)
			self:SetTall(38)
			self:SetFont('ui.22')
			self:DockMargin(0, 8, 0, 0)
			self:SetText(eventmenu.RoleNames[role])
			self:SetTextColor(eventmenu.RoleColors[role])

			self.DoClick = function()
				sendSet(selected, role)
			end
		end, right)
	end

	local byid = ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:SetTall(34)
		self:SetFont('ui.20')
		self:SetText('Выдать по SteamID')

		self.DoClick = function()
			ui.StringRequest('Выдача доступа', 'Введите SteamID или SteamID64 игрока', '', function(value)
				local steamid64 = eventmenu.NormalizeID(value)

				if not steamid64 then
					chat.AddText(ui.col.Red, '[Ивенты] ', ui.col.White, 'Некорректный SteamID!')
					return
				end

				frame:Select(steamid64)
			end)
		end
	end, right)

	function frame:UpdateTarget()
		local pl = selected and player.GetBySteamID64(selected)
		local entry = selected and entries[selected]
		local role = roleOf(selected)

		copy:SetDisabled(not selected)
		profile:SetDisabled(not selected)

		if not selected then
			nick:SetText('Игрок не выбран')
			steamid:SetText('')
			granted:SetText('')
		else
			nick:SetText((IsValid(pl) and pl:Nick()) or (entry and (entry.name ~= '') and entry.name) or util.SteamIDFrom64(selected))
			steamid:SetText(util.SteamIDFrom64(selected))

			if entry then
				granted:SetText('Выдал: ' .. (entry.by ~= '' and entry.by or '?') .. ' | ' .. niceDate(entry.at))
			else
				granted:SetText('')
			end
		end

		if IsValid(pl) then
			avatar:SetPlayer(pl, 184)
		elseif selected then
			avatar:SetSteamID(selected, 184)
		end

		avatar:SetVisible(selected ~= nil)

		for r, btn in pairs(buttons) do
			btn:SetDisabled((not selected) or (r == role) or (not canSet(selected, r)))
		end
	end

	local rows = {}

	function frame:Select(steamid64)
		selected = steamid64

		for _, row in ipairs(rows) do
			if IsValid(row) then
				row.Selected = (row.SteamID64 == steamid64)
			end
		end

		self:UpdateTarget()
	end

	function frame:Rebuild()
		list:Reset()

		rows = {}

		local query = string.lower(string.Trim(search:GetValue() or ''))
		local online, offline = {}, {}
		local seen = {}

		for _, pl in ipairs(player.GetAll()) do
			local sid = pl:SteamID64()
			if not sid then continue end

			seen[sid] = true
			online[#online + 1] = {steamid = sid, name = pl:Nick(), player = pl}
		end

		for sid, entry in pairs(entries) do
			if seen[sid] then continue end

			offline[#offline + 1] = {steamid = sid, name = (entry.name ~= '' and entry.name) or util.SteamIDFrom64(sid)}
		end

		local function matches(item)
			if (query == '') then return true end

			return string.find(string.lower(item.name), query, 1, true)
				or string.find(string.lower(item.steamid), query, 1, true)
				or string.find(string.lower(util.SteamIDFrom64(item.steamid)), query, 1, true)
		end

		local function sorter(a, b)
			local ra, rb = roleOf(a.steamid), roleOf(b.steamid)

			if (ra ~= rb) then return ra > rb end

			return string.lower(a.name) < string.lower(b.name)
		end

		table.sort(online, sorter)
		table.sort(offline, sorter)

		local function section(title, items)
			local shown = {}

			for _, item in ipairs(items) do
				if matches(item) then shown[#shown + 1] = item end
			end

			if (#shown == 0) then return end

			list:AddItem(ui.Create('DLabel', function(self)
				self:SetTall(26)
				self:SetFont('ui.19')
				self:SetTextColor(ui.col.OffWhite)
				self:SetContentAlignment(4)
				self:SetText(title .. ' (' .. #shown .. ')')
			end))

			for _, item in ipairs(shown) do
				local row = ui.Create('eventmenu_row', function(self)
					self:SetEntry(item.steamid, item.name, roleOf(item.steamid), item.player)
					self.Selected = (selected == item.steamid)

					self.DoClick = function(s)
						frame:Select(s.SteamID64)
					end
				end)

				rows[#rows + 1] = row

				list:AddItem(row)
			end
		end

		section('Игроки на сервере', online)
		section('Выданные доступы (не в сети)', offline)

		self:UpdateTarget()
	end

	frame:Rebuild()
end

net.Receive('eventmenu.Open', function()
	entries = {}

	for i = 1, net.ReadUInt(16) do
		local steamid64 = net.ReadString()
		local role = net.ReadUInt(2)
		local name = net.ReadString()
		local by = net.ReadString()
		local at = net.ReadUInt(32)

		entries[steamid64] = {role = role, name = name, by = by, at = at}
	end

	open()
end)

concommand.Add('eventaccess', function()
	if not eventmenu.CanOpen(LocalPlayer()) then
		chat.AddText(ui.col.Red, '[Ивенты] ', ui.col.White, 'У вас нет доступа к меню ивентов!')
		return
	end

	eventmenu.SendWhenReady('eventmenu.Request')
end)

hook.Add('EventRoleChanged', 'eventmenu.Access', function(pl)
	if (pl ~= LocalPlayer()) then return end

	if chat.ac then
		chat.ac.CustomVersion = (chat.ac.CustomVersion or 0) + 1
	end
end)

