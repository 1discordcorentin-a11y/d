-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/cl_menu.lua
local function GetItemsForCategory(category)
	local items = {}
	for _, item in pairs(Tokens.CFG.AllItems) do
		if item:GetCategory() == category then
			-- if !Cloud.DevMode && item:ShouldHide() and category != "Inventory" then continue end
			if item:ShouldHide() and category != "Inventory" then continue end
			table.insert(items, item)
		end
	end
	return items
end

local function RemoveAllPages()
	if !Tokens.Menu.Pages then return end
	for k, v in pairs(Tokens.Menu.Pages) do
		if v then v:Remove() end
	end
end

function Tokens.AddMenuOption(name, panel, func)
	panel.m_bBackground = false
	Tokens.Menu:AddPage(name, panel, func)
end

function Tokens.AddMenuButton(name, do_click)
	Tokens.Menu:AddButton(name, do_click)
end

local nonPermanent = {
	["Inventory"] = "Inventory",
	["Temporary"] = "Temporary Items",
	["Money"] = "Money",
	["Events"] = "Global Events" 
}

local function AddShopPanel(items, pnl, name, preview)
	local shopPanel = vgui.Create("tokens_items_panel", pnl)
	shopPanel:SetSize(pnl:GetWide(), pnl:GetTall())
	if name == "Cards" then
		if ScrW() <= 1024 then
			shopPanel:SetItemsPerRow(2)
		elseif ScrW() <= 1280 then
			shopPanel:SetItemsPerRow(3)
		else
			shopPanel:SetItemsPerRow(4)
		end
		shopPanel:SetItemHeight(64)
	else
		if ScrW() <= 1024 then
			shopPanel:SetItemsPerRow(3)
		elseif ScrW() <= 1280 then
			shopPanel:SetItemsPerRow(4)
		else
			shopPanel:SetItemsPerRow(5)
		end
	end

	if name == "Inventory" then
		shopPanel:ShowAmounts()
		shopPanel:ShowOptions()
		Tokens.InventoryPanel = shopPanel
	end

	shopPanel:AddItems(items)
	shopPanel:SetPos(0, 0)
	shopPanel:SetPreview(preview)

	if nonPermanent[name] then
		shopPanel:SetTitle(nonPermanent[name])
	else
		shopPanel:SetTitle(name .. " [Permanent]")
	end
	return shopPanel
end

local function AddItemPage(name, items, preview)
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption(name, panel, function(panel)
		AddShopPanel(items, panel, name, preview)
	end)
end

local function BuyItem(item, pnl, price, rp_cash, cback)
	if Tokens.BuyPending then return end
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion("Are you sure you want to buy this item\nfor " .. price .. "?")
	confirm.OnYes = function()
		Tokens.BuyPending = true
		timer.Simple(1, function() Tokens.BuyPending = nil end)
		RunConsoleCommand("tokens_buy_item", item:GetID(), rp_cash and 1)
		if item:ShouldSave() then
			LocalPlayer():AddItem(item:GetID())
		end
		confirm:Remove()
		cback()
	end
end

local function SellItem(item, pnl, price, rp_cash, cback)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion("Are you sure you want to sell this item\nfor " .. price .. "?")
	confirm.OnYes = function()
		RunConsoleCommand("tokens_sell_item", item:GetID(), rp_cash and 1)
		LocalPlayer():RemoveItem(item:GetID())

		pnl:DecreaseAmount()

		confirm:Remove()
		cback()
	end
end

local function DrawOwnedAccessories(accessory)
	local frame = vgui.Create("dank_ui.frame")
	local size = Tokens.Frame:GetWide() * 0.5 + 1
	frame:SetSize(size, size)
	frame:Center()
	frame:SetTitle("Equip")
	local accessories = Tokens.Accessories.GetOwned()
	local panel = vgui.Create("tokens_items_panel", frame)
	panel:SetSize(frame:GetWide(), frame:GetTall() - 29)
	panel:SetPos(0, 29)
	panel:SetTitle("Your Items")
	panel:SetItemsPerRow(3)
	panel:SetDrawPrice(false)
	panel:AddItems(accessories)
	panel:DrawNothingPanel()
	panel.OnItemPressed = function(self, itemID)
		if itemID then
			local slot = Tokens.Accessories.Get(itemID).Slot
			RunConsoleCommand("tokens_equip", slot, itemID)
		elseif accessory then -- pressed nothing
			RunConsoleCommand("tokens_unequip", accessory.Slot)
		end
		self:GetParent():Close()
	end
