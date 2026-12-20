-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/frame.lua
local PANEL = {}

function PANEL:Init()
	self.btnMaxim:SetVisible(false)
	self.btnMinim:SetVisible(false)
	self.lblTitle:SetFont("dank_ui.small")
	self:SetSkin("material_dark")
	timer.Simple(0.2, function()
		if !self.NoPopUp then
			if IsValid(self) then
				self:MakePopup()
			end
		end
	end)
	self:SetDraggable(true)
	self:SetAlpha(0)
	self:AlphaTo(255, 0.25, 0)
end

function PANEL:Close()
	self:OnClose()
	self:AlphaTo(0, 0.25, 0, function()
		self:Remove()
	end)
end

function PANEL:PerformLayout()
	self:SetSize(self:GetWide(), self:GetTall())
	if IsValid(self.lblTitle) then
		self.lblTitle:SetFont("dank_ui.small")
		self.lblTitle:SetAutoStretchVertical(false)
		local titleW = math.max(40, self:GetWide() - 42)
		self.lblTitle:SetSize(titleW, 24)
		self.lblTitle:SetPos(8, 3)
	end
	self.btnClose:SetPos(self:GetWide() - 30, 0)
	self.btnClose:SetSize(30, 30)
end
vgui.Register("dank_ui.frame", PANEL, "DFrame")
