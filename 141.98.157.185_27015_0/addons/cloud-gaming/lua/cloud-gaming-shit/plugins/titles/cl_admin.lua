-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/titles/cl_admin.lua
local Titles = Cloud.Titles

local ROW_TALL = 44
local OWNER_ROW_TALL = 34
local NAME_ROOM = 200
local MAX_UINT = 4294967295
local DIM_TEXT = Color(250, 250, 250, 150)
local WHITE = Color(255, 255, 255)
local KIND_NAMES = {title = "Title", custom = "Custom slot", effect = "Effect"}
local KIND_ORDER = {title = 1, custom = 2, effect = 3}
local admin = {counts = {}}

local function paintRow(self, w, h)
	draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(0, 0, w, h)
end

local function sortedDefs()
	local defs = {}
	for _, def in pairs(Titles.Defs) do
		table.insert(defs, def)
	end
	table.sort(defs, function(a, b)
		if KIND_ORDER[a.kind] ~= KIND_ORDER[b.kind] then
			return KIND_ORDER[a.kind] < KIND_ORDER[b.kind]
		end
		return a.id < b.id
	end)
	return defs
end

local function defDisplay(def)
	if def.kind == "effect" then
		return {text = def.name, color = WHITE, style = def.style}
	end
	return {text = def.name, color = def.color, style = "static"}
end

local function drawDefName(def, h)
	local display = defDisplay(def)
	Titles.DrawText(display, 10 + NAME_ROOM / 2, h / 2, Titles.FitFont(display.text, NAME_ROOM))
end

local function defName(id)
	local def = Titles.Defs[id]
	return def and def.name or "nothing"
end

local function playerName(steamID64)
	local ply = Cloud.FindPlayer(steamID64)
	if IsValid(ply) and ply:SteamID64() == steamID64 then
		return ply:Nick()
	end
	return "Offline"
end

local function wholeNumber(entry)
	return math.Clamp(math.floor(tonumber(entry:GetValue()) or 0), 0, MAX_UINT)
end

local function newDef(kind)
	return {id = 0, kind = kind, name = "", style = kind == "effect" and "rainbow" or "", color = Color(255, 255, 255), price = 25000000, on_sale = true}
end

local function sendDef(def)
	net.Start("Titles.AdminSave")
		net.WriteUInt(def.id, 32)
		net.WriteString(def.kind)
		net.WriteString(def.name)
		net.WriteString(def.style)
		net.WriteColor(def.color, false)
		net.WriteUInt(def.price, 32)
		net.WriteBool(def.on_sale)
	net.SendToServer()
end

local function sendPlayerAction(name, steamID64, id)
	net.Start(name)
		net.WriteString(steamID64)
		net.WriteUInt(id, 32)
	net.SendToServer()
end

local function openDefEditor(def)
	local editing = def.id ~= 0
	local frame = vgui.Create("dank_ui.frame")
	frame:SetWide(420)
	frame:SetTitle((editing and "Edit " or "New ") .. KIND_NAMES[def.kind])
	local y = 40

	local function addLabel(text)
		local label = Titles.CreateLabel(frame, text, DIM_TEXT)
		label:SetPos(10, y)
		y = y + label:GetTall() + 3
	end

	local function addEntry(text, numeric)
		local entry = vgui.Create("DTextEntry", frame)
		entry:SetPos(10, y)
		entry:SetSize(400, 30)
		entry:SetFont("dank_ui.small")
		entry:SetNumeric(numeric)
		entry:SetText(text)
		y = y + 40
		return entry
	end

	addLabel("Name")
	local name = addEntry(def.name, false)

	local style, mixer
	if def.kind == "effect" then
		addLabel("Animation")
		style = vgui.Create("DComboBox", frame)
		style:SetPos(10, y)
		style:SetSize(400, 30)
		for _, key in ipairs(Titles.Styles) do
			if key ~= "static" then
				style:AddChoice(Titles.StyleNames[key], key, key == def.style)
			end
		end
		y = y + 40
	else
		addLabel(def.kind == "custom" and "Colour before a player picks one" or "Colour")
		mixer = vgui.Create("DColorMixer", frame)
		mixer:SetPos(10, y)
		mixer:SetSize(400, 180)
		mixer:SetPalette(false)
		mixer:SetAlphaBar(false)
		mixer:SetWangs(true)
		mixer:SetColor(def.color)
		y = y + 190
	end

	addLabel("Price (in-game money)")
	local price = addEntry(tostring(def.price), true)

	local onSale = vgui.Create("DCheckBoxLabel", frame)
	onSale:SetPos(10, y)
	onSale:SetText("On sale in the Title Store")
	onSale:SetValue(def.on_sale)
	onSale:SizeToContents()
	y = y + 30

	local save = vgui.Create("DButton", frame)
	save:SetPos(10, y)
	save:SetSize(400, 35)
	save:SetText("Save")
	frame:SetTall(y + 45)
	frame:Center()

	save.DoClick = function()
		local styleKey = def.style
		if style then
			local _, selected = style:GetSelected()
			styleKey = selected or ""
		end
		local saved = {
			id = def.id,
			kind = def.kind,
			name = Titles.CleanText(name:GetValue()),
			style = styleKey,
			color = mixer and mixer:GetColor() or def.color,
			price = wholeNumber(price),
			on_sale = onSale:GetChecked(),
		}
		Titles.Confirm((editing and "Save changes to " or "Create ") .. saved.name .. "?", function()
			sendDef(saved)
			frame:Close()
		end)
	end
