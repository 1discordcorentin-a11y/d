-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/label.lua
local PANEL = {}

local cBackground = Color(255, 63, 63)

local iDock

AccessorFunc(PANEL, "m_sText", "Text", FORCE_STRING)

function PANEL:Init()
	iDock = BATTLEPASS.ScreenScale(16)

	self:SetMouseInputEnabled(false)
end

function PANEL:PerformLayout(iWide, iTall)
	local sText = self:GetText()
	if not sText then
		return
	end

	do
		surface.SetFont("BATTLEPASS_Category_Label")

		local iTextWide, iTextTall = surface.GetTextSize(sText)
		iTextWide = iTextWide + iDock
		iTextTall = iTextTall + (iDock / 2)

		self:SetWide(iTextWide)
		self:SetTall(iTextTall)
	end

	local parent = self.Parent
	if IsValid(parent) then
		self:SetPos(parent.PosX + parent:GetWide() - iWide + (iDock / 2), parent.PosY - (self:GetTall() / 2) + (iDock / 2))
	end
end

function PANEL:Paint(iWide, iTall)
	surface.SetDrawColor(cBackground)
	surface.DrawRect(0, 0, iWide, iTall)

	local sText = self:GetText()
	if sText then
		draw.SimpleText(sText, "BATTLEPASS_Category_Label", iWide / 2, iTall / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("mCases_Label", PANEL, "EditablePanel")
