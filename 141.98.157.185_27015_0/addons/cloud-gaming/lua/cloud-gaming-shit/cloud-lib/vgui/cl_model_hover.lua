-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/vgui/cl_model_hover.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.panel = vgui.Create("DPanel", self)
	self.mdl = vgui.Create("DModelPanel", self)
	self.ui = false
	self.overlay = vgui.Create("DPanel", self)
	self.overlay:SetVisible(false)
end

function PANEL:Think()
	local hovered = vgui.GetHoveredPanel()
	if self:IsOurChild(hovered) then
		if self.overlay:IsVisible() then return end
		self.overlay:SetVisible(true)
		self.ui = self:UIToDisplay(self:GetWide(), self:GetTall())
	else
		if !self.overlay:IsVisible() then return end
		self.overlay:SetVisible(false)
		if self.ui then
			for k, v in ipairs(self.ui) do
				v:Remove()
			end
		end
	end
end

function PANEL:SetModel(mdl)
	self.mdl:SetModel(mdl)
	local count = self.mdl.Entity:GetBoneCount()
	local boneNumber = count == 1 and 0 or count / 2
	if string.find(mdl, "player") != nil then
		boneNumber = 4
	end
	local pos = self.mdl.Entity:GetBonePosition(boneNumber) + Vector(0, 0, 0)
	self.mdl:SetLookAt(pos)
	self.mdl:SetCamPos(pos-Vector(-40, 40, -25))
	self.mdl:SetFOV(90)
end

function PANEL:SetModelSkin(index)
	self.mdl.Entity:SetSkin(index)
end

function PANEL:SetModelMaterial(material)
	self.mdl.Entity:SetMaterial(material)
end

function PANEL:UIToDisplay()
	return 
end

function PANEL:PerformLayout()
	self.mdl:SetSize(self:GetWide(), self:GetTall())
	self.panel:SetSize(self.mdl:GetWide(), self.mdl:GetTall())
	self.overlay:SetSize(self.mdl:GetWide(), self.mdl:GetTall())
end
vgui.Register("model_hover", PANEL, "Panel") 
