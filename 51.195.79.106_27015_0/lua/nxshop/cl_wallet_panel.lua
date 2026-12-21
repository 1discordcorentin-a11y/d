-- oink.industries
-- lua source: lua/nxshop/cl_wallet_panel.lua
-- NxShopAddFunds
local PANEL = {}

function PANEL:Init()
	local url = server.region.shop == "ru" and "https://ru.nxserv.gg/shop/" or "https://nxserv.gg/shop/"

	surface.PlaySound("nxserv/hint.wav")

	self:RegisterGamePanel()
	self:MakePopup()
	self:SetAlpha(0)
	self:SetSize(ScrW(), ScrH())
	self:SetSkin("NxShop")

	local frame = self:Add("EditablePanel")
	frame:DockPadding(yscale(400), LargeMargin, yscale(400), LargeMargin)
	frame.Paint = function(s, w, h)
		surface.SetDrawColor(Color(255, 255, 255, 40))
		surface.DrawRect(0, 0, w, h)
	end

	frame:Dock(TOP)
	frame:SetTall(500)

	local lbl = frame:Add("DLabel")
	lbl:SetFont("DermaNotDefault")
	lbl:SetText(nxshop.l.open_in_browser)
	lbl:SetWrap(true)
	lbl:SetAutoStretchVertical(true)

	lbl:Dock(TOP)
	lbl:DockMargin(0, 0, 0, LargeMargin)


	local imgdock = frame:Add("EditablePanel")
	imgdock:Dock(TOP)
	imgdock:DockMargin(0, 0, 0, LargeMargin)
	imgdock:SetTall(64)

	local keyimage = imgdock:Add("DImage")
	-- TODO: replace image with properly scaled pretty icon
	keyimage:SetImage("nxserv/winkey2.png")
	keyimage:SetSize(95, 42)

	imgdock.PerformLayout = function()
		keyimage:CenterVertical()
	end


	local entry = frame:Add("DTextEntry")
	entry:SetSkin("Default")
	entry:SetText(url)
	entry:SetDrawLanguageID(false)
	entry:SetFont("DermaNotLarge")
	entry:SetTall(yscale(48))

	entry:Dock(TOP)
	entry:DockMargin(0, 0, 0, LargeMargin)

	entry.Think = function(self)
		self:SetText(url)
		self:SelectAll()
	end

	local butdock = frame:Add("EditablePanel")
	butdock:Dock(TOP)
	butdock:SetTall(yscale(40))

	local button = butdock:Add("DButton")
	button:Dock(FILL)
	button:SetText(nxshop.l.copy_link)
	button:SetFont("DermaNotDefault")
	button:SetTall(yscale(40))

	button.DoClick = function()
		SetClipboardText(url)
	end

	local close = butdock:Add("DButton")
	close:Dock(RIGHT)
	close:SetFont("DermaNotDefault")
	close:SetText(Translate("ui.esc_back"))
	close:DockMargin(SmallMargin, 0, 0, 0)
	close:SizeToContents()
	close:SetWide(close:GetWide() + LargeMargin)
	close.DoClick = function()
		self:Remove()
	end

	--frame:InvalidateChildren(true)
	--frame:SizeToChildren(true, true)
	--frame:Center()
	--frame:DoModal(true)

	entry:SelectAll()
	timer.Simple(0.1, function()
		if IsValid(entry) then
			entry:RequestFocus()
		end
	end)

	self:InvalidateLayout(true)
	frame:InvalidateChildren(true)
	frame:SetTall(select(2, frame:ChildrenSize()) + LargeMargin * 1)
end

function PANEL:OnMousePressed()
	self:Remove()
end

function PANEL:Paint(w, h)
	vgui.blurCopypaste(self, w, h)
	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawRect(0, 0, w, h)
end

function PANEL:Think()
	self:SetAlpha(self:GetAlpha() + 4)
end

