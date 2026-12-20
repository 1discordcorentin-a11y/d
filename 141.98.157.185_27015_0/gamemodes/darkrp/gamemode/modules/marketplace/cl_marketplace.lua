-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/marketplace/cl_marketplace.lua
local menu, scroll

local items_test = {
	{
		low = 100,
		class = 'cocaine'
	},
	{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
	{
		low = 120,
		class = 'm9k_rpg7'
	},
	{
		low = 120,
		class = 'm9k_rpg7'
	},
	{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
		{
		low = 120,
		class = 'm9k_rpg7'
	},
}

local average_translations = {
	[1] = "7 Days",
	[2] = "14 Days",
	[3] = "30 Days",
	[4] = "60 Days",
	[5] = "90 Days"
}

local data = {
	['high'] = 100,
	['low'] = 50,
	['averages'] = {
		[1] = 75,
		[2] = 80,
		[3] = 90,
		[4] = 85,
		[5] = 60
	},
	['sales'] = {
		100,
		90,
		200,
		150,
		90,
		105,
		120
	},
	['quanties'] = {
		[90] = 10,
		[100] = 5,
		[200] = 2,
		[150] = 3,
		[105] = 8,
	}
}

local grey2 = Color(55, 55, 55, 110)
local dev_count = 0
local function DrawModel(model, rarity, mdl_bg, size)
	local mdl = vgui.Create("DModelPanel", mdl_bg)
	mdl:SetSize(size - 10, size - 10)
	mdl:SetPos(5, 5)
	mdl:SetModel(model)
	local min, max = mdl.Entity:GetRenderBounds()
	mdl:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
	mdl:SetLookAt( ( min + max ) / 2 )
	mdl_bg.dev_count = dev_count 
	dev_count = dev_count + 1

	local _, start_parent_y = 0, 191

	local color = Inventory.RarityColors[rarity] || Tokens.Cases.Colors[rarity] || Inventory.RarityColors[0]
	mdl_bg.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)

		if IsValid(menu) then
			local x, y = mdl_bg:LocalToScreen(0, 0)

			local space = (menu.y + menu:GetTall()) - (30 + 10) // price_bg height + margin
			local end_y = y + mdl_bg:GetTall()

			if end_y <= space && y >= menu.y then
				draw.BottomGradient(mdl_bg, mdl_bg:GetParent():GetParent(), w, h, color)
			end
		else 
			draw.BottomGradient(mdl_bg, mdl_bg:GetParent():GetParent(), w, h, color)
		end
	end
	return mdl
end

local DrawItems

local bar_color = Color(37, 37, 37, 255)
local bar_outline_color = Color(10, 10, 10, 100)
local line_color = Color(255, 255, 255, 50)
local off_white = Color(255, 255, 255, 200)

local function ItemView(frame, item, class)
	local bg = vgui.Create("DPanel", frame)
	bg:SetSize(frame:GetWide() - 40, frame:GetTall() - 40)
	bg:SetPos(20, 20)
	// Inventory.ClassToName(class)

	local highlight = vgui.Create("DPanel", bg)
	highlight:SetSize(bg:GetWide(), 40)
	highlight:SetPos(0, 0)

	local title = DankUI.CreateLabel(highlight, name, "dank_ui.medium")
	title:Center()

	local back = vgui.Create("DButton", highlight)
	back:SetSize(50, highlight:GetTall())
	back:SetPos(0, 0)
	back:SetText("<-")
	back.DoClick = function()
		bg:Remove()
		DrawItems(frame)
	end

	local size = bg:GetWide() * 0.25
	local mdl_bg = vgui.Create("DPanel", bg)
	mdl_bg:SetSize(size, size)
	mdl_bg:SetPos(10, highlight:GetTall() + 10)


	local mdl = DrawModel(model, rarity, mdl_bg, size)

	local stats_bg = vgui.Create("DPanel", bg)
	stats_bg:SetSize(bg:GetWide() * 0.75 - 30, bg:GetTall() - 60)
	stats_bg:SetPos(bg:GetWide() * 0.25 + 20, highlight:GetTall() + 10)

	local graph_bg = vgui.Create("DPanel", stats_bg)
	graph_bg:SetSize(stats_bg:GetWide(), stats_bg:GetTall() * 0.6)

	local title = DankUI.CreateLabel(graph_bg, "Recent Sales", "dank_ui.medium")
	title:SetPos(graph_bg:GetWide() / 2 - title:GetWide() / 2, 5)

	local graph = vgui.Create("DPanel", graph_bg)
	graph:SetSize(graph_bg:GetWide() - 40, graph_bg:GetTall() - 100)
	graph:SetPos(20, 80)

	graph.Paint = function(s, w, h)
		local bar_w = (w / #data.sales) - 6
		local max = math.max(unpack(data.sales))
		local min = math.min(unpack(data.sales))

		-- Pseudo minimum is set to 0 for visual range
		local pseudo_min = 0
		local range = max - pseudo_min
		local step = range / 5
		local step_h = h / 5

		-- Define minimum height threshold
		local min_height = 20 -- Ensures minimum height for visibility

		for i = 1, #data.sales do
			local normalized_value = (data.sales[i] - pseudo_min) / range -- Normalized based on pseudo_min
			local bar_h = math.floor(normalized_value * (h - min_height) + min_height) -- Floor to ensure pixel consistency
			local x, y, bar_w, bar_h = 35 + math.floor(bar_w * (i - 1)), h - bar_h, math.ceil(bar_w), bar_h
			draw.RoundedBox(0, x, y, bar_w + 1, bar_h, bar_color)
			surface.SetDrawColor(bar_outline_color)
			surface.DrawOutlinedRect(x, y, bar_w + 1, bar_h)
		end

		for i = 1, 5 do
			local y = math.floor(step_h * i)
			draw.SimpleText(math.Round(max - (step * i)), "dank_ui.small", 5, y - 10, off_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(line_color)
			surface.DrawLine(0, y, w, y)
		end
	end

	local action_bg = vgui.Create("DPanel", stats_bg)
	action_bg:SetSize(stats_bg:GetWide(), stats_bg:GetTall() * 0.4)
	action_bg:SetPos(0, stats_bg:GetTall() * 0.6)

	local buy = vgui.Create("DButton", action_bg)
	buy:SetSize(action_bg:GetWide() * 0.5 - 20, 50)
	buy:SetPos(10, 10)
	buy:SetText("Buy")

	local quantities_bg = vgui.Create("dank_ui.scroll", action_bg)
	quantities_bg:SetSize(buy:GetWide(), action_bg:GetTall() - buy:GetTall() - 20)
	quantities_bg:SetPos(buy.x, buy.y + buy:GetTall() + 40)

	local lbl = DankUI.CreateLabel(action_bg, "Quantity", "dank_ui.small")
	lbl:SetPos(quantities_bg:GetWide() - lbl:GetWide() + 5, quantities_bg.y - lbl:GetTall() - 5)

	local price = DankUI.CreateLabel(action_bg, "Price", "dank_ui.small")
	price:SetPos(quantities_bg.x, quantities_bg.y - price:GetTall() - 5)

	for k, v in pairs(data.quanties) do
		local quantity = vgui.Create("DPanel", quantities_bg)
		quantity:SetSize(quantities_bg:GetWide(), 30)

		local title = DankUI.CreateLabel(quantity, DarkRP.formatMoney(k), "dank_ui.small")
		title:SetPos(5, quantity:GetTall() / 2 - title:GetTall() / 2)

		local price = DankUI.CreateLabel(quantity, v, "dank_ui.small")
		price:SetPos(quantity:GetWide() - price:GetWide() - 5, quantity:GetTall() / 2 - price:GetTall() / 2)

		quantities_bg:AddItem(quantity)
	end

	local sell = vgui.Create("DButton", action_bg)
	sell:SetSize(buy:GetSize())
	sell:SetPos(buy:GetWide() + 20, 10)
	sell:SetText("Sell")

	local info_bg = vgui.Create("DPanel", bg)
	info_bg:SetSize(mdl_bg:GetWide(), bg:GetTall() - (mdl_bg:GetTall() + highlight:GetTall() + 30))
	info_bg:SetPos(mdl_bg.x, mdl_bg.y + mdl_bg:GetTall() + 10)

	local scroll = vgui.Create("dank_ui.scroll", info_bg)
	scroll:SetSize(info_bg:GetWide(), info_bg:GetTall())
	scroll:SetPos(0, 0)

	local averages = vgui.Create("DPanel", scroll)
	averages:SetSize(info_bg:GetWide(), 30)

	local title = DankUI.CreateLabel(averages, "> Averages", "dank_ui.small")
	title:SetPos(5, 5)

	scroll:AddItem(averages)

	for timeframe, average in SortedPairs(data['averages']) do
		local avg = vgui.Create("DPanel", scroll)
		avg:SetSize(info_bg:GetWide(), 30)

		local title = DankUI.CreateLabel(avg, average_translations[timeframe], "dank_ui.small")
		title:SetPos(5, 5)

		local price = DankUI.CreateLabel(avg, DarkRP.formatMoney(average), "dank_ui.small")
		price:SetPos(avg:GetWide() - price:GetWide() - 5, 5)

		scroll:AddItem(avg)
	end

	local averages = vgui.Create("DPanel", scroll)
	averages:SetSize(info_bg:GetWide(), 30)

	local title = DankUI.CreateLabel(averages, "> Prices", "dank_ui.small")
	title:SetPos(5, 5)

	scroll:AddItem(averages)

	local high = vgui.Create("DPanel", scroll)
	high:SetSize(info_bg:GetWide(), 30)

	local title = DankUI.CreateLabel(high, "High Price", "dank_ui.small")
	title:SetPos(5, 5)

	local price = DankUI.CreateLabel(high, DarkRP.formatMoney(data['high']), "dank_ui.small")
	price:SetPos(high:GetWide() - price:GetWide() - 5, 5)

	scroll:AddItem(high)

	local low = vgui.Create("DPanel", scroll)
	low:SetSize(info_bg:GetWide(), 30)
	
	local title = DankUI.CreateLabel(low, "Low Price", "dank_ui.small")
	title:SetPos(5, 5)

	local price = DankUI.CreateLabel(low, DarkRP.formatMoney(data['low']), "dank_ui.small")
	price:SetPos(low:GetWide() - price:GetWide() - 5, 5)

	scroll:AddItem(low)
end

local min_width = 200

local tabs = {}
local function AddTab(menu, name, func)
    local panel = vgui.Create("DPanel", menu)
	panel:SetSkin("material_dark")
	menu:AddPage(name, panel)
    func(panel)
	tabs[name] = {panel, func}
end

function Marketplace.SellItemMenu(item_type, item_id, model, item_name, rarity, slot)
	local frame = vgui.Create("dank_ui.frame")

	local size = ScrW() * 0.25

	frame:SetSize(size, ScrH() * 0.7)
	frame:SetTitle("List Item")
	frame:Center()

	local lbl = DankUI.CreateLabel(frame, item_name, "dank_ui.medium")
	lbl:SetPos(frame:GetWide() / 2 - lbl:GetWide() / 2, 40)

	local bg = vgui.Create("DPanel", frame)
	bg:SetSize(size, size)
	bg:SetPos(frame:GetWide() / 2 - size / 2, lbl.y + lbl:GetTall() + 10)

	local class, skin_data
	if item_type == Marketplace.TOKEN_ITEM then
		local item_data = Tokens.GetItem(item_id)
		if item_data.IsWeaponSkin || item_data.HasWeaponSkin then
			class, skin_data = Tokens.Skins.GetData(item_id)
		end
	end

	local mdl = DrawModel(model, rarity, bg, size)
	mdl.LayoutEntity = function(s, ent)
		if skin_data then
			SH_EASYSKINS.ApplySkinToModel(ent, skin_data.material, ent, false, class, skin_data.whitelist)
		end

		ent:SetAngles( Angle( 0, RealTime() * 10 % 360, 0 ) )
	end

	local price_label = DankUI.CreateLabel(frame, "Price:", "dank_ui.small")
	price_label:SetPos(frame:GetWide() / 2 - price_label:GetWide() / 2, bg.y + bg:GetTall() + 10)

	local fee_label = DankUI.CreateLabel(frame, "Listing Fee: "..DarkRP.formatMoney(0), "dank_ui.small")

	local price_entry = vgui.Create("DTextEntry", frame)
	price_entry:SetSize(frame:GetWide() - 20, 30)
	price_entry:SetPos(frame:GetWide() / 2 - price_entry:GetWide() / 2, price_label.y + price_label:GetTall() + 10)
	price_entry:SetNumeric(true)
	price_entry:SetUpdateOnType(true)
	price_entry:SetPlaceholderText("Enter price...")
	price_entry.OnValueChange = function(self)
		local val = tonumber(self:GetValue()) or 0
		price_label:SetText("Price: "..DarkRP.formatMoney(val))
		price_label:SizeToContents()
		price_label:SetPos(frame:GetWide() / 2 - price_label:GetWide() / 2, bg.y + bg:GetTall() + 10)

		local fee = math.ceil(val * Marketplace.ListingFeePercent)
		fee_label:SetText("Listing Fee: "..DarkRP.formatMoney(fee))
		fee_label:SizeToContents()
		fee_label:SetPos(frame:GetWide() / 2 - fee_label:GetWide() / 2, price_entry.y + price_entry:GetTall() + 10)
	end

	fee_label:SetPos(frame:GetWide() / 2 - fee_label:GetWide() / 2, price_entry.y + price_entry:GetTall() + 10)

	local sell_button = vgui.Create("DButton", frame)
	sell_button:SetSize(frame:GetWide() - 20, 50)
	sell_button:SetPos(frame:GetWide() / 2 - sell_button:GetWide() / 2, fee_label.y + fee_label:GetTall() + 10)
	sell_button:SetText("Sell Item")
	sell_button.DoClick = function()
		local price = tonumber(price_entry:GetValue()) or 0
		if price < Marketplace.MinPrice then
			DarkRP.NotifyWithID("The minimum price for listing an item is "..DarkRP.formatMoney(Marketplace.MinPrice)..".")
			return
		end

		if price > Marketplace.MaxPrice then
			DarkRP.NotifyWithID("The maximum price for listing an item is "..DarkRP.formatMoney(Marketplace.MaxPrice)..".")
			return
		end

		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you would like to list " .. item_name .. " \nfor " .. DarkRP.formatMoney(price) .. "?")
		confirm.OnYes = function()
			net.Start("Marketplace.Sell")
				net.WriteUInt(item_type, 2)
				net.WriteUInt(price_entry:GetValue(), 30)
				if item_type == Marketplace.INVENTORY_ITEM then
					net.WriteUInt(slot, 6)
				elseif item_type == Marketplace.TOKEN_ITEM then
					net.WriteString(item_id)
				end
			net.SendToServer()
			confirm:Remove()
			frame:Close()
		end
	end

	frame:SetTall(sell_button.y + sell_button:GetTall() + 10)
end

local tip
local page = 1
local page_label
local selected_category = "All Categories"

function DrawItems(frame, items, searchb)
	if !IsValid(tip) then
		tip = vgui.Create("DPanel")
		tip:SetSize(300, 120)
		tip:SetSkin("material_dark")
		tip:SetVisible(false)
		tip:SetDrawOnTop(true)
	end

	if searchb then
		local search_bar = vgui.Create("DTextEntry", frame)
		search_bar:SetSize(frame:GetWide() / 2 - 15, 30)
		search_bar:SetPos(10, 40)
		search_bar:SetPlaceholderText("Search by item or steamid...")

		local search_button = vgui.Create("DButton", frame)
		search_button:SetSize(100, 30)
		search_button:SetPos(search_bar.x + search_bar:GetWide() + 10, 40)
		search_button:SetText("Search")
		search_button.DoClick = function()
			net.Start("Marketplace.Search")
				net.WriteString(search_bar:GetValue())
				net.WriteString(selected_category)
			net.SendToServer()
		end

		selected_category = "All Categories"

		local pagination_bg = vgui.Create("DPanel", frame)
		pagination_bg:SetSize(frame:GetWide(), 30)
		pagination_bg:SetPos(0, frame:GetTall() - pagination_bg:GetTall())

		local back = vgui.Create("DButton", pagination_bg)
		back:SetSize(80, pagination_bg:GetTall())
		back:SetPos(0, 0)
		back:SetText("Previous")
		back.DoClick = function()
			if page > 1 then
				net.Start("Marketplace.Menu")
					net.WriteUInt(page - 1, 7)
					net.WriteString(selected_category)
				net.SendToServer()
			end
		end

		page_label = DankUI.CreateLabel(pagination_bg, "Page " .. page, "dank_ui.small")
		page_label:SetPos(pagination_bg:GetWide() / 2 - page_label:GetWide() / 2, pagination_bg:GetTall() / 2 - page_label:GetTall() / 2)

		local next = vgui.Create("DButton", pagination_bg)
		next:SetSize(80, pagination_bg:GetTall())
		next:SetPos(pagination_bg:GetWide() - next:GetWide(), 0)
		next:SetText("Next")
		next.DoClick = function()
			net.Start("Marketplace.Menu")
				net.WriteUInt(page + 1, 7)
				net.WriteString(selected_category)
			net.SendToServer()
		end
	else
		local lbl = DankUI.CreateLabel(frame, "To sell items visit your inventory/token store and right click.", "dank_ui.medium")
		lbl:SetPos(frame:GetWide() / 2 - lbl:GetWide() / 2, 45)
	end

	scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetSize(frame:GetWide() - 10, frame:GetTall() - 120)
	scroll:SetPos(10, 80)

	local layout = vgui.Create("DIconLayout", scroll)
	layout:SetSize(scroll:GetWide(), scroll:GetTall())
	layout:SetSpaceX(10)
	layout:SetSpaceY(10)
	scroll:AddItem(layout)

	function layout:AddItem(k, v)
		local name, rarity, model, description
		local class, skin_data

		-- Don't show your own items in buying menu
		-- if searchb and v.seller_steamid == LocalPlayer():SteamID64() then return end

		if v.item_type == Marketplace.TOKEN_ITEM then
			local item_data = Tokens.GetItem(v.item_id)
			name = item_data:GetName()
			local token_rarity = item_data.Rating && DynaWep.GetCaseRarityFromRating(item_data.Rating) or "blue"
			rarity = Inventory.TokenRarityToID[token_rarity]
			model = item_data:GetModel()
			description = item_data.Description || "No description available."
			-- description = description .. "\n\nSold by: " .. v.seller_steamid

			if item_data.IsWeaponSkin || item_data.HasWeaponSkin then
				class, skin_data = Tokens.Skins.GetData(v.item_id)
			end
		else
			local base_item = Inventory.GetItem(v.entity) || Inventory.GetItemByClass(v.item_id)
			local item_data = table.Copy(base_item)
			v.class = v.item_id
			item_data:ParseData(v)
			name = Inventory.GetWeaponName(v.item_id) || item_data.Name
			rarity = item_data:GetRarity()
			model = item_data.Model
			description = item_data.Description || "No description available."
			-- description = item_data.Description .. "\n\nSold by: " .. v.seller_steamid
		end

		local item = layout:Add("DPanel")
		local function OnPress()
			local derma_menu = DermaMenu()
			if v.seller_steamid == LocalPlayer():SteamID64() && !searchb then
				derma_menu:AddOption("Remove Listing", function()
					item:Remove()
					net.Start("Marketplace.Unlist")
						net.WriteUInt(v.id, 32)
					net.SendToServer()
				end)
			end
			if (searchb || Cloud.DevMode) then
				derma_menu:AddOption("Buy Item", function()
					if LocalPlayer():canAfford(v.price) then
						local confirm = vgui.Create("dank_ui.confirm")
						confirm:SetQuestion("Are you sure you would like to purchase\n" .. name .. " for " .. DarkRP.formatMoney(v.price) .. "?")
						confirm.OnYes = function()
							net.Start("Marketplace.Buy")
								net.WriteUInt(v.id, 32)
							net.SendToServer()
							confirm:Remove()
							item:Remove()
						end
					end
				end)
			end
			derma_menu:Open()
			-- scroll:Remove()
			-- ItemView(frame, item_data, v.class)
		end
		local function MouseEnter()
			tip:SetVisible(true)

			if IsValid(tip.title) then tip.title:Remove() end
			tip.title = DankUI.CreateLabel(tip, "Description", "dank_ui.medium")
			tip.title:SetPos(tip:GetWide() / 2 - tip.title:GetWide() / 2, 5)
			if IsValid(tip.bait) then tip.bait:Remove() end

			local desc = DankUI.WordWrap("dank_ui.small", description, tip:GetWide() - 15)
			tip.bait = DankUI.CreateLabel(tip, table.concat(desc, "\n"), "dank_ui.small")
			tip.bait:SetPos(10, tip.title.y + tip.title:GetTall() + 5)

			local x, y = gui.MousePos()
			tip:SetPos(x, y - tip:GetTall())
			tip:SetHeight(tip.bait.y + tip.bait:GetTall() - 10)
		end

		local function OnExit()
			if IsValid(tip) then
				tip:SetVisible(false)
			end
		end

		local function OnMove()
			if IsValid(tip) then
				local x, y = gui.MousePos()
				tip:SetPos( x, y - tip:GetTall() )
			end
		end

		item.OnMousePressed = OnPress
		item.OnCursorEntered = MouseEnter
		item.OnCursorExited = OnExit
		item.OnCursorMoved = OnMove
		

		// Inventory.ClassToName(v.class)

		local num = math.Round(layout:GetWide() / 250)
		local size = (layout:GetWide() - (num * 10))  / num 
		item:SetSize(size, size)

		local title = DankUI.CreateLabel(item, name, "dank_ui.medium")
		title:SetPos(item:GetWide() / 2 - title:GetWide() / 2, 5)

		local mdl = DrawModel(model, rarity, item, size)

		local min, max = mdl.Entity:GetRenderBounds()
		mdl:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
		mdl:SetLookAt( ( min + max ) / 2 )
		mdl.OnMousePressed = OnPress
		mdl.OnCursorEntered = MouseEnter
		mdl.OnCursorExited = OnExit
		mdl.OnCursorMoved = OnMove
		mdl.LayoutEntity = function(s, ent)
			if skin_data then
				SH_EASYSKINS.ApplySkinToModel(ent, skin_data.material, ent, false, class, skin_data.whitelist)
			end

			ent:SetAngles( Angle( 0, RealTime() * 10 % 360, 0 ) )
		end

		local price_bg = vgui.Create("DPanel", item)
		price_bg:SetSize(item:GetWide(), 30)
		price_bg:SetPos(0, item:GetTall() - 30)

		local price = DankUI.CreateLabel(price_bg, DarkRP.formatMoney(v.price), "dank_ui.small")
		price:SetPos(5, 5)

		local amount = DankUI.CreateLabel(price_bg, "x"..(v.amount || 1) || "", "dank_ui.small")
		amount:SetPos(price_bg:GetWide() - amount:GetWide() - 5, 5)
	end

	for k, v in pairs(items) do
		layout:AddItem(k, v)
	end

	local category_buttons = {}
	local category_names = {"All Categories"}
	for _, category_name in ipairs(Marketplace.Categories) do
		table.insert(category_names, category_name)
	end
	local button_w = frame:GetWide() / #category_names
	for i, category_name in ipairs(category_names) do
		local btn = vgui.Create("DButton", frame)
		btn:SetSize(button_w, 30)
		btn:SetPos((i - 1) * button_w, 0)
		btn:SetText(category_name == "All Categories" and "All" or category_name)
		btn.Selected = i == 1
		btn.DoClick = function()
			for _, other in pairs(category_buttons) do
				other.Selected = other == btn
			end
			if searchb then
				selected_category = category_name
				net.Start("Marketplace.Menu")
					net.WriteUInt(1, 7)
					net.WriteString(category_name)
				net.SendToServer()
			else
				layout:Clear()
				for k, v in pairs(items) do
					if category_name == "All Categories" || Marketplace.GetCategory(v) == category_name then
						layout:AddItem(k, v)
					end
				end
			end
		end
		table.insert(category_buttons, btn)
	end

	return layout
end

net.Receive("Marketplace.Search", function(len, ply)
	local items = net.ReadTable()
	Marketplace.ItemsLayout:Clear()

	for k, v in pairs(items) do
		Marketplace.ItemsLayout:AddItem(k, v)
	end
end)

local LAST_PAGE = "Browse"
local function Menu(items, selling, page)
	if IsValid(menu) then
		Marketplace.ItemsLayout:Clear()

		for k, v in pairs(items) do
			Marketplace.ItemsLayout:AddItem(k, v)
		end

		page_label:SetText("Page " .. page)
		page_label:SetPos(page_label:GetParent():GetWide() / 2 - page_label:GetWide() / 2, page_label:GetParent():GetTall() / 2 - page_label:GetTall() / 2)
		return
	else
		page = 1
	end

	menu = vgui.Create("dank_ui.top_menu") // global top of file
	menu:SetTitle("Marketplace")
	menu:SetSize(ScrW() * 0.75, ScrH() * 0.85)
	menu:Center()
	if LAST_PAGE == "Admin" && !LocalPlayer():IsAdminPlus() then LAST_PAGE = "Browse" end
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(self, title)
		LAST_PAGE = title
	end
	AddTab(menu, "Browse", function(panel) Marketplace.ItemsLayout = DrawItems(panel, items, true) end)
	AddTab(menu, "Selling", function(panel) DrawItems(panel, selling, false) end)
	AddTab(menu, "Dupes", Marketplace.Dupes.DrawPage)
	if LocalPlayer():IsAdminPlus() then AddTab(menu, "Admin", Marketplace.Dupes.DrawAdminPage) end
end
Dev.Command("_mmenu", function() Menu() end)

net.Receive("Marketplace.Menu", function(len, ply)
	local items = net.ReadTable()
	local selling = net.ReadTable()
	page = net.ReadUInt(7)
	Menu(items, selling, page)
end)
