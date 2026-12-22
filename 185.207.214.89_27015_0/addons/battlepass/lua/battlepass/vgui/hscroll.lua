-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/hscroll.lua
local PANEL = {}

local SIZE_SCROLLBAR, SIZE_SHADOW

local MAT_GRAD_LEFT = Material("vgui/gradient-l")
local MAT_GRAD_RIGHT = Material("vgui/gradient-r")

local COLOR_BACKGROUND = Color(28, 24, 17)

function PANEL:Init()
	SIZE_SCROLLBAR = BATTLEPASS.ScreenScale(15)
	SIZE_SHADOW = BATTLEPASS.ScreenScale(128)

	self:SetMouseInputEnabled(true)

	self:SetPaintBackgroundEnabled(false)
	self:SetPaintBorderEnabled(false)
	self:SetPaintBackground(false)

	do
		local pnl = vgui.Create("EditablePanel", self)

		pnl:SetMouseInputEnabled(true)

		pnl.OnMousePressed = function(s, code)
			local parent = s:GetParent()
			if IsValid(parent) then
				parent:OnMousePressed(code)
			end
		end

		pnl.PerformLayout = function()
			self:PerformLayoutInternal()
			self:InvalidateParent()
		end

		self.CanvasPanel = pnl
	end

	do
		local pnl = vgui.Create("EditablePanel", self)
		pnl:SetWide(SIZE_SHADOW)

		pnl.Paint = function(s, w, h)
			surface.SetDrawColor(COLOR_BACKGROUND)
			surface.SetMaterial(MAT_GRAD_LEFT)
			surface.DrawTexturedRect(0, 0, w, h)
		end

		self.LeftShadow = pnl
	end

	do
		local pnl = vgui.Create("EditablePanel", self)
		pnl:SetWide(SIZE_SHADOW)

		pnl.Paint = function(s, w, h)
			surface.SetDrawColor(COLOR_BACKGROUND)
			surface.SetMaterial(MAT_GRAD_RIGHT)
			surface.DrawTexturedRect(0, 0, w, h)
		end

		self.RightShadow = pnl
	end

	do
		local bar = vgui.Create("BATTLEPASS_HorizontalScrollBar", self)
		bar:SetTall(SIZE_SCROLLBAR)
		bar:Dock(BOTTOM)

		self.ScrollBar = bar
	end
end

function PANEL:AddItem(item)
	item:SetParent(self.CanvasPanel)
end

function PANEL:OnChildAdded(child)
	self:AddItem(child)
end

function PANEL:SetScrollSpeed(scrollSpeed)
	self.ScrollBar.ScrollSpeed = math.Clamp(scrollSpeed, 0.1, 100)
end

function PANEL:GetScrollSpeed()
	return self.ScrollBar.ScrollSpeed
end

function PANEL:SizeToContents()
	self:SetSize(self.CanvasPanel:GetSize())
end

function PANEL:Rebuild()
	self.CanvasPanel:SizeToChildren(true, false)

	if self.m_bNoSizing and (self.CanvasPanel:GetWide() < self:GetWide()) then
		self.CanvasPanel:SetPos((self:GetWide() - self.CanvasPanel:GetWide()) / 2, 0)
	end
end

function PANEL:PerformLayoutInternal()
	local w, h, xOffset = self.CanvasPanel:GetWide(), self:GetTall(), 0

	self:Rebuild()

	self.ScrollBar:Setup(self:GetWide(), self.CanvasPanel:GetWide())
	xOffset = self.ScrollBar:GetOffset()

	if self.ScrollBar.Enabled then
		h = h - self.ScrollBar:GetTall()
	end

	self.CanvasPanel:SetPos(xOffset, 0)
	self.CanvasPanel:SetTall(h - 12)

	self:Rebuild()

	if w ~= self.CanvasPanel:GetWide() then
		self.ScrollBar:SetScroll(self.ScrollBar:GetScroll())
	end
end

function PANEL:OnScroll(offset)
	self.CanvasPanel:SetPos(offset, 0)
end

function PANEL:OnMouseWheeled(delta)
	return self.ScrollBar:OnMouseWheeled(delta)
end

function PANEL:PerformLayout(w, h)
	local scrollBar = self.ScrollBar
	local scroll = scrollBar:GetScroll()
	local canvasSize = scrollBar.CanvasSize

	local shadowLeft = self.LeftShadow
	if IsValid(shadowLeft) then
		shadowLeft:SetTall(h)
		shadowLeft:SetVisible(scroll > 0)
	end

	local shadowRight = self.RightShadow
	if IsValid(shadowRight) then
		shadowRight:SetX(w - SIZE_SHADOW)
		shadowRight:SetTall(h)
		shadowRight:SetVisible(scroll < canvasSize)
	end

	self:PerformLayoutInternal()
end

vgui.Register("BATTLEPASS_HorizontalScroll", PANEL, "DPanel")
