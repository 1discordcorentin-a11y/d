-- oink.industries
-- lua source: lua/nxshop/cl_shop.lua
util.PrecacheSound("nxserv/tap-resonant.wav")
util.PrecacheSound("nxserv/spanel_hover.ogg")
util.PrecacheSound("nxserv/hint.wav")
util.PrecacheSound("nxserv/item_hat_pickup_loud.wav")
util.PrecacheSound("nxserv/cs_stinger.wav")
util.PrecacheSound("nxserv/xp_milestone_01.wav")
util.PrecacheSound("nxserv/coin_pickup_01.wav")

surface.CreateFont("NxShop24", {
	size = yscale(24),
	weight = 500,
	antialias = true,
	shadow = false,
	font = "Roboto",
	extended = true,
})

surface.CreateFont("RubleTest", {
	size = 24,
	weight = 500,
	antialias = true,
	shadow = false,
	font = "Trebuchet MS",
	extended = true,
})
surface.SetFont("RubleTest")

local fallbackSymbols = {}
for code, currency in pairs(nxshop.walletCurrencies) do
	if currency.fallbackWidth then
		local width = surface.GetTextSize(currency.symbol)
		if not table.HasValue(currency.fallbackWidth, width) then fallbackSymbols[code] = code:upper() end
	end
end

function nxshop.formatWalletAmount(amount, code)
	local value = nxshop.formatDecimal(amount)
	local currency = nxshop.walletCurrencies[code]
	local symbol = fallbackSymbols[code] or currency.symbol
	if currency.prefix then return symbol .. value end
	return value .. " " .. symbol
end

function nxshop.formatPriceAmount(price, currency)
	currency = currency or nxshop.catalogCurrency

	if price == 0 then
		return nxshop.l.free
	elseif nxshop.walletCurrencies[currency] then
		return nxshop.formatWalletAmount(price, currency)
	elseif currency == "darkrp" then
		return DarkRP and DarkRP.formatMoney(price) or nxshop.formatDecimal(price) .. " kr"
	elseif currency == "profits" then
		return price .. " profits"
	end
end

function nxshop.formatPrice(item)
	return nxshop.formatPriceAmount(nxshop.priceHandler(item))
end

local PANEL = {}

function PANEL:Init()
	if not nxshop.nosound then
		surface.PlaySound("nxserv/spanel_hover.ogg")
	end
	--LocalPlayer():SetDSP(16)
	RunConsoleCommand("-forward")
	RunConsoleCommand("-back")
	RunConsoleCommand("-moveleft")
	RunConsoleCommand("-moveright")

	self:RegisterGamePanel()

	self:SetSkin("NxShop")
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())

	self:MakePopup()

	self:DockPadding(LargeMargin, LargeMargin, LargeMargin, LargeMargin)


	local tabScroller = self:Add("NxTabScroller")

	local doshPanel = vgui.Create("ShopWalletPanel", self)
	self.walletPanel = doshPanel
	doshPanel:Dock(RIGHT)
	doshPanel:SetWide(ScrW() * 0.25)

	local bottomPanel = doshPanel:Add("EditablePanel")
	bottomPanel:SetTall(yscale(32))
	bottomPanel:Dock(BOTTOM)
	bottomPanel:DockMargin(0, 8, 0, 0)

	local backButton = bottomPanel:Add("DButton")
	backButton:Dock(RIGHT)
	backButton:SetText(Translate("ui.esc_close"))
	backButton:SetFont("DermaNotDefault")
	backButton:SizeToContents()
	backButton:SetSize(backButton:GetWide() + yscale(10), yscale(32))
	backButton.DoClick = function()
		self:Remove()
	end

	self.actionMenu = self:Add("ShopActionMenu")
	doshPanel.actionMenu = self.actionMenu
	self.actionMenu:Dock(FILL)

	self.listMenu = self:Add("ShopListMenu")
	self.listMenu:SetWide(ScrW() * 0.25)
	self.listMenu:Dock(LEFT)

	self.listMenu.tabScroller:SetVisible(false)

	--[[
	self.listMenu.tabScroller:SetParent(self)
	self.listMenu.tabScroller:Dock(TOP)
	self.listMenu.tabScroller:SetZPos(-1)
	self.listMenu.tabScroller:SetOverlap(0)
	self.listMenu.tabScroller:DockPadding(256, 0, 0, 0)
	]]

	local filtered = {}
	for k, data in pairs(nxshop.CategoriesOrdered) do
		if data.showFn and not data.showFn(GAMEMODE_NAME) then
			continue
		end

		table.insert(filtered, data)
	end

	for k, data in pairs(filtered) do
		local b = tabScroller:AddTab(isfunction(data.title) and data.title() or data.title, self.listMenu, data.tab)
		b.new = data.new
	
		b.DoClick = function()
			if data.outside then
				hook.Run("NxShopOutsideTab", data.class)
			else
				surface.PlaySound("nxserv/tap-resonant.wav")
				self.listMenu:SetActiveTab(data.tab)
			end
		end
		
		if next(filtered, k) then
			tabScroller:AddSeparator()
		end
	end

	-- when update is downloaded, refresh
	hook.Add("NxShopUpdated", "Update GUI", function()
		if ValidPanel(self) then
			self:Refresh()
		end
	end)
	self:Refresh()