end

local function drawCustomName(custom, h)
	local named = custom.text ~= ""
	local display = {text = named and custom.text or "(no text yet)", color = named and custom.color or DIM_TEXT, style = "static"}
	Titles.DrawText(display, 10 + NAME_ROOM / 2, h / 2, Titles.FitFont(display.text, NAME_ROOM))
end

local function addButton(row, text, width, tall, onClick)
	local button = vgui.Create("DButton", row)
	button:SetSize(width, tall)
	button:SetText(text)
	button.DoClick = onClick
	return button
end

local function placeButtons(buttons, w, h)
	local x = w - 7
	for index = #buttons, 1, -1 do
		local button = buttons[index]
		x = x - button:GetWide()
		button:SetPos(x, (h - button:GetTall()) / 2)
		x = x - 5
	end
end

local function quoted(custom)
	return custom.text ~= "" and "\"" .. custom.text .. "\"" or "an empty custom title"
end

local function editCustom(steamID64, custom)
	Titles.OpenTextEditor({
		title = "Custom Title | " .. steamID64,
		text = custom.text,
		color = custom.text ~= "" and custom.color or WHITE,
		style = "static",
		allowBlocked = true,
		saveText = "Save",
		onSave = function(text, color)
			net.Start("Titles.AdminSetCustom")
				net.WriteString(steamID64)
				net.WriteUInt(custom.id, 32)
				net.WriteString(text)
				net.WriteUInt(color.r, 8)
				net.WriteUInt(color.g, 8)
				net.WriteUInt(color.b, 8)
			net.SendToServer()
		end,
	})
end

local function wipeCustom(steamID64, custom)
	Titles.Confirm("Wipe " .. quoted(custom) .. " of " .. steamID64 .. "?", function()
		sendPlayerAction("Titles.AdminWipe", steamID64, custom.id)
	end)
end

local function removeCustom(steamID64, custom, onRemoved)
	Titles.Confirm("Remove " .. quoted(custom) .. " from " .. steamID64 .. "?", function()
		sendPlayerAction("Titles.AdminRemoveCustom", steamID64, custom.id)
		if onRemoved then
			onRemoved()
		end
	end)
end

local function customButtons(row, steamID64, custom, tall, onRemoved)
	local edit = addButton(row, "Edit", 60, tall, function() editCustom(steamID64, custom) end)
	local wipe = addButton(row, "Wipe", 60, tall, function() wipeCustom(steamID64, custom) end)
	local remove = addButton(row, "Remove", 70, tall, function() removeCustom(steamID64, custom, onRemoved) end)
	Titles.SetEnabled(wipe, custom.text ~= "")
	return {edit, wipe, remove}
end

