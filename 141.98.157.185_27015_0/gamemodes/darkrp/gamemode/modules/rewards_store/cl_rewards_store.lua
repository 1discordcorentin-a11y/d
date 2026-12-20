-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rewards_store/cl_rewards_store.lua
local LAST_PAGE = "RP Cash"

local state = {
	rp_spent = 0,
	rp_remaining = 0,
	gang_name = "",
	gang_spent = 0,
	gang_remaining = 0,
	gang_id = nil,
	rp_session_purchased = {},
}

local menu
local rpBalanceLabel
local rpBalanceSub
local rpBalanceDetail
local gangBalanceLabel
local gangBalanceSub
local gangBalanceDetail
local rpScroll
local gangScroll

local CARD_R = 10
local BTN_R = 6
local MUTED = Color(168, 170, 178, 230)
local CARD = Color(48, 50, 56, 255)
local CARD_HOVER = Color(56, 58, 66, 255)
local PRICE_WELL = Color(34, 36, 42, 245)
local STRIP_BG = Color(38, 40, 46, 255)
local STRIP_BOTTOM_RESERVE = 14
local STRIP_ACCENT_H = 4
local BUY = Color(235, 140, 0, 255)
local BUY_HOVER = Color(245, 155, 30, 255)
local BUY_DISABLED = Color(90, 90, 95, 220)
local CARD_LOCKED = Color(40, 41, 46, 252)

local function priceLabelRP(price)
	return DarkRP.formatMoney(math.floor(tonumber(price) or 0))
end

local function priceLabelGang(price)
	local n = math.floor(tonumber(price) or 0)
	return tostring(n) .. " prestige pt" .. (n == 1 and "" or "s")
end

local function shorten(text, maxLen)
	text = text or ""
	if #text <= maxLen then return text end
	return string.sub(text, 1, maxLen - 3) .. "..."
end

local function rewardsCostLine(tabIdx, item)
	return tabIdx == 0 and ("Cost: " .. priceLabelRP(item.price)) or ("Cost: " .. priceLabelGang(item.price))
end

local ROW_PAD = 16
local ROW_BUY_W = 100
local ROW_GAP_BUY = 22
local ROW_MIN_TITLE_W = 200
local ROW_COST_INNER_PAD = 24
local ROW_COST_PAD_X = 12

local function uniformPriceBoxWidth(scroll, list, tabIdx)
	local rowW = math.max(360, scroll:GetWide() - 8)
	local maxAllowed = rowW - ROW_PAD - ROW_BUY_W - ROW_GAP_BUY - ROW_PAD - ROW_MIN_TITLE_W
	maxAllowed = math.max(156, maxAllowed)
	local maxNeed = 156
	surface.SetFont("dank_ui.small")
	for _, item in ipairs(list or {}) do
		local tw = select(1, surface.GetTextSize(rewardsCostLine(tabIdx, item)))
		maxNeed = math.max(maxNeed, tw + ROW_COST_INNER_PAD)
	end
	return math.min(maxNeed, maxAllowed)
end

