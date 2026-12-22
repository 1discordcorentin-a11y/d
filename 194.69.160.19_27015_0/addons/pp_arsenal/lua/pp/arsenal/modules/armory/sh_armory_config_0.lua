-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/sh_armory_config.lua
local M = include("pp/arsenal/modules/armory/sh_armory_edit.lua")
local P = include("pp/arsenal/modules/sh_preview.lua")
M.Preview = P
M.Permission = "pparmory_config"
M.Request = "PPArmory_ConfigRequest"
M.Response = "PPArmory_ConfigResponse"
M.Catalogue = "PPArmory_Catalogue"
M.MaxBytes = 44000
M.MaxDamage = 65535
M.Definition = {owner = "pp_armory", label = "Configurer l’armurerie", default_role = "superadmin"}

-- Les valeurs de présentation et les changements de solde ne modifient pas les accès.
function M.AccessKey(info)
	if not info then return "" end

	return table.concat({tostring(info.id or 0), info.job_id or "", info.branch_id or "",
		info.specialization_id or "", info.grade_id or "", info.char_type or "",
		info.branch_force or "", info.is_medic and "1" or "0", info.is_k9 and "1" or "0",
		info.is_temp and "1" or "0"}, ":")
end

local SETTINGS = {"Model", "TextHeight", "UseDistance", "MaxWeapons", "MaxEquipment", "CurrencyName", "CurrencyShort"}
local ACCESS_FIELDS = {
	branch = true, branches = true, branch_id = true, branchID = true,
	specialization = true, specializations = true, spec = true, spec_id = true, specID = true,
	grade = true, grades = true, grade_id = true, gradeID = true,
	char_type = true, char_types = true, character_type = true, character_types = true,
	temp_job_id = true, temp_job_ids = true, temp_job = true, temp_jobs = true,
	job_id = true, job_ids = true, job = true, jobs = true,
	not_branches = true, not_specializations = true, not_grades = true, not_char_types = true,
	not_temp_jobs = true, not_jobs = true,
}

local function validText(value, max)
	return type(value) == "string" and #value > 0 and #value <= max and not value:find("%c")
end

local function validID(value, max)
	return validText(value, max) and value:match("^[%w_-]+$") ~= nil
end

local function integer(value, minimum, maximum)
	return type(value) == "number" and value >= minimum and value <= maximum and value % 1 == 0
end

local function validModel(path, mounted)
	return validText(path, 180) and path:match("^models/[%w_/%-. ]+%.mdl$") and not path:find("..", 1, true)
		and (not mounted or util.IsValidModel(path))
end

local function list(value, maximum, check)
	if type(value) ~= "table" or #value > maximum then return false end
	local length = #value
	for key, item in pairs(value) do
		if not integer(key, 1, length) or not check(item) then return false end
	end
	return true
end

