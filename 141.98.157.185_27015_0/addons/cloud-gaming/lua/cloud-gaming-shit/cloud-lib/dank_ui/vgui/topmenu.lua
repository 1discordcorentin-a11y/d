-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/topmenu.lua
local PANEL = {}

function PANEL:Init()
	self.btnMaxim:SetVisible(false)
	self.btnMinim:SetVisible(false)
	self:SetSkin("material_dark")
	self.options = {}
	self.pages = {}
	self.button_count = 3
	self:MakePopup()
	self.blur_amount = 6
	self:SetDraggable(true)
	self:SetAlpha(0)
	self:AlphaTo(255, 0.25, 0)
end

function PANEL:SetLastPage(title)
	self.lastPage = title
end

function PANEL:OnNewPage(page)
	--overwrite
end

function PANEL:SetGradientColor(color)
	self.gradient_color = color
	for k,v in pairs(self.options) do
		v.gradient_color = color
	end
end

function PANEL:PageClick(button, title, page)
	if isfunction(page) then
		local panel = vgui.Create("DPanel", self)
		panel:SetPos(0, 60)
		panel:SetSize(self:GetWide(), self:GetTall() - 60)
		page(panel)
		page = panel
	end

	for k, v in pairs(page:GetChildren()) do
		if IsValid(v) and v.AlphaTo then
			v:SetAlpha(0)
			v:AlphaTo(255, 0.5)
		end
	end
	self.CurrentButton.Selected = false
	self.CurrentPage:SetVisible(false)

	page:SetVisible(true)
	self.CurrentPage = page
	self.CurrentButton = button
	button.Selected = true
	self:OnNewPage(title)
end

function PANEL:CreateButton(title, doClick)
	local button = vgui.Create("DButton", self)
	button.gradient_color = self.gradient_color
	button.no_outline = true
	button:SetSize(100, 40)
	button:SetPos(100 * #self.options, 30)
	button:SetText(title)
	button.NoBackground = true
	button.DoClick = doClick
	button.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.05, 0.3, false, true, false, false, 8)
	end
	button.nav_button = true
	return button
end

function PANEL:AddExitButton()

end

local orange = Color(235, 140, 0, 100)

function PANEL:AddButton(title, do_click, style)
	local tab = self:CreateButton(title, do_click) 
	table.insert(self.options, tab)
	if style then
		tab.Style = function(self, w, h, col)
			DankUI.Element.MovingGradient(self, w, h, orange, 0.1, 0.125, false, true, false, false, 8)
		end
	end
end

function PANEL:AddDeferredPage(title, draw_func)
	local tab = self:CreateButton(title, function(s)
		self:PageClick(s, title, draw_func)
	end)

	if title == self.lastPage then
		local page = vgui.Create("DPanel", self)
		page:SetPos(0, 60)
		page:SetSize(self:GetWide(), self:GetTall() - 60)
		draw_func(page)

		self.lastPage = title
		self.CurrentPage = page 
		self.CurrentButton = tab 
		tab.Selected = true
		self.CurrentPage = page
		table.insert(self.pages, page)
	end

	table.insert(self.options, tab)
end

function PANEL:AddPage(title, page)
	page.blur_amount = 12
	page:SetParent(self)
	page:SetPos(0, 60)
	page:SetSize(self:GetWide(), self:GetTall() - 60)
	local tab = self:CreateButton(title, function(s)
		self:PageClick(s, title, page)
	end)
	if title == self.lastPage then
		self.lastPage = title
		self.CurrentPage = page 
		self.CurrentButton = tab 
		tab.Selected = true
		self.CurrentPage = page
	else
		page:SetVisible(false)
	end
	table.insert(self.options, tab)
	table.insert(self.pages, page)
end

function PANEL:PerformLayout()
	self:SetSize(self:GetWide(), self:GetTall())
	self.lblTitle:SizeToContents()
	self.lblTitle:SetPos(5, 5)
	self.btnClose:SetPos(self:GetWide() - 30, 0)
	self.btnClose:SetSize(30, 30)
	//local width = (self:GetWide() - 30)
	local button_w = self:GetWide() / #self.options
	local last_x = 0
	for k, v in pairs(self.options) do
		v:SetSize(button_w, 30)
		v:SetPos((k - 1) * button_w, 30)
		last_x = v.x + v:GetWide()
	end
end
vgui.Register("dank_ui.top_menu", PANEL, "dank_ui.frame")
