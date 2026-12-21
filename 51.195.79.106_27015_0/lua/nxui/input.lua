-- oink.industries
-- lua source: lua/nxui/input.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local inputSelection = style.inputSelection
	local paintInputBackground = style.paintInputBackground
	local paintInputText = style.paintInputText
	local paintInputArrow = style.paintInputArrow

	local PANEL = {}

	function PANEL:Init()
		self:SetTall(yscale(40))
		self:SetCursor("beam")
		local padding = yscale(12)
		local verticalPadding = yscale(3)
		self:DockPadding(padding, verticalPadding, padding, verticalPadding)
		self.inputRightPadding = padding
		self.inputVerticalPadding = verticalPadding
	end

	function PANEL:CreateInput(class)
		assert(not IsValid(self.Input), "Input is already initialized")
		local input = self:Add(class or "DTextEntry")
		self.Input = input
		input:Dock(FILL)
		input:SetFont("NxBody")
		input:SetDrawLanguageID(false)
		input:SetTextColor(textColor)
		input:SetPlaceholderColor(mutedColor)
		input:SetHighlightColor(inputSelection)
		input:SetCursorColor(textColor)
		input.Paint = paintInputText
		self.isNumber = IsValid(input.Up) and IsValid(input.Down)

		if self.isNumber then
			-- Keep arrow clicks without DNumberWang's drag-to-change anchors.
			input.Up.OnMousePressed = input.Up.OldOnMousePressed
			input.Up.OnMouseReleased = input.Up.OldOnMouseReleased
			input.Down.OnMousePressed = input.Down.OldOnMousePressed
			input.Down.OnMouseReleased = input.Down.OldOnMouseReleased
			input.Up:SetParent(self)
			input.Down:SetParent(self)
			input.Up:SetDoubleClickingEnabled(false)
			input.Down:SetDoubleClickingEnabled(false)
			input.Up.inputUp = true
			input.Up.Paint = paintInputArrow
			input.Down.Paint = paintInputArrow
			input.PerformLayout = function() end
		end

		self:InvalidateLayout(true)
		return input
	end

	function PANEL:Paint(w, h)
		if not IsValid(self.Input) then return end
		paintInputBackground(self, w, h, self.Input)
	end

	function PANEL:OnMousePressed(code)
		if code == MOUSE_LEFT and IsValid(self.Input) and self.Input:IsEnabled() then self.Input:RequestFocus() end
	end

	function PANEL:Think()
		local input = self.Input
		if not IsValid(input) then return end
		if self.inputMultiline ~= input:IsMultiline() then self:InvalidateLayout() end
		if not self.isNumber then return end

		local enabled = input:IsEnabled()
		if self.inputEnabled == enabled then return end

		self.inputEnabled = enabled
		input.Up:SetEnabled(enabled)
		input.Down:SetEnabled(enabled)
	end

	function PANEL:PerformLayout(w, h)
		local input = self.Input
		if not IsValid(input) then return end

		local padding = yscale(12)
		local verticalPadding = yscale(3)
		local gutter = self.isNumber and (input.Up:IsVisible() or input.Down:IsVisible()) and yscale(24) or 0
		self.inputMultiline = input:IsMultiline()
		local topPadding = input:IsMultiline() and padding or verticalPadding

		if self.inputRightPadding ~= padding + gutter or self.inputVerticalPadding ~= topPadding then
			self.inputRightPadding = padding + gutter
			self.inputVerticalPadding = topPadding
			self:DockPadding(padding, topPadding, padding + gutter, topPadding)
		end

		if not self.isNumber then return end

		local halfHeight = math.floor((h - topPadding * 2) / 2)
		input.Up:SetPos(w - padding - gutter, topPadding)
		input.Up:SetSize(gutter, halfHeight)
		input.Down:SetPos(w - padding - gutter, topPadding + halfHeight)
		input.Down:SetSize(gutter, h - topPadding * 2 - halfHeight)
	end

	derma.DefineControl("NxInputBase", "", PANEL, "EditablePanel")

	function nxui.CreateTextEntry(parent, class)
		local component = "NxTextEntry"

		if class == "DNumberWang" then
			component = "NxNumberEntry"
		elseif class and class ~= "DTextEntry" then
			component = "NxInputBase"
		end

		local field = parent:Add(component)
		field:Dock(FILL)
		if not IsValid(field.Input) then field:CreateInput(class) end
		return field.Input, field
	end

	nxui_DTextEntry_Paint = function(panel, w, h)
		paintInputBackground(panel, w, h, panel)
		paintInputText(panel, w, h)
	end
end

