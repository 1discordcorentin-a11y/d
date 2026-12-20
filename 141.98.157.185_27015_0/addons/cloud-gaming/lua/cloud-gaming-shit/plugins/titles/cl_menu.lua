-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/titles/cl_menu.lua
local Titles = Cloud.Titles

local ROW_TALL = 60
local SELECT_W = 115
local CARD_W = 380
local OWNED_ROW_TALL = 62
local SECTION_TALL = 38
local BOX_TOP = 335
local MIXER_Y = 128
local MIXER_MIN = 90
local MIXER_MAX = 160
local RULES_MIDDLE = 95
local RULES_LINE_TALL = 20
local BUSY_SECONDS = 1.1
local NAME_FONT = "dank_ui.20"
local POSE = "pose_standing_02"
local WHITE = Color(255, 255, 255)
local GREEN = Color(100, 200, 100)
local DIM_TEXT = Color(250, 250, 250, 150)
local FOCUS_FILL = Color(61, 61, 61)
local GROUP = {title = 1, custom = 2, effect = 3}
local NO_EFFECT = {id = 0, kind = "effect", name = "No Effect", style = "static", price = 0}
local RULES = Titles.MinLength .. "-" .. Titles.MaxLength .. " characters. Allowed symbols: - ! ? ' &"
local COLUMNS = {
	{index = 1, heading = "TITLES", slot = "title", other = "effect", kinds = {title = true, custom = true}},
	{index = 3, heading = "EFFECTS", slot = "effect", other = "title", kinds = {effect = true}},
}
local store = {
	owned = {},
	customs = {},
	customList = {},
	loadout = {title = 0, effect = 0, custom = 0},
	pick = {title = 0, custom = 0, effect = 0, text = "", color = WHITE},
	columns = {},
	storePanels = {},
}
local showMine, markPicked

local function isBusy()
	return (store.busyUntil or 0) > CurTime()
end

local function markBusy()
	store.busyUntil = CurTime() + BUSY_SECONDS
end

local function textButton(parent, text, font)
	local button = vgui.Create("DButton", parent)
	button:SetText(text)
	button.Font = font or "dank_ui.small"
	button.NoBackground = true
	button.no_outline = true
	button.nav_button = true
	button.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.05, 0.3, false, true, false, false, 8)
	end
	return button
end

local function keyOf(def)
	return def.custom and -def.custom or def.id
end

local function ownedPaid(def)
	if not def.custom then return store.owned[def.id] end
	local custom = store.customs[def.custom]
	return custom and custom.paid
end

local function isWorn(def)
	if def.custom then return store.loadout.custom == def.custom end
	return store.loadout[Titles.SlotFor(def.id)] == def.id
end

local function isNewCustom()
	return Titles.IsCustom(store.pick.title) and store.pick.custom == 0
end

local function costOf(id)
	local def = Titles.Defs[id]
	if not def or store.owned[id] then return 0 end
	return def.price
end

local function titleCost()
	if store.pick.custom ~= 0 then return 0 end
	return costOf(store.pick.title)
end

local function slotCost(slot)
	if slot == "title" then return titleCost() end
	return costOf(store.pick.effect)
end

local function pickCost()
	return titleCost() + costOf(store.pick.effect)
end

local function styleOf(id)
	local effect = Titles.Defs[id]
	return effect and effect.style or "static"
end

local function pickChanges()
	local pick, loadout = store.pick, store.loadout
	return pick.title ~= loadout.title or pick.custom ~= loadout.custom or pick.effect ~= loadout.effect
end

local function textProblem()
	if not isNewCustom() then return end
	return Titles.CustomTextError(store.pick.text)
end

local function titleDisplay(def, text, color, style)
	if def.kind ~= "custom" then
		return {text = def.name, color = def.color, style = style}
	end
	if text == "" then
		return {text = Titles.PreviewText, color = WHITE, style = style}
	end
	return {text = text, color = color, style = style}
end

local function pickDisplay()
	local def = Titles.Defs[store.pick.title]
	if not def then return end
	local style = styleOf(store.pick.effect)
	if store.pick.custom == 0 then
		return titleDisplay(def, store.pick.text, store.pick.color, style)
	end
	local custom = store.customs[store.pick.custom]
	if custom and custom.text ~= "" then
		return titleDisplay(def, custom.text, custom.color, style)
	end
