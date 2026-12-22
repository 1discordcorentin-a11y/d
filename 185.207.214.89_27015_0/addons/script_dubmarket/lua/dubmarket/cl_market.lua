-- oink.industries
-- lua source: addons/script_dubmarket/lua/dubmarket/cl_market.lua
local cfg = IMarket.Config

local col_back = Color(16, 24, 38, 245)
local col_row = Color(255, 255, 255, 10)
local col_row_hover = Color(255, 255, 255, 24)
local col_border = Color(255, 255, 255, 61)
local col_grey = Color(255, 255, 255, 120)
local col_money = Color(234, 193, 89)
local col_red = Color(255, 94, 85)

local col_tab = Color(255, 255, 255, 10)
local col_tab_active = Color(255, 255, 255, 30)
local col_thumb = Color(26, 26, 28)
local col_plate = Color(16, 16, 18, 210)

local col_accent = Color(64, 210, 180)

local function accent()
	return col_accent
end

local function drawBack(x, y, w, h, clr, radius)
	radius = radius or 8

	RNDX.Draw(radius, x, y, w, h, clr, RNDX.SHAPE_FIGMA)
	RNDX.DrawOutlined(radius, x, y, w, h, col_border, 1, RNDX.SHAPE_FIGMA)
end

local function makeFrame(title, w, h)
	local fr = ui.Create('ui_frame', function(self)
		self:SetTitle(title)
		self:SetSize(w, h)
		self:Center()
		self:MakePopup()
		self:SetDraggable(true)

		function self:OnKeyCodeReleased(key)
			if (key == KEY_ESCAPE) then
				self:Close()
				gui.HideGameUI()
			end
		end
	end)

	return fr
end

local function plural(count, one, few, many)
	local last, tail = count % 10, count % 100

	if (tail >= 11) and (tail <= 14) then return many end
	if (last == 1) then return one end
	if (last >= 2) and (last <= 4) then return few end

	return many
end

