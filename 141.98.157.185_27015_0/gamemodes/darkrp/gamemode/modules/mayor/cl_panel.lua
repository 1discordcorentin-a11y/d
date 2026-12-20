-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mayor/cl_panel.lua
MayorHub = MayorHub or {}
MayorHub.HackedTerroristComputer = MayorHub.HackedTerroristComputer or false

local cached = {
	vault = 0,
	tax = 0,
	interest = 0,
	cp = {},
	players = {},
	cp_online = 0,
	mayor_seconds = 0,
	econ_total = 0,
	econ_tax = 0,
	econ_interest = 0,
	econ_can_afford = true,
	econ_alloc_pct = 0,
	econ_age = 0,
	career_mayor_pharmacy_vault = 0,
	term_drug_income = 0,
	term_wanted_income = 0,
	term_seizure_income = 0,
	term_pharmacy_vault_income = 0,
	can_edit = true,
	mission = {},
}

local fr

MayorHub.LiveTax = MayorHub.LiveTax
MayorHub.LiveInterest = MayorHub.LiveInterest
MayorHub.LiveCPSalary = MayorHub.LiveCPSalary or {} -- [teamId] = salary number (client preview)

local function canEdit()
	return cached.can_edit ~= false
end

-- Chat-backed Actions tab (broadcast, lottery, laws, lockdown) while mayor computer is hacked.
local function canUseMayorComputerActions()
	return canEdit() or MayorHub.HackedTerroristComputer
end

-- Patrol mission controls: CP/mayor hub, not terrorist hacker (server is CP-only).
local function canUseMissionHubControls()
	if MayorHub.HackedTerroristComputer then return false end
	local lp = LocalPlayer()
	return canEdit() or (IsValid(lp) and lp.isCP and lp:isCP())
end

local function sendMissionAction(act)
	if MayorHub.HackedTerroristComputer then return end
	net.Start("MayorHub.MissionsAction")
		net.WriteUInt(act, 3) -- 1 start, 2 join, 3 leave
	net.SendToServer()
end

local function sendAction(id, writeExtra)
	if id ~= 0 and MayorHub.HackedTerroristComputer then return end
	if cached and cached.can_edit == false and id ~= 0 then return end
	net.Start("MayorHub.ClientAction")
		net.WriteUInt(id, 4)
		if writeExtra then writeExtra() end
	net.SendToServer()
end

function MayorHub.Open()
	sendAction(0)
end

local function fmtMoney(n)
	n = math.floor(tonumber(n) or 0)
	if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
	return tostring(n)
end

local function fmtInterval(seconds)
	seconds = math.max(0, tonumber(seconds) or 0)
	if seconds < 60 then return tostring(seconds) .. " seconds" end
	local minutes = math.floor(seconds / 60)
	if minutes < 60 then return tostring(minutes) .. " minutes" end
	local hours = math.floor(minutes / 60)
	minutes = minutes % 60
	if minutes > 0 then
		return string.format("%dh %dm", hours, minutes)
	end
	return string.format("%dh", hours)
end

local function makeTabBar(parent, tabs, onSelect)
	local bar = vgui.Create("DPanel", parent)
	bar:SetTall(32)
	bar:Dock(TOP)
	bar.Paint = function() end

	local selected = 1
	local buttons = {}
	for i, name in ipairs(tabs) do
		local b = vgui.Create("DButton", bar)
		b:Dock(LEFT)
		b:SetWide(130)
		b:SetText(name)
		b:SetSkin("material_dark")
		buttons[i] = b
		b.DoClick = function()
			selected = i
			for k, btn in ipairs(buttons) do
				btn.Selected = k == selected
			end
			onSelect(i)
		end
	end
	buttons[1].Selected = true
	return bar
end

local function dataCommand(question, cmd)
	local entry = vgui.Create("dank_ui.entry")
	entry:SetQuestion(question)
	entry.OnYes = function(_, value)
		LocalPlayer():ConCommand(cmd .. " " .. tostring(value or ""))
	end
end

local function layoutActions(root)
	root:Clear()

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(0)
	scroll:SetSpacing(0)

	local function addButton(text, onClick)
		local btn = vgui.Create("DButton", scroll)
		btn:SetTall(44)
		btn:SetText(text)
		btn:SetSkin("material_dark")
		btn:SetEnabled(canUseMayorComputerActions())
		btn.DoClick = onClick
		scroll:AddItem(btn)
	end

	addButton("Broadcast", function()
		dataCommand("What would you like to say?", "say /broadcast")
	end)

	addButton("Start lottery", function()
		dataCommand("How much? (1000-5000)", "say /lottery")
	end)

	addButton("Add law", function()
		dataCommand("Type the law you would like to add.", "say /addlaw")
	end)

	addButton("Remove law", function()
		dataCommand("Enter the number of the law you would like to remove.", "say /removelaw")
	end)

	addButton("Lockdown", function()
		LocalPlayer():ConCommand("say /lockdown")
	end)

	addButton("Stop lockdown", function()
		LocalPlayer():ConCommand("say /unlockdown")
	end)
end