end

function PANEL:SetItem(item)
	self.selectedItem = item
	self.actionMenu:SetItem(item)
	self.walletPanel:SetItem(item)
end

function PANEL:Refresh()
	self.listMenu:Refresh()
	self.actionMenu:Refresh()
	self.walletPanel:Refresh()
end

function PANEL:SetPlayerActive()
	self.actionMenu:SetPlayerActive()
	self.walletPanel:SetPlayerActive()
end

local backgroundrt = GetRenderTarget("shopbackgroundrt025", ScrW() * 0.25, ScrH() * 0.25, false)
local last = SysTime()
local pause = 1/20

function PANEL:Paint(w, h)
	if (SysTime() - last) > pause then
		render.PushRenderTarget(backgroundrt)
			render.Clear(0, 0, 0, 255, true, true)
			render.RenderView {
				w = ScrW(),
				h = ScrH(),
				dopostprocess = false,
			}

			render.BlurRenderTarget(backgroundrt, 4, 4, 0)
		render.PopRenderTarget()

		last = SysTime()
	end

	render.DrawTextureToScreenRect(backgroundrt, -5, -5, w + 10, h + 10)
	--Derma_DrawBackgroundBlur(self, -1)
	surface.SetDrawColor( 10, 10, 10, 200)
	surface.DrawRect( -1, -1, w + 2, h + 2 )

	--[[
	if input.IsKeyDown(KEY_ESCAPE) then
		self:Remove()
		gui.HideGameUI()
		timer.Simple(0, gui.HideGameUI)
	end
	]]

	self.alpha = math.min(1, (self.alpha or 0) + FrameTime() * 2)
	surface.SetAlphaMultiplier(self.alpha)
end

function PANEL:OnRemove()
	--LocalPlayer():SetDSP(0)
end

function PANEL:PerformLayout()
end

derma.DefineControl("NxShop", "", PANEL, "EditablePanel")

-- call commands
function showShop()
	if ValidPanel(nxshop.spawnedShop) then
		nxshop.spawnedShop:Remove()
	end

	easylua.Print("Open nxshop")

	nxshop.spawnedShop = vgui.Create("NxShop")
	local active = nxshop.spawnedShop.listMenu:GetActiveTab()
	if IsValid(active) and active.catclass == "hats" then nxshop.spawnedShop:SetPlayerActive() end
end

nxshop.showShop = showShop

concommand.Add("nxshop", showShop)

hook.Add("RenderScene", "nxshop", function()
	if ValidPanel(nxshop.spawnedShop) then
		render.Clear(0, 0, 0, 255, true, true)
		return true
	end
end)

