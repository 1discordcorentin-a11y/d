-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/util_cl.lua
rp.ui = rp.ui or {}

local backgroundColor = ui.col.Background
local clamp = math.Clamp
local barColor = Color(0, 0, 0, 255)

function rp.ui.DrawBar(x, y, w, h, fraction)
	barColor:Lerp(fraction, ui.col.Red, ui.col.Green)
	draw.RoundedBox(5, x, y, clamp(w * fraction, 3, w), h, barColor)
end

function rp.ui.DrawProgress(x, y, w, h, fraction, thin)
	fraction = math.min(fraction, 1)
	barColor:Lerp(fraction, ui.col.Red, ui.col.Green)

	if thin then
		draw.RoundedBox(5, x, y, w, h, backgroundColor)
		draw.RoundedBox(5, x + 1, y + 1, clamp(w * fraction, 3, w - 2), h - 2, barColor)
	else
		draw.RoundedBox(5, x, y, w, h, backgroundColor)
		draw.RoundedBox(5, x + 5, y + 5, clamp(w * fraction - 10, 3, w), h - 10, barColor)
	end
end

local nextY
local lastFrame = -1
local lastText, textWidth, textHeight
hook.Add("OnScreenSizeChanged", "rp.ui.centeredProgressSize", function()
	lastText = nil
end)

function rp.ui.DrawCenteredProgress(text, progress)
	surface.SetFont('ui.5percent')
	if text ~= lastText or not textWidth then
		textWidth, textHeight = surface.GetTextSize(text)
		lastText = text
	end
	local w, h = textWidth + 16, textHeight
	local x = (ScrW() - w) * 0.5

	local frame = FrameNumber()
	if lastFrame ~= frame then
		nextY = ScrH() * 0.15
		lastFrame = frame
	end

	local y = nextY

	surface.SetDrawColor(rp.col.Outline)
	surface.DrawOutlinedRect(x, y, w, h)
	surface.SetDrawColor(rp.col.Background)
	surface.DrawRect(x, y, w, h)

	surface.SetTextPos(x + 8, y)
	surface.SetTextColor(200, 50, 50, (progress and math.abs(math.sin(RealTime() * 2)) or 1) * 255)
	surface.DrawText(text)

	if progress and progress > 0 then
		surface.SetDrawColor(rp.col.Green)
		surface.DrawRect(x + progress * w, y, 5, h)
	end

	nextY = nextY + h + 5
end

local billboards = {
	rp_bangclaw_bonus = {
		{Pos = Vector(-78.368195, 382.600006, 316.031250), Ang = Angle(0, 0, 90.000000), Size = {w = 1520, h = 860}, Name = "skidki112", URL = "https://i.imgur.com/1yWGAVV.png"},
		{Pos = Vector(2207.625732, -3134.968750, 342.938812), Ang = Angle(0, 180, 90), Size = {w = 560, h = 315}, Name = "skidki1124", URL = "https://i.imgur.com/1yWGAVV.png"},
		{Pos = Vector(1373.993774, -1920.320557, 220.523315), Ang = Angle(0, 0, 90), Size = {w = 812, h = 450}, Name = "discckidki112", URL = "https://i.imgur.com/1yWGAVV.png"},
		{Pos = Vector(2012.124512, -994.392517, 366.640930), Ang = Angle(0.000, -45, 90), Size = {w = 560, h = 290}, Name = "discckidki23", URL = "https://i.imgur.com/MScJE5M.png"},
		{Pos = Vector(3106.619385, -995.656616, 368.576660), Ang = Angle(0.000, 45, 90), Size = {w = 560, h = 290}, Name = "discckidki23", URL = "https://i.imgur.com/MScJE5M.png"},
		{Pos = Vector(3106.555908, -157.673935, 369.463135), Ang = Angle(0.000, -225, 90), Size = {w = 560, h = 290}, Name = "discckidki23", URL = "https://i.imgur.com/MScJE5M.png"},
		{Pos = Vector(2014.462402, -157.385391, 368.264557), Ang = Angle(0.000, 225, 90), Size = {w = 560, h = 290}, Name = "discckidki23", URL = "https://i.imgur.com/MScJE5M.png"},
	}
}