end

local function GetOwnedCallingCards()
	local owned = {}
	for k, item in pairs(Tokens.CallingCards.Items) do
		if LocalPlayer():OwnsItem(item:GetID()) then
			table.insert(owned, item)
		end
	end
	return owned
end

local function DrawOwnedCards(card)
	local frame = vgui.Create("dank_ui.frame")
	local size = Tokens.Frame:GetWide() * 0.5
	frame:SetSize(256 * 3, size)
	frame:Center()
	frame:SetTitle("Equip")
	local accessories = GetOwnedCallingCards()
	local panel = vgui.Create("tokens_items_panel", frame)
	panel:SetSize(frame:GetWide(), frame:GetTall() - 29)
	panel:SetPos(0, 29)
	panel:SetTitle("Your Items")
	panel:SetDrawPrice(false)
	panel:AddItems(accessories)
	panel:SetItemsPerRow(3)
	panel:SetItemHeight(64)
	panel:DrawNothingPanel()
	panel.OnItemPressed = function(self, itemID)
		if itemID then
			RunConsoleCommand("equip_calling_card", itemID)
		else -- pressed nothing
			RunConsoleCommand("equip_calling_card")
		end
		self:GetParent():Close()
	end
end

local function DrawLoadout(preview, hat, mask, panel1)
	local size = preview:GetWide() * 0.2
	local lastPnl
	for k, slot in pairs({"hat", "mask"}) do
		local accessory = slot == "hat" and hat or slot == "mask" and mask
		if istable(accessory) then
			local mdl = vgui.Create("tokens_itempanel", preview)
			mdl:SetDrawPrice(false)
			mdl:SetItem(accessory)
			mdl:SetSize(size, size)
			mdl:SetPos(10, lastPnl and lastPnl:GetTall() + lastPnl.y + 10 or panel1.y + panel1:GetTall() + 10)
			mdl.OnMousePressed = function()
				DrawOwnedAccessories(accessory)
			end
			lastPnl = mdl
		else
			local panel = vgui.Create("DPanel", preview)	
			panel:SetSize(size, size)
			panel:SetPos(10, lastPnl and lastPnl:GetTall() + lastPnl.y + 10 or panel1.y + panel1:GetTall() + 10)
			panel.OnMousePressed = function()
				DrawOwnedAccessories(accessory)
			end
			local empty = vgui.Create("DLabel", panel)
			empty:SetText("EQUIP")
			empty:SetFont("dank_ui.medium")
			empty:SizeToContents()
			empty:Center()
			lastPnl = panel
		end
	end
end

local equipped_permas = {}
net.Receive("PermaWep.Equipped", function(ply, cmd, args)
	local all = net.ReadBit() == 0
	if all then
		equipped_permas = net.ReadTable()
	else
		local swep = net.ReadString()
		local removal = net.ReadBit() == 0
		if removal then
			equipped_permas[swep] = nil
		else
			equipped_permas[swep] = true
		end
	end
end)

function Tokens.WepIsEquipped(wep)
	return equipped_permas[wep]
end

local function DisplayInfo(item)
	if item:GetCategory() == "Ranks" then
		DankUI.DrawTextBox(300, 500, Tokens.CFG.RankBenefits[item:GetID()], item:GetName() .. " Benefits")
	else
		local items = table.Copy(Tokens.Packages.Included[item:GetID()])
		local text = items.names
		table.insert(text, 1, "Original price: " .. items.originalPrice .. "TKN")
		DankUI.DrawTextBox(300, 500, table.concat(text, "\n"), "Items Included")
	end
end

local function CreateExtraButton(text, preview, func, title)
	preview.infoButton = vgui.Create("DButton", preview)
	preview.infoButton:SetSize(preview:GetWide() * 0.25, 40)
	preview.infoButton:SetPos(preview:GetWide() - preview.infoButton:GetWide() - 10, title:GetTall() + title.y + 5)
	preview.infoButton:SetText(text)
	title:SetPos(preview.infoButton.x + preview.infoButton:GetWide() / 2 - title:GetWide() / 2, title.y)
	preview.infoButton.DoClick = func
