-- oink.industries
-- lua source: lua/nxui/progress.lua
return function(style)
	local textColor = style.textColor
	local accentColor = style.accentColor
	local lineColor = style.lineColor
	local makeRoundedVertices = style.makeRoundedVertices
	local paintSurfaceLight = style.paintSurfaceLight

	local PANEL = {}
	local backgroundColor = Color(27, 38, 51, 220)

	local function clipFillVertices(track, width)
		if width <= 0 then return end

		local right = 1 + width
		local vertices = {}
		local previous = track[#track]

		for _, vertex in ipairs(track) do
			local inside = vertex.x <= right
			local previousInside = previous.x <= right

			if inside ~= previousInside then
				local fraction = (right - previous.x) / (vertex.x - previous.x)
				table.insert(vertices, {
					x = right, y = Lerp(fraction, previous.y, vertex.y),
					u = Lerp(fraction, previous.u, vertex.u), v = Lerp(fraction, previous.v, vertex.v),
				})
			end

			if inside then table.insert(vertices, vertex) end
			previous = vertex
		end

		return vertices
	end

	AccessorFunc(PANEL, "fraction", "Fraction", FORCE_NUMBER)
	AccessorFunc(PANEL, "secondaryFraction", "SecondaryFraction", FORCE_NUMBER)
	AccessorFunc(PANEL, "fillColor", "FillColor")
	AccessorFunc(PANEL, "secondaryColor", "SecondaryColor")
	AccessorFunc(PANEL, "text", "Text", FORCE_STRING)

	function PANEL:Init()
		self:SetTall(yscale(32))
		self:SetMouseInputEnabled(false)
		self:SetFraction(0)
		self:SetSecondaryFraction(0)
		self:SetFillColor(accentColor)
		self:SetSecondaryColor(Color(218, 167, 87))
		self:SetText("")
	end

	function PANEL:Paint(w, h)
		if w <= 3 or h <= 3 then return end

		local fillWidth = math.Round((w - 2) * math.Clamp(self:GetFraction(), 0, 1))
		local secondaryWidth = math.Round((w - 2) * math.Clamp(self:GetSecondaryFraction(), 0, 1))
		local radius = yscale(7)

		if self.progressWidth ~= w or self.progressHeight ~= h then
			-- The shared helper uses inclusive endpoints; polygons need the full pixel extent.
			self.borderVertices = makeRoundedVertices(0, 0, w + 1, h + 1, radius)
			self.trackVertices = makeRoundedVertices(1, 1, w - 1, h - 1, radius - 1)
			self.progressWidth = w
			self.progressHeight = h
			self.fillWidth = nil
			self.secondaryWidth = nil
		end

		if self.fillWidth ~= fillWidth then
			self.fillVertices = clipFillVertices(self.trackVertices, fillWidth)
			self.fillWidth = fillWidth
		end

		if self.secondaryWidth ~= secondaryWidth then
			self.secondaryVertices = clipFillVertices(self.trackVertices, secondaryWidth)
			self.secondaryWidth = secondaryWidth
		end

		draw.NoTexture()
		surface.SetDrawColor(lineColor)
		surface.DrawPoly(self.borderVertices)
		surface.SetDrawColor(backgroundColor)
		surface.DrawPoly(self.trackVertices)

		if self.fillVertices then
			surface.SetDrawColor(self:GetFillColor())
			surface.DrawPoly(self.fillVertices)
			paintSurfaceLight(self.fillVertices, 58, 34)
		end

		if self.secondaryVertices then
			draw.NoTexture()
			surface.SetDrawColor(self:GetSecondaryColor())
			surface.DrawPoly(self.secondaryVertices)
			paintSurfaceLight(self.secondaryVertices, 58, 34)
		end

		draw.SimpleText(self:GetText(), "NxBody", w / 2, h / 2,
			textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	derma.DefineControl("NxProgress", "", PANEL, "Panel")
end