local function findDupes(path, out)
	local files, dirs = file.Find(path .. '/*', 'DATA')

	for _, name in ipairs(files or {}) do
		out[#out + 1] = path .. '/' .. name
	end

	for _, dir in ipairs(dirs or {}) do
		findDupes(path .. '/' .. dir, out)
	end

	return out
end

local market

--
--	Постройки грузятся с сервера по одной и кэшируются на сессию.
--	Ключ кэша — ckey лота ('s:' для построек сервера, 'p:' для игроков),
--	чтобы лот игрока не перебил одноимённую постройку сервера
--
--	cache[ckey]    — распакованный список пропов
--	pending[ckey]  — время отправки запроса, math.huge пока лот стоит в очереди
--	failed[ckey]   — сервер отказал либо ответ так и не пришёл
--
local cache = {}
local pending = {}
local failed = {}
local attempts = {}
local queue = {}
local nextRequest = 0

local requestTimeout = 8
local maxAttempts = 4

--
--	Миниатюры: постройка рисуется в рендертаргет один раз, дальше это обычная текстура
--
local thumbs = {}
local thumbQueue = {}
local thumbQueued = {}

local function markFailed(ckey)
	failed[ckey] = true
	pending[ckey] = nil

	if (thumbs[ckey] == nil) then thumbs[ckey] = false end
end

local function queueThumb(ckey)
	if thumbQueued[ckey] or (thumbs[ckey] ~= nil) or (not cache[ckey]) then return end

	thumbQueued[ckey] = true
	thumbQueue[#thumbQueue + 1] = ckey
end

local function retryPreview(ckey)
	failed[ckey] = nil
	attempts[ckey] = nil
	pending[ckey] = nil
	thumbs[ckey] = nil
end

local function requestPreview(ckey, key, server)
	if cache[ckey] or failed[ckey] or pending[ckey] then return end

	if ((attempts[ckey] or 0) >= maxAttempts) then
		markFailed(ckey)

		return
	end

	pending[ckey] = math.huge
	queue[#queue + 1] = {ckey = ckey, key = key, server = server == true}
end

--
--	Постройка может лежать в кэше, а миниатюра потеряться — например меню закрыли,
--	пока она стояла в очереди на отрисовку. Тогда рисуем её заново, а не ждём сервер
--
local function ensurePreview(ckey, key, server)
	if cache[ckey] then
		queueThumb(ckey)

		return
	end

	requestPreview(ckey, key, server)
end

hook.Add('Think', 'IMarket.Requests', function()
	local now = CurTime()

	for ckey, sent in pairs(pending) do
		if ((now - sent) > requestTimeout) then
			pending[ckey] = nil

			if ((attempts[ckey] or 0) >= maxAttempts) then markFailed(ckey) end
		end
	end

	if (#queue == 0) then return end

	if (not IsValid(market)) then
		for _, job in ipairs(queue) do pending[job.ckey] = nil end

		queue = {}

		return
	end

	if (now < nextRequest) then return end

	local job = table.remove(queue, 1)

	nextRequest = now + 0.15
	pending[job.ckey] = now
	attempts[job.ckey] = (attempts[job.ckey] or 0) + 1

	net.Start 'IMarket:View'
		net.WriteBool(job.server)
		net.WriteString(job.key)
	net.SendToServer()
end)

local function spawnProps(list, limit, origin)
	local props = {}
	local mins, maxs = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)

	for _, data in ipairs(list) do
		if limit and (#props >= limit) then break end

		local ent = ClientsideModel(data.m, RENDERGROUP_OTHER)
		if not IsValid(ent) then continue end

		local pos = Vector(data.p[1], data.p[2], data.p[3])

		ent:SetPos(pos)
		ent:SetAngles(Angle(data.a[1], data.a[2], data.a[3]))
		ent:SetNoDraw(true)

		if data.s then ent:SetModelScale(data.s, 0) end

		if data.c then
			ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
			ent:SetColor(Color(data.c[1], data.c[2], data.c[3], data.c[4]))

			ent.IMarketColor = ent:GetColor()
		end

		if data.t then ent:SetMaterial(data.t) end

		local emins, emaxs = ent:GetModelBounds()
		mins = Vector(math.min(mins.x, pos.x + emins.x), math.min(mins.y, pos.y + emins.y), math.min(mins.z, pos.z + emins.z))
		maxs = Vector(math.max(maxs.x, pos.x + emaxs.x), math.max(maxs.y, pos.y + emaxs.y), math.max(maxs.z, pos.z + emaxs.z))

		props[#props + 1] = ent
	end

	if (#props == 0) then return props, 64 end

	local center = (mins + maxs) * 0.5
	local size = math.max(mins:Distance(maxs), 64)

	if origin then
		for _, ent in ipairs(props) do
			ent:SetPos(ent:GetPos() + origin)
		end

		return props, size, center + origin
	end

	for _, ent in ipairs(props) do
		ent:SetPos(ent:GetPos() - center)
	end

	return props, size
end

--	Пропы нарисованы вручную, а такой отрисовке SetColor не указ: красим модуляцией
local function drawProps(props)
	for _, ent in ipairs(props) do
		if not IsValid(ent) then continue end

		local clr = ent.IMarketColor

		if (not clr) then
			ent:DrawModel()

			continue
		end

		render.SetColorModulation(clr.r / 255, clr.g / 255, clr.b / 255)
		render.SetBlend(clr.a / 255)

		ent:DrawModel()

		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
	end
end

local function renderThumb(ckey)
	local data = cache[ckey]
	if (not data) or (thumbs[ckey] ~= nil) then return end

	local props, dist = spawnProps(data.e, 150)

	if (#props == 0) then
		thumbs[ckey] = false
		return
	end

	local id = 'imarket_thumb_' .. util.CRC(ckey)
	local rt = GetRenderTarget(id, 128, 128)

	local mat = CreateMaterial(id, 'UnlitGeneric', {
		['$basetexture'] = rt:GetName(),
		['$vertexcolor'] = 1,
		['$vertexalpha'] = 1
	})

	local pos = Vector(dist * 0.62, dist * 0.62, dist * 0.42)

	render.PushRenderTarget(rt)
		render.Clear(col_thumb.r, col_thumb.g, col_thumb.b, 255, true, true)

		cam.Start3D(pos, (vector_origin - pos):Angle(), 70, 0, 0, 128, 128, 1, dist * 8)
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(0.32, 0.32, 0.35)
			render.SetModelLighting(BOX_TOP, 1.15, 1.15, 1.2)
			render.SetModelLighting(BOX_FRONT, 0.75, 0.75, 0.8)

			drawProps(props)

			render.SuppressEngineLighting(false)
		cam.End3D()
	render.PopRenderTarget()

	for _, ent in ipairs(props) do
		ent:Remove()
	end

	mat:SetTexture('$basetexture', rt)

	thumbs[ckey] = mat
end

hook.Add('PreRender', 'IMarket.Thumbs', function()
	if (#thumbQueue == 0) then return end

	if (not IsValid(market)) then
		for _, ckey in ipairs(thumbQueue) do thumbQueued[ckey] = nil end

		thumbQueue = {}

		return
	end

	local ckey = table.remove(thumbQueue, 1)
	thumbQueued[ckey] = nil

	renderThumb(ckey)
end)

net.Receive('IMarket:View', function()
	local server = net.ReadBool()
	local key = net.ReadString()
	local status = net.ReadUInt(2)
	local ckey = (server and 's:' or 'p:') .. key

	pending[ckey] = nil

	if (status == IMarket.VIEW_BUSY) then
		requestPreview(ckey, key, server)

		return
	end

	if (status ~= IMarket.VIEW_OK) then
		markFailed(ckey)

		return
	end

	local length = net.ReadUInt(16)
	local data = util.JSONToTable(util.Decompress(net.ReadData(length)) or '') or {}

	if (not istable(data.e)) then data = {e = {}} end

	cache[ckey] = data
	failed[ckey] = nil

	queueThumb(ckey)

	if IsValid(market) and market.selected and (market.selected.ckey == ckey) then
		market:BuildModels(data)
	end
end)

--
--	Просмотр расположения: камера облетает место, куда постройка встанет при вставке
--	на оригинальное место, сама постройка при этом светится сквозь стены
--
local locator

local matGhost = CreateMaterial('imarket_locator_ghost', 'UnlitGeneric', {
	['$basetexture'] = 'models/debug/debugwhite',
	['$model'] = 1,
	['$translucent'] = 1,
	['$ignorez'] = 1,
	['$nocull'] = 1
})

--
--	Меню ESC ловит клавишу опросом в PreRender и отменить себя не даёт, так что на
--	время режима его хук снимаем, а магазину отключаем клавиатуру. Возвращаем и то
--	и другое только после отпускания клавиши: иначе тем же нажатием, которым закрыт
--	просмотр, откроется меню ESC и закроется сам магазин
--
local escHook

local function grabEsc()
	escHook = escHook or (hook.GetTable().PreRender or {})['MRPESC::ShowHide']

	hook.Remove('Think', 'IMarket.LocatorESC')
	hook.Remove('PreRender', 'MRPESC::ShowHide')

	if IsValid(market) then market:SetKeyboardInputEnabled(false) end
end

local function releaseEsc()
	hook.Add('Think', 'IMarket.LocatorESC', function()
		if input.IsButtonDown(KEY_ESCAPE) then return end

		hook.Remove('Think', 'IMarket.LocatorESC')

		if escHook then
			hook.Add('PreRender', 'MRPESC::ShowHide', escHook)

			escHook = nil
		end

		if IsValid(market) and market:IsVisible() then market:MakePopup() end
	end)
end

local function lotOrigin(ckey)
	local data = cache[ckey]
	local point = data and data.o

	if not istable(point) then return end

	local x, y, z = tonumber(point[1]), tonumber(point[2]), tonumber(point[3])
	if (not x) or (not y) or (not z) then return end

	return Vector(x, y, z)
end

--	Сквозь стены камере летать можно, постройка всё равно подсвечена насквозь.
--	Отодвигаем её только с точек внутри геометрии, иначе колесо упирается в потолок
local function orbitPos(centre, ang, dist)
	local pos = centre - ang:Forward() * dist

	if (bit.band(util.PointContents(pos), CONTENTS_SOLID) == 0) then return pos end

	local tr = util.TraceLine({
		start = centre,
		endpos = pos,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tr.Hit and (not tr.StartSolid) then return tr.HitPos + tr.HitNormal * 12 end

	return pos
end

function IMarket.CloseLocator()
	if IsValid(locator) then locator:Remove() end
end

function IMarket.OpenLocator(name, origin, list)
	IMarket.CloseLocator()

	local props, size, centre = spawnProps(list, 400, origin)

	if (#props == 0) then
		notification.AddLegacy('В постройке нет ни одного пропа', NOTIFY_ERROR, 4)

		return
	end

	local ang = Angle(28, (centre - LocalPlayer():GetPos()):Angle().y, 0)
	local orbit = math.Clamp(size * 1.1, 160, 6000)
	local free
	local held = false
	local spin = 0
	local lastX, lastY = 0, 0

	local fr = ui.Create('EditablePanel', function(self)
		self:SetSize(ScrW(), ScrH())
		self:SetPos(0, 0)
		self:MakePopup()

		function self:Think()
			local move = Vector()

			if input.IsKeyDown(KEY_W) then move:Add(ang:Forward()) end
			if input.IsKeyDown(KEY_S) then move:Sub(ang:Forward()) end
			if input.IsKeyDown(KEY_A) then move:Sub(ang:Right()) end
			if input.IsKeyDown(KEY_D) then move:Add(ang:Right()) end
			if input.IsKeyDown(KEY_SPACE) then move:Add(vector_up) end
			if input.IsKeyDown(KEY_LCONTROL) then move:Sub(vector_up) end

			if input.IsKeyDown(KEY_R) then
				free = nil
				spin = CurTime() + 2
			elseif (not move:IsZero()) then
				local speed = FrameTime() * (input.IsKeyDown(KEY_LSHIFT) and 2400 or 700)

				free = (free or orbitPos(centre, ang, orbit)) + move:GetNormalized() * speed
			end

			if held then
				local x, y = gui.MousePos()

				if (held == MOUSE_RIGHT) then
					local pan = free and 2 or (orbit * 1.5 / ScrW())
					local shift = ang:Up() * (y - lastY) * pan - ang:Right() * (x - lastX) * pan

					if free then
						free = free + shift
					else
						centre = centre + shift
					end
				else
					ang.y = ang.y - (x - lastX) * 0.35
					ang.p = math.Clamp(ang.p + (y - lastY) * 0.3, -85, 85)
				end

				lastX, lastY = x, y

				if not input.IsMouseDown(held) then
					held = false
					spin = CurTime() + 2
				end
			elseif (not free) and (CurTime() >= spin) then
				ang.y = ang.y + FrameTime() * 9
			end
		end

		function self:OnMousePressed(code)
			held = code or MOUSE_LEFT
			lastX, lastY = gui.MousePos()
		end

		function self:OnMouseReleased()
			held = false
			spin = CurTime() + 2
		end

		function self:OnMouseWheeled(delta)
			if free then
				free = free + ang:Forward() * delta * 120
			else
				orbit = math.Clamp(orbit - delta * orbit * 0.14, 48, 12000)
			end

			return true
		end

		function self:OnKeyCodeReleased(key)
			if (key ~= KEY_ESCAPE) then return end

			self:Remove()
			gui.HideGameUI()
		end

		function self:Paint(w, h)
			local x = w * 0.5
			local far = math.Round(LocalPlayer():GetPos():Distance(centre) / 52.49)

			drawBack(x - 330, 24, 660, 96, col_plate, 10)

			draw.SimpleText(name, 'ui.22', x, 50, ui.col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText('Так постройка встанет при вставке на оригинальное место', 'ui.16', x, 76, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText('До этого места ' .. far .. ' м', 'ui.18', x, 100, accent(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			draw.SimpleText('WASD — полёт · Shift — быстрее · пробел и Ctrl — вверх-вниз · R — к постройке', 'ui.16', x, h - 214, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText('ЛКМ — осмотреться · ПКМ — сдвинуть · колесо — приближение · ESC — назад', 'ui.16', x, h - 190, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		function self:OnRemove()
			releaseEsc()

			hook.Remove('OnPauseMenuShow', 'IMarket.Locator')
			hook.Remove('CalcView', 'IMarket.Locator')
			hook.Remove('HUDShouldDraw', 'IMarket.Locator')
			hook.Remove('PreDrawViewModel', 'IMarket.Locator')
			hook.Remove('PostDrawTranslucentRenderables', 'IMarket.Locator')

			for _, ent in ipairs(props) do
				if IsValid(ent) then ent:Remove() end
			end

			if (locator == self) then locator = nil end

			if IsValid(market) and (not market:IsMarkedForDeletion()) then
				market:SetVisible(true)
			end
		end
	end)

	locator = fr

	ui.Create('ui_button', function(self)
		self:SetSize(260, 40)
		self:SetPos((ScrW() - 260) * 0.5, ScrH() - 176)
		self:SetFont 'ui.20'
		self:SetText 'Вернуться к обзору'
		self:SetTextColor(accent())

		function self:DoClick()
			fr:Remove()
		end
	end, fr)

	grabEsc()

	hook.Add('OnPauseMenuShow', 'IMarket.Locator', function()
		if IsValid(fr) then fr:Remove() end

		return false
	end)

	hook.Add('CalcView', 'IMarket.Locator', function()
		return {
			origin = free or orbitPos(centre, ang, orbit),
			angles = ang,
			fov = 75,
			drawviewer = true
		}
	end)

	hook.Add('HUDShouldDraw', 'IMarket.Locator', function()
		return false
	end)

	hook.Add('PreDrawViewModel', 'IMarket.Locator', function()
		return true
	end)

	hook.Add('PostDrawTranslucentRenderables', 'IMarket.Locator', function(depth, sky, sky3d)
		if depth or sky or sky3d then return end

		local clr = accent()

		render.MaterialOverride(matGhost)
		render.SetColorModulation(clr.r / 255, clr.g / 255, clr.b / 255)
		render.SetBlend(0.28 + math.abs(math.sin(CurTime() * 1.5)) * 0.22)
		cam.IgnoreZ(true)

		for _, ent in ipairs(props) do
			if IsValid(ent) then ent:DrawModel() end
		end

		cam.IgnoreZ(false)
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		render.MaterialOverride(nil)

		drawProps(props)
	end)

	return fr
end

--
--	Создание лота
--
local creator

local pickRow = 26
local col_pick = Color(255, 255, 255, 26)

local function shorten(text, width)
	surface.SetFont 'ui.18'

	if (surface.GetTextSize(text) <= width) then return text end

	local length = utf8.len(text) or #text

	while (length > 1) do
		length = length - 1

		local cut = string.sub(text, 1, (utf8.offset(text, length + 1) or 2) - 1) .. '…'

		if (surface.GetTextSize(cut) <= width) then return cut end
	end

	return '…'
end

local function pickDupe(cback)
	local paths = findDupes('advdupe2', {})

	if (#paths == 0) then
		notification.AddLegacy('У вас нет сохранённых построек', NOTIFY_ERROR, 4)

		return
	end

	local all = {}

	for _, path in ipairs(paths) do
		all[#all + 1] = {path = path, name = string.sub(path, 10)}
	end

	table.sort(all, function(a, b) return a.name < b.name end)

	local fr = makeFrame('Выбор постройки', 420, 70 + math.Clamp(#all, 4, 12) * pickRow)
	local shown = all
	local offset = 0

	ui.Create('DTextEntry', function(self)
		self:Dock(TOP)
		self:SetTall(30)
		self:SetFont 'ui.18'
		self:SetUpdateOnType(true)
		self:SetPlaceholderText('Поиск среди ' .. #all .. ' ' .. plural(#all, 'постройки', 'построек', 'построек'))

		function self:OnValueChange(value)
			value = string.lower(string.Trim(value or ''))

			offset = 0

			if (value == '') then
				shown = all

				return
			end

			shown = {}

			for _, item in ipairs(all) do
				if string.find(string.lower(item.name), value, 1, true) then
					shown[#shown + 1] = item
				end
			end
		end
	end, fr)

	ui.Create('Panel', function(self)
		self:Dock(FILL)
		self:DockMargin(0, 6, 0, 0)
		self:SetCursor 'hand'

		local function limit()
			return math.max(0, #shown - math.floor(self:GetTall() / pickRow))
		end

		local function at(y)
			return shown[offset + math.floor(y / pickRow) + 1]
		end

		function self:OnMouseWheeled(delta)
			offset = math.Clamp(offset - delta * 3, 0, limit())

			return true
		end

		function self:OnMousePressed()
			local _, y = self:CursorPos()
			local item = at(y)

			if not item then return end

			cback(item.path)

			fr:Close()
		end

		function self:Paint(w, h)
			drawBack(0, 0, w, h, col_row)

			if (#shown == 0) then
				draw.SimpleText('Ничего не найдено', 'ui.18', w * 0.5, h * 0.5, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				return
			end

			offset = math.Clamp(offset, 0, limit())

			local _, my = self:CursorPos()
			local hover = self:IsHovered() and at(my)

			for index = 1, math.min(math.ceil(h / pickRow), #shown - offset) do
				local item = shown[offset + index]
				local y = (index - 1) * pickRow

				if (item.width ~= w) then
					item.width = w
					item.short = shorten(item.name, w - 28)
				end

				if (item == hover) then
					RNDX.Draw(6, 3, y, w - 6, pickRow, col_pick, RNDX.SHAPE_FIGMA)
				end

				draw.SimpleText(item.short, 'ui.18', 10, y + pickRow * 0.5, ui.col.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			if (limit() > 0) then
				local bar = math.max(h * h / (#shown * pickRow), 20)

				RNDX.Draw(2, w - 6, (h - bar) * offset / limit(), 3, bar, col_border, RNDX.SHAPE_FIGMA)
			end
		end
	end, fr)

	return fr
end

function IMarket.OpenCreate()
	if IsValid(creator) then creator:Remove() end

	local fr = makeFrame('Создание лота', math.Clamp(ScrW() * 0.28, 460, ScrW()), 330)
	creator = fr

	local function label(text)
		ui.Create('DLabel', function(self)
			self:Dock(TOP)
			self:DockMargin(0, 10, 0, 4)
			self:SetTall(16)
			self:SetFont 'ui.16'
			self:SetTextColor(col_grey)
			self:SetText(text)
		end, fr)
	end

	label 'Название лота'

	local name = ui.Create('DTextEntry', function(self)
		self:Dock(TOP)
		self:SetTall(32)
		self:SetFont 'ui.20'
		self:SetPlaceholderText('от ' .. cfg.minName .. ' до ' .. cfg.maxName .. ' символов')
	end, fr)

	label 'Цена'

	local price = ui.Create('DTextEntry', function(self)
		self:Dock(TOP)
		self:SetTall(32)
		self:SetFont 'ui.20'
		self:SetNumeric(true)
		self:SetPlaceholderText('от ' .. rp.FormatMoney(cfg.minPrice) .. ' до ' .. rp.FormatMoney(cfg.maxPrice))
	end, fr)

	label 'Постройка'

	local item = ui.Create('ui_button', function(self)
		self:Dock(TOP)
		self:SetTall(32)
		self:SetFont 'ui.18'
		self:SetText 'Выберите файл...'

		function self:DoClick()
			if IsValid(self.picker) then self.picker:Remove() end

			self.picker = pickDupe(function(path)
				self.selected = path
				self:SetText(string.GetFileFromFilename(path))
			end)
		end

		function self:OnRemove()
			if IsValid(self.picker) then self.picker:Remove() end
		end
	end, fr)

	ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 10, 0, 0)
		self:SetTall(38)
		self:SetFont 'ui.20'
		self:SetText 'Выставить на продажу'

		function self:DoClick()
			local played = LocalPlayer():GetPlayTime()
			if (played < cfg.minPlayTime) then
				notification.AddLegacy('Выставлять постройки можно после ' .. math.floor(cfg.minPlayTime / 3600)
					.. ' ч на сервере, осталось ' .. ba.str.FormatTime(cfg.minPlayTime - played), NOTIFY_ERROR, 5)
				return
			end

			local path = item.selected
			if not path then
				notification.AddLegacy('Не выбрана постройка', NOTIFY_ERROR, 4)
				return
			end

			local title = string.Trim(name:GetValue() or '')
			local length = utf8.len(title) or 0

			if (length < cfg.minName) or (length > cfg.maxName) then
				notification.AddLegacy('Название от ' .. cfg.minName .. ' до ' .. cfg.maxName .. ' символов', NOTIFY_ERROR, 4)
				return
			end

			local sum = math.floor(tonumber(price:GetValue()) or 0)

			if (sum < cfg.minPrice) or (sum > cfg.maxPrice) then
				notification.AddLegacy('Цена от ' .. rp.FormatMoney(cfg.minPrice) .. ' до ' .. rp.FormatMoney(cfg.maxPrice), NOTIFY_ERROR, 4)
				return
			end

			local data = file.Read(path, 'DATA')
			if (not data) then
				notification.AddLegacy('Не удалось прочитать файл', NOTIFY_ERROR, 4)
				return
			end

			if (#data > cfg.maxKb * 1024) then
				notification.AddLegacy('Файл весит больше ' .. cfg.maxKb .. ' кб', NOTIFY_ERROR, 4)
				return
			end

			if (#data < cfg.minKb * 1024) then
				notification.AddLegacy('Файл весит меньше ' .. cfg.minKb .. ' кб', NOTIFY_ERROR, 4)
				return
			end

			net.Start 'IMarket:Sell'
				net.WriteString(title)
				net.WriteUInt(sum, 32)
				net.WriteString(path)
				net.WriteString(util.Base64Encode(data))
			net.SendToServer()

			fr:Close()
		end
	end, fr)

	return fr
end

--
--	Список лотов
--
local function authorName(lot)
	if (not lot) or (not lot.steamid) then return '—' end

	local pl = player.GetBySteamID64(lot.steamid)
	if IsValid(pl) then return pl:Name() end

	if (isstring(lot.owner)) and (lot.owner ~= '') then return lot.owner end

	return util.SteamIDFrom64(lot.steamid)
end

--	длинный ник в строке лота наезжает на цену
local function shortName(name)
	if ((utf8.len(name) or 0) <= 18) then return name end

	return utf8.sub(name, 1, 18) .. '…'
end

local function propsText(count)
	count = tonumber(count) or 0
	if (count <= 0) then return end

	return count .. ' ' .. plural(count, 'проп', 'пропа', 'пропов')
end

local function buildRow(fr, lot)
	local own = (not lot.server) and (lot.steamid == LocalPlayer():SteamID64())
	local price = rp.FormatMoney(lot.price)

	local subtitle

	if lot.server then
		subtitle = 'Постоянный лот · ' .. lot.props .. ' ' .. plural(lot.props, 'проп', 'пропа', 'пропов')
	else
		local parts = {own and 'Ваш лот' or shortName(authorName(lot))}

		parts[#parts + 1] = propsText(lot.props)
		parts[#parts + 1] = 'осталось ' .. lot.left

		subtitle = table.concat(parts, ' · ')
	end

	local row = ui.Create('Panel', function(self)
		self:SetTall(80)
		self:SetCursor 'hand'
		self.hovered = 0

		function self:Paint(w, h)
			local thumb = thumbs[lot.ckey]

			if (thumb == nil) and (not pending[lot.ckey]) and (not thumbQueued[lot.ckey]) then
				local _, y = self:LocalToScreen(0, 0)
				local _, top = fr.scroll:LocalToScreen(0, 0)

				if (y + h > top) and (y < top + fr.scroll:GetTall()) then
					ensurePreview(lot.ckey, lot.key, lot.server)
				end
			end

			local active = fr.selected and (fr.selected.ckey == lot.ckey)

			self.hovered = Lerp(FrameTime() * 12, self.hovered, (active or self:IsHovered()) and 1 or 0)

			col_row_hover.a = Lerp(self.hovered, 10, 30)

			drawBack(0, 0, w, h, col_row_hover)

			if active then
				RNDX.DrawOutlined(8, 0, 0, w, h, accent(), 2, RNDX.SHAPE_FIGMA)
			end

			if thumb then
				surface.SetDrawColor(255, 255, 255)
				surface.SetMaterial(thumb)
				surface.DrawTexturedRect(10, 8, 64, 64)
			else
				drawBack(10, 8, 64, 64, col_thumb, 6)

				if (thumb == false) then
					draw.SimpleText('—', 'ui.22', 42, 40, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				else
					local t = SysTime() * 4
					draw.NoTexture()
					surface.SetDrawColor(255, 255, 255, 60)
					surface.DrawArc(42, 40, 10, 12, t * 80, t * 80 + 200, 12)
				end
			end

			draw.SimpleText(lot.name, 'ui.22', 88, 30, ui.col.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(subtitle, 'ui.16', 88, 54, col_grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			draw.SimpleText(price, 'ui.22', w - 16, h * 0.5, col_money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		function self:OnMousePressed()
			fr:Select(lot)
		end
	end, fr.scroll)

	fr.scroll:AddItem(row)

	return row
end

local function serverLots()
	local out = {}

	for _, lot in ipairs(IMarket.ServerList()) do
		out[#out + 1] = {
			server = true,
			key = lot.id,
			ckey = 's:' .. lot.id,
			name = lot.name,
			props = lot.props,
			price = IMarket.ServerPrice(lot.props)
		}
	end

	return out
end

local function playerLots(list)
	local out = {}

	for _, lot in ipairs(list or {}) do
		out[#out + 1] = {
			key = lot.name,
			ckey = 'p:' .. lot.name,
			name = lot.name,
			price = tonumber(lot.price) or 0,
			steamid = lot.steamid,
			owner = lot.owner,
			props = tonumber(lot.props) or 0,
			left = IMarket.FormatLeft(lot.data)
		}
	end

	return out
end

function IMarket.OpenMenu(list)
	if IsValid(market) then market:Remove() end

	local fr = makeFrame('Магазин дубликатов', math.Clamp(ScrW() * 0.72, 1180, ScrW()), math.Clamp(ScrH() * 0.72, 640, ScrH()))
	market = fr

	fr.tab = 'server'
	fr.props = {}

	--
	--	Новое окно — новая попытка догрузить то, что в прошлый раз не доехало
	--
	for ckey in pairs(failed) do
		failed[ckey] = nil
		attempts[ckey] = nil
		thumbs[ckey] = nil
	end

	function fr:OnClose()
		net.Start 'IMarket:Close'
		net.SendToServer()
	end

	function fr:ClearProps()
		for _, ent in ipairs(self.props) do
			if IsValid(ent) then ent:Remove() end
		end

		self.props = {}
	end

	function fr:OnRemove()
		self:ClearProps()

		IMarket.CloseLocator()
	end

	local tabs = ui.Create('Panel', function(self)
		self:Dock(TOP)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(36)
	end, fr)

	local function makeTab(key, text)
		return ui.Create('Panel', function(self)
			self:Dock(LEFT)
			self:DockMargin(0, 0, 6, 0)
			self:SetWide(230)
			self:SetCursor 'hand'

			function self:Paint(w, h)
				local active = (fr.tab == key)

				drawBack(0, 0, w, h, active and col_tab_active or col_tab)
				draw.SimpleText(text, 'ui.18', w * 0.5, h * 0.5, active and accent() or col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			function self:OnMousePressed()
				fr:SetTab(key)
			end
		end, tabs)
	end

	makeTab('server', 'Каталог построек')
	makeTab('player', 'Постройки игроков · 7 дней')

	local top = ui.Create('Panel', function(self)
		self:Dock(TOP)
		self:DockMargin(0, 6, 0, 6)
		self:SetTall(34)
	end, fr)

	local create = ui.Create('ui_button', function(self)
		self:Dock(RIGHT)
		self:DockMargin(6, 0, 0, 0)
		self:SetWide(170)
		self:SetFont 'ui.18'
		self:SetText 'Выставить на 7 дней'
		self:SetTextColor(accent())

		function self:DoClick()
			IMarket.OpenCreate()
		end
	end, top)

	local search = ui.Create('DTextEntry', function(self)
		self:Dock(FILL)
		self:SetFont 'ui.18'
		self:SetUpdateOnType(true)
		self:SetPlaceholderText 'Поиск по названию...'

		function self:OnValueChange(value)
			fr:Populate(value)
		end
	end, top)

	local status = ui.Create('DLabel', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(20)
		self:SetFont 'ui.16'
		self:SetTextColor(col_grey)
		self:SetContentAlignment(5)
	end, fr)

	local body = ui.Create('Panel', function(self)
		self:Dock(FILL)
	end, fr)

	local side = ui.Create('Panel', function(self)
		self:Dock(RIGHT)
		self:DockMargin(8, 0, 0, 0)
		self:SetWide(math.floor(fr:GetWide() * 0.42))
	end, body)

	local action = ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(40)
		self:SetFont 'ui.20'
		self:SetVisible(false)

		function self:DoClick()
			local lot = fr.selected
			if not lot then return end

			ui.BoolRequest('Покупка', 'Купить «' .. lot.name .. '» за ' .. rp.FormatMoney(lot.price) .. '?', function(ok)
				if not ok then return end

				net.Start 'IMarket:Buy'
					net.WriteBool(lot.server == true)
					net.WriteString(lot.key)
				net.SendToServer()
			end)
		end
	end, side)

	local remove = ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(32)
		self:SetFont 'ui.18'
		self:SetTextColor(col_red)
		self:SetVisible(false)

		function self:DoClick()
			local lot = fr.selected
			if not lot then return end

			local own = (lot.steamid == LocalPlayer():SteamID64())
			local title = own and 'Снятие лота' or 'Удаление лота'
			local text = own
				and ('Снять лот «' .. lot.name .. '» с продажи?')
				or ('Удалить лот «' .. lot.name .. '» и снять его с продажи?')

			ui.BoolRequest(title, text, function(ok)
				if not ok then return end

				net.Start 'IMarket:Delete'
					net.WriteString(lot.key)
				net.SendToServer()
			end)
		end
	end, side)

	local author = ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(32)
		self:SetFont 'ui.18'
		self:SetVisible(false)
		self:SetTooltip 'Нажмите, чтобы скопировать SteamID'

		function self:DoClick()
			local lot = fr.selected
			if (not lot) or (not lot.steamid) then return end

			SetClipboardText(util.SteamIDFrom64(lot.steamid))

			notification.AddLegacy('SteamID автора скопирован', NOTIFY_GENERIC, 3)
		end
	end, side)

	local locate = ui.Create('ui_button', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(32)
		self:SetFont 'ui.18'
		self:SetVisible(false)
		self:SetText 'Посмотреть расположение'
		self:SetTooltip 'Камера облетит место, куда постройка встанет при вставке на оригинальное место'

		function self:DoClick()
			local lot = fr.selected
			if not lot then return end

			if (not cache[lot.ckey]) then
				notification.AddLegacy('Постройка ещё загружается', NOTIFY_ERROR, 3)

				return
			end

			local origin = lotOrigin(lot.ckey)

			if (not origin) then
				notification.AddLegacy('У постройки не сохранено исходное место', NOTIFY_ERROR, 4)

				return
			end

			if (not IMarket.OpenLocator(lot.name, origin, cache[lot.ckey].e)) then return end

			fr:SetVisible(false)
		end
	end, side)

	local hint = ui.Create('DLabel', function(self)
		self:Dock(BOTTOM)
		self:DockMargin(0, 6, 0, 0)
		self:SetTall(18)
		self:SetFont 'ui.16'
		self:SetTextColor(col_grey)
		self:SetContentAlignment(5)
		self:SetText 'ЛКМ — вращение, колесо — приближение'
	end, side)

	local viewer = ui.Create('Panel', function(self)
		self:Dock(FILL)

		function self:Paint(w, h)
			drawBack(0, 0, w, h, col_row)

			if IsValid(fr.model) then return end

			local lot = fr.selected

			if (not lot) then
				draw.SimpleText('Выберите постройку слева', 'ui.20', w * 0.5, h * 0.5, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return
			end

			local err = fr.viewError or (failed[lot.ckey] and 'Не удалось загрузить постройку')

			if err then
				draw.SimpleText(err, 'ui.20', w * 0.5, h * 0.5 - 10, col_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText('Нажмите на лот ещё раз, чтобы повторить', 'ui.16', w * 0.5, h * 0.5 + 16, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				return
			end

			local t = SysTime() * 5
			draw.NoTexture()
			surface.SetDrawColor(255, 255, 255)
			surface.DrawArc(w * 0.5, h * 0.5 - 10, 26, 30, t * 80, t * 80 + 180, 20)

			draw.SimpleText('Загрузка постройки...', 'ui.18', w * 0.5, h * 0.5 + 32, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end, side)

	local scroll = ui.Create('ui_scrollpanel', function(self)
		self:Dock(FILL)
		self:SetSpacing(6)
	end, body)

	fr.scroll = scroll

	function fr:BuildModels(data)
		if IsValid(self.model) then self.model:Remove() end

		self:ClearProps()

		local props, dist = spawnProps(data.e, 400)
		self.props = props

		if (#props == 0) then
			self.viewError = 'В постройке нет ни одного пропа'

			return
		end

		self.viewError = nil

		local pos = Vector(dist * 0.8, dist * 0.8, dist * 0.5)

		self.model = ui.Create('DAdjustableModelPanel', function(self)
			self:Dock(FILL)
			self:SetModel 'models/Gibs/HGIBS.mdl'
			self:SetFOV(70)
			self:SetCamPos(pos)
			self:SetLookAt(vector_origin)
			self:SetLookAng((vector_origin - pos):Angle())

			self.FarZ = math.max(dist * 8, 4096)
			self.OrbitPoint = vector_origin
			self.OrbitDistance = pos:Length()

			function self:DrawModel()
				drawProps(props)
			end
		end, viewer)
	end

	function fr:Select(lot)
		self.selected = lot
		self.viewError = nil

		if IsValid(self.model) then self.model:Remove() end

		self:ClearProps()

		local own = (not lot.server) and (lot.steamid == LocalPlayer():SteamID64())
		local moderate = (not lot.server) and IMarket.CanModerate(LocalPlayer())

		action:SetVisible(not own)
		action:SetText('Купить за ' .. rp.FormatMoney(lot.price))

		remove:SetVisible(own or moderate)
		remove:SetText(own and 'Снять с продажи' or 'Удалить лот')

		author:SetVisible(not lot.server)
		author:SetText('Автор: ' .. authorName(lot))

		locate:SetVisible(true)

		if failed[lot.ckey] then retryPreview(lot.ckey) end

		if cache[lot.ckey] then
			self:BuildModels(cache[lot.ckey])
		else
			requestPreview(lot.ckey, lot.key, lot.server)
		end
	end

	function fr:Populate(filter)
		scroll:Reset()
		scroll:SetScrollSize(4)

		filter = string.lower(filter or '')

		local server = (self.tab == 'server')
		local lots = server and self.server or self.player
		local shown = 0

		for _, lot in ipairs(lots) do
			if (filter == '') or string.find(string.lower(lot.name), filter, 1, true) then
				buildRow(self, lot)
				shown = shown + 1
			end
		end

		if (#lots == 0) then
			status:SetText(server and 'На сервере пока нет постоянных построек' or 'Сейчас на продаже нет ни одного лота')
		elseif (shown == 0) then
			status:SetText 'По запросу ничего не найдено'
		elseif server then
			status:SetText('Построек сервера: ' .. shown .. ' · покупка сохраняется в advdupe2/market')
		else
			status:SetText('Лотов на продаже: ' .. shown .. ' · покупка сохраняется в advdupe2/market')
		end
	end

	function fr:SetTab(key)
		self.tab = key
		self.selected = nil
		self.viewError = nil

		if IsValid(self.model) then self.model:Remove() end

		self:ClearProps()

		action:SetVisible(false)
		remove:SetVisible(false)
		author:SetVisible(false)
		locate:SetVisible(false)
		create:SetVisible(key == 'player')
		search:SetValue ''

		self:Populate ''
	end

	function fr:SetList(list)
		self.server = serverLots()
		self.player = playerLots(list)

		if self.selected and (not self.selected.server) then
			local alive = false

			for _, lot in ipairs(self.player) do
				if (lot.key == self.selected.key) then alive = true break end
			end

			if not alive then
				self.selected = nil
				self.viewError = nil

				if IsValid(self.model) then self.model:Remove() end

				self:ClearProps()

				action:SetVisible(false)
				remove:SetVisible(false)
				locate:SetVisible(false)
			end
		end

		self:Populate(search:GetValue())
	end

	fr.server = serverLots()
	fr.player = playerLots(list)

	fr:SetTab 'server'

	return fr
end

local function readList()
	local length = net.ReadUInt(16)

	return util.JSONToTable(util.Decompress(net.ReadData(length)) or '') or {}
end

net.Receive('IMarket:Menu', function()
	IMarket.OpenMenu(readList())
end)

net.Receive('IMarket:Refresh', function()
	local list = readList()

	if IsValid(market) then
		market:SetList(list)
	end
end)

net.Receive('IMarket:Give', function()
	local filename = net.ReadString()
	local length = net.ReadUInt(32)
	local construct = util.Decompress(net.ReadData(length))

	if (not construct) or (construct == '') then
		notification.AddLegacy('Не удалось получить постройку', NOTIFY_ERROR, 4)
		return
	end

	local name = string.GetFileFromFilename(filename) or ''
	name = string.lower(string.gsub(name, '[^%w%._%-]', '_'))

	if (name == '') or (name == '.txt') then name = 'dupe.txt' end
	if (not string.EndsWith(name, '.txt')) then name = name .. '.txt' end

	file.CreateDir 'advdupe2/market'

	local base = string.sub(name, 1, -5)
	local path = 'advdupe2/market/' .. name

	local index = 2
	while file.Exists(path, 'DATA') and (file.Read(path, 'DATA') ~= construct) and (index <= 99) do
		path = 'advdupe2/market/' .. base .. '_' .. index .. '.txt'
		index = index + 1
	end

	file.Write(path, construct)

	notification.AddLegacy('Постройка сохранена в ' .. path, NOTIFY_GENERIC, 6)

	local browser = AdvDupe2 and AdvDupe2.FileBrowser
	if IsValid(browser) and IsValid(browser.Refresh) then
		browser.Refresh:DoClick()
	end
end)

