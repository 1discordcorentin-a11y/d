-- oink.industries
-- lua source: lua/nxshop/cats/hats.lua
if SERVER then
	AddCSLuaFile()
	return
end

local PANEL = {}

PANEL.Category = "clothing"

function PANEL:Init()
	self.pages = {}
	self.btns = {}

	local page = self:addPage("index")

	page.list = page:Add("DListLayout")
	page.list:Dock(TOP)

	if not nxshop.WearSlotsByCatOrdered[self.Category] then return end
	for _, str in pairs(nxshop.WearSlotsByCatOrdered[self.Category]) do
		local item = page.list:Add("ShopItem")
		self.btns[str] = item
		item:DockMargin(0, 0, 0, SmallMargin)
		item.title:SetText(nxshop.l.slot_names and nxshop.l.slot_names[str] or str)
		item.title:SizeToContents()
		item.DoClick = function()
			surface.PlaySound("nxserv/tap-resonant.wav")
			self:switchPage(str)
		end
		item.cnt1 = 0
		item.cnt2 = 0
		item.statusText:SetText("0/0")
		item.statusText:SizeToContents()
		item.statusText:SetVisible(true)
		item.icon:SetVisible(false)

		local page2 = self:addPage(str)

		local back = page2:Add("DButton")
		back:SetFont("DermaNotDefault")
		back:SetTall(yscale(40))
		back:SetText(nxshop.l.ui_back)
		back:Dock(TOP)
		back:DockMargin(0, 0, 0, SmallMargin)
		back.DoClick = function()
			nxshop.spawnedShop:SetPlayerActive()
			surface.PlaySound("nxserv/tap-resonant.wav")
			self:switchPage("index")
		end

		page2.scroll = page2:Add("DScrollPanel")
		page2.scroll.VBar:SetHideButtons(true)
		page2.scroll.VBar:SetWide(yscale(10) + SmallMargin)
		
		--page2.list = page2.scroll:Add("DListLayout")
		--page2.scroll:Dock(FILL)
		--page2.list:Dock(FILL)
		page2.scroll:Dock(FILL)
		page2.list = page2.scroll

		local i = page2.list:Add("ShopItem")
		i:Dock(TOP)
		i:DockMargin(0, 0, 0, SmallMargin)
		i.title:SetText(nxshop.l.unequip)
		i.item = {unequip = true, class = "unequip_" .. str, slot = str, title = nxshop.l.unequip, category = "hats", model = "models/alyx_gestures.mdl",}
		i:SetTall(yscale(64) + MediumMargin * 2)
		i.icon:SetWide(yscale(64))
		i.icon:SetImage"null"
	end

	self:switchPage("index")
end

function PANEL:Think()
end

function PANEL:addPage(name)
	local page = self:Add("Panel")

	--[[
	page.PerformLayout = function(s)
		s:SizeToChildren(false,true)
	end
	]]

	page:Dock(FILL)
	page:SetVisible(false)

	self.pages[name] = page

	--self:InvalidateChildren(true)
	--self:InvalidateLayout(true)

	return page
end

function PANEL:switchPage(name)
	for k, v in pairs(self.pages) do
		v:SetVisible(false)
	end

	local page = self.pages[name]
	page:SetVisible(true)

	self:InvalidateChildren(true)
	self:InvalidateLayout(true)
end

function PANEL:addItem(item)
	if item.noSell and not nxshop.hasItem(item.class) then
		return
	end

	if not self.pages[item.slot] then
		print(("No page for item %s in slot %s"):format(item.title, item.slot))
		return
	end

	local i = self.pages[item.slot].list:Add("ShopItem")
	i:Dock(TOP)
	i:DockMargin(0, 0, 0, SmallMargin)
	i:SetTall(yscale(64) + MediumMargin * 2)
	i:SetItem(item)
	i.icon:SetWide(yscale(64))

	local i2 = self.btns[item.slot]

	if nxshop.hasItem(item.class) then
		i2.cnt1 = i2.cnt1 + 1
	end
	i2.cnt2 = i2.cnt2 + 1
	i2.statusText:SetText(i2.cnt1 .. "/" .. i2.cnt2)
	i2.statusText:SizeToContents()
	i2.new = i2.new or item.new

	do return end

	if item.hidden and not LocalPlayer():IsSuperAdmin() then
		return
	end

	local i = self.listlayout:Add("ShopIconItem")
	i:SetItem(item)
end

function PANEL:doSort(a, b)
	return (a.rank or 0) > (b.rank or 0)
end

function PANEL:Refresh()
	
end

derma.DefineControl("nxshop.cat.hats", "", PANEL, "Panel")

local PANEL2 = table.Copy(PANEL)
PANEL2.Category = "weapons"
PANEL2.doSort = nil

derma.DefineControl("nxshop.cat.weps", "", PANEL2, "Panel")
