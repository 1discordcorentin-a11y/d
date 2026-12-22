-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/button.lua
local PANEL = {}

local cBase = Color(49, 26, 32)
local cHover = Color(144, 112, 48)
local cDown = Color(255, 182, 43)

AccessorFunc(PANEL, "m_cBaseColor", "BaseColor", FORCE_COLOR)
AccessorFunc(PANEL, "m_cHoverColor", "HoverColor", FORCE_COLOR)
AccessorFunc(PANEL, "m_cDownColor", "DownColor", FORCE_COLOR)

AccessorFunc(PANEL, "m_bSelected", "Selected", FORCE_BOOL)
AccessorFunc(PANEL, "m_bBlocked", "Blocked", FORCE_BOOL)

function PANEL:Init()
	self:SetFont("BATTLEPASS_Card_Pass")
	self:SetColor(cText)
	self:SetSelected(false)

	self.BackgroundColor = Color(cBase.r, cBase.g, cBase.b)
	self.TextColor = Color(cDown.r, cDown.g, cDown.b)
end

function PANEL:PerformLayout()
	local iX, iY = self:GetPos()

	self.PosX = iX
	self.PosY = iY
end

function PANEL:Paint(iWide, iTall)
	local bIsHovered = self:IsHovered()
	local bIsDown = self:IsDown()
	local bIsSelected = self:GetSelected()
	local bIsBlocked = self:GetBlocked()

	local cCustomBase = self:GetBaseColor() or cBase
	local cCustomHover = self:GetHoverColor() or cHover
	local cCustomDown = self:GetDownColor() or cDown

	if bIsSelected then
		if bIsDown and (not bIsBlocked) then
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomBase)
		elseif bIsHovered then
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomHover)
		else
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomDown)
		end

		self.TextColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.TextColor, (bIsDown and (not bIsBlocked)) and cCustomDown or cCustomBase)
	else
		if bIsDown and (not bIsBlocked) then
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomDown)
		elseif bIsHovered then
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomHover)
		else
			self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cCustomBase)
		end

		self.TextColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.TextColor, (bIsDown and (not bIsBlocked)) and cCustomBase or cCustomDown)
	end

	self:SetColor(self.TextColor)
	self:SetCursor(bIsBlocked and "no" or "hand")

	surface.SetDrawColor(self.BackgroundColor)
	surface.DrawRect(0, 0, iWide, iTall)
end

vgui.Register("mCases_Button", PANEL, "DButton")