function PANEL:PerformLayout(w, h)
	local kid = self:GetChildren()[1]
	self:DockPadding(0, (h - kid:GetTall())/2, 0, 0)
end

derma.DefineControl("NxShopAddFunds", "", PANEL, "EditablePanel")



function AddFunds()
	easylua.Print("Click addfunds")

	local frame = vgui.Create("NxShopAddFunds")
end

surface.CreateFont("NxShopBalance", {
	font = "Roboto",
	weight = 500,
	extended = true,
	antialias = true,
	size = yscale(64),
})

-- ShopWalletPanel
local PANEL = {}

function PANEL:Init()
	self:DockMargin(MediumMargin, 0, 0, 0)

	do -- balance text and uptop buttons
		local balance = vgui.Create("DLabel", self)
		self.balance = balance
		balance:SetFont("NxShopBalance")
		balance:SetText("")
		balance:SizeToContents()
		balance:Dock(TOP)
		balance:SetContentAlignment(9)

		local fundsPanel = self:Add("EditablePanel")
		fundsPanel:SetTall(yscale(48))
		fundsPanel:Dock(TOP)
		fundsPanel:DockMargin(0, MediumMargin, 0, LargeMargin)

		if not nxshop.hidenxshop then
			local addFunds = fundsPanel:Add("DButton")
			addFunds:SetText(nxshop.l.button_topup_act)
			addFunds:SetFont("DermaNotLarge")
			addFunds:SizeToContents()
			addFunds:SetWide(addFunds:GetWide() + yscale(16))
			addFunds:Dock(RIGHT)
			addFunds.DoClick = AddFunds
		end

		local balance2 = vgui.Create("DLabel", self)
		self.balance2 = balance2
		balance2:SetFont("NxShop24")
		balance2:SetText("dsaadas")
		balance2:SizeToContents()
		balance2:Dock(TOP)
		balance2:SetContentAlignment(6)
		balance2:DockMargin(0, 0, 0, LargeMargin)
	end

	local line = self:Add("Panel")
	line:Dock(TOP)
	line:SetTall(1)
	line:DockMargin(0, 0, 0, LargeMargin)
	line.Paint = function(s, w, h)
		surface.SetDrawColor(color_white)
		surface.DrawRect(0, 0, w, h)
	end


	-- color

	self.expires = self:Add("DLabel")
	self.expires:SetVisible(false)
	self.expires:SetFont("NxShop24")
	self.expires:SizeToContents()
	self.expires:SetContentAlignment(5)
	self.expires:Dock(TOP)
	self.expires:DockMargin(0, 0, 0, LargeMargin)

	self.color = self:Add("DColorMixer")
	self.color:Dock(TOP)
	self.color:DockMargin(0, 0, 0, MediumMargin)
	self.color:SetAlphaBar(false)
	self.color:SetTall(200)
	self.color:SetVisible(false)

	self.color.ValueChanged = function(s, col)
		if self.item and self.item.colorable then
			self.actionMenu.scene:SetColor(col)
		end
	end

	self.wear = self:Add("DButton")
	self.wear:Dock(TOP)
	self.wear:DockMargin(0, 0, 0, MediumMargin)
	self.wear:SetFont("DermaNotDefault")
	self.wear:SetTall(yscale(40))
	self.wear:SetText(nxshop.l.equip)
	self.wear:SetVisible(false)
	self.wear.DoClick = function()
		surface.PlaySound("nxserv/item_hat_pickup_loud.wav")
		RunConsoleCommand("nx_hat", self.item.unequip and "" or self.item.class, self.item.slot)
		self.wear:SetDisabled(true)
	end

	self.buy = self:Add("DButton")
	self.buy:Dock(TOP)
	self.buy:DockMargin(0, 0, 0, MediumMargin)
	self.buy:SetFont("DermaNotLarge")
	self.buy:SetTall(yscale(80))
	self.buy:SetText("")
	self.buy:SetVisible(false)
	self.buy.DoClick = function()
		self:Buy()
	end

	self.gift = self:Add("DButton")
	self.gift:Dock(TOP)
	self.gift:DockMargin(0, 0, 0, MediumMargin)
	self.gift:SetFont("DermaNotDefault")
	self.gift:SetTall(yscale(40))
	self.gift:SetText(nxshop.l.gift_btn)
	self.gift:SetVisible(false)
	self.gift.DoClick = function()
		local plys = {}

		for i, v in ipairs(player.GetHumans()) do
			if v ~= LocalPlayer() then
				table.insert(plys, v)
			end
		end

		table.sort(plys, function(a, b) return ray.Sort(a:Name(), b:Name()) end)

		local mn = FixedDermaMenu(true)

		for i, v in ipairs(plys) do
			mn:AddOption(("%s (%d)"):format(v:Name(), v:AccountID()), function()
				self:Buy(v:AccountID())
			end)
		end

		mn:Open()
	end

	self.rent = self:Add("DButton")
	self.rent:Dock(TOP)
	self.rent:DockMargin(0, 0, 0, MediumMargin)
	self.rent:SetFont("DermaNotDefault")
	self.rent:SetTall(yscale(40))
	self.rent:SetText(nxshop.l.rent)
	self.rent:SetVisible(false)
	self.rent.DoClick = function()
		net.Start("CheckRent")
			net.WriteBool(false)
		net.SendToServer()

		net.Receive("CheckRent", function()
			local payfee = net.ReadBool()

			if payfee then
				nxshop.Query(nxshop.l.fine_desc,
					nxshop.l.fine,
					nxshop.l.yes, function()
						net.Start("CheckRent")
							net.WriteBool(true)
						net.SendToServer()
					end,
					nxshop.l.no
				)
			else
				nxshop.Query((nxshop.l.rent_desc)
					:format(DarkRP.formatMoney(math.ceil(self.item.getPrice() * .0025 * 0.01) * 100)),
					nxshop.l.rent_x .. self.item.title,
					nxshop.l.yes, function()
						net.Start("NxBuyCar")
							net.WriteBool(true)
							net.WriteString(self.item.class)
							local color = self.color:GetColor()
							net.WriteUInt(color.r, 8)
							net.WriteUInt(color.g, 8)
							net.WriteUInt(color.b, 8)
						net.SendToServer()
					end,
					nxshop.l.no
				)
			end
		end)
	end


	self:Refresh()

	--[[
	hook.Add("NxShopUpdated", "RefreshWallet", function()
		if IsValid(self) then
			self:Refresh()
		end
	end)
	]]

	hook.Add("DarkRPVarChanged", "RefreshWallet", function(pl)
		if pl == LocalPlayer() and IsValid(self) then
			self:Refresh()
		end
	end)
