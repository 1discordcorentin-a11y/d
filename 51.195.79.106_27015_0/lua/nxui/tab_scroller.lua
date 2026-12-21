-- oink.industries
-- lua source: lua/nxui/tab_scroller.lua
return function(style)
	do -- NxTabScroller
		local PANEL = {}

		function PANEL:Init()
			self:SetSkin("NxUI")
			self:Dock(TOP)
			self:DockMargin(0, 0, 0, LargeMargin)
			self:SetTall(yscale(64))
		end

		function PANEL:PerformLayout(w, h)
			local cw = 0
			for k, v in pairs(self:GetChildren()) do
				cw = cw + v:GetWide()
			end

			self:DockPadding((w-cw)/2, 0, 0, 0)
		end

		function PANEL:AddTab(title, sheet, tab)
			local b = self:Add("NxTabScrollerButton")
			b.sheet = sheet
			b.tab = tab
			b:SetText(title)
			b:SizeToContents()

			return b
		end

		local sep_paint = function(_, w, h)
			surface.SetDrawColor(Color(255, 255, 255, 100))
			surface.DrawRect(4, 0, 1, h)
		end

		function PANEL:AddSeparator()
			local s = self:Add("Panel")
			s:Dock(LEFT)
			s:SetWide(9)
			s.Paint = sep_paint
		end

		derma.DefineControl("NxTabScroller", "", PANEL, "EditablePanel")
	end

	do -- NxTabScrollerButton
		local PANEL = {}

		function PANEL:Init()
			self:Dock(LEFT)
			self:SetFont("DermaNotLarge")
			self.grow = 0
		end

		local color_yello = Color(0xFD, 0xD8, 0x35)

		function nxui_NewTagSize()
			surface.SetFont("RobotoC16")
			local w, h = surface.GetTextSize("NEW!")

			return w + 8, h
		end

		function nxui_DrawNewTag(x, y, color)
			local w, h = nxui_NewTagSize()

			draw.RoundedBox(4, x, y, w, h, color)
			draw.RoundedBox(4, x + 1, y + 1, w - 2, h - 2, color_black)


			surface.SetTextColor(color)
			surface.SetTextPos(x + 4, y)
			surface.DrawText("NEW!")
		end

		function PANEL:Paint(w, h)
			if not self.sheet then return end

			local active = self.sheet:GetActiveTab() == self.tab

			if self.Hovered then
				surface.SetDrawColor(Color(255, 255, 255, 10))
				surface.DrawRect(0, 0, w, h)
			end

			self.grow = math.Clamp(self.grow + (active and FrameTime() or -FrameTime())*25, 0, 3)

			if math.Round(self.grow) > 0 then
				surface.SetDrawColor(color_white)
				surface.DrawRect(0, h - math.Round(self.grow), w, math.Round(self.grow))
			end

			if self.new then
				local ow, oh = nxui_NewTagSize()
				nxui_DrawNewTag(w - ow, 6, color_yello)
				surface.SetDrawColor(color_yello)
				surface.DrawRect(0, 0, w, 2)
			end
		end

		derma.DefineControl("NxTabScrollerButton", "", PANEL, "DButton")
	end
end

