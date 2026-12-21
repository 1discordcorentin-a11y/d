-- oink.industries
-- lua source: lua/fishing_mod/cl_shop_menu.lua
local control = fishingmod.uiControl
local frame = control("NxGenericFramePaged", "DFrame")
local label = control("NxLabel", "DLabel")
local button = control("NxButton", "DButton")
local SmallMargin, MediumMargin = SmallMargin or yscale(4), MediumMargin or yscale(8)
local PANEL = {}

function PANEL:Init()
	self.locale = fishingmod.getLocale()
	if frame == "DFrame" then
		self:SetTitle(fishingmod.getPhrase("menu"))
		self.sheet = self:Add("DPropertySheet")
		self.sheet:Dock(FILL)
		self:SetSize(math.min(ScrW(), yscale(760)), math.min(ScrH(), yscale(590)))
		self:Center()
		self:MakePopup()
	else
		self:AddTitle(fishingmod.getPhrase("menu"))
		self:RegisterGamePanel()
		self:EnableTabs()
	end
	self:SetKeyboardInputEnabled(false)
	self.upgrade = self:NewSheet(fishingmod.getPhrase("upgrades"), "Fishingmod:Upgrade")
	self.baitshop = self:NewSheet(fishingmod.getPhrase("baitshop"), "Fishingmod:BaitShop")

	if LocalPlayer():IsSuperAdmin() then
		self.debug, self.debugSheet = self:NewSheet(fishingmod.getPhrase("debug_menu"), "Fishingmod:Debug")
	end

	fishingmod.BaitIcons = self.baitshop.items
	if frame ~= "DFrame" then self:SetContentSize(yscale(760), yscale(560)) end
	fishingmod.UpdateSales()
end

if frame == "DFrame" then
	function PANEL:NewSheet(title, class)
		local page = vgui.Create(class, self.sheet)
		return page, self.sheet:AddSheet(title, page)
	end
end

function PANEL:Think()
	if frame == "DFrame" then vgui.GetControlTable(frame).Think(self) end
	local locale = fishingmod.getLocale()
	if self.locale == locale then return end
	self.locale = locale
	if frame == "DFrame" then self:SetTitle(locale.menu) else self.Title:SetText(locale.menu) end

	for pageID, phrase in ipairs({"upgrades", "baitshop"}) do
		local sheet = self.sheet.Items[pageID]
		sheet.Name = locale[phrase]
		sheet.Tab:SetText(locale[phrase])
		sheet.Tab:ApplySchemeSettings()
	end

	if IsValid(self.debug) then
		self.debugSheet.Name = locale.debug_menu
		self.debugSheet.Tab:SetText(locale.debug_menu)
		self.debugSheet.Tab:ApplySchemeSettings()
		self.debug:RefreshLocale()
	end

	for _, field in ipairs({self.upgrade.length, self.upgrade.stringlength, self.upgrade.reelspeed}) do
		field:RefreshLocale()
	end

	for _, icon in ipairs(self.baitshop.items) do
		icon.level:SetText(fishingmod.getPhrase("level", icon.levelRequired))
	end

	fishingmod.UpdateSales()
end

function PANEL:OnBackPress()
	self:Close()
	return true
end

function PANEL:Close()
	self:SetVisible(false)
end

vgui.Register("Fishingmod:ShopMenu", PANEL, frame)

local PANEL = {}

function PANEL:Init()
	if fixscrollbar then fixscrollbar(self) end
	self.level = self:Add(label)
	self.level:Dock(TOP)
	self.level:DockMargin(MediumMargin, 0, 0, MediumMargin)
	self.level:SetTall(yscale(32))
	self.level.Think = function(label)
		local data = LocalPlayer():FishingData()
		if not data then return end
		label:SetText(fishingmod.getPhrase("level", data.level))
	end

	self.length = self:Add("Fishingmod:UpgradeButton")
	self.length:SetType("rod_length", "length", "rod_length", fishingmod.RodLengthPrice)
	self.stringlength = self:Add("Fishingmod:UpgradeButton")
	self.stringlength:SetType("string_length", "string_length", "string_length", fishingmod.StringLengthPrice)
	self.reelspeed = self:Add("Fishingmod:UpgradeButton")
	self.reelspeed:SetType("reel_speed", "reel_speed", "reel_speed", fishingmod.ReelSpeedPrice)
