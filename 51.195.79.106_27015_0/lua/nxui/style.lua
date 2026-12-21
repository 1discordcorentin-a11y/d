-- oink.industries
-- lua source: lua/nxui/style.lua
nxui = nxui or {}

for fontName, settings in pairs({
	NxTitle = {size = 30, weight = 400},
	NxHeading = {size = 20, weight = 400},
	NxBody = {size = 18, weight = 400},
	NxTab = {size = 20, weight = 400},
}) do
	surface.CreateFont(fontName, {
		font = "Roboto",
		size = yscale(settings.size),
		weight = settings.weight,
		antialias = true,
		extended = true,
	})
end

local textColor = Color(237, 241, 247)
local mutedColor = Color(168, 183, 203)
local accentColor = Color(53, 151, 255)
local lineColor = Color(105, 127, 156, 65)

local function makeRoundedVertices(x, y, w, h, radius)
	radius = math.min(radius, (w - 1) / 2, (h - 1) / 2)
	local vertices = {}

	for cornerId, center in ipairs({
		{x + radius, y + radius}, {x + w - 1 - radius, y + radius},
		{x + w - 1 - radius, y + h - 1 - radius}, {x + radius, y + h - 1 - radius},
	}) do
		for segment = 0, 8 do
			local angle = math.rad(90 + cornerId * 90 + segment * 90 / 8)
			local vertexX = center[1] + math.cos(angle) * radius
			local vertexY = center[2] + math.sin(angle) * radius
			table.insert(vertices, {
				x = vertexX, y = vertexY,
				u = (vertexX - x) / (w - 1), v = (vertexY - y) / (h - 1),
			})
		end
	end

	return vertices
end

local lightGradient = Material("vgui/gradient-u")
local shadeGradient = Material("vgui/gradient-d")

local function paintSurfaceLight(vertices, light, shade)
	surface.SetMaterial(lightGradient)
	surface.SetDrawColor(255, 255, 255, light)
	surface.DrawPoly(vertices)
	surface.SetMaterial(shadeGradient)
	surface.SetDrawColor(0, 5, 14, shade)
	surface.DrawPoly(vertices)
end

local function paintDivider(w, y)
	surface.SetMaterial(lightGradient)
	surface.SetDrawColor(0, 3, 10, 110)
	surface.DrawTexturedRect(1, y + 1, w - 2, math.max(6, yscale(12)))
	surface.SetDrawColor(143, 169, 200, 78)
	surface.DrawRect(1, y, w - 2, 1)
	surface.SetDrawColor(0, 4, 12, 130)
	surface.DrawRect(1, y + 1, w - 2, 1)
end

local inputBackground = Color(27, 38, 51, 220)
local inputDisabledBackground = Color(27, 35, 45, 150)
local inputDisabledText = Color(112, 126, 144)
local inputSelection = Color(48, 105, 175)
local inputFocusBorder = Color(88, 150, 224)
local inputArrowHover = Color(255, 255, 255, 12)

