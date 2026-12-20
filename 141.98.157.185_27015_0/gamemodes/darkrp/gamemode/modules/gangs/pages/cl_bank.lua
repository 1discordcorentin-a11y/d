-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_bank.lua
local MIN_DEPOSIT_TXT = DarkRP.formatMoney(5000)
local MAX_DEPOSIT_TXT = DarkRP.formatMoney(10000000)

local function formatAmount(v)
	local n = tonumber(v) or 0
	if n < 0 then n = 0 end
	return DarkRP.formatMoney(n)
end

local function getLevels()
	local gang = LocalPlayer():GetGang()
	return gang and Gangs.Cache.GetContributionLevels(gang) or {}
end

local CONTRIBUTION_PERIODS = {
	{id = "day", label = "Daily"},
	{id = "week", label = "Weekly"},
	{id = "month", label = "Monthly"},
	{id = "all", label = "All-time"},
}

local DEFAULT_PERIOD = "all"

local lastWeekly = {}
local lastContributions = nil
local lastContributionsPeriod = nil

local rebuildWeekly = nil
local rebuildContributions = nil

local function showSubscriptionPrompt(due)
	due = tonumber(due or 0) or 0
	if due <= 0 then return end

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(540, 140)
	frame:Center()
	frame:SetTitle("Gang Subscription")

	local lbl = DankUI.CreateLabel(frame, "Your gang subscription is due: " .. DarkRP.formatMoney(due), "dank_ui.20")
	lbl:SetWrap(true)
	lbl:SetAutoStretchVertical(true)
	lbl:SetTextInset(0, 0)
	lbl:SetPos(14, 40)
	lbl:SetSize(frame:GetWide() - 28, 1)
	timer.Simple(0, function()
		if not IsValid(frame) or not IsValid(lbl) then return end
		lbl:SizeToContentsY()
		local wantH = math.max(140, 40 + lbl:GetTall() + 44)
		frame:SetTall(wantH)
		frame:Center()
	end)

	local pay = vgui.Create("DButton", frame)
	pay:SetSize(frame:GetWide() * 0.5, 30)
	pay:SetPos(0, frame:GetTall() - 30)
	pay:SetText("Pay now")
	pay.DoClick = function()
		net.Start("Gangs.Bank.PaySubscription")
		net.SendToServer()
		frame:Close()
	end

	local later = vgui.Create("DButton", frame)
	later:SetSize(frame:GetWide() * 0.5 + 1, 30)
	later:SetPos(pay:GetWide() - 1, frame:GetTall() - 30)
	later:SetText("Later")
	later.DoClick = function()
		frame:Close()
	end

	frame.PerformLayout = function(s, w, h)
		if IsValid(pay) then
			pay:SetSize(w * 0.5, 30)
			pay:SetPos(0, h - 30)
		end
		if IsValid(later) then
			later:SetSize(w * 0.5 + 1, 30)
			later:SetPos(pay:GetWide() - 1, h - 30)
		end
		if IsValid(lbl) then
			lbl:SetPos(14, 40)
			lbl:SetSize(w - 28, lbl:GetTall())
		end
	end
end

net.Receive("Gangs.Bank.Weekly", function()
	lastWeekly = net.ReadTable() or {}
	if rebuildWeekly then rebuildWeekly() end
end)

net.Receive("Gangs.Bank.Contributions", function()
	lastContributionsPeriod = net.ReadString() or DEFAULT_PERIOD
	lastContributions = net.ReadTable() or {}
	if rebuildContributions then rebuildContributions() end
end)

net.Receive("Gangs.Bank.SubscriptionPrompt", function()
	local due = tonumber(net.ReadString() or "0") or 0
	showSubscriptionPrompt(due)
end)

local function requestWeekly()
	net.Start("Gangs.Bank.GetWeekly")
	net.SendToServer()
end

local function requestContributions(period)
	net.Start("Gangs.Bank.GetContributions")
		net.WriteString(period or DEFAULT_PERIOD)
	net.SendToServer()
end

local function buildRankList(gang)
	local ranks = table.Merge(Gangs.Cache.GetRanks(gang) or {}, Gangs.DefaultRanks or {})
	ranks["owner"] = ranks["owner"] == "*" and {weight = 10} or ranks["owner"]
	return ranks
end

