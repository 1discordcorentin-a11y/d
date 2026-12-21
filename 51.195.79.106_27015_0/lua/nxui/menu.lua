-- oink.industries
-- lua source: lua/nxui/menu.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local inputDisabledText = style.inputDisabledText

	local function updateMenuColours(panel)
		panel:SetTextStyleColor(not panel:IsEnabled() and inputDisabledText or panel.Hovered and textColor or mutedColor)
	end

	local function layoutMenuOption(panel, w, h)
		if panel:GetChecked() or panel:GetIsCheckable() or panel:GetRadio() then
			local left = panel:GetTextInset()
			if left < yscale(32) then panel:SetTextInset(yscale(32), 0) end
		end

		DMenuOption.PerformLayout(panel, w, h)
		panel:SetTall(yscale(32))

		local arrow = panel.SubMenuArrow
		if IsValid(arrow) then
			local padding = yscale(12)
			local textWidth = panel:GetContentSize()
			panel:SetWide(math.max(panel:GetWide(), panel:GetTextInset() + textWidth + arrow:GetWide() + padding * 2))
			arrow:CenterVertical()
			arrow:AlignRight(padding)
		end
	end

	local function styleMenuOption(option)
		-- Some shipped DMenuOption versions set this explicit color in Init, overriding skin colors.
		local color = option:GetTextColor()
		if color and color.r == 10 and color.g == 10 and color.b == 10 and color.a == 255 then
			option:SetTextColor(nil)
		end

		option.UpdateColours = updateMenuColours
		option:SetSkin("NxUI")

		if option.nxMenuStyled then
			option:ApplySchemeSettings()
			return
		end

		option.nxMenuStyled = true
		option:SetFont("NxBody")
		option:SetTextInset(yscale(12), 0)
		option.PerformLayout = layoutMenuOption
		option:ApplySchemeSettings()
		option:InvalidateLayout(true)
	end

	function nxui.StyleMenu(menu)
		menu:SetSkin("NxUI")
		menu.Paint = function(panel, w, h) derma.SkinHook("Paint", "Menu", panel, w, h) end
		menu:SetMaxHeight(math.min(yscale(360), ScrH() - LargeMargin * 2))
		fixscrollbar(menu)

		for _, option in ipairs(menu:GetCanvas():GetChildren()) do
			-- Native AddSubMenu sets ParentMenu but does not call SetMenu on its option.
			if option.GetMenu and (option:GetMenu() == menu or option.ParentMenu == menu and IsValid(option.SubMenuArrow)) then
				styleMenuOption(option)
			end
		end

		menu:InvalidateLayout(true)
	end

	local origDerma = DermaMenu
	local DermaMenu = function(...)
		local x = origDerma(...)

		nxui.StyleMenu(x)

		x.AddOption = function(...)
			local ret = DMenu.AddOption(...)

			styleMenuOption(ret)

			return ret
		end

		x.Open = function(self, ...)
			if #self:GetCanvas():GetChildren() > 0 then
				return DMenu.Open(self, ...)
			else
				self:Remove()
				surface.PlaySound("player/suit_denydevice.wav")
			end
		end

		return x
	end
	FixedDermaMenu = DermaMenu
	style.dermaMenu = DermaMenu
end

