-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/settings/sh_rules.lua
local minigames = DarkRP.Minigames
minigames.Settings = minigames.Settings or {configs = {}}
local settings = minigames.Settings

function settings.IsInteger(value, minimum, maximum)
	return type(value) == "number" and value >= minimum and value <= maximum and value % 1 == 0
end

function settings.IsIdentifier(value)
	return type(value) == "string" and #value <= 128 and value:match("^[a-zA-Z][a-zA-Z0-9_]*$") ~= nil
end

function minigames.GetWeaponDefinition(className)
	return weapons.Get(className) or list.Get("Weapon")[className]
end

if CLIENT then
	function minigames.GetWeaponChoices()
		local choices, seen = {}, {}
		local function add(className, definition)
			if not settings.IsIdentifier(className) or seen[className] then return end
			seen[className] = true
			local name = definition.PrintName
			if type(name) ~= "string" or name == "" then name = className end
			name = language.GetPhrase(name)
			table.insert(choices, {label = name == className and className or name .. " (" .. className .. ")", value = className})
		end

		for _, swep in ipairs(weapons.GetList()) do
			if swep.ClassName then add(swep.ClassName, weapons.Get(swep.ClassName) or swep) end
		end
		for className, definition in pairs(list.Get("Weapon")) do
			add(className, weapons.Get(className) or definition)
		end
		table.sort(choices, function(a, b) return a.value < b.value end)
		return choices
	end
end

local function checkFields(value, defaults, path)
	if type(value) ~= "table" or getmetatable(value) ~= nil then return path .. ": expected table" end
	for key in pairs(value) do
		if defaults[key] == nil then return path .. ": unknown field " .. tostring(key) end
	end
	for key, default in pairs(defaults) do
		if type(value[key]) ~= type(default) then return path .. "." .. key .. ": expected " .. type(default) end
	end
end

function minigames.ValidateSettings(id, data)
	local scenario = minigames.scenarios[id]
	local defaults = scenario and scenario.static.settingsDefaults
	if not defaults or not scenario.ValidateSettings then return nil, "unknown_scenario" end
	local reason = checkFields(data, defaults, "settings")
	if reason then return nil, reason end
	if data.scenarioId ~= id then return nil, "settings.scenarioId: wrong scenario" end
	local common = data.common
	if defaults.common.music and getmetatable(common) == nil and common.music == nil then
		-- Older presets and drafts did not include a soundtrack.
		data = table.CopyShallow(data)
		common = table.CopyShallow(common)
		data.common = common
		common.music = defaults.common.music
	end

	reason = checkFields(common, defaults.common, "common")
	if reason then return nil, reason end
	if common.music and common.music ~= "shuffle" and not minigames.GetMatchMusicLabel(common.music) then
		return nil, "common.music: invalid soundtrack"
	end
	if not settings.IsInteger(common.minPlayers, 1, 64) then return nil, "common.minPlayers: expected integer 1-64" end
	if not settings.IsInteger(common.maxPlayers, 2, 64) then return nil, "common.maxPlayers: expected integer 2-64" end
	if not settings.IsInteger(common.botCount, 0, 64) then return nil, "common.botCount: expected integer 0-64" end
	if common.minPlayers > common.maxPlayers then return nil, "common.minPlayers: exceeds maxPlayers" end
	if getmetatable(data.scenario) ~= nil then return nil, "scenario: expected table" end
	if scenario.NormalizeSettings then data = scenario.NormalizeSettings(data) end
	reason = checkFields(data.scenario, defaults.scenario, "scenario")
	if reason then return nil, reason end

	-- Scenario callbacks must never receive a caller-owned draft, preset or live match table.
	local copied, rules = pcall(table.Copy, data)
	if not copied then return nil, "settings_invalid_data" end
	local valid
	valid, reason = scenario.ValidateSettings(rules)
	if not valid then return nil, reason end
	return rules
end

function minigames.GetSettings(id, match)
	local scenario = minigames.scenarios[id]
	if not scenario or not scenario.static.settingsDefaults then return nil, "unknown_scenario" end

	return table.Copy(match and match.settings or settings.configs[id] or scenario.static.settingsDefaults)
end

if not SERVER then return end

function minigames.ValidateSettingsAssets(rules)
	local scenario = minigames.scenarios[rules.scenarioId]
	if not scenario then return false, "unknown_scenario" end
	local music = rules.common.music
	if music and music ~= "shuffle" and not file.Exists(music, "GAME") then return false, "common.music: soundtrack unavailable" end
	if scenario.ValidateSettingsAssets then return scenario.ValidateSettingsAssets(rules) end
	return true
end

