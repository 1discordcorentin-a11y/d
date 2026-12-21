-- oink.industries
-- lua source: lua/nxui/menu_bar.lua
return function(style)
	local function layoutMenu(menu, w, h)
		DMenu.PerformLayout(menu, w, h)
		local height = 0
		for _, option in ipairs(menu:GetCanvas():GetChildren()) do
			if option:IsVisible() then
				option:SetPos(0, height)
				height = height + option:GetTall()
			end
		end
		height = math.min(height, menu:GetMaxHeight())
		menu:SetTall(height)
		DScrollPanel.PerformLayout(menu, menu:GetWide(), height)
	end

	local PANEL = {}

	function PANEL:Init()
		self:SetSkin("NxUI")
		self:SetPaintBackground(true)
		self:SetTall(yscale(32))
	end

	function PANEL:Paint(w, h)
		if self:GetPaintBackground() then style.paintSurface(self, w, h, style.menuBackground, style.lineColor) end
	end

	function PANEL:OnMenuOpen(label, menu) end

	function PANEL:AddMenu(label)
		local menu = FixedDermaMenu()
		menu.PerformLayout = layoutMenu
		menu:SetDeleteSelf(false)
		menu:SetDrawColumn(true)
		menu:Hide()
		self.Menus[label] = menu

		local button = self:Add("NxButton")
		button:SetText(label)
		button:Dock(LEFT)
		button:DockMargin(yscale(2), yscale(2), 0, yscale(2))
		button:SetIsMenu(true)
		button:SizeToContentsX(yscale(24))
		button.Paint = function(panel, w, h)
			local color = menu:IsVisible() and style.selectedBackground or panel:IsHovered() and style.hoverBackground
			if color then style.paintSurface(panel, w, h, color) end
		end
		button.DoClick = function()
			if menu:IsVisible() then menu:Hide() return end
			local opened = self:GetOpenMenu()
			if IsValid(opened) then opened:Hide() end
			if self:OnMenuOpen(label, menu) == false then return end
			nxui.StyleMenu(menu)
			local x, y = button:LocalToScreen(0, button:GetTall())
			menu:Open(x, y, false, button)
		end
		button.OnCursorEntered = function()
			local opened = self:GetOpenMenu()
			if not IsValid(opened) or opened == menu or not button:IsEnabled() then return end
			button:DoClick()
		end
		menu.menuButton = button
		return menu
	end

	function PANEL:Think()
		if not IsValid(self:GetOpenMenu()) then return end
		local parent = self
		while IsValid(parent) do
			if not parent:IsVisible() then
				for _, menu in pairs(self.Menus) do menu:Hide() end
				return
			end
			parent = parent:GetParent()
		end
	end

	derma.DefineControl("NxMenuBar", "NxRP menu bar", PANEL, "DMenuBar")
end

