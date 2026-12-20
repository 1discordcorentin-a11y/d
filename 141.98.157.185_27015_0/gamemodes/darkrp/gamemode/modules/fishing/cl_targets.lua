-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/fishing/cl_targets.lua
local data
net.Receive("Fishing.Targets", function()
	data = net.ReadTable()
	if IsValid(Fishing.ProgressFrame) and Fishing.ProgressFrame.RefreshContractsTab then
		Fishing.ProgressFrame:RefreshContractsTab()
	end
end)

function Fishing.BuildBaitGuideTab(body)
	body:Clear(true)

	local wide = body:GetWide()
	local tall = body:GetTall()

	local intro = vgui.Create("DPanel", body)
	intro:SetPos(10, 8)
	intro:SetSize(wide - 20, 72)
	intro.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local hintLines = {
		"Equip the fishing rod, then Use a fish item from inventory to load bait for your next cast.",
		"Using another bait fish swaps bait. Reload clears your line in the water.",
		"Below: rare catches that need bait, then the list of fish that count as bait.",
	}

	local yHint = 8
	for _, line in ipairs(hintLines) do
		local lbl = DankUI.CreateLabel(intro, line, "dank_ui.small")
		lbl:SetPos(10, yHint)
		yHint = yHint + 18
	end

	local scroll = vgui.Create("dank_ui.scroll", body)
	local scrollTop = intro:GetTall() + 18
	scroll:SetPos(0, scrollTop)
	scroll:SetSize(wide, tall - scrollTop)

	local HEADER_ROW_H = 38

	local headerReq = vgui.Create("DPanel")
	headerReq:SetSize(scroll:GetWide(), HEADER_ROW_H)
	headerReq.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(35, 35, 35, 240))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local hdr1 = DankUI.CreateLabel(headerReq, "Fish that require bait", "dank_ui.medium")
	hdr1:SetPos(10, math.max(2, (HEADER_ROW_H - hdr1:GetTall()) / 2))
	scroll:AddItem(headerReq)

	for _, row in ipairs(Fishing.GetBaitRequirementRows()) do
		local pnl = vgui.Create("DPanel")
		pnl:SetSize(scroll:GetWide(), 52)
		local r_col = table.Copy(Inventory.RarityColors[row.rarity] or Inventory.RarityColors[Loot.COMMON])
		r_col.a = 220
		pnl.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			draw.RoundedBox(0, 0, 0, 5, h, r_col)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local title = DankUI.CreateLabel(pnl, row.fishName, "dank_ui.small")
		title:SetPos(14, 6)

		local baitLbl = DankUI.CreateLabel(pnl, "Bait: " .. row.baitText, "dank_ui.small")
		baitLbl:SetPos(14, 26)

		scroll:AddItem(pnl)
	end

	local headerBait = vgui.Create("DPanel")
	headerBait:SetSize(scroll:GetWide(), HEADER_ROW_H)
	headerBait.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(35, 35, 35, 240))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	local hdr2 = DankUI.CreateLabel(headerBait, "Fish usable as bait", "dank_ui.medium")
	hdr2:SetPos(10, math.max(2, (HEADER_ROW_H - hdr2:GetTall()) / 2))
	scroll:AddItem(headerBait)

	for _, baitRow in ipairs(Fishing.GetSortedValidBaitFish()) do
		local pnl = vgui.Create("DPanel")
		pnl:SetSize(scroll:GetWide(), 36)
		local r_col = table.Copy(Inventory.RarityColors[baitRow.rarity] or Inventory.RarityColors[Loot.COMMON])
		r_col.a = 200
		pnl.Paint = function(_, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			draw.RoundedBox(0, 0, 0, 5, h, r_col)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end

		local lbl = DankUI.CreateLabel(pnl, baitRow.name, "dank_ui.small")
		lbl:SetPos(14, 9)

		scroll:AddItem(pnl)
	end
end

function Fishing.BuildContractsTab(body, rootFrame)
	body:Clear(true)

	local wide = body:GetWide()
	local tall = body:GetTall()

	local topRow = vgui.Create("DPanel", body)
	topRow:SetPos(0, 0)
	topRow:SetSize(wide, 38)
	topRow.Paint = function() end

	local getBtn = vgui.Create("DButton", topRow)
	getBtn:SetSkin("material_dark")
	getBtn:SetSize(170, 32)
	getBtn:SetPos(wide - getBtn:GetWide() - 10, 3)
	getBtn:SetText("Get Targets")
	getBtn.DoClick = function()
		RunConsoleCommand("fishing_targets")
	end

	local scroll = vgui.Create("dank_ui.scroll", body)
	scroll:SetPos(0, 42)
	scroll:SetSize(wide, tall - 42 - 54)

	local complete = vgui.Create("DButton", body)
	complete:SetSkin("material_dark")
	complete:SetSize(wide - 20, 46)
	complete:SetPos(10, tall - 50)
	complete:SetText("Complete contract")
	complete:SetEnabled(false)

	scroll.Completed = false

	scroll.AddData = function()
		if not data then return end

		local inv = Inventory.GetCache()
		local diff = (CurTime() - data.start) / 60
		local mins = math.Round(60 - diff)
		if mins < 0 then return end

		rootFrame:SetTitle("Fishing | Targets | " .. DarkRP.formatMoney(data.total) .. " + " .. DarkRP.formatMoney(data.bonus) .. " | " .. mins .. " min left")
		rootFrame:InvalidateLayout(true)

		scroll:Reset()
		scroll.Completed = false

		local tbl = {}
		local completed = 0
		for k, v in pairs(data.targets) do
			local amount = 0
			for slot, item in pairs(inv) do
				if item.Class == v[1] then
					amount = amount + item:GetAmount()
				end
			end
			local item = Inventory.GetItem(v[1]) || Inventory.GetItemByClass(v[1])
			local rarity = Loot.COMMON
			if item then
				rarity = item:GetRarity()
				if item.Variations && item.Variations[v[1]] then
					rarity = item.Variations[v[1]].rarity
				end
			end
			if amount >= 1 then
				completed = completed + 1
			end
			tbl[v[1]] = {name=v[2], amount=amount, rarity=rarity}
		end
		if completed >= #data.targets then
			scroll.Completed = true
		end

		for k, v in SortedPairsByMemberValue(tbl, "rarity") do
			local btn = vgui.Create("DButton")
			btn:SetSkin("material_dark")
			btn:SetHeight(35)
			btn:SetWide(scroll:GetWide())
			btn:SetText((v.amount > 0 && "✓ " || "") .. v.name)
			local r_col = table.Copy(Inventory.RarityColors[v.rarity])
			r_col.a = 100
			btn.Style = function(self, w, h, col)
				DankUI.Element.MovingGradient(self, w, h, r_col, 0.1, 0.5, false, true)
			end
			scroll:AddItem(btn)
		end

		complete:SetEnabled(scroll.Completed)
	end

	complete.DoClick = function()
		RunConsoleCommand("complete_fishing_targets")
		data = nil
		if scroll.AddData then scroll:AddData() end
		complete:SetEnabled(false)
	end

	rootFrame.RefreshContractsTab = function()
		if IsValid(scroll) and scroll.AddData then
			scroll:AddData()
		end
	end

	if data then
		scroll:AddData()
	end

	rootFrame.TargetsScroll = scroll
end

local sellGrey2 = Color(120, 120, 120, 220)
local sellGrey = Color(30, 30, 30, 200)

function Fishing.BuildSellTab(body, rootFrame)
	body:Clear(true)

	local wide = body:GetWide()
	local tall = body:GetTall()
	local ent = rootFrame.BuyerEnt

	if not IsValid(ent) then
		local lbl = DankUI.CreateLabel(body, "Talk to the fishing NPC to sell fish and buy a rod.", "dank_ui.medium")
		lbl:SetPos(20, 36)
		lbl:SetWide(wide - 40)
		return
	end

	if not IsValid(rootFrame.FishingSellTooltip) then
		local tip = vgui.Create("DPanel")
		tip:SetSize(150, 120)
		tip:SetSkin("material_dark")
		tip:SetVisible(false)
		tip:SetDrawOnTop(true)
		rootFrame.FishingSellTooltip = tip
	end
	local tip = rootFrame.FishingSellTooltip

	local yBelowBanner = 0

	local footerH = 50
	local bottomReserve = footerH + 10

	local scroll = vgui.Create("dank_ui.searchable_list", body)
	local scrollTop = yBelowBanner + 8
	scroll:SetPos(0, scrollTop)
	scroll:SetSize(wide, math.max(80, tall - scrollTop - bottomReserve))
	scroll.sort = SortedPairsByMemberValue
	scroll.key = "price"

	local inv = Inventory.GetCache()
	local total_amount = 0

	for class, fishDef in SortedPairsByMemberValue(ent:GetSellItems(), "price") do
		local amount = 0
		for slot, item in pairs(inv) do
			if item.Class == class then
				amount = amount + item:GetAmount()
			end
		end
		total_amount = total_amount + amount

		local btn = vgui.Create("DPanel", scroll)
		btn:SetHeight(60)
		btn.price = fishDef.price

		if fishDef.bait then
			local bait_needed = {}
			for _, baitClass in pairs(fishDef.bait) do
				local baitItem = Inventory.GetItemByClass(baitClass)
				if baitItem && baitItem.Variations && baitItem.Variations[baitClass] then
					table.insert(bait_needed, baitItem.Variations[baitClass].name)
				end
			end
			btn.OnCursorEntered = function()
				tip:SetVisible(true)
				if IsValid(tip.title) then tip.title:Remove() end
				tip.title = DankUI.CreateLabel(tip, "Usable Bait", "dank_ui.medium")
				tip.title:SetPos(tip:GetWide() / 2 - tip.title:GetWide() / 2, 5)
				if IsValid(tip.bait) then tip.bait:Remove() end
				tip.bait = DankUI.CreateLabel(tip, table.concat(bait_needed, "\n"), "dank_ui.20")
				tip.bait:SetPos(5, tip.title.y + tip.title:GetTall())
				local x, y = gui.MousePos()
				tip:SetPos(x, y - tip:GetTall())
			end
			btn.OnCursorMoved = function()
				local x, y = gui.MousePos()
				tip:SetPos(x, y - tip:GetTall())
			end
			btn.OnCursorExited = function()
				tip:SetVisible(false)
			end
		end

		local bg = vgui.Create("DPanel", btn)
		bg:SetSize(btn:GetTall(), btn:GetTall())
		local mdl = vgui.Create("DModelPanel", bg)
		local item = Inventory.GetItem(class) || Inventory.GetItemByClass(class)
		local rarity = item:GetRarity()
		local model = item:GetModel()
		local material, color = item.Material, item.Color
		if item.Variations && item.Variations[class] then
			if item.Variations[class].model then
				model = item.Variations[class].model
			end
			if item.Variations[class].material then
				material = item.Variations[class].material
			end
			if item.Variations[class].color then
				color = item.Variations[class].color
			end
			rarity = item.Variations[class].rarity
		end
		local col = Inventory.RarityColors[rarity]
		bg.Paint = function(self, w, h)
			draw.Gradient(self, scroll, w - 2, h - 2, sellGrey, 0.2, "top", col, 1, 1)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawLine(w - 1, 0, w - 1, h)
		end
		mdl:SetSize(btn:GetTall(), btn:GetTall())
		mdl:SetModel(model)
		local min, max = mdl.Entity:GetRenderBounds()
		mdl:SetCamPos(Vector(0.55, 0.55, 0.55) * min:Distance(max))
		mdl:SetLookAt((min + max) / 2)
		if material then mdl.Entity:SetMaterial(material) end
		if color then mdl:SetColor(color) end

		local str = "x" .. amount .. " | " .. fishDef.name .. " | price per: " .. DarkRP.formatMoney(fishDef.price)
		if fishDef.bait then
			str = str .. " | requires bait"
		end
		local lbl = DankUI.CreateLabel(btn, str, "dank_ui.20")
		lbl:SetPos(mdl.x + mdl:GetWide() + 10, btn:GetTall() / 2 - lbl:GetTall() / 2)
		if amount <= 0 then
			lbl:SetColor(sellGrey2)
		end

		local tbl = string.Explode(" ", fishDef.name)
		table.Add(tbl, {fishDef.name})
		btn.IDs = tbl
		btn:SetCursor("hand")

		btn.OnMousePressed = function()
			if amount <= 0 then return end

			local fra = vgui.Create("dank_ui.frame")
			fra:SetSize(500, 150)
			fra:SetTitle("Sell " .. fishDef.name .. " (" .. amount .. ")")
			fra:Center()
			local btnSell = vgui.Create("DButton", fra)
			btnSell:SetSkin("material_dark")
			btnSell:SetSize(fra:GetWide() / 2 - 15, 50)
			btnSell:SetPos(10, fra:GetTall() - btnSell:GetTall() - 10)
			btnSell:SetText("Sell 1")
			local btnSellAll = vgui.Create("DButton", fra)
			btnSellAll:SetSkin("material_dark")
			btnSellAll:SetSize(fra:GetWide() / 2 - 15, 50)
			btnSellAll:SetPos(btnSell.x + btnSell:GetWide() + 10, fra:GetTall() - btnSellAll:GetTall() - 10)
			btnSellAll:SetText("Sell All")
			local entry = vgui.Create("DTextEntry", fra)
			entry:SetSize(fra:GetWide() - 20, 40)
			entry:SetNumeric(true)
			entry:SetValue(1)
			entry:SetPos(10, btnSellAll.y - entry:GetTall() - 10)
			entry:SetUpdateOnType(true)
			local num = 1
			entry.OnValueChange = function(s, val)
				num = tonumber(val)
				if num then
					btnSell:SetText("Sell " .. num)
				end
			end
			btnSell.DoClick = function()
				if num && num > 0 && amount >= num then
					fra:Close()
					net.Start("Buyer.Buy")
						net.WriteEntity(ent)
						net.WriteString(class)
						net.WriteBit(0)
						net.WriteUInt(num, 6)
					net.SendToServer()
				end
			end
			btnSellAll.DoClick = function()
				if amount > 0 then
					fra:Close()
					net.Start("Buyer.Buy")
						net.WriteEntity(ent)
						net.WriteString(class)
						net.WriteBit(1)
						net.SendToServer()
				end
			end
		end

		scroll:AddItem(btn)
	end

	local footerY = tall - footerH - 10
	local sellAllBtn = vgui.Create("DButton", body)
	sellAllBtn:SetSkin("material_dark")

	if ent.SWEP then
		local pairW = math.floor((wide - 30) / 2)
		sellAllBtn:SetSize(pairW, footerH)
		sellAllBtn:SetPos(10, footerY)

		local buyBtn = vgui.Create("DButton", body)
		buyBtn:SetSkin("material_dark")
		buyBtn:SetSize(pairW, footerH)
		buyBtn:SetPos(20 + pairW, footerY)
		buyBtn:SetText("Buy " .. ent.SWEP.name .. " (" .. DarkRP.formatMoney(ent.SWEP.price) .. ")")
		buyBtn.DoClick = function()
			net.Start("Buyer.BuySWEP")
				net.WriteEntity(ent)
			net.SendToServer()
			if IsValid(rootFrame) then
				rootFrame:Close()
			end
		end
	else
		sellAllBtn:SetSize(wide - 20, footerH)
		sellAllBtn:SetPos(10, footerY)
	end

	sellAllBtn:SetText("Sell All")
	sellAllBtn:SetEnabled(total_amount > 0)
	sellAllBtn.DoClick = function()
		if total_amount <= 0 then return end
		if IsValid(rootFrame) then
			rootFrame:Close()
		end
		net.Start("Buyer.BuyAll")
			net.WriteEntity(ent)
		net.SendToServer()
	end
end

local TAB_BAR_H = 38
local FRAME_TOP = 30
local LEVEL_BANNER_H = 110

-- Shared tab list: rod menu omits Sell; NPC buyer prepends Sell (same SwitchTab / builders).
local BASE_FISHING_TAB_DEFS = {
	{id = "contracts", label = "Contracts"},
	{id = "skills", label = "Targetting"},
	{id = "bait", label = "Bait"},
}

local function fishingMenuTabDefs(buyerEnt)
	local defs = {}
	if IsValid(buyerEnt) then
		table.insert(defs, {id = "sell", label = "Sell"})
	end
	for _, d in ipairs(BASE_FISHING_TAB_DEFS) do
		table.insert(defs, d)
	end
	return defs
end

local function styleTabButton(btn, selected)
	btn.Selected = selected
end

function Fishing.CanOpenMenu()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end
	if vgui.GetKeyboardFocus() then return false end
	if gui.IsConsoleVisible() then return false end
	if ply.IsTyping and ply:IsTyping() then return false end
	return true
end

function Fishing.OpenFishingMenu(defaultTab, buyerEnt)
	if not Fishing.CanOpenMenu() then return end
	defaultTab = defaultTab or "contracts"
	if defaultTab == "sell" and not IsValid(buyerEnt) then
		defaultTab = "contracts"
	end

	if IsValid(Fishing.ProgressFrame) then
		local oldFr = Fishing.ProgressFrame
		if IsValid(oldFr.FishingSellTooltip) then
			oldFr.FishingSellTooltip:Remove()
			oldFr.FishingSellTooltip = nil
		end
		oldFr:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.52, 740, 99999), math.Clamp(ScrH() * 0.72, 580, 99999))
	fr:Center()
	fr:SetTitle("Fishing")
	Fishing.ProgressFrame = fr
	fr.CurrentTab = defaultTab
	fr.BuyerEnt = buyerEnt

	function fr:OnClose()
		if IsValid(self.FishingSellTooltip) then
			self.FishingSellTooltip:Remove()
			self.FishingSellTooltip = nil
		end
	end

	function fr:OnMenuDataUpdated()
		if self.RefreshLevelBannerStats then
			self:RefreshLevelBannerStats()
		end
		if self.RefreshSkillsTab then
			self:RefreshSkillsTab()
		end
	end

	local tabBar = vgui.Create("DPanel", fr)
	tabBar:SetPos(0, FRAME_TOP)
	tabBar:SetSize(fr:GetWide(), TAB_BAR_H)
	tabBar.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(26, 26, 26, 245))
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local tabDefs = fishingMenuTabDefs(buyerEnt)
	local tabCount = #tabDefs
	local barW = fr:GetWide()
	local baseTabW = math.floor(barW / tabCount)
	local tabRemainder = barW - baseTabW * tabCount
	fr.TabButtons = {}

	local tabX = 0
	for i, def in ipairs(tabDefs) do
		local w = baseTabW + (i <= tabRemainder and 1 or 0)
		local btn = vgui.Create("DButton", tabBar)
		btn:SetSkin("material_dark")
		btn:SetSize(w, TAB_BAR_H)
		btn:SetPos(tabX, 0)
		tabX = tabX + w
		btn:SetText(def.label)
		btn.TabId = def.id
		btn.DoClick = function()
			fr:SwitchTab(def.id)
		end
		table.insert(fr.TabButtons, btn)
	end

	local levelBanner = vgui.Create("DPanel", fr)
	levelBanner:SetPos(0, FRAME_TOP + TAB_BAR_H)
	levelBanner:SetSize(fr:GetWide(), LEVEL_BANNER_H)
	levelBanner:SetSkin("material_dark")
	levelBanner.Paint = function(_, w, h)
		Fishing.PaintLevelBanner(w, h)
	end

	local bannerStatsLabel = DankUI.CreateLabel(levelBanner, "", "dank_ui.small")
	bannerStatsLabel:SetPos(260, 15)
	local bannerSlotsLabel = DankUI.CreateLabel(levelBanner, "", "dank_ui.small")
	bannerSlotsLabel:SetPos(260, 40)

	local function refreshLevelBannerStats()
		Fishing.ApplyBannerStatLabels(bannerStatsLabel, bannerSlotsLabel)
	end
	fr.RefreshLevelBannerStats = refreshLevelBannerStats
	refreshLevelBannerStats()

	local body = vgui.Create("DPanel", fr)
	body:SetPos(0, FRAME_TOP + TAB_BAR_H + LEVEL_BANNER_H)
	body:SetSize(fr:GetWide(), fr:GetTall() - FRAME_TOP - TAB_BAR_H - LEVEL_BANNER_H)
	body.Paint = function() end

	function fr:SwitchTab(id)
		self.CurrentTab = id
		self.RefreshSkillsTab = nil
		self.RefreshContractsTab = nil

		if IsValid(self.FishingSellTooltip) then
			self.FishingSellTooltip:SetVisible(false)
		end

		body:Clear(true)

		if id == "sell" then
			Fishing.BuildSellTab(body, self)
		elseif id == "contracts" then
			Fishing.BuildContractsTab(body, self)
		elseif id == "skills" then
			Fishing.BuildSkillsTab(body, self)
		elseif id == "bait" then
			Fishing.BuildBaitGuideTab(body)
		end

		for _, b in ipairs(self.TabButtons or {}) do
			styleTabButton(b, b.TabId == id)
		end

		if id == "sell" then
			self:SetTitle("Fishing | Sell")
		elseif id == "contracts" then
			self:SetTitle("Fishing | Targets")
		elseif id == "skills" then
			self:SetTitle("Fishing | Targetting")
		elseif id == "bait" then
			self:SetTitle("Fishing | Bait guide")
		end
		self:InvalidateLayout(true)
	end

	fr:SwitchTab(defaultTab)

	Fishing.RequestMenuData()
end

function Fishing.OpenTargetMenu()
	Fishing.OpenFishingMenu("contracts")
end

function Fishing.OpenFishingMenuFromBuyer(ent)
	Fishing.OpenFishingMenu("sell", ent)
end

concommand.Add("fishing_skills", function()
	Fishing.OpenFishingMenu("skills")
end)