end

function PANEL:Refresh()
	local code = nxshop.regionCurrency(nxserv.region_shop)
	self.balance:SetText(nxshop.hidenxshop and "" or nxshop.formatWalletAmount(nxshop.balances[code] or 0, code))
	self.balance:SizeToContents()

	self.balance2:SetText(DarkRP and (nxshop.l.game_money .. DarkRP.formatMoney(LocalPlayer():getDarkRPVar("money", 0))) or "")
	self.balance2:SizeToContents()
	--self.balance:GetParent():SetTall(self.balance:GetTall())
	-- refresh children?

	if self.item then
		self:SetItem(self.item)
	end
end

local function checkFunds(item, price, currency)
	if currency == "darkrp" and not item.buyOverride and (not DarkRP or not LocalPlayer():canAfford(price)) then
		nxshop.Query(nxshop.l.nofunds, "nxshop", "OK")
		return false
	end

	if nxshop.walletCurrencies[currency] and (nxshop.balances[currency] or 0) < price then
		nxshop.Query(nxshop.l.nofunds_ask, nxshop.l.nofunds, nxshop.l.yes, AddFunds, nxshop.l.no)
		return false
	end

	return true
end

function PANEL:Buy(gift_to, selectedColor, expectedOperation)
	if self.locked then return end
	local target = gift_to and player.GetByAccountID(gift_to)

	if gift_to and not IsValid(target) then
		-- beep boop
		return
	end

	local gift_name = target and target:Name()

	local item = self.item
	local color = selectedColor or self.color:GetColor()
	color = Color(math.floor(color.r), math.floor(color.g), math.floor(color.b))
	local pending, orders = nxshop.purchaseOperation(item, gift_to, color)
	if expectedOperation and expectedOperation ~= pending then return end
	if selectedColor then self.color:SetColor(color) end
	local price, currency = nxshop.purchasePrice(item, LocalPlayer(), gift_to ~= nil)

	-- The mixer can reopen on a different color. Offer each outstanding intent for this recipient.
	if not selectedColor and orders then
		local menu
		for operation, order in pairs(orders) do
			if order.giftTo == gift_to and operation ~= pending then
				menu = menu or FixedDermaMenu(true)
				local hex = ("#%02X%02X%02X"):format(order.r, order.g, order.b)
				menu:AddOption(nxshop.l.resume_order_color:format(hex), function()
					if IsValid(self) and self.item == item then self:Buy(gift_to, Color(order.r, order.g, order.b), operation) end
				end)
			end
		end

		if menu then
			local hex = ("#%02X%02X%02X"):format(color.r, color.g, color.b)
			local label = pending and nxshop.l.resume_order_color:format(hex)
				or nxshop.l.buy_for .. nxshop.formatPriceAmount(price, currency) .. " (" .. hex .. ")"
			menu:AddOption(label, function()
				if IsValid(self) and self.item == item then self:Buy(gift_to, color, pending) end
			end)
			menu:Open()
			return
		end
	end

	if not pending and not checkFunds(item, price, currency) then return end
	if not gift_to then
		self:SendBuy(item, nil, nil, color)
		return
	end

	nxshop.Query(nxshop.l.gift_confirm:format(item.title, gift_name, nxshop.formatPriceAmount(price, currency)),
		"", nxshop.l.yes, function()
			if not IsValid(self) or self.locked or self.item ~= item then return end
			if nxshop.purchaseOperation(item, gift_to, color) ~= pending then return end

			if not pending then
				local newPrice, newCurrency = nxshop.purchasePrice(item, LocalPlayer(), true)
				if newPrice ~= price or newCurrency ~= currency then return self:Buy(gift_to, color) end
				if not checkFunds(item, price, currency) then return end
			end

			self:SendBuy(item, gift_to, gift_name, color)
		end, nxshop.l.no
	)
