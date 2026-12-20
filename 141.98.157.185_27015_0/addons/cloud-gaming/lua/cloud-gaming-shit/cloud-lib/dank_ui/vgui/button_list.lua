-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/button_list.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.buttons = {}
	self.scroll = vgui.Create("dank_ui.scroll", self)
	self.scroll:SetPadding(-1)
	self.height = 40
end

function PANEL:SetButtonHeight(height)
	self.height = height
	self:PerformLayout()
end

function PANEL:AddButton(func)
	local btn = func(self.scroll)
	btn:SetSize(self:GetWide(), self.height)
	btn:SetPos(0, #self.buttons * self.height)
	self.scroll:AddItem(btn)
end

function PANEL:PerformLayout(w, h)
	self.scroll:SetSize(w, h)
	for k, v in pairs(self.buttons) do
		btn:SetSize(self:GetWide(), self.height)
		btn:SetPos(0, #self.buttons * self.height)
	end
end
vgui.Register("dank_ui.button_list", PANEL, "DPanel")
