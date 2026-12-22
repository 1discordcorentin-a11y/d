-- oink.industries
-- lua source: addons/_reports/lua/autorun/client/cl_repstats.lua
local frame
local requestID = 0
local pendingID
local pendingAt
local lastSent = -1
local sendTimer = 'freports.analytics.ready'
local request, showProfile, showCompare
local colors = {
	background=Color(24, 24, 24), card=Color(34, 34, 34), grid=Color(53, 53, 53),
	text=Color(240, 240, 240), muted=Color(175, 175, 175), blue=Color(93, 169, 232),
	green=Color(78, 174, 120), yellow=Color(209, 169, 74), red=Color(202, 93, 88), ink=Color(12, 12, 12), selected=Color(43, 67, 86)
}

local function number(value) return tonumber(value) or 0 end

local function moscowDate(format, at)
	return os.date('!' .. format, at + 3 * 3600)
end

local function duration(value)
	local minutes = math.floor(number(value) / 60)
	return string.format('%d ч %02d м', math.floor(minutes / 60), minutes % 60)
end

local function seconds(value)
	return tonumber(value) and (math.Round(tonumber(value), 1) .. ' с') or 'Нет данных'
end

local function score(row)
	return row and row.score and (row.score .. '/100') or 'Нет данных'
end

local function buildTime(panel)
	if panel.buildFinished then return 0.7 end
	local now = RealTime()
	panel.buildStarted = panel.buildStarted or now
	local elapsed = now - panel.buildStarted
	panel.buildFinished = elapsed >= 0.7
	return elapsed
end

local function buildProgress(elapsed, delay)
	if elapsed >= 0.7 then return 1 end
	local fraction = math.Clamp((elapsed - delay) / 0.5, 0, 1)
	return 1 - (1 - fraction) ^ 3
end

local function label(parent, text, height, font)
	local panel = ui.Create('DLabel', parent)
	panel:Dock(TOP)
	panel:SetTall(height or 26)
	panel:SetFont(font or 'ui.18')
	panel:SetTextColor(colors.text)
	panel:SetContentAlignment(4)
	panel:SetText(text)
	return panel
end

local function hint(parent, text, height)
	local panel = label(parent, text, height or 38, 'ui.16')
	panel:SetTextColor(colors.muted)
	panel:SetWrap(true)
	panel:SetAutoStretchVertical(true)
	panel:SetContentAlignment(7)
	panel:DockMargin(0, 2, 0, 8)
	return panel
end

local function strip(parent, height)
	local panel = ui.Create('DPanel', parent)
	panel:Dock(TOP)
	panel:SetTall(height or 34)
	panel:DockMargin(0, 0, 0, 8)
	panel.Paint = nil
	return panel
end

local function button(parent, text, callback, width)
	local panel = ui.Create('ui_button', parent)
	panel:Dock(LEFT)
	panel:SetWide(width or 130)
	panel:DockMargin(0, 0, 8, 0)
	panel:SetText(text)
	panel.DoClick = callback
	return panel
end

local function entry(parent, text, width)
	local panel = ui.Create('DTextEntry', parent)
	panel:Dock(LEFT)
	panel:SetWide(width or 180)
	panel:DockMargin(0, 0, 8, 0)
	panel:SetPlaceholderText(text)
	panel:SetTextInset(10, 0)
	return panel
end

local function body(kind)
	frame.View = kind
	frame.Body:Clear()
	for _, panel in ipairs({frame.Prev, frame.Next}) do
		panel:SetVisible(kind == 0)
		panel:SetWide(kind == 0 and 80 or 0)
		panel:DockMargin(0, 0, kind == 0 and 8 or 0, 0)
	end
	frame.Status:SetTextInset(kind == 0 and 8 or 0, 0)
	local browse = kind == 0 and frame.CanBrowse
	for _, panel in ipairs({frame.SearchBar, frame.Filters}) do
		panel:SetVisible(browse)
		panel:SetTall(browse and 34 or 0)
		panel:DockMargin(0, 0, 0, browse and 8 or 0)
	end
	frame:InvalidateLayout(true)
	if kind == 0 then return frame.Body end
	local scroll = ui.Create('DScrollPanel', frame.Body)
	scroll:Dock(FILL)
	scroll:GetCanvas():DockPadding(0, 0, 12, 8)
	return scroll
