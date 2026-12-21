-- oink.industries
-- lua source: lua/nxui/list_view.lua
return function(style)
	local textColor = style.textColor
	local mutedColor = style.mutedColor
	local lineColor = style.lineColor
	local hoverBackground = style.hoverBackground

	local PANEL = {}

	function PANEL:Init()
		self:SetSkin("NxUI")
		self:SetHeaderHeight(yscale(32))
		self:SetDataHeight(yscale(32))
		self.rowViewport = self:Add("Panel")
		self.pnlCanvas:SetParent(self.rowViewport)
		self.rowViewport.OnMouseWheeled = function(_, delta) return self:OnMouseWheeled(delta) end
		fixscrollbar(self)
	end

	function PANEL:PerformLayout()
		DListView.PerformLayout(self)

		local headerHeight = self:GetHideHeaders() and 0 or self:GetHeaderHeight()
		local canvasY = IsValid(self.VBar) and self.VBar:GetOffset() or 0
		self.rowViewport:SetPos(0, headerHeight)
		self.rowViewport:SetSize(self:GetWide(), math.max(0, self:GetTall() - headerHeight))
		self.pnlCanvas:SetPos(0, canvasY)
	end

	function PANEL:AddColumn(...)
		local column = DListView.AddColumn(self, ...)
		column.Header:SetFont("NxBody")
		column.Header:SetTextColor(mutedColor)
		column.Header:SetContentAlignment(4)
		column.Header:SetTextInset(yscale(10), 0)
		column.Header.Paint = function(_, w, h)
			-- Each header clips its part of the table-wide, concentric top contour.
			draw.RoundedBoxEx(math.max(0, yscale(7) - 1), 1 - column:GetX(), 1,
				self:GetWide() - 2, h - 1, hoverBackground, true, true, false, false)
			surface.SetDrawColor(lineColor)
			surface.DrawRect(0, h - 1, w, 1)
		end
		return column
	end

	function PANEL:AddLine(...)
		local line = DListView.AddLine(self, ...)

		for _, column in ipairs(line.Columns) do
			if column:GetName() == "DListViewLabel" then
				column:SetFont("NxBody")
				column:SetTextColor(textColor)
				column:SetTextInset(yscale(10), 0)
			end
		end

		return line
	end

	derma.DefineControl("NxListView", "", PANEL, "DListView")
end

