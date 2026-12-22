-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/category.lua
local PANEL = {}

AccessorFunc(PANEL, "m_bSelected", "Selected", FORCE_BOOL)

local COLOR_BASE = Color(58, 43, 20)
local COLOR_HOVER = Color(105, 81, 38)
local COLOR_DOWN = Color(160, 112, 28)

function PANEL:Init()
	self:SetFont("BATTLEPASS_Category")

	self.Color = Color(COLOR_BASE.r, COLOR_BASE.g, COLOR_BASE.b)
	self.TextColor = Color(255, 255, 255)
end

function PANEL:PerformLayout()
	local x, y = self:GetPos()

	self.PosX = x
	self.PosY = y
end

function PANEL:Paint(w, h)
	local isHovered = self:IsHovered()
	local isSelected = self:IsDown() or self:GetSelected()

	do
		self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_BASE)

		if isHovered then
			self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_HOVER)
		end

		if isSelected then
			self.Color = BATTLEPASS.LerpColor(FrameTime() * 5, self.Color, COLOR_DOWN)
		end
	end

	self.TextColor = BATTLEPASS.LerpColor(FrameTime() * 5, self.TextColor, (isSelected or isHovered) and color_white or COLOR_DOWN)
	self:SetColor(self.TextColor)

	surface.SetDrawColor(self.Color)
	surface.DrawRect(0, 0, w, h)
end

vgui.Register("BATTLEPASS_Category", PANEL, "DButton")
