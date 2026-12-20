-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/crash/cl_crash.lua
Crash.ClientState = Crash.ClientState or {}
local pages = {}
local lastPage = "RPCash"

local function GetMenu()
	return Crash._ClientMenu
end

local function SetMenu(fr)
	Crash._ClientMenu = fr
end

local crashColor = Color(80, 200, 120)
local crashRed = Color(220, 80, 80)
local buttonH = 36
local betLabelH = 22
local footerGap = 5

local function GetFooterHeight()
	return buttonH + footerGap + betLabelH + footerGap + buttonH + 10
end

local function GetState(modeId)
	return Crash.ClientState[modeId]
end

local function BetIsCashedOut(bet)
	return bet.cashedOut == true or bet.cashedOut == 1
end

local function NormalizeBets(bets)
	local normalized = {}
	for steamId, bet in pairs(bets or {}) do
		bet.cashedOut = BetIsCashedOut(bet)
		normalized[tostring(steamId)] = bet
	end
	return normalized
end

local function GetLocalBet(state)
	if !state or !state.bets then return end
	local steamId = LocalPlayer():SteamID64()
	return state.bets[steamId] or state.bets[tostring(steamId)]
end

local function GetLiveMultiplier(state)
	if !state or state.phase != "running" or !state.runStartedAt or state.runStartedAt <= 0 then
		return state and state.multiplier or 1
	end
	return math.floor((1 + math.max(0, CurTime() - state.runStartedAt) * Crash.GrowthPerSecond) * 100) / 100
end

local function FitLabel(label)
	if !IsValid(label) then return end
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
end

local function UpdateBetAmountLabel(page, modeId)
	local mode = Crash.Modes[modeId]
	if !mode or !IsValid(page.betAmountLabel) then return end

	local minBet = mode.min or 1
	local maxBet = mode.max or 1000000000
	local amount = page.betAmount or 0
	local maxText = Crash.FormatMoney(modeId, maxBet)

	if amount > 0 then
		page.betAmountLabel:SetText("Bet: " .. Crash.FormatMoney(modeId, amount) .. " (max " .. maxText .. ")")
	else
		page.betAmountLabel:SetText("Min " .. Crash.FormatMoney(modeId, minBet) .. " | Max " .. maxText)
	end
end

local function UpdateBetButtonState(page, state)
	local localBet = state and GetLocalBet(state)
	local bettingOpen = state and state.phase == "betting"

	if IsValid(page.betButton) then
		page.betButton:SetEnabled(bettingOpen and !localBet)
	end

	if IsValid(page.betEntry) then
		page.betEntry:SetEnabled(bettingOpen and !localBet)
	end
end

local function SubmitBet(page, modeId)
	local mode = Crash.Modes[modeId]
	if !mode then return end

	local minBet = mode.min or 1
	local maxBet = mode.max or 1000000000
	local amount = page.betAmount
	if !amount or amount <= 0 then
		Cloud.Notify("Enter a valid bet amount.")
		return
	end
	if amount < minBet or amount > maxBet then
		Cloud.Notify("Amount must be between " .. Crash.FormatMoney(modeId, minBet) .. " and " .. Crash.FormatMoney(modeId, maxBet) .. ".")
		return
	end

	net.Start("Crash.Bet")
	net.WriteUInt(modeId, 4)
	net.WriteUInt(math.floor(amount), 32)
	net.SendToServer()
end

local function LayoutModePage(page)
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
	if IsValid(page.scroll) then
		page.scroll:SetPos(pad, y)
		page.scroll:SetSize(contentW, math.max(80, panel:GetTall() - y - footerH))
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
end

local function SetupMenu()
	local menu = GetMenu()
	if IsValid(menu) then return end

	pages = {}
	for modeId, mode in pairs(Crash.Modes) do
		pages[mode.name] = {id = modeId, panel = false, built = false}
	end

	local w, h = math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800)
	menu = vgui.Create("dank_ui.top_menu")
	SetMenu(menu)
	menu:SetSize(w, h)
	menu:Center()
	menu:SetTitle("Crash")
	menu:SetLastPage(lastPage)
	menu.OnClose = function()
		RunConsoleCommand("_crash_stop_watching")
	end
	menu.OnNewPage = function(_, title)
		lastPage = title
		local page = pages[title]
		if page then
			net.Start("Crash.WatchMode")
			net.WriteUInt(page.id, 4)
			net.SendToServer()
		end
	end

	for name, page in SortedPairsByMemberValue(pages, "id") do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(name, panel)
		page.panel = panel
	end
