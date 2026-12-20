-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/keno/cl_keno.lua
local pages = {}
local lastPage = "RPCash"
local inRound = false

local CLR = Gambling.CLR
local buttonH = 36
local betLabelH = 22
local footerGap = 5

local function GetMenu()
	return Keno._ClientMenu
end

local function SetMenu(fr)
	Keno._ClientMenu = fr
end

local function GetFooterHeight()
	return buttonH + footerGap + betLabelH + footerGap + buttonH + 10
end

local function TokensAvailable()
	return Tokens != nil and type(LocalPlayer().GetTokens) == "function"
end

local function FitLabel(label)
	if !IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function FormatMult(multH)
	multH = math.floor(tonumber(multH) or 0)
	return string.format("%d.%02dx", math.floor(multH / 100), multH % 100)
end

local function GetBetBounds(page)
	if page.useTokens then
		return Keno.MinTokenBet, Keno.MaxTokenBet
	end
	return Keno.MinBet, Keno.MaxBet
end

local function FormatMoney(page, amount)
	amount = math.floor(tonumber(amount) or 0)
	if page.useTokens then
		return string.Comma(amount) .. " tokens"
	end
	return DarkRP.formatMoney(amount)
end

local function GetPicksCount(page)
	return Gambling.MaskCount(page.picksLo or 0, page.picksHi or 0)
end

local function SetStatus(page, txt)
	if !IsValid(page.statusLabel) then return end
	page.statusLabel:SetText(txt)
	FitLabel(page.statusLabel)
end

local function UpdateBetAmountLabel(page)
	if !IsValid(page.betAmountLabel) then return end
	local minBet, maxBet = GetBetBounds(page)
	local amount = page.betAmount or 0
	local maxText = FormatMoney(page, maxBet)
	if amount > 0 then
		page.betAmountLabel:SetText("Bet: " .. FormatMoney(page, amount) .. " (max " .. maxText .. ")")
	else
		page.betAmountLabel:SetText("Min " .. FormatMoney(page, minBet) .. " | Max " .. maxText)
	end
	FitLabel(page.betAmountLabel)
end

local function UpdateControls(page)
	if IsValid(page.playButton) then
		page.playButton:SetEnabled(!inRound)
	end
	if IsValid(page.randomButton) then
		page.randomButton:SetEnabled(!inRound)
	end
	if IsValid(page.betEntry) then
		page.betEntry:SetEnabled(!inRound)
	end
	for _, b in ipairs(page.riskButtons or {}) do
		if IsValid(b) then
			b:SetEnabled(!inRound)
		end
	end
	for _, t in ipairs(page.tiles or {}) do
		if IsValid(t) then
			t:SetEnabled(!inRound)
		end
	end
end

local function UpdateAllControls()
	for _, page in pairs(pages) do
		if page.built then
			UpdateControls(page)
		end
	end
end

local function ShowRevealSummary(reveal)
	if !reveal or !reveal.summary then return end
	chat.AddText(Gambling.CLR.gold, "Keno | ", color_white, reveal.summary)
	reveal.summary = nil
end

local function UpdateMultLabel(page)
	if !IsValid(page.multLabel) then return end
	local r = page.reveal
	if r and r.done then
		page.multLabel:SetText(FormatMult(r.multH))
		page.multLabel:SetColor(r.payout > 0 and CLR.green or CLR.red)
	else
		local picks = GetPicksCount(page)
		if picks < Keno.MinPicks then
			page.multLabel:SetText("-")
		else
			page.multLabel:SetText(FormatMult(Keno.MaxHundredthsForPicks(page.riskIdx or 0, picks)))
		end
		page.multLabel:SetColor(color_white)
	end
	FitLabel(page.multLabel)
end

local function AddPayRow(page, text)
	local row = vgui.Create("DPanel")
	row:SetTall(32)
	row.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local lbl = DankUI.CreateLabel(row, text, "dank_ui.small")
	lbl:SetPos(10, 6)
	page.scroll:AddItem(row)
end

local function RebuildPaytable(page)
	if !IsValid(page.scroll) then return end
	page.scroll:Reset()
	local picks = GetPicksCount(page)
	if picks < Keno.MinPicks then
		AddPayRow(page, "Pick numbers to see payouts")
		return
	end
	for hits = picks, 0, -1 do
		AddPayRow(page, hits .. "/" .. picks .. " hits - " .. FormatMult(Keno.GetPayoutHundredths(page.riskIdx or 0, picks, hits)))
	end
end

