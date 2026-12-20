-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_shop.lua
local function categoriseShopItems()
	local shop_items = {}
	for k, v in pairs(CGA.ShopItems) do
		if v.category then
			if !shop_items[v.category] then
				shop_items[v.category] = {}
			end
			shop_items[v.category][k] =  v
		else
			if !shop_items["Misc"] then
				shop_items["Misc"] = {}
			end
			shop_items["Misc"][k] = v
		end
	end
	return shop_items
end

local function OpenShop()
	local points = net.ReadUInt(20)
	local total_time_od = net.ReadUInt(20)
	local itemss = net.ReadTable()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(800, 550)
	fr:SetTitle("Staff Shop" .. " - " .. points .. " points")
	fr:Center()

	local cat_list = vgui.Create("dank_ui.categorylist", fr)
	cat_list:SetSize(fr:GetWide(), fr:GetTall() - 30)
	cat_list:SetPos(0, 30)

	for cat_name, cat_items in SortedPairs(categoriseShopItems()) do
		local true_name = cat_name
		local category_disabled = false
		if string.StartsWith(cat_name, "_") then
			true_name = string.sub(cat_name, 2) .. " (Collapsed by default)"
			category_disabled = true
		end
		local cat = cat_list:Add(true_name)
		cat:SetSize(cat_list:GetWide(), 200)
		cat:SetHeaderHeight(30)
		if category_disabled then cat:SetExpanded(false) end

		local items = vgui.Create("DIconLayout", cat)
		items:SetSize(cat:GetSize())
		items:SetSpaceY(-1)
		items:SetSpaceX(-1)
		for k, v in SortedPairs(cat_items) do
			local pnl = items:Add("DPanel")
			pnl:SetSize(v.unlock and items:GetWide() or items:GetWide() / 2, 64)
			if !category_disabled then pnl:SetCursor("hand") end
			if category_disabled then pnl:SetAlpha(10 / 100 * 255) end
			pnl.OnMousePressed = function()
				if itemss[k] or category_disabled then return end
				if v.unlock then return end
				local confirm = vgui.Create("dank_ui.confirm")
				confirm:SetQuestion("Are you sure you want to buy " .. v.name .. " for " .. v.price .. " points?")
				confirm.OnYes = function()
					RunConsoleCommand("_buy_staff_item", k)
					confirm:Remove()
					fr:Close()
				end
			end
			local iconPanel = vgui.Create("DPanel", pnl)
			iconPanel:SetSize(64, 64)
			iconPanel:SetPos(0, 0)
			iconPanel.Paint = function(self, w, h)
				draw.Gradient(self, cat_list, w - 2, h - 2, Color(30, 30, 30, 200), 0.2, "top", itemss[k] && Color(30, 200, 30, 200) or Color(50, 50, 50, 220) , 1, 1)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawLine(w - 1, 0, w - 1, h)
			end
			local mdl = vgui.Create("DModelPanel", iconPanel)
			mdl:SetModel(v.model)
			mdl:SetSize(64, 64)
			mdl:SetCamPos(Vector(v.zoom and v.zoom * 50 or 50, 50, 30))
			mdl:SetLookAt(Vector(0, 0, 0))
			mdl:SetFOV(15)
			if v.skin then
				mdl.Entity:SetSkin(v.skin)
			end
			if v.unlock then
				local headpos = mdl.Entity:GetBonePosition(mdl.Entity:LookupBone("ValveBiped.Bip01_Head1"))
				mdl:SetLookAt(headpos)
				mdl:SetCamPos(headpos-Vector(-100, 0, 0))
				mdl:SetAnimSpeed(2)
				function mdl:LayoutEntity(ent)
					ent:SetPlaybackRate(self:GetAnimSpeed())
					ent:FrameAdvance()
				end
			end
			local name = DankUI.CreateLabel(pnl, v.name, "dank_ui.20")
			name:SetPos(mdl.x + mdl:GetWide() + 5, (pnl:GetTall() / 2 - name:GetTall() / 2) - name:GetTall() / 2)
			if v.unlock then
				local hours_to_unlock = DankUI.CreateLabel(pnl, v.unlock .. " hours (Progress: " .. (math.Round(total_time_od / 60, 2)) .. ")", "dank_ui.20")
				hours_to_unlock:SetPos(name.x, name.y + name:GetTall())
				local progress = math.Clamp(total_time_od / (v.unlock * 60), 0, 1)
				function pnl:PaintOver(w, h)
					surface.SetDrawColor(Color(30, 200, 30, 200))
					surface.DrawRect(0, h - 4, w * progress, 4)
				end
				if progress >= 1 then
					local equip = vgui.Create("DButton", pnl)
					equip:SetSize(100, pnl:GetTall() - 20)
					equip:SetPos(pnl:GetWide() - equip:GetWide() - 20, pnl:GetTall() / 2 - equip:GetTall() / 2)
					equip:SetText(itemss[k] and "Unequip" or "Equip")
					equip:SetFont("dank_ui.20")
					equip:SetTextColor(Color(255, 255, 255))

					equip.DoClick = function()
						RunConsoleCommand("_equip_staff_item", k)
						fr:Close()
					end
				end
			else
				local price = DankUI.CreateLabel(pnl, v.price .. "P", "dank_ui.20")
				price:SetPos(name.x, name.y + name:GetTall())
			end
		end
		cat:SetContents(items)
	end
end
net.Receive("CGA.Shop", OpenShop)