local function rowGradientColor(gang, rankName)
	local t = gang and Gangs.Cache.GetRankChatColorsTable(gang)
	if t and t[rankName] then
		local c = Gangs.StringToColor(t[rankName])
		if c then return c end
	end
	if rankName == "owner" then
		return HSVToColor(360, 1, 1)
	end
	local ranksMerged = table.Merge(Gangs.Cache.GetRanks(gang) or {}, Gangs.DefaultRanks or {})
	local rankEntry = ranksMerged[rankName]
	local weight = istable(rankEntry) and rankEntry["weight"]
	if weight then
		return HSVToColor(weight * 90, weight * 0.18, weight * 0.18)
	end
	return Color(90, 90, 90)
end

local function drawOutlinedText(txt, font, x, y, xAlign)
	draw.SimpleTextOutlined(
		txt or "",
		font or "dank_ui.20",
		x or 0,
		y or 0,
		Color(255, 255, 255, 255),
		xAlign or TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER,
		1,
		Color(0, 0, 0, 255)
	)
end

local function addGradientRow(scroll, gang, rankName, name, rightText)
	local color = rowGradientColor(gang, rankName)
	local row = vgui.Create("DPanel", scroll)
	scroll:AddItem(row)
	row:SetSize(scroll:GetWide(), 44)
	local leftTxt = Gangs.Cache.GetRankName(gang, rankName) .. " | " .. (name or "?")
	local rightTxt = rightText or ""
	row.Paint = function(self, w, h, col)
		col = col or color_white
		draw.Gradient(self, scroll, w - 2, h, color, 0.25, "left", Color(50, 50, 50, col.a), 1, 1)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	row.PaintOver = function(self, w, h)
		drawOutlinedText(leftTxt, "dank_ui.20", 10, h / 2, TEXT_ALIGN_LEFT)
		drawOutlinedText(rightTxt, "dank_ui.20", w - 10, h / 2, TEXT_ALIGN_RIGHT)
	end
end

