-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/sidemenu.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.options = vgui.Create("dank_ui.scroll", self)
	self.options:SetPadding(-1)
	self.Pages = {}
end

function PANEL:SetLastPage(title)
	self.lastPage = title
end

function PANEL:OnNewPage(page)
	--overwrite
end

function PANEL:CreateButton(title, page)
	local button = vgui.Create("DButton", self.options)
	button:SetHeight(30)
	button:SetSkin("material_dark")
	button.NoSelectBox = true
	button:SetText(title)
	button.DoClick = function()
		page:FadeIn()
		self.CurrentButton.Selected = false
		self.CurrentPage:SetVisible(false)
		page:SetVisible(true)
		self.CurrentPage = page
		self.CurrentButton = button
		button.Selected = true
		self:OnNewPage(title)
	end
	return button
end

function PANEL:AddButton(title, doClick)
	local button = vgui.Create("DButton", self.options)
	button:SetHeight(30)
	button:SetText(title)
	button:SetSkin("material_dark")
	button.DoClick = doClick
	self.options:AddItem(button)
	table.insert(self.Pages, false)
end

function PANEL:AddPage(title, page)
	page:SetParent(self)
	page:SetPos(149, 0)
	page:SetSize(self:GetWide() - 149, self:GetTall())
	page.FadeOut = function()
		page:AlphaTo(0, 0.5, 0)
	end
	page.FadeIn = function()
		page:SetAlpha(0)
		page:AlphaTo(255, 0.5, 0)
	end
	local tab = self:CreateButton(title, page)
	if title == self.lastPage then
		self.lastPage = title
		self.CurrentPage = page 
		self.CurrentButton = tab 
		tab.Selected = true
		self.CurrentPage = page
	else
		page:SetVisible(false)
	end
	self.options:AddItem(tab)
	table.insert(self.Pages, page or false)
end

function PANEL:AddDivider(name)
	local divider = vgui.Create("DLabel", self.options)
	divider:SetHeight(30)
	divider:SetText(name)
	divider:SetFont("dank_ui.small")
	divider:SetContentAlignment(5)
	self.options:AddItem(divider)
	table.insert(self.Pages, false)
end

function PANEL:PerformLayout()
	self.options:SetSize(150, self:GetTall())
end
vgui.Register("dank_ui.menu", PANEL, "Panel")
