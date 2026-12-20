-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/challenges/cl_challenges.lua
local function openChallengesUI(payload)
	if not istable(payload) then
		chat.AddText(Color(255, 120, 120), "[Challenges] ", color_white, "Menu could not open (bad data from server). Try again in a moment.")
		return
	end
	if not istable(payload.profile) then
		chat.AddText(Color(255, 120, 120), "[Challenges] ", color_white, "Menu could not open (incomplete data). Try again in a moment.")
		return
	end

	local profile = payload.profile or {}
	local accent = DankUI.CloudBlueLight or Color(80, 160, 255, 220)
	local muted = Color(200, 200, 200, 220)
	local gold = Color(220, 220, 80, 230)
	local green = Color(120, 220, 120, 220)

	local function isAdminOrQA()
		local lp = LocalPlayer()
		if IsValid(lp) and lp.IsSuperAdmin and lp:IsSuperAdmin() then return true end
		return (Cloud and Cloud.QAMode) == true
	end

	local function openChallengesAdminOverview()
		local defsDefault = Challenges and Challenges.DEFS_DEFAULT or nil
		local defsQA = Challenges and Challenges.DEFS_QA or nil

		local fr = vgui.Create("dank_ui.frame")
		fr:SetSkin("material_dark")
		fr:SetSize(math.floor(ScrW() * 0.42), math.floor(ScrH() * 0.72))
		fr:Center()
		fr:SetTitle("Challenges Overview")

		local sc = vgui.Create("dank_ui.scroll", fr)
		sc:SetPos(0, 30)
		sc:SetSize(fr:GetWide(), fr:GetTall() - 30)
		sc:SetPadding(10)
		sc:SetSpacing(8)

		local sticky2 = vgui.Create("DPanel", sc)
		sticky2:SetTall(1)
		sticky2.Paint = function() end
		sc:SetStickyTop(sticky2, sticky2:GetTall())

		local function addHeader(txt)
			local p = vgui.Create("DPanel", sc)
			p:SetTall(44)
			p.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
				surface.DrawRect(0, 0, 4, h)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local lbl = DankUI.CreateLabel(p, txt, "dank_ui.medium")
			lbl:SizeToContents()
			lbl.Think = function(s)
				s:SizeToContents()
				s:SetPos(12, math.floor(p:GetTall() / 2 - s:GetTall() / 2))
			end
			sc:AddItem(p)
		end

		local function addRow(title, d, w, m)
			local row = vgui.Create("DPanel", sc)
			row:SetTall(52)
			row.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local t = DankUI.CreateLabel(row, tostring(title or ""), "dank_ui.small")
			t:SetPos(12, 10)

			local g = DankUI.CreateLabel(row, "", "dank_ui.small")
			g:SetTextColor(muted)
			g.Think = function(s)
				local dd = tonumber(d or 0) or 0
				local ww = tonumber(w or 0) or 0
				local mm = tonumber(m or 0) or 0
				s:SetText(string.format("D %s / W %s / M %s", tostring(dd), tostring(ww), tostring(mm)))
				s:SizeToContents()
				s:SetPos(row:GetWide() - s:GetWide() - 12, 10)
			end

			return row
		end

		local function goalForSegment(def, segment)
			if not def then return 0 end
			local g = def.goal
			if istable(g) then
				return tonumber(g[segment] or g.default or 0) or 0
			end
			if isnumber(g) then
				return g
			end
			if isfunction(g) then
				return tonumber(g(segment)) or 0
			end
			return 0
		end

		local function rebuild()
			sc:Reset()
			sc:SetStickyTop(sticky2, sticky2:GetTall())

			if istable(defsDefault) then
				local hdr = vgui.Create("DPanel", sc)
				hdr:SetTall(34)
				hdr.Paint = function() end
				local lbl = DankUI.CreateLabel(hdr, "Default", "dank_ui.small")
				lbl:SetTextColor(muted)
				lbl:SetPos(2, 6)
				sc:AddItem(hdr)

				local ids = {}
				for id in pairs(defsDefault) do table.insert(ids, tostring(id)) end
				table.sort(ids)
				for _, id in ipairs(ids) do
					local def = defsDefault[id]
					local d = goalForSegment(def, "daily")
					local w = goalForSegment(def, "weekly")
					local m = goalForSegment(def, "monthly")
					local row = addRow(def.title or id, d, w, m)
					sc:AddItem(row)
				end
			end

			if istable(defsQA) and (Cloud and Cloud.QAMode) then
				local hdr = vgui.Create("DPanel", sc)
				hdr:SetTall(34)
				hdr.Paint = function() end
				local lbl = DankUI.CreateLabel(hdr, "QA", "dank_ui.small")
				lbl:SetTextColor(muted)
				lbl:SetPos(2, 6)
				sc:AddItem(hdr)

				local ids = {}
				for id in pairs(defsQA) do table.insert(ids, tostring(id)) end
				table.sort(ids)
				for _, id in ipairs(ids) do
					local def = defsQA[id]
					local d = goalForSegment(def, "daily")
					local w = goalForSegment(def, "weekly")
					local m = goalForSegment(def, "monthly")
					local row = addRow(def.title or id, d, w, m)
					sc:AddItem(row)
				end
			end
		end
		rebuild()
	end

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSkin("material_dark")
	frame:SetSize(math.floor(ScrW() * 0.42), math.floor(ScrH() * 0.72))
	frame:Center()
	frame:SetTitle("Challenges")

	if isAdminOrQA() then
		local adminBtn = vgui.Create("DButton", frame)
		adminBtn:SetSize(30, 30)
		adminBtn:SetText("A")
		adminBtn:SetSkin("material_dark")
		adminBtn.DoClick = function()
			openChallengesAdminOverview()
		end
		adminBtn.Think = function(s)
			-- Close button is 30x30 at top-right; put this next to it.
			s:SetPos(frame:GetWide() - 60, 0)
		end
	end

	-- Main scroll, with a sticky top area (header + tabs) like other UIs.
	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetPos(0, 30)
	scroll:SetSize(frame:GetWide(), frame:GetTall() - 30)
	scroll:SetPadding(10)
	scroll:SetSpacing(8)

	local sticky = vgui.Create("DPanel", scroll)
	sticky:SetTall(170)
	sticky.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 0))
		-- subtle separator under sticky
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, h - 1, w, 1)
	end
	scroll:SetStickyTop(sticky, sticky:GetTall())

	local header = vgui.Create("DPanel", sticky)
	header:SetPos(0, 0)
	header:SetSize(sticky:GetWide(), 125)
	header.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
		surface.DrawRect(0, 0, 4, h)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	header.Think = function(s)
		s:SetWide(sticky:GetWide())
	end

	local seasonLbl = DankUI.CreateLabel(header, tostring(profile.seasonName or "Season"), "dank_ui.small")
	seasonLbl:SetTextColor(muted)
	seasonLbl:SetPos(14, 10)

	local levelLbl = DankUI.CreateLabel(header, "LEVEL " .. tostring(profile.level or 1), "dank_ui.medium")
	levelLbl:SetPos(14, 34)

	local mult = tonumber(profile.rewardMultiplier or 1) or 1
	local multLbl = DankUI.CreateLabel(header, string.format("x%.2f", mult), "dank_ui.small")
	multLbl:SetTextColor(muted)
	multLbl.Think = function(s)
		s:SetText(string.format("x%.2f", tonumber(profile.rewardMultiplier or 1) or 1))
		s:SizeToContents()
		s:SetPos(header:GetWide() - s:GetWide() - 14, 14)
	end

	local xp = tonumber(profile.xp or 0) or 0
	local xpNeeded = math.max(1, tonumber(profile.xpNeeded or 1) or 1)
	local pct = math.Clamp(xp / xpNeeded, 0, 1)

	local xpText = DankUI.CreateLabel(header, string.format("%d / %d XP", xp, xpNeeded), "dank_ui.small")
	xpText:SetTextColor(muted)
	xpText:SetPos(14, 78)

	local bar = vgui.Create("DPanel", header)
	bar:SetPos(14, 98)
	bar:SetSize(header:GetWide() - 28, 14)
	bar.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(25, 25, 25, 200))
		draw.RoundedBox(0, 0, 0, math.floor(w * pct), h, accent)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	bar.Think = function(s)
		s:SetSize(header:GetWide() - 28, 14)
	end

	-- Tabs
	local activeTab = "daily"

	-- Same tab style as mayor menu.
	local function makeTabBar(parent, tabs, onSelect)
		local bar = vgui.Create("DPanel", parent)
		bar:SetTall(32)
		bar:SetPos(0, header:GetTall())
		bar:SetSize(parent:GetWide(), 32)
		bar.Paint = function() end

		local selected = 1
		local buttons = {}
		for i, name in ipairs(tabs) do
			local b = vgui.Create("DButton", bar)
			b:Dock(LEFT)
			b:SetWide(math.floor(bar:GetWide() / #tabs))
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

		bar.Think = function(s)
			local w = s:GetWide()
			local per = math.floor(w / #tabs)
			for _, b in ipairs(buttons) do
				if b:GetWide() ~= per then
					b:SetWide(per)
				end
			end
		end

		buttons[1].Selected = true
		return bar
	end

	local function addQuestRow(segment, quest)
		local row = vgui.Create("DPanel", scroll)
		row:SetTall(70)
		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 45)
			surface.DrawRect(0, 0, 3, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local title = DankUI.CreateLabel(row, tostring(quest.title or ""), "dank_ui.small")
		title:SetTextColor(DankUI.TextColor or color_white)
		title:SetPos(12, 10)

		local progress = tonumber(quest.progress or 0) or 0
		local goal = math.max(1, tonumber(quest.goal or 1) or 1)
		local claimed = quest.claimed == true
		local pct2 = math.Clamp(progress / goal, 0, 1)
		if claimed then
			pct2 = 1
		end

		local sub = DankUI.CreateLabel(row, string.format("%d / %d", progress, goal), "dank_ui.small")
		sub:SetTextColor(muted)
		sub:SetPos(12, 38)

		local xpGain = tonumber(quest.xp)
		if xpGain == nil then
			-- Fallback: per-segment XP is fixed.
			if segment == "daily" then xpGain = 10
			elseif segment == "weekly" then xpGain = 20
			else xpGain = 40 end
		end
		xpGain = tonumber(xpGain or 0) or 0

		local xpLbl = DankUI.CreateLabel(row, xpGain > 0 and ("+" .. xpGain .. " XP") or "", "dank_ui.small")
		xpLbl:SetTextColor(gold)
		xpLbl.Think = function(s)
			s:SetText(xpGain > 0 and ("+" .. xpGain .. " XP") or "")
			s:SizeToContents()
			s:SetPos(row:GetWide() - s:GetWide() - 12, 10)
		end

		local bar2 = vgui.Create("DPanel", row)
		bar2:SetPos(120, 40)
		bar2:SetSize(row:GetWide() - 140, 14)
		bar2.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, Color(25, 25, 25, 200))
			draw.RoundedBox(0, 0, 0, math.floor(w * pct2), h, claimed and green or accent)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		bar2.Think = function(s)
			s:SetSize(row:GetWide() - 140, 14)
		end

		return row
	end

	local function rebuildList()
		scroll:Reset()

		-- Re-add sticky top after reset.
		scroll:SetStickyTop(sticky, sticky:GetTall())

		local segData = payload[activeTab]
		if not segData or not istable(segData.defs) then return end

		local title = vgui.Create("DPanel", scroll)
		title:SetTall(44)
		title.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(accent.r, accent.g, accent.b, 55)
			surface.DrawRect(0, 0, 4, h)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		local txt = activeTab == "daily" and "Daily" or (activeTab == "weekly" and "Weekly" or "Monthly")
		local lbl = DankUI.CreateLabel(title, txt, "dank_ui.medium")
		lbl:SizeToContents()
		lbl:SetPos(12, math.floor(title:GetTall() / 2 - lbl:GetTall() / 2))
		lbl.Think = function(s)
			s:SizeToContents()
			s:SetPos(12, math.floor(title:GetTall() / 2 - s:GetTall() / 2))
		end
		scroll:AddItem(title)

		for _, quest in ipairs(segData.defs) do
			local row = addQuestRow(activeTab, quest)
			scroll:AddItem(row)
		end

		-- Footer: segment completion bonus (requested layout).
		local bonus = tonumber(segData.bonus)
		if bonus == nil and Challenges and Challenges.SEGMENT_BONUS then
			bonus = tonumber(Challenges.SEGMENT_BONUS[activeTab])
		end
		if bonus == nil then
			-- Fallback in case the server payload is stale.
			if activeTab == "daily" then bonus = 25000
			elseif activeTab == "weekly" then bonus = 75000
			else bonus = 200000 end
		end
		bonus = tonumber(bonus or 0) or 0
		if bonus > 0 then
			local footer = vgui.Create("DPanel", scroll)
			footer:SetTall(72)
			footer.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(accent.r, accent.g, accent.b, 45)
				surface.DrawRect(0, 0, 3, h)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local finalBonus = math.max(0, math.Round(bonus * (tonumber(profile.rewardMultiplier or 1) or 1)))

			local lblHead = DankUI.CreateLabel(footer, "Complete all 3", "dank_ui.small")
			lblHead:SetPos(12, 10)

			local moneyLbl = DankUI.CreateLabel(footer, DarkRP.formatMoney(finalBonus), "dank_ui.small")
			moneyLbl:SetTextColor(green)
			moneyLbl:SizeToContents()
			moneyLbl:SetPos(footer:GetWide() - moneyLbl:GetWide() - 12, 10)

			if segData.bonusClaimed == true then
				local lbl2 = DankUI.CreateLabel(footer, "(claimed)", "dank_ui.small")
				lbl2:SetPos(10, 34)
			end

			-- Progress bar: claimed quests out of 3
			local done = 0
			for _, q in ipairs(segData.defs or {}) do
				if q.claimed == true then done = done + 1 end
			end
			local pct3 = math.Clamp(done / 3, 0, 1)
			local bar3 = vgui.Create("DPanel", footer)
			bar3:SetPos(120, 40)
			bar3:SetSize(footer:GetWide() - 140, 14)
			bar3.Paint = function(s, w, h)
				draw.RoundedBox(0, 0, 0, w, h, Color(25, 25, 25, 200))
				draw.RoundedBox(0, 0, 0, math.floor(w * pct3), h, accent)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			bar3.Think = function(s)
				s:SetSize(footer:GetWide() - 140, 14)
			end

			if segData.bonusClaimed != true then
				local progLbl = DankUI.CreateLabel(footer, string.format("%d / 3", done), "dank_ui.small")
				progLbl:SetTextColor(muted)
				progLbl:SetPos(12, 38)
			end

			footer.PerformLayout = function(s, w, h)
				moneyLbl:SizeToContents()
				moneyLbl:SetPos(w - moneyLbl:GetWide() - 12, 10)
			end

			scroll:AddItem(footer)
		end
	end

	makeTabBar(sticky, {"Daily", "Weekly", "Monthly"}, function(idx)
		if idx == 1 then activeTab = "daily"
		elseif idx == 2 then activeTab = "weekly"
		else activeTab = "monthly" end
		rebuildList()
	end)

	rebuildList()
end

net.Receive("Challenges.Menu", function()
	local ok, payload = pcall(net.ReadTable)
	if not ok or not istable(payload) then
		chat.AddText(Color(255, 120, 120), "[Challenges] ", color_white, "Menu could not open (network read failed). Try again.")
		return
	end
	openChallengesUI(payload)
end)


