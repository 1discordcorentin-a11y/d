-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/mines/cl_mines.lua
local NET_MENU = "Mines.Menu"
local NET_START = "Mines.Start"
local NET_REVEAL = "Mines.Reveal"
local NET_REVEAL_RESULT = "Mines.RevealResult"
local NET_CASHOUT = "Mines.Cashout"
local NET_PAYOUT = "Mines.Payout"
local NET_REJECT = "Mines.Reject"
local NET_CHAT = "Mines.ChatMsg"

local pages = {}
local lastPage = "RPCash"
local CLR = Gambling.CLR

local buttonH = 36
local betLabelH = 22
local footerGap = 5

local function GetMenu()
	return Mines._ClientMenu
end

local function SetMenu(fr)
	Mines._ClientMenu = fr
end

local state = {
	inRound = false,
	pendingStart = false,
	bust = false,
	tiles = 25,
	revealedLo = 0,
	revealedHi = 0,
	mineLo = 0,
	mineHi = 0,
	multHundredths = 100,
	stake = 0,
	useTokens = false,
	flips = {},
	statusText = "Place your bet",
}

local function TokensAvailable()
	return Tokens != nil and type(LocalPlayer().GetTokens) == "function"
end

local function FormatMoney(useTokens, amount)
	amount = math.floor(tonumber(amount) or 0)
	if useTokens then
		return string.Comma(amount) .. " tokens"
	end
	return DarkRP.formatMoney(amount)
end

local function BetBounds(useTokens)
	if useTokens then
		return Mines.MinTokenBet, Mines.MaxTokenBet
	end
	return Mines.MinBet, Mines.MaxBet
end

local function FitLabel(label)
	if !IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function GetFooterHeight()
	return buttonH + footerGap + buttonH + footerGap + betLabelH + footerGap + buttonH + 10
end

local function SelectedMineCount(page)
	local lo, hi = Mines.MineBoundsFor(page.gridTiles)
	if !IsValid(page.mineSlider) then return lo end
	return math.Clamp(math.floor(page.mineSlider:GetValue() + 0.5), lo, hi)
end

local function IdleHint(page)
	local m = SelectedMineCount(page)
	return (page.gridTiles - m) .. " gems | " .. m .. " mines - place your bet"
end

local function BoardTiles(page)
	if state.inRound or state.revealedLo != 0 or state.revealedHi != 0 or state.mineLo != 0 or state.mineHi != 0 then
		return state.tiles
	end
	return page.gridTiles
end

local function GridGeometry(w, h, tiles)
	local cols = math.floor(math.sqrt(tiles) + 0.5)
	local pad = 10
	local gap = 4
	local span = gap * (cols - 1)
	local sz = math.min((w - pad * 2 - span) / cols, (h - pad * 2 - span) / cols)
	local ox = (w - (sz * cols + span)) * 0.5
	local oy = (h - (sz * cols + span)) * 0.5
	return cols, sz, gap, ox, oy
end

local function FindNewTile(oldLo, oldHi, newLo, newHi)
	for i = 0, (state.tiles or 40) - 1 do
		if Gambling.MaskHas(newLo, newHi, i) and !Gambling.MaskHas(oldLo, oldHi, i) then
			return i
		end
	end
end

local function DrawTile(idx, x, y, sz, hovered)
	local scale = 1
	local forceBack = false
	local anim = state.flips[idx]
	if anim then
		local t = (CurTime() - anim) / 0.35
		if t >= 1 then
			state.flips[idx] = nil
		else
			scale = math.max(math.abs(math.cos(math.pi * t)), 0.05)
			forceBack = t < 0.5
		end
	end

	local rev = Gambling.MaskHas(state.revealedLo, state.revealedHi, idx)
	local mine = Gambling.MaskHas(state.mineLo, state.mineHi, idx)
	local dw = math.max(sz * scale, 2)
	local dx = x + (sz - dw) * 0.5

	if !forceBack and rev and !mine then
		draw.RoundedBox(0, dx, y, dw, sz, Color(CLR.green.r, CLR.green.g, CLR.green.b, 60))
		surface.SetDrawColor(CLR.green)
	elseif !forceBack and mine then
		draw.RoundedBox(0, dx, y, dw, sz, Color(CLR.red.r, CLR.red.g, CLR.red.b, rev and 160 or 70))
		surface.SetDrawColor(CLR.red)
	else
		draw.RoundedBox(0, dx, y, dw, sz, CLR.card)
		if hovered and state.inRound and !rev then
			surface.SetDrawColor(CLR.accent)
		else
			surface.SetDrawColor(DankUI.Outline)
		end
	end
	surface.DrawOutlinedRect(dx, y, dw, sz, 1)
