-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/core/sh_minigames.lua
local minigames = DarkRP.Minigames or {}
DarkRP.Minigames = minigames

if minigames.active then minigames.active:Finish("reload") end

minigames.scenarios = minigames.scenarios or {}
local Match = assert(minigames.Match, "Load the match base before the minigames library")
local Scenario = minigames.Scenario

function minigames.Register(id, scenario)
	assert(type(id) == "string" and id:match("^[a-z][a-z0-9_]*$"), "Expected a scenario ID")
	assert(type(scenario) == "table", "Expected a Scenario subclass")

	local seen, inheritsScenario = {}, false
	local cursor = scenario
	while cursor do
		assert(type(cursor) == "table" and not seen[cursor], "Invalid Scenario inheritance chain")
		seen[cursor] = true
		if cursor == Scenario then inheritsScenario = true end
		cursor = cursor.parent
	end
	assert(scenario ~= Scenario and inheritsScenario and type(scenario.methods) == "table", "Expected a Scenario subclass")
	for key in pairs(Match.methods) do
		assert(key == "constructor" or scenario.methods[key] == nil, "Scenario cannot override Match:" .. key)
	end

	minigames.scenarios[id] = scenario
end

function minigames.GetDefaultScenarioId()
	local preferred, fallback
	for id, scenario in pairs(minigames.scenarios) do
		if scenario.isDefaultScenario and (not preferred or id < preferred) then preferred = id end
		if not fallback or id < fallback then fallback = id end
	end
	return preferred or fallback
end

function minigames.Create(id, serverInstanceId, initialConfig)
	if minigames.active then return nil, "already_active" end

	local scenario = minigames.scenarios[id]
	if not scenario then return nil, "unknown_scenario" end

	local success, match = minigames._Call(function()
		local previousId = minigames.nextId
		local instance = Match(scenario, id, serverInstanceId)
		assert(instance.state == "created" and type(instance.id) == "number" and instance.id > previousId
			and type(instance.players) == "table" and type(instance.entities) == "table"
			and type(instance.timers) == "table" and type(instance.hooks) == "table" and instance.nextResourceId == 0
			and instance.scenario == scenario and instance.scenarioId == id,
			"Scenario constructors must only initialize match-local state")
		return instance
	end)
	if not success then return nil, "constructor_failed" end

	if minigames.ConfigureSettings then
		local configured, reason = minigames.ConfigureSettings(match, initialConfig)
		if not configured then return nil, reason end
	end
	if minigames.active then
		if minigames.ReleaseConfiguration then minigames.ReleaseConfiguration(match) end
		return nil, "already_active"
	end

	minigames.active = match
	match.state = "preparing"
	if minigames.ConfigurationContextChanged then minigames.ConfigurationContextChanged() end

	local prepared, result, reason = match:_Call(match.OnPrepare)
	if not prepared or not match:IsActive() then return nil, "prepare_failed" end

	if result == false then
		match:Finish("prepare_failed")
		return nil, reason or "prepare_failed"
	end

	match.state = "registration"
	return match
end

function minigames.GetActive()
	return minigames.active
end

function minigames.GetPlayerMatch(pl)
	local match = minigames.active
	if match and table.iHasValue(match.players, pl) then return match end
end

if SERVER then
	function minigames.CreateManaged(id, initialConfig, testPlayer, expectedRevision)
		if minigames.active then return nil, "already_active" end
		if expectedRevision ~= nil and expectedRevision ~= minigames.GetConfigurationRevision() then return nil, "settings_stale_revision" end
		local match, reason = minigames.Create(id, nil, initialConfig)
		if not match then return nil, reason end
		if testPlayer ~= nil then
			local success
			success, reason = match:AddPlayer(testPlayer, true)
			if success then success, reason = match:Start(testPlayer) end
			if not success then
				match:Finish("test_failed")
				return nil, reason
			end
		else
			local name = DarkRP.getPhrase("match_scenario_" .. id) or id
			local phrase = DarkRP.Config.minigameBusStopRegistration and "match_registration_open_bus_stop" or "match_registration_open"
			DarkRP.notifyAll(NOTIFY_GENERIC, 8, DarkRP.getPhrase(phrase, name), true)
		end

		return match
	end
end

local function finishActive(reason)
	local match = minigames.GetActive()
	if match then match:Finish(reason) end
end

hook.Add("PreCleanupMap", "DarkRP.Minigames", function() finishActive("map_cleanup") end)
hook.Add("ShutDown", "DarkRP.Minigames", function() finishActive("shutdown") end)