local function ownerButtons(row, def, owner)
	local copy = addButton(row, "Copy", 60, 24, function() SetClipboardText(owner.steamid) end)
	if owner.id ~= 0 then
		local buttons = customButtons(row, owner.steamid, owner, 24, function() row:Remove() end)
		table.insert(buttons, 1, copy)
		return buttons
	end
	local remove = addButton(row, "Remove", 70, 24, function()
		Titles.Confirm("Remove " .. def.name .. " from " .. owner.steamid .. "?", function()
			sendPlayerAction("Titles.AdminRemove", owner.steamid, def.id)
			row:Remove()
		end)
	end)
	return {copy, remove}
end

local function addOwnerRow(scroll, def, owner)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(OWNER_ROW_TALL)
	row.Paint = paintRow
	local parts = {playerName(owner.steamid), owner.steamid, owner.paid > 0 and "Paid " .. DarkRP.formatMoney(owner.paid) or "Given by staff"}
	if owner.date ~= "" then
		table.insert(parts, owner.date)
	end
	if owner.text ~= "" then
		table.insert(parts, "\"" .. owner.text .. "\"")
	end
	local label = Titles.CreateLabel(row, table.concat(parts, "  |  "))
	label:SetPos(10, (OWNER_ROW_TALL - label:GetTall()) / 2)
	local buttons = ownerButtons(row, def, owner)
	row.PerformLayout = function(self, w, h)
		placeButtons(buttons, w, h)
	end
	scroll:AddItem(row)
end

local function openOwners(def, total, owners)
	if IsValid(admin.owners) then
		admin.owners:Remove()
	end
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(math.Clamp(ScrW() * 0.45, 480, 760), math.Clamp(ScrH() * 0.55, 360, 640))
	frame:Center()
	frame:SetTitle("Owners | " .. def.name)
	admin.owners = frame
	local summary = total .. (total == 1 and " owner" or " owners")
	if total > #owners then
		summary = summary .. " (showing the first " .. #owners .. ")"
	end
	local info = Titles.CreateLabel(frame, summary .. ". This list refreshes once a minute.", DIM_TEXT)
	info:SetPos(10, 38)
	local scroll = vgui.Create("dank_ui.scroll", frame)
	scroll:SetPos(10, info.y + info:GetTall() + 6)
	scroll:SetSize(frame:GetWide() - 20, frame:GetTall() - scroll.y - 10)
	for _, owner in ipairs(owners) do
		addOwnerRow(scroll, def, owner)
	end
end

local function requestOwners(id)
	net.Start("Titles.AdminOwners")
		net.WriteUInt(id, 32)
	net.SendToServer()
end

local function addDefRow(scroll, def)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(ROW_TALL)
	row.Paint = function(self, w, h)
		paintRow(self, w, h)
		drawDefName(def, h)
	end
	local summary = KIND_NAMES[def.kind] .. "  |  " .. DarkRP.formatMoney(def.price) .. "  |  " .. (def.on_sale and "On sale" or "Off sale") .. "  |  Owners: " .. (admin.counts[def.id] or 0)
	local info = Titles.CreateLabel(row, summary, DIM_TEXT)
	info:SetPos(NAME_ROOM + 25, (ROW_TALL - info:GetTall()) / 2)
	local edit = vgui.Create("DButton", row)
	edit:SetSize(70, 30)
	edit:SetText("Edit")
	local owners = vgui.Create("DButton", row)
	owners:SetSize(80, 30)
	owners:SetText("Owners")
	row.PerformLayout = function(self, w, h)
		edit:SetPos(w - edit:GetWide() - 7, (h - edit:GetTall()) / 2)
		owners:SetPos(edit.x - owners:GetWide() - 5, edit.y)
	end
	edit.DoClick = function()
		openDefEditor(def)
	end
	owners.DoClick = function()
		requestOwners(def.id)
	end
	scroll:AddItem(row)
end

