-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_catalogue.lua
local A, P = PPAirSupport, PPAirSupport.TabletSettings
P.FirstCustomID = 129
P.LastCatalogID = 255
P.MaxCustom = 24
P.CatalogOverrides = {}
P.NextCatalogID = P.FirstCustomID

local retiredIDs = {
	[24] = true,
	[35] = true,
	[36] = true, [37] = true, [41] = true, [42] = true,
}
-- Un ancien réglage de véhicule doit rester lisible sans réactiver son entrée.
local retiredVehicle = {DropType = "VEHICLE"}
for id = 1, 17 do retiredIDs[id] = true end

local function isRetired(id, patch)
	return retiredIDs[id] or (patch and retiredIDs[patch.source])
end

local builtIn, orderedIDs = {}, {}
for index, row in ipairs(AAS_CONFIG.Entities or {}) do
	local id = row.CatalogID or index
	if id < 1 or id >= P.FirstCustomID or id ~= math.floor(id) or builtIn[id] then
		error("PPAirSupport: identifiant d’appui en conflit : " .. tostring(id))
	end
	builtIn[id] = row
	if not retiredIDs[id] then orderedIDs[#orderedIDs + 1] = id end
end
table.sort(orderedIDs)

P.CampStocks = {
	foundation = "StockFoundation", gi = "StockGI", cmo = "StockCMO", liberateurs = "StockLiberators",
}
P.Camps = {{"foundation", "Fondation"}, {"gi", "GI"}, {"cmo", "CMO"}, {"liberateurs", "Libérateurs"}}

local common = {
	{key = "Name", label = "Nom de l’appui", text = 80, required = true},
	{key = "Description", label = "Description", text = 320},
	{key = "SpawnTime", label = "Délai avant départ (s)", min = 0, max = 180, default = 0},
	{key = "PersonalCooldown", label = "Délai personnel (s) · −1 reprend le délai opérateur", min = -1, max = 36000, default = -1, section = "Réserves"},
	{key = "Cooldown", label = "Délai partagé dans le camp (s)", min = 0, max = 36000, default = 0, section = "Réserves"},
	{key = "GlobalCooldown", label = "Délai global tous camps (s)", min = 0, max = 36000, default = 0, section = "Réserves"},
	{key = "StockMax", label = "Capacité par défaut · 0 indique une rupture", min = 0, max = 255, section = "Réserves"},
	{key = "StockDelay", label = "Intervalle de réapprovisionnement (s) · 0 reprend le délai général", min = 0, max = 36000, default = 0, section = "Réserves"},
}
for _, camp in ipairs(P.Camps) do
	common[#common + 1] = {
		key = P.CampStocks[camp[1]], label = "Capacité " .. camp[2] .. " · −1 par défaut, 0 en rupture",
		min = -1, max = 255, default = -1, section = "Réserves",
	}
end
local lvsShield = {key="MaxShield",label="Bouclier LVS · -1 modèle, 0 sans bouclier",min=-1,max=100000000,default=-1}
local printTimeField = {
	key = "PrintTime", label = "Durée d'impression (s)", min = 1, max = 180, default = 10
}
-- Defaults are indexed by stable catalogue ID, never by client-selected model or category.
local defaultPrintSeconds = {
	[18] = 43, [19] = 12, [20] = 13,
}

local function isManufactured(group)
	return group == "VEHICLE" or group == "MATERIAL"
end

local function defaultPrintTime(base)
	local seconds = base.PrintTime or defaultPrintSeconds[base.CatalogID]
	if isnumber(seconds) and seconds >= 1 and seconds <= 180 and seconds == math.floor(seconds) then
		return seconds
	end

	return base.DropType == "VEHICLE" and 20 or printTimeField.default
end

local profiles = {
	BOMB = {
		{key = "BombCount", label = "Bombes par passage", min = 1, max = 64, default = 1},
		{key = "BombDelay", label = "Intervalle de largage (s)", min = 0.05, max = 10, decimal = true, default = 0.1},
		{key = "BombDamage", label = "Dégâts par bombe", min = 0, max = 5000, default = 200},
		{key = "BombRadius", label = "Rayon (unités)", min = 1, max = 4000, default = 400},
	},
	STRIKE = {
		{key = "StrikeCount", label = "Obus par frappe", min = 1, max = 100, default = 1},
		{key = "StrikeDelay", label = "Intervalle entre obus (s)", min = 0.05, max = 30, decimal = true, default = 0.5},
		{key = "StrikeDispersion", label = "Dispersion (unités)", min = 0, max = 16000, default = 0},
	},
	ORBITAL = {
		{key = "DamageMultiplier", label = "Multiplicateur des dégâts", min = 0.1, max = 10, decimal = true, default = 1},
		{key = "RadiusMultiplier", label = "Multiplicateur du rayon", min = 0.1, max = 5, decimal = true, default = 1},
	},
}
P.CatalogTypes = {BOMB = "Bombardement", STRIKE = "Frappe d’artillerie", ORBITAL = "Frappe orbitale"}
P.CatalogGroups = {OFFENSIVE = "Frappes", VEHICLE = "Véhicules", MATERIAL = "Matériel"}

function P.ValidText(value, maxLength, required)
	return isstring(value) and #value <= maxLength and not value:find("%c")
		and utf8.len(value)
		and (not required or value:match("%S") ~= nil)
end

function P.CatalogFields(profile, group)
	local result = {}
	for _, field in ipairs(common) do result[#result + 1] = field end
	if isManufactured(group) then result[#result + 1] = printTimeField end
	for _, field in ipairs(profiles[profile] or {}) do result[#result + 1] = field end

	return result
end

function P.ValidateCatalogValue(field, value)
	if field.text then return P.ValidText(value, field.text, field.required) end
	return isnumber(value) and value >= field.min and value <= field.max
		and (field.decimal or value == math.floor(value))
end

local function lookupPatch(id, patch)
	if not istable(patch) or (patch.disabled ~= nil and patch.disabled ~= true) then return end
	for key in pairs(patch) do
		if key ~= "source" and key ~= "disabled" and key ~= "values" then return end
	end
	local base = builtIn[id] or (id >= 1 and id <= 17 and retiredVehicle)
	if base then
		if patch.source ~= nil or (patch.disabled and base.DropType ~= "OFFENSIVE") then return end
	else
		if id < P.FirstCustomID or patch.disabled or not isnumber(patch.source) then return end
		base = builtIn[patch.source]
		if not base or base.DropType ~= "OFFENSIVE" or not profiles[base.OffensiveType] then return end
	end
	if not istable(patch.values) then return end
	local fields = {}
	for _, field in ipairs(P.CatalogFields(base.OffensiveType, base.DropType)) do fields[field.key] = field end
	-- Lire les anciens catalogues sans appliquer leur capacité de bouclier.
	if base.DropType == "VEHICLE" then fields.MaxShield = lvsShield end
	for key, value in pairs(patch.values) do
		if not fields[key] or not P.ValidateCatalogValue(fields[key], value) then return end
	end

	return base
end

function P.ValidateCatalog(overrides, nextID)
	if not istable(overrides) or not isnumber(nextID) or nextID ~= math.floor(nextID)
		or nextID < P.FirstCustomID or nextID > P.LastCatalogID + 1 then return false end
	local count = 0
	for key, row in pairs(overrides) do
		local id = tonumber(key)
		if not id or not isstring(key) or tostring(id) ~= key or id ~= math.floor(id)
			or id < 1 or id > P.LastCatalogID or not lookupPatch(id, row) then return false end
		if id >= P.FirstCustomID then
			if not isRetired(id, row) then count = count + 1 end
			if id >= nextID or count > P.MaxCustom then return false end
		end
	end

	return true
end

local function baseCooldown(base)
	-- La liaison MW4 et le catalogue doivent annoncer et débiter le même délai.
	if base.RemoteAircraft == "gunship" then return P.Get("acCooldown", 900) end

	return base.Cooldown
end

local function sourceValues(base)
	local values = {}
	for _, field in ipairs(P.CatalogFields(base.OffensiveType, base.DropType)) do
		local value = base[field.key]
		if field.key == "PrintTime" then value = defaultPrintTime(base) end
		if field.key == "Cooldown" then value = baseCooldown(base) end
		if field.key == "StockMax" and base.CatalogInheritsStock then value = nil end
		if value == nil and field.key == "StockMax" then
			local stock = AAS_CONFIG.DefaultStocks or {}
			value = stock[base.DropType] or 1
		end
		values[field.key] = value == nil and field.default or value
	end

	return values
end

local function effective(id, base, patch)
	local result = table.Copy(base)
	result.CatalogID = id
	result.Cooldown = baseCooldown(base)
	if isManufactured(base.DropType) then result.PrintTime = defaultPrintTime(base) end
	if base.CatalogInheritsStock then result.StockMax = sourceValues(base).StockMax end
	for key, value in pairs(patch and patch.values or {}) do
		if key ~= "MaxShield" then result[key] = value end
	end

	return result
end

-- Les impressions admises conservent la référence à leur fiche. Modifier
-- un code ou une autre ligne ne doit pas annuler ces commandes.
local function same(a, b)
	if a == b then return true end
	if not istable(a) or not istable(b) then return false end
	for k, value in pairs(a) do if not same(value, b[k]) then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end

	return true
end
P.Same = same

-- Réservé au stock et aux délais. L'indice zéro n'est jamais adressable
-- comme un bombardement ou une impression depuis RequestMission.
A.ReinforcementStockID = 0

function P.ApplyCatalog()
	local helicopter = {
		Name = "Renfort héliporté", StockMax = 0, StockDelay = P.Get("heliInterval", 0),
		Cooldown = P.Get("heliCooldown", A.ReinforcementDefaultCooldown or 60),
		PersonalCooldown = P.Get("heliPersonal", 0), GlobalCooldown = P.Get("heliGlobal", 0),
	}
	for _, field in pairs(P.CampStocks) do helicopter[field] = P.Get("heli" .. field, -1) end
	A.ReinforcementItem = helicopter
	local ids, byID = {}, {}
	local function add(id, base, patch)
		if patch and patch.disabled then return end
		local item = effective(id, base, patch)
		local prior = A.CatalogByID and A.CatalogByID[id]
		byID[id] = prior and same(prior, item) and prior or item
		ids[#ids + 1] = id
	end
	for _, id in ipairs(orderedIDs) do add(id, builtIn[id], P.CatalogOverrides[tostring(id)]) end
	for key, patch in pairs(P.CatalogOverrides) do
		local id = tonumber(key)
		if id >= P.FirstCustomID and not isRetired(id, patch) then add(id, builtIn[patch.source], patch) end
	end
	table.sort(ids)
	A.CatalogByID, A.CatalogIDs = byID, ids
end

-- Capacité de la fiche en cours de validation, avant d'installer les
-- dérogations. Le client ne choisit ni la classe ni le type de déploiement.
function P.ProposedItem(id, overrides)
	local patch = overrides[tostring(id)]
	if isRetired(id, patch) or patch and patch.disabled then return end
	local base = builtIn[id] or patch and builtIn[patch.source]
	if base then return effective(id, base, patch) end
end

local function quantities(id)
	if not SERVER or not A.CampState then return end
	local current = {}
	for index, info in ipairs(P.Camps) do
		local stock = A.CampState(info[1]).Stocks[id]
		if stock then current[index] = {stock.current, stock.max, stock.unlimited == true} end
	end

	return current
end

function P.AdminReinforcement()
	return {id = A.ReinforcementStockID, quantities = quantities(A.ReinforcementStockID)}
end

function P.AdminCatalog()
	if SERVER and A.InitializeStocks then A.InitializeStocks() end
	local rows, presets = {}, {}
	local function add(id, base, patch)
		rows[#rows + 1] = {
			id = id, source = patch and patch.source, disabled = patch and patch.disabled,
			type = base.DropType, profile = base.OffensiveType, defaults = sourceValues(base),
			aircraft = base.RemoteAircraft,
			values = patch and patch.values or {}, quantities = quantities(id),
		}
	end
	for _, id in ipairs(orderedIDs) do
		local base = builtIn[id]
		if base.DropType == "OFFENSIVE" and profiles[base.OffensiveType] then
			presets[#presets + 1] = {id = id, name = base.Name, profile = base.OffensiveType}
		end
		add(id, base, P.CatalogOverrides[tostring(id)])
	end
	for key, patch in pairs(P.CatalogOverrides) do
		local id = tonumber(key)
		if id >= P.FirstCustomID and not isRetired(id, patch) then add(id, builtIn[patch.source], patch) end
	end
	table.sort(rows, function(a, b) return a.id < b.id end)

	return rows, presets
end

local previewFields = {"StrikeCount", "StrikeDelay", "StrikeDispersion", "BombCount", "BombDelay", "BombRadius", "RadiusMultiplier"}

function P.PublicCatalog()
	local rows = {}
	for key, patch in pairs(P.CatalogOverrides) do
		local id = tonumber(key)
		if not isRetired(id, patch) then
			local entry = {id = id, source = patch.source, disabled = patch.disabled}
			if not patch.disabled then
				entry.name, entry.description = patch.values.Name, patch.values.Description
				entry.printTime = patch.values.PrintTime
				for _, field in ipairs(previewFields) do entry[field] = patch.values[field] end
			end
			rows[#rows + 1] = entry
		end
	end
	table.sort(rows, function(a, b) return a.id < b.id end)

	return rows
end

function P.ApplyPublicCatalog(rows)
	local patches = {}
	for _, row in ipairs(rows or {}) do
		local patch = {
			source = row.source, disabled = row.disabled,
			values = {Name = row.name, Description = row.description, PrintTime = row.printTime},
		}
		for _, field in ipairs(previewFields) do patch.values[field] = row[field] end
		if isnumber(row.id) and row.id >= 1 and row.id <= P.LastCatalogID
			and not isRetired(row.id, patch) and lookupPatch(row.id, patch) then
			patches[tostring(row.id)] = patch
		end
	end
	P.CatalogOverrides = patches
	P.ApplyCatalog()
end

function P.CatalogOperation(op)
	local overrides = table.Copy(P.CatalogOverrides)
	local id, nextID = op.id, P.NextCatalogID
	if op.action == "add" then
		if nextID > P.LastCatalogID or retiredIDs[op.source] then return end
		id, nextID = nextID, nextID + 1
		overrides[tostring(id)] = {source = op.source, values = op.values}
	else
		if not isnumber(id) or id < 1 or id > P.LastCatalogID or id ~= math.floor(id) then return end
		local key, patch = tostring(id), overrides[tostring(id)]
		if isRetired(id, patch) or (not builtIn[id] and not patch) then return end
		if op.action == "save" then
			overrides[key] = {values = op.values, source = patch and patch.source, disabled = patch and patch.disabled}
			if builtIn[id] and istable(op.values) and not next(op.values) and not overrides[key].disabled then
				overrides[key] = nil
			end
		elseif op.action == "remove" then
			if builtIn[id] and builtIn[id].DropType ~= "OFFENSIVE" then return end
			overrides[key] = builtIn[id] and {disabled = true, values = patch and patch.values or {}} or nil
		elseif op.action == "restore" and builtIn[id] and patch and patch.disabled then
			patch.disabled = nil
			if not next(patch.values) then overrides[key] = nil end
		else
			return
		end
	end
	if not P.ValidateCatalog(overrides, nextID) then return end

	return overrides, nextID, id
end

P.ApplyCatalog()

return true

