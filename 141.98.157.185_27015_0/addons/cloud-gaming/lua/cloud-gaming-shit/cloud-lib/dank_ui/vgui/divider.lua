-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/divider.lua
local PANEL = {}

function PANEL:Init()
	self.color = DankUI.TextColor
	self:SetAlpha(200)
	self:SetTall(2.5)
end

function PANEL:Paint(w, h)
	draw.RoundedBox(0, 0, 0, w, h, self.color)
end

function PANEL:SetColor(col)
	self.color = col
end

function PANEL:PerformLayout()
	self:SetSize(self:GetParent():GetWide() - (self.x * 2), 2.5)
end
vgui.Register("dank_ui.divider", PANEL, "Panel")