local function buildTitlesPage(page)
	local newTitle = vgui.Create("DButton", page)
	newTitle:SetPos(10, 10)
	newTitle:SetSize(120, 30)
	newTitle:SetText("New Title")
	newTitle.DoClick = function()
		openDefEditor(newDef("title"))
	end
	local newEffect = vgui.Create("DButton", page)
	newEffect:SetPos(140, 10)
	newEffect:SetSize(120, 30)
	newEffect:SetText("New Effect")
	newEffect.DoClick = function()
		openDefEditor(newDef("effect"))
	end
	local scroll = vgui.Create("dank_ui.scroll", page)
	scroll:SetPos(10, 50)
	scroll:SetSize(page:GetWide() - 20, page:GetTall() - 60)
	for _, def in ipairs(sortedDefs()) do
		addDefRow(scroll, def)
	end
end

local function requestPlayer(text)
	net.Start("Titles.AdminPlayer")
		net.WriteString(text)
	net.SendToServer()
end

local function addOwnedRow(scroll, view, id, paid)
	local def = Titles.Defs[id]
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(ROW_TALL)
	row.Paint = function(self, w, h)
		paintRow(self, w, h)
		if def then
			drawDefName(def, h)
		end
	end
	local worn = view.loadout.title == id or view.loadout.effect == id
	local parts = {def and KIND_NAMES[def.kind] or "Removed", paid > 0 and "Paid " .. DarkRP.formatMoney(paid) or "Given by staff"}
	if worn then
		table.insert(parts, "Wearing")
	end
	local kind = Titles.CreateLabel(row, table.concat(parts, "  |  "), DIM_TEXT)
	kind:SetPos(NAME_ROOM + 25, (ROW_TALL - kind:GetTall()) / 2)
	local remove = vgui.Create("DButton", row)
	remove:SetSize(80, 30)
	remove:SetText("Remove")
	row.PerformLayout = function(self, w, h)
		remove:SetPos(w - remove:GetWide() - 7, (h - remove:GetTall()) / 2)
	end
	remove.DoClick = function()
		Titles.Confirm("Remove " .. defName(id) .. " from " .. view.steamid .. "?", function()
			sendPlayerAction("Titles.AdminRemove", view.steamid, id)
		end)
	end
	scroll:AddItem(row)
end

local function addCustomRow(scroll, view, custom)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(ROW_TALL)
	row.Paint = function(self, w, h)
		paintRow(self, w, h)
		drawCustomName(custom, h)
	end
	local parts = {"Custom title", custom.paid > 0 and "Paid " .. DarkRP.formatMoney(custom.paid) or "Given by staff"}
	if view.loadout.custom == custom.id then
		table.insert(parts, "Wearing")
	end
	local info = Titles.CreateLabel(row, table.concat(parts, "  |  "), DIM_TEXT)
	info:SetPos(NAME_ROOM + 25, (ROW_TALL - info:GetTall()) / 2)
	local buttons = customButtons(row, view.steamid, custom, 30)
	row.PerformLayout = function(self, w, h)
		placeButtons(buttons, w, h)
	end
	scroll:AddItem(row)
end

local function addPlayerActions(body, view, y)
	local give = vgui.Create("DComboBox", body)
	give:SetPos(0, y)
	give:SetSize(260, 30)
	give:SetValue("Give a title or effect")
	for _, def in ipairs(sortedDefs()) do
		if not view.owned[def.id] then
			give:AddChoice(def.name .. " (" .. KIND_NAMES[def.kind] .. ")", def.id)
		end
	end
	local giveButton = vgui.Create("DButton", body)
	giveButton:SetPos(270, y)
	giveButton:SetSize(100, 30)
	giveButton:SetText("Give")
	giveButton.DoClick = function()
		local _, id = give:GetSelected()
		if not id then return end
		Titles.Confirm("Give " .. defName(id) .. " to " .. view.steamid .. "?", function()
			sendPlayerAction("Titles.AdminGive", view.steamid, id)
		end)
	end
	return y + 40
end

local function wornName(view)
	local custom = view.customs[view.loadout.custom]
	if custom then return custom.text end
	return view.loadout.title ~= 0 and defName(view.loadout.title) or "no title"
end

