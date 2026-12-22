-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_menu.lua
local MP = GmodRPProfiler
local F = MP.F

surface.CreateFont('mprof.mono',   { font = 'Consolas', size = 14, weight = 500, extended = true })
surface.CreateFont('mprof.monob',  { font = 'Consolas', size = 14, weight = 800, extended = true })
surface.CreateFont('mprof.small',  { font = 'Consolas', size = 12, weight = 500, extended = true })
surface.CreateFont('mprof.ui',     { font = 'Roboto', size = 15, weight = 500, extended = true })
surface.CreateFont('mprof.uib',    { font = 'Roboto', size = 16, weight = 700, extended = true })
surface.CreateFont('mprof.big',    { font = 'Roboto', size = 24, weight = 700, extended = true })

local accent = (istable(ui) and istable(ui.col) and ui.col.SUP) or Color(73, 127, 243)

local col = {
	bg      = Color(16, 16, 19),
	panel   = Color(24, 24, 28),
	panel2  = Color(31, 31, 36),
	line    = Color(48, 48, 55),
	text    = Color(228, 228, 232),
	dim     = Color(140, 140, 150),
	dim2    = Color(96, 96, 105),
	good    = Color(88, 208, 120),
	warn    = Color(240, 184, 64),
	bad     = Color(238, 88, 88),
	accent  = accent,
	graphA  = Color(120, 190, 255),
	graphB  = Color(238, 88, 88, 190),
	grid    = Color(42, 42, 50),
}

MP.Col = col

local frame

---@param v number
---@param warn number
---@param bad number
---@return table
local function Grade(v, warn, bad)
	if v >= bad then return col.bad end
	if v >= warn then return col.warn end
	return col.good
end

---@param fps number
---@return table
local function FpsColor(fps)
	if fps <= 0 then return col.dim end
	if fps < 40 then return col.bad end
	if fps < 70 then return col.warn end
	return col.good
end

