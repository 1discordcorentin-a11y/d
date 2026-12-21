-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/settings/sh_configuration.lua
local minigames = DarkRP.Minigames
local settings = minigames.Settings
local levels = minigames.Levels
local codec = DarkRP.SceneDocument.Codec
local maxInstanceRevision = 2147483647
settings.revision = settings.revision or 0

local function copy(value)
	return codec.Decode(codec.Encode(value))
end

local function fields(value, allowed, path)
	assert(type(value) == "table", path .. ": expected an object")
	for key in pairs(value) do assert(allowed[key], path .. ": unknown field " .. tostring(key)) end
end

local function validRevision(value)
	return type(value) == "number" and value >= 0 and value <= 4294967295 and value % 1 == 0
end

function minigames.GetConfigurationRevision(match)
	return match and match.settingsRevision or settings.revision
end

function minigames.ConfigurationContextChanged()
	if SERVER then settings.revision = (settings.revision + 1) % 4294967296 end
end

local function validateConfiguration(id, value)
	fields(value, {rules = true, level = true, revision = true}, "configuration")
	assert(validRevision(value.revision), "configuration.revision: invalid revision")
	local rules, reason = minigames.ValidateSettings(id, value.rules)
	assert(rules, reason)
	local class = minigames.scenarios[id]
	if class.levelProfile then
		fields(value.level, {document = true, provenance = true}, "configuration.level")
		local provenance = value.level.provenance
		assert(type(provenance) == "table", "configuration.level.provenance: expected a source")
		if provenance.kind == "pk3" then
			levels.ValidatePK3Reference(id, provenance)
		elseif provenance.kind == "builtin" then
			fields(provenance, {kind = true, id = true}, "configuration.level.provenance")
			assert(type(provenance.id) == "string" and #provenance.id <= 64 and provenance.id:match("^[a-z][a-z0-9_]*$"), "configuration.level.provenance.id: invalid ID")
		else
			fields(provenance, {kind = true}, "configuration.level.provenance")
			assert(provenance.kind == "upload", "configuration.level.provenance: invalid source")
		end
	else
		assert(value.level == nil, "Scenario does not support scene levels")
	end
	local canonical
	canonical, reason = levels.NormalizeWire({rules = rules, level = value.level, revision = value.revision})
	assert(canonical, reason)
	rules, reason = minigames.ValidateSettings(id, canonical.rules)
	assert(rules, reason)
	canonical.rules = rules
	local projection
	if class.levelProfile then
		local normalized, context = levels.ValidateDocument(id, canonical.level.document, {map = game.GetMap()})
		assert(normalized, context)
		-- Some profiles retain their compiled role definitions; keep them separate from the wire snapshot.
		canonical.level.document, projection = copy(normalized), context.projection
		if class.ValidateLevelSettings then
			local valid
			valid, reason = class.ValidateLevelSettings(rules, projection)
			if not valid then return nil, reason end
		end
	end
	return canonical, projection
end

-- Canonical participant snapshots never resolve their provenance against a local catalogue.
function minigames.ValidateConfiguration(id, value)
	local ok, configuration, projection = pcall(validateConfiguration, id, value)
	if not ok then return nil, tostring(configuration) end
	return configuration, projection
end

function minigames.BuildConfiguration(id, request, revision)
	local ok, configuration, projection = pcall(function()
		fields(request, {rules = true, source = true}, "configuration request")
		local class = assert(minigames.scenarios[id], "unknown_scenario")
		local level
		if class.levelProfile then
			local definition, provenance = levels.ResolveSource(id, request.source)
			assert(definition, provenance)
			level = {document = definition, provenance = provenance}
		else
			assert(request.source == nil, "Scenario does not support scene levels")
		end
		return validateConfiguration(id, {rules = request.rules, level = level, revision = revision})
	end)
	if not ok then return nil, tostring(configuration) end
	return configuration, projection
end

-- Static readiness must fit both the upload and the larger participant snapshot.
function minigames.PrepareLevelUpload(id, draft, ruleContext)
	local rules, reason = minigames.ValidateSettings(id, ruleContext)
	if not rules then return nil, reason end
	local definition, compileResult = levels.Compile(id, draft, {map = game.GetMap()})
	if not definition then return nil, compileResult end

	local request, bytes = levels.NormalizeWire({rules = rules, source = {kind = "upload", document = definition}})
	if not request then return nil, bytes end
	-- Check the largest valid instance revision: the SFS integer encoding is variable-width.
	local configuration
	configuration, reason = minigames.BuildConfiguration(id, request, maxInstanceRevision)
	if not configuration then return nil, reason end

	return definition, rules, bytes
end

local function defaultRequest(id)
	local rules, reason = minigames.GetSettings(id)
	if not rules then return nil, reason end
	local class = minigames.scenarios[id]
	local source = class.levelProfile and {kind = "builtin", id = class.defaultLevelId} or nil
	if settings.configs[id] and not minigames.BuildConfiguration(id, {rules = rules, source = source}, 0) then
		rules = table.Copy(class.static.settingsDefaults)
	end

	return {rules = rules, source = source}
end

function minigames.GetConfiguration(id, match)
	if match then
		if match.scenarioId ~= id or not match.settings or not match.settingsRevision then return nil, "settings_missing" end
		return copy({rules = match.settings, level = match.levelSnapshot, revision = match.settingsRevision})
	end
	local request, reason = defaultRequest(id)
	if not request then return nil, reason end
	local configuration
	configuration, reason = minigames.BuildConfiguration(id, request, settings.revision)
	if not configuration then return nil, reason end
	return configuration
end

local runtimeFields = {
	players = true, entities = true, timers = true, hooks = true, nextResourceId = true,
	id = true, serverInstanceId = true, state = true, starting = true, finishReason = true, scenario = true,
}

local function matchesClass(id, class, match)
	return minigames.scenarios[id] == class and (not match or match.scenario == class)
end

local function prepare(id, class, configuration, projection, checkCapacity)
	-- Use only class methods and this configuration; never expose the live instance or run its constructor.
	if minigames.scenarios[id] ~= class then return nil, "settings_context_changed" end
	local candidate = setmetatable({
		scenarioId = id,
		levelRuntime = projection,
		levelSnapshot = configuration.level and copy(configuration.level),
		settings = table.Copy(configuration.rules),
		settingsRevision = configuration.revision,
	}, class.meta)
	local success, result, reason = pcall(candidate.ApplySettings, candidate, candidate.settings)
	if not success then return nil, "settings_prepare_failed: " .. tostring(result) end
	if result == false then return nil, reason or "settings_prepare_failed" end

	local capacity = configuration.rules.common.maxPlayers
	if checkCapacity and candidate.GetPlayerLimit then
		local ok, limit = pcall(candidate.GetPlayerLimit, candidate)
		if not ok then return nil, "settings_prepare_failed: " .. tostring(limit) end
		if type(limit) ~= "number" or limit < 0 or limit % 1 ~= 0 then return nil, "settings_prepare_failed: invalid player limit" end
		capacity = math.min(capacity, limit)
	end

	for key in pairs(candidate) do
		if runtimeFields[key] or type(class.methods[key]) == "function" or minigames.Match.methods[key] then
			return nil, "settings_prepare_failed: unexpected runtime field " .. tostring(key)
		end
	end

	return candidate, capacity
end

local function commit(match, candidate, configuration)
	for key, value in pairs(candidate) do
		if key ~= "super" and key ~= "scenarioId" and key ~= "settings" and key ~= "settingsRevision" and key ~= "levelSnapshot" then
			match[key] = value
		end
	end
	match.levelSnapshot = configuration.level
	match.settingsRevision = configuration.revision
	match.settings = table.Copy(configuration.rules)
end

function minigames.ConfigureSettings(match, initialConfig)
	local id = match.scenarioId
	local class = minigames.scenarios[id]
	if not class then return false, "unknown_scenario" end
	if not matchesClass(id, class, match) then return false, "settings_context_changed" end

	local configuration, projection
	if CLIENT then
		local mirror = settings.mirror
		if not mirror or mirror.id ~= match.serverInstanceId or mirror.scenarioId ~= match.scenarioId then return false, "settings_missing" end
		configuration, projection = minigames.ValidateConfiguration(match.scenarioId, mirror.configuration)
	else
		local request, reason = initialConfig
		if request == nil then request, reason = defaultRequest(match.scenarioId) end
		if not request then return false, reason end
		configuration, projection = minigames.BuildConfiguration(match.scenarioId, request, 1)
	end
	if not configuration then return false, projection end
	if configuration.revision < 1 or configuration.revision > maxInstanceRevision then return false, "settings_invalid_revision" end
	if SERVER then
		local valid, reason = minigames.ValidateSettingsAssets(table.Copy(configuration.rules))
		if not valid then return false, reason end
	end

	local candidate, reason = prepare(id, class, configuration, projection)
	if not candidate then return false, reason end
	if not matchesClass(id, class, match) then return false, "settings_context_changed" end
	commit(match, candidate, configuration)
	return true
end

function minigames.ReleaseConfiguration(match)
	match.levelSnapshot, match.levelRuntime, match.settings, match.settingsRevision = nil, nil, nil, nil
	match.pk3Map = nil
	if match.ClearLevel then match:ClearLevel() end
end

if not SERVER then return end

function minigames.PlacePK3Level(match, map)
	local id = match.scenarioId
	local source = match.levelSnapshot.provenance
	local configuration, projection = minigames.ValidateConfiguration(id, {
		rules = match.settings, revision = match.settingsRevision,
		level = {document = levels.BuildPK3Document(id, source, map), provenance = source},
	})
	if not configuration then return false, projection end

	local candidate, reason = prepare(id, match.scenario, configuration, projection)
	if not candidate then return false, reason end
	commit(match, candidate, configuration)
	return true
end

local function updateContext(id, instanceId, expectedRevision, class)
	local match = minigames.GetActive()
	if instanceId == 0 then
		if match then return nil, "settings_context_changed" end
	elseif not match or match.id ~= instanceId or match.scenarioId ~= id then
		return nil, "settings_context_changed"
	elseif match.state ~= "registration" or match.starting then
		return nil, "settings_read_only"
	end
	if not class then return nil, "unknown_scenario" end
	if not matchesClass(id, class, match) then return nil, "settings_context_changed" end
	if not validRevision(expectedRevision) or expectedRevision ~= minigames.GetConfigurationRevision(match) then return nil, "settings_stale_revision" end
	return match or false
end

local function applyUpdate(id, instanceId, revision, makeConfiguration)
	local class = minigames.scenarios[id]
	local match, reason = updateContext(id, instanceId, revision, class)
	if match == nil then return nil, reason end
	local nextRevision = match and match.settingsRevision + 1 or (settings.revision + 1) % 4294967296
	if match and nextRevision > maxInstanceRevision then return nil, "settings_revision_exhausted" end
	local configuration, projection = makeConfiguration(match, nextRevision)
	if not configuration then return nil, projection end
	if match and configuration.rules.common.maxPlayers < #match.players then return nil, "common.maxPlayers: fewer than registered players" end
	local valid
	valid, reason = minigames.ValidateSettingsAssets(table.Copy(configuration.rules))
	if not valid then return nil, reason end
	local candidate, capacity = prepare(id, class, configuration, projection, match ~= false)
	if not candidate then return nil, capacity end

	local source = class.levelProfile and {kind = "builtin", id = class.defaultLevelId} or nil
	-- Custom-level capacity must not invalidate the next round's builtin configuration.
	local presetCompatible = minigames.BuildConfiguration(id, {rules = configuration.rules, source = source}, 0)

	-- All scenario callbacks must finish before checking the live registration one last time.
	local current
	current, reason = updateContext(id, instanceId, revision, class)
	if current == nil or current ~= match then return nil, reason or "settings_context_changed" end
	if current and capacity < #current.players then return nil, "common.maxPlayers: fewer than registered players" end

	if match then commit(match, candidate, configuration) end
	if presetCompatible then settings.configs[id] = table.Copy(configuration.rules) end

	minigames.ConfigurationContextChanged()
	return copy(configuration)
end

function minigames.UpdateSettings(id, instanceId, rules, revision)
	return applyUpdate(id, instanceId, revision, function(match, nextRevision)
		local current, reason = minigames.GetConfiguration(id, match or nil)
		if not current then return nil, reason end
		return minigames.ValidateConfiguration(id, {rules = rules, level = current.level, revision = nextRevision})
	end)
end

function minigames.UpdateConfiguration(id, instanceId, revision, request)
	if instanceId == 0 then return nil, "settings_local_level_draft" end
	local configuration, reason = applyUpdate(id, instanceId, revision, function(_, nextRevision)
		return minigames.BuildConfiguration(id, request, nextRevision)
	end)
	if configuration and minigames.PK3 and minigames.PK3.SyncRoster then minigames.PK3.SyncRoster(minigames.GetActive()) end
	return configuration, reason
end

