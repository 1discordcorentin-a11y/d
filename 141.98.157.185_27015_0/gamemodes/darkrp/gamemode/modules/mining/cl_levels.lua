-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/cl_levels.lua
local FRAME_TOP = 30
local TAB_BAR_H = 38
local LEVEL_BANNER_H = 110
local ROW_H = 44
local HUD_W, HUD_H = 320, 56
local HUD_MARGIN = 10

local trackColor = Color(20, 20, 20, 220)
local tabBarColor = Color(26, 26, 26, 245)
local quietColor = Color(180, 180, 180, 220)
local disabledTextColor = Color(140, 140, 140)
local unlockedTint = Color(0, 50, 0, 50)

local function drawPanel(w, h, col)
	draw.RoundedBox(0, 0, 0, w, h, col or DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function holdingMiningTool(ply)
	local weapon = ply:GetActiveWeapon()
	return IsValid(weapon) and Mining.Levels.Tools[weapon:GetClass()] == true
end

local function holdingMenuTool(ply)
	local weapon = ply:GetActiveWeapon()
	return holdingMiningTool(ply) or (IsValid(weapon) and Mining.Levels.MenuOnlyTools[weapon:GetClass()] == true)
end

local function holdingAttackKey()
	for code = 1, BUTTON_CODE_LAST do
		if input.IsButtonDown(code) and input.LookupKeyBinding(code) == "+attack" then return true end
	end
	return false
end

local function getProgressFraction(xp)
	local level, startXP, nextXP = Mining.Levels.GetLevelProgress(xp)
	if level >= Mining.Levels.MaxLevel then return 1, level, nextXP end
	return math.Clamp((xp - startXP) / math.max(1, nextXP - startXP), 0, 1), level, nextXP
end

local function getTargetLine(level)
	if level < Mining.Levels.TargetLevel then
		return "Targeting unlocks at level " .. Mining.Levels.TargetLevel
	end
	local target = Mining.Levels.GetTarget(LocalPlayer())
	local line = "Target chance " .. Mining.Levels.GetTargetChance(level) .. "%"
	if target and Mining.OreItems[target] then
		line = line .. " (" .. Mining.OreItems[target].name .. ")"
	end
	return line
end

local function paintBanner(w, h)
	drawPanel(w, h)
	local xp = Mining.Levels.GetXP(LocalPlayer())
	local progress, level, nextXP = getProgressFraction(xp)
	local luck = math.floor(level / Mining.Levels.LuckLevelsPerPoint)

	draw.SimpleText("Mining Level " .. level, "dank_ui.medium", 15, 10, DankUI.TextColor)
	draw.SimpleText(xp .. " / " .. nextXP .. " XP", "dank_ui.small", 15, 43, DankUI.TextColor)
	draw.SimpleText("Mining speed +" .. Mining.Levels.GetSpeedBonusPercent(level) .. "%   Luck +" .. luck, "dank_ui.small", 260, 15, DankUI.TextColor)
	draw.SimpleText(getTargetLine(level), "dank_ui.small", 260, 40, DankUI.TextColor)
	draw.RoundedBox(0, 15, 70, w - 30, 18, trackColor)
	draw.RoundedBox(0, 15, 70, (w - 30) * progress, 18, DankUI.CloudBlue)
end

local function addUnlockRow(scroll, unlock, level)
	local unlocked = level >= unlock.level
	local row = vgui.Create("DPanel")
	row:SetSize(scroll:GetWide(), ROW_H)
	row.Paint = function(_, w, h)
		drawPanel(w, h)
		if unlocked then
			draw.RoundedBox(0, 0, 0, w, h, unlockedTint)
		end
	end

	local label = DankUI.CreateLabel(row, "Level " .. unlock.level .. " - " .. unlock.text, "dank_ui.small")
	label:SetPos(16, 11)

	local status = DankUI.CreateLabel(row, unlocked and "Unlocked" or "Locked", "dank_ui.small")
	status:SetPos(row:GetWide() - status:GetWide() - 16, 11)
	scroll:AddItem(row)
end

local function sendTarget(class)
	net.Start("Mining.Levels.SetTarget")
		net.WriteString(class)
	net.SendToServer()
end

local function getSortedOres()
	local ores = {}
	for class, ore in pairs(Mining.OreItems) do
		table.insert(ores, {class = class, ore = ore})
	end
	table.sort(ores, function(a, b)
		if a.ore.rarity == b.ore.rarity then
			return a.ore.name < b.ore.name
		end
		return a.ore.rarity < b.ore.rarity
	end)
	return ores
end

local function addTargetRow(scroll, entry, level, target)
	local rarityColor = table.Copy(Inventory.RarityColors[entry.ore.rarity] or Inventory.RarityColors[Loot.COMMON])
	rarityColor.a = 255

	local row = vgui.Create("DPanel")
	row:SetSize(scroll:GetWide(), ROW_H)
	row.Paint = function(_, w, h)
		drawPanel(w, h)
		draw.RoundedBox(0, 0, 0, 6, h, rarityColor)
	end

	local label = DankUI.CreateLabel(row, entry.ore.name .. " | " .. DarkRP.formatMoney(entry.ore.price), "dank_ui.small")
	label:SetPos(16, 11)

	local targeted = target == entry.class
	local canTarget = level >= Mining.Levels.TargetLevel and Mining.Levels.IsOreUnlocked(level, entry.class)
	local button = vgui.Create("DButton", row)
	button:SetSkin("material_dark")
	button:SetSize(90, 30)
	button:SetPos(row:GetWide() - 95, 7)
	button:SetText(targeted and "Targeted" or "Target")
	if not targeted and not canTarget then
		button:SetEnabled(false)
		button:SetTextColor(disabledTextColor)
	end
	button.DoClick = function()
		sendTarget(targeted and "" or entry.class)
	end
	scroll:AddItem(row)
end

local function buildUnlocks(scroll)
	scroll:Reset()
	local level = Mining.Levels.GetLevel(LocalPlayer())
	for _, unlock in ipairs(Mining.Levels.Unlocks) do
		addUnlockRow(scroll, unlock, level)
	end
end

local function buildTargets(scroll)
	scroll:Reset()
	local ply = LocalPlayer()
	local level = Mining.Levels.GetLevel(ply)
	local target = Mining.Levels.GetTarget(ply)
	for _, entry in ipairs(getSortedOres()) do
		addTargetRow(scroll, entry, level, target)
	end
end

local tabTitles = {
	sell = "Mining | Sell",
	unlocks = "Mining | Unlocks",
	targets = "Mining | Targeting",
}

local function getTabDefs(buyerEnt)
	local defs = {}
	if IsValid(buyerEnt) then
		table.insert(defs, {id = "sell", label = "Sell"})
	end
	table.insert(defs, {id = "unlocks", label = "Unlocks"})
	table.insert(defs, {id = "targets", label = "Targeting"})
	return defs
end

local function getBuildKey()
	local ply = LocalPlayer()
	return Mining.Levels.GetLevel(ply) .. ":" .. (Mining.Levels.GetTarget(ply) or "")
end

local menuFrame

local function openMenu(buyerEnt)
	if IsValid(menuFrame) then
		menuFrame:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * 0.52, 740, 99999), math.Clamp(ScrH() * 0.72, 580, 99999))
	fr:Center()
	fr:SetTitle("Mining")
	fr.BuyerEnt = buyerEnt
	menuFrame = fr

	function fr:OnClose()
		if IsValid(self.FishingSellTooltip) then
			self.FishingSellTooltip:Remove()
			self.FishingSellTooltip = nil
		end
	end

	local tabBar = vgui.Create("DPanel", fr)
	tabBar:SetPos(0, FRAME_TOP)
	tabBar:SetSize(fr:GetWide(), TAB_BAR_H)
	tabBar.Paint = function(_, w, h)
		drawPanel(w, h, tabBarColor)
	end

	local banner = vgui.Create("DPanel", fr)
	banner:SetPos(0, FRAME_TOP + TAB_BAR_H)
	banner:SetSize(fr:GetWide(), LEVEL_BANNER_H)
	banner:SetSkin("material_dark")
	banner.Paint = function(_, w, h)
		paintBanner(w, h)
	end

	local body = vgui.Create("DPanel", fr)
	body:SetPos(0, FRAME_TOP + TAB_BAR_H + LEVEL_BANNER_H)
	body:SetSize(fr:GetWide(), fr:GetTall() - FRAME_TOP - TAB_BAR_H - LEVEL_BANNER_H)
	body.Paint = function() end

	body.Think = function(self)
		if not IsValid(self.Scroll) then return end
		local key = fr.CurrentTab .. ":" .. getBuildKey()
		if self.BuiltKey == key then return end
		self.BuiltKey = key
		if fr.CurrentTab == "unlocks" then
			buildUnlocks(self.Scroll)
		else
			buildTargets(self.Scroll)
		end
	end

	function fr:SwitchTab(id)
		self.CurrentTab = id
		if IsValid(self.FishingSellTooltip) then
			self.FishingSellTooltip:SetVisible(false)
		end

		body:Clear(true)
		body.Scroll = nil
		body.BuiltKey = nil
		if id == "sell" then
			Fishing.BuildSellTab(body, self)
		else
			local scroll = vgui.Create("dank_ui.scroll", body)
			scroll:SetPos(0, 0)
			scroll:SetSize(body:GetWide(), body:GetTall())
			body.Scroll = scroll
		end

		for _, btn in ipairs(self.TabButtons) do
			btn.Selected = btn.TabId == id
		end
		self:SetTitle(tabTitles[id])
	end

	local tabDefs = getTabDefs(buyerEnt)
	local baseTabW = math.floor(fr:GetWide() / #tabDefs)
	local tabRemainder = fr:GetWide() - baseTabW * #tabDefs
	local tabX = 0
	fr.TabButtons = {}
	for i, def in ipairs(tabDefs) do
		local w = baseTabW + (i <= tabRemainder and 1 or 0)
		local btn = vgui.Create("DButton", tabBar)
		btn:SetSkin("material_dark")
		btn:SetSize(w, TAB_BAR_H)
		btn:SetPos(tabX, 0)
		btn:SetText(def.label)
		btn.TabId = def.id
		btn.DoClick = function()
			fr:SwitchTab(def.id)
		end
		tabX = tabX + w
		table.insert(fr.TabButtons, btn)
	end

	fr:SwitchTab(tabDefs[1].id)
end

net.Receive("Mining.Levels.Sync", function()
	local xp, target = net.ReadUInt(32), net.ReadString()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	ply.MiningXP = xp
	ply.MiningTarget = target ~= "" and target or nil
end)

net.Receive("Mining.Levels.Open", function()
	local npc = net.ReadEntity()
	openMenu(IsValid(npc) and npc or nil)
end)

hook.Add("PlayerButtonDown", "Mining.Levels.MenuKey", function(ply, button)
	if button ~= Mining.Levels.MenuKey or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if IsValid(menuFrame) or not holdingMenuTool(ply) or not Fishing.CanOpenMenu() then return end
	openMenu()
end)

hook.Add("CreateMove", "Mining.HeldAttack", function(cmd)
	if not cmd:KeyDown(IN_ATTACK) or not holdingMenuTool(LocalPlayer()) or holdingAttackKey() then return end
	cmd:RemoveKey(IN_ATTACK)
end)

hook.Add("HUDPaint", "Mining.Levels.HUD", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not holdingMiningTool(ply) then return end

	local progress, level = getProgressFraction(Mining.Levels.GetXP(ply))
	local x, y = ScrW() - HUD_W - HUD_MARGIN, HUD_MARGIN

	draw.RoundedBox(0, x, y, HUD_W, HUD_H, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, HUD_W, HUD_H)
	draw.SimpleText("Mining Level " .. level, "dank_ui.small", x + 10, y + 6, DankUI.TextColor)
	draw.SimpleText("G - mining menu", "dank_ui.small", x + HUD_W - 10, y + 6, quietColor, TEXT_ALIGN_RIGHT)
	draw.RoundedBox(0, x + 10, y + 32, HUD_W - 20, 14, trackColor)
	draw.RoundedBox(0, x + 10, y + 32, (HUD_W - 20) * progress, 14, DankUI.CloudBlue)
end)

