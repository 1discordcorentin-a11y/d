-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/confirmation.lua
local PANEL = {}

function PANEL:Init()
	self.startTime = SysTime()
	self:SetSkin("dank_ui")
	self:MakePopup()
	self.Question = vgui.Create("DLabel", self)
	self.Question:SetFont("dank_ui.small")
	self.Question:SetWrap(true)
	self.Question:SetAutoStretchVertical(true)
	self._questionText = ""
	self.Yes = vgui.Create("DButton", self)
	self.Yes.DoClick = function()
		self:OnYes()	
	end
	self.Yes:SetText("Yes")
	self.No = vgui.Create("DButton", self)
	self.No:SetText("No")
	self.No.DoClick = function()
		self:Remove()
	end
end

function PANEL:Paint(w, h)
	Derma_DrawBackgroundBlur(self, self.startTime)
	surface.SetDrawColor(Color(45,45,45,255))
	surface.DrawRect(0, 0, w, h)
	surface.SetDrawColor(Color(10, 10, 10, 150))
	surface.DrawOutlinedRect(0, 0, w, h)
end

function PANEL:OnFocusChanged(gained)
	if !gained then
		self:Remove()
	end
end

function PANEL:OnYes()
	-- overwrite
end

function PANEL:SetQuestion(question)
	self._questionText = question or ""
	self.Question:SetText(self._questionText)
	self:InvalidateLayout(true)
end

function PANEL:PerformLayout()
	local padding = 10
	local button_height = 25
	local max_width = 420
	local min_height = 80

	self.Question:SetWide(max_width - padding * 2)
	self.Question:SizeToContentsY()

	local question_height = math.max(self.Question:GetTall(), 16)
	local panel_width = max_width
	local panel_height = padding + question_height + padding + button_height

	self:SetSize(panel_width, math.max(min_height, panel_height))
	self:Center()

	self.Question:SetPos(padding, padding)

	self.Yes:SetSize(self:GetWide() / 2, button_height)
	self.Yes:SetPos(0, self:GetTall() - button_height)
	self.No:SetSize(self:GetWide() / 2 + 1, button_height)
	self.No:SetPos(self.Yes:GetWide() - 1, self:GetTall() - button_height)
end
vgui.Register("dank_ui.confirm", PANEL, "Panel")
