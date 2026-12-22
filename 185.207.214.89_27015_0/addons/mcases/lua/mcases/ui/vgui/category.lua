-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/category.lua
local PANEL = {}

AccessorFunc(PANEL, "m_bSelected", "Selected", FORCE_BOOL)

function PANEL:Init()
	self:SetSelected(true)
end

function PANEL:PerformLayout()
	local iX, iY = self:GetPos()

	self.PosX = iX
	self.PosY = iY
end

vgui.Register("mCases_Category", PANEL, "mCases_Button")