end

function PANEL:SendBuy(item, gift_to, gift_name, color)
	color = color or self.color:GetColor()
	if item.buyOverride then
		item.buyOverride(self.buy, item, color)
	else
		local operation = nxshop.purchaseOperation(item, gift_to, color, true)

		net.Start("NxShopBuy")
			net.WriteString(item.class)

			if gift_to then
				net.WriteBool(true)
				net.WriteUInt(gift_to, 32)
			else
				net.WriteBool(false)
			end

			if item.colorable then
				net.WriteUInt(color.r, 8)
				net.WriteUInt(color.g, 8)
				net.WriteUInt(color.b, 8)
			end
			net.WriteString(operation)
		net.SendToServer()
	end

	self.buy:SetText(nxshop.l.sending_request)
	self.buy:SetDisabled(true)
	self.gift:SetDisabled(true)
	self.locked = true

	hook.Add("NxShopMagic", "cb", function(success)
		hook.Remove("NxShopMagic", "cb")

		if IsValid(self) then
			if success then
				if gift_to then
					surface.PlaySound("nxserv/coin_pickup_01.wav")
					nxshop.spawnedShop.actionMenu:Success(nxshop.l.gift_sent:format(item.title, gift_name))
				else
					if item.class:find("premium") then
						surface.PlaySound("nxserv/cs_stinger.wav")
						surface.PlaySound("nxserv/xp_milestone_01.wav")
						surface.PlaySound("nxserv/coin_pickup_01.wav")
					elseif item.class:find("moneypack") then
						surface.PlaySound("nxserv/xp_milestone_01.wav")
					else
						surface.PlaySound("nxserv/coin_pickup_01.wav")
					end

					nxshop.spawnedShop.actionMenu:Success(nxshop.l.you_bought:format(item.title))
				end

				self.locked = false
				self:SetItem(self.item)
			else
				self.locked = false
				self:SetItem(self.item)
			end
		end
	end)
