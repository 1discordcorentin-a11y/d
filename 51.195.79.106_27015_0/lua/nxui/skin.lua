-- oink.industries
-- lua source: lua/nxui/skin.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local accentColor = style.accentColor
	local lineColor = style.lineColor
	local inputBackground = style.inputBackground
	local inputDisabledBackground = style.inputDisabledBackground
	local inputDisabledText = style.inputDisabledText
	local inputSelection = style.inputSelection
	local inputFocusBorder = style.inputFocusBorder
	local paintInputBackground = style.paintInputBackground
	local paintInputArrow = style.paintInputArrow
	local menuBackground = style.menuBackground
	local hoverBackground = style.hoverBackground
	local selectedBackground = style.selectedBackground
	local stripeBackground = style.stripeBackground
	local scrollTrack = style.scrollTrack
	local scrollGrip = style.scrollGrip
	local paintSurface = style.paintSurface
	local paintScrollPill = style.paintScrollPill

	local SKIN = {}

	function SKIN:PaintComboBox(panel, w, h)
		paintInputBackground(panel, w, h, panel, panel:IsMenuOpen())
	end

	function SKIN:PaintButton(panel, w, h)
		local color = not panel:IsEnabled() and inputDisabledBackground or panel:IsDown() and inputSelection
			or panel.Hovered and selectedBackground or inputBackground
		paintSurface(panel, w, h, color, lineColor)
	end

	function SKIN:PaintComboDownArrow(panel, w, h)
		paintInputArrow(panel, w, h)
	end

	function SKIN:PaintMenu(panel, w, h)
		paintSurface(panel, w, h, menuBackground, lineColor)
	end

	function SKIN:PaintMenuOption(panel, w, h)
		if panel.Hovered or panel.Highlight then paintSurface(panel, w, h, selectedBackground) end

		if panel:GetChecked() then
			draw.SimpleText("✓", "NxBody", yscale(8), h / 2, accentColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	function SKIN:PaintVScrollBar(panel, w, h)
		paintScrollPill(panel, w, h, scrollTrack)
	end

	function SKIN:PaintScrollBarGrip(panel, w, h)
		paintScrollPill(panel, w, h, panel.Depressed and inputFocusBorder or panel:IsHovered() and mutedColor or scrollGrip)
	end

	function SKIN:PaintButtonUp(panel, w, h)
		panel.inputUp = true
		paintInputArrow(panel, w, h)
	end

	function SKIN:PaintButtonDown(panel, w, h)
		paintInputArrow(panel, w, h)
	end

	function SKIN:PaintCheckBox(panel, w, h)
		local enabled = panel:IsEnabled()
		local active = enabled and (panel:IsHovered() or panel:HasFocus())
		local radius = math.min(6, math.floor(w / 4), math.floor(h / 4))
		draw.RoundedBox(radius, 0, 0, w, h, active and inputFocusBorder or lineColor)
		draw.RoundedBox(math.max(0, radius - 1), 1, 1, w - 2, h - 2,
			not enabled and inputDisabledBackground or panel:GetChecked() and inputSelection or inputBackground)
		if not panel:GetChecked() then return end

		surface.SetDrawColor(enabled and textColor or inputDisabledText)

		for offset = 0, math.max(1, math.Round(yscale(2))) - 1 do
			surface.DrawLine(w * .23, h * .48 + offset, w * .43, h * .68 + offset)
			surface.DrawLine(w * .43, h * .68 + offset, w * .78, h * .3 + offset)
		end
	end

	function SKIN:PaintListView(panel, w, h)
		paintSurface(panel, w, h, inputBackground, lineColor)
	end

	function SKIN:PaintListViewLine(panel, w, h)
		local color = panel:IsLineSelected() and selectedBackground or panel:IsHovered() and hoverBackground
			or panel:GetAltLine() and stripeBackground
		if color then surface.SetDrawColor(color) surface.DrawRect(0, 0, w, h) end

		surface.SetDrawColor(lineColor)
		surface.DrawRect(0, h - 1, w, 1)
	end

	hook.AddRun("Initialize", "NxUI.RegisterSkin", function()
		local baseSkin = derma.GetNamedSkin("Default")
		SKIN.Colours = table.Copy(baseSkin.Colours)
		SKIN.Colours.Label = {Default = mutedColor, Bright = textColor, Dark = mutedColor, Highlight = textColor}
		SKIN.Colours.Button = {Normal = textColor, Hover = textColor, Down = textColor, Disabled = inputDisabledText}
		derma.DefineSkin("NxUI", "NxRP shared interface", SKIN)
	end)
end

