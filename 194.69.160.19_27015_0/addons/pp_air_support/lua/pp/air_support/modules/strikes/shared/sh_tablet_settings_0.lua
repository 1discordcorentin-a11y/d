-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_settings.lua
local A = PPAirSupport
local P = {
	Request = "pp/air-support/settings-request-v3",
	Save = "pp/air-support/settings-save-v3",
	Data = "pp/air-support/settings-data-v3",
	MaxRequestBytes = 24000,
	MaxStorageBytes = 48000,
	MaxSnapshotBytes = 60000,
	MaxRawSnapshot = 262144,
	Values = {},
	Revision = 0,
}
A.TabletSettings = P

P.Grades = {}
for _,ranks in ipairs({PPChar.Hierarchy.FIM,PPChar.Hierarchy.EM}) do
    for _,r in ipairs(ranks) do P.Grades[#P.Grades+1] = {r[3],r[1]} end
end

P.Categories = {"Appuis", "Renforts", "Gunship", "Codes", "Général"}
P.Fields = {
	{key = "acEnabled", group = 1, title = "Autoriser les demandes", min = 0, max = 1, toggle = true},
	{key = "acDuration", group = 1, title = "Durée de mission (s)", min = 30, max = 1800},
	{key = "acCooldown", group = 1, title = "Délai de base par camp (s) · modifiable aussi dans Réserves", min = 0, max = 36000},
	{key = "acGrade", group = 1, title = "Grade minimum Fondation", min = 1, max = #P.Grades, grade = true},
	{key = "heliEnabled", group = 2, title = "Autoriser les demandes", min = 0, max = 1, toggle = true},
	{key = "heliCooldown", group = 2, title = "Recharge par camp (s)", min = 0, max = 36000},
	{key = "heliPersonal", group = 2, title = "Délai personnel (s)", min = 0, max = 36000},
	{key = "heliGlobal", group = 2, title = "Délai global tous camps (s)", min = 0, max = 36000},
	{key = "heliInterval", group = 2, title = "Intervalle de réapprovisionnement (s) · 0 reprend le délai général", min = 0, max = 36000},
	{key = "heliStockFoundation", group = 2, title = "Capacité Fondation · −1 illimitée, 0 en rupture", min = -1, max = 255},
	{key = "heliStockGI", group = 2, title = "Capacité GI · −1 illimitée, 0 en rupture", min = -1, max = 255},
	{key = "heliStockCMO", group = 2, title = "Capacité CMO · −1 illimitée, 0 en rupture", min = -1, max = 255},
	{key = "heliStockLiberators", group = 2, title = "Capacité Libérateurs · −1 illimitée, 0 en rupture", min = -1, max = 255},
	{key = "heliGrade", group = 2, title = "Grade minimum Fondation", min = 1, max = #P.Grades, grade = true},
	{key = "codesEnabled", group = 3, title = "Accès aux codes depuis la tablette", min = 0, max = 1, toggle = true},
	{key = "satEnabled", group = 4, title = "Autoriser les appuis aériens", min = 0, max = 1, toggle = true},
	{key = "satClearance", group = 4, hidden = true, title = "Dégagement minimum (unités)", min = 800, max = 8000},
	{key = "satSpeed", group = 4, hidden = true, title = "Vitesse de la caméra (unités/s)", min = 10, max = 5000},
	{key = "satOffset", group = 4, hidden = true, title = "Distance sous le ciel (unités)", min = 48, max = 512},
	{key = "codesShowChanger", group = 3, title = "Afficher l’auteur dans les annonces", min = 0, max = 1, toggle = true},
	{key = "satMaxHeight", group = 4, hidden = true, title = "Hauteur de repli (unités)", min = 1500, max = 16000,
		satellite = {"CamMaxHeight"}, default = 3500},
	{key = "dropMinHeight", group = 5, title = "Dégagement vertical des largages (unités)", min = 800, max = 8000,
		satellite = {"MinOpenAirHeight"}, default = 1500},
	{key = "operatorCooldown", group = 5, title = "Recharge de l’opérateur (s)", min = 0, max = 36000,
		satellite = {"PlayerGlobalCooldown"}, default = 90},
	{key = "stockRegen", group = 5, title = "Recharge d’une unité (s)", min = 1, max = 36000,
		satellite = {"StockRegenInterval"}, default = 900},
	{key = "vehicleStock", group = 5, title = "Véhicules", min = 0, max = 255,
		satellite = {"DefaultStocks", "VEHICLE"}, default = 2},
	{key = "materialStock", group = 5, title = "Matériel", min = 0, max = 255,
		satellite = {"DefaultStocks", "MATERIAL"}, default = 4},
	{key = "offensiveStock", group = 5, title = "Frappes", min = 0, max = 255,
		satellite = {"DefaultStocks", "OFFENSIVE"}, default = 2},
	{key = "dropPlaneSpeed", group = 5, title = "Vitesse de l’avion (unités/s)", min = 100, max = 10000,
		satellite = {"PlaneSpeed"}, default = 1000, section = "Trajectoire"},
	{key = "dropFlightRadius", group = 5, title = "Rayon de vol (unités)", min = 1000, max = 64000,
		satellite = {"PlaneFlightRadius"}, default = 15000, section = "Trajectoire"},
	{key = "dropFraction", group = 5, title = "Point de largage (fraction du trajet)", min = 0.1, max = 0.9,
		satellite = {"DropPointFraction"}, default = 0.75, decimal = true, section = "Trajectoire"},
}

local function flightField(key, title, low, high, path, decimals, section, toggle)
	P.Fields[#P.Fields + 1] = {
		key = key, group = 1, title = title, min = low, max = high, flight = path,
		decimal = decimals, section = section, toggle = toggle, hidden = path[1] ~= "Branches",
	}
end

for _, spec in ipairs({{"delta45", "Delta-45"}, {"spectre", "Spectre"}, {"etat_major", "État-major"}}) do
	flightField("acBranch_" .. spec[1], spec[2], 0, 1, {"Branches", spec[1]}, false, "Affectations", true)
end

for _, spec in ipairs({
	{"ArrivalSeconds", "Approche (s)", 0.1, 120, true},
	{"BootSeconds", "Préparation (s)", 0.1, 120, true},
	{"ExitSeconds", "Sortie (s)", 0.1, 120, true},
	{"FadeInSeconds", "Fondu à l’approche (s)", 0.1, 120, true},
	{"CircuitSeconds", "Durée du circuit (s)", 5, 1800, true},
	{"MaxRange", "Portée de tir (unités)", 500, 30000},
	{"HullHealth", "Résistance de l’appareil", 1, 100000},
	{"MissileHitsToDestroy", "Impacts avant destruction", 1, 50},
	{"FragmentDamageMultiplier", "Multiplicateur des éclats", 0, 1, true},
	{"CameraTurnSpeed", "Vitesse de visée", 1, 180, true},
	{"CameraResponse", "Réactivité de la visée", 1, 30, true},
}) do
	flightField("ac" .. spec[1], spec[2], spec[3], spec[4], {spec[1]}, spec[5], "Vol et visée")
end

for _, spec in ipairs({
	{"Enabled", "Activer la défense", 0, 1, false, true},
	{"Range", "Portée (unités)", 500, 16000},
	{"ScanInterval", "Intervalle de recherche (s)", 0.1, 10, true},
	{"Interval", "Intervalle de tir (s)", 0.05, 10, true},
	{"Damage", "Dégâts", 0, 250, true},
	{"Spread", "Dispersion", 0, 1, true},
	{"MaxTargets", "Cibles suivies", 1, 32},
}) do
	flightField("acDefense" .. spec[1], spec[2], spec[3], spec[4],
		{"AntiAir", spec[1]}, spec[5], "Défense de l’appareil", spec[6])
end

local weaponSections = {"Minigun", "Obus HE", "Incendiaire", "Fumigène"}
for index, section in ipairs(weaponSections) do
	local specs = {
		{"Interval", "Intervalle (s)", 0.05, 30, true},
		{"Heat", "Chaleur par tir", 0, 100, true},
		{"Cooling", "Refroidissement", 0, 100, true},
		{"Capacity", "Tirs par cycle", 1, 64},
	}
	if index == 1 then
		table.remove(specs, 1)
		specs[#specs + 1] = {"BlastRadius", "Rayon d’impact", 0, 1000, true}
		specs[#specs + 1] = {"BlastDamage", "Dégâts d’impact", 0, 500, true}
	elseif index == 2 or index == 3 then
		specs[#specs + 1] = {"Damage", "Dégâts", 0, 1000, true}
	end
	if index ~= 1 then specs[#specs + 1] = {"Radius", "Rayon (unités)", 0, 2500, true} end
	if index >= 3 then specs[#specs + 1] = {"Duration", "Durée de l’effet (s)", 0.1, 120, true} end
	for _, spec in ipairs(specs) do
		flightField("acWeapon" .. index .. spec[1], spec[2], spec[3], spec[4],
			{"Weapons", index, spec[1]}, spec[5], section)
	end
end

local minigunFields = {}
for index, spec in ipairs({
	{"acWeapon1Interval", "Intervalle de tir (s)", 0.02, 30, "Interval"},
	{"acWeapon1Damage", "Dégâts à courte portée", 0, 500, "DamageMax"},
	{"acWeapon1DamageMin", "Dégâts à longue portée", 0, 500, "DamageMin"},
}) do
	local field = {
		key = spec[1], group = 1, title = spec[2], min = spec[3], max = spec[4],
		minigun = spec[5], decimal = true, section = "Minigun",
	}
	P.Fields[#P.Fields + 1], minigunFields[index] = field, field
end

local fieldsByKey = {}
for _, field in ipairs(P.Fields) do fieldsByKey[field.key] = field end

local function gradeIndex(id)
	for index, grade in ipairs(P.Grades) do
		if grade[1] == id then return index end
	end
end

function P.Validate(key, value)
	local field = fieldsByKey[key]
	return field ~= nil and isnumber(value) and value >= field.min and value <= field.max
		and (field.decimal or value == math.floor(value))
end

function P.Get(key, default)
	local value = P.Values[key]
	if value ~= nil then return value end

	return default
end

function P.Enabled(key)
	return P.Get(key, 1) == 1
end

function P.Grade(key, default)
	local grade = P.Grades[P.Values[key]]
	return grade and grade[1] or default
end

function P.Field(key)
	return fieldsByKey[key]
end

local function configSlot(config, path)
	for index = 1, #path - 1 do
		config = config and config[path[index]]
	end
	return config, path[#path]
end

local function readConfig(config, path, toggle)
	local parent, key = configSlot(config, path)
	if not parent then return end
	if toggle then return parent[key] == true and 1 or 0 end

	return parent[key]
end

local flightDefaults, satelliteDefaults = {}, {}

local function captureDefaults(ac)
	for _, field in ipairs(P.Fields) do
		if field.flight and flightDefaults[field.key] == nil then
			flightDefaults[field.key] = readConfig(ac, field.flight, field.toggle)
		elseif field.satellite and satelliteDefaults[field.key] == nil then
			satelliteDefaults[field.key] = readConfig(AAS_CONFIG, field.satellite)
		end
	end
end

function P.FlightValues()
	local config = PPAC130 and PPAC130.Config
	if not config then return {} end
	captureDefaults(config)
	local result = {}
	for _, field in ipairs(P.Fields) do
		if field.flight then result[field.key] = P.Get(field.key, flightDefaults[field.key]) end
		if field.minigun then result[field.key] = P.Values[field.key] end
	end

	return result
end

local function writeConfig(config, path, value, toggle)
	local parent, key = configSlot(config, path)
	if not parent or value == nil then return end
	if toggle then value = value == 1 end
	parent[key] = value
end

function P.ApplyFlight(values)
	local config = PPAC130 and PPAC130.Config
	if not config then return end
	captureDefaults(config)
	if CLIENT then P.RemoteMinigun = {} end
	for _, field in ipairs(P.Fields) do
		if field.flight then
			local value = values[field.key]
			if not P.Validate(field.key, value) then value = flightDefaults[field.key] end
			writeConfig(config, field.flight, value, field.toggle)
		end
		if CLIENT and field.minigun and P.Validate(field.key, values[field.key]) then
			P.RemoteMinigun[field.key] = values[field.key]
		end
	end
end

function P.ApplyMinigun(profile)
	local values = SERVER and P.Values or P.RemoteMinigun or {}
	for _, field in ipairs(minigunFields) do
		if values[field.key] ~= nil then profile[field.minigun] = values[field.key] end
	end
	profile.DamageMin = math.min(profile.DamageMin, profile.DamageMax)

	return profile
end

function P.ValidateMinigun(values)
	if values.acWeapon1DamageMin == nil then return true end
	local ac = PPAC130
	local file = ac and ac.MinigunProfile and ac.MinigunProfile(true)
	local near = values.acWeapon1Damage or (file and file.DamageMax) or 50

	return values.acWeapon1DamageMin <= near
end

function P.ApplySatellite()
	captureDefaults(PPAC130 and PPAC130.Config or {})
	for _, field in ipairs(P.Fields) do
		if field.satellite then
			local value = P.Get(field.key, satelliteDefaults[field.key] or field.default)
			writeConfig(AAS_CONFIG, field.satellite, value)
		end
	end
end

function P.Defaults()
	local ac = PPAC130 and PPAC130.Config or {}
	local minigun = PPAC130 and PPAC130.MinigunProfile and PPAC130.MinigunProfile(true)
	local codes = RDV and RDV.DEFCON and RDV.DEFCON.CFG
	captureDefaults(ac)
	local defaults = {
		acEnabled = 1,
		acDuration = ac.Duration or 240,
		acCooldown = ac.Cooldown or 900,
		acGrade = gradeIndex(ac.MinGrade) or gradeIndex("sergent"),
		heliEnabled = 1,
		heliPersonal = 0, heliGlobal = 0, heliInterval = 0,
		heliStockFoundation = -1, heliStockGI = -1, heliStockCMO = -1, heliStockLiberators = -1,
		heliCooldown = A.ReinforcementDefaultCooldown or 60,
		heliGrade = gradeIndex(A.ReinforcementDefaultGrade) or gradeIndex("sergent"),
		codesEnabled = 1,
		codesShowChanger = codes and codes.ShowChanger == false and 0 or 1,
		satEnabled = 1,
		satClearance = AAS_CONFIG.MinSatelliteClearance or AAS_CONFIG.CamMinHeight or 1500,
		satSpeed = AAS_CONFIG.CamSpeed or 500,
		satOffset = AAS_CONFIG.SatelliteSkyOffset or 96,
	}
	for _, field in ipairs(P.Fields) do
		if field.flight then defaults[field.key] = flightDefaults[field.key] end
		if field.minigun and minigun then defaults[field.key] = minigun[field.minigun] end
		if field.satellite then defaults[field.key] = satelliteDefaults[field.key] or field.default end
	end

	return defaults
end

return true

