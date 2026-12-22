-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/vgui/chattabs_cl.lua
chat.TAB_MAIN = 'main'
chat.TAB_GROUP = 'group'
chat.TAB_GANG = 'gang'
chat.TAB_CRIME = 'crime'
chat.TAB_ADMIN = 'admin'
chat.TAB_PM = 'pm'

chat.Tabs = chat.Tabs or {}
chat.TabList = chat.TabList or {}

surface.CreateFont('ba.chat.Tab', {
	font = 'Roboto Lt',
	size = 19,
	weight = 600,
	antialias = true,
	extended = true,
})

surface.CreateFont('ba.chat.PMName', {
	font = 'Roboto Lt',
	size = 20,
	weight = 600,
	antialias = true,
	extended = true,
})

surface.CreateFont('ba.chat.PMText', {
	font = 'Roboto Lt',
	size = 18,
	weight = 600,
	antialias = true,
	extended = true,
})

chat.COL_NEUTRAL = Color(150, 150, 158)

local COL_TAB_IDLE = Color(255, 255, 255, 52)
local COL_TAB_HOVER = Color(255, 255, 255, 85)
local COL_PREVIEW = Color(150, 150, 160)
local COL_ONLINE = Color(90, 200, 110)
local COL_OFFLINE = Color(115, 115, 122)
local COL_JOB = Color(130, 130, 140)

local CLOSE_SIZE = 22
local CLOSE_LIFETIME = 2

local function Alpha(chatbox)
	return (IsValid(chatbox) and chatbox.GetFadeAlpha) and chatbox:GetFadeAlpha() or 0
end

local function Shorten(text, room, font)
	surface.SetFont(font)

	if (surface.GetTextSize(text) <= room) then return text end

	local len = utf8_len(text)

	while (len > 1) and (surface.GetTextSize(utf8_sub(text, 1, len) .. '…') > room) do
		len = len - 1
	end

	return utf8_sub(text, 1, len) .. '…'
end

