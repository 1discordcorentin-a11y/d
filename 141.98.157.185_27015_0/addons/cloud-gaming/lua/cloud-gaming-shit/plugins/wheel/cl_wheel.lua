-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/wheel/cl_wheel.lua
local CLR = Gambling.CLR
local pages = {}
local lastPage = "RPCash"
local spin = {phase = "idle"}

local matWhite = Material("vgui/white")
local buttonH = 36
local footerGap = 5

local function GetMenu()
	return Wheel._ClientMenu
end

local function SetMenu(fr)
	Wheel._ClientMenu = fr
end

local function ClientTokenMenuOk()
	return Tokens != nil and type(LocalPlayer().GetTokens) == "function"
end

local function BetBounds(page)
	if page.useTokens then
		return Wheel.MinTokenBet, Wheel.MaxTokenBet
	end
	return Wheel.MinBet, Wheel.MaxBet
end

local function FormatMoney(page, amount)
	amount = math.floor(tonumber(amount) or 0)
	if page.useTokens then
		return string.Comma(amount) .. " tokens"
	end
	return DarkRP.formatMoney(amount)
end

local function FitLabel(label)
	if !IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function ShortMult(h)
	h = math.floor(tonumber(h) or 0)
	if h % 100 == 0 then
		return math.floor(h / 100) .. "x"
	end
	return string.format("%d.%dx", math.floor(h / 100), math.floor((h % 100) / 10))
end