-- gamemode integration
if not nxshop.hidenxshop then
	local gray = Color(140, 140, 140, 255)
	local bg = Color(151, 12, 12, 255)
	local function Paint(self, w, h)
		local drawFunc = self:GetSkin().tex.TabT_Inactive
		local ok = self:GetSkin().tex.TabT_Active

		if self:GetDisabled() then
			drawFunc(0, 0, w, h, gray)
			return
		elseif self:GetPropertySheet():GetActiveTab() ~= self then
			draw.RoundedBoxEx(4, 0, 0, w, h, color_black, true, true, false, false)
			draw.RoundedBoxEx(4, 1, 1, w - 2, h - 1, bg, true, true, false, false)
			--drawFunc(0, 0, w, h, HSVToColor(RealTime()*256%360, 1, 1))
			return
		end

		ok(0, 0, w, h, bg)
	end

	hook.Add("F4MenuTabs", "NxShop F4Tabs", function()
		local index, handle = DarkRP.addF4MenuTab(DarkRP.getPhrase("F4cars") or "Cars", vgui.Create("DPanel"))
		--handle.Tab.Paint = Paint
		handle.Tab.DoClick = function()
			showShop()
			nxshop.spawnedShop.listMenu:SetActiveTab(nxshop.Categories.cars.tab)
		end

		local index, handle = DarkRP.addF4MenuTab(DarkRP.getPhrase("F4hats") or "Hats", vgui.Create("DPanel"))
		--handle.Tab.Paint = Paint
		handle.Tab.DoClick = function()
			showShop()
			nxshop.spawnedShop.listMenu:SetActiveTab(nxshop.Categories.hats.tab)
		end

		local index, handle = DarkRP.addF4MenuTab(DarkRP.getPhrase("F4premium") or "Premium", vgui.Create("DPanel"))
		handle.Tab.DoClick = showShop
	end)

	--[[
	hook.Add("TTTSettingsTabs", "NxShop Tab", function(pnl)
		local tab = pnl:AddSheet("Shop", vgui.Create("DPanel"), "icon16/heart.png")
		tab.Tab.Paint = Paint
		tab.Tab.DoClick = showShop
	end)

	hook.Add("F2S-F1MenuTabs", "NxShop Tab", function(pnl, parent)
		local tab = pnl:AddSheet("Магазин и Шапки", vgui.Create("DPanel"))
		tab.Tab.Paint = Paint
		tab.Tab.DoClick = showShop
	end)
	]]
end


local PANEL = {}

function PANEL:Init()
	surface.PlaySound("nxserv/hint.wav")

	self:RegisterGamePanel()
	self:MakePopup()
	self:SetAlpha(0)
	self:SetSize(ScrW(), ScrH())
	self:SetSkin("NxShop")

	local frame = self:Add("EditablePanel")
	self.frame = frame
	frame:DockPadding(yscale(400), LargeMargin, yscale(400), LargeMargin)
	frame.Paint = function(s, w, h)
		surface.SetDrawColor(Color(255, 255, 255, 40))
		surface.DrawRect(0, 0, w, h)
	end

	frame:Dock(TOP)
	frame:SetTall(500)

	local lbl = frame:Add("DLabel")
	self.lbl = lbl
	lbl:SetFont("DermaNotDefault")
	lbl:SetText(nxshop.l.open_in_browser)
	lbl:SetWrap(true)
	lbl:SetAutoStretchVertical(true)

	lbl:Dock(TOP)
	lbl:DockMargin(0, 0, 0, LargeMargin)

	local dock = frame:Add("EditablePanel")
	dock:Dock(TOP)
	dock:SetTall(yscale(40))

	local button1 = dock:Add("DButton")
	self.button1 = button1
	button1:Dock(LEFT)
	button1:SetText("A")
	button1:SetFont("DermaNotDefault")
	button1:SetWide(yscale(40))
	button1.DoClick = function() self:Yes() self:Remove() end
	button1:DockMargin(0, 0, LargeMargin, 0)

	local button2 = dock:Add("DButton")
	self.button2 = button2
	button2:Dock(LEFT)
	button2:SetText("B")
	button2:SetFont("DermaNotDefault")
	button2:SetWide(yscale(40))
	button2.DoClick = function() self:No() self:Remove() end
	button2:SetVisible(false)

	self:InvalidateLayout(true)
	--frame:InvalidateChildren(true)
end

function PANEL:Set(msg, title, b1t, b1f, b2t, b2f)
	self.lbl:SetText(msg)

	self.button1:SetText(b1t)
	self.button1:SizeToContents()
	self.button1:SetWide(self.button1:GetWide() + yscale(20))
	self.Yes = b1f or self.Yes

	if b2t then
		self.button2:SetText(b2t)
		self.button2:SetWide(self.button2:GetWide() + yscale(20))
		self.No = b2f or self.No
		self.button2:SetVisible(true)
	end

	self:InvalidateLayout(true)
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

function PANEL:Yes()
end

function PANEL:No()
end

function PANEL:PerformLayout(w, h)
	self.frame:InvalidateChildren(true)
	self.frame:SetTall(select(2, self.frame:ChildrenSize()) + LargeMargin * 0)

	local kid = self:GetChildren()[1]
	self:DockPadding(0, (h - kid:GetTall())/2, 0, 0)
end

derma.DefineControl("NxShopQuery", "", PANEL, "EditablePanel")

function nxshop.Query(...)
	local m = vgui.Create("NxShopQuery")
	m:Set(...)
end