local function Resort()
	table.Empty(chat.TabList)

	for _, tab in pairs(chat.Tabs) do
		chat.TabList[#chat.TabList + 1] = tab
	end

	table.sort(chat.TabList, function(a, b) return a.Order < b.Order end)

	if IsValid(CHATBOX) and CHATBOX.RebuildTabs then
		CHATBOX:RebuildTabs()
	end
end

function chat.RegisterTab(id, data)
	data = data or {}

	data.ID = id
	data.Label = data.Label or id
	data.Order = data.Order or 100
	data.Color = data.Color or ui.col.SUP

	chat.Tabs[id] = data
	Resort()

	return data
end

function chat.GetTabs()
	return chat.TabList
end

function chat.TabVisible(tab)
	if (not tab) then return false end
	if (not tab.CanSee) then return true end

	return tab.CanSee() == true
end

function chat.TabColor(tab, chatbox)
	return (tab.GetColor and tab.GetColor(chatbox)) or tab.Color
end

function chat.ConvoKey(tab, meta)
	if (meta == nil) then return end
	if tab.ConvoKey then return tab.ConvoKey(meta) end

	return isstring(meta) and meta or tostring(meta)
end

function chat.TabEntryColor(tab, chatbox)
	if tab.PlainEntry then return end
	if tab.EntryColor then return tab.EntryColor end

	local col = (tab.GetEntryColor and tab.GetEntryColor(chatbox)) or chat.TabColor(tab, chatbox)

	tab._Entry = tab._Entry or Color(255, 255, 255)

	local out = tab._Entry
	out.r, out.g, out.b = Lerp(.78, col.r, 255), Lerp(.78, col.g, 255), Lerp(.78, col.b, 255)

	return out
end

local pending

function chat.SetTab(id, meta, preview, parts)
	pending = {ID = id, Meta = meta, Preview = preview, Parts = parts, Frame = FrameNumber()}
end

function chat.TakeTab()
	if (not pending) then return end

	local route = pending
	pending = nil

	if (route.Frame ~= FrameNumber()) then return end

	return route.ID, route.Meta, route.Preview, route.Parts
end

function chat.IsCommand(text)
	local first = string.sub(text, 1, 1)

	return (first == '/') or (first == '!')
end

function chat.AddTabbedText(id, ...)
	chat.SetTab(id)

	return chat.AddText(...)
end

function chat.OpenTab(id, meta)
	if (not IsValid(CHATBOX)) then CHATBOX = ba.CreateChatBox() end
	if (not IsValid(CHATBOX)) or (not CHATBOX.SetChatTab) then return end

	if (not CHATBOX._Open) then CHATBOX:Open(false) end

	CHATBOX:SetChatTab(id, meta)
	CHATBOX.txtEntry:RequestFocus()
end

local TAB = {}

function TAB:Setup(chatbox, tab)
	self.ChatBox = chatbox
	self.Tab = tab

	self:SetText('')

	surface.SetFont('ba.chat.Tab')

	self.NatWide = surface.GetTextSize(tab.Label) + 28

	self:SetWide(self.NatWide)
end

function TAB:DoClick()
	self.ChatBox:SetChatTab(self.Tab.ID)
	self.ChatBox.txtEntry:RequestFocus()
end

function TAB:Think()
	self.Active = self.ChatBox.ActiveTab == self.Tab.ID

	self:SetAlpha(255 * Alpha(self.ChatBox))
end

function TAB:Paint(w, h)
	local col = self.Active and chat.TabColor(self.Tab, self.ChatBox) or (self:IsHovered() and COL_TAB_HOVER or COL_TAB_IDLE)

	RNDX.Draw(8, 0, 0, w, h, col, RNDX.SHAPE_FIGMA)

	return true
end

function TAB:PaintOver(w, h)
	local tab = self.Tab

	draw.SimpleText(tab.Label, 'ba.chat.Tab', w * .5, h * .5, ui.col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (tab.Busy and tab.Busy()) then
		RNDX.DrawCircle(w - 9, 8, 3, ColorAlpha(ui.col.White, 128 + math.sin(SysTime() * 6) * 127))
	elseif tab.Unread then
		RNDX.DrawCircle(w - 9, 8, 3, chat.TabColor(tab, self.ChatBox))
	end
end

vgui.Register('ba_chat_tab', TAB, 'ui_button')

local function ConvoColor(convo)
	local pl = convo and player.GetBySteamID(convo.key)

	return (IsValid(pl) and pl.GetJobColor and pl:GetJobColor()) or chat.COL_NEUTRAL
end

local ROW = {}

function ROW:Setup(chatbox, convo)
	self.ChatBox = chatbox
	self.Convo = convo

	self:SetPlayer(player.GetBySteamID(convo.key) or convo.name, util.SteamIDTo64(convo.key))
	self:SetText('')
end

function ROW:CloseShown()
	return IsValid(self.CloseBtn) and self.CloseBtn:IsVisible()
end

function ROW:ShowClose()
	if (not IsValid(self.CloseBtn)) then
		self.CloseBtn = ui.Create('ui_button', self)
		self.CloseBtn:SetText('')

		self.CloseBtn.Paint = function(s, w, h)
			derma.SkinHook('Paint', 'TransparentWindowCloseButton', s, w, h)
		end

		self.CloseBtn.DoClick = function()
			self.ChatBox:CloseConvo(self.Convo)
		end
	end

	self.CloseBtn:SetVisible(true)
	self.CloseExpire = SysTime() + CLOSE_LIFETIME

	self:InvalidateLayout()
end

function ROW:HideClose()
	if IsValid(self.CloseBtn) then self.CloseBtn:SetVisible(false) end

	self.CloseExpire = nil
end

function ROW:OnMousePressed(mb)
	if (mb == MOUSE_RIGHT) then
		if self:CloseShown() then self:HideClose() else self:ShowClose() end

		surface.PlaySound('sup/ui/beep.ogg')

		return
	end

	if (mb == MOUSE_LEFT) then self:DoClick() end
end

function ROW:DoClick()
	self.ChatBox:SetChatTab(self.Convo.tab, self.Convo.key)
	self.ChatBox.txtEntry:RequestFocus()
end

function ROW:PerformLayout(w, h)
	self.ImageButton:SetPos(6, (h - 30) * .5)
	self.ImageButton:SetSize(30, 30)

	if IsValid(self.CloseBtn) then
		self.CloseBtn:SetSize(CLOSE_SIZE, CLOSE_SIZE)
		self.CloseBtn:SetPos(w - CLOSE_SIZE - 6, (h - CLOSE_SIZE) * .5)
	end
end

function ROW:Think()
	local convo = self.Convo
	local selected = self.ChatBox:ActiveKey(convo.tab) == convo.key

	self.BackgroundColor = selected and ConvoColor(convo) or ui.col.ButtonBlack

	self:SetAlpha(255 * Alpha(self.ChatBox))

	if self.CloseExpire and IsValid(self.CloseBtn) then
		if self.CloseBtn:IsHovered() then
			self.CloseExpire = SysTime() + CLOSE_LIFETIME
		elseif (SysTime() > self.CloseExpire) then
			self:HideClose()
		end
	end
end

function ROW:PaintOver(w, h)
	local convo = self.Convo
	local online = player.GetBySteamID(convo.key)
	local selected = self.ChatBox:ActiveKey(convo.tab) == convo.key
	local tx = 44
	local closing = self:CloseShown()
	local room = w - tx - 16 - (closing and (CLOSE_SIZE + 6) or 0)

	if (self._Room ~= room) or (self._NameFor ~= convo.name) then
		self._Room, self._NameFor = room, convo.name
		self._Name = Shorten(convo.name, room, 'ba.chat.PMName')
		self._PreviewFor = nil
	end

	draw.SimpleText(self._Name, 'ba.chat.PMName', tx, h * .5 - 9, selected and ui.col.White or (IsValid(online) and ConvoColor(convo) or COL_OFFLINE), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if convo.last then
		if (self._PreviewFor ~= convo.last) then
			self._PreviewFor = convo.last
			self._Preview = Shorten(convo.last, room, 'ba.chat.PMText')
		end

		draw.SimpleText(self._Preview, 'ba.chat.PMText', tx, h * .5 + 9, selected and ui.col.TransWhite100 or COL_PREVIEW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if (not closing) then
		RNDX.DrawCircle(w - 12, 12, 3, convo.unread and ConvoColor(convo) or (IsValid(online) and COL_ONLINE or COL_OFFLINE))
	end
end

vgui.Register('ba_chat_pmrow', ROW, 'ui_imagerow')

local ADD = {}

function ADD:Init()
	self.BaseClass.Init(self)

	self:SetFont('ba.chat.PMText')
	self:SetText('')
end

function ADD:Setup(chatbox)
	self.ChatBox = chatbox
end

function ADD:DoClick()
	local tab = self.ChatBox:SidebarTab()

	if (tab and tab.OnSidebarAdd) then tab.OnSidebarAdd(self.ChatBox) end
end

function ADD:Think()
	self:SetAlpha(255 * Alpha(self.ChatBox))
end

vgui.Register('ba_chat_sideadd', ADD, 'ui_button')

local function PickRowPaintOver(s, w, h)
	local pl = s:GetPlayer()
	if (not IsValid(pl)) then return end

	draw.SimpleText(pl:GetJobName() or '', 'ba.chat.PMText', w - 10, h * .5, COL_JOB, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local PICK = {}

function PICK:Init()
	self.Rows = {}

	self.Close = ui.Create('ui_button', self)
	self.Close:SetText('')
	self.Close.DoClick = function()
		surface.PlaySound('sup/ui/beep.ogg')
		self.ChatBox:CloseSideOverlay()
	end
	self.Close.Paint = function(s, w, h) derma.SkinHook('Paint', 'WindowCloseButton', s, w, h) end

	self.Search = ui.Create('DTextEntry', self)
	self.Search:SetFont('ba.chat.PMText')
	self.Search:SetPlaceholderText('Поиск по нику')
	self.Search.OnChange = function() self:Refresh() end
	self.Search.OnEnter = function() self:PickFirst() end

	self.List = ui.Create('ui_scrollpanel', self)
	self.List:SetPadding(0)
	self.List:SetSpacing(3)
end

function PICK:Setup(chatbox)
	self.ChatBox = chatbox

	self:Refresh()
	self.Search:RequestFocus()
end

function PICK:PerformLayout(w, h)
	self.Close:SetPos(w - 30, 0)
	self.Close:SetSize(30, 30)

	self.Search:SetPos(8, 35)
	self.Search:SetSize(w - 16, 26)

	self.List:SetPos(8, 69)
	self.List:SetSize(w - 16, math.max(h - 77, 20))
end

function PICK:Refresh()
	for _, row in ipairs(self.Rows) do
		if IsValid(row) then row:Remove() end
	end

	self.Rows = {}

	local filter = string.lower(string.Trim(self.Search:GetValue() or ''))
	local me = LocalPlayer()
	local found = {}

	for _, pl in ipairs(player.GetAll()) do
		if (not IsValid(pl)) or (pl == me) then continue end
		if (filter != '') and (not string.find(string.lower(pl:Name()), filter, 1, true)) then continue end

		found[#found + 1] = pl
	end

	table.sort(found, function(a, b) return string.lower(a:Name()) < string.lower(b:Name()) end)

	for _, pl in ipairs(found) do
		local row = ui.Create('ui_imagerow', self.List:GetCanvas())
		row:SetPlayer(pl)
		row:SetTall(32)

		row.PaintOver = PickRowPaintOver
		row.DoClick = function(s) self.ChatBox:StartPM(s:GetPlayer()) end

		self.List:AddItem(row)
		self.Rows[#self.Rows + 1] = row
	end
end

function PICK:PickFirst()
	local row = self.Rows[1]
	if IsValid(row) then row:DoClick() end
end

function PICK:Paint(w, h)
	derma.SkinHook('Paint', 'Frame', self, w, h)

	draw.SimpleText('Кому написать', 'ba.chat.PMName', 10, 15, ui.col.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return true
end

function PICK:PaintOver(w, h)
	if (#self.Rows > 0) then return end

	draw.SimpleText('Никого не найдено', 'ba.chat.PMText', w * .5, 69 + math.max(h - 77, 20) * .5, ui.col.TransWhite100, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register('ba_chat_pmpicker', PICK, 'EditablePanel')

chat.RegisterTab(chat.TAB_MAIN, {
	Label = 'Чат',
	Order = 10,
	Color = ui.col.SUP,
	PlainEntry = true,
})

-- групповой чат (U): состоим ли мы хоть с кем-то в одной группе
local groupSeen, groupSeenAt = false, 0

local function InGroupChat()
	local pl = LocalPlayer()

	if (not IsValid(pl)) or (not pl.Team) then return false end
	if (SysTime() < groupSeenAt) then return groupSeen end

	groupSeenAt = SysTime() + 1
	groupSeen = false

	if (rp and rp.groupChats and rp.groupChats[pl:Team()]) then
		groupSeen = true
	elseif pl:GetNetVar('Employer') then
		groupSeen = true
	else
		for _, v in ipairs(player.GetAll()) do
			if (v ~= pl) and (v:GetNetVar('Employer') == pl) then
				groupSeen = true

				break
			end
		end
	end

	return groupSeen
end

chat.RegisterTab(chat.TAB_GROUP, {
	Label = 'Группа',
	Order = 50,
	Color = Color(70, 170, 95),
	Placeholder = 'Сообщение группе…',
	CanSee = InGroupChat,
	OnSend = function(chatbox, text)
		RunConsoleCommand('say', chat.IsCommand(text) and text or ('/group ' .. text))

		return true
	end,
})

chat.RegisterTab(chat.TAB_GANG, {
	Label = 'Банда',
	Order = 55,
	Color = Color(160, 100, 200),
	Placeholder = 'Сообщение банде…',
	CanSee = function()
		local pl = LocalPlayer()

		return IsValid(pl) and pl.GetGangInfo and (pl:GetGangInfo() ~= nil)
	end,
	OnSend = function(chatbox, text)
		RunConsoleCommand('say', chat.IsCommand(text) and text or ('/gang ' .. text))

		return true
	end,
})

chat.RegisterTab(chat.TAB_CRIME, {
	Label = 'ДаркНЕТ',
	Order = 60,
	Color = Color(178, 66, 66),
	Placeholder = 'Объявление в даркнет…',
	OnSend = function(chatbox, text)
		RunConsoleCommand('say', chat.IsCommand(text) and text or ('/darknet ' .. text))

		return true
	end,
})

chat.RegisterTab(chat.TAB_ADMIN, {
	Label = 'Админ-чат',
	Order = 20,
	Color = Color(32, 76, 208),
	Placeholder = 'Сообщение в админ-чат…',
	CanSee = function()
		local pl = LocalPlayer()

		return IsValid(pl) and pl.GetRankTable and (pl:GetRankTable() ~= nil) and (pl:IsAdmin() == true)
	end,
	OnSend = function(chatbox, text)
		RunConsoleCommand('say', chat.IsCommand(text) and text or ('@' .. text))
		return true
	end,
})

chat.RegisterTab(chat.TAB_PM, {
	Label = 'ЛС',
	Order = 40,
	Color = Color(232, 196, 60),
	Sidebar = true,
	SidebarRow = 'ba_chat_pmrow',
	SidebarRowTall = 42,
	SidebarAdd = '+  Новая переписка',
	EmptyText = 'Пусто',
	PickText = 'Выберите переписку слева',
	NoneText = 'Личных сообщений пока нет',
	Placeholder = 'Ответить…',
	ConvoKey = function(meta)
		return isstring(meta) and meta or (IsValid(meta) and meta:SteamID()) or nil
	end,
	ConvoSetup = function(convo, meta)
		if IsValid(meta) then convo.name = meta:Name() end
	end,
	OnSidebarAdd = function(chatbox)
		if IsValid(chatbox.SideOverlay) then
			chatbox:CloseSideOverlay()

			return
		end

		chatbox:OpenSideOverlay('ba_chat_pmpicker'):Setup(chatbox)
	end,
	GetEntryColor = function(chatbox)
		return ConvoColor(chatbox:ActiveConvo(chat.TAB_PM))
	end,
	OnSend = function(chatbox, text)
		if chat.IsCommand(text) then
			RunConsoleCommand('say', text)

			return true
		end

		local convo = chatbox:ActiveConvo(chat.TAB_PM)
		if (not convo) then return true end

		if (not IsValid(player.GetBySteamID(convo.key))) then
			chatbox:AddTabNotice(chat.TAB_PM, {ui.col.Red, convo.name .. ' сейчас не на сервере.'}, convo.key)

			return true
		end

		RunConsoleCommand('say', '/pm ' .. convo.key .. ' ' .. text)

		return true
	end,
})

