-- oink.industries
-- lua source: lua/nxshop/cats/cars.lua
if SERVER then
	AddCSLuaFile()
	return
end

local PANEL = {}

function PANEL:Init()
	self.listlayout = self:Add("DListLayout")
	self.listlayout:Dock(TOP)

	self.VBar:SetHideButtons(true)
	self.VBar:SetWide(yscale(10) + SmallMargin)
end

function PANEL:addItem(data)
	if data.cur ~= "darkrp" and nxshop.hidenxshop then
		return
	end

	local item = self.listlayout:Add("ShopItem")
	item:DockMargin(0, 0, 0, SmallMargin)
	item:SetItem(data)
	item:Refresh()
end

local function hack(a)
	return ("%s%s"):format(a.new and "!" or "", a.title)
end

function PANEL:doSort(a, b)
	return hack(a) < hack(b)
end

function PANEL:Refresh()
	
end

derma.DefineControl("nxshop.cat.cars", "", PANEL, "DScrollPanel")