local function paintInputBackground(panel, w, h, input, focused)
	if w <= 1 or h <= 1 then return end

	if panel.inputWidth ~= w or panel.inputHeight ~= h then
		panel.inputVertices = makeRoundedVertices(0, 0, w, h, yscale(7))
		panel.inputBorderColor = Color(77, 96, 121)
		panel.inputWidth = w
		panel.inputHeight = h
	end

	local enabled = input:IsEnabled()
	local hovered = panel:IsHovered() or input:IsHovered()
	if IsValid(input.Up) and input.Up:IsHovered() then hovered = true end
	if IsValid(input.Down) and input.Down:IsHovered() then hovered = true end

	local target = enabled and ((focused or input:HasFocus()) and 1 or hovered and .4 or 0) or 0
	panel.inputFocus = Lerp(1 - math.exp(-FrameTime() * 14), panel.inputFocus or 0, target)
	local border = panel.inputBorderColor
	border.r = Lerp(panel.inputFocus, 77, inputFocusBorder.r)
	border.g = Lerp(panel.inputFocus, 96, inputFocusBorder.g)
	border.b = Lerp(panel.inputFocus, 121, inputFocusBorder.b)
	border.a = enabled and 180 or 70

	draw.NoTexture()
	surface.SetDrawColor(enabled and inputBackground or inputDisabledBackground)
	surface.DrawPoly(panel.inputVertices)
	surface.SetDrawColor(border)

	for vertexId, vertex in ipairs(panel.inputVertices) do
		local nextVertex = panel.inputVertices[vertexId % #panel.inputVertices + 1]
		surface.DrawLine(vertex.x, vertex.y, nextVertex.x, nextVertex.y)
	end
end

local function paintInputText(panel, w, h)
	local enabled = panel:IsEnabled()
	local placeholder = panel:GetPlaceholderText()

	if panel:GetText() == "" and placeholder and placeholder:Trim() ~= "" then
		placeholder = language.GetPhrase(placeholder:gsub("^#", ""))
		local color = enabled and panel:GetPlaceholderColor() or inputDisabledText

		if panel:IsMultiline() then
			draw.DrawText(placeholder, panel:GetFont(), 2, 2, color, TEXT_ALIGN_LEFT)
		else
			draw.SimpleText(placeholder, panel:GetFont(), 2, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	panel:DrawTextEntryText(enabled and textColor or inputDisabledText, panel:GetHighlightColor(), textColor)
end

local function paintInputArrow(button, w, h)
	if button:IsHovered() and button:IsEnabled() then
		draw.RoundedBox(yscale(3), 1, 1, w - 2, h - 2, inputArrowHover)
	end

	if button.arrowWidth ~= w or button.arrowHeight ~= h then
		local size = yscale(3)
		local direction = button.inputUp and -1 or 1
		button.arrowVertices = {
			{x = w / 2 - size, y = h / 2 - direction * size / 2},
			{x = w / 2, y = h / 2 + direction * size / 2},
			{x = w / 2 + size, y = h / 2 - direction * size / 2},
		}
		if not button.inputUp then
			button.arrowVertices[1], button.arrowVertices[3] = button.arrowVertices[3], button.arrowVertices[1]
		end
		button.arrowWidth = w
		button.arrowHeight = h
	end

	draw.NoTexture()
	surface.SetDrawColor(button:IsEnabled() and mutedColor or inputDisabledText)
	surface.DrawPoly(button.arrowVertices)
end

local menuBackground = Color(19, 28, 40, 250)
local hoverBackground = Color(255, 255, 255, 12)
local selectedBackground = Color(53, 151, 255, 45)
local stripeBackground = Color(255, 255, 255, 5)
local scrollTrack = Color(255, 255, 255, 12)
local scrollGrip = Color(104, 124, 150, 190)

local function paintSurface(panel, w, h, color, border)
	if w <= 1 or h <= 1 then return end

	if panel.surfaceWidth ~= w or panel.surfaceHeight ~= h then
		panel.surfaceVertices = makeRoundedVertices(0, 0, w, h, yscale(7))
		panel.surfaceWidth = w
		panel.surfaceHeight = h
	end

	draw.NoTexture()
	surface.SetDrawColor(color)
	surface.DrawPoly(panel.surfaceVertices)
	if not border then return end

	surface.SetDrawColor(border)

	for vertexId, vertex in ipairs(panel.surfaceVertices) do
		local nextVertex = panel.surfaceVertices[vertexId % #panel.surfaceVertices + 1]
		surface.DrawLine(vertex.x, vertex.y, nextVertex.x, nextVertex.y)
	end
end

local function paintScrollPill(panel, w, h, color)
	local inset = yscale(2)
	if w <= inset * 2 + 1 or h <= 1 then return end

	if panel.pillWidth ~= w or panel.pillHeight ~= h then
		panel.pillVertices = makeRoundedVertices(inset, 0, w - inset * 2, h, (w - inset * 2) / 2)
		panel.pillWidth = w
		panel.pillHeight = h
	end

	draw.NoTexture()
	surface.SetDrawColor(color)
	surface.DrawPoly(panel.pillVertices)
end

return {
	textColor = textColor,
	mutedColor = mutedColor,
	accentColor = accentColor,
	lineColor = lineColor,
	makeRoundedVertices = makeRoundedVertices,
	paintSurfaceLight = paintSurfaceLight,
	paintDivider = paintDivider,
	inputBackground = inputBackground,
	inputDisabledBackground = inputDisabledBackground,
	inputDisabledText = inputDisabledText,
	inputSelection = inputSelection,
	inputFocusBorder = inputFocusBorder,
	inputArrowHover = inputArrowHover,
	paintInputBackground = paintInputBackground,
	paintInputText = paintInputText,
	paintInputArrow = paintInputArrow,
	menuBackground = menuBackground,
	hoverBackground = hoverBackground,
	selectedBackground = selectedBackground,
	stripeBackground = stripeBackground,
	scrollTrack = scrollTrack,
	scrollGrip = scrollGrip,
	paintSurface = paintSurface,
	paintScrollPill = paintScrollPill,
}