local function layoutEconomy(root)
	root:Clear()

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(10)
	scroll:SetSpacing(8)

	local accent = DankUI.CloudBlueLight or Color(80, 160, 255, 220)

	local function addCard(title, subtitle, tall)
		local card = vgui.Create("DPanel", scroll)
		card:SetTall(tall or 76)
		card.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(card)

		local header = vgui.Create("DPanel", card)
		header:Dock(TOP)
		header:SetTall(subtitle and 40 or 28)
		header:DockMargin(10, 8, 10, 0)
		header.Paint = function() end

		local titleLbl = DankUI.CreateLabel(header, title, "dank_ui.small")
		titleLbl:SetTextColor(DankUI.TextColor or color_white)
		titleLbl:SetContentAlignment(4)
		titleLbl:Dock(TOP)
		titleLbl:SetTall(20)

		if subtitle then
			local subLbl = DankUI.CreateLabel(header, subtitle, "dank_ui.small")
			subLbl:SetTextColor(Color(200, 200, 200, 220))
			subLbl:SetContentAlignment(4)
			subLbl:Dock(TOP)
			subLbl:SetTall(18)
		end

		local body = vgui.Create("DPanel", card)
		body:Dock(FILL)
		body:DockMargin(10, 6, 10, 10)
		body.Paint = function() end

		return card, body
	end

	local _, vaultBody = addCard("City vault", fmtMoney(cached.vault), 64)
	vaultBody:Remove()

	do
		local tick = Mayor.VAULT_TICK or 300
		local grant = Mayor.VAULT_GRANT or 5000
		local pct = (Mayor.VAULT_INTEREST_MULT or 1.05) * 100 - 100

		local _, body = addCard(
			"Vault automation",
			fmtMoney(grant) .. " every " .. fmtInterval(tick) .. ", plus " .. string.format("%.1f", pct) .. "% interest.",
			64
		)
		body:Remove()
	end

	local _, drugBody = addCard("Drug bust income (term)", fmtMoney(cached.term_drug_income or 0), 64)
	drugBody:Remove()

	local _, wantedBody = addCard("Wanted arrest income (term)", fmtMoney(cached.term_wanted_income or 0), 64)
	wantedBody:Remove()

	local _, seizureBody = addCard("Seizure income (term)", fmtMoney(cached.term_seizure_income or 0), 64)
	seizureBody:Remove()

	local _, pharmacyBody = addCard("Pharmacy legal spread to vault (term)", fmtMoney(cached.term_pharmacy_vault_income or 0), 64)
	pharmacyBody:Remove()

	local _, pharmacyCareerBody = addCard(
		"Pharmacy spread to vault (career)",
		fmtMoney(cached.career_mayor_pharmacy_vault or 0),
		64
	)
	pharmacyCareerBody:Remove()

	local function makeBarSlider(parent, min, max, initial, onChanged)
		local v = tonumber(initial) or 0
		min = tonumber(min) or 0
		max = tonumber(max) or 0
		if max <= min then max = min + 1 end
		v = math.Clamp(v, min, max)

		local pnl = vgui.Create("DPanel", parent)
		pnl:SetTall(22)
		pnl.Paint = function(s, w, h)
			local frac = (v - min) / (max - min)
			frac = math.Clamp(frac, 0, 1)

			local lineY = math.floor(h / 2)
			surface.SetDrawColor(255, 255, 255, 30)
			surface.DrawRect(0, lineY, w, 2)

			local x = math.floor(frac * w)
			surface.SetDrawColor(DankUI.CloudBlueLight or Color(80, 160, 255, 220))
			surface.DrawRect(0, lineY, x, 2)

			local knobW = 10
			local knobH = 14
			local knobX = math.Clamp(x - math.floor(knobW / 2), 0, w - knobW)
			local knobY = math.floor(h / 2 - knobH / 2)
			draw.RoundedBox(2, knobX, knobY, knobW, knobH, Color(230, 230, 230, 230))
		end

		local function setFromX(s, x, w)
			local frac = (w > 0) and (x / w) or 0
			frac = math.Clamp(frac, 0, 1)
			local newV = min + frac * (max - min)
			if newV ~= v then
				v = newV
				if onChanged then onChanged(v) end
				s:InvalidateParent()
			end
		end

		pnl.OnMousePressed = function(s, mc)
			if not canEdit() then return end
			if mc ~= MOUSE_LEFT then return end
			s.dragging = true
			local x = s:CursorPos()
			setFromX(s, x, s:GetWide())
		end

		pnl.OnMouseReleased = function(s, mc)
			if mc ~= MOUSE_LEFT then return end
			s.dragging = false
		end

		pnl.Think = function(s)
			if not canEdit() then s.dragging = false return end
			if not s.dragging then return end
			if not input.IsMouseDown(MOUSE_LEFT) then
				s.dragging = false
				return
			end
			local x = s:CursorPos()
			setFromX(s, x, s:GetWide())
		end

		pnl.GetValue = function() return v end
		pnl.SetValue = function(_, newV)
			v = math.Clamp(tonumber(newV) or 0, min, max)
			if onChanged then onChanged(v) end
		end

		return pnl
	end

	do
		local _, body = addCard(
			"ATM tax",
			"Charged every 20 minutes. Max " .. tostring(Mayor.MAX_TAX_PERCENT) .. "%.",
			104
		)

		local row = vgui.Create("DPanel", body)
		row:Dock(TOP)
		row:SetTall(28)
		row.Paint = function() end

		local btn = vgui.Create("DButton", row)
		btn:Dock(RIGHT)
		btn:SetWide(90)
		btn:SetText("Apply")
		btn:SetSkin("material_dark")
		btn:SetEnabled(canEdit())

		local value = DankUI.CreateLabel(row, string.format("%.4f%%", tonumber(cached.tax) or 0), "dank_ui.small")
		value:SetContentAlignment(6)
		value:Dock(RIGHT)
		value:SetWide(90)
		value:DockMargin(0, 0, 10, 0)

		local slider = makeBarSlider(row, 0, Mayor.MAX_TAX_PERCENT or 0.005, cached.tax, function(v)
			if IsValid(value) then value:SetText(string.format("%.4f%%", tonumber(v) or 0)) end
			MayorHub.LiveTax = tonumber(v) or 0
			if MayorHub.UpdateOverviewAllocation then MayorHub.UpdateOverviewAllocation() end
		end)
		slider:Dock(FILL)
		slider:DockMargin(0, 2, 10, 2)

		btn.DoClick = function()
			sendAction(1, function()
				net.WriteFloat(math.Clamp(slider:GetValue(), 0, Mayor.MAX_TAX_PERCENT or 0.005))
			end)
		end
	end

	do
		local _, body = addCard(
			"ATM interest",
			"Paid every 20 minutes. Funded by vault. Whole percent.",
			104
		)

		local row = vgui.Create("DPanel", body)
		row:Dock(TOP)
		row:SetTall(28)
		row.Paint = function() end

		local btn = vgui.Create("DButton", row)
		btn:Dock(RIGHT)
		btn:SetWide(90)
		btn:SetText("Apply")
		btn:SetSkin("material_dark")
		btn:SetEnabled(canEdit())

		local value = DankUI.CreateLabel(row, tostring(math.floor(tonumber(cached.interest) or 0)) .. "%", "dank_ui.small")
		value:SetContentAlignment(6)
		value:Dock(RIGHT)
		value:SetWide(90)
		value:DockMargin(0, 0, 10, 0)

		local slider = makeBarSlider(row, 0, Mayor.MAX_INTEREST_PERCENT or 20, cached.interest, function(v)
			local iv = math.floor((tonumber(v) or 0) + 0.5)
			if slider and slider.GetValue and math.floor((tonumber(slider:GetValue()) or 0) + 0.5) ~= iv then
				slider:SetValue(iv)
				return
			end
			if IsValid(value) then value:SetText(tostring(iv) .. "%") end
			MayorHub.LiveInterest = iv
			if MayorHub.UpdateOverviewAllocation then MayorHub.UpdateOverviewAllocation() end
		end)
		slider:Dock(FILL)
		slider:DockMargin(0, 2, 10, 2)

		btn.DoClick = function()
			local iv = math.floor((tonumber(slider:GetValue()) or 0) + 0.5)
			sendAction(2, function()
				net.WriteFloat(math.Clamp(iv, 0, Mayor.MAX_INTEREST_PERCENT or 20))
			end)
		end
	end

	do
		local _, body = addCard(
			"Deposit to vault",
			"Moves money from your wallet into the city vault. No withdrawals.",
			104
		)

		local btn = vgui.Create("DButton", body)
		btn:Dock(RIGHT)
		btn:SetWide(110)
		btn:SetText("Deposit")
		btn:SetSkin("material_dark")
		btn:SetEnabled(canEdit())

		local preview = DankUI.CreateLabel(body, fmtMoney(0), "dank_ui.small")
		preview:SetContentAlignment(6)
		preview:Dock(RIGHT)
		preview:SetWide(110)
		preview:DockMargin(0, 0, 10, 0)

		local entryWrap = vgui.Create("DPanel", body)
		entryWrap:Dock(FILL)
		entryWrap.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(35, 35, 35, 255))
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local entry = vgui.Create("DTextEntry", entryWrap)
		entry:Dock(FILL)
		entry:DockMargin(8, 4, 8, 4)
		entry:SetNumeric(true)
		entry:SetPlaceholderText("Amount")

		local function updatePreview()
			preview:SetText(fmtMoney(tonumber(entry:GetValue()) or 0))
		end
		entry.OnChange = updatePreview
		updatePreview()
		entry:SetEnabled(canEdit())

		btn.DoClick = function()
			local n = math.floor(tonumber(entry:GetValue()) or 0)
			if n < 1 then return end
			sendAction(4, function() net.WriteUInt(n, 32) end)
		end
	end

end

