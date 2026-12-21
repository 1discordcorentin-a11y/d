-- oink.industries
-- lua source: lua/nxshop/sh_items.lua
nxshop.Items = {}
nxshop.Categories = {}
nxshop.CategoriesOrdered = {}

function nxshop.createItem(class, tab)
	tab.class = class
	tab.cur = tab.cur or nxshop.catalogCurrency

	tab._title = tab._title or tab.title

	-- good god, maybe make a meta index?
	if tab._title:Left(1) == "#" then
		local vals = tab._title:sub(2):Split("|")
		local key = table.remove(vals, 1)

		if nxshop.l[key] then
			tab.title = nxshop.l[key]:format(unpack(vals))
		end
	end

	if tab.availableSince then
		tab.new = os.time() - ShortDateToTime(tab.availableSince) <= 7 * 24 * 60 * 60
	end

	local olditem = nxshop.Items[class]
	nxshop.Items[class] = tab

	local cattab = nxshop.Categories[tab.category]
	if istable(cattab) then
		if olditem and olditem.cat_id then
			tab.cat_id = olditem.cat_id
			cattab.items[olditem.cat_id] = tab
		else
			tab.cat_id = table.insert(cattab.items, tab)
		end

		cattab.new = cattab.new or tab.new
	end

	if tab.category ~= "subscriptions" and (tab.cur ~= "darkrp" or tab.category == "hats") and tab.usePriceOf ~= "_free" then
		tab.giftable = true
	end

	if SERVER and tab.model and not nxshop.hidenxshop then
		util.PrecacheModel(tab.model)
	end

	if SERVER and tab.icon then
		resource.AddFile("materials/" .. tab.icon)
	end
end

function nxshop.defineCategory(class, title, pnl, outside, showFn)
	local data = {
		class = class,
		title = title,
		icon = "icon16/tick.png",
		pnl = pnl,
		items = {},
		outside = outside,
		showFn = showFn,
	}

	nxshop.Categories[class] = data
	table.insert(nxshop.CategoriesOrdered, data)
end

include("categories.lua")
include("items.lua")
-- gamemode will not be ready to receive our hook, let's wait for gamemode to load
hook.Add("PostGamemodeLoaded", "NxShopInitialized", function()
	hook.Run("ShopInitialized")
end)

function nxshop.NiceTime( seconds )
	if seconds == nil or seconds < 0 then return "0" .. nxshop.l.seconds end

	if seconds < 60 then
		local t = math.floor(seconds)
		return t .. nxshop.l.seconds
	end

	if seconds < 60 * 60 then
		local t = math.floor(seconds / 60)
		return t .. nxshop.l.minutes
	end

	if seconds < 60 * 60 * 24 then
		local t = math.floor(seconds / (60 * 60))
		return t .. nxshop.l.hours
	end

	--if seconds < 60 * 60 * 24 * 7 then
		local t = math.Round(seconds / (60 * 60 * 24))
		return t .. nxshop.l.days
	--end

	--[[
	if seconds < 60 * 60 * 24 * 7 * 52 then
		local t = math.floor(seconds / (60 * 60 * 24 * 7))
		return t .. " нд"
	end

	local t = math.floor(seconds / (60 * 60 * 24 * 7 * 52))
	return t .. " л"
	]]
end

function nxshop.formatDecimal(n)
	return n%1 > 0 and ("%.02f"):format(n) or tostring(n)
end