local function showPlayer(view)
	local body = admin.playerBody
	if not IsValid(body) then return end
	body:Clear()
	local header = Titles.CreateLabel(body, playerName(view.steamid) .. "  |  " .. view.steamid, DankUI.TextColor, "dank_ui.medium")
	header:SetPos(0, 0)
	local wearing = "Wearing: " .. wornName(view)
	if view.loadout.effect ~= 0 then
		wearing = wearing .. " with " .. defName(view.loadout.effect)
	end
	local details = Titles.CreateLabel(body, wearing .. "\nCustom titles: " .. table.Count(view.customs), DIM_TEXT)
	details:SetPos(0, header:GetTall() + 4)
	local y = addPlayerActions(body, view, details.y + details:GetTall() + 8)
	local scroll = vgui.Create("dank_ui.scroll", body)
	scroll:SetPos(0, y)
	scroll:SetSize(body:GetWide(), body:GetTall() - y)
	for id, paid in SortedPairs(view.owned) do
		addOwnedRow(scroll, view, id, paid)
	end
	for _, custom in SortedPairs(view.customs) do
		addCustomRow(scroll, view, custom)
	end
end

local function onlinePlayers()
	local players = player.GetAll()
	table.sort(players, function(a, b)
		return string.lower(a:Nick()) < string.lower(b:Nick())
	end)
	return players
end

local function buildPlayersPage(page)
	local entry = vgui.Create("DTextEntry", page)
	entry:SetPos(10, 10)
	entry:SetSize(260, 30)
	entry:SetFont("dank_ui.small")
	entry:SetPlaceholderText("SteamID64 or SteamID")
	local lookUp = vgui.Create("DButton", page)
	lookUp:SetPos(280, 10)
	lookUp:SetSize(100, 30)
	lookUp:SetText("Look up")
	lookUp.DoClick = function()
		requestPlayer(entry:GetValue())
	end
	local online = vgui.Create("DComboBox", page)
	online:SetPos(390, 10)
	online:SetSize(page:GetWide() - 400, 30)
	online:SetValue("Online players")
	for _, ply in ipairs(onlinePlayers()) do
		online:AddChoice(ply:Nick(), ply:SteamID64())
	end
	online.OnSelect = function(_, _, _, steamID64)
		entry:SetText(steamID64)
		requestPlayer(steamID64)
	end
	local body = vgui.Create("Panel", page)
	body:SetPos(10, 50)
	body:SetSize(page:GetWide() - 20, page:GetTall() - 60)
	admin.playerBody = body
end

local function openMenu()
	if IsValid(admin.menu) then
		admin.menu:Remove()
	end
	local menu = vgui.Create("dank_ui.top_menu")
	menu:SetTitle("Title Store Admin")
	menu:SetSize(math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800))
	menu:Center()
	menu:SetLastPage("Titles")
	admin.menu = menu
	local titlesPage = vgui.Create("DPanel", menu)
	menu:AddPage("Titles", titlesPage)
	buildTitlesPage(titlesPage)
	admin.titlesPage = titlesPage
	local playersPage = vgui.Create("DPanel", menu)
	menu:AddPage("Players", playersPage)
	buildPlayersPage(playersPage)
end

net.Receive("Titles.Admin", function()
	admin.counts = {}
	for _ = 1, net.ReadUInt(12) do
		local id = net.ReadUInt(32)
		admin.counts[id] = net.ReadUInt(16)
	end
	openMenu()
end)

local function readOwner()
	local owner = {}
	owner.steamid = net.ReadString()
	owner.paid = net.ReadUInt(32)
	owner.date = net.ReadString()
	owner.id = net.ReadUInt(32)
	owner.text = net.ReadString()
	owner.color = net.ReadColor(false)
	return owner
end

net.Receive("Titles.AdminOwners", function()
	local def = Titles.Defs[net.ReadUInt(32)]
	local total = net.ReadUInt(16)
	local owners = {}
	for _ = 1, net.ReadUInt(16) do
		table.insert(owners, readOwner())
	end
	if def then
		openOwners(def, total, owners)
	end
end)

net.Receive("Titles.AdminPlayer", function()
	local view = {}
	view.steamid = net.ReadString()
	view.owned, view.customs, view.loadout = Titles.ReadState()
	showPlayer(view)
end)

hook.Add("Titles.DefsChanged", "Titles.RefreshAdmin", function()
	if not IsValid(admin.titlesPage) then return end
	admin.titlesPage:Clear()
	buildTitlesPage(admin.titlesPage)
end)