end

local function wornDisplay(style)
	local def = Titles.Defs[store.loadout.title]
	if not def then
		return {text = Titles.PreviewText, color = WHITE, style = style}
	end
	local custom = store.customs[store.loadout.custom]
	return titleDisplay(def, custom and custom.text or "", custom and custom.color or WHITE, style)
end

local function ownedDisplay(def)
	if def.kind == "effect" then
		return wornDisplay(def.style)
	end
	return titleDisplay(def, def.text or "", def.color, styleOf(store.loadout.effect))
end

local function rowDisplay(def)
	if def.kind == "effect" then
		return {text = def.name, color = WHITE, style = def.style}
	end
	return {text = def.name, color = def.color, style = "static"}
end

local function storeOrder(a, b)
	if GROUP[a.kind] ~= GROUP[b.kind] then
		return GROUP[a.kind] < GROUP[b.kind]
	end
	if a.price ~= b.price then
		return a.price < b.price
	end
	if a.id ~= b.id then
		return a.id < b.id
	end
	return (a.custom or 0) < (b.custom or 0)
end

local function customEntry(def, custom)
	local name = custom.text ~= "" and custom.text or def.name
	return {id = def.id, kind = "custom", name = name, text = custom.text, color = custom.color, price = def.price, custom = custom.id}
end

local function buildCustomList()
	local def = Titles.Defs[Titles.CustomID() or 0]
	local list = {}
	if def then
		for _, custom in SortedPairs(store.customs) do
			table.insert(list, customEntry(def, custom))
		end
	end
	store.customList = list
end

local function closeStore()
	local menu = store.menu
	store.menu = nil
	if IsValid(menu) then
		menu:Remove()
	end
end

local function priceLine(def, otherCost)
	if def.id == 0 then
		return "Free", DIM_TEXT
	end
	if ownedPaid(def) then
		local worn = isWorn(def)
		return worn and "Wearing" or "Owned", worn and DankUI.CloudBlue or DIM_TEXT
	end
	return DarkRP.formatMoney(def.price), LocalPlayer():canAfford(def.price + otherCost) and GREEN or DankUI.Red
end

local function nameFont(text, room)
	if Titles.TextWidth(text, NAME_FONT) <= room then return NAME_FONT end
	return "dank_ui.small"
end