local function addOfferRow(scroll, item, tabIdx, fixedPriceW)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(92)
	row:SetWide(math.max(360, scroll:GetWide() - 8))
	row.Hovered = false
	row.BuyLocked = false
	function row:OnCursorEntered()
		self.Hovered = true
	end
	function row:OnCursorExited()
		self.Hovered = false
	end

	local price = math.floor(tonumber(item.price) or 0)
	local function rowBuyLocked()
		local canAfford = tabIdx == 0 and state.rp_remaining >= price
			or (tabIdx == 1 and state.gang_id ~= nil and state.gang_remaining >= price)
		local bought = tabIdx == 0 and state.rp_session_purchased and state.rp_session_purchased[item.id]
		return not canAfford or bought
	end

	row.Paint = function(s, w, h)
		local locked = s.BuyLocked
		local bg
		if locked then
			bg = CARD_LOCKED
		else
			bg = s.Hovered and CARD_HOVER or CARD
		end
		draw.RoundedBox(CARD_R, 0, 0, w, h, bg)
		local accent = locked and MUTED or (DankUI.CloudBlue or Color(133, 212, 250, 255))
		surface.SetDrawColor(accent)
		surface.DrawRect(0, 10, 4, h - 20)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local title = DankUI.CreateLabel(row, item.name or item.id, "dank_ui.medium")
	title:SetPos(18, 14)
	title:SetTextColor(DankUI.TextColor)
	title:SetPaintBackground(false)

	local desc = DankUI.CreateLabel(row, shorten(item.desc, 200), "dank_ui.small")
	desc:SetPos(18, 42)
	desc:SetTextColor(MUTED)
	desc:SetPaintBackground(false)

	local priceBox = vgui.Create("DPanel", row)
	priceBox.Paint = function(s, pw, ph)
		draw.RoundedBox(6, 0, 0, pw, ph, PRICE_WELL)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, pw, ph)
	end

	local costLbl = DankUI.CreateLabel(priceBox, "", "dank_ui.small")
	costLbl:SetTextColor(MUTED)
	costLbl:SetPaintBackground(false)
	costLbl:SetWrap(true)
	costLbl:SetAutoStretchVertical(true)

	local buy = vgui.Create("DButton", row)
	buy:SetText("")
	buy:SetCursor("hand")
	buy:SetPaintBackground(false)
	buy:SetPaintBorderEnabled(false)
	buy.Paint = function(s, bw, bh)
		local en = s:IsEnabled()
		local hov = en and s:IsHovered()
		local col = not en and BUY_DISABLED or (hov and BUY_HOVER or BUY)
		draw.RoundedBox(BTN_R, 0, 0, bw, bh, col)
		surface.SetDrawColor(Color(0, 0, 0, hov and 50 or 35))
		surface.DrawOutlinedRect(0, 0, bw, bh)
		draw.SimpleText("Buy", "dank_ui.small", bw / 2, bh / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	row.PerformLayout = function(s)
		local rw, rh = s:GetWide(), s:GetTall()
		local buyH = 40

		costLbl:SetText(rewardsCostLine(tabIdx, item))

		s.BuyLocked = rowBuyLocked()
		buy:SetEnabled(not s.BuyLocked)

		buy:SetSize(ROW_BUY_W, buyH)
		buy:SetPos(rw - ROW_PAD - ROW_BUY_W, rh / 2 - buyH / 2)

		local maxPriceHere = math.max(156, rw - ROW_PAD - ROW_BUY_W - ROW_GAP_BUY - ROW_PAD - ROW_MIN_TITLE_W)
		local priceW = math.min(fixedPriceW, maxPriceHere)
		priceBox:SetSize(priceW, rh - 24)
		priceBox:SetPos(rw - ROW_PAD - ROW_BUY_W - ROW_GAP_BUY - priceW, 12)

		local innerW = math.max(1, priceW - ROW_COST_INNER_PAD)
		costLbl:SetWrap(true)
		costLbl:SetWide(innerW)
		costLbl:SizeToContentsY()

		local _, ph = priceBox:GetSize()
		local costH = costLbl:GetTall()
		local startY = math.max(6, (ph - costH) / 2)
		costLbl:SetPos(ROW_COST_PAD_X, startY)

		local textMax = priceBox:GetX() - ROW_PAD - 8
		desc:SetWide(math.max(100, textMax - 4))
		title:SetWide(math.max(100, textMax - 4))
	end
	row:InvalidateLayout(true)

	buy.DoClick = function()
		if not buy:IsEnabled() then return end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Buy " .. (item.name or item.id) .. " for " .. rewardsCostLine(tabIdx, item) .. "?")
		confirm.OnYes = function()
			confirm:Remove()
			if not buy:IsEnabled() then return end
			net.Start("RewardsStore.Buy")
				net.WriteUInt(tabIdx, 2)
				net.WriteString(item.id)
			net.SendToServer()
		end
	end

	scroll:AddItem(row)
end

local function fillScroll(scroll, list, tabIdx)
	if not IsValid(scroll) then return end
	scroll:Reset()
	scroll:SetPadding(12)
	scroll:SetSpacing(12)
	local fixedPriceW = uniformPriceBoxWidth(scroll, list, tabIdx)
	for _, item in ipairs(list or {}) do
		addOfferRow(scroll, item, tabIdx, fixedPriceW)
	end
	scroll:InvalidateLayout(true)
end

local function layoutBalanceStrip(strip, subLbl, valLbl, detailLbl)
	if not IsValid(strip) or not IsValid(subLbl) or not IsValid(valLbl) then return end
	local sw, sh = strip:GetWide(), strip:GetTall()
	if sw < 32 or sh < 32 then return end

	local padX = 16
	local padTop = 10
	local textBottomMax = sh - STRIP_BOTTOM_RESERVE

	subLbl:SetPos(padX, padTop)
	subLbl:SizeToContents()

	local gap = 4
	local vy = padTop + subLbl:GetTall() + gap
	valLbl:SetPos(padX, vy)
	valLbl:SizeToContents()

	local bottom = valLbl:GetY() + valLbl:GetTall()
	if IsValid(detailLbl) and detailLbl:IsVisible() and detailLbl:GetText() ~= "" then
		detailLbl:SetPos(padX, bottom + gap)
		detailLbl:SizeToContents()
		bottom = detailLbl:GetY() + detailLbl:GetTall()
	end

	if bottom > textBottomMax then
		local lift = bottom - textBottomMax
		if IsValid(detailLbl) and detailLbl:IsVisible() then
			detailLbl:SetPos(padX, math.max(valLbl:GetY() + valLbl:GetTall() + 2, detailLbl:GetY() - lift))
			bottom = detailLbl:GetY() + detailLbl:GetTall()
		end
		valLbl:SetPos(padX, math.max(padTop + subLbl:GetTall() + 2, valLbl:GetY() - lift))
	end
end

local function refreshPanels()
	if not IsValid(menu) then return end
	if IsValid(rpBalanceLabel) and IsValid(rpBalanceDetail) then
		rpBalanceLabel:SetText("Remaining: " .. DarkRP.formatMoney(state.rp_remaining))
		rpBalanceLabel:SizeToContents()
		rpBalanceDetail:SetText("Spent: " .. DarkRP.formatMoney(state.rp_spent))
		rpBalanceDetail:SizeToContents()
		rpBalanceDetail:SetVisible(true)
		local rpStrip = rpBalanceLabel:GetParent()
		if IsValid(rpStrip) then rpStrip:InvalidateLayout(true) end
	end
	if IsValid(gangBalanceLabel) and IsValid(gangBalanceSub) and IsValid(gangBalanceDetail) then
		local nm = state.gang_name ~= "" and shorten(state.gang_name, 36) or "-"
		gangBalanceSub:SetText(state.gang_id ~= nil and ("Gang: " .. nm) or "No legacy owner gang row")
		gangBalanceSub:SizeToContents()
		gangBalanceLabel:SetText("Remaining: " .. tostring(state.gang_remaining) .. " prestige pt" .. (state.gang_remaining == 1 and "" or "s"))
		gangBalanceLabel:SizeToContents()
		gangBalanceDetail:SetText("Spent: " .. tostring(state.gang_spent) .. " prestige pt" .. (state.gang_spent == 1 and "" or "s"))
		gangBalanceDetail:SizeToContents()
		gangBalanceDetail:SetVisible(true)
		local gStrip = gangBalanceLabel:GetParent()
		if IsValid(gStrip) then gStrip:InvalidateLayout(true) end
	end
	fillScroll(rpScroll, RewardsStore.RPItems, 0)
	fillScroll(gangScroll, RewardsStore.GangItems, 1)
end

local function makeBalanceStrip(parent, tabIndex)
	local strip = vgui.Create("DPanel", parent)
	strip:SetTall(92)
	strip.Paint = function(s, sw, sh)
		if sw < 2 or sh < 2 then return end
		draw.RoundedBox(CARD_R, 0, 0, sw, sh, STRIP_BG)
		surface.SetDrawColor(DankUI.CloudBlue or Color(133, 212, 250, 200))
		surface.DrawRect(0, sh - STRIP_ACCENT_H, sw, STRIP_ACCENT_H)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, sw, sh)
	end

	local sub = DankUI.CreateLabel(strip, tabIndex == 0 and "Legacy wallet (snapshot)" or "Legacy prestige (snapshot)", "dank_ui.small")
	sub:SetTextColor(MUTED)
	sub:SetPaintBackground(false)
	local val = DankUI.CreateLabel(strip, "", "dank_ui.medium")
	val:SetTextColor(DankUI.TextColor)
	val:SetPaintBackground(false)
	local detail = DankUI.CreateLabel(strip, "", "dank_ui.small")
	detail:SetTextColor(MUTED)
	detail:SetPaintBackground(false)

	strip.PerformLayout = function(s)
		layoutBalanceStrip(s, sub, val, detail)
	end

	if tabIndex == 0 then
		rpBalanceSub = sub
		rpBalanceLabel = val
		rpBalanceDetail = detail
	else
		gangBalanceSub = sub
		gangBalanceLabel = val
		gangBalanceDetail = detail
	end

	return strip
