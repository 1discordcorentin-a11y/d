-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/deposit.lua
local PANEL = {}

local cBackground = Color(36, 8, 0)
local cBase = Color(255, 182, 43)
local cHover = Color(174, 125, 35)

local mIcon = WebMaterial("mcases/plus.png")

local iIconSize

function PANEL:Init()
	iIconSize = math.Round(BATTLEPASS.ScreenScale(17))

	self:SetText("")

	self.BackgroundColor = Color(cBase.r, cBase.g, cBase.b)
	self.IconColor = Color(cBackground.r, cBackground.g, cBackground.b)
end

function PANEL:Paint(iWide, iTall)
	local bIsHovered = self:IsHovered()
	local bIsDown = self:IsDown()

	if bIsDown then
		self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cBackground)
	elseif bIsHovered then
		self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cHover)
	else
		self.BackgroundColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.BackgroundColor, cBase)
	end

	self.IconColor = BATTLEPASS.LerpColor(FrameTime() * 10, self.IconColor, bIsDown and cBase or cBackground)

	surface.SetDrawColor(self.BackgroundColor)
	surface.DrawRect(0, 0, iWide, iTall)

	surface.SetDrawColor(self.IconColor)
	surface.SetMaterial(mIcon)
	surface.DrawTexturedRect(
		(iWide / 2) - (iIconSize / 2),
		(iTall / 2) - (iIconSize / 2),
		iIconSize, iIconSize
	)
end

function PANEL:DoClick()
	IGS.WIN.Deposit()
end

vgui.Register("mCases_Deposit", PANEL, "DButton")