function Gangs.CreateBankPage(menu, panel)
	local gang = LocalPlayer():GetGang()
	if not gang then return end

	local selectedPeriod = DEFAULT_PERIOD

	requestWeekly()
	requestContributions(selectedPeriod)

	local qTL = vgui.Create("DPanel", panel)
	local qTR = vgui.Create("DPanel", panel)
	local qBL = vgui.Create("DPanel", panel)
	local qBR = vgui.Create("DPanel", panel)

	for _, q in ipairs({qTL, qTR, qBL, qBR}) do
		q.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
	end

	local hdrTL = DankUI.CreateLabel(qTL, "Gang bank", "dank_ui.medium")

	local balanceCard = vgui.Create("DPanel", qTL)
	balanceCard.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(35, 35, 35, 255))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local balanceHdr = DankUI.CreateLabel(balanceCard, "Balance", "dank_ui.small")
	balanceHdr:SetTextColor(Color(200, 200, 200))
	local bankLbl = DankUI.CreateLabel(balanceCard, formatAmount(Gangs.Cache.GetBankBalance(gang)), "dank_ui.medium")

	local actionsCard = vgui.Create("DPanel", qTL)
	actionsCard.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(40, 40, 40, 255))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local actionsHdr = DankUI.CreateLabel(actionsCard, "Deposit / Withdraw", "dank_ui.small")
	actionsHdr:SetTextColor(Color(200, 200, 200))
	local hintMin = DankUI.CreateLabel(actionsCard, "Min per deposit: " .. MIN_DEPOSIT_TXT, "dank_ui.small")
	local hintMax = DankUI.CreateLabel(actionsCard, "Max per deposit: " .. MAX_DEPOSIT_TXT, "dank_ui.small")
	for _, h in ipairs({hintMin, hintMax}) do
		h:SetTextColor(Color(200, 200, 200))
	end

	local entry = vgui.Create("DTextEntry", actionsCard)
	entry:SetNumeric(true)
	entry:SetValue("5000")
	entry:SetUpdateOnType(true)

	local entryPretty = DankUI.CreateLabel(actionsCard, "", "dank_ui.20")
	entryPretty:SetTextColor(Color(200, 200, 200))

	local function updateEntryPretty()
		local n = tonumber(entry:GetValue() or "0") or 0
		entryPretty:SetText(DarkRP.formatMoney(n))
		entryPretty:SizeToContents()
	end
	updateEntryPretty()
	entry.OnTextChanged = updateEntryPretty
	entry.OnValueChange = updateEntryPretty

	local deposit = vgui.Create("DButton", actionsCard)
	deposit:SetText("Deposit")
	deposit.DoClick = function()
		net.Start("Gangs.Bank.Deposit")
			net.WriteString(entry:GetValue() or "")
		net.SendToServer()
	end

	local withdraw = vgui.Create("DButton", actionsCard)
	withdraw:SetText("Withdraw")
	withdraw:SetEnabled(Gangs.Permissions.HasPermission("b") or LocalPlayer():GetGangRank() == "owner")
	withdraw.DoClick = function()
		net.Start("Gangs.Bank.Withdraw")
			net.WriteString(entry:GetValue() or "")
		net.SendToServer()
	end

	local hdrTR = DankUI.CreateLabel(qTR, "Subscription fees (per rank)", "dank_ui.medium")
	local levelsScroll = vgui.Create("dank_ui.scroll", qTR)
	levelsScroll:SetPadding(-1)
	local saveLevels = vgui.Create("DButton", qTR)
	saveLevels:SetText("Save contribution levels")
	saveLevels:SetEnabled(LocalPlayer():GetGangRank() == "owner")
	local levelInputs = {}

	local function buildLevelsEditor()
		levelsScroll:Reset()
		table.Empty(levelInputs)
		local levels = table.Copy(getLevels())
		local ranks = buildRankList(gang)
		for rankName, rankData in SortedPairsByMemberValue(ranks, "weight", true) do
			local color = rowGradientColor(gang, rankName)
			local displayName = Gangs.Cache.GetRankName(gang, rankName)
			local row = vgui.Create("DPanel", levelsScroll)
			levelsScroll:AddItem(row)
			row:SetSize(levelsScroll:GetWide(), 42)
			row.Paint = function(self, w, h, col)
				col = col or color_white
				draw.Gradient(self, levelsScroll, w - 2, h, color, 0.25, "left", Color(50, 50, 50, col.a), 1, 1)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			row.PaintOver = function(self, w, h)
				drawOutlinedText(displayName, "dank_ui.20", 10, h / 2, TEXT_ALIGN_LEFT)
			end
			local inp = vgui.Create("DTextEntry", row)
			inp:SetNumeric(true)
			inp:SetValue(tostring(tonumber(levels[rankName] or 0) or 0))
			inp:SetUpdateOnType(true)
			inp:SetEnabled(saveLevels:IsEnabled())
			inp:SetSize(120, 26)
			inp:SetPos(row:GetWide() - inp:GetWide() - 8, row:GetTall() / 2 - inp:GetTall() / 2)
			levelInputs[rankName] = inp

			local pretty = DankUI.CreateLabel(row, "", "dank_ui.small")
			pretty:SetTextColor(Color(200, 200, 200))

			local function updatePretty()
				local n = tonumber(inp:GetValue() or "0") or 0
				pretty:SetText(DarkRP.formatMoney(n))
				pretty:SizeToContents()
			end
			updatePretty()

			inp.OnTextChanged = function()
				updatePretty()
			end

			inp.OnValueChange = function()
				updatePretty()
			end

			row.PerformLayout = function(self, w, h)
				if IsValid(inp) then
					inp:SetPos(w - inp:GetWide() - 8, h / 2 - inp:GetTall() / 2)
				end
				if IsValid(pretty) and IsValid(inp) then
					pretty:SetPos(inp.x - pretty:GetWide() - 8, h / 2 - pretty:GetTall() / 2)
				end
			end
			row:InvalidateLayout(true)
		end
	end

	saveLevels.DoClick = function()
		if saveLevels._nextClick and saveLevels._nextClick > CurTime() then return end
		saveLevels._nextClick = CurTime() + 1

		local out = {}
		for rankName, inp in pairs(levelInputs) do
			if IsValid(inp) then
				out[rankName] = tonumber(inp:GetValue() or "0") or 0
			end
		end
		local conf = vgui.Create("dank_ui.confirm")
		conf:SetQuestion("Save subscription fees (per rank) to the server?")
		conf.OnYes = function()
			net.Start("Gangs.Bank.SetLevels")
				net.WriteTable(out)
			net.SendToServer()
			if IsValid(conf) then conf:Remove() end
		end
	end

	local hdrBL = DankUI.CreateLabel(qBL, "Weekly (subscription)", "dank_ui.medium")
	local refBL = vgui.Create("DButton", qBL)
	refBL:SetText("Refresh")
	refBL.DoClick = requestWeekly
	local wkScroll = vgui.Create("dank_ui.scroll", qBL)
	wkScroll:SetPadding(-1)

	local hdrBR = DankUI.CreateLabel(qBR, "Contributions", "dank_ui.medium")
	local refBR = vgui.Create("DButton", qBR)
	refBR:SetText("Refresh")
	refBR.DoClick = function() requestContributions(selectedPeriod) end

	local periodButtons = {}
	local function refreshPeriodButtonStates()
		for id, btn in pairs(periodButtons) do
			if IsValid(btn) then btn:SetSelected(id == selectedPeriod) end
		end
	end

	for _, p in ipairs(CONTRIBUTION_PERIODS) do
		local btn = vgui.Create("DButton", qBR)
		btn:SetText(p.label)
		btn.DoClick = function()
			if selectedPeriod == p.id then return end
			selectedPeriod = p.id
			refreshPeriodButtonStates()
			requestContributions(selectedPeriod)
			if rebuildContributions then rebuildContributions() end
		end
		periodButtons[p.id] = btn
	end
	refreshPeriodButtonStates()

	local alScroll = vgui.Create("dank_ui.scroll", qBR)
	alScroll:SetPadding(-1)

	local function doRebuildWeekly()
		if not IsValid(wkScroll) then return end
		wkScroll:Reset()
		local bySteam = {}
		for _, row in ipairs(lastWeekly or {}) do
			if row and row.steamid then
				bySteam[row.steamid] = tonumber(row.total) or 0
			end
		end
		local members = Gangs.Cache.GetMembers(gang) or {}
		for steamid, m in pairs(members) do
			local rank = m.rank or "member"
			local expected = tonumber(getLevels()[rank] or 0) or 0
			local paid = tonumber(bySteam[steamid] or 0) or 0
			addGradientRow(wkScroll, gang, rank, m.name or steamid, formatAmount(paid) .. " / " .. formatAmount(expected))
		end
	end

	local function addStatusRow(message)
		local row = vgui.Create("DPanel", alScroll)
		alScroll:AddItem(row)
		row:SetSize(alScroll:GetWide(), 44)
		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		row.PaintOver = function(s, w, h)
			drawOutlinedText(message, "dank_ui.20", w / 2, h / 2, TEXT_ALIGN_CENTER)
		end
	end

	local function doRebuildContributions()
		if not IsValid(alScroll) then return end
		alScroll:Reset()

		local periodMatches = lastContributionsPeriod == selectedPeriod
		if not periodMatches or lastContributions == nil then
			addStatusRow("Loading...")
			return
		end

		local rows = lastContributions
		if #rows == 0 then
			addStatusRow("No contributions in this period.")
			return
		end

		for _, row in ipairs(rows) do
			if row and row.steamid then
				local m = Gangs.Cache.GetMemberData(gang, row.steamid)
				local rank = m and m.rank or "-"
				addGradientRow(alScroll, gang, rank, row.name or row.steamid, formatAmount(row.total))
			end
		end
	end

	rebuildWeekly = doRebuildWeekly
	rebuildContributions = doRebuildContributions

	panel.OnRemove = function()
		rebuildWeekly = nil
		rebuildContributions = nil
	end

	local didInitialLists = false

	panel.Think = function()
		if not IsValid(bankLbl) then return end
		local newText = formatAmount(Gangs.Cache.GetBankBalance(gang))
		if bankLbl:GetText() ~= newText then
			bankLbl:SetText(newText)
			bankLbl:SizeToContents()
		end
	end

	local didBuildLevels = false
	function panel:PerformLayout()
		local pw, ph = self:GetWide(), self:GetTall()
		if ph < 80 or pw < 100 then return end
		local top = 8
		local m = 8
		local gw = math.max(200, math.floor((pw - m * 3) / 2))
		local gh = math.max(180, math.floor((ph - top - m * 2) / 2))

		qTL:SetPos(m, top)
		qTL:SetSize(gw, gh)
		qTR:SetPos(m * 2 + gw, top)
		qTR:SetSize(gw, gh)
		qBL:SetPos(m, top + gh + m)
		qBL:SetSize(gw, gh)
		qBR:SetPos(m * 2 + gw, top + gh + m)
		qBR:SetSize(gw, gh)

		local pad = 10
		local yTL = 8
		hdrTL:SetPos(pad, yTL)
		hdrTL:SizeToContents()
		yTL = hdrTL.y + hdrTL:GetTall() + 8

		local btnH = 28

		local cardPad = 10
		local cardGap = 10
		local cardW = gw - cardPad * 2
		local bottomPadTL = 8

		local balanceH = 70
		local actionsTop = yTL + balanceH + cardGap
		local actionsH = gh - actionsTop - bottomPadTL
		if actionsH < 110 then actionsH = 110 end

		balanceCard:SetPos(cardPad, yTL)
		balanceCard:SetSize(cardW, balanceH)
		balanceHdr:SetPos(10, 8)
		balanceHdr:SizeToContents()
		bankLbl:SizeToContents()
		bankLbl:SetPos(10, balanceHdr.y + balanceHdr:GetTall() + 4)

		actionsCard:SetPos(cardPad, actionsTop)
		actionsCard:SetSize(cardW, actionsH)
		local yA = 8
		actionsHdr:SetPos(10, yA)
		actionsHdr:SizeToContents()
		yA = actionsHdr.y + actionsHdr:GetTall() + 6
		hintMin:SetPos(10, yA)
		hintMin:SizeToContents()
		yA = hintMin.y + hintMin:GetTall() + 2
		hintMax:SetPos(10, yA)
		hintMax:SizeToContents()
		yA = hintMax.y + hintMax:GetTall() + 8

		local innerW = cardW - 20
		local btnGap = 8
		local btnW = math.floor((innerW - btnGap) / 2)
		if btnW > 110 then btnW = 110 end
		local buttonsW = btnW * 2 + btnGap
		updateEntryPretty()
		local prettyW = entryPretty:GetWide() + 8
		local entryW = innerW - buttonsW - prettyW - btnGap
		if entryW < 80 then entryW = 80 end

		entry:SetSize(entryW, btnH)
		entry:SetPos(10, yA)
		entryPretty:SetPos(entry.x + entry:GetWide() + 8, yA + entry:GetTall() / 2 - entryPretty:GetTall() / 2)

		withdraw:SetSize(btnW, btnH)
		withdraw:SetPos(10 + innerW - btnW, yA)
		deposit:SetSize(btnW, btnH)
		deposit:SetPos(withdraw.x - btnGap - btnW, yA)

		local hdrY = 8
		local hdrGap = 10
		local bottomPad = 8
		local saveH = 30
		local saveGap = 8

		hdrTR:SetPos(10, hdrY)
		hdrTR:SizeToContents()
		local trHdrBottom = hdrTR.y + hdrTR:GetTall()
		local levelsTop = trHdrBottom + hdrGap
		saveLevels:SetSize(gw - 20, saveH)
		saveLevels:SetPos(10, gh - saveH - bottomPad)
		local levelsH = math.max(48, saveLevels.y - levelsTop - saveGap)
		levelsScroll:SetPos(8, levelsTop)
		levelsScroll:SetSize(gw - 16, levelsH)

		hdrBL:SetPos(10, hdrY)
		hdrBL:SizeToContents()
		refBL:SetSize(72, 22)
		refBL:SetPos(gw - refBL:GetWide() - 8, hdrY)
		local blHdrBottom = math.max(hdrBL.y + hdrBL:GetTall(), refBL.y + refBL:GetTall())
		local wkTop = blHdrBottom + hdrGap
		wkScroll:SetPos(8, wkTop)
		wkScroll:SetSize(gw - 16, math.max(40, gh - wkTop - bottomPad))

		hdrBR:SetPos(10, hdrY)
		hdrBR:SizeToContents()
		refBR:SetSize(72, 22)
		refBR:SetPos(gw - refBR:GetWide() - 8, hdrY)
		local brHdrBottom = math.max(hdrBR.y + hdrBR:GetTall(), refBR.y + refBR:GetTall())

		local filtersTop = brHdrBottom + 6
		local filtersH = 24
		local filterGap = 4
		local filtersArea = gw - 16
		local filterW = math.floor((filtersArea - filterGap * (#CONTRIBUTION_PERIODS - 1)) / #CONTRIBUTION_PERIODS)
		for i, p in ipairs(CONTRIBUTION_PERIODS) do
			local btn = periodButtons[p.id]
			if IsValid(btn) then
				btn:SetSize(filterW, filtersH)
				btn:SetPos(8 + (i - 1) * (filterW + filterGap), filtersTop)
			end
		end

		local alTop = filtersTop + filtersH + hdrGap
		alScroll:SetPos(8, alTop)
		alScroll:SetSize(gw - 16, math.max(40, gh - alTop - bottomPad))

		if not didBuildLevels and gw > 80 then
			didBuildLevels = true
			buildLevelsEditor()
		end

		if not didInitialLists and wkScroll:GetWide() > 60 and alScroll:GetWide() > 60 then
			didInitialLists = true
			doRebuildWeekly()
			doRebuildContributions()
		end
	end

	panel:InvalidateLayout(true)
end

