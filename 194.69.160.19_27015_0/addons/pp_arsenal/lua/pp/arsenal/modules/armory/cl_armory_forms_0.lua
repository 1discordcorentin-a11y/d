-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/cl_armory_forms.lua
return function(UI, M, style)
	local F = {}

	function F.Button(parent, title, action, kind)
		local button = style.Button(parent, title, nil, action, nil, kind)
		button:Dock(TOP)
		button:SetTall(UI.Scale(40))
		button:DockMargin(0, 0, 0, UI.Scale(6))
		return button
	end

	function F.Field(parent, label, value, action)
		UI.Label(parent, label, "caption", "secondary")
		local row = UI.Canvas(parent)
		row:Dock(TOP)
		row:SetTall(UI.Scale(40))
		row:DockMargin(0, 0, 0, UI.Scale(8))
		local entry = UI.Entry(row)
		entry:Dock(FILL)
		if value ~= nil then entry:SetText(tostring(value)) end
		if action then
			local button = style.Button(row, "Choisir", nil, function() action(entry) end)
			button:Dock(RIGHT)
			button:SetWide(UI.Scale(110))
			button:DockMargin(UI.Scale(6), 0, 0, 0)
		end
		return entry
	end

	function F.Choice(parent, label, entries, value, changed)
		if label then UI.Label(parent, label, "caption", "secondary") end
		local choice = style.Choice(parent)
		choice:Dock(TOP)
		choice:DockMargin(0, 0, 0, UI.Scale(8))
		local selected
		for i, entry in ipairs(entries) do
			choice:AddChoice(entry[1], entry[2])
			if entry[2] == value then selected = i end
		end
		if selected or #entries > 0 then choice:ChooseOptionID(selected or 1) end
		choice.OnSelect = function(_, _, _, nextValue) if changed then changed(nextValue) end end
		return choice
	end

	function F.Pick(title, rows, selectValue)
		local frame = UI.Graphite.Frame(title, 860, 680, {icon = "search", opaque = true})
		local search = UI.Entry(frame, "Rechercher un nom ou un identifiant")
		search:Dock(TOP)
		search:DockMargin(0, 0, 0, UI.Scale(8))
		local hint = UI.Label(frame, "", "caption", "secondary")
		hint:Dock(BOTTOM)
		local list = vgui.Create("DListView", frame)
		list:Dock(FILL)
		list:SetMultiSelect(false)
		list:AddColumn("Nom")
		list:AddColumn("Identifiant")
		local function refresh()
			local term = string.lower(string.Trim(search:GetText()))
			local count = 0
			list:Clear()
			for _, row in ipairs(rows) do
				if term == "" or string.lower(row[1] .. " " .. row[2]):find(term, 1, true) then
					count = count + 1
					if count <= 100 then
						local line = list:AddLine(row[1], row[2])
						line.PPArmoryID = row[2]
						line.PPArmoryLabel = row[1]
					end
				end
			end
			if count == 0 then hint:SetText("Aucun résultat.")
			elseif count > 100 then hint:SetText("Affinez la recherche pour voir d’autres résultats. Double-cliquez pour choisir.")
			else hint:SetText("Double-cliquez sur une ligne pour la choisir.") end
		end
		list.DoDoubleClick = function(_, _, line)
			selectValue(line.PPArmoryID, line.PPArmoryLabel)
			frame:Close()
		end
		search.OnChange = refresh
		refresh()
		if UI.StylePausePanel then UI.StylePausePanel(frame) end
		return frame
	end

	function F.Rows(map)
		local rows = {}
		for id, name in pairs(map) do rows[#rows + 1] = {name, id} end
		table.sort(rows, function(a, b)
			if a[1] == b[1] then return a[2] < b[2] end
			return a[1] < b[1]
		end)
		return rows
	end

	function F.IdentityLists()
		local categories = {
			branches = {}, specs = {}, grades = {}, jobs = {}, temp = {},
			types = {main = "Principal", secondary = "Secondaire", temp = "Temporaire", session = "Session"},
		}
		categories.specs.fonction_medecin = "Fonction médicale"
		for _, job in ipairs(Aden_DC and Aden_DC.JobList or {}) do
			if job.branch_id and job.branch_id ~= "" then categories.branches[job.branch_id] = job.branch_name or job.branch_id end
			local spec = PPChar.Hierarchy.ArmorySpecialization(job)
			if spec ~= "" then
				categories.specs[spec] = job.specialization_name or spec
			end
			if job.id and job.id ~= "" then
				categories.jobs[job.id] = job.name or job.id
				if job.event_temp then categories.temp[job.id] = job.name or job.id end
			end
			if job.branch_kind and job.branch_kind ~= "" and not categories.types[job.branch_kind] then
				categories.types[job.branch_kind] = job.branch_kind
			end
		end
		for _, group in pairs(MRS and MRS.Ranks or {}) do
			for _, grade in ipairs(group.ranks or {}) do
				if grade.pp_id then categories.grades[grade.pp_id] = grade.name or grade.pp_id end
			end
		end
		local hierarchy = PPChar and PPChar.Hierarchy
		if hierarchy then
			for _, ranks in ipairs({hierarchy.FIM, hierarchy.EM}) do
				for _, grade in ipairs(ranks) do categories.grades[grade[3]] = grade[1] end
			end
		end

		return categories
	end

	local function listField(parent, field, values, names)
		local selected = {}
		local options = table.Copy(names)
		for _, id in ipairs(values or {}) do
			options[id] = options[id] or id
			selected[id] = true
		end
		local function summary()
			local n = table.Count(selected)
			return field[2] .. " · " .. (n == 0 and "Aucune sélection" or n)
		end
		local button
		button = F.Button(parent, summary(), function()
			local modal = UI.Graphite.Frame(field[2], 640, 630, {icon = "lock", opaque = true})
			if UI.StylePausePanel then UI.StylePausePanel(modal) end
			local list = UI.Scroll(modal)
			list:Dock(FILL)
			local apply = F.Button(modal, "Valider la sélection", nil, "primary")
			apply:Dock(BOTTOM)
			local boxes = {}
			for _, row in ipairs(F.Rows(options)) do
				local id = row[2]
				local box = UI.CheckRow(list, row[1] .. " [" .. id .. "]")
				box:SetChecked(selected[id] == true)
				boxes[id] = box
			end
			function apply:DoClick()
				if IsValid(button) then
					selected = {}
					for id, box in pairs(boxes) do
						if box:GetChecked() then selected[id] = true end
					end
					button:SetText(summary())
				end
				modal:Close()
			end
		end)

		return function() return M.NormalizeList(selected) end
	end

	local function ruleMode(value, blacklist)
		if blacklist then return "blacklist", table.Copy(value or {}) end
		if not value or value == true or value == "*" or value == "free" or type(value) == "table" and value.free == true then
			return "free", {}
		end
		if type(value) == "table" and value.any then return "any", table.Copy(value.any) end
		if type(value) == "table" and value.all then return "all", table.Copy(value.all) end
		return "single", {value}
	end

	function F.Access(parent, value, blacklist, changed)
		local access = type(value) == "table" and table.Copy(value) or value
		local function description()
			local mode, rules = ruleMode(access, blacklist)
			if mode == "free" then return "Accès libre" end
			if mode == "blacklist" then return "Règles de refus · " .. #rules end
			return "Accès conditionnel · " .. #rules .. (#rules > 1 and " règles" or " règle")
		end
		local trigger
		trigger = F.Button(parent, description(), function()
			local mode, rules = ruleMode(access, blacklist)
			local names = F.IdentityLists()
			local frame = UI.Graphite.Frame(blacklist and "Règles de refus" or "Conditions d’accès", 900, 830, {icon = "lock", opaque = true})
			if UI.StylePausePanel then UI.StylePausePanel(frame) end
			local actions = UI.Canvas(frame)
			actions:Dock(BOTTOM)
			actions:SetTall(UI.Scale(42))
			local confirm = style.Button(actions, "Appliquer au formulaire", nil, nil, nil, "primary")
			confirm:Dock(RIGHT)
			confirm:SetWide(UI.Scale(220))
			local hint = UI.Label(actions, "", "caption", "secondary")
			hint:Dock(FILL)
			local box = UI.Canvas(frame)
			box:Dock(FILL)
			local current, saveCurrent = 1, nil
			local function build()
				box:Clear()
				saveCurrent = nil
				if not blacklist then
					F.Choice(box, "Combinaison des règles", {{"Accès libre", "free"}, {"Une règle", "single"},
						{"Une règle au moins", "any"}, {"Toutes les règles", "all"}}, mode, function(selection)
						if saveCurrent then saveCurrent() end
						mode, current = selection, 1
						if mode ~= "free" and #rules == 0 then rules[1] = {} end
						build()
					end)
				end
				if mode == "free" then return end
				if mode ~= "single" then
					local options = {}
					for index = 1, #rules do options[index] = {"Règle " .. index, index} end
					if #options > 0 then
						F.Choice(box, nil, options, current, function(index)
							if saveCurrent then saveCurrent() end
							current = index
							build()
						end)
						F.Button(box, "Retirer cette règle", function()
							table.remove(rules, current)
							current = math.max(1, math.min(current, #rules))
							build()
						end)
					end
					if #rules < 24 then
						F.Button(box, "Ajouter une règle", function()
							if saveCurrent then saveCurrent() end
							rules[#rules + 1] = {}
							current = #rules
							build()
						end)
					end
				end
				if not rules[current] and rules[current] ~= false then return end
				local original = rules[current]
				local rule = M.NormalizeRule(original)
				local scroll = UI.Scroll(box)
				scroll:Dock(FILL)
				local unrestricted = UI.CheckRow(scroll, "Sans condition · ignorer les listes de cette règle")
				unrestricted:SetChecked(rule == false)
				rule = rule or {}
				local entries = {}
				UI.Label(scroll, "Liste blanche · accès requis", "caption", "secondary")
				for _, field in ipairs(M.RuleFields) do
					if field[1] == "not_branches" then
						UI.Label(scroll, "Liste noire · exclusions", "caption", "secondary")
					end
					entries[field[1]] = listField(scroll, field, rule[field[1]], names[field[3]])
				end
				local k9 = rule.is_k9
				F.Choice(scroll, "Statut K9", {{"Indifférent", "any"}, {"K9", "yes"}, {"Non K9", "no"}},
					k9 == nil and "any" or k9 and "yes" or "no", function(new)
						if new == "any" then k9 = nil else k9 = new == "yes" end
					end)
				local initialReason = type(original) == "table" and original.reason
				local reason = blacklist and F.Field(scroll, "Motif de refus affiché", initialReason or "")
				saveCurrent = function()
					local out = {is_k9 = k9}
					if unrestricted:GetChecked() then out.free = true end
					for key, entry in pairs(entries) do
						local ids = entry()
						if #ids > 0 then out[key] = ids end
					end
					if reason and string.Trim(reason:GetText()) ~= "" then out.reason = string.Trim(reason:GetText()) end
					rules[current] = out
				end
			end
			confirm.DoClick = function()
				if saveCurrent then saveCurrent() end
				if mode == "free" then access = false
				else
					local count = mode == "single" and 1 or #rules
					if count == 0 and not blacklist then hint:SetText("Ajoutez une règle ou choisissez Accès libre.") return end
					for index = 1, count do
						local rule = rules[index]
						if type(rule) == "table" and (not next(rule) or table.Count(rule) == 1 and rule.reason) then
							hint:SetText("Ajoutez une condition à la règle " .. index .. ".")
							return
						end
					end
					if blacklist then access = rules
					elseif mode == "single" then access = rules[1]
					else access = {[mode] = rules} end
				end
				if not IsValid(trigger) then frame:Close() return end
				trigger:SetText(description())
				changed(access)
				frame:Close()
			end
			build()
		end)
		function trigger:SetAccessRule(value)
			access = istable(value) and table.Copy(value) or value
			self:SetText(description())
			changed(access)
		end

		return trigger
	end

	return F
end

