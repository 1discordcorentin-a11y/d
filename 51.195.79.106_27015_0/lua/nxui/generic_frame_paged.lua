-- oink.industries
-- lua source: lua/nxui/generic_frame_paged.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local accentColor = style.accentColor
	local lineColor = style.lineColor
	local makeRoundedVertices = style.makeRoundedVertices

	local pagedPanel

	do -- NxGenericFramePaged
		local PANEL = {}

		function PANEL:Init()
			self.sheet = self:Add("DPropertySheet")
			self.sheet:Dock(FILL)
			self.sheet.Paint = function(s,w,h) --[[surface.SetDrawColor(Color(255, 0, 0)) surface.DrawOutlinedRect(0, 0, w, h)]] end
			self.sheet:SetPadding(0)
			self.sheet.tabScroller:SetVisible(false)
			self.sheet.tabScroller:DockMargin(0, 0, 0, 0)
			self.sheet.tabScroller:SetTall(0)
			self.sheet:DockPadding(0, 0, 0, 0)
			self.sheet:DockMargin(0, 0, 0, 0)
			self.sheet.GetPadding = function() return 0 end
			self.sheet.OnActiveTabChanged = function(_, _, tab)
				local pageTitle = tab:GetPanel().pageTitle
				if pageTitle and IsValid(self.Title) then self.Title:SetText(pageTitle) end
			end
		end

		local badgeColor = Color(43, 57, 75)
		local function layoutTab(self)
			self:SetTextInset(LargeMargin, -yscale(4))
			self:SetContentAlignment(4)
			surface.SetFont("NxTab")
			local width = surface.GetTextSize(self:GetText()) + LargeMargin * 2

			if self.Count ~= nil then
				surface.SetFont("NxBody")
				self.countWidth = surface.GetTextSize(tostring(self.Count)) + SmallMargin * 2
				width = width + self.countWidth + MediumMargin
			end

			self:SetSize(width, yscale(52))
			DLabel.ApplySchemeSettings(self)
		end

		local function setTabCount(self, count)
			self.Count = count
			self:InvalidateLayout(true)
			self:GetPropertySheet().tabScroller:InvalidateLayout(true)
		end

		local function updateTabColours(self)
			return self:SetTextStyleColor((self:IsActive() or self.Hovered) and textColor or mutedColor)
		end

		local function paintTab(self, w, h)
			local active = self:IsActive()
			local lineBottom = h - yscale(10)

			if self.backgroundWidth ~= w or self.backgroundHeight ~= h then
				local top = yscale(2)
				self.hoverVertices = makeRoundedVertices(0, top, w, lineBottom - top, yscale(7))
				self.lineVertices = {}
				self.backgroundWidth = w
				self.backgroundHeight = h
			end

			local hovered = self.Hovered or self:IsDown() or self:HasFocus()
			self.hoverColor.a = Lerp(1 - math.exp(-FrameTime() * 14), self.hoverColor.a,
				hovered and (self:IsDown() and 24 or 12) or 0)
			draw.NoTexture()
			surface.SetDrawColor(self.hoverColor)
			surface.DrawPoly(self.hoverVertices)

			self.grow = math.Clamp(self.grow + (active and FrameTime() or -FrameTime()) * yscale(25), 0, yscale(3))
			local lineHeight = math.Round(self.grow)

			if lineHeight > 0 then
				if not self.lineVertices[lineHeight] then
					local vertices = {}
					local lineTop = lineBottom - 1 - lineHeight
					local previous = self.hoverVertices[#self.hoverVertices]

					-- Clip the animated strip to the background's rounded lower corners.
					for _, vertex in ipairs(self.hoverVertices) do
						local inside = vertex.y >= lineTop
						local previousInside = previous.y >= lineTop

						if inside ~= previousInside then
							local fraction = (lineTop - previous.y) / (vertex.y - previous.y)
							table.insert(vertices, {x = Lerp(fraction, previous.x, vertex.x), y = lineTop})
						end

						if inside then table.insert(vertices, vertex) end
						previous = vertex
					end

					self.lineVertices[lineHeight] = vertices
				end

				surface.SetDrawColor(accentColor)
				surface.DrawPoly(self.lineVertices[lineHeight])
			end

			if self.Count ~= nil then
				local badgeHeight = yscale(24)
				local x = w - LargeMargin - self.countWidth
				local centerY = h / 2 - yscale(4)
				draw.RoundedBox(yscale(5), x, centerY - badgeHeight / 2, self.countWidth, badgeHeight, badgeColor)
				draw.SimpleText(tostring(self.Count), "NxBody", x + self.countWidth / 2, centerY,
					active and textColor or mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		function PANEL:NewSheet(name, class, count)
			local new = self.sheet:Add(class or "EditablePanel")
			new:Dock(FILL)
			new.tabizator = self.sheet

			local sheet = self.sheet:AddSheet(name, new)
			local button = vgui.GetControlTable("NxButton")
			sheet.Tab.OnDepressed = button.OnDepressed
			sheet.Tab.OnReleased = button.OnReleased

			sheet.Tab:SetFont("NxTab")
			sheet.Tab.grow = 0
			sheet.Tab.hoverColor = Color(255, 255, 255, 0)
			sheet.Tab.GetTabHeight = function() return yscale(52) end
			sheet.Tab.ApplySchemeSettings = layoutTab
			sheet.Tab.UpdateColours = updateTabColours
			sheet.Tab.SetCount = setTabCount
			sheet.Tab:SetCount(count)
			sheet.Tab.Paint = paintTab

			return new, sheet
		end

		function PANEL:OnBackPress()
			if IsValid(self.sheet:GetActiveTab()) and self.sheet:GetActiveTab():GetText() ~= "MainScreen" then
				return self.sheet:SwitchToName("MainScreen") -- found?
			end
		end

		function PANEL:EnableTabs()
			self.sheet.tabScroller:SetVisible(true)
			self.sheet.tabScroller:SetTall(yscale(52))
			self.sheet.tabScroller:SetOverlap(-MediumMargin)
			self.sheet.tabScroller:DockMargin(0, 0, 0, MediumMargin)
			self.sheet.tabScroller.Paint = function(s, w, h)
				if IsValid(self.Header) then return end

				surface.SetDrawColor(lineColor)
				surface.DrawLine(0, h - 1, w, h - 1)
			end

			--[[
			function self:OnBackPress()
				return false
			end
			]]
		end

		derma.DefineControl("NxGenericFramePaged", "", PANEL, "NxGenericFrame")
		pagedPanel = PANEL
	end

	do -- NxEditablePanelPaged
		local PANEL = table.Copy(pagedPanel)
		derma.DefineControl("NxEditablePanelPaged", "", PANEL, "NxEditablePanel")
	end
end

