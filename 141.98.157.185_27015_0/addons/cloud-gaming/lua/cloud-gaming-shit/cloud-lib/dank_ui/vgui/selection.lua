-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/selection.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.optionsBG = vgui.Create("DPanel", self)
	self.options = vgui.Create("dank_ui.scroll", self.optionsBG)
	self.options:SetPadding(-1)
	self.current = nil
	self.optionHeight = 25
end

function PANEL:SetOptionHeight(height)
	self.optionHeight = height
end

local spacing = 20

function PANEL:SelectNewOption(option, value)
	if self.selected then self.selected:Remove() end
	self.current = option
	self.selected = vgui.Create("dank_ui.scroll", self)
	self.selected:SetSize(self:GetWide() * 0.6, self:GetTall())
	self.selected:SetPos(self.options.x + self.options:GetWide(), 0)
	self.selected:SetPadding(-1)
	self.name = DankUI.CreateLabel(self.selected, option:GetText(), "dank_ui.medium")
	self.selected:AddItem(self.name)
	self.name:SetContentAlignment(5)
	self:OnSelect(option)
end

function PANEL:OnSelect(option)
	-- overwrite
end

function PANEL:AddOptions(options, setTextFunc, sort, ...)
	local func = pairs
	if isfunction(sort) then func = sort end
	for k, v in func(options, ...) do
		local key, value = k, v
		local option = vgui.Create("DButton", self.options)
		option:SetHeight(self.optionHeight)
		self.options:AddItem(option)
		option.data = value
		if setTextFunc then
			setTextFunc(option, key, value)
		else
			option:SetText(value)
		end
		option.DoClick = function()
			self:SelectNewOption(option, value)
		end
	end
end

function PANEL:AddEndButton(button)
	self.optionsEndButton = button
	self.optionsEndButton:SetSize(self:GetWide() * 0.4, 30)
	self.optionsEndButton:SetPos(0, self:GetTall() - self.optionsEndButton:GetTall())
end

function PANEL:PerformLayout()
	self.optionsBG:SetSize(self:GetWide() * 0.4, self:GetTall())

	local amountToMinus = (self.optionsEndButton and self.optionsEndButton:GetTall() or 0) + 30
	self.options:SetSize(self.optionsBG:GetWide(), self:GetTall() - amountToMinus)
end
vgui.Register("dank_ui.selection", PANEL, "Panel")
