-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/cl_presets.lua
local UI = PP.UI.Modern or PP.UI
local S = UI.Scale
local SLOT_COUNT = 10
local REQUEST_INTERVAL = 0.45
local RESPONSE_TIMEOUT = 16
local CHARACTER_ID = "PPChar_CharacterID"
local openPage

local function available(page)
	local ply = LocalPlayer()
	return IsValid(page) and IsValid(page.Armory) and IsValid(ply) and page.Character > 0
		and PPChar.ReadPlayerState(ply, CHARACTER_ID, 0) == page.Character
		and ply:GetPos():DistToSqr(page.Armory:GetPos()) <= page.Distance ^ 2
end

local function request(page, action, slot, name)
	if not available(page) or page.PendingUntil or page.NextRequest > RealTime() then return end
	page.NextRequest = RealTime() + REQUEST_INTERVAL
	page.PendingUntil = RealTime() + RESPONSE_TIMEOUT
	page.Status:SetText("Synchronisation…")
	net.Start("PPArmory_PresetAction")
	net.WriteEntity(page.Armory)
	net.WriteString(action)
	net.WriteUInt(slot or 0, 4)
	net.WriteString(name or "")
	net.SendToServer()
end

local function readItems(equipment)
	local items = {}
	for index = 1, net.ReadUInt(6) do
		local category = equipment and "equipment" or net.ReadString()
		items[index] = {category = category, class = net.ReadString()}
	end
	return items
end

net.Receive("PPArmory_PresetState", function()
	local character, armory, message, count = net.ReadUInt(32), net.ReadEntity(), net.ReadString(), net.ReadUInt(4)
	local presets = {}
	for _ = 1, count do
		local slot, name, readable = net.ReadUInt(4), net.ReadString(), net.ReadBool()
		local entry = {name = name}
		if readable then entry.weapons, entry.equipment = readItems(false), readItems(true) end
		presets[slot] = entry
	end
	if available(openPage) and openPage.Character == character and openPage.Armory == armory then
		openPage:Refresh(presets, message)
	elseif message ~= "" and character > 0 and PPChar.ReadPlayerState(LocalPlayer(), CHARACTER_ID, 0) == character then
		chat.AddText(UI.Color("secondary"), "[Armurerie] ", UI.Color("text"), message)
	end
end)