end

local function JobWeaponName(class)
	local swep = weapons.Get(class)
	local listed = list.GetEntry("Weapon", class)
	return swep && swep.PrintName || listed && listed.PrintName || class
end

local function IsJobGun(class)
	local attribute = Jobs.Attributes[class]
	if attribute then return attribute.category != "SWEP" end
	local swep = weapons.Get(class)
	return swep && swep.Primary && (swep.Primary.ClipSize || -1) > 0 && swep.Primary.Ammo != "none" && swep.Primary.Ammo != "" || false
end

local function GetJobContents(job, team_index)
	local guns, sweps, abilities, entities = {}, {}, {}, {}
	for _, class in ipairs(job.weapons || {}) do
		table.insert(IsJobGun(class) && guns || sweps, JobWeaponName(class))
	end
	if GAMEMODE.CivilProtection && GAMEMODE.CivilProtection[team_index] then
		table.insert(abilities, "Civil Protection")
	end
	if job.armor && job.armor > 0 then
		table.insert(abilities, job.armor .. " Armor")
	end
	local tree = JobLevels && JobLevels.JobToID[team_index]
	if tree then
		table.insert(abilities, JobLevels.IDToName[tree] .. " Tree")
	end
	if GAMEMODE.RobBank && GAMEMODE.RobBank[team_index] then
		table.insert(abilities, "Rob Bank")
	end
	if job.hasLicense then
		table.insert(abilities, "Gun License")
	end
	for name, value in SortedPairs(job.permissions || {}) do
		table.insert(abilities, name .. ": " .. (isbool(value) && (value && "Yes" || "No") || value))
	end
	for _, ent in ipairs(DarkRPEntities) do
		if ent.allowed && table.HasValue(ent.allowed, team_index) then
			table.insert(entities, ent.name)
		end
	end
	return guns, sweps, abilities, entities
end

local function SetJobModel(preview, job)
	preview.Player:SetModel(istable(job.model) && job.model[1] || job.model)
	for id, value in pairs(job.bodygroups || {}) do
		preview.Player.Entity:SetBodygroup(id, value)
	end
	preview:NewIdlePose()
end