local lastFov, lastAspect, coneSin, coneCos
local function viewCone()
	if not render.GetViewSetup or not util.IsSphereIntersectingCone then return end
	local view = render.GetViewSetup(true)
	if not view or view.ortho or view.offcenter or not view.fov or view.fov <= 0 or view.fov >= 179 then return end
	local aspect = view.aspect
	if not aspect or aspect <= 0 then
		if not view.height or view.height <= 0 or not view.width or view.width <= 0 then return end
		aspect = view.width / view.height
	end
	if view.fov ~= lastFov or aspect ~= lastAspect then
		local tangent = math.tan(math.rad(view.fov) * 0.5) * math.sqrt(1 + 1 / (aspect * aspect))
		coneCos = 1 / math.sqrt(1 + tangent * tangent)
		coneSin = tangent * coneCos
		lastFov, lastAspect = view.fov, aspect
	end
	return view.origin, view.angles:Forward(), coneSin, coneCos
end

local boards = billboards[game.GetMap()]
hook.Remove("PostDrawOpaqueRenderables", "UmbrellaLogo")
if boards then
	local images = {}
	local function loadImage(image, path, refresh)
		local material = Material("data/" .. path)
		if material:IsError() then return end
		if refresh then
			local texture = material:GetTexture("$basetexture")
			if texture and not texture:IsError() then texture:Download() end
		end
		image.material = material
		image.loadedPath = path
	end

	for _, board in ipairs(boards) do
		local w, h = board.Size.w, board.Size.h
		board.radius = math.sqrt(w * w + h * h) * 0.396 * 0.5 + 1
		local image = images[board.URL]
		if not image then
			image = { path = board.Name .. ".png" }
			images[board.URL] = image
			if file.Exists(image.path, "DATA") then loadImage(image, image.path, false) end
		end
		if not image.material and file.Exists(board.Name .. ".jpg", "DATA") then
			loadImage(image, board.Name .. ".jpg", false)
		end
		board.image = image
	end

	local function fetchImage(url, image)
		http.Fetch(url, function(data, _, _, status)
			if status ~= 200 then return end
			local path = image.path
			if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then
				if data:sub(1, 3) ~= "\255\216\255" then return end
				path = path:gsub("%.png$", ".jpg")
			end
			if file.Read(path, "DATA") == data and image.loadedPath == path then return end
			local handle = file.Open(path, "wb", "DATA")
			if not handle then return end
			handle:Write(data)
			handle:Close()
			loadImage(image, path, true)
		end)
	end
	for url, image in pairs(images) do fetchImage(url, image) end

	local nearby, lastPos = {}, nil
	hook.Add("PostDrawOpaqueRenderables", "UmbrellaLogo", function(depth, _, skybox3d)
		if depth or skybox3d then return end
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local pos = ply:GetPos()
		if pos ~= lastPos then
			local count = 0
			for _, board in ipairs(boards) do
				if pos:DistToSqr(board.Pos) < 6760000 then
					count = count + 1
					nearby[count] = board
				end
			end
			for i = count + 1, #nearby do nearby[i] = nil end
			lastPos = pos
		end
		if #nearby == 0 then return end
		local eye, axis, sine, cosine = viewCone()
		for _, board in ipairs(nearby) do
			local material = board.image.material
			if material and (not eye or util.IsSphereIntersectingCone(board.Pos, board.radius, eye, axis, sine, cosine)) then
				local w, h = board.Size.w, board.Size.h
				cam.Start3D2D(board.Pos, board.Ang, 0.396)
					surface.SetMaterial(material)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(-w / 2, -h / 2, w, h)
				cam.End3D2D()
			end
		end
	end)
end

surface.CreateFont("TopFont2", {
	font = "Roboto",
	size = 15,
	weight = 800,
	antialias = true,
})

surface.CreateFont("TopFont", {
	font = "Roboto",
	size = 40,
	weight = 600,
	extended = true,
	antialias = true,
})

surface.CreateFont("TopFontBlur", {
	font = "Roboto",
	size = 40,
	blursize = 3,
	weight = 600,
	extended = true,
	antialias = true,
})

