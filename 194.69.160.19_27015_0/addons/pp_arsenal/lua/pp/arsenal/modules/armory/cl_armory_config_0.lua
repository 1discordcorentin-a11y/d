-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/cl_armory_config.lua
return function(context, style)
	local M, UI = context.Catalogue, PP.UI.Modern or PP.UI
	local F = include("pp/arsenal/modules/armory/cl_armory_forms.lua")(UI, M, style)
	local frame, host, armory, pending, nextRequest, redrawActive, authorized
	local selected = {}
	local serial = 0

	local function transmit(ent, revision, data, receive)
		if not authorized or authorized() ~= true then return false end
		local now = RealTime()
		if (nextRequest or 0) > now or pending and pending.expires > now or not IsValid(ent) then return false end
		local raw = data and util.TableToJSON(data)
		if data and (not raw or #raw > M.MaxBytes) then return false end
		nextRequest = now + 0.85
		serial = serial % 65535 + 1
		pending = {entity = ent, serial = serial, expires = now + 16, receive = receive}
		net.Start(M.Request)
		net.WriteEntity(ent)
		net.WriteUInt(serial, 16)
		net.WriteBool(raw ~= nil)
		if raw then
			net.WriteUInt(revision, 32)
			net.WriteString(raw)
		end
		net.SendToServer()
		return true
	end

	local function modelPicker(entry)
		local models = {}
		for _, model in pairs(context.Defaults.previews) do models[model] = model end
		for _, entries in pairs(context.CONFIG.Items) do
			for _, item in ipairs(entries) do
				local model = item.preview_model
				if model then models[model] = model end
			end
		end
		local current = string.Trim(entry:GetText())
		if current ~= "" then models[current] = current end
		F.Pick("Modèles de l’armurerie", F.Rows(models), function(model) entry:SetText(model) end)
	end

	local function find(rows, id)
		for _, item in ipairs(rows or {}) do if item.class == id then return item end end
	end

	local function editor(ent, revision, data, message, offset)
		local compiled = M.Compile(context.Defaults, data, false)
		if not compiled or not IsValid(host) then return end
		if IsValid(frame) then frame:Remove() end
		frame = UI.Canvas(host)
		frame:Dock(FILL)
		local editorPanel = frame
		local footer = UI.Canvas(frame)
		footer:Dock(BOTTOM)
		footer:SetZPos(2)
		footer:SetTall(UI.Scale(48))
		local save = style.Button(footer, "Enregistrer", "save", nil, nil, "primary")
		save:Dock(RIGHT)
		save:SetWide(UI.Scale(158))
		local status = UI.Label(frame, message or "", "caption", "secondary")
		status:Dock(BOTTOM)
		status:SetZPos(3)
		local scroll = UI.Scroll(frame)
		scroll:Dock(FILL)
		scroll:SetZPos(4)
		local collect, fields, submit, saved, accessButton
		local viewVersion = 0

		local function draft()
			local values, text = {}, {}
			for key, get in pairs(collect) do values[key] = get() end
			for index, entry in ipairs(fields) do text[index] = entry:GetText() end
			return {values = values, text = text}
		end

		local function request(changes)
			local sentFrom, sentDraft = viewVersion, table.Copy(draft())
			return transmit(ent, revision, changes, function(nextRevision, nextData, reply)
				if not IsValid(editorPanel) or editorPanel ~= frame or nextRevision < revision then return end
				if not nextData or nextRevision == revision and M.Equal(nextData, data) then
					status:SetText(reply)
				elseif sentFrom == viewVersion and M.Equal(sentDraft, draft()) then
					if changes then
						data, revision = nextData, nextRevision
						compiled = M.Compile(context.Defaults, data, false)
						status:SetText(reply)
						if saved then saved(changes.edits) end
						if changes.edits.access ~= nil and IsValid(accessButton) then
							accessButton:SetAccessRule(changes.edits.access)
						end
					else
						editor(ent, nextRevision, nextData, reply, scroll:GetVBar():GetScroll())
					end
				else
					status:SetText("La configuration a changé. Rechargez-la avant d’enregistrer.")
				end
			end)
		end

		local reload = style.Button(footer, "Recharger", nil, function() request() end)
		reload:Dock(RIGHT)
		reload:SetWide(UI.Scale(120))
		reload:DockMargin(0, 0, UI.Scale(8), 0)

		local function send(changes)
			if not IsValid(editorPanel) or editorPanel ~= frame then return end
			if request(changes) then
				status:SetText("Enregistrement en cours…")
			else
				status:SetText("Attendez un instant ou réduisez la taille de la configuration.")
			end
		end

		local function field(key, label, initial, kind, reported)
			local entry = F.Field(scroll, label, initial, kind == "model" and modelPicker or nil)
			fields[#fields + 1] = entry
			if not key then return entry end
			collect[key] = function()
				local value = string.Trim(entry:GetText())
				if kind == "int" then
					local number = tonumber(value)
					if not number or number % 1 ~= 0 then return nil, label end
					return number
				end
				if kind == "model" and value == "" and reported then return false end
				if kind == "image" then
					if value == "" then return false end
					local image = M.IconPath(value)
					if not image then return nil, label end
					return image
				end
				if value == "" then return nil, label end
				return value
			end
			return entry
		end

		local function access(key, current, blacklist)
			local changed = current
			accessButton = F.Access(scroll, current, blacklist, function(value) changed = value end)
			collect[key] = function() return changed end
		end

		local function read()
			local values = {}
			for key, fn in pairs(collect) do
				local value, errorLabel = fn()
				if errorLabel then status:SetText("Vérifiez le champ « " .. errorLabel .. " ».") return end
				values[key] = value
			end
			return values
		end

		local function items()
			local category, class = selected.category, selected.class
			local item = find(compiled.items[category], class)
			if not item then
				UI.Empty(scroll, "Sélectionnez une entrée dans la liste.")
				return
			end
			local heading = UI.Label(scroll, item.name, "body", "text")
			local current = {
				name = item.name, price = item.price or 0, access = item.access or false, icon = item.icon or false,
				riot = math.min(100, item.riot or 0), deployable = math.min(100, item.deployable or 0),
				heavy = math.min(100, item.heavy or 0), preview_model = item.preview_model,
			}
			if current.preview_model == nil then current.preview_model = compiled.previews[class] or false end
			field("name", "Nom affiché", current.name)
			field("price", "Prix de déblocage", current.price, "int")
			access("access", current.access)
			local original = find(context.Defaults.items[category], class)
			if original then
				F.Button(scroll, "Rétablir les accès d’origine", function()
					local view = viewVersion
					UI.ConfirmOverlay(frame, "Rétablir les accès de " .. current.name,
						"Seuls les droits de cet article seront rétablis. Le prix et les autres réglages seront conservés.",
						"Rétablir", function()
							if view ~= viewVersion or not IsValid(editorPanel) then return end
							send({category = category, class = class, edits = {access = original.access or false}})
						end)
				end)
			end
			field("icon", "Icône de liste · PNG/JPG monté ou Imgur, vide pour le choix automatique",
				current.icon or "", "image")
			field("preview_model", "Aperçu 3D · vide pour le modèle automatique",
				current.preview_model or "", "model", true)
			if item.equipment_type ~= "entity" then
				UI.Label(scroll, "Dégâts traversant les boucliers · de 0 à 100 %", "caption", "secondary")
				field("riot", "Anti-émeute (%)", current.riot, "int")
				field("deployable", "Déployable (%)", current.deployable, "int")
				field("heavy", "Lourd (%)", current.heavy, "int")
			end
			saved = function(edits)
				for key, value in pairs(edits) do current[key] = value end
				heading:SetText(current.name)
			end
			submit = function(values)
				for _, key in ipairs({"riot", "deployable", "heavy"}) do
					if values[key] and (values[key] < 0 or values[key] > 100) then
						status:SetText("Choisissez un pourcentage entre 0 et 100.")
						return
					end
				end
				local edits = M.ApplyRow(nil, current, values)
				if not edits then status:SetText("Aucune modification.") return end
				if edits.access == nil then return send({category = category, class = class, edits = edits}) end
				local view, submitted = viewVersion, table.Copy(draft())
				UI.ConfirmOverlay(frame, "Modifier les accès de " .. current.name,
					"Confirmer les nouvelles autorisations pour cet article et cette catégorie uniquement ?",
					"Enregistrer", function()
						if view ~= viewVersion or not IsValid(editorPanel) or not M.Equal(submitted, draft()) then return end
						send({category = category, class = class, edits = edits})
					end)
			end
		end

		redrawActive = function()
			if not IsValid(editorPanel) or editorPanel ~= frame then return end
			local positionBefore = offset or scroll:GetVBar():GetScroll()
			offset = nil
			local canvas = scroll:GetCanvas()
			local outgoing = {}
			for _, child in ipairs(canvas:GetChildren()) do outgoing[child] = true end
			viewVersion = viewVersion + 1
			collect, fields, submit, saved = {}, {}, nil, nil
			items()
			local position = 0
			for _, child in ipairs(canvas:GetChildren()) do
				if not outgoing[child] then
					position = position + 1
					child:SetZPos(position)
				end
			end
			for child in pairs(outgoing) do
				if IsValid(child) then
					child:SetVisible(false)
					child:Dock(NODOCK)
					child:Remove()
				end
			end
			canvas:InvalidateLayout(true)
			save:SetEnabled(submit ~= nil)
			UI.RestoreScroll(scroll, positionBefore)
		end
		save.DoClick = function()
			if not submit then return end
			local values = read()
			if not values then return end
			submit(values)
		end
		redrawActive()
	end

	net.Receive(M.Response, function()
		local ent, id = net.ReadEntity(), net.ReadUInt(16)
		local revision, message, raw = net.ReadUInt(32), net.ReadString(), net.ReadString()
		local request = pending
		if not request or request.serial ~= id or request.entity ~= ent or not IsValid(ent) then return end
		pending = nil
		if armory ~= ent or not IsValid(host) then return end
		local data = raw ~= "" and util.JSONToTable(raw, false, true)
		request.receive(revision, data, message)
	end)

	return {
		Open = function(parent, ent, revision, data, canSubmit)
			host, armory, authorized = parent, ent, canSubmit
			editor(ent, revision, data)
		end,
		Close = function()
			if IsValid(frame) then frame:Remove() end
			frame, host, armory, pending, redrawActive, authorized = nil, nil, nil, nil, nil, nil
		end,
		Focus = function(category, class)
			if selected.category == category and selected.class == class then return end
			selected.category, selected.class = category, class
			if redrawActive then redrawActive() end
		end,
	}
end