end

vgui.Register("Fishingmod:Upgrade", PANEL, "DScrollPanel")

local PANEL = {}

function PANEL:Init()
	if fixscrollbar then fixscrollbar(self) end
	self.items = {}
	local grid = self:Add("EditablePanel")
	self.grid = grid
	grid:Dock(TOP)

	local models = {}
	for name, bait in pairs(fishingmod.BaitTable) do
		models[bait.models[1]] = name
	end

	local baits = {}
	for model, name in pairs(models) do
		table.insert(baits, {model = model, name = name, level = fishingmod.CatchTable[name].levelrequired})
	end

	table.sort(baits, function(first, second)
		if first.level == second.level then return first.name < second.name end
		return first.level < second.level
	end)

	for _, bait in ipairs(baits) do
		local icon = grid:Add("Fishingmod:SpawnIcon")
		icon.baitName = bait.name
		icon.levelRequired = bait.level
		icon.icon:SetModel(bait.model)
		icon.level:SetText(fishingmod.getPhrase("level", bait.level))
		fishingmod.BaitTable[bait.name].icon = icon
		table.insert(self.items, icon)
	end
end

function PANEL:PerformLayout(w, h)
	vgui.GetControlTable("DScrollPanel").PerformLayout(self, w, h)
	if not IsValid(self.grid) or #self.items == 0 then return end

	local width = self:GetCanvas():GetWide()
	local gap = SmallMargin
	local columns = math.Clamp(math.floor((width + gap) / (yscale(116) + gap)), 1, math.min(5, #self.items))
	local rows = math.ceil(#self.items / columns)
	local height = math.Clamp(math.floor((h - gap * (rows - 1)) / rows), yscale(112), yscale(152))

	for itemID, icon in ipairs(self.items) do
		local column = (itemID - 1) % columns
		local left = math.floor(column * (width + gap) / columns)
		local right = math.floor((column + 1) * (width + gap) / columns) - gap
		icon:SetPos(left, math.floor((itemID - 1) / columns) * (height + gap))
		icon:SetSize(right - left, height)
	end

	self.grid:SetTall(rows * (height + gap) - gap)
end

vgui.Register("Fishingmod:BaitShop", PANEL, "DScrollPanel")

local PANEL = {}

function PANEL:Init()
	self:Dock(TOP)
	self:DockMargin(0, 0, MediumMargin, MediumMargin)
	self:DockPadding(MediumMargin, SmallMargin, SmallMargin, SmallMargin)
	self:SetTall(yscale(64))

	self.right = self:Add(button)
	self.right:Dock(RIGHT)
	self.right:SetWide(yscale(48))
	self.right:SetText("+")
	self.right.DoClick = function()
		net.Start("Fishingmod:Upgrade:" .. self.command)
		net.WriteUInt(1, 31)
		net.WriteBool(true)
		net.SendToServer()
	end

	self.rightlabel = self:Add(label)
	self.rightlabel:Dock(RIGHT)
	self.rightlabel:SetWide(yscale(64))
	self.rightlabel:SetContentAlignment(5)
	self.rightlabel:SetFont(label == "NxLabel" and "NxHeading" or "DermaDefaultBold")

	self.left = self:Add(button)
	self.left:Dock(RIGHT)
	self.left:SetWide(yscale(48))
	self.left:SetText("-")
	self.left:SetTooltip(fishingmod.getPhrase("downgrade"))
	self.left.DoClick = function()
		net.Start("Fishingmod:Upgrade:" .. self.command)
		net.WriteUInt(1, 31)
		net.WriteBool(false)
		net.SendToServer()
	end

	self.price = self:Add(label)
	self.price:Dock(RIGHT)
	self.price:DockMargin(MediumMargin, 0, MediumMargin, 0)
	self.price:SetWide(yscale(140))
	self.price:SetContentAlignment(6)
	self.leftlabel = self:Add(label)
	self.leftlabel:Dock(FILL)
	self.leftlabel:DockMargin(0, 0, MediumMargin, 0)
end

function PANEL:SetType(phrase, upgradeType, command, price)
	self.command = command
	self.upgradeType = upgradeType
	self.phrase = phrase
	self.upgradePrice = price
	self:RefreshLocale()
end

function PANEL:RefreshLocale()
	self.leftlabel:SetText(fishingmod.getPhrase(self.phrase))
	self.leftlabel:SetTooltip(fishingmod.getPhrase(self.phrase))
	self.left:SetTooltip(fishingmod.getPhrase("downgrade"))
	self.price:SetText(fishingmod.getPhrase("upgrade_price", fishingmod.formatMoney(self.upgradePrice)))
	surface.SetFont(self.price:GetFont())
	self.price:SetWide(math.max(yscale(140), surface.GetTextSize(self.price:GetText())))
	self.right:SetTooltip(self.price:GetText())
end

function PANEL:Think()
	local data = LocalPlayer():FishingData()
	if not data or not self.upgradeType then return end
	self.rightlabel:SetText(data[self.upgradeType])
end

vgui.Register("Fishingmod:UpgradeButton", PANEL, "EditablePanel")

local PANEL = {}
local saleColor = Color(101, 211, 145)
local lockedColor = Color(239, 111, 111)
local badgeColor = Color(20, 42, 39, 245)

function PANEL:Init()
	self:SetText("")
	self:SetSize(yscale(136), yscale(152))
	self:DockPadding(SmallMargin, SmallMargin, SmallMargin, SmallMargin)
	self.level = self:Add(label)
	self.level:Dock(BOTTOM)
	self.level:SetTall(yscale(24))
	self.level:SetContentAlignment(5)
	self.price = self:Add(label)
	self.price:Dock(BOTTOM)
	self.price:SetTall(yscale(26))
	self.price:SetContentAlignment(5)
	local preview = self:Add("EditablePanel")
	preview:Dock(FILL)
	self.icon = preview:Add("SpawnIcon")
	self.icon:SetMouseInputEnabled(false)
	self.icon:SetKeyboardInputEnabled(false)
	preview:SetMouseInputEnabled(false)
	preview.PerformLayout = function(_, w, h)
		local size = math.min(w, h)
		self.icon:SetSize(size, size)
		self.icon:Center()
	end
end

function PANEL:SetSale(multiplier)
	self.percent = math.Round((1 - multiplier) * 100)
end

function PANEL:SetGrey(state)
	if self.grey == state then return end
	self.grey = state
	self.icon:SetAlpha(state and 70 or 255)
	self.level:SetTextColor(state and lockedColor or (label == "DLabel" and color_white or nil))
end

function PANEL:Think()
	local data = LocalPlayer():FishingData()
	if not data or not self.levelRequired then return end
	self:SetGrey(data.level < self.levelRequired)
end

function PANEL:DoClick()
	local data = LocalPlayer():FishingData()
	if not data or data.level < self.levelRequired then return end
	fishingmod.RequestBuyBait(self.baitName)
end

function PANEL:PaintOver(w)
	if not self.percent or self.percent <= 0 then return end
	local text = fishingmod.getPhrase("sale", self.percent)
	local font = label == "NxLabel" and "NxBody" or "DermaDefault"
	surface.SetFont(font)
	local width, height = surface.GetTextSize(text)
	local x = w - width - SmallMargin * 3
	draw.RoundedBox(yscale(5), x, SmallMargin, width + SmallMargin * 2, height + SmallMargin, badgeColor)
	draw.SimpleText(text, font, x + SmallMargin, SmallMargin * 1.5, saleColor)
end

vgui.Register("Fishingmod:SpawnIcon", PANEL, button)

function fishingmod.UpdateSales()
	for name, bait in pairs(fishingmod.BaitTable) do
		if IsValid(bait.icon) then
			local price = math.Round(bait.price * bait.multiplier)
			bait.icon.price:SetText(fishingmod.formatMoney(price))
			bait.icon:SetTooltip(fishingmod.getCatchName(name) .. "\n" .. fishingmod.getPhrase("bait_info", fishingmod.formatMoney(bait.price)))
			bait.icon:SetSale(bait.multiplier)
		end
	end
end

