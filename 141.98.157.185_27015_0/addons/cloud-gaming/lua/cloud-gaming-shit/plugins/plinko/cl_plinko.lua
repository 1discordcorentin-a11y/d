-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/plinko/cl_plinko.lua
local pages = {}
local lastPage = "RPCash"
local selectedRisk = 0
local dropPending = false
local dropSentAt = 0
local riskLockedUntil = 0
local disabledText = Color(120, 120, 120, 180)

local function GetMenu()
	return Plinko._ClientMenu
end

local function SetMenu(fr)
	Plinko._ClientMenu = fr
end

local buttonH = 36
local betLabelH = 22
local footerGap = 5
local boardPad = 10
local binH = 24
local maxAnimBalls = 12

local function GetFooterHeight()
	return buttonH + footerGap + betLabelH + footerGap + buttonH + 10
end

local function GetLandTime()
	return (Plinko.Rows + 1) * Plinko.AnimStepSeconds
end

local function GetAutoDropPage()
	for _, page in pairs(pages) do
		if page.autoDrop then return page end
	end
end

local function IsRiskLocked()
	return dropPending or CurTime() < riskLockedUntil or GetAutoDropPage() != nil
end

local function SetControlEnabled(control, enabled)
	if !IsValid(control) then return end
	control:SetEnabled(enabled)
	control:SetTextColor(enabled and DankUI.TextColor or disabledText)
end

local function TokensAvailable()
	return Plinko.TokensEnabled and Tokens != nil and type(LocalPlayer().GetTokens) == "function"
end

local function FormatMoney(useTokens, n)
	n = math.floor(tonumber(n) or 0)
	if useTokens then
		return string.Comma(n) .. " tokens"
	end
	return DarkRP.formatMoney(n)
end

local function FormatBinMult(h)
	h = math.floor(tonumber(h) or 0)
	if h % 100 == 0 then
		return tostring(h / 100)
	end
	if h % 10 == 0 then
		return string.format("%.1f", h / 100)
	end
	return string.format("%.2f", h / 100)
end

local function SlotAfterDecisions(packed, numDecisions)
	local s = 0
	for i = 0, numDecisions - 1 do
		if bit.band(packed, bit.lshift(1, i)) != 0 then
			s = s + 1
		end
	end
	return s
end

local function FitLabel(label)
	if !IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function BinColor(h, mn, mx)
	local t = 0
	if mx > mn and h > 0 and mn > 0 then
		t = math.Clamp(math.log(h / mn) / math.log(mx / mn), 0, 1)
	end
	local lo, hi = Gambling.CLR.muted, Gambling.CLR.gold
	return Color(Lerp(t, lo.r, hi.r), Lerp(t, lo.g, hi.g), Lerp(t, lo.b, hi.b))
end

local function BoardGeom(w, h)
	local rows = Plinko.Rows
	local cw = (w - boardPad * 2) / (rows + 1)
	local topY = boardPad + 8
	local rowH = (h - binH - topY - boardPad) / (rows + 0.85)
	return cw, topY, rowH
end

local function LayerPos(w, cw, topY, rowH, layer, slot)
	return w * 0.5 - layer * cw * 0.5 + slot * cw, topY + layer * rowH
end

local function BallSizes(cw)
	return math.Clamp(cw * 0.08, 1, 3), math.max(4, cw * 0.12)
end

local function GuidePos(w, h, pathBits, finalBin, t)
	local rows = Plinko.Rows
	local segDur = Plinko.AnimStepSeconds
	local cw, topY, rowH = BoardGeom(w, h)
	local pegR, ballR = BallSizes(cw)
	local lift = pegR + ballR + 1
	local binY = h - binH - boardPad
	local binCx = boardPad + (finalBin + 0.5) * cw
	local binCy = binY + binH * 0.5
	local seg = math.floor(t / segDur)
	if seg >= rows + 1 then
		return binCx, binCy
	end
	local function WayPos(layer, slot)
		local x, y = LayerPos(w, cw, topY, rowH, layer, slot)
		if layer < rows then
			y = y - lift
		end
		return x, y
	end
	if seg >= rows then
		local x0, y0 = WayPos(rows, SlotAfterDecisions(pathBits, rows))
		local u = math.Clamp((t - rows * segDur) / segDur, 0, 1)
		u = u * u
		return Lerp(u, x0, binCx), Lerp(u, y0, binCy)
	end
	local u = math.Clamp(t / segDur - seg, 0, 1)
	local x0, y0 = WayPos(seg, SlotAfterDecisions(pathBits, seg))
	local x1, y1 = WayPos(seg + 1, SlotAfterDecisions(pathBits, seg + 1))
	local xu = u * u * (3 - 2 * u)
	local arc = rowH * 0.3 * math.sin(math.pi * u)
	return Lerp(xu, x0, x1), Lerp(u * u, y0, y1) - arc