local function layoutSalaries(root)
	root:Clear()

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(10)
	scroll:SetSpacing(10)

	local accent = DankUI.CloudBlueLight or Color(80, 160, 255, 220)

	local function addCard(title, subtitle, tall)
		local card = vgui.Create("DPanel", scroll)
		card:SetTall(tall or 90)
		card.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(card)

		local header = vgui.Create("DPanel", card)
		header:Dock(TOP)
		header:SetTall(subtitle and 40 or 28)
		header:DockMargin(10, 8, 10, 0)
		header.Paint = function() end

		local titleLbl = DankUI.CreateLabel(header, title, "dank_ui.small")
		titleLbl:SetTextColor(DankUI.TextColor or color_white)
		titleLbl:SetContentAlignment(4)
		titleLbl:Dock(TOP)
		titleLbl:SetTall(20)

		if subtitle then
			local subLbl = DankUI.CreateLabel(header, subtitle, "dank_ui.small")
			subLbl:SetTextColor(Color(200, 200, 200, 220))
			subLbl:SetContentAlignment(4)
			subLbl:Dock(TOP)
			subLbl:SetTall(18)
		end

		local body = vgui.Create("DPanel", card)
		body:Dock(FILL)
		body:DockMargin(10, 6, 10, 10)
		body.Paint = function() end

		return card, body
	end

	do
		local payIntervalSeconds = 300
		local _, body = addCard(
			"CP payroll",
			"Paid every " .. fmtInterval(payIntervalSeconds) .. ". Salary increases above default are paid from the city vault.",
			62
		)
		body:Remove()
	end

	for _, row in ipairs(cached.cp or {}) do
		local card = vgui.Create("DPanel", scroll)
		card:SetTall(60)
		card.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(card)

		local titleLbl = DankUI.CreateLabel(card, row.name, "dank_ui.small")
		titleLbl:SetTextColor(DankUI.TextColor or color_white)
		titleLbl:SetContentAlignment(4)

		local subLbl = DankUI.CreateLabel(
			card,
			"Default " .. fmtMoney(row.defaultSalary) .. "   Current " .. fmtMoney(row.salary),
			"dank_ui.small"
		)
		subLbl:SetTextColor(Color(200, 200, 200, 220))
		subLbl:SetContentAlignment(4)

		local btn = vgui.Create("DButton", card)
		btn:SetWide(90)
		btn:SetText("Set")
		btn:SetSkin("material_dark")
		btn:SetEnabled(canEdit())

		local value = DankUI.CreateLabel(card, fmtMoney(row.salary), "dank_ui.small")
		value:SetContentAlignment(6)

		local slider = vgui.Create("DNumSlider", card)
		slider:SetText("")
		slider:SetMin(0)
		slider:SetMax(5000)
		slider:SetDecimals(0)
		slider:SetValue(row.salary)
		slider.teamId = row.team
		slider:SetEnabled(canEdit())
		slider.OnValueChanged = function(_, val)
			value:SetText(fmtMoney(val))
			subLbl:SetText("Default " .. fmtMoney(row.defaultSalary) .. "   Current " .. fmtMoney(val))
			MayorHub.LiveCPSalary[slider.teamId] = math.floor(tonumber(val) or 0)
			if MayorHub.UpdateOverviewAllocation then MayorHub.UpdateOverviewAllocation() end
		end

		btn.DoClick = function()
			sendAction(3, function()
				net.WriteUInt(slider.teamId, 16)
				net.WriteUInt(math.floor(slider:GetValue()), 20)
			end)
		end

		card.PerformLayout = function(s, w, h)
			local padL = 12
			local padR = 12
			local gap = 10
			local btnW = 90
			local valW = 110

			local rightW = btnW + gap + valW
			local leftW = math.min(260, math.floor(w * 0.32))
			local sliderX = padL + leftW + gap
			local sliderW = math.max(120, w - sliderX - rightW - padR)

			titleLbl:SetPos(padL, 9)
			titleLbl:SetSize(leftW, 18)
			subLbl:SetPos(padL, 26)
			subLbl:SetSize(leftW, 18)

			btn:SetPos(w - padR - btnW, math.floor(h / 2 - 26 / 2))
			btn:SetTall(26)

			value:SetPos(btn.x - gap - valW, math.floor(h / 2 - 18 / 2))
			value:SetSize(valW, 18)

			slider:SetPos(sliderX, math.floor(h / 2 - 22 / 2))
			slider:SetSize(sliderW, 22)
		end
	end
end

local function layoutCitizens(root)
	root:Clear()

	local filt = vgui.Create("DPanel", root)
	filt:Dock(TOP)
	filt:SetTall(28)
	filt:DockMargin(8, 8, 8, 4)
	filt.Paint = function() end

	local wantOnly = vgui.Create("DCheckBoxLabel", filt)
	wantOnly:Dock(LEFT)
	wantOnly:SetText("Wanted only")
	wantOnly:SizeToContents()
	wantOnly:SetWide(wantOnly:GetWide() + 18)
	wantOnly:DockMargin(0, 4, 14, 0)

	local warOnly = vgui.Create("DCheckBoxLabel", filt)
	warOnly:Dock(LEFT)
	warOnly:SetText("Warranted only")
	warOnly:SizeToContents()
	warOnly:SetWide(warOnly:GetWide() + 18)
	warOnly:DockMargin(0, 4, 14, 0)

	local searchWrap = vgui.Create("DPanel", filt)
	searchWrap:Dock(FILL)
	searchWrap:DockMargin(0, 2, 10, 2)
	searchWrap.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(28, 28, 28, 245))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local search = vgui.Create("DTextEntry", searchWrap)
	search:Dock(FILL)
	search:DockMargin(8, 2, 8, 2)
	search:SetUpdateOnType(true)
	search:SetPlaceholderText("Search citizens")
	search:SetTextColor(DankUI.TextColor or color_white)
	search:SetCursorColor(DankUI.TextColor or color_white)
	search.Paint = function(s, w, h)
		s:DrawTextEntryText(DankUI.TextColor or color_white, DankUI.Red or Color(200, 100, 100, 240), DankUI.TextColor or color_white)
	end

	local refresh = vgui.Create("DButton", filt)
	refresh:Dock(RIGHT)
	refresh:SetWide(80)
	refresh:SetText("Refresh")
	refresh:SetSkin("material_dark")
	refresh.DoClick = function() MayorHub.Open() end

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(4)
	scroll:SetSpacing(4)

	local function repopulate()
		local q = string.Trim(string.lower(search:GetValue() or ""))
		scroll:Reset()
		for _, pl in ipairs(cached.players or {}) do
			if wantOnly:GetChecked() and not pl.wanted then continue end
			if warOnly:GetChecked() and not pl.warrant then continue end
			if q ~= "" then
				local name = string.lower(pl.name or "")
				local job = string.lower(pl.job or "")
				local sid64 = tostring(pl.sid64 or "")
				if not string.find(name, q, 1, true) and not string.find(job, q, 1, true) and not string.find(sid64, q, 1, true) then
					continue
				end
			end

			local row = vgui.Create("DPanel", scroll)
			row:SetTall(88)
			row.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(pl.r or 255, pl.g or 255, pl.b or 255, 40)
				surface.DrawRect(4, 4, 4, h - 8)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local mid = vgui.Create("DPanel", row)
			mid:Dock(FILL)
			mid.Paint = function() end

			local iconSide = 64
			local iconPad = 8

			local iconPanel = vgui.Create("DPanel", mid)
			iconPanel.Paint = function(s, w, h)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local icon = vgui.Create("SpawnIcon", iconPanel)
			icon:Dock(FILL)
			icon:SetModel(pl.model or "models/error.mdl")
			icon:SetMouseInputEnabled(false)

			local textWrap = vgui.Create("DPanel", mid)
			textWrap.Paint = function() end

			local t = (pl.name or "?") .. " - " .. (pl.job or "")
			if pl.wanted then t = t .. " [WANTED]" end
			if pl.warrant then t = t .. " [WARRANT]" end
			if pl.license then t = t .. " [LICENSE]" end

			local lbl = DankUI.CreateLabel(textWrap, t, "dank_ui.small")
			lbl:SetTextColor(DankUI.TextColor or color_white)
			lbl:SetContentAlignment(4)
			lbl:Dock(TOP)
			lbl:SetTall(22)

			local actions = vgui.Create("DPanel", textWrap)
			actions:Dock(TOP)
			actions:SetTall(26)
			actions:DockMargin(0, 4, 0, 0)
			actions.Paint = function() end

			local function addAction(text, actionId)
				local b = vgui.Create("DButton", actions)
				b:Dock(LEFT)
				b:DockMargin(0, 0, 6, 0)
				b:SetText(text)
				b:SetSkin("material_dark")
				b:SetFont("dank_ui.small")
				b:SizeToContents()
				b:SetWide(math.max(72, b:GetWide() + 14))
				b:SetTall(24)
				b:SetEnabled(canEdit())
				b.DoClick = function()
					sendAction(actionId, function() net.WriteString(pl.sid64) end)
				end
			end

			addAction("License+", 5)
			if not pl.cp then
				addAction("License-", 6)
			end
			addAction("Warrant", 7)
			addAction("UnWarrant", 8)
			addAction("Wanted", 9)
			addAction("Unwanted", 10)

			mid.PerformLayout = function(s, mw, mh)
				local lh = lbl:GetTall()
				if lh < 1 then lh = 22 end
				local ah = actions:GetTall()
				if ah < 1 then ah = 26 end
				local textStackH = lh + 4 + ah
				local blockH = math.max(iconSide, textStackH)
				local y0 = math.floor((mh - blockH) / 2)
				y0 = math.max(iconPad, y0)

				local iconY = y0 + math.floor((blockH - iconSide) / 2)
				iconPanel:SetPos(iconPad, iconY)
				iconPanel:SetSize(iconSide, iconSide)

				local textY = y0 + math.floor((blockH - textStackH) / 2)
				textWrap:SetPos(iconPad + iconSide + iconPad, textY)
				textWrap:SetSize(mw - iconPad * 3 - iconSide, textStackH)
			end

			scroll:AddItem(row)
		end
	end

	wantOnly.OnChange = repopulate
	warOnly.OnChange = repopulate
	search.OnValueChange = repopulate
	repopulate()
