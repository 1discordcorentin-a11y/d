-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_tablet_settings.lua
local P = PPAirSupport.TabletSettings
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U = PP.UI.Modern or PP.UI
local G = U.Graphite
local frame, requestUntil, status, snapshot, previousPermit, render
local pendingUntil, writeAfter = 0, 0
local operation, awaited
local serial = 0

local function beginMessage(channel)
	serial = serial % 65535 + 1
	awaited = serial
	net.Start(channel)
	net.WriteUInt(serial, 16)
end

local function invalidate()
	requestUntil, pendingUntil, operation, awaited = nil, 0, nil, nil
	previousPermit, snapshot = nil, nil
	if IsValid(frame) then frame:Remove() end
end

local function capabilities()
	local read = PPAirSupport.GetClientCapabilities

	return read and read()
end

hook.Add("PP_Critical_ActorChanged", "PP.TabletSettings.Actor", invalidate)
hook.Add("PPAirSupport.StateChanged", "PP.TabletSettings.Access", function()
	local caps = capabilities()
	if caps and caps.settings == false and (snapshot or previousPermit) then invalidate() end
end)

local function suspended()
	if not PPAirSupport.IsTabletJailed(LocalPlayer()) then return false end
	invalidate()

	return true
end

local function request()
	if suspended() or pendingUntil > RealTime() or requestUntil and requestUntil > RealTime() then return end
	requestUntil = RealTime() + 8
	beginMessage(P.Request)
	net.SendToServer()
	-- Uniquement dans la même session de droits, et sans action possible
	-- avant retour du serveur. L'ouverture initiale attend toujours l'autorisation.
	if IsValid(frame) or not snapshot or not snapshot.ready or not previousPermit then return end
	local caps = capabilities()
	if caps and caps.settings and caps == previousPermit then
		render(snapshot)
		status:SetText("Vérification des réglages…")
	end
end

P.Open = request
concommand.Add("pp_tablette_configuration", request)

local S = U.Scale
local fieldSelection = U.Themes.tablet.hover
local menuBackground = U.Themes.tablet.background