end

function PANEL:RefreshBuyPrice(item)
	self.priceManifest = nxshop.priceManifest
	self.buy:SetText(nxshop.l.buy_for .. nxshop.formatPriceAmount(nxshop.purchasePrice(item, LocalPlayer(), false)))
end

function PANEL:Think()
	if self.priceManifest == nxshop.priceManifest or not self.item then return end
	self.priceManifest = nxshop.priceManifest
	if not self.locked and self.buy:IsVisible() and not nxshop.hasItem(self.item.class) then self:RefreshBuyPrice(self.item) end
end

function PANEL:SetItem(item)
	if nxshop.debugnet then
		print("SETITEM", self.locked)
		debug.Trace()
	end

	local keepColor = self.item and self.item.class == item.class and item.colorable and not item.buyOverride
	self.item = item

	self.expires:SetVisible(false)
	self.wear:SetVisible(false)
	self.buy:SetVisible(not item.unequip)
	self:RefreshBuyPrice(item)

	self.gift:SetVisible(item.giftable)

	self.color:SetVisible(item.colorable)
	if keepColor then
		self.actionMenu.scene:SetColor(self.color:GetColor())
	else
		self.color:SetColor(HSVToColor(math.random(0, 359), 0.4 + math.random() * 0.6, 0.8 + math.random() * 0.2))
	end

	self.buy:SetDisabled(false)
	self.gift:SetDisabled(false)

	if self.locked then
		self.buy:SetText(nxshop.l.sending_request)
		self.buy:SetDisabled(true)
		self.gift:SetDisabled(true)
	end

	if nxshop.hasItem(item.class) --[[or item.unequip]] then
		if item.category == "hats" or item.category == "weapons" then
			self.wear:SetVisible(true)
			self.wear:SetDisabled(LocalPlayer():GetNWString("nx_wear_" .. (self.item.slot or "")) == self.item.class)
		end

		self.buy:SetDisabled(true)
		self.buy:SetText(nxshop.l.already_bought)
		self.color:SetVisible(false)
	end
	self.rent:SetVisible(not nxshop.hidenxshop and item.category == "cars" and item.cur == "darkrp" and item.class ~= "helicopter")

	self.expires:SetVisible(not not item.expires)
	self.expires:SetText(item.expires and Format(nxshop.l.buying_period, nxshop.NiceTime(item.expires * 86400)) or "")

	local d = nxshop.byClass[self.item.class]
	if d and d[1] then
		local item = d[1]
		self.expires:SetVisible(true)
		self.expires:SetText(item.expire and (item.expire - os.time() >= 0 and nxshop.l.expires_in .. nxshop.NiceTime(item.expire - os.time()) or nxshop.l.expired) or nxshop.l.bought)
		self.expires:SizeToContents()
	end

	self:InvalidateLayout(true)
end

function PANEL:SetPlayerActive()
	self.expires:SetVisible(false)
	self.wear:SetVisible(false)
	self.buy:SetVisible(false)
	self.gift:SetVisible(false)
	self.rent:SetVisible(false)
	self.color:SetVisible(false)
end

derma.DefineControl("ShopWalletPanel", "", PANEL, "EditablePanel")