end

local function layoutUpgrades(root)
	root:Clear()

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(10)
	scroll:SetSpacing(8)

	local accent = DankUI.CloudBlueLight or Color(80, 160, 255, 220)

	local function addCard(title, subtitle, tall)
		local card = vgui.Create("DPanel", scroll)
		card:SetTall(tall or 110)
		card.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(card)

		local header = vgui.Create("DPanel", card)
		header:Dock(TOP)
		header:SetTall(subtitle and 40 or 28)
		header:DockMargin(10, 8, 10, 0)
		header.Paint = function() end

		local titleLbl = DankUI.CreateLabel(header, title, "dank_ui.small")
		titleLbl:SetTextColor(DankUI.TextColor or color_white)
		titleLbl:SetContentAlignment(4)
		titleLbl:Dock(TOP)
		titleLbl:SetTall(20)

		if subtitle then
			local subLbl = DankUI.CreateLabel(header, subtitle, "dank_ui.small")
			subLbl:SetTextColor(Color(200, 200, 200, 220))
			subLbl:SetContentAlignment(4)
			subLbl:Dock(TOP)
			subLbl:SetTall(18)
		end

		local body = vgui.Create("DPanel", card)
		body:Dock(FILL)
		body:DockMargin(10, 6, 10, 10)
		body.Paint = function() end

		return card, body
	end

	local function upgradeCost(amount, base, step)
		amount = math.max(0, math.floor(tonumber(amount) or 0))
		base = math.max(0, math.floor(tonumber(base) or 0))
		step = math.max(1, math.floor(tonumber(step) or 1))
		local units = amount / step
		return math.floor(base * units * units)
	end

	local function makeIntBarSlider(parent, min, max, initial, onChanged)
		local v = math.floor(tonumber(initial) or 0)
		min = math.floor(tonumber(min) or 0)
		max = math.floor(tonumber(max) or 0)
		if max <= min then max = min + 1 end
		v = math.Clamp(v, min, max)

		local pnl = vgui.Create("DPanel", parent)
		pnl:SetTall(22)
		pnl.Paint = function(s, w, h)
			local frac = (v - min) / (max - min)
			frac = math.Clamp(frac, 0, 1)

			local lineY = math.floor(h / 2)
			surface.SetDrawColor(255, 255, 255, 30)
			surface.DrawRect(0, lineY, w, 2)

			local x = math.floor(frac * w)
			surface.SetDrawColor(DankUI.CloudBlueLight or Color(80, 160, 255, 220))
			surface.DrawRect(0, lineY, x, 2)

			local knobW = 10
			local knobH = 14
			local knobX = math.Clamp(x - math.floor(knobW / 2), 0, w - knobW)
			local knobY = math.floor(h / 2 - knobH / 2)
			draw.RoundedBox(2, knobX, knobY, knobW, knobH, Color(230, 230, 230, 230))
		end

		local function setFromX(s, x, w)
			local frac = (w > 0) and (x / w) or 0
			frac = math.Clamp(frac, 0, 1)
			local newV = min + frac * (max - min)
			newV = math.Clamp(math.floor(newV + 0.5), min, max)
			if newV ~= v then
				v = newV
				if onChanged then onChanged(v) end
				s:InvalidateParent()
			end
		end

		pnl.OnMousePressed = function(s, mc)
			if not canEdit() then return end
			if mc ~= MOUSE_LEFT then return end
			s.dragging = true
			local x = s:CursorPos()
			setFromX(s, x, s:GetWide())
		end

		pnl.OnMouseReleased = function(s, mc)
			if mc ~= MOUSE_LEFT then return end
			s.dragging = false
		end

		pnl.Think = function(s)
			if not canEdit() then s.dragging = false return end
			if not s.dragging then return end
			if not input.IsMouseDown(MOUSE_LEFT) then
				s.dragging = false
				return
			end
			local x = s:CursorPos()
			setFromX(s, x, s:GetWide())
		end

		pnl.GetValue = function() return v end
		pnl.SetValue = function(_, nv)
			nv = math.Clamp(math.floor(tonumber(nv) or 0), min, max)
			if nv == v then return end
			v = nv
			if onChanged then onChanged(v) end
			pnl:InvalidateParent()
		end

		return pnl
	end

	local up = MayorHub.LiveUpgrades or {}
	local liveHealth = tonumber(up.health) or 0
	local liveArmor = tonumber(up.armor) or 0
	local liveSpeed = tonumber(up.speed) or 0
	local liveIthaca = up.ithaca and true or false

	local summaryCard, summaryBody = addCard("Upgrades", "Costs are paid from the city vault every 20 minutes.", 84)
	summaryBody:DockPadding(0, 0, 0, 0)

	local summaryLbl = DankUI.CreateLabel(summaryBody, "", "dank_ui.small")
	summaryLbl:SetTextColor(Color(200, 200, 200, 220))
	summaryLbl:SetContentAlignment(4)
	summaryLbl:Dock(TOP)
	summaryLbl:SetTall(22)

	local function refreshSummary()
		local cH = upgradeCost(liveHealth, 150, 5)
		local cA = upgradeCost(liveArmor, 150, 5)
		local cS = upgradeCost(liveSpeed, 500, 5)
		local cI = liveIthaca and 2500 or 0
		local total = cH + cA + cS + cI
		local vault = math.floor(tonumber(cached.vault) or 0)
		local ok = total <= vault
		summaryLbl:SetText(
			"Total cost per cycle: " .. fmtMoney(total) .. "  vault " .. (ok and "OK" or "NO")
		)
	end

	local function addUpgradeSlider(title, subtitle, min, max, initial, unitSuffix, costBase, costStep, onApply, setLive)
		local _, body = addCard(title, subtitle, 120)

		local row = vgui.Create("DPanel", body)
		row:Dock(TOP)
		row:SetTall(28)
		row.Paint = function() end

		local btn = vgui.Create("DButton", row)
		btn:Dock(RIGHT)
		btn:SetWide(90)
		btn:SetText("Apply")
		btn:SetSkin("material_dark")
		btn:SetEnabled(canEdit())
		btn.DoClick = onApply

		local costLbl = DankUI.CreateLabel(row, "", "dank_ui.small")
		costLbl:SetContentAlignment(6)
		costLbl:Dock(RIGHT)
		costLbl:SetWide(160)
		costLbl:DockMargin(0, 0, 10, 0)

		local valueLbl = DankUI.CreateLabel(row, "", "dank_ui.small")
		valueLbl:SetContentAlignment(6)
		valueLbl:Dock(RIGHT)
		valueLbl:SetWide(90)
		valueLbl:DockMargin(0, 0, 10, 0)

		local slider = makeIntBarSlider(row, min, max, initial, function(v)
			if setLive then setLive(v) end
			MayorHub.LiveUpgrades = {health = liveHealth, armor = liveArmor, speed = liveSpeed, ithaca = liveIthaca}
			valueLbl:SetText(tostring(v) .. (unitSuffix or ""))
			costLbl:SetText(fmtMoney(upgradeCost(v, costBase, costStep)) .. " per cycle")
			refreshSummary()
			if MayorHub.UpdateOverviewAllocation then MayorHub.UpdateOverviewAllocation() end
		end)
		slider:Dock(FILL)
		slider:DockMargin(0, 2, 10, 2)

		slider:SetValue(initial)

		return slider
	end

	local healthSlider
	healthSlider = addUpgradeSlider(
		"Extra health",
		"Adds max health for CPs. Higher values scale cost faster.",
		0,
		50,
		liveHealth,
		"",
		150,
		5,
		function()
			sendAction(11, function() net.WriteUInt(healthSlider:GetValue(), 16) end)
		end,
		function(v) liveHealth = v end
	)

	local armorSlider
	armorSlider = addUpgradeSlider(
		"Extra armor",
		"Sets a minimum armor level for CPs. Higher values scale cost faster.",
		0,
		50,
		liveArmor,
		"",
		150,
		5,
		function()
			sendAction(12, function() net.WriteUInt(armorSlider:GetValue(), 16) end)
		end,
		function(v) liveArmor = v end
	)

	local speedSlider
	speedSlider = addUpgradeSlider(
		"Extra speed",
		"Adds walk and run speed for CPs. Higher values scale cost faster.",
		0,
		50,
		liveSpeed,
		"",
		500,
		5,
		function()
			sendAction(13, function() net.WriteUInt(speedSlider:GetValue(), 16) end)
		end,
		function(v) liveSpeed = v end
	)

	local _, ithBody = addCard("Ithaca", "Gives all CPs an Ithaca while enabled.", 98)
	ithBody:DockPadding(0, 0, 0, 0)

	local ithRow = vgui.Create("DPanel", ithBody)
	ithRow:Dock(TOP)
	ithRow:SetTall(28)
	ithRow.Paint = function() end

	local ithBtn = vgui.Create("DButton", ithRow)
	ithBtn:Dock(RIGHT)
	ithBtn:SetWide(90)
	ithBtn:SetText(liveIthaca and "Disable" or "Enable")
	ithBtn:SetSkin("material_dark")
	ithBtn:SetEnabled(canEdit())
	ithBtn.DoClick = function()
		liveIthaca = not liveIthaca
		MayorHub.LiveUpgrades = {health = liveHealth, armor = liveArmor, speed = liveSpeed, ithaca = liveIthaca}
		ithBtn:SetText(liveIthaca and "Disable" or "Enable")
		refreshSummary()
		if MayorHub.UpdateOverviewAllocation then MayorHub.UpdateOverviewAllocation() end
		sendAction(14, function() net.WriteBool(liveIthaca) end)
	end

	local ithCost = DankUI.CreateLabel(ithRow, fmtMoney(2500) .. " per cycle", "dank_ui.small")
	ithCost:SetContentAlignment(6)
	ithCost:Dock(RIGHT)
	ithCost:SetWide(160)
	ithCost:DockMargin(0, 0, 10, 0)

	local ithLbl = DankUI.CreateLabel(ithRow, "Give Ithaca to all CPs", "dank_ui.small")
	ithLbl:SetTextColor(DankUI.TextColor or color_white)
	ithLbl:SetContentAlignment(4)
	ithLbl:Dock(FILL)
	ithLbl:DockMargin(0, 4, 10, 0)

	MayorHub.LiveUpgrades = {health = liveHealth, armor = liveArmor, speed = liveSpeed, ithaca = liveIthaca}
	refreshSummary()