function Tokens.PreviewJob(job, team_index)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.8, ScrH() * 0.8)
	fr:Center()
	fr:SetTitle(job.name)

	local model = vgui.Create("tokens_playerpreview", fr)
	model:SetSize(fr:GetWide() * 0.3, fr:GetTall() - 30)
	model:SetPos(0, 30)
	model:SetZ(38)
	model:SetFOV(28)
	SetJobModel(model, job)

	local column_x = model:GetWide() - 1
	local space = fr:GetWide() - column_x

	local info = vgui.Create("DPanel", fr)
	info:SetPos(column_x, 30)
	info:SetWide(space)
	local stats = DankUI.CreateLabel(info, "Salary: " .. DarkRP.formatMoney(job.salary) .. "    Max: " .. job.max, "dank_ui.small")
	stats:SetPos(10, 10)
	local description = DankUI.CreateLabel(info, table.concat(DankUI.WordWrap("dank_ui.small", job.description || "", space - 20), "\n"), "dank_ui.small")
	description:SetPos(10, stats.y + stats:GetTall() + 5)
	info:SetTall(description.y + description:GetTall() + 10)

	local guns, sweps, abilities, entities = GetJobContents(job, team_index)
	local columns = {{"Weapons", guns}, {"SWEPs", sweps}, {"Abilities", abilities}, {"Entities", entities}}
	local column_width = (space / #columns) + 2

	local header = vgui.Create("DPanel", fr)
	header:SetSize(space, 40)
	header:SetPos(column_x, info.y + info:GetTall())

	for index, column in ipairs(columns) do
		local heading = DankUI.CreateLabel(header, column[1] .. " | " .. #column[2], "dank_ui.20")
		heading:SetPos(((index - 1) * column_width) + column_width / 2 - heading:GetWide() / 2, header:GetTall() / 2 - heading:GetTall() / 2)
		local scroll = vgui.Create("dank_ui.scroll", fr)
		scroll:SetSize(column_width, fr:GetTall() - header.y - header:GetTall())
		scroll:SetPos(column_x, header.y + header:GetTall())
		scroll:SetSpacing(-1)
		for _, text in ipairs(column[2]) do
			local row = vgui.Create("DPanel", scroll)
			row:SetHeight(30)
			row.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local label = DankUI.CreateLabel(row, text, "dank_ui.small")
			label:SetPos(10, row:GetTall() / 2 - label:GetTall() / 2)
			scroll:AddItem(row)
		end
		column_x = column_x + column_width - 1
	end
end

local black = Color(20, 20,20, 240)
local white = Color(240, 240, 240, 250)
local black2 = Color(20, 20, 20, 200)
local card_col = Color(235, 235, 235, 100)
local LAST_PAGE = "Inventory"
local function FillMenu()
	Tokens.Menu = vgui.Create("token.menu", Tokens.Frame)
	Tokens.Menu:SetSkin("material_dark")
	Tokens.Menu:SetPos(0, 29)
	Tokens.Menu:SetSize(Tokens.Frame:GetWide() * 0.65, Tokens.Frame:GetTall() - 29)
	Tokens.Menu:SetLastPage(LAST_PAGE)
	hook.Run("Tokens.Menu.NewPage", LAST_PAGE)
	Tokens.Menu.OnNewPage = function(self, title)
		hook.Run("Tokens.Menu.NewPage", title, LAST_PAGE)
		LAST_PAGE = title
	end

	local buy_tokens = vgui.Create("DButton", Tokens.Frame)
	buy_tokens:SetSize(math.Clamp(Tokens.Frame:GetWide() * 0.1, 150, 1000), 30)
	buy_tokens:SetPos(Tokens.Frame.btnClose.x - buy_tokens:GetWide(), 0)
	buy_tokens:SetText("Buy Tokens")
	buy_tokens.DoClick = function() gui.OpenURL("https://hub.cloud-gaming.co.uk/darkrp/store") end

	local claim = vgui.Create("DButton", Tokens.Frame)
	claim:SetSize(math.Clamp(Tokens.Frame:GetWide() * 0.1, 150, 1000), buy_tokens:GetTall())
	claim:SetPos(buy_tokens.x - claim:GetWide() + 1, buy_tokens.y)
	claim:SetText("Missing tokens?")
	claim.DoClick = function()
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Have you tried relogging?")
		confirm.OnYes = function()
			RunConsoleCommand("tokens_update")
			confirm:Remove()
		end
	end

	local adjust = vgui.Create("DButton", Tokens.Frame)
	adjust:SetSize(claim:GetSize())
	adjust:SetPos(claim.x - claim:GetWide(), claim.y)
	adjust:SetText("Adjust Cosmetics")
	adjust.DoClick = function()
		Tokens.Frame:Close()
		RunConsoleCommand("_adj")
	end

	local preview = vgui.Create("tokens_playerpreview", Tokens.Frame)
	preview:SetSize(Tokens.Frame:GetWide() - Tokens.Menu:GetWide() + 2, Tokens.Frame:GetTall() - 29)
	preview:SetPos(Tokens.Menu:GetWide() - 2, 29)
	preview:SetZ(38)
	preview:SetFOV(28)
	Tokens.Preview = preview
	local hat, mask = LocalPlayer():GetHat(), LocalPlayer():GetMask()
	if hat then 
		hat = Tokens.Accessories.Get(hat)
		preview:UpdateItems(hat)
	end

	if mask then
		mask = Tokens.Accessories.Get(mask)
		preview:UpdateItems(mask)
	end
	local panel = vgui.Create("DPanel", preview)
	local width = preview:GetWide() > 256 && 512 || 256
	panel:SetSize(width, width/4)
	panel:SetPos(preview:GetWide() / 2 - panel:GetWide() / 2, width > preview:GetWide() && 0 || 10)
	panel:SetCursor("hand")
	panel.OnMousePressed = function()
		DrawOwnedCards()
	end
	panel.Paint = function(s, w, h)
		local card = LocalPlayer():GetNetVar("card")
		local url = "http://cloud-gaming.co.uk/darkrp/calling_cards/default.png"
		if card then
			url = CallingCards.ByInt[card]
		end
		draw.WebImage(url, 0, 0, w, h, card_col)
		draw.SimpleTextOutlined(LocalPlayer():Nick(), width <= 256 && "DermaLarge" || "GModToolName", w / 2, h / 2, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, black)
		surface.SetDrawColor(black2)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	DrawLoadout(preview, hat, mask, panel)

	local title = DankUI.CreateLabel(preview, "Select an item", "dank_ui.small")
	title:SetPos(preview:GetWide() - title:GetWide() - 10, panel.y + panel:GetTall() + 10)

	local buy = vgui.Create("DButton", preview)
	buy:SetSize(preview:GetWide() - 40, 30)
	buy:SetPos(20, preview:GetTall() - ((buy:GetTall() * 2) + 30))
	buy:SetText("Select an item!")
	buy:SetFont("dank_ui.small")
	buy:SetTextColor(color_white)
	buy:SetEnabled(false)
	buy.OutlineColor = DankUI.Outline
	buy.Paint = function(s, w, h)
		local color = Color(235, 140, 0, s:IsHovered() and 255 or 180)
		local outlineColor = s.OutlineColor
		if !s:IsEnabled() then 
			color = Color(100, 100, 100, 200) 
			outlineColor = Color(35, 35, 35) 
		end
		surface.SetDrawColor(color)
		surface.DrawRect(0, 0, w, h) 
		surface.SetDrawColor(outlineColor)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local lbl = DankUI.CreateLabel(preview, "-OR-", "dank_ui.small")
	lbl:SetPos(preview:GetWide() / 2 - lbl:GetWide() / 2, buy:GetTall() + buy.y)

	local buy2 = vgui.Create("DButton", preview)
	buy2:SetSize(buy:GetWide(), buy:GetTall())
	buy2:SetPos(20, lbl:GetTall() + lbl.y)
	buy2:SetText("Select an item!")
	buy2:SetFont("dank_ui.small")
	buy2:SetTextColor(color_white)
	buy2:SetEnabled(false)
	buy2.OutlineColor = DankUI.Outline
	buy2.Paint = function(s, w, h)
		local color = Color(235, 140, 0, s:IsHovered() and 255 or 180)
		local outlineColor = s.OutlineColor
		if !s:IsEnabled() then 
			color = Color(100, 100, 100, 200) 
			outlineColor = Color(35, 35, 35) 
		end
		surface.SetDrawColor(color)
		surface.DrawRect(0, 0, w, h) 
		surface.SetDrawColor(outlineColor)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	preview.OnNewItem = function(s, item, pnl, items)
		if IsValid(preview.infoButton) then
			preview.infoButton:Remove()
		end
		title:SetText(item:GetName())
		title:SizeToContents()
		title:SetPos(preview:GetWide() - title:GetWide() - 10, panel.y + panel:GetTall() + 10)
		if string.EndsWith(item:GetName(), "RPCash") and !preview.MoneyPanel then
			local pnl = vgui.Create("tokens_money", preview)
			pnl:Dock(FILL)
			pnl:StartMoneyFalling()
			buy:MoveToFront()
			preview.MoneyPanel = pnl
		elseif item.IsPlayerModel then
			preview.Player:SetModel(item.Model)
			local cache = Tokens.PlayerModel.GetCache(item.Model)
			local mdls = {}
			for k, v in pairs(items) do
				if v.item.IsPlayerModel && item.Model == item.Model then
					table.insert(mdls, v.index)
				end
			end
			local index
			for mdls_index, items_index in pairs(mdls) do
				if pnl.index == items_index then
					index = mdls_index
				end
			end
			if cache[index] then
				local mdl, skin_id, bodygroups = unpack(cache[index])
				if skin_id then
					preview.Player.Entity:SetSkin(skin_id)
				end
				if bodygroups then
					for k, v in pairs(bodygroups) do
						preview.Player.Entity:SetBodygroup(k, v)
					end
				end
			end
			CreateExtraButton("Menu", preview, Tokens.PlayerModel.OwnedMenu, title)
		elseif item.Job then
			local job, team_index = DarkRP.getJobByCommand(item.Job)
			if job then
				SetJobModel(preview, job)
				CreateExtraButton("Preview Job", preview, function() Tokens.PreviewJob(job, team_index) end, title)
			end
		elseif item:IsCase() then
			CreateExtraButton("Open", preview, function() 
				pnl:DecreaseAmount()
				LocalPlayer():RemoveItem(item:GetID())

				local buy, spin = Tokens.DrawCaseUI(item:GetID())
				Tokens.OpenCase(buy, spin, item:GetID())
			end, title)
		elseif item.IsPermaWep && LAST_PAGE == 'Inventory' then
			CreateExtraButton(equipped_permas[item:GetSwep()] and "Unequip" or "Equip", preview, function(s) s:SetText(equipped_permas[item:GetSwep()] and "Equip" or "Unequip") RunConsoleCommand("permawep_equip", item:GetID()) end, title)
		elseif item.IsWeaponSkin && LAST_PAGE == 'Inventory' then
			local class, data = Tokens.Skins.GetData(item:GetID())
			local equipped = Tokens.Skins.IsEquipped(class, data.material)
			CreateExtraButton(equipped and "Unequip" or "Equip", preview, function(s) 
				s:SetText(equipped and "Equip" or "Unequip") 
				if equipped then
					RunConsoleCommand("change_skins", class) 
				else
					RunConsoleCommand("change_skins", class, item:GetID()) 
				end
			end, title)
		elseif item.IsWeaponSkin && LAST_PAGE != 'Inventory' then
			local class, data = Tokens.Skins.GetData(item:GetID())
			local wep = weapons.Get(class)
			if !wep then return end
			CreateExtraButton('See View Model', preview, function(s) 
				local frame = vgui.Create('dank_ui.frame')
				frame:SetSize(500, 500)
				frame:Center()
				frame:SetTitle('Preview')
				local vm = vgui.Create('DModelPanel', frame)
				vm:SetSize(frame:GetWide(), frame:GetTall() - 30)
				vm:SetPos(0, 30)
				vm:SetModel(wep.ViewModel)
				vm:SetFOV(50)
				vm._DrawModel = vm.DrawModel
				vm.DrawModel = function(s)
					s:_DrawModel()
					SH_EASYSKINS.ApplySkinToModel(vm.Entity, data.material, vm.Entity, true, class, data.whitelist)
				end

				local min, max = vm.Entity:GetRenderBounds()
				vm:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
				vm:SetLookAt( ( min + max ) / 2 )
			end, title)
		elseif preview.MoneyPanel then
			preview.MoneyPanel:StopMoneyFalling(function()
				if preview.MoneyPanel then preview.MoneyPanel:Remove() preview.MoneyPanel = nil end
			end)
		elseif preview.infoButton then
			preview.infoButton:Remove()
		end
		if item.URL then
			panel.Paint = function(s, w, h)
				draw.WebImage(item.URL, 0, 0, w, h, card_col)
				draw.SimpleTextOutlined(LocalPlayer():Nick(), "GModToolName", w / 2, h / 2, white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, black)
			end
		end
		local owns_item = LocalPlayer():OwnsItem(item:GetID())
		local rp_cash_price, price, action
		local function UpdateButton()
			price = (owns_item and item:GetPrice() * Tokens.CFG.SellPercent) or item:GetPrice()
			rp_cash_price = (owns_item and item:GetRPCashPrice() * Tokens.CFG.RPCashSellPercent) or item:GetRPCashPrice()
			action = owns_item and "Sell" or "Buy"
			buy:SetText(action .. " " .. item:GetName() .. " (" .. price .. " TKN)")
			//buy:SetEnabled(!owns_item or owns_item and item:CanSell())
			buy:SetEnabled(!owns_item and !item:OnlyRPCash() or owns_item and item:CanSell())
			buy2:SetEnabled(!owns_item and !item:OnlyTokens() or owns_item and item:CanSell(true))
			buy2:SetText(buy2:IsEnabled() and action .. " " .. item:GetName() .. " (" .. DarkRP.formatMoney(rp_cash_price) .. ")" or "You cannot buy this with RP Cash.")
			buy.OutlineColor = owns_item and Color(200, 50, 50) or Color(50, 200, 50) 
			buy2.OutlineColor = owns_item and Color(200, 50, 50) or Color(50, 200, 50) 
		end
		UpdateButton()
		local function do_click(rp_cash)
			local price = rp_cash and DarkRP.formatMoney(rp_cash_price) or price .. " TKN"
			if owns_item then
				SellItem(item, pnl, price, rp_cash, function()
					owns_item = !owns_item
					UpdateButton()
					preview:RemoveItem(item)
				end)
			else
				local can_afford = false
				if (rp_cash) then
					can_afford = LocalPlayer():canAfford(rp_cash_price)
				else
					can_afford = LocalPlayer():GetTokens() >= item:GetPrice()
				end
				if can_afford then
					BuyItem(item, pnl, price, rp_cash, function()
						owns_item = !owns_item
						UpdateButton()
						preview:StartAnimation("happy")
						preview:Fireworks()
					end)
				else
					buy:SetText("You cannot afford this!")
				end
			end
		end
		buy.DoClick = function() do_click() end
		buy2.DoClick = function() do_click(true) end
	end

	Tokens.Menu:AddDivider("- Player -")
	Tokens.Menu.Inventory = AddItemPage("Inventory", LocalPlayer():GetOwnedItems(), preview)
	hook.Call("Tokens.Menu.LoadOptions", GAMEMODE)
	Tokens.Menu:AddDivider("- Stores -")
	hook.Call("Tokens.Menu.LoadStores", GAMEMODE)
	for _, category in pairs(Tokens.CFG.Categories) do
		if Cloud.Seasons[category:lower()] && Cloud.Season != category:lower() then continue end
		AddItemPage(category, GetItemsForCategory(category), preview)
	end
	Tokens.Menu:SetSkin("material_dark")
end

local function IsVIP(ply)
	return ply:IsAdmin() or ply:GetUserGroup() == "ultimatevip" or ply:GetUserGroup() == "mod"
end

local function GetNextRewardTime()
	local time = IsVIP(LocalPlayer()) and 80 or 100
	local timeSince = CurTime() - Tokens.LastReward
	local timeLeft = time - math.Round(timeSince / 60) 
	if timeLeft < 0 then
		Tokens.LastReward = CurTime()
		return 0
	end
	return timeLeft
end

local function CreateFrame()
	if Tokens.Frame and IsValid(Tokens.Frame) then Tokens.Frame:Remove() Tokens.Frame = nil end
	local w, h = 0.9 * ScrW(), 0.9 * ScrH()
	if ScrW() < 1280 then
		w = ScrW()
		h = ScrH()
	end
	Tokens.Frame = vgui.Create("dank_ui.frame")
	Tokens.Frame:SetSkin("material_dark")
	Tokens.Frame:SetSize(w, h)
	Tokens.Frame:Center()
	Tokens.Frame.UpdateTitle = function()
		Tokens.Frame:SetTitle(LocalPlayer():GetTokens() .. Tokens.CFG.Symbol .. " | " .. GetNextRewardTime() .. " minutes until next token.")
	end
	Tokens.Frame.UpdateTitle()
	Tokens.Frame:SetAlpha(0)
	Tokens.Frame.OnClose = function()
		RemoveAllPages()
		Tokens.Frame = nil
	end
end

function Tokens.CreateMenu(page)
	if page then LAST_PAGE = page end
	CreateFrame()
	FillMenu()
end
net.Receive("TokenStore", function()
	Tokens.CreateMenu()
end)

local function OpenDonatePage()
	Tokens.CreateMenu()
	timer.Simple(0.5, function()
		gui.OpenURL("https://hub.cloud-gaming.co.uk/darkrp/store")
	end)
end
net.Receive("TokenDonate", OpenDonatePage)

local function IsAccessory(id)
	for k, v in pairs(Tokens.Accessories.Items) do
		if v:GetID() == id then
			return true
		end
	end
	return false
end

local function EmptyMenu(cback)
	Tokens.Menu:Remove()
	Tokens.Preview:Remove()
	cback()
end

hook.Add("Tokens.ItemsChanged", "Tokens.RedrawMenu", function()
	if IsValid(Tokens.Menu) then
		EmptyMenu(function()
			FillMenu()
		end)
	end
end)