end

local function LayoutPage(page)
	if !page or !IsValid(page.panel) then return end

	local panel = page.panel
	local pad = 10
	local y = 8

	if IsValid(page.header) then
		FitLabel(page.header)
		page.header:SetPos(pad, y)
		y = page.header.y + page.header:GetTall() + 8
	end

	if IsValid(page.multLabel) then
		FitLabel(page.multLabel)
		page.multLabel:SetPos(pad, y)
		y = page.multLabel.y + page.multLabel:GetTall() + 6
	end

	if IsValid(page.statusLabel) then
		FitLabel(page.statusLabel)
		page.statusLabel:SetPos(pad, y)
		y = page.statusLabel.y + page.statusLabel:GetTall() + 10
	end

	local footerH = GetFooterHeight()
	local contentW = panel:GetWide() - pad * 2
	if IsValid(page.board) then
		page.board:SetPos(pad, y)
		page.board:SetSize(contentW, math.max(80, panel:GetTall() - y - footerH))
	end

	local bottomY = panel:GetTall() - 10

	if IsValid(page.cashOutButton) then
		page.cashOutButton:SetSize(contentW, buttonH)
		bottomY = bottomY - buttonH
		page.cashOutButton:SetPos(pad, bottomY)
	end

	bottomY = bottomY - footerGap

	if IsValid(page.betAmountLabel) then
		FitLabel(page.betAmountLabel)
		page.betAmountLabel:SetWide(math.min(contentW, page.betAmountLabel:GetWide()))
		bottomY = bottomY - page.betAmountLabel:GetTall()
		page.betAmountLabel:SetPos(pad, bottomY)
	end

	bottomY = bottomY - footerGap

	if IsValid(page.betButton) and IsValid(page.betEntry) then
		local halfW = (contentW - footerGap) / 2
		bottomY = bottomY - buttonH
		page.betButton:SetSize(halfW, buttonH)
		page.betButton:SetPos(pad, bottomY)
		page.betEntry:SetSize(halfW, buttonH)
		page.betEntry:SetPos(pad + halfW + footerGap, bottomY)
	end

	bottomY = bottomY - footerGap - buttonH

	local x = pad
	for _, btn in ipairs(page.gridButtons or {}) do
		if IsValid(btn) then
			btn:SetSize(60, buttonH)
			btn:SetPos(x, bottomY)
			x = x + 60 + footerGap
		end
	end

	if IsValid(page.mineSlider) then
		page.mineSlider:SetSize(math.max(120, panel:GetWide() - pad - x), buttonH)
		page.mineSlider:SetPos(x, bottomY)
	end
end

local function UpdateBetAmountLabel(page)
	if !IsValid(page.betAmountLabel) then return end

	local minBet, maxBet = BetBounds(page.useTokens)
	local amount = page.betAmount or 0
	local maxText = FormatMoney(page.useTokens, maxBet)

	if amount > 0 then
		page.betAmountLabel:SetText("Bet: " .. FormatMoney(page.useTokens, amount) .. " (max " .. maxText .. ")")
	else
		page.betAmountLabel:SetText("Min " .. FormatMoney(page.useTokens, minBet) .. " | Max " .. maxText)
	end
end

