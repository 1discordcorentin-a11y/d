-- oink.industries
-- lua source: lua/nxui/back_button.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local makeRoundedVertices = style.makeRoundedVertices
	local paintSurfaceLight = style.paintSurfaceLight

	local PANEL = {}

	function PANEL:Init()
		self.backLabel = Translate("ui.esc_back"):gsub("^%[ESC%]%s*", "")
		surface.SetFont("NxBody")
		local labelWidth = surface.GetTextSize(self.backLabel)
		self:SetText("")
		self:SetSize(yscale(48) + MediumMargin + labelWidth + yscale(8) * 2, yscale(46))
		self.backHover = 0
		self.backTextColor = Color(mutedColor.r, mutedColor.g, mutedColor.b)
		self.backBackgroundColor = Color(255, 255, 255, 0)
	end

	function PANEL:Paint(w, h)
		local keyWidth = yscale(48)
		local keyHeight = yscale(30)
		local backPadding = yscale(8)
		local centerY = math.floor(h / 2)
		local keyY = math.floor(centerY - keyHeight / 2)

		if self.roundedWidth ~= w or self.roundedHeight ~= h then
			local radius = yscale(7)
			self.hoverVertices = makeRoundedVertices(1, 1, w - 2, h - 2, radius)
			self.keyVertices = makeRoundedVertices(backPadding, keyY, keyWidth, keyHeight, radius)
			self.keyFillVertices = makeRoundedVertices(backPadding + 1, keyY + 1,
				keyWidth - 2, keyHeight - 2, radius - 1)
			self.roundedWidth = w
			self.roundedHeight = h
		end

		local blend = 1 - math.exp(-FrameTime() * 14)
		local active = self.Hovered or self:IsDown() or self:HasFocus()
		self.backHover = Lerp(blend, self.backHover, active and 1 or 0)
		local labelColor = self.backTextColor
		labelColor.r = Lerp(self.backHover, mutedColor.r, textColor.r)
		labelColor.g = Lerp(self.backHover, mutedColor.g, textColor.g)
		labelColor.b = Lerp(self.backHover, mutedColor.b, textColor.b)

		draw.NoTexture()
		local backgroundColor = self.backBackgroundColor
		backgroundColor.a = Lerp(blend, backgroundColor.a, active and (self:IsDown() and 24 or 12) or 0)
		surface.SetDrawColor(backgroundColor)
		surface.DrawPoly(self.hoverVertices)
		surface.SetDrawColor(mutedColor)
		surface.DrawPoly(self.keyVertices)
		surface.SetDrawColor(self.color)
		surface.DrawPoly(self.keyFillVertices)
		paintSurfaceLight(self.keyFillVertices, self:IsDown() and 5 or 12, self:IsDown() and 14 or 10)
		draw.SimpleText("ESC", "NxBody", backPadding + keyWidth / 2, centerY,
			textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(self.backLabel, "NxBody", backPadding + keyWidth + MediumMargin, centerY,
			labelColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	derma.DefineControl("NxBackButton", "", PANEL, "NxButton")
end