end

local function createMenuShell()
	local w, h = math.Clamp(ScrW() * 0.58, 600, 1180), math.Clamp(ScrH() * 0.74, 460, 940)
	menu = vgui.Create("dank_ui.top_menu")
	menu:SetTitle("Legacy rewards")
	menu:SetSize(w, h)
	menu:Center()
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(_, title)
		LAST_PAGE = title
	end
	menu.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			self:Close()
		end
	end

	local function makeTab(tabIndex)
		local pnl = vgui.Create("DPanel", menu)
		pnl:SetSkin("material_dark")
		pnl.Paint = function(s, pw, ph)
			draw.RoundedBox(0, 0, 0, pw, ph, Color(22, 23, 26, 90))
		end

		local strip = makeBalanceStrip(pnl, tabIndex)

		local scrollHolder = vgui.Create("DPanel", pnl)
		scrollHolder.Paint = nil

		local scroll = vgui.Create("dank_ui.scroll", scrollHolder)
		scroll:SetPos(0, 0)
		if tabIndex == 0 then
			rpScroll = scroll
		else
			gangScroll = scroll
		end

		pnl.PerformLayout = function(s, pw, ph)
			local top = 10
			local margin = 14
			strip:SetWide(pw - margin * 2)
			strip:SetPos(margin, top)
			top = top + strip:GetTall() + 12
			scrollHolder:SetPos(margin, top)
			scrollHolder:SetSize(pw - margin * 2, ph - top - 10)
			if IsValid(scroll) then
				scroll:SetSize(scrollHolder:GetWide(), scrollHolder:GetTall())
			end
		end

		return pnl
	end

	menu:AddPage("RP Cash", makeTab(0))
	menu:AddPage("Gangs", makeTab(1))
