-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/cl_progress.lua
local menuData

net.Receive("Fishing.Menu", function()
	menuData = {
		level = net.ReadUInt(8),
		xp = net.ReadUInt(32),
		currentXP = net.ReadUInt(32),
		nextXP = net.ReadUInt(32),
		stats = net.ReadTable(),
		ignore = net.ReadTable(),
		targets = net.ReadTable(),
		contract = net.ReadTable(),
	}

	if IsValid(Fishing.ProgressFrame) and Fishing.ProgressFrame.OnMenuDataUpdated then
		Fishing.ProgressFrame:OnMenuDataUpdated()
	end

end)

function Fishing.RequestMenuData()
	net.Start("Fishing.Menu")
	net.SendToServer()
end

local function sendToggle(listName, key, enabled)
	net.Start("Fishing.List.Toggle")
		net.WriteString(listName)
		net.WriteString(key)
		net.WriteBool(enabled)
	net.SendToServer()
end

local function drawPanel(w, h, col)
	draw.RoundedBox(0, 0, 0, w, h, col or DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

function Fishing.GetMenuData()
	return menuData
end

function Fishing.PaintLevelBanner(w, h)
	drawPanel(w, h)
	local md = menuData
	if not md then
		draw.SimpleText("Loading fishing level...", "dank_ui.medium", 15, 19, DankUI.TextColor)
		return
	end

	local level = md.level or 1
	local xp = md.xp or 0
	local currentXP = md.currentXP or 0
	local nextXP = md.nextXP or currentXP
	local needed = math.max(1, nextXP - currentXP)
	local progress = level >= Fishing.Levels.MaxLevel and 1 or math.Clamp((xp - currentXP) / needed, 0, 1)

	draw.SimpleText("Fishing Level " .. level, "dank_ui.medium", 15, 10, DankUI.TextColor)
	draw.SimpleText(xp .. " / " .. nextXP .. " XP", "dank_ui.small", 15, 43, DankUI.TextColor)
	draw.RoundedBox(0, 15, 70, w - 30, 18, Color(20, 20, 20, 220))
	draw.RoundedBox(0, 15, 70, (w - 30) * progress, 18, DankUI.CloudBlue or Color(80, 150, 220))
end

function Fishing.ApplyBannerStatLabels(statsLabel, slotsLabel)
	local md = Fishing.GetMenuData()
	if not md then
		statsLabel:SetText("")
		slotsLabel:SetText("")
		return
	end
	local stats = md.stats or {}
	statsLabel:SetText("Strength -" .. (stats.strengthReduction or 0) .. "% | Cast x" .. math.Round(stats.castMultiplier or 1, 2) .. " | Reel x" .. math.Round(stats.reelMultiplier or 1, 2) .. " | Efficiency " .. (stats.efficiency or 1))
	statsLabel:SizeToContents()
	local ignoreUsed = table.Count(md.ignore or {})
	local targetUsed = table.Count(md.targets or {})
	slotsLabel:SetText("Ignore " .. ignoreUsed .. "/" .. (stats.ignoreSlots or 0) .. "  |  Target " .. targetUsed .. "/" .. (stats.targetSlots or 0) .. "  (chance scales with rarity and level)")
	slotsLabel:SizeToContents()
end

local function getCatchableRarity(key)
	local info = Fishing.GetCatchableInfo and Fishing.GetCatchableInfo(key)
	return info and info.rarity or Loot.COMMON
end

local function getCatchablePriceText(key, info)
	if Fishing.AllFish[key] then
		return " | " .. DarkRP.formatMoney(Fishing.AllFish[key].price or 0)
	end
	return ""
end

function Fishing.BuildSkillsTab(body, rootFrame)
	body:Clear(true)

	local wide = body:GetWide()
	local tall = body:GetTall()

	local search = vgui.Create("DTextEntry", body)
	search:SetSize(wide - 20, 28)
	search:SetPos(10, 8)
	if search.SetPlaceholderText then
		search:SetPlaceholderText("Search fish...")
	end

	local scroll = vgui.Create("dank_ui.scroll", body)
	local scrollY = 8 + 28 + 10
	scroll:SetPos(0, scrollY)
	scroll:SetSize(wide, tall - scrollY)

	local function refreshSkillsContent(preserveScroll)
		if not menuData then return end

		local savedOffset = 0
		if preserveScroll and IsValid(scroll) then
			savedOffset = scroll.yOffset or 0
		end

		scroll:Reset()
		local filter = string.Trim(string.lower(search:GetValue() or ""))

		local rows = {}
		local catchables = Fishing.GetCatchables and Fishing.GetCatchables() or {}
		for key, info in pairs(catchables) do
			if filter == "" or string.find(string.lower(info.name or ""), filter, 1, true) or string.find(string.lower(key), filter, 1, true) then
				table.insert(rows, {key = key, info = info})
			end
		end

		table.sort(rows, function(a, b)
			if a.info.rarity == b.info.rarity then
				return (a.info.name or "") < (b.info.name or "")
			end
			return (a.info.rarity or 0) < (b.info.rarity or 0)
		end)

		for _, row in ipairs(rows) do
			local key = row.key
			local info = row.info
			local pnl = vgui.Create("DPanel")
			pnl:SetSize(scroll:GetWide(), 44)
			local r_col = table.Copy(Inventory.RarityColors[getCatchableRarity(key)] or Inventory.RarityColors[Loot.COMMON])
			r_col.a = 255
			pnl.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				draw.RoundedBox(0, 0, 0, 6, h, r_col)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local lbl = DankUI.CreateLabel(pnl, (info.name or key) .. getCatchablePriceText(key, info), "dank_ui.small")
			lbl:SetPos(16, 11)

			local ignoreBtn = vgui.Create("DButton", pnl)
			ignoreBtn:SetSkin("material_dark")
			ignoreBtn:SetSize(90, 30)
			ignoreBtn:SetPos(pnl:GetWide() - 190, 7)
			ignoreBtn:SetText(menuData.ignore[key] and "Ignored" or "Ignore")
			ignoreBtn.DoClick = function()
				sendToggle("ignore", key, not menuData.ignore[key])
			end

			local targetChance = Fishing.GetTargetChance and Fishing.GetTargetChance(menuData.level or 1, getCatchableRarity(key)) or 0
			local targetBtn = vgui.Create("DButton", pnl)
			targetBtn:SetSkin("material_dark")
			targetBtn:SetSize(90, 30)
			targetBtn:SetPos(pnl:GetWide() - 95, 7)
			if menuData.targets[key] then
				targetBtn:SetText("Target " .. targetChance .. "%")
			else
				targetBtn:SetText("Target")
			end
			targetBtn.DoClick = function()
				sendToggle("targets", key, not menuData.targets[key])
			end

			scroll:AddItem(pnl)
		end

		if preserveScroll then
			scroll:SetOffset(savedOffset)
		end
	end

	rootFrame.RefreshSkillsTab = function()
		refreshSkillsContent(true)
	end

	search.OnChange = function()
		refreshSkillsContent(false)
	end

	refreshSkillsContent(false)
end

function Fishing.OpenProgressMenu()
	Fishing.OpenFishingMenu("skills")
end