end

local function cards(parent, values)
	local row = strip(parent, 94)
	local panels = {}
	for _, value in ipairs(values) do
		local card = ui.Create('DPanel', row)
		card.Paint = function(_, w, h)
			RNDX.Draw(6, 0, 0, w, h, colors.card)
			draw.SimpleText(value[1], 'ui.16', 12, 12, colors.muted)
			draw.SimpleText(tostring(value[2]), 'ui.24', 12, 39, colors.text)
		end
		panels[#panels + 1] = card
	end
	row.PerformLayout = function(_, w, h)
		local width = (w - (#panels - 1) * 8) / #panels
		for i, panel in ipairs(panels) do panel:SetPos((i - 1) * (width + 8), 0) panel:SetSize(width, h) end
	end
end

local function tableLabel(self)
	local font = self.statsFont or 'ui.18'
	self.m_FontName = font
	self:SetFontInternal(font)
	self:SetTextColor(colors.text)
	self:SetContentAlignment(4)
	self:SetTextInset(10, 0)
end

local function tableFonts(list)
	for _, column in ipairs(list.Columns) do
		column:SetTextAlign(4)
		column.Header.statsFont = 'ui.16'
		column.Header.ApplySchemeSettings = tableLabel
		tableLabel(column.Header)
		column.Header.Paint = function(_, w, h) RNDX.Draw(4, 0, 0, w, h, colors.card) return false end
	end
	for _, line in ipairs(list:GetLines()) do
		line.ApplySchemeSettings = function(self)
			for _, cell in ipairs(self.Columns) do tableLabel(cell) end
		end
		line.Paint = function(self, w, h)
			RNDX.Draw(4, 0, 1, w, h - 2, self:IsLineSelected() and colors.selected or self:IsHovered() and colors.grid or self:GetAltLine() and colors.card or colors.background)
		end
		for _, cell in ipairs(line.Columns) do
			cell.ApplySchemeSettings = tableLabel
			tableLabel(cell)
		end
	end
end

local function makeList(parent, columns, height)
	local list = ui.Create('DListView', parent)
	list:Dock(height and TOP or FILL)
	if height then list:SetTall(height) end
	list:SetMultiSelect(false)
	list:SetSortable(false)
	list:SetDataHeight(38)
	list:SetHeaderHeight(34)
	for _, text in ipairs(columns) do list:AddColumn(text) end
	return list
end

request = function(kind, text, second, from, finish)
	if not IsValid(frame) then return end
	requestID = (requestID + 1) % 65536
	local id = requestID
	pendingID, pendingAt = id, RealTime()
	frame.Status:SetText('Загрузка...')
	frame.Prev:SetEnabled(false)
	frame.Next:SetEnabled(false)
	local period, page, sort = frame.Period, frame.Page, frame.Sort
	text, second, from, finish = text or '', second or '', from or '', finish or ''
	if kind ~= 4 then frame.LastRequest = {kind, text, second, from, finish} end
	local function send()
		if not IsValid(frame) or pendingID ~= id then timer.Remove(sendTimer) return end
		if util.NetworkStringToID('freports.analytics.query2') == 0 then
			if RealTime() - pendingAt >= 10 then
				frame.Status:SetText('Канал статистики недоступен. Нажмите «Обновить».')
				pendingID = nil
				timer.Remove(sendTimer)
			end
			return
		end
		if RealTime() - lastSent < 0.6 then return end
		timer.Remove(sendTimer)
		lastSent = RealTime()
		net.Start('freports.analytics.query2')
		net.WriteUInt(id, 16)
		net.WriteUInt(kind, 3)
		net.WriteBool(period == 30)
		net.WriteUInt(page, 14)
		net.WriteBool(sort == 2)
		net.WriteString(text:sub(1, 64))
		net.WriteString(second:sub(1, 64))
		net.WriteString(from:sub(1, 10))
		net.WriteString(finish:sub(1, 10))
		net.SendToServer()
	end
	timer.Create(sendTimer, 0.1, 110, send)
	send()
end

local graphMetrics = {
	{'Разобранные жалобы', function(row) return number(row.reports) end, function(value) return tostring(value) end},
	{'Активное время в админ-профе', function(row) return number(row.duty) - number(row.duty_afk) end, duration},
	{'Активное время в RP', function(row) return math.max(0, number(row.online) - number(row.afk) - number(row.duty) + number(row.duty_afk)) end, duration},
	{'Среднее время отклика', function(row) return row.response and tonumber(row.response.average) end, seconds}
}

local function dailyChart(parent, rows, metric, period)
	label(parent, metric[1] .. ' · ' .. period .. ' дней', 32, 'ui.20')
	local chart = ui.Create('DPanel', parent)
	chart:Dock(TOP)
	chart:SetTall(198)
	chart:DockMargin(0, 0, 0, 8)
	local bars, maximum, peak = {}, 0, nil
	for i = math.max(1, #rows - period + 1), #rows do
		local row = rows[i]
		local value = metric[2](row)
		local at = moscowDate('%d.%m', number(row.day))
		bars[#bars + 1] = {value=value, date=at, text=metric[3](value), delay=#bars / (period - 1) * 0.18}
		if value and (not peak or value > maximum) then maximum, peak = value, at end
	end
	local topValue = maximum
	maximum = math.max(maximum, 1)
	chart.PerformLayout = function(_, w, h)
		local width = (w - 64) / math.max(#bars, 1)
		for i, bar in ipairs(bars) do
			bar.x, bar.w = 48 + (i - 1) * width, math.max(2, width - 5)
			bar.h = bar.value and math.max(2, bar.value / maximum * (h - 74)) or 2
		end
	end
	chart.Paint = function(self, w, h)
		local elapsed = buildTime(self)
		RNDX.Draw(6, 0, 0, w, h, colors.card)
		RNDX.Draw(0, 46, h - 34, w - 60, 1, colors.grid)
		draw.SimpleText('0', 'ui.16', 8, h - 43, colors.muted)
		draw.SimpleText(metric[3](topValue), 'ui.16', 12, 10, colors.muted)
		local mx, my = self:CursorPos()
		local hovered
		for i, bar in ipairs(bars) do
			if bar.x then
				local over = self:IsHovered() and mx >= bar.x and mx <= bar.x + bar.w and my >= 30 and my <= h - 28
				local height = bar.h * buildProgress(elapsed, bar.delay)
				if height > 0 then RNDX.Draw(2, bar.x, h - 34 - height, bar.w, height, bar.value and (over and colors.green or colors.blue) or colors.grid) end
				if period == 7 or i == 1 or i == #bars or i % 5 == 0 then draw.SimpleText(bar.date, 'ui.16', bar.x + bar.w / 2, h - 23, colors.muted, TEXT_ALIGN_CENTER) end
				if over then hovered = bar end
			end
		end
		if hovered then draw.SimpleText(hovered.date .. ' · ' .. hovered.text, 'ui.18', w - 12, 10, colors.text, TEXT_ALIGN_RIGHT) end
	end
	hint(parent, peak and ('Пиковый день: ' .. peak .. ' · ' .. metric[3](topValue) .. '. Наведите на столбец для точного значения.') or 'Нет измерений отклика за этот период.', 26)
end

showProfile = function(data)
	local content = body(1)
	frame.Profile, frame.ProfileData = data.steamid, data
	label(content, data.name or data.steamid, 36, 'ui.24')
	hint(content, util.SteamIDFrom64(data.steamid) .. ' · ' .. freports.FormatRankName(data.rank or 'user') .. ' · ' .. (data.connected and (data.is_afk and 'Сейчас AFK' or 'Сейчас на сервере') or 'Не в сети'), 26)
	local toolbar = strip(content)
	for _, period in ipairs({7, 30}) do button(toolbar, period .. ' дней', function() frame.Period = period showProfile(data) end, 100) end
	if frame.CanBrowse then button(toolbar, 'Сравнить с...', function() frame.CompareA = data.steamid showCompare() end, 150) end
	local period = data.periods[frame.Period] or data.periods[tostring(frame.Period)] or {}
	local active = math.max(0, number(period.duty) - number(period.duty_afk))
	local rpTime = math.max(0, number(period.online) - number(period.afk) - active)
	cards(content, {{'Разобрано · ' .. frame.Period .. ' дн.', period.reports or 0}, {'Активная админ-профа', duration(active)}, {'Активное RP', duration(rpTime)}, {'Средний отклик', seconds(period.response and period.response.average)}})
	local loyalty = data.loyalty
	label(content, 'Лояльность · ' .. score(loyalty), 32, 'ui.20')
	hint(content, string.format('О: %d · П: %d · (О − П) / О × 100, минимум 1 балл. Считается с %s МСК.', loyalty.total, loyalty.missed, moscowDate('%d.%m.%Y %H:%M', loyalty.since)), 28)
	hint(content, 'Пропуск: жалоба ждёт минуту, и вы непрерывно доступны минуту. AFK, своя открытая жалоба и разбор другой исключаются. Позднее принятие убирает пропуск этой жалобы.', 44)
	if loyalty.total < 10 then hint(content, 'Мало данных: показатель предварительный. Балл сам по себе не оценивает качество разбора.', 26) end
	if frame.CanReset then
		button(strip(content), 'Сбросить лояльность', function()
			Derma_Query('Начать расчёт лояльности ' .. (data.name or data.steamid) .. ' заново? Жалобы, время и история сохранятся.', 'Сброс лояльности', 'Сбросить', function()
				if IsValid(frame) then request(4, data.steamid) end
			end, 'Отмена')
		end, 190)
	end
	local choice = ui.Create('DComboBox', strip(content))
	choice:Dock(FILL)
	for i, metric in ipairs(graphMetrics) do choice:AddChoice(metric[1], i, i == frame.GraphMetric) end
	local graphs = ui.Create('DSizeToContents', content)
	graphs:Dock(TOP)
	graphs:SetSizeX(false)
	graphs.Paint = nil
	local function redraw()
		graphs:Clear()
		for _, days in ipairs({7, 30}) do dailyChart(graphs, data.daily or {}, graphMetrics[frame.GraphMetric], days) end
		graphs:InvalidateLayout(true)
	end
	choice.OnSelect = function(_, _, _, value) frame.GraphMetric = value redraw() end
	redraw()
	label(content, 'Показатели за 7 и 30 дней', 32, 'ui.20')
	local list = makeList(content, {'Период', 'Онлайн', 'AFK', 'Админ-профа', 'Активно в профе', 'Разобрано', 'Средний отклик'}, 114)
	for _, days in ipairs({7, 30}) do
		local row = data.periods[days] or data.periods[tostring(days)] or {}
		list:AddLine(days .. ' дней', duration(row.online), duration(row.afk), duration(row.duty), duration(number(row.duty) - number(row.duty_afk)), row.reports or 0, seconds(row.response and row.response.average))
	end
	tableFonts(list)
	hint(content, 'Всего разобрано: ' .. (data.total_reports or 0) .. ' · Репутация: ' .. (data.rep or 0) .. ' · Общее время: ' .. (data.playtime and duration(data.playtime) or 'Нет данных'), 28)
	if data.steamid == LocalPlayer():SteamID64() and data.submitted then
		label(content, 'Мои обращения · 30 дней', 32, 'ui.20')
		hint(content, 'Отправлено: ' .. number(data.submitted.total) .. ' · Принято: ' .. number(data.submitted.accepted) .. ' · Среднее ожидание: ' .. seconds(data.submitted.average), 28)
	end
	hint(content, 'Отклик и лояльность собираются с ' .. moscowDate('%d.%m.%Y %H:%M', data.metrics_started) .. ' МСК. Прошлая история не содержит этих измерений.', 32)
	frame.Status:SetText('Профиль · сутки по МСК · онлайн и AFK обновляются раз в минуту')
end

local function showPage(data)
	body(0)
	frame.Profile = nil
	frame.Page, frame.LastPage = data.page, data
	frame.Prev:SetEnabled(data.page > 1)
	frame.Next:SetEnabled(data.more)
	frame.Status:SetText('Страница ' .. data.page .. ' · ' .. data.period .. ' дней · нажмите на строку, чтобы открыть профиль')
	local list = makeList(frame.Body, {'Место', 'Администратор', 'Разобрано', 'Онлайн', 'AFK', 'Активно в профе', 'Отклик', 'Лояльность'})
	list.Columns[1]:SetFixedWidth(76)
	list.Columns[2]:SetMinWidth(180)
	for i, row in ipairs(data.rows) do
		local line = list:AddLine((data.page - 1) * 10 + i, row.name, row.reports or '—', row.online and duration(row.online) or '—', row.afk and duration(row.afk) or '—', row.active and duration(row.active) or '—', seconds(row.response and row.response.average), score(row.loyalty))
		line.SteamID = row.steamid
	end
	tableFonts(list)
	list.OnRowSelected = function(_, _, line) request(1, line.SteamID) end
	if #data.rows == 0 then frame.Status:SetText('Нет данных. Найдите игрока по SteamID или нику.') end
end

local function periodControls(parent, callback)
	local row = strip(parent)
	for _, days in ipairs({7, 30}) do
		button(row, days .. ' дней', function()
			frame.Period, frame.From, frame.Finish = days, '', ''
			frame.DateFrom:SetValue('') frame.DateTo:SetValue('')
			callback()
		end, 90)
	end
	frame.DateFrom = entry(row, 'С: ДД.ММ.ГГГГ', 145)
	frame.DateTo = entry(row, 'По: ДД.ММ.ГГГГ', 145)
	frame.DateFrom:SetValue(frame.From)
	frame.DateTo:SetValue(frame.Finish)
	button(row, 'Применить даты', function()
		frame.From, frame.Finish = string.Trim(frame.DateFrom:GetValue()), string.Trim(frame.DateTo:GetValue())
		callback()
	end, 150)
	hint(parent, 'Дата окончания включается целиком. Пустые даты — последние ' .. frame.Period .. ' дней. Граница суток и часы — МСК (UTC+3).', 28)
end

local function selector(parent, title, value)
	local row = strip(parent)
	local caption = label(row, title, 34)
	caption:Dock(LEFT)
	caption:SetWide(155)
	local field = entry(row, 'SteamID / SteamID64', 230)
	field:SetValue(value or '')
	button(row, 'Игрок на сервере', function()
		local menu = ui.DermaMenu()
		for _, pl in ipairs(player.GetHumans()) do
			if pl:IsAdmin() or freports.config.WhoCanReceiveReports[pl:GetUserGroup()] then
				local id = pl:SteamID64()
				menu:AddOption(pl:Nick(), function() field:SetValue(id) end)
			end
		end
		menu:Open()
	end, 165)
	return field
end

showCompare = function(data)
	if not data then pendingID = nil timer.Remove(sendTimer) end
	local content = body(2)
	label(content, 'Сравнение администраторов', 36, 'ui.24')
	local a = selector(content, 'Администратор A', frame.CompareA)
	local b = selector(content, 'Администратор B', frame.CompareB)
	hint(content, 'В каждом поле можно указать SteamID (STEAM_0:1:12345) или SteamID64. Форматы можно смешивать.', 28)
	local function compare()
		frame.CompareA, frame.CompareB = string.Trim(a:GetValue()), string.Trim(b:GetValue())
		request(2, frame.CompareA, frame.CompareB, frame.From, frame.Finish)
	end
	periodControls(content, compare)
	button(strip(content), 'Сравнить', compare, 140)
	if not data then frame.Status:SetText('Выберите двух администраторов и период') return end
	local first, second = data.admins[1], data.admins[2]
	label(content, (first.name or first.steamid) .. '  /  ' .. (second.name or second.steamid), 36, 'ui.20')
	label(content, moscowDate('%d.%m.%Y', data.first) .. ' — ' .. moscowDate('%d.%m.%Y', data.last - 1) .. ' · МСК', 28)
	local values = {
		{'Разобранные жалобы ↑', number(first.metrics.reports), number(second.metrics.reports), tostring},
		{'Активно в админ-профе', number(first.metrics.active), number(second.metrics.active), duration},
		{'Средний отклик ↓', tonumber(first.response.average), tonumber(second.response.average), seconds},
		{'Разборов за час в профе ↑', number(first.metrics.active) > 0 and math.Round(number(first.metrics.reports) * 3600 / number(first.metrics.active), 2) or nil, number(second.metrics.active) > 0 and math.Round(number(second.metrics.reports) * 3600 / number(second.metrics.active), 2) or nil, tostring},
		{'Лояльность ↑', first.loyalty.score, second.loyalty.score, function(v) return v .. '/100' end}
	}
	for i, value in ipairs(values) do
		local row = strip(content, 76)
		local delay = (i - 1) * 0.035
		local maximum = math.max(value[2] or 0, value[3] or 0, 1)
		local left = value[2] and value[4](value[2]) or 'Нет данных'
		local right = value[3] and value[4](value[3]) or 'Нет данных'
		row.Paint = function(self, w, h)
			local elapsed = buildTime(self)
			local firstProgress = buildProgress(elapsed, delay)
			local secondProgress = buildProgress(elapsed, delay + 0.035)
			RNDX.Draw(6, 0, 0, w, h, colors.card)
			draw.SimpleText(value[1], 'ui.18', 12, 9, colors.text)
			draw.SimpleText('A: ' .. left .. '  /  B: ' .. right, 'ui.18', w - 12, 9, colors.text, TEXT_ALIGN_RIGHT)
			RNDX.Draw(2, 12, 38, w - 24, 9, colors.grid)
			RNDX.Draw(2, 12, 55, w - 24, 9, colors.grid)
			if value[2] and value[2] > 0 and firstProgress > 0 then RNDX.Draw(2, 12, 38, (w - 24) * value[2] / maximum * firstProgress, 9, colors.blue) end
			if value[3] and value[3] > 0 and secondProgress > 0 then RNDX.Draw(2, 12, 55, (w - 24) * value[3] / maximum * secondProgress, 9, colors.green) end
		end
	end
	hint(content, 'A — верхний синий столбец. B — нижний зелёный. ↑ больше лучше, ↓ меньше лучше. Время в профе показывает объём работы, а не качество.', 36)
	hint(content, string.format('Лояльность A: О=%d, П=%d, с %s. B: О=%d, П=%d, с %s. После сбросов периоды лояльности могут различаться.', first.loyalty.total, first.loyalty.missed, moscowDate('%d.%m', first.loyalty.since), second.loyalty.total, second.loyalty.missed, moscowDate('%d.%m', second.loyalty.since)), 36)
	hint(content, 'Учитывайте сложность жалоб, работу вне админ-профы и число измерений отклика: A — ' .. first.response.count .. ', B — ' .. second.response.count .. '. Общий победитель автоматически не назначается.', 36)
	frame.Status:SetText('Сравнение за выбранные даты · МСК · новые измерения с ' .. moscowDate('%d.%m.%Y', data.started))
end

local function showHeatmap(data)
	local content = body(3)
	label(content, 'Загруженность · дни и часы', 36, 'ui.24')
	periodControls(content, function() request(3, '', '', frame.From, frame.Finish) end)
	label(content, moscowDate('%d.%m.%Y', data.first) .. ' — ' .. moscowDate('%d.%m.%Y', data.last - 1) .. ' · МСК', 30)
	hint(content, 'В ячейке — максимальное ожидание до принятия, отмены или текущего момента. Учитываются также не принятые жалобы. Наведение: количество, среднее и очередь.', 42)
	local cells = {}
	for _, row in ipairs(data.rows) do cells[row.weekday * 24 + row.hour] = row end
	local weekdays = {'Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'}
	local chart = ui.Create('DPanel', content)
	chart:Dock(TOP)
	chart:SetTall(330)
	chart:DockMargin(0, 0, 0, 8)
	local boxes = {}
	chart.PerformLayout = function(_, w)
		boxes = {}
		local width = (w - 52) / 24
		for d = 1, 7 do
			for hour = 0, 23 do
				local row = cells[(d % 7) * 24 + hour]
				local wait = row and row.maximum
				local color = wait and (wait < 60 and colors.green or wait <= 120 and colors.yellow or colors.red) or colors.grid
				local textColor = row and colors.ink or colors.muted
				boxes[#boxes + 1] = {x=46 + hour * width, y=40 + (d - 1) * 39, w=width - 3, row=row, day=weekdays[d], hour=hour, text=wait and tostring(math.floor(wait)) or '—', color=Color(color.r, color.g, color.b, 0), textColor=Color(textColor.r, textColor.g, textColor.b, 0), delay=(d - 1) * 0.012 + hour * 0.004}
			end
		end
	end
	chart.Paint = function(self, w, h)
		local elapsed = buildTime(self)
		RNDX.Draw(6, 0, 0, w, h, colors.card)
		local width = (w - 52) / 24
		for hour = 0, 23 do draw.SimpleText(string.format('%02d', hour), 'ui.16', 46 + (hour + 0.5) * width - 2, 12, colors.muted, TEXT_ALIGN_CENTER) end
		for d = 1, 7 do draw.SimpleText(weekdays[d], 'ui.18', 8, 48 + (d - 1) * 39, colors.text) end
		for _, cell in ipairs(boxes) do
			local alpha = buildProgress(elapsed, cell.delay) * 255
			cell.color.a, cell.textColor.a = alpha, alpha
			RNDX.Draw(3, cell.x, cell.y, cell.w, 35, cell.color)
			draw.SimpleText(cell.text, 'ui.16', cell.x + cell.w / 2, cell.y + 9, cell.textColor, TEXT_ALIGN_CENTER)
		end
	end
	local details = hint(content, 'Наведите на ячейку, чтобы посмотреть подробности. Значения в секундах.', 42)
	local hovered
	chart.Think = function(self)
		local found
		if self:IsHovered() then
			local x, y = self:CursorPos()
			for _, cell in ipairs(boxes) do if x >= cell.x and x <= cell.x + cell.w and y >= cell.y and y <= cell.y + 35 then found = cell break end end
		end
		if hovered == found then return end
		hovered = found
		if found then
			local row = found.row
			details:SetText(found.day .. ' ' .. string.format('%02d:00–%02d:00', found.hour, found.hour + 1) .. (row and (' · Жалоб: ' .. row.total .. ' · Принято: ' .. row.accepted .. ' · В очереди: ' .. row.pending .. ' · Среднее до принятия: ' .. seconds(row.average) .. ' · Максимум: ' .. seconds(row.maximum)) or ' · Нет жалоб'))
		else
			details:SetText('Наведите на ячейку, чтобы посмотреть подробности. Значения в секундах.')
		end
	end
	hint(content, 'Зелёный: < 60 с — хорошо. Жёлтый: 60–120 с — нормально. Красный: > 120 с — долго. Серый: нет жалоб.', 32)
	hint(content, 'Один медленный разбор делает ячейку красной: это сигнал проверить пик нагрузки. Смотрите среднее и число замеров при наведении.', 34)
	frame.Status:SetText('Тепловая карта по времени создания жалобы · данные с ' .. moscowDate('%d.%m.%Y %H:%M', data.started) .. ' МСК')
end

local function open(search)
	if IsValid(frame) then frame:Remove() end
	frame = ui.Create('ui_frame')
	frame:SetTitle('Работа администрации · Репстатс')
	frame:DockPadding(16, 44, 16, 16)
	local layout = frame.PerformLayout
	frame.PerformLayout = function(self, w, h)
		layout(self, w, h)
		self.lblTitle:SetPos(16, 8)
		self.btnClose:SetPos(self:GetWide() - 44, 8)
		self.btnClose:SetSize(28, 28)
	end
	frame:SetSize(math.min(1220, ScrW() - 30), math.min(980, ScrH() - 30))
	frame:Center()
	frame:MakePopup()
	frame.Period, frame.Page, frame.Sort, frame.GraphMetric = 7, 1, 1, 1
	frame.From, frame.Finish = '', ''
	frame.OnRemove = function() timer.Remove(sendTimer) pendingID = nil end
	frame.Think = function()
		if pendingID and RealTime() - pendingAt > 15 then
			pendingID = nil
			timer.Remove(sendTimer)
			frame.Status:SetText('Не удалось получить ответ. Нажмите «Обновить».')
		end
	end
	local nav = strip(frame)
	frame.BrowseButton = button(nav, 'Рейтинг', function() request(0) end, 105)
	button(nav, 'Мой профиль', function() request(1, LocalPlayer():SteamID64()) end, 135)
	frame.CompareButton = button(nav, 'Сравнение', function() showCompare() end, 120)
	frame.HeatButton = button(nav, 'Тепловая карта', function() request(3, '', '', frame.From, frame.Finish) end, 160)
	button(nav, 'Обновить', function() if frame.LastRequest then request(unpack(frame.LastRequest)) end end, 110)
	frame.SearchBar = strip(frame)
	frame.Search = ui.Create('DTextEntry', frame.SearchBar)
	frame.Search:Dock(FILL)
	frame.Search:SetPlaceholderText('SteamID, SteamID64 или ник администратора')
	frame.Search:SetTextInset(10, 0)
	frame.Search:DockMargin(0, 0, 8, 0)
	frame.Search:SetValue(search)
	local function searchNow()
		frame.Page = 1
		local value = string.Trim(frame.Search:GetValue())
		local id = value:upper():match('^STEAM_%d:%d:%d+$') or (#value == 17 and value:match('^7656119%d+$'))
		request(id and 1 or 0, value)
	end
	frame.Search.OnEnter = searchNow
	local find = button(frame.SearchBar, 'Найти', searchNow, 90)
	find:Dock(RIGHT)
	find:DockMargin(0, 0, 0, 0)
	frame.Filters = strip(frame)
	for _, period in ipairs({7, 30}) do button(frame.Filters, 'Топ за ' .. period .. ' дней', function() frame.Period, frame.Page = period, 1 request(0) end, 140) end
	local sort = ui.Create('DComboBox', frame.Filters)
	sort:Dock(LEFT)
	sort:SetWide(280)
	sort:AddChoice('По разобранным жалобам', 1, true)
	sort:AddChoice('По активному времени в профе', 2)
	sort.OnSelect = function(_, _, _, value) frame.Sort, frame.Page = value, 1 request(0) end
	local footer = ui.Create('DPanel', frame)
	footer:Dock(BOTTOM)
	footer:SetTall(34)
	footer.Paint = nil
	frame.Prev = button(footer, 'Назад', function() frame.Page = frame.Page - 1 request(0, frame.LastPage and frame.LastPage.search) end, 80)
	frame.Next = button(footer, 'Далее', function() frame.Page = frame.Page + 1 request(0, frame.LastPage and frame.LastPage.search) end, 80)
	frame.Status = label(footer, '', 34, 'ui.16')
	frame.Status:Dock(FILL)
	frame.Status:SetTextInset(8, 0)
	frame.Status:SetWrap(true)
	frame.Body = ui.Create('DPanel', frame)
	frame.Body:Dock(FILL)
	frame.Body:DockMargin(0, 0, 0, 12)
	frame.Body:DockPadding(16, 16, 16, 16)
	frame.Body.Paint = function(_, w, h) RNDX.Draw(8, 0, 0, w, h, colors.background) end
	searchNow()
end

net.Receive('freports.analytics.open', function() open(net.ReadString()) end)
net.Receive('freports.analytics.result2', function()
	local id, kind, data = net.ReadUInt(16), net.ReadUInt(3), net.ReadTable()
	if not IsValid(frame) or pendingID ~= id then return end
	pendingID = nil
	frame.CanBrowse, frame.CanReset = data.can_browse, data.can_reset
	for _, control in ipairs({{frame.BrowseButton, 105}, {frame.CompareButton, 120}, {frame.HeatButton, 160}}) do
		control[1]:SetVisible(data.can_browse)
		control[1]:SetWide(data.can_browse and control[2] or 0)
		control[1]:DockMargin(0, 0, data.can_browse and 8 or 0, 0)
	end
	frame.SearchBar:SetVisible(data.can_browse and frame.View == 0)
	if data.error then
		frame.Status:SetText(data.error)
		if frame.LastPage and frame.View == 0 then
			frame.Page = frame.LastPage.page
			frame.Prev:SetEnabled(frame.Page > 1)
			frame.Next:SetEnabled(frame.LastPage.more)
		end
		return
	end
	if kind == 0 then showPage(data)
	elseif kind == 1 then showProfile(data)
	elseif kind == 2 then showCompare(data)
	elseif kind == 3 then showHeatmap(data)
	elseif kind == 4 and frame.ProfileData and frame.ProfileData.steamid == data.steamid then
		frame.ProfileData.loyalty = data.loyalty
		showProfile(frame.ProfileData)
		frame.Status:SetText('Лояльность сброшена. Остальные метрики сохранены.')
	end
end)

