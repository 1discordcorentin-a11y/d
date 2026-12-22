-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/tooltip.lua
local PANEL = {}

function PANEL:Init()
	self:SetDrawOnTop(true)
	self.DeleteContentsOnClose = false

	self:SetText("")
	self:SetFont("BATTLEPASS_HUD_Quest")
	self:SetExpensiveShadow(1, color_black)
end

function PANEL:UpdateColours()
	return self:SetTextStyleColor(color_white)
end

function PANEL:PerformLayout()
	local iWide, iTall = self:GetContentSize()
	self:SetSize(iWide + 10, iTall + 10)
	self:SetContentAlignment(5)

	if self:GetText() == "" then
		self:SetVisible(false)
		return
	end

	self:SetVisible(true)
end

function PANEL:PositionTooltip()
	if not IsValid(self.TargetPanel) then
		self:Remove()
		return
	end

	self:PerformLayout()

	local iX, iY = input.GetCursorPos()
	local iWide, iTall = self:GetSize()

	self:SetPos(
		math.Clamp(iX - (iWide / 2),
		0,
		ScrW() - self:GetWide()) + 10,
		iY - iTall
	)
end

function PANEL:Paint()
	self:PositionTooltip()
end

function PANEL:OpenForPanel(pPanel)
	self.TargetPanel = pPanel
	self:PositionTooltip()

	self:SetVisible(false)

	timer.Simple(0.25, function()
		if (not IsValid(self)) or (not IsValid(pPanel)) then
			return
		end

		self:PositionTooltip()
		self:SetVisible(true)
	end)
end

function PANEL:Close()
	if (not self.DeleteContentsOnClose) and IsValid(self.Contents) then
		self.Contents:SetVisible(false)
		self.Contents:SetParent(nil)
	end

	self:Remove()
end

vgui.Register("mCases_Tooltip", PANEL, "DLabel")