end

local function DrawBall(x, y, r)
	surface.SetDrawColor(Gambling.CLR.accent)
	draw.NoTexture()
	local poly = {}
	for i = 0, 19 do
		local a = (i / 20) * math.pi * 2
		poly[i + 1] = { x = x + math.cos(a) * r, y = y + math.sin(a) * r }
	end
	surface.DrawPoly(poly)
end

local function PaintBoard(me, w, h)
	local rows = Plinko.Rows
	local mults = Plinko.PayoutHundredths[selectedRisk + 1] or {}
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)

	local cw, topY, rowH = BoardGeom(w, h)
	local cx = w * 0.5
	local pegR, ballR = BallSizes(cw)

	surface.SetDrawColor(Gambling.CLR.muted)
	for r = 0, rows - 1 do
		local py = topY + r * rowH
		for p = 0, r do
			local px = cx - r * cw * 0.5 + p * cw
			surface.DrawRect(px - pegR, py - pegR, pegR * 2, pegR * 2)
		end
	end

	local mn, mx = math.huge, 0
	for _, hh in ipairs(mults) do
		mn = math.min(mn, hh)
		mx = math.max(mx, hh)
	end

	local binY = h - binH - boardPad
	for b = 0, rows do
		local bx = boardPad + b * cw
		local mult = mults[b + 1] or 0
		draw.RoundedBox(0, bx + 1, binY, cw - 2, binH, BinColor(mult, mn, mx))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(bx + 1, binY, cw - 2, binH)
		if me.highlightBin == b then
			surface.SetDrawColor(Gambling.CLR.accent)
			surface.DrawOutlinedRect(bx, binY - 1, cw, binH + 1, 2)
		end
		draw.SimpleText(FormatBinMult(mult), "dank_ui.small", bx + cw * 0.5, binY + binH * 0.5, Gambling.CLR.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local landT = GetLandTime()
	for _, ball in ipairs(me.balls or {}) do
		local t = math.min(CurTime() - ball.start, landT)
		local bx, by = GuidePos(w, h, ball.pathBits, ball.bin, t)
		DrawBall(bx, by, ballR)
	end

	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function UpdateBetAmountLabel(page)
	if !IsValid(page.betAmountLabel) then return end
	local minBet = page.useTokens and Plinko.MinTokenBet or Plinko.MinBet
	local maxBet = page.useTokens and Plinko.MaxTokenBet or Plinko.MaxBet
	local amount = page.betAmount or 0
	local maxText = FormatMoney(page.useTokens, maxBet)
	if amount > 0 then
		page.betAmountLabel:SetText("Bet: " .. FormatMoney(page.useTokens, amount) .. " (max " .. maxText .. ")")
	else
		page.betAmountLabel:SetText("Min " .. FormatMoney(page.useTokens, minBet) .. " | Max " .. maxText)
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

	if IsValid(page.payLabel) then
		FitLabel(page.payLabel)
		page.payLabel:SetPos(pad, y)
		y = page.payLabel.y + page.payLabel:GetTall() + 6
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

	if IsValid(page.dropButton) and IsValid(page.autoButton) and IsValid(page.betEntry) then
		local thirdW = (contentW - footerGap * 2) / 3
		bottomY = bottomY - buttonH
		page.dropButton:SetSize(thirdW, buttonH)
		page.dropButton:SetPos(pad, bottomY)
		page.autoButton:SetSize(thirdW, buttonH)
		page.autoButton:SetPos(pad + thirdW + footerGap, bottomY)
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

	if page.riskButtons and #page.riskButtons > 0 then
		bottomY = bottomY - buttonH
		local riskW = (contentW - footerGap * (#page.riskButtons - 1)) / #page.riskButtons
		for k, btn in ipairs(page.riskButtons) do
			if IsValid(btn) then
				btn:SetSize(riskW, buttonH)
				btn:SetPos(pad + (k - 1) * (riskW + footerGap), bottomY)
			end
		end
	end
end

local function ApplyResult(page, ball)
	if IsValid(page.board) then
		page.board.highlightBin = ball.bin
	end
	if IsValid(page.payLabel) then
		page.payLabel:SetText(string.format("%.2fx", ball.multH / 100))
		page.payLabel:SetColor(ball.payout > ball.stake and Gambling.CLR.green or Gambling.CLR.gold)
	end
	if IsValid(page.statusLabel) then
		page.statusLabel:SetText("Bin " .. ball.bin .. " - " .. FormatMoney(ball.useTokens, ball.payout) .. " (stake " .. FormatMoney(ball.useTokens, ball.stake) .. ")")
	end
	LayoutPage(page)
end

local function SubmitDrop(page, automatic)
	if GetAutoDropPage() and !automatic then return end
	local minBet = page.useTokens and Plinko.MinTokenBet or Plinko.MinBet
	local maxBet = page.useTokens and Plinko.MaxTokenBet or Plinko.MaxBet
	local amount = page.betAmount
	if !amount or amount <= 0 then
		Cloud.Notify("Enter a valid bet amount.")
		return
	end
	if amount < minBet or amount > maxBet then
		Cloud.Notify("Amount must be between " .. FormatMoney(page.useTokens, minBet) .. " and " .. FormatMoney(page.useTokens, maxBet) .. ".")
		return
	end
	if dropPending or CurTime() < dropSentAt + Plinko.DropCooldown then return end

	dropPending = true
	dropSentAt = CurTime()
	if IsValid(page.payLabel) then
		page.payLabel:SetText("-")
		page.payLabel:SetColor(Gambling.CLR.gold)
	end
	if IsValid(page.board) then
		page.board.highlightBin = nil
	end
	if IsValid(page.statusLabel) then
		page.statusLabel:SetText("Dropping...")
		LayoutPage(page)
	end

	net.Start("Plinko.Drop")
	net.WriteBool(page.useTokens == true)
	net.WriteUInt(math.floor(amount), 32)
	net.WriteUInt(selectedRisk, 2)
	net.SendToServer()
end

local function SetAutoDrop(page, on)
	page.autoDrop = on
	if IsValid(page.autoButton) then
		page.autoButton:SetText(on and "Auto: On" or "Auto: Off")
	end
end

local function StopAllAutoDrop()
	for _, page in pairs(pages) do
		if page.autoDrop then
			SetAutoDrop(page, false)
		end
	end
end

local function SelectRisk(idx)
	if IsRiskLocked() then return end
	selectedRisk = idx
	for _, page in pairs(pages) do
		for k, btn in ipairs(page.riskButtons or {}) do
			if IsValid(btn) then
				btn.Selected = k - 1 == idx
			end
		end
		if IsValid(page.board) then
			page.board.highlightBin = nil
		end
	end
end

local function BuildPage(name)
	local page = pages[name]
	if !page or !IsValid(page.panel) or page.built then return end

	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, name, "dank_ui.medium")
	page.payLabel = DankUI.CreateLabel(panel, "-", "dank_ui.large")
	page.payLabel:SetColor(Gambling.CLR.gold)
	page.statusLabel = DankUI.CreateLabel(panel, "Pick a risk, set your bet, then drop", "dank_ui.small")

	page.betAmountLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.betAmountLabel:SetTextColor(DankUI.TextColor)

	page.betAmount = page.useTokens and Plinko.MinTokenBet or Plinko.MinBet

	page.betEntry = vgui.Create("DTextEntry", panel)
	page.betEntry:SetNumeric(true)
	page.betEntry:SetValue(tostring(page.betAmount))
	page.betEntry:SetUpdateOnType(true)
	page.betEntry.OnValueChange = function(_, v)
		if GetAutoDropPage() then return end
		page.betAmount = math.floor(tonumber(v) or 0)
		UpdateBetAmountLabel(page)
	end
	page.betEntry.OnEnter = function()
		SubmitDrop(page)
	end

	page.dropButton = vgui.Create("DButton", panel)
	page.dropButton:SetText("Drop ball")
	page.dropButton.DoClick = function()
		SubmitDrop(page)
	end

	page.autoButton = vgui.Create("DButton", panel)
	page.autoButton:SetText("Auto: Off")
	page.autoButton.DoClick = function()
		if GetAutoDropPage() and !page.autoDrop then return end
		local turnOn = !page.autoDrop
		StopAllAutoDrop()
		SetAutoDrop(page, turnOn)
	end

	page.riskButtons = {}
	for i = 0, #Plinko.RiskNames - 1 do
		local btn = vgui.Create("DButton", panel)
		btn:SetText(Plinko.RiskNames[i + 1])
		btn.Selected = i == selectedRisk
		btn.DoClick = function()
			SelectRisk(i)
		end
		page.riskButtons[i + 1] = btn
	end

	page.board = vgui.Create("DPanel", panel)
	page.board.balls = {}
	page.board.Paint = PaintBoard

	panel.PerformLayout = function()
		LayoutPage(page)
	end

	page.built = true
	UpdateBetAmountLabel(page)
	LayoutPage(page)
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	pages = {}
	pages["RPCash"] = {id = 1, useTokens = false, panel = false, built = false}
	if TokensAvailable() then
		pages["TKN"] = {id = 2, useTokens = true, panel = false, built = false}
	end
	if !pages[lastPage] then
		lastPage = "RPCash"
	end

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Plinko")
	menu:SetLastPage(lastPage)
	menu.OnNewPage = function(_, title)
		lastPage = title
	end

	for name, page in SortedPairsByMemberValue(pages, "id") do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(name, panel)
		page.panel = panel
		BuildPage(name)
	end
end

function Plinko.OpenMenu()
	local menu = GetMenu()
	if IsValid(menu) then
		menu:Remove()
		SetMenu(nil)
		return
	end
	SetupMenu()
end

net.Receive("Plinko.Menu", function()
	Plinko.OpenMenu()
end)

net.Receive("Plinko.Result", function()
	local bin = math.Clamp(net.ReadUInt(8), 0, Plinko.Rows)
	local pathBits = net.ReadUInt(32)
	local multH = net.ReadUInt(32)
	local payout = net.ReadUInt(32)
	local useTokens = net.ReadBool()
	local stake = net.ReadUInt(32)

	dropPending = false
	riskLockedUntil = CurTime() + GetLandTime()

	local page
	for _, p in pairs(pages) do
		if p.useTokens == useTokens then
			page = p
		end
	end
	if !page or !page.built or !IsValid(page.board) then return end

	local ball = {bin = bin, pathBits = pathBits, multH = multH, payout = payout, useTokens = useTokens, stake = stake, start = CurTime()}
	if #page.board.balls >= maxAnimBalls then
		ApplyResult(page, ball)
	else
		table.insert(page.board.balls, ball)
	end
end)

net.Receive("Plinko.Reject", function()
	local reason = string.sub(net.ReadString() or "", 1, 200)
	local retryable = net.ReadBool()
	chat.AddText(Gambling.CLR.gold, "Plinko | ", color_white, reason)
	dropPending = false
	if !retryable then
		StopAllAutoDrop()
	end
	for _, page in pairs(pages) do
		if page.built and IsValid(page.statusLabel) and IsValid(page.board) and #page.board.balls == 0 then
			page.statusLabel:SetText("Pick a risk, set your bet, then drop")
			LayoutPage(page)
		end
	end
end)

net.Receive("Plinko.ChatMsg", function()
	local msg = string.sub(net.ReadString() or "", 1, 200)
	chat.AddText(Gambling.CLR.gold, "Plinko | ", color_white, msg)
end)

hook.Add("Think", "Plinko.ClientUI", function()
	if !IsValid(GetMenu()) then return end

	if dropPending and CurTime() > dropSentAt + 10 then
		dropPending = false
	end

	local landT = GetLandTime()
	for _, page in pairs(pages) do
		if page.built then
			if IsValid(page.board) then
				for i = #page.board.balls, 1, -1 do
					local ball = page.board.balls[i]
					if CurTime() - ball.start >= landT then
						ApplyResult(page, ball)
						table.remove(page.board.balls, i)
					end
				end
			end
			local autoPage = GetAutoDropPage()
			SetControlEnabled(page.dropButton, !autoPage and !dropPending and CurTime() >= dropSentAt + Plinko.DropCooldown)
			if IsValid(page.betEntry) then
				page.betEntry:SetEnabled(!autoPage)
			end
			SetControlEnabled(page.autoButton, !autoPage or autoPage == page)
			for _, btn in ipairs(page.riskButtons or {}) do
				SetControlEnabled(btn, !IsRiskLocked())
			end
			if page.autoDrop and !dropPending and CurTime() >= dropSentAt + Plinko.DropCooldown + 0.1 then
				local minBet = page.useTokens and Plinko.MinTokenBet or Plinko.MinBet
				local maxBet = page.useTokens and Plinko.MaxTokenBet or Plinko.MaxBet
				local amount = page.betAmount or 0
				if amount < minBet or amount > maxBet then
					SetAutoDrop(page, false)
				else
					SubmitDrop(page, true)
				end
			end
		end
	end
end)

if IsValid(Plinko._ClientMenu) then
	Plinko._ClientMenu:Remove()
	Plinko._ClientMenu = nil
	pages = {}
end

