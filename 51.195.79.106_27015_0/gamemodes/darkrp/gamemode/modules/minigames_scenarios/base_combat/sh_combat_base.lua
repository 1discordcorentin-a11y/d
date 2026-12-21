-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/base_combat/sh_combat_base.lua
local minigames = DarkRP.Minigames
DarkRP.MinigamesScenarios = DarkRP.MinigamesScenarios or {}
local scenarios = DarkRP.MinigamesScenarios
local BaseCombatScenario = scenarios.BaseCombatScenario or class(minigames.Scenario)
scenarios.BaseCombatScenario = BaseCombatScenario

local defaultParkourLevel = 0

function BaseCombatScenario.static.RuleDefaults(rules)
	rules.parkourLevel = defaultParkourLevel
	return rules
end

function BaseCombatScenario.static.ValidateSettings(config)
	if not minigames.Settings.IsInteger(config.scenario.parkourLevel, 0, 2) then return false, "scenario.parkourLevel: expected integer 0-2" end
	return true
end

if CLIENT then
	function BaseCombatScenario.static:AddSettingsFields(form)
		form:AddScenarioField("parkourLevel", 0, 2)
	end
end

function BaseCombatScenario.static.NormalizeSettings(data)
	if type(data) ~= "table" or type(data.scenario) ~= "table" or data.scenario.parkourLevel ~= nil then return data end

	data = table.CopyShallow(data)
	data.scenario = table.CopyShallow(data.scenario)
	data.scenario.parkourLevel = defaultParkourLevel
	return data
end

function BaseCombatScenario.static.BuildArena(source)
	local mins, maxs = source.mins, source.maxs
	if not mins or not maxs then return nil, "level.arena: missing bounds" end
	local arena, reason = DarkRP.Polygon.Build(source.vertices, mins.z, maxs.z)
	if not arena then return nil, "level.arena: " .. reason end

	return arena
end

function BaseCombatScenario:OnPrepare()
	if game.GetMap() ~= self.levelRuntime.map then return false, "wrong_map" end

	return true
end

