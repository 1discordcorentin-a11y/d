-- oink.industries
-- lua source: lua/nxui/generic_frame.lua
return function(style)
	local makeRoundedVertices = style.makeRoundedVertices
	local paintDivider = style.paintDivider

	surface.CreateFont("placeholderfont", {
		size = yscale(22),
		weight = 350,
		antialias = true,
		extended = true,
		font = "Roboto"})

	local PANEL = {}

	function PANEL:Init()
		self:SetSkin("NxUI")
		esc.RegisterPanel(self, function()
			CloseDermaMenus()
			local prevent = self:OnBackPress()

			if not prevent then
				self:Remove()
			end

			return true
		end)

		self.BackgroundColor = Color(18, 26, 33, 210)

		self:SetSizeClamped(math.max(640, yscale(800)), yscale(560))

		self:MakePopup()

		self:DockPadding(LargeMargin, LargeMargin, LargeMargin, LargeMargin)

		local header = self:Add("EditablePanel")
		self.Header = header
		header:Dock(TOP)
		header:SetZPos(-100)
		header:SetTall(yscale(48))
		header:DockMargin(0, 0, 0, LargeMargin)
		header:SetVisible(false)

		local backButtonDocking = self:Add("EditablePanel")
		self.backButtonDocking = backButtonDocking
		backButtonDocking:Dock(BOTTOM)
		backButtonDocking:DockMargin(0, MediumMargin, 0, 0)

		local backButton = backButtonDocking:Add("NxBackButton")
		self.BackButton = backButton
		backButtonDocking:SetTall(backButton:GetTall())
		backButtonDocking:SetWide(backButton:GetWide())
		backButtonDocking.PerformLayout = function(_, w, h)
			local top = math.floor((h - backButton:GetTall()) / 2)
			if backButtonDocking:GetParent() == self.Header then
				top = math.Clamp(top + yscale(1.5), 0, math.max(0, h - backButton:GetTall()))
			end

			backButton:SetPos(math.max(0, w - backButton:GetWide()), top)
		end
		backButton.DoClick = function()
			CloseDermaMenus()
			local prevent = self:OnBackPress()

			if not prevent then
				self:Remove()
			end
		end

		--LocalPlayer():EmitSound(("physics/glass/glass_sheet_step%d.wav"):format(math.random(1, 4)), 100, 24)
		--LocalPlayer():EmitSound(("physics/glass/glass_sheet_step%d.wav"):format(math.random(1, 4)), 100, 54)
	end

	function PANEL:SetSizeClamped(width, height)
		self:SetSize(math.min(width, math.max(1, ScrW() - LargeMargin * 2)),
			math.min(height, math.max(1, ScrH() - LargeMargin * 2)))
		self:Center()
	end

	function PANEL:SetLargeSize()
		surface.SetFont(_G.DarkRP and "nx_hud_compat_s" or "placeholderfont")
		local sideWidth = surface.GetTextSize("I AM THE GREATEST I AM THE GREATE")
			+ yscale(10) * 2 + LargeMargin * 2 + SmallMargin
		local width = ScrW() - sideWidth * 2

		if width > 1024 then
			self:SetSize(math.min(ScrW(), width), ScrH() - LargeMargin * 2)
			self:Center()
		else
			width = ScrW() - sideWidth
			self:SetSize(width, ScrH() - LargeMargin * 2)
			self:SetPos(ScrW() - width - SmallMargin, LargeMargin)
		end
	end

	function PANEL:SetContentSize(width, height)
		local left, top, right, bottom = self:GetDockPadding()

		if IsValid(self.Header) and self.Header:IsVisible() then
			local _, marginTop, _, marginBottom = self.Header:GetDockMargin()
			height = height + self.Header:GetTall() + marginTop + marginBottom

			if IsValid(self.Title) then
				surface.SetFont(self.Title:GetFont())
				local titleWidth = surface.GetTextSize(self.Title:GetText())

				if self.backButtonDocking:GetParent() == self.Header and self.backButtonDocking:IsVisible() then
					local marginLeft, _, marginRight = self.backButtonDocking:GetDockMargin()
					titleWidth = titleWidth + self.BackButton:GetWide() + marginLeft + marginRight
				end

				width = math.max(width, titleWidth)
			end
		end

		if IsValid(self.backButtonDocking) and self.backButtonDocking:GetParent() == self
			and self.backButtonDocking:IsVisible() then
			local _, marginTop, _, marginBottom = self.backButtonDocking:GetDockMargin()
			height = height + self.backButtonDocking:GetTall() + marginTop + marginBottom
			width = math.max(width, self.BackButton:GetWide())
		end

		if IsValid(self.sheet) and IsValid(self.sheet.tabScroller) and self.sheet.tabScroller:IsVisible() then
			local _, marginTop, _, marginBottom = self.sheet.tabScroller:GetDockMargin()
			height = height + self.sheet.tabScroller:GetTall() + marginTop + marginBottom
		end

		self:SetSizeClamped(width + left + right, height + top + bottom)
	end

	function PANEL:AddTitle(text, parent)
		local addTitle = vgui.GetControlTable("NxEditablePanel").AddTitle
		if parent or IsValid(self.Title) then return addTitle(self, text, parent) end

		self.Header:SetVisible(true)

		if self.backButtonDocking:GetParent() == self then
			self.backButtonDocking:SetParent(self.Header)
			self.backButtonDocking:Dock(RIGHT)
			self.backButtonDocking:SetTall(yscale(48))
			self.backButtonDocking:SetWide(self.BackButton:GetWide())
			self.backButtonDocking:DockMargin(MediumMargin, 0, 0, 0)
		end

		local title = addTitle(self, text, self.Header)
		self.Title = title
		title:Dock(FILL)
		title:DockMargin(0, 0, 0, 0)
		return title
	end

	function PANEL:OnBackPress()
		return false
	end

	-- local holidayBackground = server.newyear and Material("nxrp/deers.png")

	function PANEL:Paint(w, h)
		if self.roundedWidth ~= w or self.roundedHeight ~= h or not self.shadowVertices then
			local radius = math.min(6, math.floor(h / 4), math.floor(w / 4))
			self.roundedVertices = makeRoundedVertices(0, 0, w, h, radius)
			self.innerVertices = makeRoundedVertices(1, 1, w - 2, h - 2, math.max(0, radius - 1))
			self.shadowVertices = {}

			for layer = 1, 18 do
				local spread = yscale(32) * layer / 18
				self.shadowVertices[layer] = makeRoundedVertices(-spread, yscale(6) - spread,
					w + spread * 2, h + spread * 2, radius + spread)
			end

			self.roundedWidth = w
			self.roundedHeight = h
		end

		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilWriteMask(255)
		render.SetStencilTestMask(255)
		render.SetStencilReferenceValue(1)
		render.SetStencilCompareFunction(STENCIL_ALWAYS)
		render.SetStencilPassOperation(STENCIL_REPLACE)
		render.SetStencilFailOperation(STENCIL_KEEP)
		render.SetStencilZFailOperation(STENCIL_KEEP)
		render.OverrideColorWriteEnable(true, false)
		render.OverrideAlphaWriteEnable(true, false)
		draw.NoTexture()
		surface.SetDrawColor(color_white)
		surface.DrawPoly(self.roundedVertices)
		render.OverrideColorWriteEnable(false, false)
		render.OverrideAlphaWriteEnable(false, false)
		render.SetStencilPassOperation(STENCIL_KEEP)
		render.SetStencilCompareFunction(STENCIL_NOTEQUAL)

		-- Keep the heavy shadow outside the panel so it does not darken the glass.
		DisableClipping(true)

		for layer = 18, 1, -1 do
			surface.SetDrawColor(0, 2, 6, 3 + 10 * (1 - layer / 18) ^ 2)
			surface.DrawPoly(self.shadowVertices[layer])
		end

		self:GetSkin().tex.Shadow(-4, -2, w + 8, h + 10)
		DisableClipping(false)

		render.SetStencilCompareFunction(STENCIL_EQUAL)
		vgui.blurCopypaste(self, w, h)
		surface.SetDrawColor(self.BackgroundColor)
		surface.DrawRect(0, 0, w, h)

		if holidayBackground and not holidayBackground:IsError() then
			surface.SetDrawColor(255, 255, 255, 12)
			surface.SetMaterial(holidayBackground)

			for x = 0, math.ceil(w / 400) - 1 do
				for y = 0, math.ceil(h / 400) - 1 do
					surface.DrawTexturedRect(x * 400, y * 400, 400, 400)
				end
			end
		end

		render.SetStencilEnable(false)
		surface.SetDrawColor(0, 8, 18, 100)

		for vertexId, vertex in ipairs(self.innerVertices) do
			local nextVertex = self.innerVertices[vertexId % #self.innerVertices + 1]
			surface.DrawLine(vertex.x, vertex.y, nextVertex.x, nextVertex.y)
		end

		for vertexId, vertex in ipairs(self.roundedVertices) do
			local nextVertex = self.roundedVertices[vertexId % #self.roundedVertices + 1]
			local centerX = (vertex.x + nextVertex.x) / 2 / w
			local centerY = (vertex.y + nextVertex.y) / 2 / h
			-- Opposing cool highlights give the glass edge a refracted-light contour.
			local light = math.Clamp((1 - centerY) * .75 + (1 - centerX) * .25, 0, 1)
			local glint = math.max(0, 1 - math.abs(centerX - .78) * 5) * centerY
			surface.SetDrawColor(159 + light * 70, 194 + light * 43, 231 + light * 24,
				28 + light * 92 + glint * 62)
			surface.DrawLine(vertex.x, vertex.y, nextVertex.x, nextVertex.y)
		end

		if IsValid(self.Header) and self.Header:IsVisible() then
			local _, headerY = self.Header:GetPos()
			paintDivider(w, headerY + self.Header:GetTall() + MediumMargin)
		end

		if IsValid(self.sheet) and self.sheet.tabScroller:IsVisible() then
			local _, tabsY = self.sheet.tabScroller:LocalToScreen(0, self.sheet.tabScroller:GetTall())
			local _, frameY = self:LocalToScreen(0, 0)
			paintDivider(w, tabsY - frameY - 1)
		end
	end

	function PANEL:Close()
		self:Remove()
	end

	derma.DefineControl("NxGenericFrame", "", PANEL, "NxEditablePanel")
end

