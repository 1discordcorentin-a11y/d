-- oink.industries
-- lua source: lua/nxshop/cl_listmenu.lua
local PANEL = {}

function PANEL:Init()
	self:DockMargin(0, 0, MediumMargin, 0)
	self._items = {}

	for k, data in pairs(nxshop.CategoriesOrdered) do
		if data.showFn and not data.showFn(GAMEMODE_NAME) then
			continue
		end

		if data.pnl then
			local pnl = self:Add(data.pnl)
			pnl:Dock(FILL)
			local ret = self:AddSheet(data.class, pnl, data.icon)
			data.tab = ret.Tab
			ret.Tab.catclass = data.class

			local items = data.items

			if pnl.doSort then
				items = {}

				for i, v in ipairs(data.items) do
					if v.gamemode and v.gamemode ~= GAMEMODE_NAME then continue end
					if v.region and not table.iHasValue(v.region, server.region.shop) then continue end
					table.insert(items, v)
				end

				table.sort(items, function(a, b) return pnl:doSort(a, b) end)
			end

			for k, v in pairs(items) do
				if v.gamemode and v.gamemode ~= GAMEMODE_NAME then continue end
				if v.region and not table.iHasValue(v.region, server.region.shop) then continue end
				table.insert(self._items, 1, {pnl, v})
			end
		end
	end
end

function PANEL:Think()
	local cur = table.remove(self._items)

	if cur then
		cur[1]:addItem(cur[2])
	end
end

function PANEL:SetActiveTab(active)
	assert(active ~= nil, "active ~= nil")
	self.BaseClass.SetActiveTab(self, active)

	if active.catclass == "hats" then
		nxshop.spawnedShop:SetPlayerActive()
	elseif active.catclass == "subscriptions" and KARMA then
		nxshop.spawnedShop:InvalidateLayout(true)
		nxshop.spawnedShop:SetItem(nxshop.Items.terrortown_premium)
	end
end

function PANEL:Refresh()
end

derma.DefineControl("ShopListMenu", "", PANEL, "DPropertySheet")