surface.CreateFont("TopPlayerFont", {
	font = "Roboto",
	size = 32,
	weight = 800,
	extended = true,
	antialias = true,
})

surface.CreateFont("TopPlayerFontBlur", {
	font = "Roboto",
	size = 32,
	blursize = 3,
	weight = 800,
	extended = true,
	antialias = true,
})

rp.TopData = rp.TopData or {}
local topData = rp.TopData
local dirty = true

net.Receive("TopRebPlay", function()
	topData.playtime = net.ReadTable()
	topData.money = net.ReadTable()
	topData.bands = net.ReadTable()
	dirty = true
end)

local requestTop = 'TopRebPlay.Request'
timer.Create(requestTop, 0.25, 40, function()
	if not IsValid(LocalPlayer()) or util.NetworkStringToID(requestTop) == 0 then return end
	timer.Remove(requestTop)
	net.Start(requestTop)
	net.SendToServer()
end)

local bonusMap = game.GetMap() == "rp_bangclaw_bonus"
local boardAng = bonusMap and Angle(0, 0, 90) or Angle(0, 180, 90)
local boardPos = bonusMap and Vector(2190, -1090, 190) or Vector(1034.7, -3007, 200)
local boardRangeSqr = bonusMap and 1000000 or 2250000
local columnWidth, columnHeight = 600, 700
local headerHeight = 64
local margin = 18
local rowSize = 36

local blue = Color(96, 173, 218)
local columnBackground = Color(45, 45, 45, 200)
local placeColors = {[2] = Color(255, 191, 0), [3] = Color(182, 182, 182)}
local otherPlaceColor = Color(72, 72, 72)
local rainbow = {}

local RECT, OUTLINE, TEXT = 1, 2, 3
local drawList, liveRow
local rankedColumns = {}
local materials = {}
local shown = {}