end

local function RebuildBetList(page, modeId, state)
	if !IsValid(page.scroll) then return end
	page.scroll:Reset()

	for steamId, bet in pairs(state.bets or {}) do
		local row = vgui.Create("DPanel")
		row:SetTall(32)
		row.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local ply = Cloud.FindPlayer(steamId)
		local nick = IsValid(ply) and ply:Nick() or steamId
		local line = nick .. " - " .. Crash.FormatMoney(modeId, bet.amount)
		if BetIsCashedOut(bet) then
			line = line .. " @ " .. string.format("%.2f", bet.cashoutMultiplier or 0) .. "x"
		end

		local lbl = DankUI.CreateLabel(row, line, "dank_ui.small")
		lbl:SetPos(10, 6)
		page.scroll:AddItem(row)
	end
end

local function BuildModePage(modeId)
	local mode = Crash.Modes[modeId]
	local page = pages[mode.name]
	if !page or !IsValid(page.panel) or page.built then return end

	local panel = page.panel

	page.header = DankUI.CreateLabel(panel, mode.name, "dank_ui.medium")
	page.multLabel = DankUI.CreateLabel(panel, "1.00x", "dank_ui.large")
	page.multLabel:SetColor(crashColor)
	page.statusLabel = DankUI.CreateLabel(panel, "Place your bet", "dank_ui.small")

	page.betAmountLabel = DankUI.CreateLabel(panel, "", "dank_ui.small")
	page.betAmountLabel:SetTextColor(DankUI.TextColor)

	page.betAmount = mode.min or 1

	page.betEntry = vgui.Create("DTextEntry", panel)
	page.betEntry:SetNumeric(true)
	page.betEntry:SetValue(tostring(page.betAmount))
	page.betEntry:SetUpdateOnType(true)
	page.betEntry.OnValueChange = function(_, v)
		page.betAmount = math.floor(tonumber(v) or 0)
		UpdateBetAmountLabel(page, modeId)
	end
	page.betEntry.OnEnter = function()
		SubmitBet(page, modeId)
	end

	page.betButton = vgui.Create("DButton", panel)
	page.betButton:SetText("Place bet")
	page.betButton:SetEnabled(false)
	page.betButton.DoClick = function()
		SubmitBet(page, modeId)
	end

	page.cashOutButton = vgui.Create("DButton", panel)
	page.cashOutButton:SetText("Cash out")
	page.cashOutButton:SetEnabled(false)
	page.cashOutButton.DoClick = function()
		net.Start("Crash.CashOut")
		net.WriteUInt(modeId, 4)
		net.SendToServer()
	end

	page.scroll = vgui.Create("dank_ui.scroll", panel)

	panel.PerformLayout = function()
		LayoutModePage(page)
	end

	page.built = true
	UpdateBetAmountLabel(page, modeId)
	UpdateBetButtonState(page, GetState(modeId))
	LayoutModePage(page)
end

