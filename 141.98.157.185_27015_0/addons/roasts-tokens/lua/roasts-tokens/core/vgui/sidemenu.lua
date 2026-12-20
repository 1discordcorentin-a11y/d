-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/sidemenu.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.options = vgui.Create("dank_ui.scroll", self)
	self.options:SetPadding(-1)
	self.pages = {}
	self.RemoveOnDraw = false
end

function PANEL:SetLastPage(title)
	self.lastPage = title
end

function PANEL:OnNewPage(page)
	--overwrite
end

function PANEL:CreateButton(title, page)
	local button = vgui.Create("DButton", self.options)
	button:SetHeight(35)
	button:SetSkin("material_dark")
	button.NoSelectBox = true
	button:SetText(title)
	button.DoClick = function()
		page:FadeIn()
		self.CurrentButton.Selected = false
		self.CurrentPage:SetVisible(false)
		page:SetVisible(true)
		if self.RemoveOnDraw then
			for k, v in pairs(self.CurrentPage:GetChildren()) do
				if IsValid(v) then v:Remove() end
			end
		end
		if self.RemoveOnDraw || !self.pages[title].drawn && self.pages[title].func then
			self.pages[title].func(page)
			self.pages[title].drawn = true
		end
		self.CurrentPage = page
		self.CurrentButton = button
		button.Selected = true
		self:OnNewPage(title)
	end
	return button
end

function PANEL:AddButton(title, doClick, style)
	local button = vgui.Create("DButton", self.options)
	button:SetHeight(30)
	button:SetText(title)
	button:SetSkin("material_dark")
	if style then
		button.Style = style
	end
	button.DoClick = doClick
	self.options:AddItem(button)
end

function PANEL:AddPage(title, page, func)
	page:SetParent(self)
	local w = math.Clamp(ScrW() * 0.1, 100, 150)
	page:SetPos(w - 1, 0)
	page:SetSize(self:GetWide() - (w - 1), self:GetTall())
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
		if func then
			func(page)
		end
		self.pages[title] = {func=func, drawn=true}
	else
		page:SetVisible(false)
		self.pages[title] = {func=func, drawn=false}
	end
	self.options:AddItem(tab)
end

function PANEL:AddDivider(name)
	local divider = vgui.Create("DLabel", self.options)
	divider:SetHeight(30)
	divider:SetText(name)
	divider:SetFont("dank_ui.small")
	divider:SetContentAlignment(5)
	self.options:AddItem(divider)
end

function PANEL:PerformLayout()
	self.options:SetSize(math.Clamp(ScrW() * 0.1, 100, 150), self:GetTall())
end
vgui.Register("token.menu", PANEL, "Panel")