local function UpdatePage(page)
	if !page or !page.built then return end

	local payout = Gambling.Payout(state.stake, state.multHundredths)
	local payStr = FormatMoney(state.useTokens, payout)

	if IsValid(page.multLabel) then
		local text = string.format("%.2fx", state.multHundredths / 100)
		if state.inRound then
			text = text .. " - " .. payStr
			page.multLabel:SetColor(CLR.green)
		elseif state.bust then
			page.multLabel:SetColor(CLR.red)
		else
			page.multLabel:SetColor(color_white)
		end
		page.multLabel:SetText(text)
	end

	if IsValid(page.statusLabel) then
		page.statusLabel:SetText(state.statusText)
	end

	local idle = !state.inRound and !state.pendingStart
	if IsValid(page.betEntry) then page.betEntry:SetEnabled(idle) end
	if IsValid(page.betButton) then page.betButton:SetEnabled(idle) end
	if IsValid(page.mineSlider) then page.mineSlider:SetEnabled(idle) end
	for _, btn in ipairs(page.gridButtons or {}) do
		if IsValid(btn) then btn:SetEnabled(idle) end
	end

	if IsValid(page.cashOutButton) then
		local canCash = state.inRound and Gambling.MaskCount(state.revealedLo, state.revealedHi) >= 1
		page.cashOutButton:SetEnabled(canCash)
		if canCash then
			page.cashOutButton:SetText("Cash out (" .. payStr .. ")")
		else
			page.cashOutButton:SetText("Cash out")
		end
	end

	LayoutPage(page)
end

local function UpdateAll()
	for _, page in pairs(pages) do
		UpdatePage(page)
	end
end

local function SubmitStart(page)
	if state.inRound or state.pendingStart then return end

	local minBet, maxBet = BetBounds(page.useTokens)
	local amount = page.betAmount
	if !amount or amount <= 0 then
		Cloud.Notify("Enter a valid bet amount.")
		return
	end
	if amount < minBet or amount > maxBet then
		Cloud.Notify("Amount must be between " .. FormatMoney(page.useTokens, minBet) .. " and " .. FormatMoney(page.useTokens, maxBet) .. ".")
		return
	end

	state.pendingStart = true
	state.statusText = "Starting round..."

	net.Start(NET_START)
	net.WriteBool(page.useTokens)
	net.WriteUInt(math.floor(amount), 32)
	net.WriteUInt(page.gridTiles, 8)
	net.WriteUInt(SelectedMineCount(page), 8)
	net.SendToServer()

	UpdateAll()
end

