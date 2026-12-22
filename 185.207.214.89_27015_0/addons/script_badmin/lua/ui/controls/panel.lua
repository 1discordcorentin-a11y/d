-- oink.industries
-- lua source: addons/script_badmin/lua/ui/controls/panel.lua
--[[
addons/badmin_1/lua/ui/controls/panel.lua
--]]
local PANEL = {}

Derma_Hook(PANEL, 'Paint', 'Paint', 'Panel')

function PANEL:DockToFrame()
	local p = self:GetParent()
	local x, y = p:GetDockPos()
	self:SetPos(x, y)
	self:SetSize(p:GetWide() - 10, p:GetTall() - (y + 5))
end

vgui.Register('ui_panel', PANEL, 'Panel')