end

local function layoutCPOverview(root)
	root:Clear()

	local summary = vgui.Create("DPanel", root)
	summary:Dock(TOP)
	summary:SetTall(28)
	summary:DockMargin(8, 8, 8, 4)
	summary.Paint = function() end

	local summaryLbl = DankUI.CreateLabel(summary, "", "dank_ui.small")
	summaryLbl:SetTextColor(DankUI.TextColor or color_white)
	summaryLbl:SetContentAlignment(4)
	summaryLbl:Dock(FILL)

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(4)
	scroll:SetSpacing(4)

	do
		local totalArrests = 0
		local totalWanted = 0
		local totalSeized = 0
		local totalWantedIncome = 0
		local totalTime = 0
		for _, r in ipairs(cached.cp_overview or {}) do
			totalArrests = totalArrests + math.max(0, tonumber(r.arrests) or 0)
			totalWanted = totalWanted + math.max(0, tonumber(r.wantedArrests) or 0)
			totalSeized = totalSeized + math.max(0, tonumber(r.moneySeized) or 0)
			totalWantedIncome = totalWantedIncome + math.max(0, tonumber(r.wantedIncome) or 0)
			totalTime = totalTime + math.max(0, tonumber(r.timeAsCP) or 0)
		end

		local function fmtDur(sec)
			sec = math.max(0, tonumber(sec) or 0)
			local h = math.floor(sec / 3600)
			local m = math.floor((sec % 3600) / 60)
			if h > 0 then
				return string.format("%dh %02dm", h, m)
			end
			return string.format("%dm", m)
		end

		summaryLbl:SetText(
			"Since last restart: arrests " .. tostring(totalArrests)
				.. "  wanted " .. tostring(totalWanted)
				.. "  seized " .. fmtMoney(totalSeized)
				.. "  wanted bonus " .. fmtMoney(totalWantedIncome)
				.. "  CP time " .. fmtDur(totalTime)
		)
	end

	for _, row in ipairs(cached.cp_overview or {}) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetTall(100)
		pnl.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(row.r or 255, row.g or 255, row.b or 255, 40)
			surface.DrawRect(4, 4, 4, h - 8)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local iconPanel = vgui.Create("DPanel", pnl)
		iconPanel:Dock(LEFT)
		iconPanel:SetWide(64)
		iconPanel:DockMargin(8, 8, 8, 8)
		iconPanel.Paint = function(s, w, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local icon = vgui.Create("SpawnIcon", iconPanel)
		icon:Dock(FILL)
		icon:SetModel(row.model or "models/error.mdl")
		icon:SetMouseInputEnabled(false)

		local textWrap = vgui.Create("DPanel", pnl)
		textWrap:Dock(FILL)
		textWrap:DockMargin(0, 8, 8, 8)
		textWrap.Paint = function() end

		local function fmtDur(sec)
			sec = math.max(0, tonumber(sec) or 0)
			local h = math.floor(sec / 3600)
			local m = math.floor((sec % 3600) / 60)
			if h > 0 then
				return string.format("%dh %02dm", h, m)
			end
			return string.format("%dm", m)
		end

		local top = (row.name or "?") .. " - " .. (row.job or "")
		local lbl = DankUI.CreateLabel(textWrap, top, "dank_ui.small")
		lbl:SetTextColor(DankUI.TextColor or color_white)
		lbl:SetContentAlignment(4)
		lbl:SetTall(22)

		local totalStats =
			"Total: arrests "
			.. tostring(row.tot_arrests or 0)
			.. "  wanted "
			.. tostring(row.tot_wanted or 0)
			.. "  seized "
			.. fmtMoney(row.tot_seized or 0)
			.. "  best seize "
			.. fmtMoney(row.tot_hi_seize or 0)
			.. "  CP time "
			.. fmtDur(row.tot_cp_time or 0)

		local totLbl = DankUI.CreateLabel(textWrap, totalStats, "dank_ui.small")
		totLbl:SetTextColor(Color(180, 220, 180, 235))
		totLbl:SetContentAlignment(4)
		totLbl:SetTall(20)

		local sessionStats =
			"This session: arrests "
			.. tostring(row.arrests or 0)
			.. "  wanted "
			.. tostring(row.wantedArrests or 0)
			.. "  seized "
			.. fmtMoney(row.moneySeized or 0)
			.. "  wanted bonus "
			.. fmtMoney(row.wantedIncome or 0)
			.. "  time "
			.. fmtDur(row.timeAsCP or 0)

		local sub = DankUI.CreateLabel(textWrap, sessionStats, "dank_ui.small")
		sub:SetTextColor(Color(200, 200, 200, 220))
		sub:SetContentAlignment(4)
		sub:SetTall(20)

		textWrap.PerformLayout = function(s, w, h)
			local gap = 2
			local totalH = lbl:GetTall() + gap + totLbl:GetTall() + gap + sub:GetTall()
			local y = math.floor((h - totalH) / 2)
			y = math.max(0, y)

			lbl:SetPos(0, y)
			lbl:SetWide(w)

			totLbl:SetPos(0, y + lbl:GetTall() + gap)
			totLbl:SetWide(w)

			sub:SetPos(0, y + lbl:GetTall() + gap + totLbl:GetTall() + gap)
			sub:SetWide(w)
		end

		scroll:AddItem(pnl)
	end
end

local function layoutMissions(root)
	timer.Remove("MayorHub.Missions.Refresh")
	root:Clear()

	local scroll = vgui.Create("dank_ui.scroll", root)
	scroll:Dock(FILL)
	scroll:SetPadding(10)
	scroll:SetSpacing(8)

	local accent = DankUI.CloudBlueLight or Color(80, 160, 255, 220)
	local function addCard(title, subtitle, tall)
		local card = vgui.Create("DPanel", scroll)
		card:SetTall(tall or 90)
		card.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(card)

		local header = vgui.Create("DPanel", card)
		header:Dock(TOP)
		header:SetTall(subtitle and 40 or 28)
		header:DockMargin(10, 8, 10, 0)
		header.Paint = function() end

		local titleLbl = DankUI.CreateLabel(header, title, "dank_ui.small")
		titleLbl:SetTextColor(DankUI.TextColor or color_white)
		titleLbl:SetContentAlignment(4)
		titleLbl:Dock(TOP)
		titleLbl:SetTall(20)

		if subtitle then
			local subLbl = DankUI.CreateLabel(header, subtitle, "dank_ui.small")
			subLbl:SetTextColor(Color(200, 200, 200, 220))
			subLbl:SetContentAlignment(4)
			subLbl:Dock(TOP)
			subLbl:SetTall(18)
		end

		local body = vgui.Create("DPanel", card)
		body:Dock(FILL)
		body:DockMargin(10, 6, 10, 10)
		body.Paint = function() end
		return card, body
	end

	local ms = cached.mission or {}
	local active = ms.active and true or false

	local subtitle = "Join using the mission prompt on your screen, or Join below. Move together at each checkpoint. Reward " .. fmtMoney(ms.rewardEach or 0) .. " each, vault +" .. fmtMoney(ms.vaultEach or 0) .. " per paid CP."
	local _, body = addCard("Patrol", subtitle, 120)

	local status = DankUI.CreateLabel(body, "", "dank_ui.small")
	status:SetTextColor(Color(200, 200, 200, 220))
	status:SetContentAlignment(4)
	status:Dock(TOP)
	status:SetTall(22)

	local row = vgui.Create("DPanel", body)
	row:Dock(TOP)
	row:SetTall(28)
	row.Paint = function() end

	local actionBtn = vgui.Create("DButton", row)
	actionBtn:Dock(RIGHT)
	actionBtn:SetWide(120)
	actionBtn:SetText("")
	actionBtn:SetSkin("material_dark")
	actionBtn.DoClick = function() end
	-- Local UI lock to avoid net cooldown making the button feel "dead".
	actionBtn._lockUntil = 0

	local function fmtDur(sec)
		sec = math.max(0, tonumber(sec) or 0)
		local m = math.floor(sec / 60)
		local s = math.floor(sec % 60)
		if m > 0 then return string.format("%dm %02ds", m, s) end
		return string.format("%ds", s)
	end

	local function refresh()
		if not IsValid(status) or not IsValid(actionBtn) then
			timer.Remove("MayorHub.Missions.Refresh")
			return
		end
		ms = cached.mission or {}
		active = ms.active and true or false
		local locked = (tonumber(actionBtn._lockUntil) or 0) > CurTime()
		if not active then
			status:SetText("No active mission. Cooldown: " .. fmtDur(ms.cooldown or 0))
			actionBtn:SetEnabled(canUseMissionHubControls() and not locked)
			actionBtn:SetText("Start patrol")
			actionBtn.DoClick = function()
				actionBtn._lockUntil = CurTime() + 1
				sendMissionAction(1)
			end
			return
		end

		if ms.status == "pre" and (tonumber(ms.startsIn) or 0) > 0 then
			status:SetText("Starting in " .. fmtDur(ms.startsIn or 0) .. ". Accept the on-screen prompt or tap Join here.")
		else
			local prog = "Checkpoint " .. tostring(ms.checkpoint or 0) .. "/" .. tostring(ms.total or 0)
				.. "  need " .. tostring(ms.required or 0)
				.. "  ends in " .. fmtDur(ms.endsIn or 0)
			status:SetText(prog)
		end

		actionBtn:SetEnabled(canUseMissionHubControls() and not locked)
		if ms.joined then
			actionBtn:SetText("Leave mission")
			actionBtn.DoClick = function()
				actionBtn._lockUntil = CurTime() + 1
				actionBtn:SetText("Leaving...")
				sendMissionAction(3)
			end
		else
			actionBtn:SetText("Join mission")
			actionBtn.DoClick = function()
				actionBtn._lockUntil = CurTime() + 1
				actionBtn:SetText("Joining...")
				sendMissionAction(2)
			end
		end
	end

	refresh()

	timer.Create("MayorHub.Missions.Refresh", 0.5, 0, function()
		if not IsValid(root) or not IsValid(status) or not IsValid(actionBtn) then
			timer.Remove("MayorHub.Missions.Refresh")
			return
		end
		refresh()
	end)
	root.OnRemove = function()
		timer.Remove("MayorHub.Missions.Refresh")
	end
end

local function openFrame()
	if IsValid(fr) then fr:Remove() end
	fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() * 0.55, ScrH() * 0.75)
	fr:SetTitle(MayorHub.HackedTerroristComputer and "Mayor computer (hacked)" or "Mayor control panel")
	fr:Center()

	if Cloud and (Cloud.DevMode or Cloud.QAMode) then
		local qaBtn = vgui.Create("DButton", fr)
		qaBtn:SetText("[QA] Cycle")
		qaBtn:SetSkin("material_dark")
		qaBtn:SetFont("dank_ui.small")
		qaBtn:SetTall(24)
		qaBtn:SetWide(90)
		qaBtn:SetEnabled(not MayorHub.HackedTerroristComputer)
		qaBtn.DoClick = function()
			net.Start("MayorHub.QACycle")
			net.SendToServer()
		end

		local oldLayout = fr.PerformLayout
		fr.PerformLayout = function(s, w, h)
			if oldLayout then oldLayout(s, w, h) end
			if not IsValid(qaBtn) then return end
			local pad = 6
			local closeW = 30
			qaBtn:SetPos(w - closeW - pad - qaBtn:GetWide(), 3)
		end
	end

	local body = vgui.Create("DPanel", fr)
	body:SetPos(0, 30)
	body:SetSize(fr:GetWide(), fr:GetTall() - 30)
	body.Paint = function() end

	local overview = vgui.Create("DPanel", body)
	overview:Dock(TOP)
	overview:SetTall(108)
	overview:DockMargin(8, 8, 8, 6)
	overview.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local function fmtDuration(seconds)
		seconds = math.max(0, tonumber(seconds) or 0)
		local h = math.floor(seconds / 3600)
		local m = math.floor((seconds % 3600) / 60)
		local s = math.floor(seconds % 60)
		if h > 0 then
			return string.format("%dh %02dm", h, m)
		end
		if m > 0 then
			return string.format("%dm %02ds", m, s)
		end
		return string.format("%ds", s)
	end

	local vaultText = DankUI.CreateLabel(overview, "Vault: " .. fmtMoney(cached.vault), "dank_ui.small")
	vaultText:SetTextColor(DankUI.TextColor or color_white)

	local cpText = DankUI.CreateLabel(overview, "CPs online: " .. tostring(cached.cp_online or 0), "dank_ui.small")
	cpText:SetTextColor(DankUI.TextColor or color_white)

	local sinceText = DankUI.CreateLabel(overview, "Time as mayor: " .. fmtDuration(cached.mayor_seconds or 0), "dank_ui.small")
	sinceText:SetTextColor(DankUI.TextColor or color_white)

	local wantedText = DankUI.CreateLabel(overview, "", "dank_ui.small")
	wantedText:SetTextColor(DankUI.TextColor or color_white)

	local allocText = DankUI.CreateLabel(overview, "", "dank_ui.small")
	allocText:SetTextColor(Color(200, 200, 200, 220))
	allocText:SetContentAlignment(4)
	allocText:SetWrap(true)
	allocText:SetAutoStretchVertical(true)
	allocText:SetTextInset(0, 0)

	local allocBar = vgui.Create("DPanel", overview)
	allocBar:SetTall(10)
	allocBar.Paint = function(s, w, h)
		local pct = math.Clamp(tonumber(cached.econ_alloc_pct) or 0, 0, 200)
		local frac = math.Clamp(pct / 100, 0, 1)
		draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255, 15))
		local ok = cached.econ_can_afford and true or false
		local col = ok and (DankUI.CloudBlueLight or Color(80, 160, 255, 220)) or Color(200, 100, 100, 220)
		draw.RoundedBox(0, 0, 0, math.floor(w * frac), h, Color(col.r, col.g, col.b, 140))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local function computeBankForecast(totalBalance, vaultBalance, taxPct, interestPct)
		totalBalance = math.max(0, math.floor(tonumber(totalBalance) or 0))
		vaultBalance = math.max(0, math.floor(tonumber(vaultBalance) or 0))
		taxPct = tonumber(taxPct) or 0
		interestPct = tonumber(interestPct) or 0

		local taxF = taxPct / 100
		local intF = interestPct / 100

		local rawTax = totalBalance * taxF
		local tax = math.floor(rawTax)
		local afterTax = totalBalance - tax
		local rawInterest = afterTax * intF
		local interest = math.floor(rawInterest)

		local canAfford = interest <= vaultBalance + tax
		local allocPct = (vaultBalance > 0) and (interest / vaultBalance) * 100 or 0
		return tax, interest, canAfford, allocPct, rawTax, rawInterest
	end

	local function computeCpBonusForecast()
		local map = {}
		for _, row in ipairs(cached.cp or {}) do
			map[tonumber(row.team)] = row
		end

		local totalBonus = 0
		local cpCount = 0
		-- Use live client player list so this updates instantly (and includes bots reliably).
		for _, p in ipairs(player.GetAll()) do
			if not IsValid(p) then continue end
			if not p.isCP or not p:isCP() then continue end
			local tid = tonumber(p:Team())
			local row = tid and map[tid] or nil
			if not row then continue end
			cpCount = cpCount + 1
			local sal = tonumber(MayorHub.LiveCPSalary[tid]) or tonumber(row.salary) or 0
			local def = tonumber(row.defaultSalary) or 0
			totalBonus = totalBonus + math.max(0, math.floor(sal) - math.floor(def))
		end

		local vault = tonumber(cached.vault) or 0
		local pct = (vault > 0) and (totalBonus / vault) * 100 or 0
		local ok = totalBonus <= vault
		return totalBonus, cpCount, pct, ok
	end

	local function computeUpgradesForecast()
		local up = MayorHub.LiveUpgrades or cached.upgrades or {}
		local health = math.max(0, math.floor(tonumber(up.health) or 0))
		local armor = math.max(0, math.floor(tonumber(up.armor) or 0))
		local speed = math.max(0, math.floor(tonumber(up.speed) or 0))
		local ithaca = up.ithaca and true or false

		local function upgradeCost(amount, base, step)
			amount = math.max(0, math.floor(tonumber(amount) or 0))
			base = math.max(0, math.floor(tonumber(base) or 0))
			step = math.max(1, math.floor(tonumber(step) or 1))
			local units = amount / step
			return math.floor(base * units * units)
		end

		local cH = upgradeCost(health, 150, 5)
		local cA = upgradeCost(armor, 150, 5)
		local cS = upgradeCost(speed, 500, 5)
		local cI = ithaca and 2500 or 0
		local total = cH + cA + cS + cI

		local vault = tonumber(cached.vault) or 0
		local pct = (vault > 0) and (total / vault) * 100 or 0
		local ok = total <= vault
		return total, pct, ok
	end

	MayorHub.UpdateOverviewAllocation = function()
		local taxPct = tonumber(MayorHub.LiveTax) or tonumber(cached.tax) or 0
		local interestPct = tonumber(MayorHub.LiveInterest) or tonumber(cached.interest) or 0

		local tax, interest, _canAffordBankOnly, _allocPctBankOnly, rawTax, rawInterest =
			computeBankForecast(cached.econ_total, cached.vault, taxPct, interestPct)

		local cpBonus, cpCount, cpPct, cpOk = computeCpBonusForecast()
		local upgradesCost, upPct, upOk = computeUpgradesForecast()

		local moneyIn = tax
		local moneyOutSalary = cpBonus
		local moneyOutInterest = interest
		local moneyOutUpgrades = upgradesCost
		local net = moneyIn - moneyOutSalary - moneyOutInterest - moneyOutUpgrades

		-- Drive the bar + colors from the full live preview (interest + upgrades + salary bonus).
		local vault = math.max(0, math.floor(tonumber(cached.vault) or 0))
		local totalOut = math.max(0, math.floor(moneyOutSalary + moneyOutInterest + moneyOutUpgrades))
		local requiredFromVault = math.max(0, totalOut - math.max(0, math.floor(moneyIn)))
		local allocPct = (vault > 0) and (requiredFromVault / vault) * 100 or 0
		local canAfford = requiredFromVault <= vault

		cached.econ_alloc_pct = allocPct
		cached.econ_can_afford = canAfford

		local wantedCount = 0
		local wantedCp = 0
		local wantedVault = 0
		for _, p in ipairs(cached.players or {}) do
			if p and p.wanted then
				wantedCount = wantedCount + 1
				wantedCp = wantedCp + math.max(0, tonumber(p.wantedCp) or 0)
				wantedVault = wantedVault + math.max(0, tonumber(p.wantedVault) or 0)
			end
		end
		if wantedCount > 0 then
			wantedText:SetText(
				"Wanted: " .. tostring(wantedCount)
					.. " (CP " .. fmtMoney(wantedCp) .. ", Vault " .. fmtMoney(wantedVault) .. ")"
			)
		else
			wantedText:SetText("")
		end

		allocText:SetText(
			"Next cycle in: " .. fmtDuration(tonumber(cached.cycle_remaining) or 0) .. "\n"
				.. "Money in:  Tax +" .. fmtMoney(moneyIn) .. "\n"
				.. "Money out: Salary -" .. fmtMoney(moneyOutSalary) .. " (" .. tostring(cpCount) .. " CP)  Interest -" .. fmtMoney(moneyOutInterest)
				.. "  Upgrades -" .. fmtMoney(moneyOutUpgrades) .. "\n"
				.. "Net: " .. (net >= 0 and "+" or "-") .. fmtMoney(math.abs(net))
				.. "   Alloc: " .. string.format("%.1f", allocPct) .. "%"
				.. "   Salary alloc: " .. string.format("%.1f", cpPct) .. "%"
				.. "   Upgrades alloc: " .. string.format("%.1f", upPct) .. "%"
		)
		allocText:SizeToContents()
		allocBar:InvalidateLayout(true)
	end

	MayorHub.UpdateOverviewAllocation()

	overview.PerformLayout = function(s, w, h)
		vaultText:SizeToContents()
		cpText:SizeToContents()
		sinceText:SizeToContents()
		wantedText:SizeToContents()

		local yTop = 8
		vaultText:SetPos(10, yTop)

		cpText:SetPos(vaultText.x + vaultText:GetWide() + 14, yTop)
		sinceText:SetPos(cpText.x + cpText:GetWide() + 14, yTop)
		wantedText:SetPos(sinceText.x + sinceText:GetWide() + 14, yTop)

		local allocX = 10
		local allocW = w - 20
		local allocY = yTop + 22
		local barH = allocBar:GetTall()
		local bottomPad = 8
		local barGap = 6

		allocText:SetPos(allocX, allocY)
		allocText:SetWide(allocW)
		allocText:SizeToContentsY()

		local textH = allocText:GetTall()
		allocBar:SetPos(allocX, allocY + textH + barGap)
		allocBar:SetWide(allocW)

		local needed = allocY + textH + barGap + barH + bottomPad
		needed = math.max(needed, 46)
		if s:GetTall() ~= needed then
			s:SetTall(needed)
		end
	end

	local holder = vgui.Create("DPanel", body)
	holder:Dock(FILL)
	holder:DockMargin(8, 8, 8, 8)
	holder.Paint = function() end

	local tabs = makeTabBar(body, {"Actions", "Economy", "CP salaries", "Citizens", "Upgrades", "Missions", "CP overview"}, function(idx)
		if idx == 1 then layoutActions(holder)
		elseif idx == 2 then layoutEconomy(holder)
		elseif idx == 3 then layoutSalaries(holder)
		elseif idx == 4 then layoutCitizens(holder)
		elseif idx == 5 then layoutUpgrades(holder)
		elseif idx == 6 then layoutMissions(holder)
		else layoutCPOverview(holder)
		end
	end)
	tabs:DockMargin(8, 0, 8, 0)

	layoutActions(holder)
