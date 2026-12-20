-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/searchable_list.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("material_dark")
	self.scroll = vgui.Create("dank_ui.scroll", self)
	self.entry = vgui.Create("DTextEntry", self)
	self.entry:SetUpdateOnType(true)
	self.entry.OnValueChange = function(s, val)
		self:UpdateItems(val)
	end
	self.items = {}
end

function PANEL:GetItemID(v)
	return (v.ID && v.ID:lower()) || (v.IDs && v.IDs[1]:lower()) || (v.GetText && v:GetText():lower()) || ""
end

function PANEL:MatchesID(id, text, v)
	if v.IDs then
		for k, v in pairs(v.IDs) do
			if string.StartWith(v:lower(), text:lower()) then
				return true
			end
		end
	else
		return string.StartWith(id, text:lower()) 	
	end
end

function PANEL:UpdateItems(text)
	local func = self.sort || SortedPairs
	if text == "" then
		for k, v in func(self.items, self.key, self.sort_desc) do
			v:SetParent(self)
			v:SetVisible(false)
		end
		for k, v in func(self.items, self.key, self.sort_desc) do
			self.scroll:AddItem(v)
			v:SetVisible(true)
		end
		return
	end
	for k, v in func(self.items, self.key) do
		if !IsValid(v) then continue end
		local is_match = text == "" || self:MatchesID(k, text, v)
		if !is_match && v:IsVisible() then
			v:SetParent(self)
			v:SetVisible(false)
		elseif is_match && !v:IsVisible() then
			self.scroll:AddItem(v)
			v:SetVisible(true)
		end
	end
end

function PANEL:Close()
	self:AlphaTo(0, 0.15, 0, function()
		self:Remove()
	end)
end

function PANEL:AddItems(items)
	for k, v in ipairs(items) do
		self:AddItem(v)
	end
end

function PANEL:AddColumns(columns)
	self.column_bg = vgui.Create("DPanel", self)
	self.column_bg:SetPos(0, 36)
	self.column_bg:SetSize(self:GetWide(), 20)
	self.columns = {}
	self.columns_by_name = {}
	local last_w
	local last_x = 0
	for k, v in ipairs(columns) do
		local w = self:GetWide() * v[2]
		local btn = vgui.Create("DButton", self)
		btn:SetSize(w, 20)
		btn:SetPos(k == 1 && 0 || last_x + (last_w || w), 36)
		last_w, last_x = w, btn.x
		btn:SetText(" " .. v[1])
		btn.DoClick = function()
			self.sort_desc = !self.sort_desc
			self.key = v[1]
			self.entry:SetValue("")
		end
		btn:SetFont("dank_ui.small")
		btn:SetContentAlignment(4)
		btn.Paint = function(s)
		end
		self.columns[k] = btn
		self.columns_by_name[v[1]] = btn
	end
	self:PerformLayout()
end

function PANEL:GetColumnCenterPos(column_name)
	local btn = self.columns_by_name[column_name]
	return btn.x + btn:GetWide() / 2
end

function PANEL:AddItem(item)
	item:SetParent(self.scroll)
	self.scroll:AddItem(item)
	self.items[self:GetItemID(item)] = item
end

function PANEL:PerformLayout()
	self.entry:SetSize(self:GetWide(), 30)
	local padding = (self.scroll.Padding || 0)
	self.scroll:SetSize(self:GetWide(), self:GetTall() - (self.entry:GetTall() + (self.columns && 20 || 0)) - (5 + padding))
	self.scroll:SetPos(0, self.entry.y + (self.entry:GetTall() + (self.columns && 20 || 0)) + padding)
	if self.column_bg then
		self.column_bg:SetPos(0, 36)
		self.column_bg:SetSize(self:GetWide(), 20)
	end
end
vgui.Register("dank_ui.searchable_list", PANEL, "Panel")