local function BuildPage(page)
	if !page or !IsValid(page.panel) or page.built then return end

	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, page.name, "dank_ui.medium")
	page.multLabel = DankUI.CreateLabel(panel, "1.00x", "dank_ui.large")
	page.statusLabel = DankUI.CreateLabel(panel, state.statusText, "dank_ui.small")

	page.betAmountLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.betAmountLabel:SetTextColor(DankUI.TextColor)

	page.gridTiles = Mines.GridSizes[1]
	local minBet = BetBounds(page.useTokens)
	page.betAmount = minBet

	page.board = vgui.Create("DPanel", panel)
	page.board.Paint = function(pnl, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)

		local tiles = BoardTiles(page)
		local cols, sz, gap, ox, oy = GridGeometry(w, h, tiles)
		if sz < 4 then return end

		local mx, my = pnl:CursorPos()
		for i = 0, tiles - 1 do
			local x = ox + (i % cols) * (sz + gap)
			local y = oy + math.floor(i / cols) * (sz + gap)
			local hovered = mx >= x and mx <= x + sz and my >= y and my <= y + sz
			DrawTile(i, x, y, sz, hovered)
		end
	end
	page.board.OnMousePressed = function(pnl, code)
		if code != MOUSE_LEFT or !state.inRound then return end

		local w, h = pnl:GetSize()
		local tiles = BoardTiles(page)
		local cols, sz, gap, ox, oy = GridGeometry(w, h, tiles)
		local mx, my = pnl:CursorPos()

		for i = 0, tiles - 1 do
			local x = ox + (i % cols) * (sz + gap)
			local y = oy + math.floor(i / cols) * (sz + gap)
			if mx >= x and mx <= x + sz and my >= y and my <= y + sz then
				if !Gambling.MaskHas(state.revealedLo, state.revealedHi, i) then
					net.Start(NET_REVEAL)
					net.WriteUInt(i, 8)
					net.SendToServer()
				end
				return
			end
		end
	end

	page.gridButtons = {}
	for _, n in ipairs(Mines.GridSizes) do
		local btn = vgui.Create("DButton", panel)
		btn:SetText(tostring(n))
		btn.Selected = n == page.gridTiles
		btn.DoClick = function()
			if state.inRound or state.pendingStart then return end
			page.gridTiles = n
			for _, b in ipairs(page.gridButtons) do
				b.Selected = b == btn
			end
			local lo, hi = Mines.MineBoundsFor(n)
			page.mineSlider:SetMin(lo)
			page.mineSlider:SetMax(hi)
			page.mineSlider:SetValue(math.Clamp(math.floor(page.mineSlider:GetValue() + 0.5), lo, hi))
			state.revealedLo, state.revealedHi = 0, 0
			state.mineLo, state.mineHi = 0, 0
			state.multHundredths = 100
			state.bust = false
			state.flips = {}
			state.statusText = IdleHint(page)
			UpdateAll()
		end
		page.gridButtons[#page.gridButtons + 1] = btn
	end

	page.mineSlider = vgui.Create("DNumSlider", panel)
	page.mineSlider:SetText("Mines")
	page.mineSlider:SetDecimals(0)
	if IsValid(page.mineSlider.Scratch) then
		page.mineSlider.Scratch:SetVisible(false)
		page.mineSlider.Scratch:SetMouseInputEnabled(false)
	end
	if IsValid(page.mineSlider.Label) then
		page.mineSlider.Label:SetMouseInputEnabled(false)
	end
	local lo, hi = Mines.MineBoundsFor(page.gridTiles)
	page.mineSlider:SetMin(lo)
	page.mineSlider:SetMax(hi)
	page.mineSlider:SetValue(Mines.DefaultMineCount(page.gridTiles))
	page.mineSlider.OnValueChanged = function()
		if !page.built or state.inRound or state.pendingStart then return end
		state.statusText = IdleHint(page)
		if IsValid(page.statusLabel) then
			page.statusLabel:SetText(state.statusText)
			FitLabel(page.statusLabel)
		end
	end

	page.betEntry = vgui.Create("DTextEntry", panel)
	page.betEntry:SetNumeric(true)
	page.betEntry:SetValue(tostring(page.betAmount))
	page.betEntry:SetUpdateOnType(true)
	page.betEntry.OnValueChange = function(_, v)
		page.betAmount = math.floor(tonumber(v) or 0)
		UpdateBetAmountLabel(page)
	end
	page.betEntry.OnEnter = function()
		SubmitStart(page)
	end

	page.betButton = vgui.Create("DButton", panel)
	page.betButton:SetText("Start round")
	page.betButton:SetEnabled(false)
	page.betButton.DoClick = function()
		SubmitStart(page)
	end

	page.cashOutButton = vgui.Create("DButton", panel)
	page.cashOutButton:SetText("Cash out")
	page.cashOutButton:SetEnabled(false)
	page.cashOutButton.DoClick = function()
		net.Start(NET_CASHOUT)
		net.SendToServer()
	end

	panel.PerformLayout = function()
		LayoutPage(page)
	end

	page.built = true
	UpdateBetAmountLabel(page)
	UpdatePage(page)
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	pages = {}
	pages["RPCash"] = {name = "RPCash", useTokens = false, order = 1, panel = false, built = false}
	if TokensAvailable() then
		pages["TKN"] = {name = "TKN", useTokens = true, order = 2, panel = false, built = false}
	end

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Mines")
	if !pages[lastPage] then lastPage = "RPCash" end
	menu:SetLastPage(lastPage)
	menu.OnNewPage = function(_, title)
		lastPage = title
	end

	for name, page in SortedPairsByMemberValue(pages, "order") do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(name, panel)
		page.panel = panel
		BuildPage(page)
	end
end

local function ApplySnapshot(snap)
	state.inRound = true
	state.pendingStart = false
	state.bust = false
	state.tiles = snap.tiles
	state.revealedLo, state.revealedHi = snap.revealedLo, snap.revealedHi
	state.mineLo, state.mineHi = 0, 0
	state.multHundredths = snap.multHundredths
	state.stake = snap.stake
	state.useTokens = snap.useTokens
	state.flips = {}
	state.statusText = "Round active - pick tiles (" .. snap.mineCount .. " mines)"

	for _, page in pairs(pages) do
		if page.built then
			page.gridTiles = snap.tiles
			for _, b in ipairs(page.gridButtons) do
				b.Selected = tonumber(b:GetText()) == snap.tiles
			end
			local lo, hi = Mines.MineBoundsFor(snap.tiles)
			if IsValid(page.mineSlider) then
				page.mineSlider:SetMin(lo)
				page.mineSlider:SetMax(hi)
				page.mineSlider:SetValue(math.Clamp(snap.mineCount, lo, hi))
			end
			if page.useTokens == snap.useTokens and IsValid(page.betEntry) then
				page.betEntry:SetValue(tostring(snap.stake))
			end
		end
	end

	UpdateAll()
end

net.Receive(NET_MENU, function()
	local snap
	if net.ReadBool() then
		local tiles = math.Clamp(net.ReadUInt(8), 1, 40)
		snap = {
			tiles = tiles,
			mineCount = math.Clamp(net.ReadUInt(8), 1, math.max(tiles - 1, 1)),
			revealedLo = net.ReadUInt(32),
			revealedHi = net.ReadUInt(8),
			multHundredths = net.ReadUInt(32),
			stake = net.ReadUInt(32),
			useTokens = net.ReadBool(),
		}
	end

	if !IsValid(GetMenu()) then
		if snap and snap.useTokens and TokensAvailable() then
			lastPage = "TKN"
		end
		SetupMenu()
	end

	if snap then
		ApplySnapshot(snap)
	elseif state.inRound then
		state.inRound = false
		state.pendingStart = false
		state.statusText = "No active round on the server"
		UpdateAll()
	end
end)

net.Receive(NET_REVEAL_RESULT, function()
	local safe = net.ReadBool()
	if safe then
		local multH = net.ReadUInt(32)
		local revLo = net.ReadUInt(32)
		local revHi = net.ReadUInt(8)
		local idx = FindNewTile(state.revealedLo, state.revealedHi, revLo, revHi)
		state.revealedLo, state.revealedHi = revLo, revHi
		state.multHundredths = multH
		state.statusText = "Safe - cash out or keep going"
		if idx then state.flips[idx] = CurTime() end
	else
		local mineLo = net.ReadUInt(32)
		local mineHi = net.ReadUInt(8)
		local revLo = net.ReadUInt(32)
		local revHi = net.ReadUInt(8)
		local idx = FindNewTile(state.revealedLo, state.revealedHi, revLo, revHi)
		state.mineLo, state.mineHi = mineLo, mineHi
		state.revealedLo, state.revealedHi = revLo, revHi
		state.inRound = false
		state.bust = true
		state.statusText = "Mine hit - round lost"
		if idx then state.flips[idx] = CurTime() end
	end
	UpdateAll()
end)

net.Receive(NET_PAYOUT, function()
	local multH = net.ReadUInt(32)
	local payout = net.ReadUInt(32)
	local useTokens = net.ReadBool()
	state.inRound = false
	state.pendingStart = false
	state.bust = false
	state.multHundredths = multH
	state.statusText = "Cashed out " .. FormatMoney(useTokens, payout) .. " at " .. string.format("%.2f", multH / 100) .. "x"
	UpdateAll()
end)

net.Receive(NET_REJECT, function()
	local reason = net.ReadString()
	chat.AddText(CLR.gold, "Mines | ", color_white, reason)
	state.pendingStart = false
	if !state.inRound then
		state.statusText = reason
	end
	UpdateAll()
end)

net.Receive(NET_CHAT, function()
	chat.AddText(CLR.gold, "Mines | ", color_white, net.ReadString())
end)

if IsValid(Mines._ClientMenu) then
	Mines._ClientMenu:Remove()
	Mines._ClientMenu = nil
	pages = {}
end