end

local function requestRewardsData()
	net.Start("RewardsStore.Request")
	net.SendToServer()
end

local function openRewardsMenu()
	if IsValid(menu) then
		menu:MakePopup()
		menu:Center()
		requestRewardsData()
		return
	end

	createMenuShell()
	menu:MakePopup()
	menu:Center()
	requestRewardsData()
end

net.Receive("RewardsStore.Data", function()
	state.rp_spent = net.ReadUInt(32)
	state.rp_remaining = net.ReadUInt(32)
	state.gang_name = net.ReadString()
	state.gang_spent = net.ReadUInt(32)
	state.gang_remaining = net.ReadUInt(32)
	if net.ReadBool() then
		state.gang_id = net.ReadUInt(32)
	else
		state.gang_id = nil
	end

	local justBought = net.ReadString() or ""
	if justBought ~= "" then
		state.rp_session_purchased[justBought] = true
	end

	if not IsValid(menu) then
		createMenuShell()
		menu:MakePopup()
		menu:Center()
	end
	refreshPanels()
end)

concommand.Add("rewards_store", function()
	openRewardsMenu()
end)

concommand.Add("legacy_grant_reward", function(_, _, args)
	if not args[1] or not args[2] or not args[3] then
		chat.AddText(Color(220, 80, 80), "Usage: legacy_grant_reward <player> <rp|gang> <item_id>")
		return
	end
	net.Start("RewardsStore.AdminGrant")
		net.WriteString(tostring(args[1]))
		net.WriteString(tostring(args[2]))
		net.WriteString(tostring(args[3]))
	net.SendToServer()
end)

concommand.Add("_rewards_test_gang_manual_discord", function(_, _, args)
	local itemId = tostring(args[1] or "legacy_gang_workshop_weapon")
	if #itemId > 64 then return end
	net.Start("RewardsStore.TestGangManualDiscord")
		net.WriteString(itemId)
		net.WriteString(tostring(args[2] or ""))
	net.SendToServer()
end)