local function paintRow(column, def, w, h)
	local display = rowDisplay(def)
	local font = nameFont(display.text, w - SELECT_W - 30)
	Titles.DrawText(display, 10 + Titles.TextWidth(display.text, font) / 2, h / 2 - 11, font)
	local text, color = priceLine(def, slotCost(column.other))
	draw.SimpleText(text, "dank_ui.small", 10, h / 2 + 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function pickRow(column, def)
	store.pick[column.slot] = def.id
	if column.slot == "title" then
		store.pick.custom = 0
	end
	markPicked()
end

local function addRow(column, def)
	local row = vgui.Create("DPanel", column.scroll)
	row:SetTall(ROW_TALL)
	row.Paint = function(self, w, h)
		paintRow(column, def, w, h)
	end
	local choose = textButton(row, "SELECT")
	choose:SetSize(SELECT_W, ROW_TALL - 20)
	choose.DoClick = function()
		pickRow(column, def)
	end
	row.PerformLayout = function(self, w, h)
		choose:SetPos(w - SELECT_W - 10, (h - choose:GetTall()) / 2)
	end
	column.buttons[def.id] = choose
	column.scroll:AddItem(row)
end

local function listFor(kinds)
	local list = {}
	for _, def in pairs(Titles.Defs) do
		if kinds[def.kind] and (def.on_sale or store.owned[def.id]) then
			table.insert(list, def)
		end
	end
	table.sort(list, storeOrder)
	return list
end

local function fillColumn(column)
	if IsValid(column.scroll) then
		column.scroll:Remove()
	end
	local scroll = vgui.Create("dank_ui.scroll", column)
	scroll:SetPos(0, 55)
	scroll:SetSize(column:GetWide(), column:GetTall() - 55)
	column.scroll, column.buttons = scroll, {}
	if column.slot == "effect" then
		addRow(column, NO_EFFECT)
	end
	for _, def in ipairs(listFor(column.kinds)) do
		addRow(column, def)
	end
end

local function pickedKey(slot)
	if slot == "title" and store.pick.custom ~= 0 then
		return -store.pick.custom
	end
	return store.pick[slot]
end

local function paintHeading(w, heading, centered)
	draw.SimpleText(heading, "dank_ui.medium", centered and w / 2 or 10, 26, DankUI.TextColor, centered and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.RoundedBox(0, 10, 46, w - 20, 2, DankUI.CloudBlue)
end

local function costLine()
	local cost = pickCost()
	if cost > 0 then
		return DarkRP.formatMoney(cost), LocalPlayer():canAfford(cost) and GREEN or DankUI.Red
	end
	return Titles.Defs[store.pick.title] and "Already owned" or DarkRP.formatMoney(0), DIM_TEXT
end

local function paintInfo(self, w, h)
	paintHeading(w, "INFO", true)
	local mid = w / 2
	draw.SimpleText("Selected Title:", "dank_ui.small", mid, 85, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local display = pickDisplay()
	if display then
		Titles.DrawText(display, mid, 120, Titles.FitFont(display.text, w - 20))
	else
		draw.SimpleText("No title selected.", NAME_FONT, mid, 120, DankUI.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local effect = Titles.Defs[store.pick.effect]
	local effectName = effect and effect.name or "None"
	draw.SimpleText("Selected Effect:", "dank_ui.small", mid, 175, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(effectName, Titles.FitFont(effectName, w - 20), mid, 210, DankUI.CloudBlue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local cost, costColor = costLine()
	draw.SimpleText("Cost:", "dank_ui.small", mid, 265, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(cost, "dank_ui.medium", mid, 300, costColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function addColumn(menu, index, heading)
	local width = math.floor((menu:GetWide() - 60) / 3)
	local column = vgui.Create("DPanel", menu)
	column:SetPos(15 + (index - 1) * (width + 15), 40)
	column:SetSize(width, menu:GetTall() - 55)
	column.Paint = function(self, w, h)
		paintHeading(w, heading, false)
	end
	return column
end

local function boughtNames()
	local names = {}
	local title, effect = Titles.Defs[store.pick.title], Titles.Defs[store.pick.effect]
	if title and store.pick.custom == 0 and not store.owned[title.id] then
		table.insert(names, title.name)
	end
	if effect and not store.owned[effect.id] then
		table.insert(names, effect.name)
	end
	return table.concat(names, " and ")
end

local function canConfirm()
	if not pickDisplay() or textProblem() then return false end
	local cost = pickCost()
	if cost > 0 then return LocalPlayer():canAfford(cost) end
	return pickChanges()
end

local function sendPick(pick)
	local newCustom = Titles.IsCustom(pick.title) and pick.custom == 0
	local color = newCustom and pick.color or WHITE
	net.Start("Titles.Buy")
		net.WriteUInt(pick.title, 32)
		net.WriteUInt(pick.custom, 32)
		net.WriteUInt(pick.effect, 32)
		net.WriteString(newCustom and pick.text or "")
		net.WriteUInt(color.r, 8)
		net.WriteUInt(color.g, 8)
		net.WriteUInt(color.b, 8)
	net.SendToServer()
	markBusy()
end

local function buyPick()
	if isBusy() then return end
	local pick = {title = store.pick.title, custom = store.pick.custom, effect = store.pick.effect, text = store.pick.text, color = store.pick.color}
	local cost = pickCost()
	if cost == 0 then
		sendPick(pick)
		return
	end
	Titles.Confirm("Buy " .. boughtNames() .. " for " .. DarkRP.formatMoney(cost) .. "?", function()
		sendPick(pick)
	end)
end

local function addInfoButtons(column)
	local half = math.floor((column:GetWide() - 30) / 2)
	local mine = textButton(column, "MY TITLES", NAME_FONT)
	mine:SetPos(10, column:GetTall() - 60)
	mine:SetSize(half, 60)
	mine.DoClick = function()
		showMine()
	end
	local purchase = textButton(column, "PURCHASE", NAME_FONT)
	purchase:SetPos(20 + half, column:GetTall() - 60)
	purchase:SetSize(half, 60)
	purchase.Selected = true
	purchase.DoClick = buyPick
	store.purchase = purchase
end

local function wrapRules(text, width)
	local lines = {}
	for _, line in ipairs(DankUI.WordWrap("dank_ui.small", text, width)) do
		local trimmed = string.Trim(line)
		if trimmed ~= "" then
			table.insert(lines, trimmed)
		end
	end
	return lines
end

local function updateRules(box)
	local problem = store.pick.text ~= "" and textProblem()
	box.rulesColor = problem and DankUI.Red or DIM_TEXT
	box.rulesLines = wrapRules(problem or RULES, box:GetWide() - 20)
end

local function updateInfo()
	store.purchase:SetText(pickCost() > 0 and "PURCHASE" or "WEAR")
	Titles.SetEnabled(store.purchase, canConfirm())
	if IsValid(store.customBox) then
		updateRules(store.customBox)
	end
end

local function paintCustomBox(self, w, h)
	local top = RULES_MIDDLE - (#self.rulesLines - 1) * RULES_LINE_TALL / 2
	for index, line in ipairs(self.rulesLines) do
		draw.SimpleText(line, "dank_ui.small", w / 2, top + (index - 1) * RULES_LINE_TALL, self.rulesColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function addCustomEntry(box)
	local entry = vgui.Create("DTextEntry", box)
	entry:SetPos(10, 26)
	entry:SetSize(box:GetWide() - 20, 36)
	entry:SetFont(NAME_FONT)
	entry:SetPlaceholderText(Titles.PreviewText)
	entry:SetText(store.pick.text)
	entry:SetUpdateOnType(true)
	entry.OnValueChange = function(self, value)
		store.pick.text = Titles.CleanText(value)
		updateInfo()
	end
	entry:RequestFocus()
end

local function addCustomMixer(box)
	local mixer = vgui.Create("DColorMixer", box)
	mixer:SetPos(10, MIXER_Y)
	mixer:SetSize(box:GetWide() - 20, box:GetTall() - MIXER_Y)
	mixer:SetPalette(false)
	mixer:SetAlphaBar(false)
	mixer:SetWangs(true)
	mixer:SetColor(store.pick.color)
	mixer.ValueChanged = function(self, color)
		store.pick.color = Color(color.r, color.g, color.b)
		updateInfo()
	end
end

local function addCustomBox(info)
	local scroll = vgui.Create("dank_ui.scroll", info)
	scroll:SetPos(10, BOX_TOP)
	scroll:SetSize(info:GetWide() - 20, info:GetTall() - 70 - BOX_TOP)
	local box = vgui.Create("DPanel", scroll)
	box:SetSize(scroll:GetWide(), MIXER_Y + math.Clamp(scroll:GetTall() - MIXER_Y, MIXER_MIN, MIXER_MAX))
	box.Paint = paintCustomBox
	local label = Titles.CreateLabel(box, "Type your custom title here")
	label:SetPos(math.floor((box:GetWide() - label:GetWide()) / 2), 0)
	addCustomEntry(box)
	addCustomMixer(box)
	scroll:AddItem(box)
	store.customScroll, store.customBox = scroll, box
end

local function updateCustomBox()
	local custom = isNewCustom()
	if custom and not IsValid(store.customBox) then
		addCustomBox(store.info)
	elseif not custom and IsValid(store.customBox) then
		store.customScroll:Remove()
	end
end

function markPicked()
	for _, column in ipairs(store.columns) do
		local picked = pickedKey(column.slot)
		for key, button in pairs(column.buttons) do
			button.Selected = key == picked
		end
	end
	updateCustomBox()
	updateInfo()
end

local function resetPick()
	local loadout = store.loadout
	store.pick = {title = loadout.title, custom = loadout.custom, effect = loadout.effect, text = "", color = WHITE}
end

local function openStore()
	closeStore()
	resetPick()
	local menu = vgui.Create("dank_ui.frame")
	menu:SetTitle("Title Store")
	menu:SetSize(math.floor(ScrW() * 0.65), math.floor(ScrH() * 0.65))
	menu:Center()
	store.menu, store.columns = menu, {}
	for _, spec in ipairs(COLUMNS) do
		local column = addColumn(menu, spec.index, spec.heading)
		column.slot, column.other, column.kinds = spec.slot, spec.other, spec.kinds
		fillColumn(column)
		table.insert(store.columns, column)
	end
	local info = addColumn(menu, 2, "INFO")
	info.Paint = paintInfo
	addInfoButtons(info)
	store.info = info
	store.storePanels = {store.columns[1], store.columns[2], info}
	markPicked()
end

local function dressLikeMe(ent)
	local me = LocalPlayer()
	ent:SetSkin(me:GetSkin())
	for _, group in pairs(me:GetBodyGroups()) do
		ent:SetBodygroup(group.id, me:GetBodygroup(group.id))
	end
	ent.GetPlayerColor = function()
		return me:GetPlayerColor()
	end
	ent:ResetSequence(ent:LookupSequence(POSE))
end

local function addCharacter(parent, display)
	local model = vgui.Create("DModelPanel", parent)
	model:SetModel(LocalPlayer():GetModel())
	dressLikeMe(model.Entity)
	model:SetFOV(28)
	model:SetCamPos(Vector(150, 0, 35))
	model:SetLookAt(Vector(0, 0, 38))
	model.LayoutEntity = function() end
	model.PostDrawModel = function(self, ent)
		local shown = display()
		if shown then
			Titles.DrawOnBody(ent, shown, 0)
		end
	end
	return model
end

local function ownedIn(slot)
	local list = {}
	for id in pairs(store.owned) do
		local def = Titles.Defs[id]
		if def and Titles.SlotFor(id) == slot then
			table.insert(list, def)
		end
	end
	if slot == "title" then
		for _, entry in ipairs(store.customList) do
			table.insert(list, entry)
		end
	end
	table.sort(list, storeOrder)
	return list
end

local function firstFocus()
	local loadout = store.loadout
	if store.customs[loadout.custom] then return -loadout.custom end
	if store.owned[loadout.title] then return loadout.title end
	local first = ownedIn("title")[1] or ownedIn("effect")[1]
	return first and keyOf(first)
end

local function focusDef()
	local key = store.focus or 0
	if key >= 0 then return Titles.Defs[key] end
	for _, entry in ipairs(store.customList) do
		if entry.custom == -key then return entry end
	end
end

local function focusOwned()
	local def = focusDef()
	return def ~= nil and ownedPaid(def) ~= nil
end

local function focusDisplay()
	local def = focusDef()
	if def then return ownedDisplay(def) end
	if Titles.Defs[store.loadout.title] then
		return wornDisplay(styleOf(store.loadout.effect))
	end
end

local function focusEffect()
	local def = focusDef()
	if def and def.kind == "effect" then return def end
	return Titles.Defs[store.loadout.effect]
end

local function focusWorn()
	local def = focusDef()
	return not def or isWorn(def)
end

local function sendSell(def)
	if def.custom then
		net.Start("Titles.SellCustom")
			net.WriteUInt(def.custom, 32)
		net.SendToServer()
		return
	end
	net.Start("Titles.Sell")
		net.WriteUInt(def.id, 32)
	net.SendToServer()
end

local function sellOwned(def)
	if isBusy() then return end
	local refund = Titles.SellPrice(ownedPaid(def))
	Titles.Confirm("Sell " .. def.name .. " for " .. DarkRP.formatMoney(refund) .. "?", function()
		sendSell(def)
		markBusy()
	end)
end

local function sendWear(def, wear)
	if not def.custom then
		Titles.SendEquip(def.id, wear)
		return
	end
	net.Start("Titles.EquipCustom")
		net.WriteUInt(def.custom, 32)
		net.WriteBool(wear)
	net.SendToServer()
end

local function wearOwned(def, wear)
	if isBusy() then return end
	sendWear(def, wear)
	markBusy()
end

local function rowButton(row, text, width, onClick)
	local button = vgui.Create("DButton", row)
	button:SetText(text)
	button:SetSize(width, 36)
	button.DoClick = onClick
	return button
end

local function ownedButtons(row, def)
	local worn = isWorn(def)
	local paid = ownedPaid(def)
	local wear = rowButton(row, worn and "TAKE OFF" or "WEAR", 120, function()
		store.focus = keyOf(def)
		wearOwned(def, not worn)
	end)
	Titles.SetEnabled(wear, worn or def.kind ~= "custom" or def.text ~= "")
	local sell = rowButton(row, paid > 0 and "SELL " .. DarkRP.formatMoney(Titles.SellPrice(paid)) or "SELL", 190, function()
		sellOwned(def)
	end)
	Titles.SetEnabled(sell, paid > 0)
	return {sell, wear}
end

local function ownedStatus(def)
	if isWorn(def) then
		return "Wearing", DankUI.CloudBlue
	end
	if def.kind == "custom" and def.text == "" then
		return "No text, so it can't be worn", DIM_TEXT
	end
	if ownedPaid(def) == 0 then
		return "Gift from staff - can't be sold", DIM_TEXT
	end
	return "Owned", DIM_TEXT
end

local function paintOwnedRow(def, w, h)
	local focused = store.focus == keyOf(def)
	draw.RoundedBox(0, 0, 0, w, h, focused and FOCUS_FILL or DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
	if focused then
		draw.RoundedBox(0, 0, 0, 4, h, DankUI.CloudBlue)
	end
	local display = rowDisplay(def)
	Titles.DrawText(display, 18 + Titles.TextWidth(display.text, NAME_FONT) / 2, 20, NAME_FONT)
	local status, color = ownedStatus(def)
	draw.SimpleText(status, "dank_ui.small", 18, 45, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function placeRowButtons(buttons, w, h)
	local x = w - 12
	for index = #buttons, 1, -1 do
		local button = buttons[index]
		x = x - button:GetWide()
		button:SetPos(x, (h - button:GetTall()) / 2)
		x = x - 10
	end
end

local function addOwnedRow(list, def)
	local row = vgui.Create("DPanel", list)
	row:SetTall(OWNED_ROW_TALL)
	row:SetCursor("hand")
	row.OnMousePressed = function()
		store.focus = keyOf(def)
	end
	row.Paint = function(self, w, h)
		paintOwnedRow(def, w, h)
	end
	local buttons = ownedButtons(row, def)
	row.PerformLayout = function(self, w, h)
		placeRowButtons(buttons, w, h)
	end
	list:AddItem(row)
end

local function addOwnedSection(list, heading, defs)
	if #defs == 0 then return end
	local section = vgui.Create("DPanel", list)
	section:SetTall(SECTION_TALL)
	section.Paint = function(self, w, h)
		draw.SimpleText(heading, NAME_FONT, 0, h / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(#defs), "dank_ui.small", Titles.TextWidth(heading, NAME_FONT) + 12, h / 2 + 1, DIM_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	list:AddItem(section)
	for _, def in ipairs(defs) do
		addOwnedRow(list, def)
	end
end

local function countText(titles, effects)
	return titles .. (titles == 1 and " title, " or " titles, ") .. effects .. (effects == 1 and " effect" or " effects")
end

local function setStoreVisible(visible)
	for _, panel in ipairs(store.storePanels) do
		panel:SetVisible(visible)
	end
end

local function closeMine()
	if IsValid(store.mine) then
		store.mine:Remove()
	end
end

local function showStore()
	closeMine()
	setStoreVisible(true)
end

local function listWide(page)
	return page:GetWide() - CARD_W - 45
end

local function addBrowseButton(page)
	local browse = vgui.Create("DButton", page)
	browse:SetText("BROWSE THE STORE")
	browse.Font = NAME_FONT
	browse.Selected = true
	browse:SetSize(260, 50)
	browse:SetPos(math.floor(CARD_W + 30 + (listWide(page) - 260) / 2), math.floor(page:GetTall() / 2 + 30))
	browse.DoClick = showStore
	return browse
end

local function clearMine(page)
	if IsValid(page.list) then
		page.list:Remove()
	end
	if IsValid(page.browse) then
		page.browse:Remove()
	end
end

local function fillMine(page)
	clearMine(page)
	if not focusOwned() then
		store.focus = firstFocus()
	end
	local titles, effects = ownedIn("title"), ownedIn("effect")
	page.counts = countText(#titles, #effects)
	page.empty = #titles + #effects == 0
	if page.empty then
		page.browse = addBrowseButton(page)
		return
	end
	local list = vgui.Create("dank_ui.scroll", page)
	list:SetPos(CARD_W + 30, 70)
	list:SetSize(listWide(page), page:GetTall() - 85)
	list:SetSpacing(6)
	addOwnedSection(list, "TITLES", titles)
	addOwnedSection(list, "EFFECTS", effects)
	page.list = list
end

local function paintCaption(w, h)
	local display = focusDisplay()
	if not display then
		draw.SimpleText("You're not wearing a title.", NAME_FONT, w / 2, h - 40, DIM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end
	local effect = focusEffect()
	local line = effect and display.text .. " with " .. effect.name or display.text
	draw.SimpleText(focusWorn() and "WEARING" or "PREVIEW", "dank_ui.small", w / 2, h - 52, DIM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(line, nameFont(line, w - 20), w / 2, h - 25, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintCard(self, w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
	draw.RoundedBox(0, 20, h - 75, w - 40, 1, DankUI.Outline)
	paintCaption(w, h)
end

local function addCard(page)
	local card = vgui.Create("DPanel", page)
	card:SetPos(15, 70)
	card:SetSize(CARD_W, page:GetTall() - 85)
	card.Paint = paintCard
	local model = addCharacter(card, focusDisplay)
	model:SetPos(1, 1)
	model:SetSize(CARD_W - 2, card:GetTall() - 80)
end

local function paintMine(self, w, h)
	draw.SimpleText("MY TITLES", "dank_ui.medium", 140, 31, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(self.counts or "", "dank_ui.small", w - 15, 31, DIM_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.RoundedBox(0, 15, 56, w - 30, 2, DankUI.CloudBlue)
	if not self.empty then return end
	local mid = CARD_W + 30 + listWide(self) / 2
	draw.SimpleText("You don't own any titles yet.", "dank_ui.medium", mid, h / 2 - 40, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Buy one in the store and it'll show up here.", "dank_ui.small", mid, h / 2, DIM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function showMine()
	closeMine()
	setStoreVisible(false)
	local menu = store.menu
	local page = vgui.Create("DPanel", menu)
	page:SetPos(0, 30)
	page:SetSize(menu:GetWide(), menu:GetTall() - 30)
	page.Paint = paintMine
	store.mine = page
	store.focus = firstFocus()
	local back = textButton(page, "< BACK", NAME_FONT)
	back:SetPos(15, 10)
	back:SetSize(110, 40)
	back.DoClick = showStore
	addCard(page)
	fillMine(page)
end

local function refresh()
	if not IsValid(store.menu) then return end
	for _, column in ipairs(store.columns) do
		fillColumn(column)
	end
	markPicked()
	if IsValid(store.mine) then
		fillMine(store.mine)
	end
end

local function readOwned()
	local owned = {}
	for _ = 1, net.ReadUInt(12) do
		local id = net.ReadUInt(32)
		owned[id] = net.ReadUInt(32)
	end
	return owned
end

local function readCustoms()
	local customs = {}
	for _ = 1, net.ReadUInt(12) do
		local custom = {}
		custom.id = net.ReadUInt(32)
		custom.text = net.ReadString()
		custom.color = net.ReadColor(false)
		custom.paid = net.ReadUInt(32)
		customs[custom.id] = custom
	end
	return customs
end

function Titles.ReadState()
	local owned = readOwned()
	local customs = readCustoms()
	local loadout = {}
	loadout.title = net.ReadUInt(32)
	loadout.effect = net.ReadUInt(32)
	loadout.custom = net.ReadUInt(32)
	return owned, customs, loadout
end

net.Receive("Titles.Menu", function()
	local open = net.ReadBool()
	store.owned, store.customs, store.loadout = Titles.ReadState()
	buildCustomList()
	if open then
		openStore()
		return
	end
	resetPick()
	refresh()
end)

hook.Add("Titles.DefsChanged", "Titles.RefreshStore", function()
	buildCustomList()
	refresh()
end)

