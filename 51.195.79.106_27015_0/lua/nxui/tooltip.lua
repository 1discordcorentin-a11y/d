-- oink.industries
-- lua source: lua/nxui/tooltip.lua
return function(style)
	local textColor = style.textColor
	local lineColor = style.lineColor
	local menuBackground = style.menuBackground
	local paintSurface = style.paintSurface

	local PANEL = {}
	local panelMeta = FindMetaTable("Panel")

	function PANEL:Init()
		self:SetFont("NxBody")
		self:SetTextColor(textColor)
		self:SetContentAlignment(7)
		self:SetMouseInputEnabled(false)
		self:SetKeyboardInputEnabled(false)
	end

	function PANEL:SetText(text)
		self.tooltipText = text
		self.layoutText = nil
		panelMeta.SetText(self, text)
		self:InvalidateLayout()
	end

	function PANEL:PerformLayout()
		if IsValid(self.Contents) then
			vgui.GetControlTable("DTooltip").PerformLayout(self)
			return
		end

		local paddingX, paddingY = yscale(12), yscale(8)
		local maxWidth = math.max(1, math.min(yscale(360), ScrW() - yscale(16)) - paddingX * 2)
		local text = self.tooltipText or ""
		if self.layoutText == text and self.layoutMaxWidth == maxWidth then return end

		self.layoutText = text
		self.layoutMaxWidth = maxWidth
		local wrapped = surface.textWrap(language.GetPhrase(text), "NxBody", maxWidth)
		surface.SetFont("NxBody")
		local lines = string.Explode("\n", wrapped)

		-- The shared word wrapper can exceed its limit on unbroken UTF-8 text.
		for lineId, line in ipairs(lines) do
			if surface.GetTextSize(line) > maxWidth then
				local segment = ""
				local segments = {}

				for char in line:gmatch(utf8.charpattern) do
					if segment ~= "" and surface.GetTextSize(segment .. char) > maxWidth then
						table.insert(segments, segment)
						segment = ""
					end

					segment = segment .. char
				end

				table.insert(segments, segment)
				lines[lineId] = table.concat(segments, "\n")
			end
		end

		wrapped = table.concat(lines, "\n")
		local width, height = surface.GetTextSize(wrapped)
		panelMeta.SetText(self, wrapped)
		self:SetTextInset(paddingX, paddingY)
		self:SetSize(math.ceil(width + paddingX * 2), math.ceil(height + paddingY * 2))
	end

	function PANEL:OpenForPanel(panel)
		self.TargetPanel = panel
		self.OpenDelay = 0
		self:PositionTooltip()
		self:SetVisible(true)
	end

	function PANEL:PositionTooltip()
		if not IsValid(self.TargetPanel) then self:Close() return end

		self:PerformLayout()
		local margin = yscale(8)
		local cursorX = input.GetCursorPos()
		local _, targetY = self.TargetPanel:LocalToScreen(0, 0)
		local width, height = self:GetSize()
		local y = targetY - height - margin
		if y < margin then y = targetY + self.TargetPanel:GetTall() + margin end

		self:SetPos(math.Clamp(cursorX - width / 2, margin, math.max(margin, ScrW() - width - margin)),
			math.Clamp(y, margin, math.max(margin, ScrH() - height - margin)))
	end

	function PANEL:Paint(w, h)
		self:PositionTooltip()
		paintSurface(self, w, h, menuBackground, lineColor)
	end

	derma.DefineControl("NxTooltip", "", PANEL, "DTooltip")
end