-- Keep Derma responsible for input, menu placement, scrolling, focus and selection.
local function fieldPaint(p, w, h)
	local focused = p:HasFocus()
	G.Row(0, 0, w, h, focused and .13 or p:IsHovered() and .07 or 0)
	if focused then
		surface.SetDrawColor(G.Amber)
		surface.DrawRect(0, h - S(2), w, S(2))
	end
	p:DrawTextEntryText(p:IsEnabled() and G.Text or G.Muted, fieldSelection, G.Amber)
	if p:GetText() == "" and not focused then
		local hint = p:GetPlaceholderText()
		if hint and hint ~= "" then
			draw.SimpleText(hint, U.GraphiteFont(20, 600), S(5), h / 2, G.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

local function styleChoice(input)
	input:SetFont(U.GraphiteFont(21, 650))
	input:SetTextInset(S(12), 0)
	input.UpdateColours = function(p) p:SetTextColor(p:IsEnabled() and G.Text or G.Muted) end
	input:UpdateColours()
	input.Paint = function(p, w, h)
		local opened = IsValid(p.Menu)
		G.Row(0, 0, w, h, opened and .16 or p:IsHovered() and .10 or 0)
		local accent = opened and G.Amber or G.Muted
		-- Use a single disclosure mark, not a second drop button or a rank icon.
		draw.SimpleText(opened and "▲" or "▼", "DermaDefaultBold", w - S(20), h / 2, accent,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return false
	end
	local openMenu = input.OpenMenu
	input.OpenMenu = function(p, ...)
		openMenu(p, ...)
		local menu = p.Menu
		if not IsValid(menu) then return end
		menu:SetMinimumWidth(p:GetWide())
		menu.Paint = function(_, w, h)
			draw.RoundedBox(S(9),0,0,w,h,menuBackground)
		end
		for _, option in ipairs(menu:GetCanvas():GetChildren()) do
			if option.GetIsCheckable and option.SetTextInset then
				option:SetFont(U.GraphiteFont(20, 650))
				local buttonLayout = baseclass.Get("DButton").PerformLayout
				option.PerformLayout = function(o)
					local textW = o:GetContentSize()
					o:SetSize(math.max(o:GetParent():GetWide(), textW + S(30)), S(36))
					buttonLayout(o, o:GetWide(), o:GetTall())
				end
				option:SetTextInset(S(15), 0)
				option.UpdateColours = function() end
				option.Paint = function(o, w, h)
					local hovered = o:IsHovered() or o.Highlight
					local selected = o:GetText() == p:GetText()
					G.Row(1, 0, w - 2, h, hovered and .93 or selected and .61 or 0)
					if o.PPTabletHovered ~= hovered then
						o.PPTabletHovered = hovered
						o:SetTextColor(hovered and G.Ink or G.Text)
					end
					return false
				end
			end
		end
		-- Native DMenu:Open already registered this popup. Refit it in place, without a second Open.
		menu:InvalidateLayout(true)
		local x, y = p:LocalToScreen(0, p:GetTall())
		if y + menu:GetTall() > ScrH() then y = y - p:GetTall() - menu:GetTall() end
		x = math.Clamp(x, 0, math.max(0, ScrW() - menu:GetWide()))
		y = math.Clamp(y, 0, math.max(0, ScrH() - menu:GetTall()))
		local parent = menu:GetParent()
		if IsValid(parent) and parent:IsModal() then x, y = parent:ScreenToLocal(x, y) end
		menu:SetPos(x, y)
	end
	return input
end

local function selectChoice(parent, options, current, onSelect)
	local input = styleChoice(U.Choice(parent, "Sélectionner"))
	input:Dock(TOP)
	input:DockMargin(0, 0, 0, U.Scale(10))
	for _, row in ipairs(options) do
		input:AddChoice(row[2], row[1])
		if row[1] == current then input:SetValue(row[2]) end
	end
	input.OnSelect = function(_, _, _, value) onSelect(value) end

	return input
end

local function action(parent, label, icon, callback, kind)
	local button = U.NavButton(parent, label, icon, callback)
	button.PPActionKind = kind
	if U.StylePauseAction and kind ~= "danger" then U.StylePauseAction(button, kind) end
	return button
end

local selectedPage, selectedItem, selectedCode, service = 1, nil, nil, "tablet"
local sections = P.Categories
local glyphs = {"tablet_admin_plane", "tablet_admin_heli", "tablet_admin_area", "tablet_admin_alert", "tablet_admin_settings"}
local services = {
	{key = "tablet", label = "Stocks et largages", group = 5, icon = "tablet_admin_supply"},
	{key = "air", label = "Appuis aériens", group = 4, icon = "tablet_admin_plane"},
	{key = "codes", label = "Annonces des codes", group = 3, icon = "tablet_admin_alert"},
}
local records, byKey, drafts, pages = {}, {}, {}, {}
local current, syncing, show, save, discard, setStatus
local blank = {}
local function valueName(row)
	return row.values.Name or row.defaults.Name or tostring(row.id)
end

local function rowIcon(row)
	local item = PPAirSupport.CatalogByID[row.source or row.id]
	if PPAirSupport.CatalogIcon then return PPAirSupport.CatalogIcon(item, row.type, row.profile, row.aircraft) end
	return row.type == "VEHICLE" and "tablet_equipment_vehicle" or row.type == "MATERIAL" and "tablet_admin_supply"
		or row.profile == "STRIKE" and "tablet_admin_area" or "tablet_admin_plane"
end

local function register(key, section, label, icon, row, group, new)
	local record = {key = key, section = section, label = label, icon = icon, row = row,
		id = row and row.id, group = group, new = new, disabled = row and row.disabled}
	record.fields, record.map = {}, {}
	local function add(field)
		record.fields[#record.fields + 1] = field
		record.map[field.key] = field
	end
	if section == "item" then
		for _, field in ipairs(P.CatalogFields(row.profile, row.type)) do add(field) end
	elseif section == "code" then
		for _, field in ipairs(P.CodeFields) do add(field) end
	end
	if group then
		for _, field in ipairs(P.Fields) do
			if field.group == group and not field.hidden and snapshot.defaults[field.key] ~= nil then add(field) end
		end
	end
	byKey[key] = record
	return record
end

local function catalogue()
	records, byKey = {items = {}, codes = {}, services = {}}, {}
	for _, row in ipairs(snapshot.catalog) do
		local gunship = row.aircraft == "gunship"
		local r = register("item:" .. row.id, "item", valueName(row), rowIcon(row), row, gunship and 1 or nil)
		records.items[#records.items + 1] = r
		if gunship then records.gunship = r end
	end
	for _, row in ipairs(snapshot.codes) do
		local r = register("code:" .. row.id, "code", valueName(row), "tablet_admin_alert", row)
		records.codes[#records.codes + 1] = r
	end
	register("reinforcements", "reinforcements", "Renfort héliporté", "tablet_admin_heli", snapshot.reinforcement, 2)
	for _, s in ipairs(services) do
		local r = register(s.key, s.key, s.label, s.icon, nil, s.group)
		records.services[#records.services + 1] = r
	end
	for _, preset in ipairs(snapshot.presets or {}) do
		local base = byKey["item:" .. preset.id]
		if base then
			register("new:" .. preset.id, "item", "Nouvelle frappe", base.icon,
				{source = preset.id, defaults = base.row.defaults, values = {}, profile = preset.profile, type = "OFFENSIVE"}, nil, true)
		end
	end
	register("new:code", "code", "Nouveau code", "tablet_admin_alert",
		{defaults = {Name = "", Color = "#EBF4F8", Sound = "", Description = ""}, values = {}}, nil, true)
end

local function document(record)
	local d = drafts[record.key]
	if not d then
		d = {key = record.key, edits = {}, amounts = {}, scroll = {}}
		drafts[record.key] = d
		if record.new and record.section == "item" then
			d.edits.Name = (record.row.defaults.Name or "Frappe") .. " (variante)"
		end
	end
	return d
end

local function changed(d)
	return d and (next(d.edits) ~= nil or next(d.amounts) ~= nil or d.policy ~= nil or byKey[d.key] and byKey[d.key].new)
end

local function baseValue(d, key)
	local record = byKey[d.key]
	if P.Field(key) then return snapshot.values[key], snapshot.defaults[key] end
	return record.row.values[key], record.row.defaults[key]
end

local function value(d, key)
	local original, default = baseValue(d, key)
	local raw = d.edits[key]
	if raw == false then return default end
	if raw ~= nil then return raw end
	if original ~= nil then return original end
	return default
end

local function parse(field, raw)
	if field.text then
		if field.key == "Color" then return "#" .. string.Trim(tostring(raw)):gsub("^#", ""):upper() end
		return raw
	end
	if isnumber(raw) then return raw end
	return tonumber((string.Trim(tostring(raw)):gsub(",", ".")))
end

local function modified(d)
	if syncing or current ~= d or not IsValid(frame) then return end
	setStatus()
	if frame.PPUpdateStocks then frame.PPUpdateStocks() end
end

local function change(d, key, raw)
	if syncing or current ~= d then return end
	local initial, default = baseValue(d, key)
	if operation and operation.key == d.key and operation.saved.edits[key] ~= nil then
		d.edits[key] = raw
		modified(d)
		return
	end
	local normalized = raw ~= false and parse(byKey[d.key].map[key], raw)
	if raw == false then
		if initial == nil then d.edits[key] = nil else d.edits[key] = false end
	elseif normalized ~= nil and normalized == (initial ~= nil and initial or default) then
		d.edits[key] = nil
	else
		d.edits[key] = raw
	end
	modified(d)
end

local function campKey(record, camp)
	return (record.group == 2 and "heli" or "") .. P.CampStocks[camp]
end

local function capacity(d, camp)
	local r = byKey[d.key]
	local n = tonumber(value(d, campKey(r, camp)))
	if n == -1 and r.group ~= 2 then n = tonumber(value(d, "StockMax")) end
	return n
end

local function quantity(d, index, camp)
	local r = byKey[d.key]
	local cap = capacity(d, camp)
	local before = (r.row.quantities or blank)[index]
	if not cap or cap < 0 then return "", before end
	if cap == 0 then return "0", before end
	if d.amounts[camp] ~= nil then return d.amounts[camp], before end
	if not before or before[3] or before[2] == 0 then
		-- Une capacité rétablie peut reprendre une réserve suspendue.
		if before and not before[3] and before[2] == 0 then return "", before end
		return tostring(cap), before
	end
	return tostring(before[1] == before[2] and cap or math.min(before[1], cap)), before
end

local function buildOperation(d)
	local r = byKey[d.key]
	if not r or r.disabled then return end
	local op = {kind = "sheet", section = r.section, id = r.id, action = r.new and "add" or "save", policy = d.policy}
	if r.section == "item" or r.section == "code" then
		op.values = table.Copy(r.row.values)
		if r.new then op.source = r.row.source end
	end
	for _, field in ipairs(r.fields) do
		local key = field.key
		local raw = d.edits[key]
		if raw ~= nil then
			local v = false
			if raw ~= false then
				v = parse(field, raw)
				local valid
				if field.group then valid = P.Validate(key, v)
				elseif r.section == "code" then valid = P.ValidateCodeValue(key, v)
				else valid = P.ValidateCatalogValue(field, v) end
				if not valid then
					local reason = field.text and ("Texte invalide, " .. field.text .. " octets maximum.")
						or ("Valeur attendue de " .. field.min .. " à " .. field.max .. ".")
					if key == "Color" then reason = "Entrez six chiffres hexadécimaux." end
					return nil, (field.title or field.label) .. " · " .. reason
				end
			end
			if field.group then
				op.settings = op.settings or {}
				op.settings[key] = v
			else
				op.values[key] = v or nil
			end
		end
	end
	if r.new or r.row and r.row.custom then
		if not P.ValidText(op.values.Name, 80, true) then return nil, "Donnez un nom à cette fiche." end
		if r.section == "code" then op.values.Color = op.values.Color or r.row.defaults.Color end
	end
	for index, pair in ipairs(P.Camps) do
		local camp = pair[1]
		local q = d.amounts[camp]
		if q ~= nil then
			local cap = capacity(d, camp)
			local n = tonumber(q)
			if not cap or cap < 0 or not n or n ~= math.floor(n) or n > cap or n < 0 then
				return nil, pair[2] .. " · La quantité doit être comprise entre 0 et la capacité."
			end
			local _, before = quantity(d, index, camp)
			if not before and not r.new then return nil, "Réserve indisponible. Actualisez la fiche." end
			op.quantities = op.quantities or {}
			op.quantities[camp] = {quantity = n, previous = before and before[1],
				capacity = before and (before[3] and -1 or before[2])}
		end
	end

	return op
end

local function update(op)
	if suspended() or not snapshot.ready or pendingUntil > 0 or requestUntil then return end
	if RealTime() < writeAfter then setStatus("Patientez un instant avant le prochain enregistrement.") return end
	op.revision = snapshot.revision
	local raw = util.TableToJSON(op)
	if not isstring(raw) or #raw > P.MaxRequestBytes then setStatus("Cette sélection est trop volumineuse.") return end
	operation = {key = current.key, op = op, saved = table.Copy(current)}
	pendingUntil, writeAfter = RealTime() + 8, RealTime() + .55
	setStatus("Enregistrement…")
	beginMessage(P.Save)
	net.WriteUInt(#raw, 16)
	net.WriteData(raw, #raw)
	net.SendToServer()
end

save = function()
	if not current or not changed(current) then return end
	local op, issue = buildOperation(current)
	if not op then setStatus(issue or "Fiche indisponible.") return end
	update(op)
end


local function caption(text, x, y, size, color, alignment)
	draw.SimpleText(text, U.GraphiteFont(size, 650), x, y, color or G.Text, alignment or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function band(parent, height, bottom)
	local panel = U.Canvas(parent)
	panel:Dock(TOP)
	panel:SetTall(S(height))
	panel:DockMargin(0, 0, 0, S(bottom or 8))
	return panel
end

local function glass(_, w, h)
	G.Row(0, 0, w, h, 0)
end

local function button(parent, text, callback, kind)
	local control = U.Button(parent, text, callback)
	G.StyleDialogAction(control, kind or "cancel")
	return control
end

local function entry(parent, hint)
	local e = U.Entry(parent, hint)
	e:SetFont(U.GraphiteFont(21, 600))
	e.Paint = fieldPaint
	return e
end

local function syncControl(fn)
	frame.PPSync[#frame.PPSync + 1] = fn
	local prior = syncing
	syncing = true
	fn()
	syncing = prior
end

local function put(input, v)
	v = tostring(v or "")
	if input:GetText() == v then return end
	local caret = input:HasFocus() and input:GetCaretPos()
	input:SetText(v)
	if caret then input:SetCaretPos(math.min(caret, utf8.len(v) or #v)) end
end

local function duration(n)
	if n == 0 then return "Aucun" end
	if n % 3600 == 0 then return (n / 3600) .. " h" end
	if n % 60 == 0 then return (n / 60) .. " min" end
	return n .. " s"
end

local function timeControl(parent, d, key, inherited, inheritedText)
	local container = U.Canvas(parent)
	local menu = styleChoice(U.Choice(container))
	local input = entry(container, "Secondes")
	local back = button(container, "Liste", function()
		input:SetVisible(false)
		menu:SetVisible(true)
	end)
	local function manual(enabled)
		input:SetVisible(enabled)
		back:SetVisible(enabled)
		menu:SetVisible(not enabled)
	end
	manual(false)
	back.DoClick = function() manual(false) end
	parent.PPTimeChoice = menu
	frame.PPFields[key] = input
	menu:AddChoice(inheritedText or "Par défaut", "reset")
	if inherited and inherited < 0 then menu:AddChoice("Aucun", 0) end
	for _, n in ipairs({10, 30, 60, 120, 300, 600, 900, 1200, 1800, 3600}) do menu:AddChoice(duration(n), n) end
	menu:AddChoice("Autre durée en secondes…", "manual")
	local function display()
		local raw = value(d, key)
		local n = tonumber(raw)
		local title = n and (n == inherited and inheritedText or duration(n)) or "Durée invalide"
		menu:SetValue(title)
		put(input, raw)
	end
	syncControl(display)
	menu.OnSelect = function(_, _, _, nextValue)
		if nextValue == "manual" then
			manual(true)
			input:RequestFocus()
			input:SelectAllText()
			return
		end
		if nextValue == "reset" then
			if inherited ~= nil then change(d, key, inherited) else change(d, key, false) end
		else
			change(d, key, nextValue)
		end
		syncing = true
		display()
		syncing = false
	end
	input.OnChange = function(p)
		change(d, key, p:GetText())
		if not syncing then
			local n = tonumber(p:GetText())
			menu:SetValue(n and (n == inherited and inheritedText or duration(n)) or "Durée invalide")
		end
	end
	input.OnEnter = function() manual(false) end
	container.PerformLayout = function(_, w, h)
		menu:SetSize(w, h)
		input:SetSize(w - S(82), h)
		back:SetPos(w - S(76), 0)
		back:SetSize(S(76), h)
	end

	return container
end

local function quantityGrid(body, d, record)
	local heli = record.group == 2
	local box = band(body, 256, 12)
	box.Paint = glass
	local function columns(w)
		return math.floor(w * .345), math.floor(w * .65), math.min(S(114), math.floor(w * .16))
	end
	local header = band(box, 44, 0)
	header.Paint = function(_, w, h)
		local left, right = columns(w)
		G.Row(0, 0, w, h, .14)
		caption("Camp", S(20), h / 2, 22)
		caption("Disponible", left, h / 2, 22)
		caption("Capacité", right, h / 2, 22)
	end
	local updates = {}
	frame.PPAmounts = {}
	for index, pair in ipairs(P.Camps) do
		local camp, name = pair[1], pair[2]
		local key = campKey(record, camp)
		local row = band(box, 52, 0)
		local stock = entry(row, "Auto")
		local max = entry(row)
		frame.PPFields[key], frame.PPAmounts[camp] = max, stock
		stock:SetTooltip("Quantité actuelle. Une réserve vide sera réapprovisionnée si sa capacité est positive.")
		max:SetTooltip("Capacité du camp. Zéro maintient la rupture.")
		local inherit = button(row, heli and "Illimité" or "Auto", function()
			change(d, key, false)
			d.amounts[camp] = nil
			frame.PPUpdateStocks()
		end)
		inherit:SetTooltip(heli and "Rétablir les renforts illimités." or "Reprendre la capacité commune de cet appui.")
		row.PerformLayout = function(_, w, h)
			local left, right, width = columns(w)
			stock:SetPos(left, S(6))
			stock:SetSize(width, h - S(12))
			max:SetPos(right, S(6))
			max:SetSize(width, h - S(12))
			local space = w - right - width - S(22)
			inherit:SetPos(right + width + S(9), S(6))
			inherit:SetSize(math.min(space, S(106)), h - S(12))
		end
		local stateText, stateColor
		row.Paint = function(_, w, h)
			local left, _, width = columns(w)
			U.Divider(S(8), h - 1, w - S(16), 44)
			caption(name, S(20), h / 2, 22)
			if stateText then caption(stateText, left + width + S(9), h / 2, 18, stateColor) end
		end
		max.OnChange = function(p)
			if syncing then return end
			local raw = p:GetText()
			if tonumber(raw) and tonumber(raw) <= 0 then d.amounts[camp] = nil end
			change(d, key, raw)
		end
		stock.OnChange = function(p)
			if syncing then return end
			d.amounts[camp] = nil
			local auto = quantity(d, index, camp)
			local raw = p:GetText()
			if raw ~= auto or operation and operation.key == d.key and operation.saved.amounts[camp] ~= nil then
				d.amounts[camp] = raw
			end
			modified(d)
		end
		updates[#updates + 1] = function()
			local cap = capacity(d, camp)
			local raw = value(d, key)
			local n = quantity(d, index, camp)
			local unlimited = heli and cap == -1
			stock:SetEnabled(cap ~= nil and cap > 0)
			stock:SetPlaceholderText(unlimited and "Illimité" or "Auto")
			max:SetPlaceholderText(unlimited and "Illimité" or "Auto")
			if not max:HasFocus() then
				local text = tonumber(raw) == -1 and (heli and "" or cap) or raw
				put(max, text)
			end
			if not stock:HasFocus() or not stock:IsEnabled() then put(stock, n) end
			inherit.Active = tonumber(raw) == -1
			stateText, stateColor = nil, U.Themes.menu.warning
			if cap == 0 then stateText = "Rupture"
			elseif cap and tonumber(n) and tonumber(n) > cap then stateText, stateColor = "Trop élevé", G.Danger
			elseif tonumber(n) == 0 then stateText = "Vide" end
		end
	end
	frame.PPUpdateStocks = function()
		local was = syncing
		syncing = true
		for _, fn in ipairs(updates) do fn() end
		syncing = was
	end
	syncControl(frame.PPUpdateStocks)
	local line = band(body, 80, 8)
	local shared = duration(tonumber(snapshot.values.stockRegen or snapshot.defaults.stockRegen) or 900)
	local own = duration(tonumber(snapshot.values.operatorCooldown or snapshot.defaults.operatorCooldown) or 90)
	local refill = timeControl(line, d, heli and "heliInterval" or "StockDelay", 0, "Général · " .. shared)
	local personal = timeControl(line, d, heli and "heliPersonal" or "PersonalCooldown", heli and 0 or -1,
		heli and "Aucun" or "Par défaut · " .. own)
	line.PerformLayout = function(_, w)
		local width = math.floor((w - S(25)) * .5)
		refill:SetPos(0, S(31)) refill:SetSize(width, S(43))
		personal:SetPos(w - width, S(31)) personal:SetSize(width, S(43))
	end
	line.Paint = function(_, w)
		caption("Réapprovisionnement", S(3), S(14), 21)
		caption("Délai personnel", w * .5 + S(15), S(14), 21)
	end
end

local titles = {
	acCooldown = "Délai par défaut du Gunship par camp (s)", Cooldown = "Délai par camp (s)",
	GlobalCooldown = "Délai pour tous les camps (s)", StockMax = "Capacité commune aux quatre camps",
	stockRegen = "Réapprovisionnement d’une unité (s)", heliGlobal = "Délai pour tous les camps (s)",
	Color = "Couleur du code", vehicleStock = "Capacité des véhicules", materialStock = "Capacité du matériel",
	offensiveStock = "Capacité des frappes", satEnabled = "Autoriser les appuis aériens",
}
local function fieldRow(body, d, field)
	local key = field.key
	local title = titles[key] or field.title or field.label
	local wide = field.text ~= nil
	local row = band(body, wide and 80 or 52)
	local control, reload
	local reset = button(row, "Défaut", function()
		change(d, key, false)
		syncing = true
		reload()
		syncing = false
	end)
	if field.toggle or field.grade then
		local choice = styleChoice(U.Choice(row))
		local function text(v)
			if field.grade then return P.Grades[v] and P.Grades[v][2] or "Sélectionner" end
			return v == 1 and "Oui" or "Non"
		end
		if field.grade then
			for i, grade in ipairs(P.Grades) do choice:AddChoice(grade[2], i) end
		else
			choice:AddChoice("Oui", 1) choice:AddChoice("Non", 0)
		end
		choice.OnSelect = function(_, _, _, nextValue) change(d, key, nextValue) end
		reload = function() choice:SetValue(text(value(d, key))) end
		control = choice
	else
		local hint = wide and "" or (field.min .. " à " .. field.max)
		if key == "Color" then hint = "RRGGBB" end
		local input = entry(row, hint)
		input.OnChange = function(p) change(d, key, p:GetText()) end
		reload = function()
			local v = tostring(value(d, key) or "")
			if key == "Color" then v = v:gsub("^#", "") end
			put(input, v)
		end
		control = input
	end
	frame.PPFields[key] = control
	syncControl(reload)
	local tip = wide and ("Maximum de " .. field.text .. " octets") or ("De " .. field.min .. " à " .. field.max)
	control:SetTooltip(title .. " · " .. tip)
	row.PerformLayout = function(_, w, h)
		local x = wide and 0 or math.floor(w * .58)
		local extra = key == "Color" and S(56) or 0
		control:SetPos(x + extra, h - S(45))
		control:SetSize(w - x - extra - S(102), S(41))
		reset:SetPos(w - S(94), h - S(45))
		reset:SetSize(S(94), S(41))
	end
	row.Paint = function(_, w, h)
		caption(title, S(3), wide and S(15) or h / 2, 20)
	end
	if key == "Color" then
		local swatch = U.Button(row, "", function()
			local picker = G.Frame("Couleur du code", 520, 525, {opaque = true})
			local mixer = U.Create("DColorMixer", picker)
			mixer:Dock(FILL) mixer:SetAlphaBar(false)
			local raw = control:GetText():gsub("^#", "")
			if raw:match("^%x%x%x%x%x%x$") then mixer:SetColor(Color(tonumber(raw:sub(1,2),16), tonumber(raw:sub(3,4),16), tonumber(raw:sub(5),16))) end
			local ok = button(picker, "Choisir cette couleur", function()
				if IsValid(control) then
					local c = mixer:GetColor()
					local hex = string.format("%02X%02X%02X", c.r, c.g, c.b)
					control:SetText(hex)
					change(d, key, hex)
				end
				picker:Close()
			end, "primary")
			ok:Dock(BOTTOM)
		end)
		swatch:SetPos(0, S(35)) swatch:SetSize(S(46), S(41))
		swatch:SetTooltip("Choisir une couleur")
		local last, ink
		swatch.Paint = function(_, w, h)
			local raw = control:GetText():gsub("^#", "")
			if last ~= raw then
				last = raw
				ink = raw:match("^%x%x%x%x%x%x$") and Color(tonumber(raw:sub(1,2),16), tonumber(raw:sub(3,4),16), tonumber(raw:sub(5),16)) or G.Muted
			end
			draw.RoundedBox(S(5), 1, 1, w - 2, h - 2, ink)
		end
	end
end


local accessEditor = include("pp/arsenal/modules/armory/cl_armory_forms.lua")(U, P.RuleEditor, {
	Button = function(parent, title, icon, run, _, kind) return action(parent, title, icon or "tablet_admin_lock", run, kind) end,
	Choice = function(parent) return styleChoice(U.Choice(parent, "Sélectionner")) end,
})

local function accessPage(parent, d)
	local rule, allow, deny, hint
	local function describe()
		hint:SetText(rule.allow == nil and "Les autorisations d’origine s’appliquent." or "La liste personnalisée remplace les autorisations d’origine.")
		if rule.allow == nil then allow:SetText("Configurer la liste blanche") end
	end
	local function apply()
		if syncing or d ~= current then return end
		if P.Same(rule, snapshot.rules[d.key] or blank) and not (operation and operation.key == d.key and operation.saved.policy ~= nil) then d.policy = nil
		else d.policy = next(rule) and table.Copy(rule) or false end
		describe()
		modified(d)
	end
	local left = U.FormSection(parent, "Liste blanche")
	hint = U.Label(left, "", "caption", "secondary")
	allow = accessEditor.Access(left, nil, false, function(v)
		if not syncing then rule.allow = v apply() end
	end)
	accessEditor.Button(left, "Reprendre les autorisations d’origine", function()
		syncing = true
		allow:SetAccessRule(nil)
		syncing = false
		rule.allow = nil
		apply()
	end)
	local right = U.FormSection(parent, "Liste noire", "Les exclusions sont prioritaires. Choisissez un grade uniquement pour les affectations qui en ont.")
	deny = accessEditor.Access(right, {}, true, function(v)
		if not syncing then rule.deny = #v > 0 and v or nil apply() end
	end)
	local reset = button(parent, "Rétablir tous les accès d’origine", function()
		syncing = true
		allow:SetAccessRule(nil)
		deny:SetAccessRule({})
		syncing = false
		rule = {}
		apply()
	end)
	reset:Dock(TOP)
	syncControl(function()
		local raw = d.policy
		if raw == nil then raw = snapshot.rules[d.key] end
		rule = table.Copy(raw or blank)
		allow:SetAccessRule(rule.allow)
		deny:SetAccessRule(rule.deny or {})
		describe()
	end)
end

local function groupFields(parent, d, record, match)
	local previous
	for _, field in ipairs(record.fields) do
		if not match(field) then continue end
		if field.section and field.section ~= previous and field.section ~= "Réserves" then
			U.Label(parent, field.section, "medium", "text"):DockMargin(0, S(8), 0, S(8))
		end
		previous = field.section
		fieldRow(parent, d, field)
	end
end

local function stockPage(parent, d, r)
	quantityGrid(parent, d, r)
	local toggle
	local function text() return d.advanced and "Masquer les délais avancés" or "Délais avancés" end
	local body
	toggle = button(parent, text(), function()
		d.advanced = not d.advanced
		body:SetVisible(d.advanced)
		toggle:SetText(text())
		parent:InvalidateLayout(true)
		if d.advanced and IsValid(frame.PPBody) then
			frame.PPBody:ScrollToChild(body)
		end
	end)
	toggle:Dock(TOP)
	toggle:DockMargin(0, 0, S(6), S(10))
	body = U.FormSection(parent)
	groupFields(body, d, r, function(f)
		return f.key == "StockMax" or f.key == "Cooldown" or f.key == "GlobalCooldown"
			or f.key == "heliCooldown" or f.key == "heliGlobal"
	end)
	body:SetVisible(d.advanced == true)
	U.Label(parent, "Disponible à 0, le stock remonte au prochain arrivage. Capacité à 0, la rupture est maintenue.", "caption", "secondary")
end

local function removeAction(parent, d, record)
	if record.new or record.section ~= "code" and (record.section ~= "item" or record.row.type ~= "OFFENSIVE") then return end
	local code = record.section == "code"
	local key = d.key
	local function submit(mode)
		if not IsValid(frame) or current ~= d or not byKey[key] then return end
		update({kind = code and "code" or "catalog", action = mode, id = record.id})
	end
	if record.disabled then
		local restore = button(parent, code and "Rétablir le code" or "Rétablir cet appui", function() submit("restore") end, "primary")
		restore:Dock(TOP)
		return
	end
	local title = code and "Supprimer le code" or "Supprimer cet appui"
	local remove = button(parent, title, function()
		local latest = byKey[key]
		if not latest or current ~= d then return end
		local message = "Retirer « " .. latest.label .. " » de la tablette ?"
		if code then message = message .. " Si ce code est actif, le statut de repos prendra le relais." end
		if record.row.custom or record.row.source then message = message .. " Cette suppression est définitive." end
		U.ConfirmOverlay(frame, title, message, "Confirmer", function()
			if current == d and byKey[key] == latest then
				update({kind = code and "code" or "catalog", action = "remove", id = latest.id})
			end
		end, "danger")
	end, "danger")
	remove:Dock(TOP)
	remove:DockMargin(0, S(12), S(5), 0)
end

local function parameters(parent, d, record)
	if record.new and record.section == "item" then
		local options = {}
		for _, preset in ipairs(snapshot.presets or {}) do
			options[#options + 1] = {preset.id, preset.name .. " · " .. P.CatalogTypes[preset.profile]}
		end
		U.Label(parent, "Type de frappe", "caption")
		selectChoice(parent, options, record.row.source, function(id)
			selectedItem = "new:" .. id
			show(selectedPage)
		end)
	end
	groupFields(parent, d, record, function(f)
		if record.group == 2 then return f.key == "heliEnabled" or f.key == "heliGrade" end
		return f.section ~= "Réserves"
	end)
	removeAction(parent, d, record)
end

local function savePosition()
	if current and IsValid(frame.PPBody) then
		current.scroll[current.tab] = frame.PPBody:GetVBar():GetScroll()
	end
end

local function form(d, record, parent)
	savePosition()
	current = d
	frame.PPFields, frame.PPAmounts, frame.PPSync, frame.PPUpdateStocks = {}, {}, {}, nil
	local prior = frame.PPBody
	if IsValid(prior) then prior:SetVisible(false) prior:Remove() end
	local body = U.Scroll(parent)
	frame.PPBody = body
	body:Dock(FILL)
	body:DockMargin(0, S(13), 0, 0)
	body:GetCanvas():DockPadding(0, 0, S(8), S(12))
	if record.disabled then
		U.Label(body, "Cette entrée est retirée de la tablette.", "body")
		removeAction(body, d, record)
	elseif d.tab == "access" then
		accessPage(body, d)
	elseif d.tab == "stocks" then
		stockPage(body, d, record)
	else
		parameters(body, d, record)
	end
	local offset = d.scroll[d.tab] or 0
	if offset > 0 then U.RestoreScroll(body, offset) end
	setStatus()
end

local function shortLabel(s, font, room)
	surface.SetFont(font)
	if surface.GetTextSize(s) <= room then return s end
	local right, left = utf8.len(s) or 0, 0
	while left < right do
		local middle = math.ceil((left + right) * .5)
		local part = utf8.sub(s, 1, middle) .. "…"
		if surface.GetTextSize(part) <= room then left = middle else right = middle - 1 end
	end
	return utf8.sub(s, 1, left) .. "…"
end

local function mountSheet(page, record)
	local parent = page.detail
	local d = document(record)
	frame.PPDisabled = record.disabled
	local header = band(parent, 53, 6)
	header.Paint = function(p, w, h)
		local r = byKey[d.key]
		if not r then return end
		U.DrawIcon(r.icon, S(4), S(7), S(36), G.Text)
		if p.title ~= r.label or p.room ~= w then
			p.title, p.room = r.label, w
			p.short = shortLabel(r.label, U.GraphiteFont(32, 700), w - S(60))
			p:SetTooltip(r.label)
		end
		draw.SimpleText(p.short, U.GraphiteFont(32, 700), S(53), h / 2, G.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	local tabs = {}
	if not record.disabled and (record.section == "item" or record.section == "reinforcements") then
		tabs[#tabs + 1] = {"stocks", "Stocks et délais"}
	end
	tabs[#tabs + 1] = {"params", record.disabled and "Rétablir" or "Paramètres"}
	if not record.disabled then tabs[#tabs + 1] = {"access", "Accès"} end
	if not d.tab or record.disabled then d.tab = record.new and "params" or tabs[1][1] end
	local bar = band(parent, 45, 0)
	bar.Paint = function(_, w, h) U.Divider(0, h - 1, w, 90) end
	local buttons = {}
	for i, info in ipairs(tabs) do
		local key, label = info[1], info[2]
		local b = U.Button(bar, label, function()
			if d.tab == key then return end
			savePosition()
			d.tab = key
			frame.PPBody:SetVisible(false)
			frame.PPBody:Remove()
			frame.PPBody = nil
			form(d, byKey[d.key], parent)
		end)
		buttons[i] = b
		b.Paint = function(p, w, h)
			local active = d.tab == key
			caption(label, w / 2, h / 2, 22, active and G.Text or p:IsHovered() and G.Silver or G.Muted, TEXT_ALIGN_CENTER)
			if active then
				surface.SetDrawColor(G.Silver)
				surface.DrawRect(S(4), h - S(3), w - S(8), S(3))
			end
		end
	end
	bar.PerformLayout = function(_, w, h)
		local width = math.min(S(225), math.floor(w / #buttons))
		for i, b in ipairs(buttons) do b:SetPos((i - 1) * width, 0) b:SetSize(width, h) end
	end
	form(d, record, parent)
end


local function pageRecords(i)
	if i == 1 then return records.items end
	if i == 4 then return records.codes end
	if i == 5 then return records.services end
end

local function selection(i)
	if i == 1 then
		local first = records.items[1]
		local id = selectedItem and byKey[selectedItem]
		return id or first
	end
	if i == 2 then return byKey.reinforcements end
	if i == 3 then return records.gunship end
	if i == 4 then return byKey[selectedCode] or records.codes[1] or byKey["new:code"] end
	return byKey[service]
end

local function selectRecord(page, key)
	if page.index == 1 then selectedItem = key
	elseif page.index == 4 then selectedCode = key
	elseif page.index == 5 then service = key end
	show(page.index)
end

local function filter(page, reset)
	local query = page.search and U.SearchKey(string.Trim(page.search:GetValue())) or ""
	local found
	for _, r in ipairs(pageRecords(page.index)) do
		local b = page.buttons[r.key]
		local visible = (not page.filter or page.filter == r.row.type)
			and (query == "" or b.search:find(query, 1, true) ~= nil)
		if visible and not found then found = r end
		b:SetVisible(visible)
	end
	page.first = found
	page.empty:SetVisible(not found)
	page.list:GetCanvas():InvalidateLayout(true)
	page.list:InvalidateLayout(true)
	if reset then page.list:GetVBar():SetScroll(0) end
end

local function fillList(page)
	if not page.list then return end
	local active = {}
	local scroll = page.list:GetVBar():GetScroll()
	for index, r in ipairs(pageRecords(page.index)) do
		local key = r.key
		local b = page.buttons[key]
		if not IsValid(b) then
			b = U.Button(page.list, "", function() selectRecord(page, key) end)
			b:Dock(TOP)
			b:DockMargin(0, 0, S(5), S(5))
			b:SetTall(S(58))
			b.Paint = function(p, w, h)
				local item = byKey[key]
				if not item then return end
				local active = current and current.key == key
				if active or p:IsHovered() then G.Row(0, 0, w, h, active and .76 or .28) end
				if p.width ~= w or p.label ~= item.label then
					p.width, p.label = w, item.label
					p.short = shortLabel(item.label, U.GraphiteFont(21, 650), w - S(82))
				end
				local tint = item.disabled and G.Muted or G.Text
				U.DrawIcon(item.icon, S(13), (h - S(27)) / 2, S(27), tint)
				caption(p.short, S(53), h / 2, 21, tint)
				if item.disabled then U.DrawIcon("tablet_admin_remove", w - S(25), (h - S(15)) / 2, S(15), G.Danger)
				elseif changed(drafts[key]) then caption("•", w - S(22), h / 2, 26, G.Amber) end
			end
			page.buttons[key] = b
		end
		b:SetZPos(index)
		b:SetText(r.label)
		b:SetTooltip(r.label .. (r.disabled and " · Retiré" or ""))
		b.search = U.SearchKey(r.label .. " " .. tostring(r.id or ""))
		active[key] = true
	end
	for key, b in pairs(page.buttons) do
		if not active[key] then b:Remove() page.buttons[key] = nil end
	end
	filter(page, false)
	if scroll > 0 then U.RestoreScroll(page.list, scroll) end
end

local function sideBar(page)
	local parent = page.left
	local index = page.index
	if index ~= 5 then
		local hint = index == 1 and "Rechercher un appui" or "Rechercher un code"
		local bar = band(parent, 48, 12)
		bar.Paint = function(_, w, h)
			G.Row(0, 0, w, h, 0)
			U.DrawIcon("search", S(12), (h - S(21)) / 2, S(21), G.Muted)
		end
		local search = entry(bar, hint)
		page.search = search
		search:Dock(FILL)
		search:DockMargin(S(40), 0, 0, 0)
		search.OnChange = function() filter(page, true) end
		search.OnEnter = function() if page.first then selectRecord(page, page.first.key) end end
		local add = button(parent, index == 1 and "+  Nouvelle frappe" or "+  Nouveau code", function()
			if index == 4 then selectRecord(page, "new:code") return end
			local r = byKey[selectedItem]
			local source = r and r.row and (r.row.source or r.id)
			if not byKey["new:" .. tostring(source)] then source = snapshot.presets[1] and snapshot.presets[1].id end
			if source then selectRecord(page, "new:" .. source) end
		end)
		add:Dock(BOTTOM)
		add:SetTall(S(48))
		add:DockMargin(0, S(10), 0, 0)
	end
	if index == 1 then
		local bar = band(parent, 43, 13)
		local options = {{"Tous"}, {"Frappes", "OFFENSIVE"}, {"Véhicules", "VEHICLE"}, {"Matériel", "MATERIAL"}}
		local buttons = {}
		for i, info in ipairs(options) do
			local label, kind = info[1], info[2]
			local b = U.Button(bar, label, function()
				page.filter = kind
				filter(page, true)
				if page.first and (not current or not page.buttons[current.key] or not page.buttons[current.key]:IsVisible()) then
					selectRecord(page, page.first.key)
				end
			end)
			buttons[i] = b
			b.Paint = function(p, w, h)
				G.Row(0, 0, w, h, page.filter == kind and .72 or p:IsHovered() and .26 or 0)
				caption(label, w / 2, h / 2, w < S(90) and 16 or 18, G.Text, TEXT_ALIGN_CENTER)
			end
		end
		bar.PerformLayout = function(_, w, h)
			for i, b in ipairs(buttons) do
				local x = math.floor(w * (i - 1) / 4)
				b:SetPos(x, 0)
				b:SetSize(math.floor(w * i / 4) - x - S(2), h)
			end
		end
	elseif index == 5 then
		U.Label(parent, "Réglages communs", "medium", "text"):DockMargin(S(8), S(10), 0, S(14))
	end
	page.buttons = {}
	page.list = U.Scroll(parent)
	page.list:Dock(FILL)
	page.empty = U.Label(page.list, "Aucun résultat", "body", "secondary")
	fillList(page)
end

local function createPage(index)
	local root = frame.PPTabs.PPPages[index]
	local page = {index = index, root = root}
	pages[index] = page
	if pageRecords(index) then
		local left = U.Canvas(root)
		left:Dock(LEFT)
		left:DockMargin(0, 0, S(12), 0)
		left:DockPadding(S(15), S(15), S(15), S(15))
		left:SetWide(math.min(S(495), math.max(S(360), math.floor(frame:GetWide() * .30))))
		left.Paint = glass
		page.left = left
		sideBar(page)
	end
	local detail = U.Canvas(root)
	detail:Dock(FILL)
	detail:DockPadding(S(24), S(15), S(18), S(12))
	detail.Paint = glass
	page.detail = detail
	return page
end

setStatus = function(message)
	if not IsValid(frame) then return end
	local busy = pendingUntil > 0 or requestUntil ~= nil
	local dirty = changed(current)
	if not snapshot.ready then message = message or "Configuration indisponible." end
	local label = message or (busy and "Vérification en cours…" or dirty and "Modifications en attente" or "Réglages à jour")
	if status:GetText() ~= label then status:SetText(label) end
	status:SetTooltip(label)
	frame.PPSave:SetEnabled(not busy and snapshot.ready and dirty == true and not byKey[current.key].disabled)
	frame.PPDiscard:SetEnabled(not busy and dirty == true)
end

show = function(index, force)
	local page = pages[index] or createPage(index)
	local record = selection(index)
	if current and record and record.key == current.key and selectedPage == index and not force then return end
	savePosition()
	if pages[selectedPage] then pages[selectedPage].detail:Clear() end
	frame.PPBody, frame.PPUpdateStocks = nil, nil
	frame.PPSync = {}
	current, selectedPage = nil, index
	if not record then
		U.Empty(page.detail, "Aucune entrée disponible.")
		setStatus()
		return
	end
	if index == 1 then selectedItem = record.key end
	if index == 4 then selectedCode = record.key end
	mountSheet(page, record)
end

discard = function()
	if not current or pendingUntil > 0 or requestUntil then return end
	local key = current.key
	local d = current
	drafts[key] = nil
	if byKey[key].new then
		if selectedPage == 1 then selectedItem = nil else selectedCode = nil end
	else
		drafts[key] = {key = key, edits = {}, amounts = {}, scroll = d.scroll, tab = d.tab, advanced = d.advanced}
	end
	show(selectedPage, true)
end

local function receipt(data)
	local sent = operation
	operation = nil
	if not sent or not data.accepted then return end
	local d = drafts[sent.key]
	if not d then return end
	local op = sent.op
	if op.action == "remove" or op.action == "restore" then
		drafts[sent.key] = nil
		return current == d
	end
	for key, previous in pairs(sent.saved.edits) do
		if d.edits[key] == previous then d.edits[key] = nil end
	end
	if not data.stockConflict then
		for camp, previous in pairs(sent.saved.amounts) do
			if d.amounts[camp] == previous then d.amounts[camp] = nil end
		end
	end
	if P.Same(sent.saved.policy, d.policy) then d.policy = nil end
	if op.action == "add" and data.selected then
		local key = op.section .. ":" .. data.selected
		drafts[sent.key] = nil
		drafts[key], d.key = d, key
		if selectedItem == sent.key then selectedItem = key end
		if selectedCode == sent.key then selectedCode = key end
		return current == d
	end
end

render = function(data)
	snapshot = data
	catalogue()
	if IsValid(frame) then
		local remount = receipt(data)
		for _, page in pairs(pages) do fillList(page) end
		local r = current and byKey[current.key]
		if remount or not r or frame.PPDisabled ~= r.disabled then
			show(selectedPage, true)
		else
			syncing = true
			for _, fn in ipairs(frame.PPSync) do fn() end
			syncing = false
		end
		setStatus(data.message)
		return
	end
	drafts, pages, current = {}, {}, nil
	if selectedItem and selectedItem:StartWith("new:") then selectedItem = nil end
	if selectedCode == "new:code" then selectedCode = nil end
	frame = G.Frame("Configuration de la tablette", 1760, 1010)
	local removed = frame.OnRemove
	frame.OnRemove = function(self)
		if self == frame then
			requestUntil, pendingUntil, operation, awaited = nil, 0, nil, nil
			drafts, pages, current = {}, {}, nil
		end
		if removed then removed(self) end
	end
	local footer = U.Canvas(frame)
	footer:Dock(BOTTOM)
	footer:SetTall(S(64))
	footer:DockMargin(0, S(12), 0, 0)
	footer.Paint = function(_, w) U.Divider(0, 0, w, 94) end
	local confirm = button(footer, "Enregistrer", save, "primary")
	local cancel = button(footer, "Annuler", discard)
	local reread = button(footer, "Actualiser", request)
	frame.PPSave, frame.PPDiscard = confirm, cancel
	status = U.Label(footer, "", "caption", "secondary")
	status:Dock(NODOCK)
	status:SetAutoStretchVertical(false)
	status:SetContentAlignment(4)
	footer.PerformLayout = function(_, w, h)
		local width = math.min(S(194), math.floor(w * .19))
		confirm:SetPos(w - width, S(14)) confirm:SetSize(width, h - S(14))
		cancel:SetPos(w - 2 * width - S(12), S(14)) cancel:SetSize(width, h - S(14))
		reread:SetPos(0, S(14)) reread:SetSize(S(132), h - S(14))
		status:SetPos(S(151), S(10)) status:SetSize(math.max(1, w - 2 * width - S(178)), h - S(10))
	end
	local entries = {}
	for i, name in ipairs(sections) do entries[i] = {id = i, label = name, icon = glyphs[i]} end
	local tabs = (U.PauseTabs or U.Tabs)(frame, entries)
	frame.PPTabs = tabs
	local selectTab = tabs.Select
	function tabs:Select(index)
		if not self.PPPages[index] then return end
		selectTab(self, index)
		show(index)
	end
	tabs:Select(selectedPage)
	local previousThink = frame.Think
	frame.Think = function(self)
		if previousThink then previousThink(self) end
		if not IsValid(self) or suspended() then return end
		if requestUntil and requestUntil < RealTime() or pendingUntil > 0 and pendingUntil < RealTime() then
			requestUntil, pendingUntil, operation, awaited, previousPermit = nil, 0, nil, nil, nil
			setStatus("Réponse indisponible. Actualisez pour vérifier les réglages.")
		end
	end
end


net.Receive(P.Data, function(bits)
	if suspended() then return end
	if not IsValid(frame) and (not requestUntil or requestUntil <= RealTime()) then return end
	if bits < 32 or not awaited or net.ReadUInt(16) ~= awaited then return end
	local length = net.ReadUInt(16)
	if length == 0 and bits == 32 then invalidate() return end
	if length < 1 or length > P.MaxSnapshotBytes or bits ~= 32 + length * 8 then return end
	local raw = net.ReadData(length)
	local json = isstring(raw) and util.Decompress(raw, P.MaxRawSnapshot)
	local data = isstring(json) and util.JSONToTable(json, false, true)
	if not istable(data) or not istable(data.defaults) or not istable(data.values)
		or not istable(data.rules) or not istable(data.catalog) or not istable(data.codes) then return end
	if snapshot and IsValid(frame) and data.revision < snapshot.revision then return end
	requestUntil, pendingUntil, awaited = nil, 0, nil
	local caps = capabilities()
	previousPermit = caps and caps.settings and caps or nil
	render(data)
end)

return true