return function(frame, ent, character, distance, closePage, findItem, previewItem, style, categoryIcons)
	local page = UI.Canvas(frame)
	openPage = page
	page.Armory, page.Character, page.Distance = ent, character, distance
	page.NextRequest = 0
	local presets, slot, ready = {}, 1, false
	local previewed
	local controls, preview = UI.Scroll(page), UI.Scroll(page)
	local combo = style.Choice(controls, "Emplacement")
	combo:Dock(TOP)
	combo:SetSortItems(false)
	combo:DockMargin(0, 0, 0, UI.Scale(12))
	local name = UI.Entry(controls, "Nom du preset")
	name:Dock(TOP)
	name:DockMargin(0, 0, 0, UI.Scale(12))
	local function row(parent, label, icon, action, selected, kind)
		local button = style.Button(parent, label, icon, action, selected, kind)
		button:Dock(TOP)
		button:DockMargin(0, 0, S(5), S(8))
		button:SetTall(S(46))
		return button
	end
	local save = row(controls, "Sauvegarder", "save", function() page:Act("save") end)
	local load = row(controls, "Charger", "check", function() page:Act("load") end, nil, "primary")
	local remove = row(controls, "Supprimer", "minus", function() page:Act("delete") end, nil, "danger")
	local reload = row(controls, "Actualiser", "refresh", function() request(page, "list") end)
	page.Status = UI.Label(controls, "", "caption", "secondary")

	local function addItems(items, missing, selected, first)
		local rows = {}
		for _, reference in ipairs(items) do
			local item = findItem(reference.category, reference.class)
			rows[#rows + 1] = {name = item and item.name or missing, item = item, class = reference.class,
				icon = categoryIcons[reference.category] or "equipment"}
		end
		table.sort(rows, function(a, b)
			if a.name == b.name then return a.class < b.class end
			return a.name < b.name
		end)
		for _, entry in ipairs(rows) do
			if entry.item then
				local button = row(preview, entry.name, entry.icon, function()
					previewed = entry.item
					previewItem(entry.item)
				end, function() return previewed == entry.item end)
				button:SetTooltip("Voir l'aperçu 3D")
				first = first or entry.item
				if previewed == entry.item then selected = entry.item end
			else
				UI.Label(preview, entry.name, "body", "secondary")
			end
		end
		return selected, first
	end

	local function showPreview()
		preview:Clear()
		local preset = presets[slot]
		if not preset then
			previewed = nil
			previewItem(nil)
			UI.Empty(preview, ready and "Emplacement vide." or "Chargement des presets…")
			return
		end
		UI.Label(preview, preset.name, "title", "text")
		if not preset.weapons then
			previewed = nil
			previewItem(nil)
			UI.Label(preview, "Aperçu indisponible.", "body", "secondary")
			return
		end
		UI.Section(preview, "Armes")
		if #preset.weapons == 0 then UI.Label(preview, "Aucune arme", "body", "secondary") end
		local current, first = addItems(preset.weapons, "Arme retirée du catalogue")
		UI.Section(preview, "Équipements")
		if #preset.equipment == 0 then UI.Label(preview, "Aucun équipement", "body", "secondary") end
		current, first = addItems(preset.equipment, "Équipement retiré du catalogue", current, first)
		previewed = current or first
		previewItem(previewed)
	end
	page.RefreshPreview = showPreview

	function page:Refresh(entries, message)
		presets, ready, self.PendingUntil = entries, true, nil
		self.Status:SetText(message)
		local draft = name:HasFocus() and name:GetValue()
		combo:Clear()
		for index = 1, SLOT_COUNT do
			local label = presets[index] and presets[index].name or "Vide"
			combo:AddChoice(index .. " · " .. label, index)
		end
		combo:ChooseOptionID(slot)
		if draft then name:SetValue(draft) end
	end

	combo.OnSelect = function(_, _, _, selected)
		if slot ~= selected then previewed = nil end
		slot = selected
		name:SetValue(presets[slot] and presets[slot].name or "")
		showPreview()
	end

	function page:Act(action)
		if not ready or self.PendingUntil then return end
		local selected, value = slot, string.Trim(name:GetValue())
		local preset = presets[selected]
		if action == "load" and (not preset or not preset.weapons) then return end
		if action == "save" then
			local ok, length = pcall(utf8.len, value)
			if not ok or not length or length < 1 or length > 48 or value:find("%c") then
				self.Status:SetText("Le nom doit contenir de 1 à 48 caractères.")
				return
			end
			if not preset then request(self, action, selected, value) return end
		end
		if not preset then return end
		local labels = {delete = "Supprimer", save = "Remplacer", load = "Charger"}
		local label = labels[action]
		local message = preset.name
		if action == "load" then message = "L'équipement actuel sera remplacé par « " .. message .. " »." end
		UI.ConfirmOverlay(frame, label .. " le preset", message, label, function()
			if presets[selected] == preset then request(self, action, selected, action == "save" and value) end
		end)
	end

	page.Think = function(self)
		if not available(self) then closePage() return end
		local now = RealTime()
		if self.PendingUntil and self.PendingUntil <= now then
			self.PendingUntil = nil
			self.Status:SetText("Réponse indisponible. Actualisez les presets.")
		end
		local idle = not self.PendingUntil and self.NextRequest <= now
		local preset = presets[slot]
		reload:SetEnabled(idle)
		save:SetEnabled(ready and idle)
		load:SetEnabled(ready and idle and preset and preset.weapons ~= nil or false)
		remove:SetEnabled(ready and idle and preset ~= nil)
	end

	page.PerformLayout = function(_, wide, tall)
		local gap = UI.Scale(20)
		local left = math.floor((wide - gap) * 0.49)
		controls:SetSize(left, tall)
		preview:SetPos(left + gap, 0)
		preview:SetSize(wide - left - gap, tall)
	end
	showPreview()
	request(page, "list")
	return page
end

