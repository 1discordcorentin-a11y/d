-- oink.industries
-- lua source: lua/nxshop/cats/subs.lua
if SERVER then
	AddCSLuaFile()
	return
end


local PANEL = {}

function PANEL:Init()
	self.list = self:Add("DListLayout")
	self.list:Dock(FILL)

	self.VBar:SetHideButtons(true)
	self.VBar:SetWide(yscale(10) + SmallMargin)
end

function PANEL:addItem(data)
	if data.noSell and not nxshop.hasItem(data.class) then
		return
	end

	local item = self.list:Add("ShopItem")
	item:SetTall(yscale(64) + MediumMargin * 2)
	item.icon:SetWide(yscale(64))
	item:DockMargin(0, 0, 0, SmallMargin)
	item:SetItem(data)
end

function PANEL:Refresh()
	
end

derma.DefineControl("nxshop.cat.subs", "", PANEL, "DScrollPanel")