local rankPalette = { CLR.accent, CLR.green, CLR.gold, CLR.red }
local rankColorByRisk = {}
for riskIdx = 0, Wheel.NumRisks() - 1 do
	local seen, list = {}, {}
	for _, m in ipairs(Wheel.GetLegendMultipliers(riskIdx)) do
		m = math.floor(tonumber(m) or 0)
		if m > 0 and !seen[m] then
			seen[m] = true
			list[#list + 1] = m
		end
	end
	table.sort(list)
	local map = {}
	for i, m in ipairs(list) do
		map[m] = rankPalette[math.min(i, #rankPalette)]
	end
	rankColorByRisk[riskIdx] = map
end

local function SegColor(riskIdx, segIdx, h)
	if riskIdx == 4 then
		if h <= 0 then return CLR.card end
		if segIdx <= 6 then return CLR.red end
		if segIdx <= 12 then return CLR.cardHover end
		if segIdx == 13 then return CLR.accent end
		return CLR.green
	end
	if h <= 0 then return CLR.card end
	local map = rankColorByRisk[riskIdx]
	return (map and map[math.floor(h)]) or CLR.accent
end

local function LegendColor(riskIdx, h)
	if riskIdx == 4 then
		if h >= 1350 then return CLR.accent end
		if h > 0 then return CLR.cardHover end
		return CLR.card
	end
	return SegColor(riskIdx, 1, h)
end

local function LegendTextColor(col)
	if (col.r * 0.299 + col.g * 0.587 + col.b * 0.114) > 110 then
		return color_black
	end
	return CLR.white
end

local function DrawPieSlice(cx, cy, radius, startRad, endRad, col)
	local span = endRad - startRad
	if math.abs(span) < 0.001 then return end
	local steps = math.max(3, math.ceil(math.abs(math.deg(span)) / 1.5))
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	local prevA = startRad
	for i = 1, steps do
		local nextA = startRad + span * (i / steps)
		surface.DrawPoly({
			{x = cx, y = cy, u = 0.5, v = 0.5},
			{x = cx + math.cos(nextA) * radius, y = cy - math.sin(nextA) * radius, u = 0.5 + math.cos(nextA) * 0.5, v = 0.5 - math.sin(nextA) * 0.5},
			{x = cx + math.cos(prevA) * radius, y = cy - math.sin(prevA) * radius, u = 0.5 + math.cos(prevA) * 0.5, v = 0.5 - math.sin(prevA) * 0.5},
		})
		prevA = nextA
	end
end

local function UpdateBetAmountLabel(page)
	if !IsValid(page.betAmountLabel) then return end
	local minBet, maxBet = BetBounds(page)
	local amount = page.betAmount or 0
	local maxText = FormatMoney(page, maxBet)
	if amount > 0 then
		page.betAmountLabel:SetText("Bet: " .. FormatMoney(page, amount) .. " (max " .. maxText .. ")")
	else
		page.betAmountLabel:SetText("Min " .. FormatMoney(page, minBet) .. " | Max " .. maxText)
	end
end

local function UpdatePage(page)
	if !page or !page.built then return end
	local idle = spin.phase == "idle"
	if IsValid(page.spinButton) then
		page.spinButton:SetEnabled(idle)
	end
	if IsValid(page.betEntry) then
		page.betEntry:SetEnabled(idle)
	end
	for _, b in ipairs(page.riskButtons or {}) do
		if IsValid(b) then
			b:SetEnabled(idle)
		end
	end
	for _, b in ipairs(page.betButtons or {}) do
		if IsValid(b) then
			b:SetEnabled(idle)
		end
	end
end

local function UpdateAllPages()
	for _, page in pairs(pages) do
		UpdatePage(page)
	end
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

	if IsValid(page.resultLabel) then
		FitLabel(page.resultLabel)
		page.resultLabel:SetPos(pad, y)
		y = page.resultLabel.y + page.resultLabel:GetTall() + 6
	end

	if IsValid(page.statusLabel) then
		FitLabel(page.statusLabel)
		page.statusLabel:SetPos(pad, y)
		y = page.statusLabel.y + page.statusLabel:GetTall() + 10
	end

	local contentW = panel:GetWide() - pad * 2
	local og = Wheel.RequiresColorBet(page.riskIdx or 0)
	local bottomY = panel:GetTall() - 10

	if IsValid(page.spinButton) and IsValid(page.betEntry) then
		local halfW = (contentW - footerGap) / 2
		bottomY = bottomY - buttonH
		page.spinButton:SetSize(halfW, buttonH)
		page.spinButton:SetPos(pad, bottomY)
		page.betEntry:SetSize(halfW, buttonH)
		page.betEntry:SetPos(pad + halfW + footerGap, bottomY)
	end

	bottomY = bottomY - footerGap

	if IsValid(page.betAmountLabel) then
		FitLabel(page.betAmountLabel)
		page.betAmountLabel:SetWide(math.min(contentW, page.betAmountLabel:GetWide()))
		bottomY = bottomY - page.betAmountLabel:GetTall()
		page.betAmountLabel:SetPos(pad, bottomY)
	end

	bottomY = bottomY - footerGap

	if og then
		bottomY = bottomY - buttonH
		local bw = (contentW - footerGap * 3) / 4
		for i, b in ipairs(page.betButtons or {}) do
			b:SetVisible(true)
			b:SetSize(bw, buttonH)
			b:SetPos(pad + (i - 1) * (bw + footerGap), bottomY)
		end
		bottomY = bottomY - footerGap
	else
		for _, b in ipairs(page.betButtons or {}) do
			b:SetVisible(false)
		end
	end

	local numRisks = #(page.riskButtons or {})
	if numRisks > 0 then
		bottomY = bottomY - buttonH
		local rw = (contentW - footerGap * (numRisks - 1)) / numRisks
		for i, b in ipairs(page.riskButtons) do
			b:SetSize(rw, buttonH)
			b:SetPos(pad + (i - 1) * (rw + footerGap), bottomY)
		end
	end

	if IsValid(page.board) then
		page.board:SetPos(pad, y)
		page.board:SetSize(contentW, math.max(80, bottomY - footerGap - y))
	end
end

local function ResetSpin()
	spin.phase = "idle"
	spin.page = nil
	spin.result = nil
end

local function ClearWaitTimer()
	timer.Remove("Wheel.WaitResult")
end

local function StartWaitTimer()
	timer.Create("Wheel.WaitResult", Wheel.SpinWaitTimeout, 1, function()
		if spin.phase != "waiting" then return end
		local page = spin.page
		ResetSpin()
		if page and page.built and IsValid(page.panel) then
			page.statusLabel:SetText("Timed out - try again")
			LayoutPage(page)
		end
		UpdateAllPages()
	end)
end

local function SubmitSpin(page)
	if spin.phase != "idle" then return end

	local minBet, maxBet = BetBounds(page)
	local amount = page.betAmount
	if !amount or amount <= 0 then
		Cloud.Notify("Enter a valid bet amount.")
		return
	end
	if amount < minBet or amount > maxBet then
		Cloud.Notify("Amount must be between " .. FormatMoney(page, minBet) .. " and " .. FormatMoney(page, maxBet) .. ".")
		return
	end

	spin.phase = "waiting"
	spin.page = page
	spin.result = nil

	page.resultLabel:SetText("-")
	page.resultLabel:SetColor(color_white)
	page.statusLabel:SetText("Waiting for result")
	UpdateAllPages()
	LayoutPage(page)
	StartWaitTimer()

	net.Start("Wheel.Spin")
	net.WriteBool(page.useTokens)
	net.WriteUInt(math.floor(amount), 32)
	net.WriteUInt(math.Clamp(math.floor(page.riskIdx or 0), 0, 7), 3)
	net.WriteUInt(math.Clamp(math.floor(page.betIdx or 0), 0, 15), 4)
	net.SendToServer()
end

local function FinishSpin()
	local page = spin.page
	local res = spin.result
	ResetSpin()

	if !res or !page or !page.built or !IsValid(page.panel) then
		UpdateAllPages()
		return
	end

	local landedText = Wheel.FormatMult(res.landedH) .. "x"
	if res.payout > 0 then
		page.resultLabel:SetText(landedText)
		page.resultLabel:SetColor(CLR.gold)
		page.statusLabel:SetText("Won " .. FormatMoney(page, res.payout) .. " on slice " .. res.segIdx)
	elseif res.landedH <= 0 then
		page.resultLabel:SetText("0.00x")
		page.resultLabel:SetColor(CLR.red)
		page.statusLabel:SetText("Loss slice - no payout")
	elseif Wheel.RequiresColorBet(res.riskIdx) then
		page.resultLabel:SetText(landedText)
		page.resultLabel:SetColor(CLR.red)
		page.statusLabel:SetText("Landed " .. landedText .. " - wrong color (" .. Wheel.GetBetLabel(res.betIdx) .. ")")
	else
		page.resultLabel:SetText(landedText)
		page.resultLabel:SetColor(CLR.red)
		page.statusLabel:SetText("Slice " .. res.segIdx .. " - no payout")
	end

	if IsValid(page.board) then
		page.board.hubText = res.landedH > 0 and landedText or "0x"
		page.board.hubColor = res.payout > 0 and CLR.gold or CLR.red
	end

	UpdateAllPages()
	LayoutPage(page)
end

local function BeginSpin(page, segIdx, riskIdx)
	local board = page.board
	if !IsValid(board) then return end

	local segs = Wheel.GetSegments(riskIdx)
	local n = #segs
	segIdx = math.Clamp(math.floor(tonumber(segIdx) or 1), 1, n)
	local step = (2 * math.pi) / n
	local need = math.pi / 2 - (segIdx - 0.5) * step
	local minEnd = (board.rot or 0) + Wheel.SpinMinFullTurns * 2 * math.pi
	local k = math.ceil((minEnd - need) / (2 * math.pi))
	board.spinStartRot = board.rot or 0
	board.spinEndRot = need + k * 2 * math.pi
	board.spinStart = CurTime()
	board.hubText = nil
	board.hubColor = nil
end

local function BuildPage(page)
	if !page or !IsValid(page.panel) or page.built then return end

	local panel = page.panel
	page.riskIdx = 0
	page.betIdx = 0

	page.header = DankUI.CreateLabel(panel, page.name, "dank_ui.medium")
	page.resultLabel = DankUI.CreateLabel(panel, "-", "dank_ui.large")
	page.resultLabel:SetColor(color_white)
	page.statusLabel = DankUI.CreateLabel(panel, "Pick a risk and spin", "dank_ui.small")

	page.betAmountLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.betAmountLabel:SetTextColor(DankUI.TextColor)

	local minBet = BetBounds(page)
	page.betAmount = minBet

	page.betEntry = vgui.Create("DTextEntry", panel)
	page.betEntry:SetNumeric(true)
	page.betEntry:SetValue(tostring(page.betAmount))
	page.betEntry:SetUpdateOnType(true)
	page.betEntry.OnValueChange = function(_, v)
		page.betAmount = math.floor(tonumber(v) or 0)
		UpdateBetAmountLabel(page)
	end
	page.betEntry.OnEnter = function()
		SubmitSpin(page)
	end

	page.spinButton = vgui.Create("DButton", panel)
	page.spinButton:SetText("Spin")
	page.spinButton.DoClick = function()
		SubmitSpin(page)
	end

	page.riskButtons = {}
	for i = 0, Wheel.NumRisks() - 1 do
		local b = vgui.Create("DButton", panel)
		b:SetText(Wheel.RiskNames[i + 1] or ("R" .. i))
		b.riskIdx = i
		b.Selected = i == page.riskIdx
		b.DoClick = function()
			page.riskIdx = i
			page.betIdx = 0
			for _, rb in ipairs(page.riskButtons) do
				rb.Selected = rb.riskIdx == i
			end
			for _, bb in ipairs(page.betButtons) do
				bb.Selected = bb.betIdx == 0
			end
			LayoutPage(page)
		end
		page.riskButtons[#page.riskButtons + 1] = b
	end

	local betColors = { CLR.red, CLR.cardHover, CLR.accent, CLR.green }
	page.betButtons = {}
	for i = 0, 3 do
		local b = vgui.Create("DButton", panel)
		b:SetText(Wheel.GetBetLabel(i))
		b:SetTextColor(LegendTextColor(betColors[i + 1]))
		b.betIdx = i
		b.Selected = i == 0
		b:SetVisible(false)
		b.Paint = function(s, bw, bh)
			draw.RoundedBox(0, 0, 0, bw, bh, betColors[i + 1])
			surface.SetDrawColor(s.Selected and CLR.white or DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, bw, bh, s.Selected and 2 or 1)
		end
		b.DoClick = function()
			page.betIdx = i
			for _, bb in ipairs(page.betButtons) do
				bb.Selected = bb.betIdx == i
			end
		end
		page.betButtons[#page.betButtons + 1] = b
	end

	page.board = vgui.Create("DPanel", panel)
	page.board.rot = 0
	page.board.Paint = function(me, pw, ph)
		draw.RoundedBox(0, 0, 0, pw, ph, DankUI.Panel)

		local pad = 10
		local legendH = 26
		local pointerH = 14
		local riskIdx = page.riskIdx or 0
		local segs = Wheel.GetSegments(riskIdx)
		local n = #segs
		local topY = pad + pointerH
		local botY = ph - pad - legendH - 6
		local availW = pw - pad * 2
		local availH = botY - topY

		if n > 0 and availH > 40 and availW > 40 then
			local diam = math.min(availW, availH)
			local cx = pw * 0.5
			local cy = topY + availH * 0.5
			local rOut = diam * 0.5
			local rHub = rOut * 0.3
			local rot = me.rot or 0
			local step = (2 * math.pi) / n

			surface.SetMaterial(matWhite)
			for i = 1, n do
				DrawPieSlice(cx, cy, rOut, rot + (i - 1) * step, rot + i * step, SegColor(riskIdx, i, segs[i]))
			end
			draw.NoTexture()

			surface.SetDrawColor(DankUI.Panel)
			for i = 1, n do
				local a = rot + i * step
				surface.DrawLine(math.Round(cx + math.cos(a) * rHub), math.Round(cy - math.sin(a) * rHub), math.Round(cx + math.cos(a) * rOut), math.Round(cy - math.sin(a) * rOut))
			end

			surface.SetMaterial(matWhite)
			DrawPieSlice(cx, cy, rHub, 0, math.pi * 2, CLR.card)
			surface.SetDrawColor(DankUI.TextColor)
			local tipY = cy - rOut + 6
			surface.DrawPoly({
				{x = cx, y = tipY, u = 0.5, v = 1},
				{x = cx - 8, y = tipY - pointerH, u = 0, v = 0},
				{x = cx + 8, y = tipY - pointerH, u = 1, v = 0},
			})
			draw.NoTexture()

			draw.SimpleText(me.hubText or "SPIN", "dank_ui.small", cx, cy, me.hubColor or CLR.textDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local chips = {}
		if riskIdx == 4 then
			chips = {
				{ mult = 301, color = CLR.red, name = "RED" },
				{ mult = 301, color = CLR.cardHover, name = "BLK" },
				{ mult = 1805, color = CLR.accent, name = "BLU" },
				{ mult = 1805, color = CLR.green, name = "GRN" },
				{ mult = 0, color = CLR.card },
			}
		else
			for _, m in ipairs(Wheel.GetLegendMultipliers(riskIdx)) do
				chips[#chips + 1] = { mult = m, color = LegendColor(riskIdx, m) }
			end
		end
		local chipW = (pw - pad * 2 - footerGap * (#chips - 1)) / #chips
		local legY = ph - pad - legendH
		for i, chip in ipairs(chips) do
			local lx = pad + (i - 1) * (chipW + footerGap)
			draw.RoundedBox(0, lx, legY, chipW, legendH, chip.color)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(lx, legY, chipW, legendH)
			local label = ShortMult(chip.mult)
			if chip.name then
				label = label .. " " .. chip.name
			end
			draw.SimpleText(label, "dank_ui.small", lx + chipW * 0.5, legY + legendH * 0.5, LegendTextColor(chip.color), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, pw, ph)
	end

	panel.PerformLayout = function()
		LayoutPage(page)
	end

	page.built = true
	UpdateBetAmountLabel(page)
	UpdatePage(page)
	LayoutPage(page)
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	pages = {}
	pages["RPCash"] = {name = "RPCash", useTokens = false, order = 1, panel = false, built = false}
	if ClientTokenMenuOk() then
		pages["TKN"] = {name = "TKN", useTokens = true, order = 2, panel = false, built = false}
	end
	if !pages[lastPage] then
		lastPage = "RPCash"
	end

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Wheel")
	menu:SetLastPage(lastPage)
	menu.OnClose = function()
		ClearWaitTimer()
		ResetSpin()
	end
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

local function FindPage(useTokens)
	for _, page in pairs(pages) do
		if page.useTokens == useTokens then
			return page
		end
	end
end

net.Receive("Wheel.Menu", function()
	local menu = GetMenu()
	if IsValid(menu) then
		menu:Close()
		return
	end
	SetupMenu()
end)

net.Receive("Wheel.Result", function()
	local segIdx = net.ReadUInt(8)
	local landedH = net.ReadUInt(32)
	local paidH = net.ReadUInt(32)
	local payout = net.ReadUInt(32)
	local useTokens = net.ReadBool()
	local stake = net.ReadUInt(32)
	local riskIdx = net.ReadUInt(3)
	local betIdx = net.ReadUInt(4)

	ClearWaitTimer()

	local page = FindPage(useTokens)
	if !page or !page.built or !IsValid(page.panel) or !IsValid(page.board) then
		ResetSpin()
		return
	end

	riskIdx = math.Clamp(riskIdx, 0, Wheel.NumRisks() - 1)
	if page.riskIdx != riskIdx then
		page.riskIdx = riskIdx
		for _, b in ipairs(page.riskButtons or {}) do
			b.Selected = b.riskIdx == riskIdx
		end
	end

	spin.phase = "spinning"
	spin.page = page
	spin.result = {segIdx = segIdx, landedH = landedH, paidH = paidH, payout = payout, useTokens = useTokens, stake = stake, riskIdx = riskIdx, betIdx = betIdx}

	page.statusLabel:SetText("Spinning")
	UpdateAllPages()
	LayoutPage(page)
	BeginSpin(page, segIdx, riskIdx)
end)

net.Receive("Wheel.Reject", function()
	local reason = net.ReadString()
	chat.AddText(CLR.gold, "Wheel | ", color_white, reason)
	if spin.phase != "waiting" then return end

	ClearWaitTimer()
	local page = spin.page
	ResetSpin()
	if page and page.built and IsValid(page.panel) then
		page.statusLabel:SetText("Pick a risk and spin")
		LayoutPage(page)
	end
	UpdateAllPages()
end)

net.Receive("Wheel.ChatMsg", function()
	chat.AddText(CLR.gold, "Wheel | ", color_white, net.ReadString())
end)

hook.Add("Think", "Wheel.ClientUI", function()
	if spin.phase != "spinning" then return end

	local page = spin.page
	if !page or !IsValid(page.board) then
		ResetSpin()
		return
	end

	local board = page.board
	local t = (CurTime() - (board.spinStart or 0)) / Wheel.SpinDuration
	if t >= 1 then
		board.rot = board.spinEndRot
		FinishSpin()
		return
	end
	board.rot = Lerp(1 - (1 - math.Clamp(t, 0, 1)) ^ Wheel.SpinEasePower, board.spinStartRot, board.spinEndRot)
end)

if IsValid(Wheel._ClientMenu) then
	Wheel._ClientMenu:Remove()
	Wheel._ClientMenu = nil
	pages = {}
end