---@param s string
---@param max number
---@return string
local function Short(s, max)
	s = tostring(s or '')
	if #s <= max then return s end
	return '…' .. s:sub(#s - max + 2)
end

local LIST = {}

function LIST:Init()
	self:SetMouseInputEnabled(true)
	self.Rows = {}
	self.Cols = {}
	self.Scroll = 0
	self.RowH = 19
	self.HeadH = 22
	self.Sel = -1
	self.Hover = -1
end

function LIST:SetColumns(c)
	self.Cols = c
end

function LIST:SetRows(r)
	self.Rows = r
	local maxs = math.max(0, #r - self:VisibleRows())
	if self.Scroll > maxs then self.Scroll = maxs end
end

---@return number
function LIST:VisibleRows()
	return math.max(1, math.floor((self:GetTall() - self.HeadH) / self.RowH))
end

function LIST:OnMouseWheeled(d)
	self.Scroll = math.Clamp(self.Scroll - d * 3, 0, math.max(0, #self.Rows - self:VisibleRows()))
	return true
end

function LIST:OnMousePressed(code)
	local _, my = self:CursorPos()
	local idx = math.floor((my - self.HeadH) / self.RowH) + 1 + self.Scroll

	if my < self.HeadH then
		local mx = self:CursorPos()
		local x = 0
		for i = 1, #self.Cols do
			local c = self.Cols[i]
			if mx >= x and mx < x + c.w then
				if self.OnHeader then self:OnHeader(c) end
				return
			end
			x = x + c.w
		end
		return
	end

	if self.Rows[idx] then
		self.Sel = idx
		if self.OnRow then self:OnRow(self.Rows[idx], code) end
	end
end

function LIST:Paint(w, h)
	surface.SetDrawColor(col.panel)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(col.panel2)
	surface.DrawRect(0, 0, w, self.HeadH)

	local x = 0
	for i = 1, #self.Cols do
		local c = self.Cols[i]
		local isSort = (self.SortKey and c.key == self.SortKey)
		draw.SimpleText(c.name .. (isSort and ' ▼' or ''), 'mprof.small', x + 5, self.HeadH / 2,
			isSort and col.accent or col.dim, 0, 1)
		x = x + c.w
	end

	surface.SetDrawColor(col.line)
	surface.DrawRect(0, self.HeadH - 1, w, 1)

	local mx, my = self:CursorPos()
	local hovIdx = (self:IsHovered() and my >= self.HeadH) and (math.floor((my - self.HeadH) / self.RowH) + 1 + self.Scroll) or -1

	local vis = self:VisibleRows()
	local y = self.HeadH

	for i = self.Scroll + 1, math.min(self.Scroll + vis, #self.Rows) do
		local row = self.Rows[i]

		if i == self.Sel then
			surface.SetDrawColor(col.accent.r, col.accent.g, col.accent.b, 55)
			surface.DrawRect(0, y, w, self.RowH)
		elseif i == hovIdx then
			surface.SetDrawColor(255, 255, 255, 12)
			surface.DrawRect(0, y, w, self.RowH)
		elseif i % 2 == 0 then
			surface.SetDrawColor(255, 255, 255, 5)
			surface.DrawRect(0, y, w, self.RowH)
		end

		x = 0
		for ci = 1, #self.Cols do
			local c = self.Cols[ci]
			local txt, cc = c.fmt(row)
			draw.SimpleText(txt or '', c.font or 'mprof.mono',
				c.right and (x + c.w - 6) or (x + 5), y + self.RowH / 2,
				cc or col.text, c.right and 2 or 0, 1)
			x = x + c.w
		end

		y = y + self.RowH
	end

	if #self.Rows > vis then
		local barH = math.max(20, h * vis / #self.Rows)
		local barY = self.HeadH + (h - self.HeadH - barH) * (self.Scroll / math.max(1, #self.Rows - vis))
		surface.SetDrawColor(col.line)
		surface.DrawRect(w - 4, barY, 3, barH)
	end
end

vgui.Register('mprof_list', LIST, 'Panel')

local GRAPH = {}

function GRAPH:Init()
	self:SetMouseInputEnabled(true)
	self.PinSeq = nil
	self.HoverIdx = nil
end

---@return number, number, number, number
function GRAPH:Area()
	return 46, 8, self:GetWide() - 56, self:GetTall() - 30
end

function GRAPH:OnMousePressed()
	if not self.HoverIdx then return end

	local b = MP.BucketAt(self.HoverIdx)
	if not b then return end

	self.PinSeq = (self.PinSeq == b.seq) and nil or b.seq
end

---@return number|nil
function GRAPH:PinnedIdx()
	if not self.PinSeq then return nil end

	local i = MP.BucketFill - (MP.BucketSeq - self.PinSeq)
	if i < 1 or i > MP.BucketFill then return nil end

	local b = MP.BucketAt(i)
	if not b or b.seq ~= self.PinSeq then return nil end

	return i
end

---@return table|nil, number|nil
function GRAPH:Current()
	local i = self:PinnedIdx() or self.HoverIdx
	if not i then return nil end
	return MP.BucketAt(i), i
end

function GRAPH:Paint(w, h)
	surface.SetDrawColor(col.panel)
	surface.DrawRect(0, 0, w, h)

	local gx, gy, gw, gh = self:Area()
	local fill = MP.BucketFill

	surface.SetDrawColor(col.bg)
	surface.DrawRect(gx, gy, gw, gh)

	if fill < 2 then
		draw.SimpleText(MP.Recording and 'сбор данных…' or 'нажмите «Старт», чтобы начать запись',
			'mprof.ui', gx + gw / 2, gy + gh / 2, col.dim, 1, 1)
		return
	end

	local maxFps = 60
	for i = 1, fill do
		local b = MP.BucketAt(i)
		if b and b.fps > maxFps then maxFps = b.fps end
	end
	local yMax = math.ceil(maxFps / 30) * 30

	for _, g in ipairs({ 30, 60, 100, 144, 240 }) do
		if g <= yMax then
			local y = gy + gh - (g / yMax) * gh
			surface.SetDrawColor(col.grid)
			surface.DrawRect(gx, y, gw, 1)
			draw.SimpleText(g, 'mprof.small', gx - 6, y, col.dim2, 2, 1)
		end
	end

	local bw = gw / fill

	surface.SetDrawColor(col.graphB)
	for i = 1, fill do
		local b = MP.BucketAt(i)
		if b and b.fpsMin > 0 then
			local v = math.min(b.fpsMin, yMax)
			local y = gy + gh - (v / yMax) * gh
			surface.DrawRect(gx + (i - 1) * bw, y, math.max(1, bw), gy + gh - y)
		end
	end

	surface.SetDrawColor(col.graphA)
	local px, py
	for i = 1, fill do
		local b = MP.BucketAt(i)
		if b then
			local v = math.min(b.fps, yMax)
			local x = gx + (i - 0.5) * bw
			local y = gy + gh - (v / yMax) * gh
			if px then surface.DrawLine(px, py, x, y) end
			px, py = x, y
		end
	end

	local secs = fill * MP.Cfg.BucketTime
	draw.SimpleText('-' .. F(secs, 0) .. ' c', 'mprof.small', gx, gy + gh + 4, col.dim2, 0, 0)
	draw.SimpleText('сейчас', 'mprof.small', gx + gw, gy + gh + 4, col.dim2, 2, 0)
	draw.SimpleText('■ средний FPS', 'mprof.small', gx + gw / 2 - 60, gy + gh + 4, col.graphA, 1, 0)
	draw.SimpleText('■ худший кадр', 'mprof.small', gx + gw / 2 + 60, gy + gh + 4, col.graphB, 1, 0)

	self.HoverIdx = nil
	if self:IsHovered() then
		local mx, my = self:CursorPos()
		if mx >= gx and mx <= gx + gw and my >= gy and my <= gy + gh then
			self.HoverIdx = math.Clamp(math.floor((mx - gx) / bw) + 1, 1, fill)
		end
	end

	local pin = self:PinnedIdx()
	local idx = pin or self.HoverIdx
	if idx then
		local x = gx + (idx - 0.5) * bw
		surface.SetDrawColor(pin and col.accent or Color(255, 255, 255, 120))
		surface.DrawRect(x, gy, 1, gh)

		local b = MP.BucketAt(idx)
		if b then
			draw.SimpleText(F(b.fps, 0) .. ' fps  /  мин ' .. F(b.fpsMin, 0),
				'mprof.monob', math.Clamp(x, gx + 60, gx + gw - 60), gy + 10, FpsColor(b.fpsMin), 1, 1)
		end
	end

	if pin then
		draw.SimpleText('закреплено — клик, чтобы снять', 'mprof.small', gx + gw - 4, gy + 4, col.accent, 2, 0)
	end
end

vgui.Register('mprof_graph', GRAPH, 'Panel')

---@param parent Panel
---@param text string
---@param fn function
---@return Panel
local function Btn(parent, text, fn)
	local b = vgui.Create('DButton', parent)
	b:SetText('')
	b.Label = text
	b.DoClick = fn

	b.Paint = function(s, w, h)
		local bg = s:IsHovered() and col.panel2 or col.panel
		if s.Active then bg = col.accent end
		surface.SetDrawColor(bg)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(col.line)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(s.Label, 'mprof.ui', w / 2, h / 2, s.Active and Color(255, 255, 255) or col.text, 1, 1)
	end

	return b
end

---@param parent Panel
---@return Panel
local function BuildGraphTab(parent)
	local p = vgui.Create('Panel', parent)
	p.Paint = function() end

	local graph = vgui.Create('mprof_graph', p)
	graph:Dock(TOP)
	graph:SetTall(260)

	local info = vgui.Create('Panel', p)
	info:Dock(FILL)
	info:DockMargin(0, 6, 0, 0)

	local list = vgui.Create('mprof_list', info)
	list:Dock(FILL)
	list:SetColumns({
		{ name = 'мс',     w = 70,  right = true, fmt = function(r) return F(r.ms, 3), Grade(r.ms, 1, 3) end },
		{ name = 'вызовов',w = 62,  right = true, fmt = function(r) return tostring(r.calls or 0), col.dim end },
		{ name = 'тип',    w = 66,  fmt = function(r) return tostring(r.kind or ''), col.dim2 end },
		{ name = 'что',    w = 330, fmt = function(r) return Short(r.key, 46), col.text end },
		{ name = 'файл',   w = 420, fmt = function(r) return Short(r.src, 52) .. ':' .. (r.line or 0), col.dim end },
	})

	list.OnRow = function(s, row)
		SetClipboardText(tostring(row.src) .. ':' .. tostring(row.line))
		surface.PlaySound('buttons/button15.wav')
	end

	local head = vgui.Create('Panel', info)
	head:Dock(TOP)
	head:SetTall(46)
	head.Paint = function(s, w, h)
		surface.SetDrawColor(col.panel)
		surface.DrawRect(0, 0, w, h)

		local b, idx = graph:Current()
		if not b then
			draw.SimpleText('наведите курсор на график — покажу, что ело кадр в этот момент (клик — закрепить, клик по строке — скопировать путь)',
				'mprof.ui', 10, h / 2, col.dim, 0, 1)
			return
		end

		local ago = (MP.BucketFill - idx) * MP.Cfg.BucketTime
		local frameMs = b.frames > 0 and (b.sumFT / b.frames * 1000) or 0
		local luaMs = b.frames > 0 and (b.luaMs / b.frames) or 0

		local parts = {
			{ '-' .. F(ago, 1) .. ' c', col.dim },
			{ F(b.fps, 1) .. ' fps', FpsColor(b.fps) },
			{ 'мин ' .. F(b.fpsMin, 1) .. ' fps', FpsColor(b.fpsMin) },
			{ 'кадр ' .. F(frameMs, 2) .. ' мс', col.text },
			{ 'худший ' .. F(b.worstFT * 1000, 2) .. ' мс', Grade(b.worstFT * 1000, 20, 33) },
			{ 'Lua ' .. F(luaMs, 2) .. ' мс', Grade(luaMs, 3, 7) },
			{ 'движок ' .. F(math.max(frameMs - luaMs, 0), 2) .. ' мс', col.dim },
			{ 'мусор ' .. F(b.alloc / math.max(b.frames, 1), 0) .. ' КБ/кадр', Grade(b.alloc / math.max(b.frames, 1), 60, 200) },
		}

		local x = 10
		for _, pt in ipairs(parts) do
			surface.SetFont('mprof.monob')
			local tw = surface.GetTextSize(pt[1])
			draw.SimpleText(pt[1], 'mprof.monob', x, 14, pt[2], 0, 1)
			x = x + tw + 16
		end

		draw.SimpleText(b.nFn > 0 and 'снизу: функции из глубокого режима' or 'снизу: самое дорогое в этот момент (собственное время)',
			'mprof.small', 10, 34, col.dim2, 0, 1)
	end

	local rows = {}
	local lastIdx, lastFill = -1, -1

	p.Think = function()
		local b, idx = graph:Current()
		if not b then
			if #rows > 0 then
				for i = #rows, 1, -1 do rows[i] = nil end
				list:SetRows(rows)
			end
			return
		end

		if idx == lastIdx and MP.BucketFill == lastFill and not MP.Recording then return end
		lastIdx, lastFill = idx, MP.BucketFill

		for i = #rows, 1, -1 do rows[i] = nil end

		local frames = math.max(b.frames, 1)
		for i = 1, b.nTop do
			local e = b.top[i]
			rows[#rows + 1] = { ms = e.ms / frames, calls = math.floor(e.calls / frames + 0.5), kind = e.kind, key = e.key, src = e.src, line = e.line }
		end

		if b.nFn > 0 and b.fnTotal and b.fnTotal > 0 then
			for i = 1, b.nFn do
				local e = b.fn[i]
				rows[#rows + 1] = {
					ms = 0, calls = e.calls, kind = 'sample ' .. F(e.ms / b.fnTotal * 100, 0) .. '%',
					key = tostring(e.key), src = e.src, line = e.line,
				}
			end
		end

		list:SetRows(rows)
	end

	p.PerformLayout = function(s, w, h)
		graph:SetTall(math.max(180, math.floor(h * 0.46)))
	end

	return p
end

---@param parent Panel
---@return Panel
local function BuildMetricsTab(parent)
	local p = vgui.Create('Panel', parent)
	p.Paint = function() end

	local bar = vgui.Create('Panel', p)
	bar:Dock(TOP)
	bar:SetTall(26)
	bar.Paint = function() end

	local search = vgui.Create('DTextEntry', bar)
	search:Dock(LEFT)
	search:SetWide(240)
	search:SetFont('mprof.ui')
	search:SetPlaceholderText('фильтр по имени или файлу…')

	local hint = vgui.Create('DLabel', bar)
	hint:Dock(FILL)
	hint:DockMargin(10, 0, 0, 0)
	hint:SetFont('mprof.small')
	hint:SetTextColor(col.dim2)
	hint:SetText('клик по заголовку — сортировка, клик по строке — скопировать путь к файлу')

	local list = vgui.Create('mprof_list', p)
	list:Dock(FILL)
	list:DockMargin(0, 6, 0, 0)
	list.SortKey = 'excl'

	list:SetColumns({
		{ name = 'мс/кадр',  w = 74, right = true, key = 'excl',
		  fmt = function(r) return F(r.perFrame, 3), Grade(r.perFrame, 0.5, 2) end },
		{ name = '%',        w = 48, right = true, key = 'pct',
		  fmt = function(r) return F(r.pct, 1), col.dim end },
		{ name = 'полн.',    w = 66, right = true, key = 'incl',
		  fmt = function(r) return F(r.inclFrame, 3), col.dim end },
		{ name = 'пик мс',   w = 66, right = true, key = 'peak',
		  fmt = function(r) return F(r.peakMs, 2), Grade(r.peakMs, 8, 20) end },
		{ name = 'выз/кадр', w = 70, right = true, key = 'calls',
		  fmt = function(r) return F(r.callsFrame, 1), col.dim end },
		{ name = 'тип',      w = 66, fmt = function(r) return r.kind or '', col.dim2 end },
		{ name = 'что',      w = 300, key = 'key', fmt = function(r) return Short(r.key, 42), col.text end },
		{ name = 'файл',     w = 400, fmt = function(r) return Short(r.src, 50) .. ':' .. r.line, col.dim end },
	})

	list.OnHeader = function(s, c)
		if not c.key then return end
		s.SortKey = c.key
	end

	list.OnRow = function(s, row)
		SetClipboardText(tostring(row.src) .. ':' .. tostring(row.line))
		surface.PlaySound('buttons/button15.wav')
	end

	local rows, sorted = {}, {}
	local nextUpd = 0

	p.Think = function()
		if RealTime() < nextUpd then return end
		nextUpd = RealTime() + 0.35

		local q = string.lower(search:GetValue() or '')
		local frames = math.max(MP.Frames, 1)
		local s = MP.Summary()

		MP.SortedUnits('excl', sorted, (q ~= '') and function(u)
			return string.find(string.lower(u.key), q, 1, true) ~= nil
				or string.find(string.lower(u.src), q, 1, true) ~= nil
		end or nil)

		for i = #rows, 1, -1 do rows[i] = nil end

		for i = 1, #sorted do
			local u = sorted[i]
			rows[i] = {
				perFrame = u.excl * 1000 / frames,
				inclFrame = u.incl * 1000 / frames,
				pct = s.frameMs > 0 and (u.excl * 1000 / frames / s.frameMs * 100) or 0,
				peakMs = u.peak * 1000,
				callsFrame = u.calls / frames,
				excl = u.excl, incl = u.incl, peak = u.peak, calls = u.calls,
				kind = u.kind, key = u.key, src = u.src, line = u.line,
			}
		end

		if list.SortKey and list.SortKey ~= 'excl' then
			local k = list.SortKey
			table.sort(rows, function(a, b)
				if k == 'key' then return tostring(a.key) < tostring(b.key) end
				return (a[k] or 0) > (b[k] or 0)
			end)
		end

		list:SetRows(rows)
	end

	return p
end

---@param parent Panel
---@return Panel
local function BuildCountersTab(parent)
	local p = vgui.Create('Panel', parent)
	p.Paint = function() end

	local list = vgui.Create('mprof_list', p)
	list:Dock(FILL)
	list.RowH = 30
	list:SetColumns({
		{ name = 'за кадр', w = 80, right = true, fmt = function(r) return F(r.per, 2), Grade(r.per, r.warn, r.bad) end },
		{ name = 'всего',   w = 90, right = true, fmt = function(r) return tostring(r.total), col.dim end },
		{ name = 'вызов',   w = 230, font = 'mprof.ui', fmt = function(r) return r.name, col.text end },
		{ name = 'почему это важно', w = 640, font = 'mprof.ui', fmt = function(r) return r.hint, col.dim end },
	})

	local rows = {}
	local nextUpd = 0

	p.Think = function()
		if RealTime() < nextUpd then return end
		nextUpd = RealTime() + 0.3

		local frames = math.max(MP.Frames, 1)
		for i = #rows, 1, -1 do rows[i] = nil end

		for _, ci in ipairs(MP.CounterInfo) do
			rows[#rows + 1] = {
				per = (MP.CTotal[ci.key] or 0) / frames,
				total = MP.CTotal[ci.key] or 0,
				name = ci.name, hint = ci.hint, warn = ci.warn, bad = ci.bad,
			}
		end

		table.sort(rows, function(a, b) return (a.per / math.max(a.warn, 0.01)) > (b.per / math.max(b.warn, 0.01)) end)
		list:SetRows(rows)
	end

	return p
end

---@param parent Panel
---@return Panel
local function BuildSpikeTab(parent)
	local p = vgui.Create('Panel', parent)
	p.Paint = function() end

	local left = vgui.Create('mprof_list', p)
	left:Dock(LEFT)
	left:SetWide(280)
	left:SetColumns({
		{ name = 'кадр мс', w = 76, right = true, fmt = function(r) return F(r.ms, 1), Grade(r.ms, 25, 50) end },
		{ name = 'Lua мс',  w = 70, right = true, fmt = function(r) return F(r.luaMs, 1), col.dim end },
		{ name = 'когда',   w = 120, fmt = function(r) return '-' .. F(RealTime() - r.real, 0) .. ' c', col.dim2 end },
	})

	local right = vgui.Create('mprof_list', p)
	right:Dock(FILL)
	right:DockMargin(6, 0, 0, 0)
	right:SetColumns({
		{ name = 'мс',   w = 74, right = true, fmt = function(r) return F(r.ms, 3), Grade(r.ms, 1, 4) end },
		{ name = 'выз',  w = 50, right = true, fmt = function(r) return tostring(r.calls or 0), col.dim end },
		{ name = 'что',  w = 300, fmt = function(r) return Short(r.key, 42), col.text end },
		{ name = 'файл', w = 420, fmt = function(r) return Short(r.src, 52) .. ':' .. (r.line or 0), col.dim end },
	})

	right.OnRow = function(s, row)
		SetClipboardText(tostring(row.src) .. ':' .. tostring(row.line))
		surface.PlaySound('buttons/button15.wav')
	end

	local rows, det = {}, {}
	local sel

	left.OnRow = function(s, row)
		sel = row.spike
		for i = #det, 1, -1 do det[i] = nil end
		for i = 1, sel.n do
			local e = sel.list[i]
			det[#det + 1] = { ms = e.ms, calls = e.calls, key = e.key, src = e.src, line = e.line }
		end
		right:SetRows(det)
	end

	local nextUpd = 0
	p.Think = function()
		if RealTime() < nextUpd then return end
		nextUpd = RealTime() + 0.5

		for i = #rows, 1, -1 do rows[i] = nil end
		for i = #MP.Spikes, 1, -1 do
			local e = MP.Spikes[i]
			rows[#rows + 1] = { ms = e.ms, luaMs = e.luaMs, real = e.real, spike = e }
		end
		left:SetRows(rows)
	end

	return p
end

---@param parent Panel
---@return Panel
local function BuildStateTab(parent)
	local p = vgui.Create('Panel', parent)

	local nextUpd = 0
	local lists = {}

	local function mk(title, w)
		local c = vgui.Create('Panel', p)
		c:Dock(LEFT)
		c:SetWide(w)
		c:DockMargin(0, 0, 6, 0)
		c.Paint = function(s, ww, hh)
			surface.SetDrawColor(col.panel)
			surface.DrawRect(0, 0, ww, hh)
			draw.SimpleText(title, 'mprof.uib', 8, 12, col.text, 0, 1)
		end

		local l = vgui.Create('mprof_list', c)
		l:Dock(FILL)
		l:DockMargin(0, 26, 0, 0)
		l:SetColumns({
			{ name = 'кол-во', w = 64, right = true, fmt = function(r) return tostring(r.n), col.accent end },
			{ name = 'имя',    w = 300, fmt = function(r) return Short(r.name, 40), col.text end },
		})

		lists[#lists + 1] = l
		return l
	end

	local lEnt = mk('Энтити на клиенте', 320)
	local lPanel = mk('VGUI панели', 320)
	local lHook = mk('Хуков на событие', 320)

	local summary = vgui.Create('Panel', p)
	summary:Dock(FILL)
	summary.Paint = function(s, w, h)
		surface.SetDrawColor(col.panel)
		surface.DrawRect(0, 0, w, h)

		local cs = MP.Census
		local cov = MP.Coverage or {}
		local sm = MP.Summary()

		local y = 12
		local function line(a, b, c2)
			draw.SimpleText(a, 'mprof.ui', 10, y, col.dim, 0, 1)
			draw.SimpleText(b, 'mprof.monob', 200, y, c2 or col.text, 0, 1)
			y = y + 20
		end

		draw.SimpleText('Итого', 'mprof.uib', 10, y, col.text, 0, 1)
		y = y + 24

		line('FPS средний', F(sm.fpsAvg, 1), FpsColor(sm.fpsAvg))
		line('FPS минимальный', F(sm.fpsMin, 1), FpsColor(sm.fpsMin))
		line('Кадр', F(sm.frameMs, 2) .. ' мс')
		line('Lua', F(sm.luaMs, 2) .. ' мс (' .. F(sm.luaPct, 0) .. '%)', Grade(sm.luaPct, 25, 45))
		line('Движок / не Lua', F(sm.engineMs, 2) .. ' мс', col.dim)
		line('Худший кадр', F(sm.worstFrameMs, 1) .. ' мс', Grade(sm.worstFrameMs, 25, 50))
		line('Оверхед профайлера', '~' .. F(sm.overheadMs, 3) .. ' мс', col.dim2)
		line('Lua память', F(cs.mem / 1024, 1) .. ' МБ', col.dim)
		line('Энтити / панели', cs.entTotal .. ' / ' .. cs.panelTotal, col.dim)
		line('Хуков всего', tostring(cs.hookTotal), col.dim)

		y = y + 10
		draw.SimpleText('Покрытие замерами', 'mprof.uib', 10, y, col.text, 0, 1)
		y = y + 24

		line('Хуки', tostring(cov.hookCount or 0) .. ' (' .. tostring(cov.hooks) .. ')', col.dim)
		line('Методы гейммода', tostring(cov.gamemode), col.dim)
		line('Таймеры', tostring(cov.timers), col.dim)
		line('net-обработчики', tostring(cov.net), col.dim)
		line('Энтити (Draw/Think)', tostring(cov.entities), col.dim)
		line('Панели (классы)', tostring(cov.panels), col.dim)
		line('Панели (живые)', tostring(cov.livePanels), col.dim)
		line('Всего обёрток', tostring(cov.total), col.accent)
	end

	p.Think = function()
		if RealTime() < nextUpd then return end
		nextUpd = RealTime() + 2

		MP.UpdateCensus()
		local cs = MP.Census
		lEnt:SetRows(cs.entTop)
		lPanel:SetRows(cs.panelTop)
		lHook:SetRows(cs.hookTop)
	end

	return p
end

function MP.OpenMenu()
	if IsValid(frame) then frame:Remove() end

	local w = math.min(1320, ScrW() - 60)
	local h = math.min(830, ScrH() - 60)

	local useUI = istable(ui) and isfunction(ui.Create) and vgui.GetControlTable('ui_frame') ~= nil
	local topY

	if useUI then
		frame = ui.Create('ui_frame', function(s)
			s:SetTitle('GmodRP Profiler — клиентская производительность')
			s:SetSize(w, h)
			s:Center()
			s:MakePopup()
		end)
		topY = frame:GetTitleHeight()
	else
		frame = vgui.Create('DFrame')
		frame:SetTitle('GmodRP Profiler')
		frame:SetSize(w, h)
		frame:Center()
		frame:MakePopup()
		topY = 26
	end

	frame.OldPaint = frame.Paint
	frame.Paint = function(s, ww, hh)
		surface.SetDrawColor(col.bg)
		surface.DrawRect(0, 0, ww, hh)
		surface.SetDrawColor(col.line)
		surface.DrawOutlinedRect(0, 0, ww, hh, 1)
		draw.SimpleText('GmodRP Profiler', 'mprof.uib', 10, topY / 2, col.text, 0, 1)
	end

	local body = vgui.Create('Panel', frame)
	body:SetPos(6, topY)
	body:SetSize(w - 12, h - topY - 6)
	body.Paint = function() end

	local bar = vgui.Create('Panel', body)
	bar:Dock(TOP)
	bar:SetTall(30)
	bar.Paint = function() end

	local bStart = Btn(bar, 'Старт', function() end)
	bStart:Dock(LEFT)
	bStart:SetWide(110)

	local bReset = Btn(bar, 'Сброс', function()
		MP.Reset()
		surface.PlaySound('buttons/button15.wav')
	end)
	bReset:Dock(LEFT)
	bReset:DockMargin(6, 0, 0, 0)
	bReset:SetWide(80)

	local bDeep = Btn(bar, 'Глубокий режим', function() MP.SamplerToggle() end)
	bDeep:Dock(LEFT)
	bDeep:DockMargin(6, 0, 0, 0)
	bDeep:SetWide(150)

	local bOverlay = Btn(bar, 'Оверлей', function() MP.ToggleOverlay() end)
	bOverlay:Dock(LEFT)
	bOverlay:DockMargin(6, 0, 0, 0)
	bOverlay:SetWide(100)

	local bExport = Btn(bar, 'Выгрузить отчёт', function(s)
		local name = MP.Export()
		chat.AddText(col.accent, '[Profiler] ', col.text, 'отчёт: garrysmod/data/' .. tostring(name))
		SetClipboardText(MP.BuildReport())
		surface.PlaySound('buttons/button15.wav')
	end)
	bExport:Dock(LEFT)
	bExport:DockMargin(6, 0, 0, 0)
	bExport:SetWide(150)

	local status = vgui.Create('DPanel', bar)
	status:Dock(FILL)
	status:DockMargin(10, 0, 0, 0)
	status.Paint = function(s, ww, hh)
		local sm = MP.Summary()
		local txt

		if MP.Recording then
			txt = string.format('пишу %s c  •  %s fps  •  кадр %s мс  •  Lua %s мс (%s%%)  •  просадок %d',
				F(sm.elapsed, 0), F(1 / math.max(MP.LastFT, 0.0001), 0), F(MP.LastFT * 1000, 1),
				F(MP.LastLuaMs, 2), F(sm.luaPct, 0), #MP.Spikes)
		elseif MP.Frames > 0 then
			txt = string.format('остановлено  •  %s c, %d кадров  •  средний %s fps  •  минимум %s fps',
				F(sm.elapsed, 0), sm.frames, F(sm.fpsAvg, 1), F(sm.fpsMin, 1))
		else
			txt = 'нажмите «Старт», походите по проблемным местам, затем смотрите график'
		end

		draw.SimpleText(txt, 'mprof.ui', 0, hh / 2, MP.Recording and col.text or col.dim, 0, 1)

		if MP.SamplerActive then
			draw.SimpleText('глубокий режим: FPS занижен, смотрите на доли, не на абсолютные мс',
				'mprof.small', 0, hh - 4, col.warn, 0, 4)
		end
	end

	local tabs = vgui.Create('Panel', body)
	tabs:Dock(TOP)
	tabs:SetTall(30)
	tabs:DockMargin(0, 6, 0, 0)
	tabs.Paint = function() end

	local content = vgui.Create('Panel', body)
	content:Dock(FILL)
	content:DockMargin(0, 6, 0, 0)
	content.Paint = function() end

	local pages, btns = {}, {}

	local function Show(i)
		for k, pg in ipairs(pages) do
			pg:SetVisible(k == i)
			if k == i then pg:Dock(FILL) else pg:Dock(NODOCK) end
			btns[k].Active = (k == i)
		end
	end

	local defs = {
		{ 'График', BuildGraphTab },
		{ 'Метрики', BuildMetricsTab },
		{ 'Счётчики', BuildCountersTab },
		{ 'Просадки', BuildSpikeTab },
		{ 'Состояние', BuildStateTab },
	}

	for i, d in ipairs(defs) do
		local pg = d[2](content)
		pg:SetVisible(false)
		pages[i] = pg

		local b = Btn(tabs, d[1], function() Show(i) end)
		b:Dock(LEFT)
		b:SetWide(120)
		b:DockMargin(0, 0, 4, 0)
		btns[i] = b
	end

	Show(1)

	bStart.DoClick = function()
		MP.Toggle()
		surface.PlaySound('buttons/button15.wav')
	end

	bStart.Think = function(s)
		s.Label = MP.Recording and 'Стоп' or 'Старт'
		s.Active = MP.Recording
	end

	bDeep.Think = function(s) s.Active = MP.SamplerActive end
	bOverlay.Think = function(s) s.Active = MP.OverlayOn end

	return frame
end

concommand.Add('gmodrp_profiler', function()
	if not MP.CanUse(LocalPlayer()) then
		chat.AddText(Color(235, 10, 10), '[Profiler] ', Color(255, 255, 255), 'нет доступа.')
		return
	end

	MP.OpenMenu()
end)

