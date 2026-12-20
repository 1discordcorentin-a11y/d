-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/items_panel.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.Scroll = vgui.Create("dank_ui.scroll", self)
	self.Scroll:HideScrollbar(false)
	self.Scroll:SetPadding(-1)
	self.ItemsList = vgui.Create("DIconLayout", self.Scroll)
	self.ItemsList:SetSpaceX(-1)
	self.ItemsList:SetSpaceY(-1)
	self.Scroll:AddItem(self.ItemsList)
	self.ItemsPerRow = 3
	self.ColorOnPrice = false
	self.DrawPrice = true
	self.NonManageable = false
	self.Title = vgui.Create("DLabel", self)
	self.Title:SetFont("dank_ui.small")
	self.Title:SetText("")
	self.Items = {}
	self.ItemPanels = {}

	if !IsValid(self.Tip) then
		self.Tip = vgui.Create("DPanel")
		self.Tip:SetSize(300, 120)
		self.Tip:SetSkin("material_dark")
		self.Tip:SetVisible(false)
		self.Tip:SetDrawOnTop(true)
	end
end

function PANEL:OnRemove()
	if IsValid(self.Tip) then
		self.Tip:Remove()
	end
end

function PANEL:DrawNothingPanel()
	local nothing = self.ItemsList:Add("DPanel")
	nothing:SetSize(self.ItemWidth, self.ItemHeight)
	local nothingLabel = vgui.Create("DLabel", nothing)
	nothingLabel:SetText("Nothing")
	nothingLabel:SetFont("dank_ui.large")
	nothingLabel:SizeToContents()
	nothingLabel:Dock(FILL)
	nothingLabel:SetContentAlignment(5)
	nothingLabel:SetCursor("hand")
	nothingLabel:SetMouseInputEnabled(true)
	nothingLabel.DoClick = function()
		self:OnItemPressed()
	end
end

function PANEL:SetItemsPerRow(int)
	self.ItemsPerRow = int
end

function PANEL:SetTitle(newTitle)
	self.Title:SetText(newTitle)
end

function PANEL:SetDrawPrice(bool)
	self.DrawPrice = bool
end

function PANEL:SetNonManageable(bool)
	self.NonManageable = bool
end

function PANEL:SetItemHeight(int)
	self.ItemHeight = int
end

function PANEL:DrawItemPanel(item)
	local mdl = self.ItemsList:Add("tokens_itempanel")
	mdl:SetDrawPrice(self.DrawPrice)

	// we only show amounts on the inventory panel
	local amount = self.ShouldShowAmounts && LocalPlayer():GetItemAmount(item:GetID())
	mdl:SetItem(item, amount)

	if self.ShouldShowOptions then
		mdl:ShowOptions()
	end

	if self.ShouldShowOwnedBadge then
		mdl:ShowOwnedBadge()
	end

	mdl:SetTip(self.Tip)
	mdl:SetSize(self.ItemWidth, self.ItemHeight)
	if (item.IsPermaWep) then
		mdl:SetBackgroundColor(Tokens.WepIsEquipped(item:GetSwep()) and Color(40, 80, 40) or Color(80, 40, 40))
	end
	if self.ColorOnPrice then
		local color = Color(147, 112, 219)
		if self.GetColorFunc then
			color = self.GetColorFunc(item:GetID())
		end
		mdl:SetBackgroundColor(color)
	end
	mdl.OnMousePressed = function()
		self:OnItemPressed(item:GetID())
		if !self.DisablePreview and self.Preview then
			self.Preview:UpdateItems(item, mdl, self.Items)
		end
	end
	mdl.index = table.insert(self.Items, mdl)

	self.ItemPanels[item:GetID()] = mdl
end

function PANEL:ShowOptions()
	self.ShouldShowOptions = true
end

function PANEL:ShowOwnedBadge()
	self.ShouldShowOwnedBadge = true
end

function PANEL:SetPreview(preview)
	self.Preview = preview
end

function PANEL:OnItemPressed(itemID)
	-- overwrite
end

function PANEL:SetColorBasedOnPrice(bool)
	self.ColorOnPrice = bool	
end

function PANEL:AddItems(items)
	self.ItemWidth = (self:GetWide() / self.ItemsPerRow)
	if !self.ItemHeight then
		self.ItemHeight = self.ItemWidth
	end
	self.NumberOfItems = table.Count(items)
	if self.SortFunc then
		for _, item in self.SortFunc(items) do
			self:DrawItemPanel(item)
		end
	else
		for _, item in SortedPairsByMemberValue(items, "Price") do
			self:DrawItemPanel(item)
		end
	end
end

function PANEL:ResetItems(items)
	self.ItemsList:Clear()
	self:AddItems(items)
end

function PANEL:ShowAmounts()
	self.ShouldShowAmounts = true
end

function PANEL:PerformLayout()
	for k, v in pairs(self.Items) do
		v:SetHeight(self.ItemHeight)
	end
	self.Title:SizeToContents()
	self.Title:SetPos(self:GetWide() / 2 - self.Title:GetWide() / 2, 5)
	self.Scroll:SetSize(self:GetWide() - 2, (self:GetTall() - (self.Title:GetTall() + self.Title.y + 5)))
	self.Scroll:SetPos(1, 28)
	self.ItemsList:SetSize(self.Scroll:GetWide(), self.Scroll:GetTall())
	self.Scroll:HideScrollbar(false)
end
vgui.Register("tokens_items_panel", PANEL, "Panel")