local function accessRule(rule, children, blacklist)
	if not blacklist and (rule == false or rule == true or rule == "*" or rule == "free") then return true end
	if not blacklist and validID(rule, 80) then return true end
	if type(rule) ~= "table" or next(rule) == nil then return false end
	for key, value in pairs(rule) do
		if key == "any" or key == "all" then
			if not children or blacklist or table.Count(rule) ~= 1 or not list(value, 24, accessRule) or #value == 0 then
				return false
			end
		elseif key == "free" or key == "is_k9" then
			if type(value) ~= "boolean" then return false end
		elseif key == "reason" and blacklist then
			if not validText(value, 160) then return false end
		elseif ACCESS_FIELDS[key] then
			local function check(id) return validID(id, 80) end
			if not (type(value) == "table" and #value > 0 and list(value, 64, check))
				and not (key:sub(1, 4) ~= "not_" and check(value)) then return false end
		else
			return false
		end
	end
	return not blacklist or table.Count(rule) > (rule.reason and 1 or 0)
end

-- Le même schéma est utilisé par le catalogue de la tablette.
function M.ValidateAccess(rule)
	return accessRule(rule, true)
end

function M.ValidateExclusions(rules)
	return list(rules, 24, function(rule) return accessRule(rule, false, true) end)
end

local function validSettings(settings, mounted)
	for key, value in pairs(settings) do
		if key == "Model" then
			if not validModel(value, mounted) then return false end
		elseif key == "TextHeight" or key == "TextOffsetX" or key == "TextOffsetY" then
			if not integer(value, -512, 512) then return false end
		elseif key == "UseDistance" then
			if not integer(value, 32, 1024) then return false end
		elseif key == "MaxWeapons" or key == "MaxEquipment" then
			if not integer(value, 0, 32) then return false end
		elseif key == "CurrencyName" or key == "CurrencyShort" then
			if not validText(value, key == "CurrencyShort" and 12 or 60) then return false end
		elseif key == "AccessBlacklist" then
			if not M.ValidateExclusions(value) then return false end
		else
			return false
		end
	end
	return true
end

local function validCategory(category)
	if type(category) ~= "table" or next(category) == nil then return false end
	for key, value in pairs(category) do
		if key == "name" and validText(value, 80) then
		elseif key == "order" and integer(value, 0, 999) then
		elseif key == "enabled" and type(value) == "boolean" then
		elseif key == "access" and accessRule(value, true) then
		else return false end
	end
	return true
end

function M.IconPath(value)
	if not validText(value, 192) then return end
	local token = P.ImagePath(value)
	if token then return token end
	local path = value:gsub("\\", "/"):gsub("^materials/", "")
	if path:find("..", 1, true) or path:find("//", 1, true) then return end
	if path:match("^[%w_][%w_/%-. ]+%.png$") or path:match("^[%w_][%w_/%-. ]+%.jpg$") then return path end
end

local function validItem(entry, category, mounted)
	if type(entry) ~= "table" or next(entry) == nil then return false end
	for key, value in pairs(entry) do
		if key == "name" and validText(value, 80) then
		elseif key == "price" and integer(value, 0, 2147483647) then
		elseif key == "enabled" and type(value) == "boolean" then
		elseif key == "access" and accessRule(value, true) then
		elseif key == "preview_model" and (value == false or P.ModelPath(value) and (not mounted or P.MountedModel(value))) then
		elseif key == "icon" and (value == false or M.IconPath(value)) then
		elseif key == "preview_image" and (value == false or P.ImagePath(value)) then
		elseif key == "equipment_type" and category == "equipment" and (value == "entity" or value == "weapon") then
		elseif key == "slot" and category == "equipment" and value == "utility_pack" then
		elseif (key == "riot" or key == "deployable" or key == "heavy") and integer(value, 0, M.MaxDamage) then
		else return false end
	end
	return true
end

local function merge(destination, values)
	for key, value in pairs(values) do destination[key] = value end
end

local function mountAllows(class, entity)
	if entity then
		local definition = scripted_ents.Get(class)
		return definition and definition.AdminOnly ~= true and definition.IsPredictedEnt == true
			and type(definition.Attach) == "function"
	end
	local definition = weapons.Get(class)
	return definition and definition.Spawnable == true and definition.AdminOnly ~= true
		and class ~= "gmod_tool" and class ~= "gmod_camera" and class ~= "weapon_physgun"
end

function M.Defaults(config)
	local defaults = {settings = {}, categories = table.Copy(config.Categories), items = table.Copy(config.Items)}
	for _, key in ipairs(SETTINGS) do defaults.settings[key] = config[key] end
	defaults.settings.TextHeight = config.TextHeight.z
	defaults.settings.TextOffsetX, defaults.settings.TextOffsetY = config.TextHeight.x, config.TextHeight.y
	defaults.previews = table.Copy(config.PreviewModelOverrides)
	defaults.settings.AccessBlacklist = table.Copy(config.AccessBlacklist)
	return defaults
end

local EDITABLE = {
	name = true, price = true, access = true, preview_model = true, icon = true,
	riot = true, deployable = true, heavy = true,
}

-- Les anciennes personnalisations sont conservées. Seul le serveur modifie le patch persistant.
function M.EditItem(config, patch, request)
	if type(request) ~= "table" or table.Count(request) ~= 3 then return end
	local category, class, edits = request.category, request.class, request.edits
	if not validID(category, 32) or not validID(class, 80) or not validItem(edits, category, true) then return end
	local found
	for _, item in ipairs(config.Items[category] or {}) do
		if item.class == class then found = item break end
	end
	if not found or found.enabled == false or config.Categories[category].enabled == false then return end
	for key, value in pairs(edits) do
		if not EDITABLE[key] then return end
		if key == "name" and string.Trim(value) == "" then return end
		if key == "riot" or key == "deployable" or key == "heavy" then
			if found.equipment_type == "entity" or value > 100 then return end
		end
	end
	patch.items = patch.items or {}
	local items = patch.items
	items[category] = items[category] or {}
	local row = items[category][class] or {}
	merge(row, edits)
	items[category][class] = row

	return patch
end

function M.Compile(defaults, patch, mounted)
	if type(patch) ~= "table" then return end
	for key, value in pairs(patch) do
		if type(value) ~= "table" then return end
		if key ~= "settings" and key ~= "categories" and key ~= "items" and key ~= "previews" and key ~= "progression" then return end
	end
	local settings, categories, items = patch.settings or {}, patch.categories or {}, patch.items or {}
	if not validSettings(settings, mounted) or table.Count(categories) > 16 or table.Count(items) > 16 then return end
	local compiled = table.Copy(defaults)
	merge(compiled.settings, settings)
	if patch.previews then
		if table.Count(patch.previews) > 192 then return end
		for class, model in pairs(patch.previews) do
			if not validID(class, 80) or (model ~= false and
				not (P.ModelPath(model) and (not mounted or P.MountedModel(model)))) then return end
			compiled.previews[class] = model ~= false and model or nil
		end
	end
	if patch.progression and not M.ValidateProgression(patch.progression, validID, integer, list, mounted) then return end
	compiled.progression = patch.progression or {}
	for key, row in pairs(categories) do
		if key == "kevlar" or not validID(key, 32) or not validCategory(row) then return end
		local category = compiled.categories[key] or {kind = "weapon", order = 100}
		merge(category, row)
		if not category.name then return end
		compiled.categories[key] = category
	end
	if table.Count(compiled.categories) > 16 then return end
	for key, overrides in pairs(items) do
		if not compiled.categories[key] or type(overrides) ~= "table" or table.Count(overrides) > 192 then return end
		local entries, byClass = compiled.items[key] or {}, {}
		for _, entry in ipairs(entries) do byClass[entry.class] = entry end
		for class, row in pairs(overrides) do
			if not validID(class, 80) or not validItem(row, key, mounted) then return end
			local old = byClass[class]
			if old and row.equipment_type and row.equipment_type ~= (old.equipment_type or "weapon") then return end
			local entry = old or {class = class}
			merge(entry, row)
			if not entry.name then return end
			local entity = entry.equipment_type == "entity"
			if entity and (not entry.slot or entry.riot or entry.deployable or entry.heavy) then return end
			if not entity and row.slot then return end
			if mounted and not old and row.enabled ~= false and not mountAllows(class, entity) then return end
			if not old then entries[#entries + 1] = entry end
		end
		compiled.items[key] = entries
	end
	local order, points, active, total = {}, {}, {}, 0
	for key, category in pairs(compiled.categories) do
		local entries = compiled.items[key] or {}
		total = total + #entries
		if category.enabled ~= false then order[#order + 1] = key end
		for _, entry in ipairs(entries) do
			local class = entry.class
			if category.enabled ~= false and entry.enabled ~= false then
				if active[class] then return end
				active[class] = true
				if entry.riot or entry.deployable or entry.heavy then points[class] = entry end
			end
		end
	end
	if total > 192 then return end
	table.sort(order, function(a, b)
		local first, second = compiled.categories[a].order, compiled.categories[b].order
		if first == second then return a < b end
		return first < second
	end)
	compiled.order, compiled.points = order, points
	return compiled
end

function M.Apply(config, compiled)
	merge(config, compiled.settings)
	local settings = compiled.settings
	config.TextHeight = Vector(settings.TextOffsetX, settings.TextOffsetY, settings.TextHeight)
	config.PreviewModelOverrides = compiled.previews
	config.Progression = compiled.progression
	PP_ARC9 = PP_ARC9 or {}
	PP_ARC9.ArmoryOverrides = compiled.progression
	config.Categories, config.Items, config.CategoryOrder = compiled.categories, compiled.items, compiled.order
	if PPArmoryCapacity then
		PPArmoryCapacity.BaseWeapons = config.MaxWeapons
		PPArmoryCapacity.BaseEquipment = config.MaxEquipment
	end
end

return M

