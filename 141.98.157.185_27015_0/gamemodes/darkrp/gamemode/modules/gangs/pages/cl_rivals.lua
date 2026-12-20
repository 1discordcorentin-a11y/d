-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_rivals.lua
local function ctxLabel(ctx, inEv)
	local map = {
		world = "Open World",
		package = "Package Event",
		turf_map = "Map Turf",
		turf_event = "Gang Turf Event",
		selection = "Selection Event",
		drug_race = "Drug Race",
		gang_event = "Gang Event",
	}
	local base = map[ctx] or ctx
	if ctx == "world" then return base end
	if tonumber(inEv) == 1 then
		return base .. " (Event Active)"
	end
	return base .. " (Open / Not In Event Window)"
end

local cardBg = Color(22, 22, 30, 248)
local cardOutline = Color(58, 52, 78, 220)
local accentUs = Color(150, 115, 235)
local accentThem = Color(235, 120, 140)
local accentBreak = Color(95, 165, 210)
local textMuted = Color(130, 128, 150)
local textBody = Color(218, 214, 232)
local rowBg = Color(16, 16, 22, 210)

local function paintSection(self, w, h)
	draw.RoundedBox(8, 0, 0, w, h, Color(32, 32, 42, 230))
	surface.SetDrawColor(cardOutline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function isNumericSteam64(s)
	s = tostring(s or "")
	return #s >= 17 and s:match("^%d+$") ~= nil
end

local function displaySlayerName(row)
	local steam = row.steam
	if type(steam) == "number" then
		return "Offline player"
	end
	steam = tostring(steam or "")
	if steam:find("e+", 1, true) or steam:find("E+", 1, true) then
		return "Offline player"
	end
	local nm = row.name and tostring(row.name) or ""
	if nm ~= "" and nm ~= steam and not isNumericSteam64(nm) then
		return nm
	end
	if isNumericSteam64(steam) then
		return "Offline · ···" .. steam:sub(-6)
	end
	return steam ~= "" and steam or "Unknown"
end

function Gangs.CreateRivalsPage(menu, panel)
	local gang = LocalPlayer():GetGang()
	local has = gang and Gangs.Cache.HasItem(gang, Gangs.Rivals.STORE_ITEM)

	local root = vgui.Create("DPanel", panel)
	root:Dock(FILL)
	root:DockPadding(12, 10, 12, 10)
	root.Paint = nil

	if not has then
		local lbl = vgui.Create("DLabel", root)
		lbl:Dock(TOP)
		lbl:DockMargin(0, 8, 0, 0)
		lbl:SetFont("dank_ui.medium")
		lbl:SetText("Purchase Rival System in the Gang Store (50 credits) to unlock rivals and kill tracking.")
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)
		return
	end

	-- Header (title + subtitle, no overlap)
	local header = vgui.Create("DPanel", root)
	header:Dock(TOP)
	header:SetTall(68)
	header.Paint = nil

	local title = vgui.Create("DLabel", header)
	title:SetPos(0, 0)
	title:SetFont("dank_ui.large")
	title:SetText("Rival Gangs")
	title:SizeToContents()

	local sub = vgui.Create("DLabel", header)
	sub:SetPos(0, title:GetTall() + 6)
	sub:SetWide(root:GetWide() > 100 and root:GetWide() - 24 or 400)
	sub:SetFont("dank_ui.small")
	sub:SetTextColor(Color(180, 180, 200))
	sub:SetText("Up to " .. Gangs.Rivals.MAX_RIVALS .. " rivals. Kills count only if your gang has marked theirs as a rival (requires this unlock).")
	sub:SetWrap(true)
	sub:SetAutoStretchVertical(true)

	-- Top rival "nav" row (Add Rival + up to 3 rivals)
	local nav = vgui.Create("DPanel", root)
	nav:Dock(TOP)
	nav:SetTall(34)
	nav:DockMargin(0, 10, 0, 10)
	nav.Paint = nil

	local selectedRivalId = nil
	local navBtns = {}
	for i = 1, (Gangs.Rivals.MAX_RIVALS + 1) do
		local btn = vgui.Create("DButton", nav)
		btn:SetText("")
		btn._navIndex = i
		navBtns[i] = btn
	end

	nav.PerformLayout = function(self, w, h)
		local bw = math.floor(w / 4)
		for i = 1, 4 do
			local b = navBtns[i]
			b:SetPos((i - 1) * bw, 0)
			b:SetSize(i == 4 and (w - (bw * 3)) or bw, h)
		end
	end

	local function openAddRivalPopup()
		local dlg = vgui.Create("dank_ui.frame")
		dlg:SetTitle("Add rival")
		dlg:SetSize(430, 210)
		dlg:Center()
		dlg:MakePopup()

		local hint = vgui.Create("DLabel", dlg)
		hint:SetPos(10, 36)
		hint:SetSize(dlg:GetWide() - 20, 48)
		hint:SetWrap(true)
		hint:SetText("Any online member of the rival gang: SteamID, SteamID64, UserID, or name. Look up first to confirm the gang name.")

		local entry = vgui.Create("DTextEntry", dlg)
		entry:SetPos(10, 92)
		entry:SetSize(dlg:GetWide() - 20, 24)
		entry:SetPlaceholderText("STEAM_0:1:23456 or nickname")

		local statusLbl = vgui.Create("DLabel", dlg)
		statusLbl:SetPos(10, 122)
		statusLbl:SetSize(dlg:GetWide() - 20, 40)
		statusLbl:SetWrap(true)
		statusLbl:SetText("")

		local lookupBtn = vgui.Create("DButton", dlg)
		lookupBtn:SetPos(10, dlg:GetTall() - 38)
		lookupBtn:SetSize(120, 28)
		lookupBtn:SetText("Look up gang")

		local addBtn = vgui.Create("DButton", dlg)
		addBtn:SetPos(140, dlg:GetTall() - 38)
		addBtn:SetSize(120, 28)
		addBtn:SetText("Add rival")
		addBtn:SetEnabled(false)

		local canAdd = Gangs.Permissions.HasPermission("c")
		local lookedUpOk = false
		lookupBtn.DoClick = function()
			Gangs.Rivals.RequestResolveSteam32(entry:GetValue() or "", function(ok, str)
				if !IsValid(dlg) then return end
				lookedUpOk = ok
				if ok then
					statusLbl:SetText("Gang: " .. str)
				else
					statusLbl:SetText(str or "Could not resolve.")
				end
				addBtn:SetEnabled(canAdd and lookedUpOk)
			end)
		end

		addBtn.DoClick = function()
			if !canAdd then return end
			net.Start("Gangs.Rivals.Add")
				net.WriteString(string.Trim(entry:GetValue() or ""))
			net.SendToServer()
			dlg:Close()
		end
	end

	-- Selected rival action row (remove)
	local rivalActions = vgui.Create("DPanel", root)
	rivalActions:Dock(TOP)
	rivalActions:SetTall(36)
	rivalActions:DockMargin(0, 0, 0, 10)
	rivalActions.Paint = nil

	local selectedLbl = vgui.Create("DLabel", rivalActions)
	selectedLbl:SetFont("dank_ui.small")
	selectedLbl:SetTextColor(Color(160, 160, 180))
	selectedLbl:SetText("Select a rival above to view stats.")
	selectedLbl:SetWrap(true)

	local removeBtn = vgui.Create("DButton", rivalActions)
	removeBtn:SetText("Remove rival")
	removeBtn:SetWide(120)
	removeBtn:SetEnabled(false)

	rivalActions.PerformLayout = function(self, w, h)
		removeBtn:SetPos(w - removeBtn:GetWide(), (h - removeBtn:GetTall()) / 2)
		selectedLbl:SetPos(0, (h - selectedLbl:GetTall()) / 2)
		selectedLbl:SetWide(math.max(100, w - removeBtn:GetWide() - 12))
		selectedLbl:SizeToContentsY()
	end

	-- Stats scroll (fills remaining height)
	local statsScroll = vgui.Create("dank_ui.scroll", root)
	statsScroll:Dock(FILL)
	statsScroll:DockMargin(0, 8, 0, 0)

	local statsStack = vgui.Create("DPanel", statsScroll)
	statsStack:SetTall(400)
	statsStack.Paint = nil
	statsScroll:AddItem(statsStack)

	local function clearStatsStack()
		for _, ch in pairs(statsStack:GetChildren()) do
			ch:Remove()
		end
	end

	local function showEmptyStatsHint()
		clearStatsStack()
		local card = vgui.Create("DPanel", statsStack)
		card:Dock(TOP)
		card:SetTall(120)
		card:DockMargin(0, 0, 0, 0)
		card.Paint = function(_, w, h)
			draw.RoundedBox(10, 0, 0, w, h, cardBg)
			surface.SetDrawColor(cardOutline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		local hint = DankUI.CreateLabel(card, "Rival stats", "dank_ui.medium")
		hint:SetPos(18, 16)
		hint:SetTextColor(textBody)
		local sub = DankUI.CreateLabel(card, "Choose a rival above and click Load stats to see leaderboards and kill breakdowns.", "dank_ui.small")
		sub:SetPos(18, 44)
		sub:SetWide(card:GetWide() - 36)
		sub:SetTextColor(textMuted)
		sub:SetWrap(true)
		sub:SetAutoStretchVertical(true)
		card.PerformLayout = function(me, w, _)
			sub:SetWide(w - 36)
			sub:SizeToContentsY()
		end
	end

	showEmptyStatsHint()

	local function addLeaderboardCard(parent, title, subtitle, rows, accent)
		local card = vgui.Create("DPanel", parent)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, 12)
		local rowH = 38
		local bodyH = (#rows == 0) and 44 or (#rows * rowH + 8)
		card:SetTall(120 + bodyH)

		card.Paint = function(_, w, h)
			draw.RoundedBox(10, 0, 0, w, h, cardBg)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
			surface.DrawRect(0, 12, 4, h - 24)
			surface.SetDrawColor(cardOutline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local ttl = DankUI.CreateLabel(card, title, "dank_ui.medium")
		ttl._rivalHdrTitle = true
		ttl:SetTextColor(textBody)

		local sub = DankUI.CreateLabel(card, subtitle, "dank_ui.small")
		sub._rivalHdrSub = true
		sub:SetTextColor(textMuted)
		sub:SetWrap(true)
		sub:SetAutoStretchVertical(true)

		local emptyLbl
		if #rows == 0 then
			emptyLbl = DankUI.CreateLabel(card, "No kills recorded for this matchup yet.", "dank_ui.small")
			emptyLbl._rivalEmpty = true
			emptyLbl:SetTextColor(textMuted)
		else
			for i, row in ipairs(rows) do
				local rp = vgui.Create("DPanel", card)
				rp:SetTall(rowH - 2)
				rp._rivalRowIndex = i
				rp.Paint = function(_, rw, rh)
					draw.RoundedBox(6, 0, 0, rw, rh, rowBg)
				end

				local rk = vgui.Create("DLabel", rp)
				rk:SetFont("dank_ui.small")
				rk:SetText("#" .. i)
				rk:SetTextColor(textMuted)
				rk:SizeToContents()

				local nm = vgui.Create("DLabel", rp)
				nm:SetFont("dank_ui.small")
				nm:SetText(displaySlayerName(row))
				nm:SetTextColor(textBody)

				local kl = vgui.Create("DLabel", rp)
				kl:SetFont("dank_ui.medium")
				kl:SetText(tostring(row.kills or 0))
				kl:SetTextColor(accent)
				kl:SizeToContents()

				rp.PerformLayout = function(me, rw, rh)
					rk:SetPos(10, (rh - rk:GetTall()) / 2)
					kl:SetPos(rw - kl:GetWide() - 12, (rh - kl:GetTall()) / 2)
					nm:SetPos(44, (rh - nm:GetTall()) / 2)
					nm:SetWide(math.max(40, rw - 44 - kl:GetWide() - 24))
				end
			end
		end

		card.PerformLayout = function(me, w, _)
			ttl:SetPos(16, 12)
			ttl:SizeToContents()
			sub:SetPos(16, ttl:GetY() + ttl:GetTall() + 10)
			sub:SetWide(math.max(100, w - 32))
			sub:SetText(subtitle)
			sub:SizeToContentsY()
			local headerBottom = sub:GetY() + sub:GetTall() + 14

			local rowPanels = {}
			for _, ch in ipairs(me:GetChildren()) do
				if ch._rivalRowIndex then
					table.insert(rowPanels, ch)
				end
			end
			table.sort(rowPanels, function(a, b)
				return a._rivalRowIndex < b._rivalRowIndex
			end)
			local yy = headerBottom
			for _, ch in ipairs(rowPanels) do
				ch:SetWide(w - 24)
				ch:SetPos(12, yy)
				yy = yy + rowH
			end

			if IsValid(emptyLbl) then
				emptyLbl:SetPos(18, headerBottom + 4)
				emptyLbl:SizeToContents()
				yy = math.max(yy, headerBottom + emptyLbl:GetTall() + 18)
			end

			me:SetTall(yy + 14)
		end
	end

	local function addMugLeaderboardCard(parent, title, subtitle, rows, accent)
		local card = vgui.Create("DPanel", parent)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, 12)
		local rowH = 38
		local bodyH = (#rows == 0) and 44 or (#rows * rowH + 8)
		card:SetTall(120 + bodyH)

		card.Paint = function(_, w, h)
			draw.RoundedBox(10, 0, 0, w, h, cardBg)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
			surface.DrawRect(0, 12, 4, h - 24)
			surface.SetDrawColor(cardOutline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local ttl = DankUI.CreateLabel(card, title, "dank_ui.medium")
		ttl._rivalHdrTitle = true
		ttl:SetTextColor(textBody)

		local sub = DankUI.CreateLabel(card, subtitle, "dank_ui.small")
		sub._rivalHdrSub = true
		sub:SetTextColor(textMuted)
		sub:SetWrap(true)
		sub:SetAutoStretchVertical(true)

		local emptyLbl
		if #rows == 0 then
			emptyLbl = DankUI.CreateLabel(card, "No rival mugging recorded for this matchup yet.", "dank_ui.small")
			emptyLbl._rivalEmpty = true
			emptyLbl:SetTextColor(textMuted)
		else
			for i, row in ipairs(rows) do
				local rp = vgui.Create("DPanel", card)
				rp:SetTall(rowH - 2)
				rp._rivalRowIndex = i
				rp.Paint = function(_, rw, rh)
					draw.RoundedBox(6, 0, 0, rw, rh, rowBg)
				end

				local rk = vgui.Create("DLabel", rp)
				rk:SetFont("dank_ui.small")
				rk:SetText("#" .. i)
				rk:SetTextColor(textMuted)
				rk:SizeToContents()

				local nm = vgui.Create("DLabel", rp)
				nm:SetFont("dank_ui.small")
				nm:SetText(displaySlayerName(row))
				nm:SetTextColor(textBody)

				local amt = vgui.Create("DLabel", rp)
				amt:SetFont("dank_ui.medium")
				amt:SetText(DarkRP.formatMoney(tonumber(row.amount) or 0))
				amt:SetTextColor(accent)
				amt:SizeToContents()

				rp.PerformLayout = function(me, rw, rh)
					rk:SetPos(10, (rh - rk:GetTall()) / 2)
					amt:SetPos(rw - amt:GetWide() - 12, (rh - amt:GetTall()) / 2)
					nm:SetPos(44, (rh - nm:GetTall()) / 2)
					nm:SetWide(math.max(40, rw - 44 - amt:GetWide() - 24))
				end
			end
		end

		card.PerformLayout = function(me, w, _)
			ttl:SetPos(16, 12)
			ttl:SizeToContents()
			sub:SetPos(16, ttl:GetY() + ttl:GetTall() + 10)
			sub:SetWide(math.max(100, w - 32))
			sub:SetText(subtitle)
			sub:SizeToContentsY()
			local headerBottom = sub:GetY() + sub:GetTall() + 14

			local rowPanels = {}
			for _, ch in ipairs(me:GetChildren()) do
				if ch._rivalRowIndex then
					table.insert(rowPanels, ch)
				end
			end
			table.sort(rowPanels, function(a, b)
				return a._rivalRowIndex < b._rivalRowIndex
			end)
			local yy = headerBottom
			for _, ch in ipairs(rowPanels) do
				ch:SetWide(w - 24)
				ch:SetPos(12, yy)
				yy = yy + rowH
			end

			if IsValid(emptyLbl) then
				emptyLbl:SetPos(18, headerBottom + 4)
				emptyLbl:SizeToContents()
				yy = math.max(yy, headerBottom + emptyLbl:GetTall() + 18)
			end

			me:SetTall(yy + 14)
		end
	end

	local function addBreakdownCard(parent, title, subtitle, rows, accent, softText)
		local card = vgui.Create("DPanel", parent)
		card:Dock(TOP)
		card:DockMargin(0, 0, 0, 12)
		local lineH = 34
		card:SetTall(100 + (#rows == 0 and 40 or #rows * lineH))

		card.Paint = function(_, w, h)
			draw.RoundedBox(10, 0, 0, w, h, cardBg)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 200)
			surface.DrawRect(0, 12, 4, h - 24)
			surface.SetDrawColor(cardOutline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local ttl = DankUI.CreateLabel(card, title, "dank_ui.medium")
		ttl._rivalHdrTitle = true
		ttl:SetTextColor(textBody)

		local sub = DankUI.CreateLabel(card, subtitle, "dank_ui.small")
		sub._rivalHdrSub = true
		sub:SetTextColor(textMuted)
		sub:SetWrap(true)
		sub:SetAutoStretchVertical(true)

		local emptyBd
		if #rows == 0 then
			emptyBd = DankUI.CreateLabel(card, "No breakdown rows yet.", "dank_ui.small")
			emptyBd._rivalEmpty = true
			emptyBd:SetTextColor(textMuted)
		else
			for bi, row in ipairs(rows) do
				local n = tonumber(row.k or row.K) or 0
				local ctxText = ctxLabel(row.context, row.in_event)
				local colTxt = softText or textBody
				local line = vgui.Create("DPanel", card)
				line:SetTall(lineH - 4)
				line._rivalBreakIndex = bi
				line.Paint = function(_, lw, lh)
					draw.RoundedBox(6, 0, 0, lw, lh, rowBg)
					local pw, ph = 42, 22
					local px = lw - pw - 10
					local py = (lh - ph) / 2
					draw.RoundedBox(4, px, py, pw, ph, Color(accent.r, accent.g, accent.b, 48))
					surface.SetDrawColor(accent.r, accent.g, accent.b, 130)
					surface.DrawOutlinedRect(px, py, pw, ph)
					draw.SimpleText(tostring(n), "dank_ui.small", px + pw / 2, py + ph / 2, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					draw.SimpleText(ctxText, "dank_ui.small", 12, lh / 2, colTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
		end

		card.PerformLayout = function(me, w, _)
			ttl:SetPos(16, 12)
			ttl:SizeToContents()
			sub:SetPos(16, ttl:GetY() + ttl:GetTall() + 10)
			sub:SetWide(math.max(100, w - 32))
			sub:SetText(subtitle)
			sub:SizeToContentsY()
			local headerBottom = sub:GetY() + sub:GetTall() + 12

			local lines = {}
			for _, ch in ipairs(me:GetChildren()) do
				if ch._rivalBreakIndex then
					table.insert(lines, ch)
				end
			end
			table.sort(lines, function(a, b)
				return a._rivalBreakIndex < b._rivalBreakIndex
			end)
			local yy = headerBottom
			for _, ch in ipairs(lines) do
				ch:SetWide(w - 24)
				ch:SetPos(12, yy)
				yy = yy + lineH
			end

			if IsValid(emptyBd) then
				emptyBd:SetPos(18, headerBottom + 4)
				emptyBd:SizeToContents()
				yy = math.max(yy, headerBottom + emptyBd:GetTall() + 16)
			end

			me:SetTall(yy + 12)
		end
	end

	local function renderStats(rival, usVsThem, themVsUs, breakUs, breakThem, mugsUs, mugsThem)
		clearStatsStack()
		if not rival or rival == "" then
			showEmptyStatsHint()
			return
		end

		addLeaderboardCard(
			statsStack,
			"Your gang · top slayers",
			"Kills on " .. rival .. " by your members",
			usVsThem,
			accentUs
		)

		addLeaderboardCard(
			statsStack,
			rival .. " · top slayers vs you",
			"Kills on your gang by their members",
			themVsUs,
			accentThem
		)

		addMugLeaderboardCard(
			statsStack,
			"Your gang · top muggers",
			"Total money mugged from " .. rival .. " by your members",
			mugsUs or {},
			accentUs
		)

		addMugLeaderboardCard(
			statsStack,
			rival .. " · top muggers vs you",
			"Total money mugged from your gang by their members",
			mugsThem or {},
			accentThem
		)

		addBreakdownCard(
			statsStack,
			"Where your gang gets them",
			"Kills dealt by context",
			breakUs,
			accentBreak,
			textBody
		)

		addBreakdownCard(
			statsStack,
			"Where they get you",
			"Deaths by context",
			breakThem,
			accentThem,
			Color(235, 200, 205)
		)

		local totalH = 0
		for _, ch in ipairs(statsStack:GetChildren()) do
			totalH = totalH + ch:GetTall() + 12
		end
		statsStack:SetTall(math.max(120, totalH))
		statsStack:InvalidateLayout(true)
		statsScroll:InvalidateLayout(true)
	end

	-- don't override dank_ui.scroll PerformLayout (it manages scrolling/children)
	-- width is handled by root.PerformLayout below

	local function refreshNav()
		local rivals = Gangs.Cache.GetRivals(LocalPlayer():GetGang()) or {}
		for i = 1, 4 do
			local btn = navBtns[i]
			if i == 1 then
				btn:SetText("Add Rival")
				btn:SetEnabled(true)
			else
				local rid = rivals[i - 1]
				btn:SetText(rid and Gangs.Rivals.RivalIdToDisplayName(rid) or "Empty")
				btn:SetEnabled(rid ~= nil)
			end
		end

		if selectedRivalId then
			local still = false
			for _, rid in ipairs(rivals) do
				if tonumber(rid) == tonumber(selectedRivalId) then still = true break end
			end
			if not still then
				selectedRivalId = nil
				selectedLbl:SetText("Select a rival above to view stats.")
				removeBtn:SetEnabled(false)
				showEmptyStatsHint()
			else
				selectedLbl:SetText("Viewing: " .. Gangs.Rivals.RivalIdToDisplayName(selectedRivalId))
			end
		end

		local need = {}
		for _, rid in ipairs(rivals) do
			local n = tonumber(rid)
			if n and n > 0 then
				local gn = Gangs.Cache.GetName(n)
				if (not gn or gn == "") and not Gangs.Rivals._fetchedRivalDisplayNames[n] then
					table.insert(need, n)
				end
			end
		end
		if #need > 0 then
			Gangs.Rivals.QueueRivalDisplayNameFetch(need)
		end
	end

	local function setSelectedRival(rivalGangId)
		selectedRivalId = tonumber(rivalGangId)
		if not selectedRivalId or selectedRivalId <= 0 then
			selectedRivalId = nil
			selectedLbl:SetText("Select a rival above to view stats.")
			removeBtn:SetEnabled(false)
			showEmptyStatsHint()
			return
		end

		local disp = Gangs.Rivals.RivalIdToDisplayName(selectedRivalId)
		selectedLbl:SetText("Viewing: " .. disp)
		removeBtn:SetEnabled(Gangs.Permissions.HasPermission("c"))
		Gangs.Rivals.RequestStats(selectedRivalId, function(rival, u, t, bu, bt, mu, mt)
			if not IsValid(statsStack) then return end
			renderStats(rival, u, t, bu, bt, mu, mt)
		end)
	end

	for i = 1, 4 do
		navBtns[i].DoClick = function()
			if i == 1 then
				openAddRivalPopup()
				return
			end
			local rivals = Gangs.Cache.GetRivals(LocalPlayer():GetGang()) or {}
			local rid = rivals[i - 1]
			if not rid then return end
			setSelectedRival(rid)
		end
	end

	removeBtn.DoClick = function()
		if not selectedRivalId or selectedRivalId <= 0 then return end
		if not Gangs.Permissions.HasPermission("c") then return end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Remove rival: " .. Gangs.Rivals.RivalIdToDisplayName(selectedRivalId) .. "?")
		confirm.OnYes = function()
			net.Start("Gangs.Rivals.Remove")
				net.WriteUInt(selectedRivalId, 13)
			net.SendToServer()
			confirm:Remove()
		end
	end

	Gangs._rivalsNavHookSeq = (Gangs._rivalsNavHookSeq or 0) + 1
	local rivalsNavHookId = "Gangs.RivalsListUpdated." .. Gangs._rivalsNavHookSeq
	local rivalsDnHookId = "Gangs.RivalsDisplayNamesFetched." .. Gangs._rivalsNavHookSeq
	hook.Add("Gangs.RivalsListUpdated", rivalsNavHookId, function()
		if not IsValid(root) then
			hook.Remove("Gangs.RivalsListUpdated", rivalsNavHookId)
			return
		end
		refreshNav()
	end)
	hook.Add("Gangs.RivalsDisplayNamesFetched", rivalsDnHookId, function()
		if not IsValid(root) then
			hook.Remove("Gangs.RivalsDisplayNamesFetched", rivalsDnHookId)
			return
		end
		refreshNav()
	end)
	function root:OnRemove()
		hook.Remove("Gangs.RivalsListUpdated", rivalsNavHookId)
		hook.Remove("Gangs.RivalsDisplayNamesFetched", rivalsDnHookId)
	end

	refreshNav()

	root.PerformLayout = function(self, w, _)
		if not IsValid(header) or not IsValid(title) or not IsValid(sub) or w < 32 then return end
		title:SetPos(0, 0)
		title:SizeToContents()
		sub:SetPos(0, title:GetTall() + 8)
		sub:SetWide(w - 4)
		sub:SizeToContentsY()
		header:SetTall(math.max(56, title:GetTall() + sub:GetTall() + 16))

		if IsValid(statsScroll) and IsValid(statsStack) then
			statsStack:SetWide(math.max(200, statsScroll:GetWide() - 8))
			statsStack:InvalidateLayout(true)
		end
	end
end