local function HashBets(bets)
	local parts = {}
	for steamId, bet in pairs(bets or {}) do
		parts[#parts + 1] = steamId .. ":" .. bet.amount .. ":" .. tostring(bet.cashedOut) .. ":" .. (bet.cashoutMultiplier or 0)
	end
	table.sort(parts)
	return table.concat(parts, "|")
end

local function UpdateModePage(modeId)
	local state = GetState(modeId)
	local mode = Crash.Modes[modeId]
	local page = mode and pages[mode.name]
	if !state or !page or !page.built then return end

	local localBet = GetLocalBet(state)
	local multiplier = GetLiveMultiplier(state)

	if IsValid(page.multLabel) then
		page.multLabel:SetText(string.format("%.2fx", multiplier))
		if state.phase == "ended" then
			page.multLabel:SetColor(crashRed)
		elseif state.phase == "running" then
			page.multLabel:SetColor(crashColor)
		else
			page.multLabel:SetColor(color_white)
		end
	end

	if IsValid(page.statusLabel) then
		local statusText
		if state.phase == "ended" then
			statusText = "Crashed at " .. string.format("%.2f", state.crashPoint or multiplier) .. "x"
		elseif state.phase == "running" then
			statusText = "Running - cash out before the crash"
		elseif state.phase == "betting" then
			local left = math.max(0, math.ceil((state.bettingEndsAt or 0) - CurTime()))
			statusText = "Betting open (" .. left .. "s)"
		else
			statusText = "Next round soon"
		end
		if page.lastStatusText != statusText then
			page.lastStatusText = statusText
			page.statusLabel:SetText(statusText)
		end
	end

	UpdateBetButtonState(page, state)

	if IsValid(page.cashOutButton) then
		local canCashOut = state.phase == "running" and localBet and !BetIsCashedOut(localBet)
		page.cashOutButton:SetEnabled(canCashOut)
		if canCashOut then
			local payout = Crash.ComputePayout(modeId, localBet.amount, multiplier)
			page.cashOutButton:SetText("Cash out (" .. Crash.FormatMoney(modeId, payout) .. ")")
		else
			page.cashOutButton:SetText("Cash out")
		end
	end

	local betHash = HashBets(state.bets)
	if page.lastBetHash != betHash then
		page.lastBetHash = betHash
		RebuildBetList(page, modeId, state)
	end

	if state.phase == "betting" and !localBet and page.lastPhase and page.lastPhase != "betting" then
		if IsValid(page.betEntry) and !page.betEntry:HasFocus() then
			page.betEntry:SetValue(tostring(mode.min or 1))
		end
	end
	page.lastPhase = state.phase

	if page.lastLayoutPhase != state.phase then
		page.lastLayoutPhase = state.phase
		LayoutModePage(page)
	end
end

local function OnStateReceived(modeId, state)
	state.bets = NormalizeBets(state.bets)
	Crash.ClientState[modeId] = state

	if !IsValid(GetMenu()) then
		SetupMenu()
	end

	BuildModePage(modeId)
	UpdateModePage(modeId)
end

function Crash.Open(modeId)
	SetupMenu()
	local menu = GetMenu()
	if modeId and Crash.Modes[modeId] then
		lastPage = Crash.Modes[modeId].name
		menu:SetLastPage(lastPage)
	end
	net.Start("Crash.Menu")
	net.SendToServer()
	if modeId then
		net.Start("Crash.WatchMode")
		net.WriteUInt(modeId, 4)
		net.SendToServer()
	end
end

net.Receive("Crash.Menu", function()
	SetupMenu()
	for _, page in pairs(pages) do
		net.Start("Crash.WatchMode")
		net.WriteUInt(page.id, 4)
		net.SendToServer()
	end
end)

net.Receive("Crash.State", function()
	local modeId = net.ReadUInt(4)
	local state = {
		phase = net.ReadString(),
		multiplier = net.ReadFloat(),
		bettingEndsAt = net.ReadFloat(),
		runStartedAt = net.ReadFloat(),
		crashPoint = 1,
		bets = {},
	}
	if net.ReadBool() then
		state.crashPoint = net.ReadFloat()
	end
	state.bets = net.ReadTable()
	OnStateReceived(modeId, state)
end)

hook.Add("Think", "Crash.ClientUI", function()
	if !IsValid(GetMenu()) then return end
	for modeId, state in pairs(Crash.ClientState) do
		if state.phase == "running" or state.phase == "betting" or state.phase == "ended" then
			UpdateModePage(modeId)
		end
	end
end)

net.Receive("Crash.Message", function()
	chat.AddText(crashColor, "Crash | ", color_white, net.ReadString())
end)

if IsValid(Crash._ClientMenu) then
	Crash._ClientMenu:Remove()
	Crash._ClientMenu = nil
	pages = {}
end