end

net.Receive("MayorHub.Sync", function()
	cached.vault = tonumber(net.ReadString()) or 0
	local taxFromSync = tonumber(net.ReadFloat()) or 0
	local interestFromSync = tonumber(net.ReadFloat()) or 0
	local rates = Mayor and Mayor.PublicRates or nil
	Mayor = Mayor or {}
	Mayor.PublicRates = Mayor.PublicRates or { tax = 0, interest = 0 }
	Mayor.PublicRates.tax = taxFromSync
	Mayor.PublicRates.interest = interestFromSync
	cached.tax = taxFromSync
	cached.interest = interestFromSync
	cached.cp = net.ReadTable() or {}
	cached.players = net.ReadTable() or {}
	cached.upgrades = net.ReadTable() or {}
	cached.term_drug_income = tonumber(net.ReadString()) or 0
	cached.term_wanted_income = tonumber(net.ReadString()) or 0
	cached.term_seizure_income = tonumber(net.ReadString()) or 0
	cached.term_pharmacy_vault_income = tonumber(net.ReadString()) or 0
	cached.cp_overview = net.ReadTable() or {}
	cached.cp_online = net.ReadUInt(16)
	cached.mayor_seconds = net.ReadUInt(32)
	cached.cycle_remaining = net.ReadUInt(32)
	cached.can_edit = net.ReadBool()
	local lp = LocalPlayer()
	if cached.can_edit or not IsValid(lp) or not (lp.isTerrorist and lp:isTerrorist()) then
		MayorHub.HackedTerroristComputer = false
	end
	cached.mission = net.ReadTable() or {}
	cached.econ_total = tonumber(net.ReadString()) or 0
	cached.econ_tax = tonumber(net.ReadString()) or 0
	cached.econ_interest = tonumber(net.ReadString()) or 0
	cached.econ_can_afford = net.ReadBool()
	cached.econ_alloc_pct = net.ReadFloat()
	cached.econ_age = net.ReadUInt(32)
	cached.career_mayor_pharmacy_vault = tonumber(net.ReadString()) or 0

	MayorHub.LiveTax = cached.tax
	MayorHub.LiveInterest = cached.interest
	MayorHub.LiveCPSalary = {}
	MayorHub.LiveUpgrades = {
		health = tonumber(cached.upgrades.health) or 0,
		armor = tonumber(cached.upgrades.armor) or 0,
		speed = tonumber(cached.upgrades.speed) or 0,
		ithaca = cached.upgrades.ithaca and true or false,
	}

	openFrame()
end)

-- Keep cached values hot if public rates arrive while the menu is open.
hook.Add("Think", "MayorHub.PublicRatesPump", function()
	if not MayorHub or not MayorHub.Frame or not IsValid(MayorHub.Frame) then return end
	if not Mayor or not Mayor.PublicRates then return end
	local t = tonumber(Mayor.PublicRates.tax) or 0
	local i = tonumber(Mayor.PublicRates.interest) or 0
	if (cached.tax ~= t) or (cached.interest ~= i) then
		cached.tax = t
		cached.interest = i
		MayorHub.LiveTax = t
		MayorHub.LiveInterest = i
	end
end)

net.Receive("MayorHub.MissionsSync", function()
	cached.mission = net.ReadTable() or {}
end)