local function TileRevealed(page, idx)
	if !Gambling.MaskHas(page.drawnLo or 0, page.drawnHi or 0, idx) then return false end
	local r = page.reveal
	if !r then return true end
	for i = 1, math.min(r.shown or 0, #r.order) do
		if r.order[i] == idx then return true end
	end
	return false
end

local function PaintTile(s, w, h)
	local page = s._page
	local picked = Gambling.MaskHas(page.picksLo or 0, page.picksHi or 0, s._idx)
	local revealed = TileRevealed(page, s._idx)
	if revealed and picked then
		draw.RoundedBox(0, 0, 0, w, h, CLR.green)
	elseif picked then
		draw.RoundedBox(0, 0, 0, w, h, CLR.accent)
	else
		draw.RoundedBox(0, 0, 0, w, h, CLR.card)
	end
	if revealed and !picked then
		surface.SetDrawColor(CLR.red)
	else
		surface.SetDrawColor(DankUI.Outline)
	end
	surface.DrawOutlinedRect(0, 0, w, h)
	local tc = CLR.textDim
	if picked then
		tc = CLR.white
	elseif revealed then
		tc = CLR.red
	end
	draw.SimpleText(tostring(s._idx + 1), "dank_ui.small", w * 0.5, h * 0.5, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function ToggleTile(page, idx)
	if inRound then return end
	if Gambling.MaskHas(page.picksLo or 0, page.picksHi or 0, idx) then
		if idx < 32 then
			page.picksLo = bit.band(page.picksLo or 0, bit.bnot(bit.lshift(1, idx))) % 4294967296
		else
			page.picksHi = bit.band(page.picksHi or 0, bit.bnot(bit.lshift(1, idx - 32))) % 4294967296
		end
	else
		if GetPicksCount(page) >= Keno.MaxPicks then return end
		page.picksLo, page.picksHi = Gambling.MaskSet(page.picksLo or 0, page.picksHi or 0, idx)
	end
	page.drawnLo, page.drawnHi = 0, 0
	page.reveal = nil
	local picks = GetPicksCount(page)
	if picks > 0 then
		SetStatus(page, picks .. "/" .. Keno.MaxPicks .. " numbers picked")
	else
		SetStatus(page, "Pick " .. Keno.MinPicks .. "-" .. Keno.MaxPicks .. " numbers")
	end
	RebuildPaytable(page)
	UpdateMultLabel(page)
end

local function RandomizePicks(page)
	if inRound then return end
	local count = GetPicksCount(page)
	if count < Keno.MinPicks then
		count = Keno.MaxPicks
	end
	local pool = {}
	for idx = 0, Keno.PoolSize - 1 do
		pool[idx + 1] = idx
	end
	page.picksLo, page.picksHi = 0, 0
	for _ = 1, count do
		local idx = table.remove(pool, math.random(#pool))
		page.picksLo, page.picksHi = Gambling.MaskSet(page.picksLo, page.picksHi, idx)
	end
	page.drawnLo, page.drawnHi = 0, 0
	page.reveal = nil
	SetStatus(page, count .. "/" .. Keno.MaxPicks .. " numbers picked")
	RebuildPaytable(page)
	UpdateMultLabel(page)
end

local function SubmitPlay(page)
	if inRound then return end
	local picks = GetPicksCount(page)
	if !Keno.IsAllowedPickCount(picks) then
		Cloud.Notify("Pick between " .. Keno.MinPicks .. " and " .. Keno.MaxPicks .. " numbers.")
		return
	end
	local minBet, maxBet = GetBetBounds(page)
	local amount = page.betAmount
	if !amount or amount <= 0 then
		Cloud.Notify("Enter a valid bet amount.")
		return
	end
	if amount < minBet or amount > maxBet then
		Cloud.Notify("Amount must be between " .. FormatMoney(page, minBet) .. " and " .. FormatMoney(page, maxBet) .. ".")
		return
	end

	page.drawnLo, page.drawnHi = 0, 0
	page.reveal = nil
	inRound = true
	SetStatus(page, "Drawing " .. Keno.DrawSize .. " of " .. Keno.PoolSize .. "...")
	UpdateAllControls()

	net.Start("Keno.Play")
	net.WriteBool(page.useTokens)
	net.WriteUInt(math.floor(amount), 32)
	net.WriteUInt(page.riskIdx or 0, 2)
	net.WriteUInt(page.picksLo or 0, 32)
	net.WriteUInt(page.picksHi or 0, 8)
	net.SendToServer()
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
	local midH = math.max(80, panel:GetTall() - y - footerH)
	local boardW = math.floor(contentW * 0.62)

	if IsValid(page.board) then
		page.board:SetPos(pad, y)
		page.board:SetSize(boardW, midH)
	end

	if IsValid(page.scroll) then
		page.scroll:SetPos(pad + boardW + footerGap, y)
		page.scroll:SetSize(contentW - boardW - footerGap, midH)
	end

	local bottomY = panel:GetTall() - 10

	if IsValid(page.playButton) and IsValid(page.randomButton) and IsValid(page.betEntry) then
		local thirdW = (contentW - footerGap * 2) / 3
		bottomY = bottomY - buttonH
		page.playButton:SetSize(thirdW, buttonH)
		page.playButton:SetPos(pad, bottomY)
		page.randomButton:SetSize(thirdW, buttonH)
		page.randomButton:SetPos(pad + thirdW + footerGap, bottomY)
		page.betEntry:SetSize(thirdW, buttonH)
		page.betEntry:SetPos(pad + (thirdW + footerGap) * 2, bottomY)
	end

	bottomY = bottomY - footerGap

	if IsValid(page.betAmountLabel) then
		FitLabel(page.betAmountLabel)
		page.betAmountLabel:SetWide(math.min(contentW, page.betAmountLabel:GetWide()))
		bottomY = bottomY - page.betAmountLabel:GetTall()
		page.betAmountLabel:SetPos(pad, bottomY)
	end

	bottomY = bottomY - footerGap

	local riskCount = #(page.riskButtons or {})
	if riskCount > 0 then
		bottomY = bottomY - buttonH
		local rw = (contentW - footerGap * (riskCount - 1)) / riskCount
		for i, b in ipairs(page.riskButtons) do
			b:SetSize(rw, buttonH)
			b:SetPos(pad + (i - 1) * (rw + footerGap), bottomY)
		end
	end
end

local function BuildPage(page)
	if !page or !IsValid(page.panel) or page.built then return end

	local panel = page.panel

	page.picksLo, page.picksHi = 0, 0
	page.drawnLo, page.drawnHi = 0, 0
	page.riskIdx = 0
	page.betAmount = select(1, GetBetBounds(page))

	page.header = DankUI.CreateLabel(panel, page.name, "dank_ui.medium")
	page.multLabel = DankUI.CreateLabel(panel, "-", "dank_ui.large")
	page.statusLabel = DankUI.CreateLabel(panel, "Pick " .. Keno.MinPicks .. "-" .. Keno.MaxPicks .. " numbers", "dank_ui.small")

	page.betAmountLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.betAmountLabel:SetTextColor(DankUI.TextColor)

	page.betEntry = vgui.Create("DTextEntry", panel)
	page.betEntry:SetNumeric(true)
	page.betEntry:SetValue(tostring(page.betAmount))
	page.betEntry:SetUpdateOnType(true)
	page.betEntry.OnValueChange = function(_, v)
		page.betAmount = math.floor(tonumber(v) or 0)
		UpdateBetAmountLabel(page)
	end
	page.betEntry.OnEnter = function()
		SubmitPlay(page)
	end

	page.playButton = vgui.Create("DButton", panel)
	page.playButton:SetText("Place bet")
	page.playButton.DoClick = function()
		SubmitPlay(page)
	end

	page.randomButton = vgui.Create("DButton", panel)
	page.randomButton:SetText("Random")
	page.randomButton.DoClick = function()
		RandomizePicks(page)
	end

	page.riskButtons = {}
	local riskCount = math.min(#Keno.RiskNames, Keno.NumRisks())
	for i = 1, riskCount do
		local b = vgui.Create("DButton", panel)
		b:SetText(Keno.RiskNames[i])
		b.Selected = (i - 1) == page.riskIdx
		b.DoClick = function()
			if inRound then return end
			page.riskIdx = i - 1
			for j, rb in ipairs(page.riskButtons) do
				rb.Selected = (j - 1) == page.riskIdx
			end
			RebuildPaytable(page)
			UpdateMultLabel(page)
		end
		page.riskButtons[i] = b
	end

	page.board = vgui.Create("DPanel", panel)
	page.board.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	page.board.PerformLayout = function(_, w, h)
		local cols = 8
		local rows = math.ceil(Keno.PoolSize / cols)
		local gap = 5
		local bpad = 10
		local sz = math.min((w - bpad * 2 - gap * (cols - 1)) / cols, (h - bpad * 2 - gap * (rows - 1)) / rows)
		if sz <= 0 then return end
		local ox = (w - (sz * cols + gap * (cols - 1))) * 0.5
		local oy = (h - (sz * rows + gap * (rows - 1))) * 0.5
		for i, tile in ipairs(page.tiles or {}) do
			if IsValid(tile) then
				local idx = i - 1
				tile:SetPos(ox + (idx % cols) * (sz + gap), oy + math.floor(idx / cols) * (sz + gap))
				tile:SetSize(sz, sz)
			end
		end
	end

	page.tiles = {}
	for idx = 0, Keno.PoolSize - 1 do
		local tile = vgui.Create("DButton", page.board)
		tile:SetText("")
		tile._idx = idx
		tile._page = page
		tile.Paint = PaintTile
		tile.DoClick = function(s)
			ToggleTile(page, s._idx)
		end
		page.tiles[idx + 1] = tile
	end

	page.scroll = vgui.Create("dank_ui.scroll", panel)

	panel.PerformLayout = function()
		LayoutPage(page)
	end

	page.built = true
	UpdateBetAmountLabel(page)
	UpdateControls(page)
	UpdateMultLabel(page)
	RebuildPaytable(page)
	LayoutPage(page)
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	for _, page in pairs(pages) do
		ShowRevealSummary(page.reveal)
	end
	inRound = false
	pages = {}
	pages["RPCash"] = {id = 1, name = "RPCash", useTokens = false, panel = false, built = false}
	if TokensAvailable() then
		pages["TKN"] = {id = 2, name = "TKN", useTokens = true, panel = false, built = false}
	end

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Keno")
	if !pages[lastPage] then
		lastPage = "RPCash"
	end
	menu:SetLastPage(lastPage)
	menu.OnNewPage = function(_, title)
		lastPage = title
	end

	for name, page in SortedPairsByMemberValue(pages, "id") do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(name, panel)
		page.panel = panel
	end

	for _, page in pairs(pages) do
		BuildPage(page)
	end
end

local function FindPage(useTokens)
	for _, page in pairs(pages) do
		if page.useTokens == useTokens then
			return page
		end
	end
end

function Keno.OpenMenu()
	local menu = GetMenu()
	if IsValid(menu) then
		if inRound then return end
		menu:Remove()
		SetMenu(nil)
		return
	end
	SetupMenu()
end

net.Receive("Keno.Menu", function()
	Keno.OpenMenu()
end)

net.Receive("Keno.Result", function()
	local drawnLo = net.ReadUInt(32)
	local drawnHi = net.ReadUInt(8)
	local picksLo = net.ReadUInt(32)
	local picksHi = net.ReadUInt(8)
	local hits = net.ReadUInt(8)
	local picks = net.ReadUInt(8)
	local multH = net.ReadUInt(32)
	local payout = net.ReadUInt(32)
	local useTokens = net.ReadBool()
	local stake = net.ReadUInt(32)
	local riskIdx = net.ReadUInt(2)

	local page = FindPage(useTokens)
	if !IsValid(GetMenu()) or !page or !page.built then
		inRound = false
		return
	end

	page.picksLo, page.picksHi = picksLo, picksHi
	page.riskIdx = math.min(riskIdx, Keno.NumRisks() - 1)
	for j, rb in ipairs(page.riskButtons or {}) do
		rb.Selected = (j - 1) == page.riskIdx
	end
	page.drawnLo, page.drawnHi = drawnLo, drawnHi

	local order = {}
	for i = 0, Keno.PoolSize - 1 do
		if Gambling.MaskHas(drawnLo, drawnHi, i) then
			order[#order + 1] = i
		end
	end

	page.reveal = {
		start = SysTime(),
		order = order,
		shown = 0,
		done = false,
		hits = hits,
		picks = picks,
		multH = multH,
		payout = payout,
		stake = stake,
	}
	inRound = true
	SetStatus(page, "Drawing...")
	RebuildPaytable(page)
	UpdateMultLabel(page)
	UpdateAllControls()
end)

net.Receive("Keno.Reject", function()
	local reason = net.ReadString()
	chat.AddText(Gambling.CLR.gold, "Keno | ", color_white, reason)
	for _, page in pairs(pages) do
		local reveal = page.reveal
		if reveal and (!reveal.done or !reveal.settled) then return end
	end
	inRound = false
	UpdateAllControls()
	local page = pages[lastPage]
	if page and page.built then
		SetStatus(page, reason)
	end
end)

net.Receive("Keno.ChatMsg", function()
	local message = net.ReadString()
	for _, page in pairs(pages) do
		local reveal = page.reveal
		if reveal and !reveal.settled then
			reveal.settled = true
			if !reveal.done and IsValid(GetMenu()) then
				reveal.summary = message
				return
			end
		end
	end
	chat.AddText(Gambling.CLR.gold, "Keno | ", color_white, message)
	inRound = false
	UpdateAllControls()
end)

hook.Add("Think", "Keno.ClientUI", function()
	for _, page in pairs(pages) do
		local r = page.reveal
		if r and !r.done then
			local elapsed = SysTime() - r.start
			r.shown = math.min(#r.order, math.floor(elapsed / Keno.RevealStepSeconds))
			if elapsed >= #r.order * Keno.RevealStepSeconds + Keno.RevealHoldSeconds then
				r.done = true
				inRound = !r.settled
				ShowRevealSummary(r)
				SetStatus(page, r.hits .. "/" .. r.picks .. " hits - " .. FormatMult(r.multH) .. " - " .. FormatMoney(page, r.payout))
				UpdateMultLabel(page)
				UpdateAllControls()
			end
		end
	end
end)

if IsValid(Keno._ClientMenu) then
	Keno._ClientMenu:Remove()
	Keno._ClientMenu = nil
	pages = {}
end

