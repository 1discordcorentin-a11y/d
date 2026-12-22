-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_manufacturing_items.lua
local config = AAS_CONFIG
if not config or not istable(config.Entities) then return false end

-- Stable catalogue IDs for native Project Patate utilities. Register before tablet catalogue construction.
local items = {
	{
		Operators = {delta4 = true, spectre = "spectre_ghost"},
		CatalogID = 31, Class = "pp_tablet_zipline", Name = "Tyrolienne", PrintTime = 10, Cooldown = 75,
		Description = "Relie deux ancrages pour traverser rapidement un passage."
	},
	{
		CatalogID = 32, Class = "pp_tablet_barricade", Name = "Barricade", PrintTime = 15, Cooldown = 60,
		Description = "Ajoute un obstacle temporaire sur une surface dégagée."
	},
	{
		CatalogID = 33, Class = "pp_tablet_jump_pad", Name = "Propulseur de saut", PrintTime = 11, Cooldown = 75,
		Description = "Aide à franchir un obstacle en prenant de la hauteur."
	},
	{
		Operators = {echo12 = "medic", spectre = "spectre_guardian"},
		CatalogID = 34, Class = "pp_tablet_heal_emitter", Name = "Émetteur de soin", PrintTime = 10, Cooldown = 90,
		Description = "Restaure progressivement les points de vie des alliés proches."
	},
	{
		CatalogID = 35, Class = "pp_tablet_kevlar_emitter", Name = "Émetteur de kevlar", PrintTime = 12, Cooldown = 90,
		Description = "Restaure progressivement le kevlar des alliés proches."
	},
	{
		CatalogID = 36, Class = "pp_tablet_medic_companion", Name = "Compagnon médical", PrintTime = 14, Cooldown = 120,
		Description = "Suit son opérateur et lui apporte du soutien médical."
	},
	{
		CatalogID = 37, Class = "pp_tablet_maintenance_companion", Name = "Compagnon de maintenance",
		PrintTime = 16, Cooldown = 120,
		Description = "Suit son opérateur et apporte des réparations de proximité."
	},
	{
		Operators = {echo12 = true, spectre = true},
		CatalogID = 38, Class = "pp_tablet_aps", Name = "Système Trophy", PrintTime = 10, Cooldown = 85,
		Description = "Intercepte les projectiles hostiles proches, jusqu’à cinq interceptions."
	},
	{
		Operators = {echo12 = true, spectre = true},
		CatalogID = 39, Class = "pp_tablet_guardian", Name = "Tourelle Gardien", PrintTime = 11, Cooldown = 105,
		Description = "Verrouille et vise un adversaire visible à la fois."
	},
	{
		Operators = {echo12 = true, spectre = true},
		CatalogID = 40, Class = "pp_tablet_guard_companion", Name = "Compagnon d’interception",
		PrintTime = 11, Cooldown = 120, Description = "Suit et protège son opérateur, puis vise les ennemis visibles à proximité."
	},
	{
		CatalogID = 41, Class = "pp_tablet_filter_companion", Name = "Compagnon chimique",
		PrintTime = 16, Cooldown = 120, Description = "Apporte un soutien chimique à son opérateur."
	},
	{
		CatalogID = 42, Class = "pp_tablet_thermal_companion", Name = "Compagnon thermique",
		PrintTime = 18, Cooldown = 120, Description = "Suit son opérateur et réplique par un effet thermique."
	},
}

local models = {
	pp_tablet_zipline = "models/props/finals_multidevice/zipline_pole.mdl",
	pp_tablet_barricade = "models/props/finals_multidevice/barricade_base.mdl",
	pp_tablet_jump_pad = "models/props/finals_multidevice/jump_pad.mdl",
	pp_tablet_heal_emitter = "models/props/finals_multidevice/healing_emitter.mdl",
	pp_tablet_kevlar_emitter = "models/props/finals_multidevice/healing_emitter.mdl",
	pp_tablet_medic_companion = "models/mw4_combat_drone/drone.mdl",
	pp_tablet_maintenance_companion = "models/mw4_combat_drone/drone.mdl",
	pp_tablet_aps = "models/props/finals_multidevice/aps_turret.mdl",
	pp_tablet_guardian = "models/props/finals_multidevice/guardian_turret.mdl",
	pp_tablet_guard_companion = "models/mw4_combat_drone/drone.mdl",
	pp_tablet_filter_companion = "models/mw4_combat_drone/drone.mdl",
	pp_tablet_thermal_companion = "models/mw4_combat_drone/drone.mdl",
}

local occupied, classes = {}, {}
for index, row in ipairs(config.Entities) do
	occupied[row.CatalogID or index] = row
	if row.Class then classes[row.Class] = row end
end
for _, row in ipairs(items) do
	if occupied[row.CatalogID] or classes[row.Class] then
		error("PPAirSupport: identifiant ou classe d'impression en conflit : " .. row.CatalogID)
	end
end
config.PreviewModels = config.PreviewModels or {}
for _, row in ipairs(items) do
	config.PreviewModels[row.Class] = config.PreviewModels[row.Class] or models[row.Class]
	row.DropType, row.StockMax = "MATERIAL", 1
	-- Keep the old start-delay field valid for existing catalogue readers; printing uses PrintTime exclusively.
	row.SpawnTime = 0
	config.Entities[#config.Entities + 1] = row
end

local aircraft = {
	{
		Operators = {delta45 = true, spectre = "spectre_spirits"},
		CatalogID = 43, Class = "weapon_mw4_gunship", RemoteAircraft = "gunship",
		Name = "Gunship", Description = "Ouvre une session de pilotage d’appui.",
		Cooldown = 420, DropType = "OFFENSIVE", StockMax = 1, SpawnTime = 0,
	},
	{
		Operators = {echo12 = true},
		CatalogID = 44, Class = "weapon_mw4_deathstalker", RemoteAircraft = "deathstalker",
		Name = "Deathstalker", Description = "Ouvre une session de pilotage d’hélicoptère d’appui.",
		Cooldown = 300, DropType = "OFFENSIVE", StockMax = 1, SpawnTime = 0,
	},
}

for _, row in ipairs(aircraft) do
	if occupied[row.CatalogID] or classes[row.Class] then
		error("PPAirSupport: identifiant ou classe d’appui en conflit : " .. row.CatalogID)
	end
	config.Entities[#config.Entities + 1] = row
end


return true