local function record(op, x, y, w, h, pad)
	op.left, op.top = x - pad, y - pad
	op.right, op.bottom = x + w + pad, y + h + pad
	op.live = liveRow
	drawList[#drawList + 1] = op
end

local function AddRect(color, x, y, w, h)
	record({RECT, color, x, y, w, h}, x, y, w, h, 0)
end

local function AddOutline(color, x, y, w, h, thickness)
	record({OUTLINE, color, x, y, w, h, thickness}, x, y, w, h, thickness)
end

local function AddText(text, font, x, y, white, xalign)
	text = tostring(text)
	surface.SetFont(font)
	local w, h = surface.GetTextSize(text)

	if xalign == TEXT_ALIGN_CENTER then
		x = x - w / 2
	elseif xalign == TEXT_ALIGN_RIGHT then
		x = x - w
	end
	y = y - h / 2

	x, y = math.ceil(x), math.ceil(y)
	local op = {TEXT, font, text, x, y, white}
	op.uncertain = text:find('[&\r\n\t]') ~= nil
	record(op, x, y, w, h, 10)
end

local function overlapsLaterPass(op, groups, pass)
	for p = pass + 1, #groups do
		for _, other in ipairs(groups[p]) do
			if op.left <= other.right and op.right >= other.left and op.top <= other.bottom and op.bottom >= other.top then
				return true
			end
		end
	end
	return false
end

local function batchOps(ops)
	local out, groups = {}, {{}, {}, {}}
	local function flush()
		for _, group in ipairs(groups) do
			for i = 1, #group do
				out[#out + 1] = group[i]
				group[i] = nil
			end
		end
	end

	for _, op in ipairs(ops) do
		local pass = op[1] ~= TEXT and 1 or op[6] and 3 or 2
		if op.uncertain then
			flush()
			out[#out + 1] = op
		else
			if overlapsLaterPass(op, groups, pass) then flush() end
			local group = groups[pass]
			group[#group + 1] = op
		end
	end
	flush()
	return out
end

local function compileColumn(x, width)
	local column = {static = {}, x = x, width = width, needsRender = true}
	local live = {}
	local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
	local bounded = true
	for _, op in ipairs(drawList) do
		left, top = math.min(left, op.left), math.min(top, op.top)
		right, bottom = math.max(right, op.right), math.max(bottom, op.bottom)
		if op.uncertain then bounded = false end
		local list = op.live and live or column.static
		list[#list + 1] = op
	end
	column.live = batchOps(live)
	if bounded then
		local scale = 0.15
		column.pos = boardPos + boardAng:Forward() * ((left + right) * 0.5 * scale)
			+ boardAng:Right() * ((top + bottom) * 0.5 * scale)
		column.radius = math.sqrt((right - left)^2 + (bottom - top)^2) * 0.5 * scale + 1
	end
	return column
end

local function buildColumn(column, x, width)
	drawList = {}
	local data, y = column.Data, 0
	local title = column.Title
	local color = blue
	local nameField, valueField = column.Fields[1], column.Fields[2]
	local format = column.Format

	AddRect(columnBackground, x, y, width, columnHeight)
	AddRect(color, x, y, width, headerHeight)
	AddOutline(color, x, y, width, columnHeight, 6)

	local titleX = x + (width / 2)
	local titleY = y + (headerHeight / 2)

	AddText(title, "TopFontBlur", titleX, titleY, false, TEXT_ALIGN_CENTER)
	AddText(title, "TopFont", titleX, titleY, true, TEXT_ALIGN_CENTER)

	local rowX = x + margin
	local rowY = y + headerHeight + margin

	for place, stat in ipairs(data) do
		liveRow = place == 1 or nil

		local nameWidth = width - rowSize - (margin * 3)
		local placeColor = place == 1 and rainbow or placeColors[place] or otherPlaceColor

		AddRect(placeColor, rowX, rowY, rowSize, rowSize)

		local textX = rowX + (rowSize / 2)
		local textY = rowY + (rowSize / 2)

		AddText(place, "TopPlayerFontBlur", textX, textY, false, TEXT_ALIGN_CENTER)
		AddText(place, "TopPlayerFont", textX, textY, true, TEXT_ALIGN_CENTER)

		rowX = textX + (margin * 2)

		AddRect(placeColor, rowX, rowY, nameWidth, rowSize)

		textX = rowX + margin

		local name = stat[nameField]
		local value = format and format(stat[valueField]) or stat[valueField]

		AddText(name, "TopPlayerFontBlur", textX, textY, false, TEXT_ALIGN_LEFT)
		AddText(name, "TopPlayerFont", textX, textY, true, TEXT_ALIGN_LEFT)

		textX = x + width - margin * 2

		AddText(value, "TopPlayerFontBlur", textX, textY, false, TEXT_ALIGN_RIGHT)
		AddText(value, "TopPlayerFont", textX, textY, true, TEXT_ALIGN_RIGHT)

		rowX = x + margin
		rowY = rowY + rowSize + margin
	end
	liveRow = nil

	return compileColumn(x, width)
end

local function sameRows(old, rows, fields)
	local count = 0
	for i, row in ipairs(rows) do
		local before = old[i]
		if not before or before[fields[1]] ~= row[fields[1]] or before[fields[2]] ~= row[fields[2]] then return false end
		count = i
	end
	return old[count + 1] == nil
end

local function BuildDrawList()
	local columns = {
		{Data = topData.money, Title = "Топ 10 по деньгам", Fields = {"Name", "Money"}, Format = rp.FormatMoney},
		{Data = topData.playtime, Title = "Топ 10 по времени", Fields = {"name", "playtime"}, Format = ba.str.FormatTime},
		{Data = topData.bands, Title = "Топ 10 банд по очкам", Fields = {"name", "points"}},
	}

	local previous = rankedColumns
	rankedColumns = {}
	local x = 0
	for _, column in ipairs(columns) do
		if column.Data then
			local width = columnWidth
			local index = #rankedColumns + 1
			local cached = previous[index]
			if not cached or cached.title ~= column.Title or cached.x ~= x or cached.format ~= column.Format
				or not sameRows(cached.rows, column.Data, column.Fields) then
				local updated = buildColumn(column, x, width)
				updated.title, updated.format = column.Title, column.Format
				if cached and cached.title == column.Title then
					updated.previous = cached.material and cached or cached.previous
				end
				cached = updated
			end
			cached.rows = column.Data
			rankedColumns[index] = cached
			x = x + width + margin
		end
	end
	drawList, dirty = nil, false
end

local function drawOps(ops, ox)
	local lastFont, lastInk, lastPaint
	for i = 1, #ops do
		local op = ops[i]
		local kind = op[1]
		if kind == TEXT then
			local font = op[2]
			local ink = op[6] and color_white or color_black
			if font ~= lastFont then
				surface.SetFont(font)
				lastFont = font
			end
			if ink ~= lastInk then
				surface.SetTextColor(ink.r, ink.g, ink.b, ink.a)
				lastInk = ink
			end
			surface.SetTextPos(op[4] + ox, op[5])
			surface.DrawText(op[3])
		else
			if op[2] ~= lastPaint then
				surface.SetDrawColor(op[2])
				lastPaint = op[2]
			end
			if kind == RECT then
				surface.DrawRect(op[3] + ox, op[4], op[5], op[6])
			else
				surface.DrawOutlinedRect(op[3] + ox, op[4], op[5], op[6], op[7])
			end
		end
	end
end

local function renderColumn(column, index)
	local width = column.width
	local name = "gmodrp_tops_v2_" .. index
	if column.rtName ~= name then
		column.rtName = name
		column.rt = GetRenderTargetEx(name, 1024, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
			bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
		local material = materials[name]
		if not material then
			material = CreateMaterial(name, "UnlitGeneric", {
				["$basetexture"] = column.rt:GetName(),
				["$translucent"] = 1,
				["$vertexalpha"] = 1,
				["$vertexcolor"] = 1,
			})
			materials[name] = material
		end
		column.material = material
	end

	render.PushRenderTarget(column.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
		BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	cam.Start2D()
	local ok, err = pcall(drawOps, column.static, -column.x)
	cam.End2D()
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()

	column.needsRender = false
	column.previous = nil
	if not ok then ErrorNoHalt(err .. "\n") end
end

hook.Add("OnScreenSizeChanged", "Tops", function()
	for _, column in ipairs(rankedColumns) do column.needsRender = true end
end)

local renderFrame, refreshIndex, nextRefresh = -1, 0, nil
hook.Add("PostDrawTranslucentRenderables", "Tops", function(depth, _, skybox3d)
	if depth or skybox3d then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:GetPos():DistToSqr(boardPos) >= boardRangeSqr then return end
	if dirty then BuildDrawList() end

	if #rankedColumns == 0 then return end
	local frame = FrameNumber()
	if renderFrame ~= frame then
		local index
		for i, column in ipairs(rankedColumns) do
			if column.needsRender then index = i break end
		end
		local now = RealTime()
		if not nextRefresh then
			nextRefresh = now + 30 / #rankedColumns
		elseif not index and now >= nextRefresh then
			refreshIndex = refreshIndex % #rankedColumns + 1
			index = refreshIndex
			nextRefresh = now + 30 / #rankedColumns
		end
		if index then
			renderFrame = frame
			renderColumn(rankedColumns[index], index)
		end
	end

	local eye, axis, sine, cosine = viewCone()
	local count = 0
	for _, target in ipairs(rankedColumns) do
		local column = target.material and target or target.previous
		if not column then return end
		if not eye or not column.radius or util.IsSphereIntersectingCone(column.pos, column.radius, eye, axis, sine, cosine) then
			count = count + 1
			shown[count] = column
		end
	end
	for i = count + 1, #shown do shown[i] = nil end
	if count == 0 then return end

	local phase = CurTime() * 2
	rainbow.r = math.floor(math.sin(phase) * 127 + 128)
	rainbow.g = math.floor(math.sin(phase + 2) * 127 + 128)
	rainbow.b = math.floor(math.sin(phase + 4) * 127 + 128)

	cam.Start3D2D(boardPos, boardAng, 0.15)
	surface.SetDrawColor(255, 255, 255, 255)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	for i = 1, count do
		local column = shown[i]
		surface.SetMaterial(column.material)
		surface.DrawTexturedRectUV(column.x, 0, column.width, columnHeight, 0, 0,
			column.width / column.rt:Width(), columnHeight / column.rt:Height())
	end
	render.OverrideBlend(false)
	for i = 1, count do drawOps(shown[i].live, 0) end
	cam.End3D2D()
end)

