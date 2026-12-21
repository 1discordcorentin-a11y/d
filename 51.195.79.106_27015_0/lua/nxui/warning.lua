-- oink.industries
-- lua source: lua/nxui/warning.lua
return function(style)
	local accentColor = style.accentColor
	local makeRoundedVertices = style.makeRoundedVertices
	local inputBackground = style.inputBackground

	local PANEL = {}
	local borderColor = Color(204, 156, 86, 65)
	local accentColor = Color(218, 167, 87, 200)

	function PANEL:Init()
		self:DockPadding(yscale(24), yscale(12), yscale(12), yscale(12))
	end

	function PANEL:Paint(w, h)
		if w <= 1 or h <= 1 then return end

		if self.warningWidth ~= w or self.warningHeight ~= h then
			self.warningVertices = makeRoundedVertices(0, 0, w, h, yscale(7))
			self.accentVertices = {}
			local accentWidth = yscale(12)

			for _, vertex in ipairs(self.warningVertices) do
				table.insert(self.accentVertices, {x = math.min(vertex.x, accentWidth), y = vertex.y})
			end

			self.warningWidth = w
			self.warningHeight = h
		end

		draw.NoTexture()
		surface.SetDrawColor(inputBackground)
		surface.DrawPoly(self.warningVertices)
		surface.SetDrawColor(accentColor)
		surface.DrawPoly(self.accentVertices)
		surface.SetDrawColor(borderColor)

		for vertexId, vertex in ipairs(self.warningVertices) do
			local nextVertex = self.warningVertices[vertexId % #self.warningVertices + 1]
			surface.DrawLine(vertex.x, vertex.y, nextVertex.x, nextVertex.y)
		end
	end

	derma.DefineControl("NxWarning", "", PANEL, "EditablePanel")
end

