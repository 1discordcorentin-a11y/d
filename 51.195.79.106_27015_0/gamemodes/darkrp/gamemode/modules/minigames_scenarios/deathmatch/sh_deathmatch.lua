-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/sh_deathmatch.lua
local minigames = DarkRP.Minigames

local BaseCombatScenario = assert(DarkRP.MinigamesScenarios.BaseCombatScenario, "Load the combat base before the Deathmatch class")
local Deathmatch = minigames.scenarios.deathmatch or class(BaseCombatScenario)
assert(Deathmatch.parent == BaseCombatScenario, "Deathmatch must inherit the combat base")

function Deathmatch.static.FinishOnReload()
	local match = minigames.active
	local scenario = match and match.scenario
	while scenario do
		if scenario == Deathmatch then return match:Finish("reload") end
		scenario = scenario.parent
	end
end

Deathmatch.FinishOnReload()

Deathmatch.static.capacity = 6
Deathmatch.static.isDefaultScenario = true
Deathmatch.static.defaultLevelId = "rockford_rooftop"
Deathmatch.static.levelScenarioId = "deathmatch"
Deathmatch.static.settingsDefaults = {
	scenarioId = "deathmatch",
	common = {minPlayers = 1, maxPlayers = 6, botCount = 5, music = "shuffle"},
	scenario = BaseCombatScenario.RuleDefaults({
		killLimit = 10, duration = 180, weaponClasses = {"nxw_m4a1", "nxw_glock", "nxw_dv2"}, attachments = {},
	}),
}

if CLIENT then
	function Deathmatch.static:AddSettingsFields(form)
		BaseCombatScenario.AddSettingsFields(self, form)
		form:AddScenarioField("killLimit", 1, 1000, self.killLimitSettingLabel)
		form:AddScenarioField("duration", 10, 3600)
		form:AddScenarioList("weaponClasses", 1)
		form:AddScenarioList("attachments", 0, 32)
	end
end

function Deathmatch.static.NormalizeSettings(data)
	local normalized = BaseCombatScenario.NormalizeSettings(data)
	local scenario = type(normalized) == "table" and normalized.scenario
	if type(scenario) ~= "table" then return data end
	local legacyWeapon = scenario.weaponClasses == nil and type(scenario.weaponClass) == "string"
	if not legacyWeapon and scenario.attachments ~= nil then return normalized end

	if data == normalized then
		normalized = table.CopyShallow(data)
		normalized.scenario = table.CopyShallow(scenario)
	end

	data = normalized
	scenario = data.scenario
	if legacyWeapon then
		scenario.weaponClasses = {scenario.weaponClass}
		scenario.weaponClass = nil
	end

	if scenario.attachments == nil then scenario.attachments = {} end
	return data
end

local function validateList(value, name, minimum, maximum)
	if type(value) ~= "table" or getmetatable(value) ~= nil then return false, name .. ": expected list" end
	local count = 0
	for index in pairs(value) do
		if not minigames.Settings.IsInteger(index, 1, maximum or math.huge) then return false, name .. ": invalid list index" end
		count = count + 1
	end
	if count < minimum then return false, name .. ": list too short" end
	for index = 1, count do
		if not minigames.Settings.IsIdentifier(value[index]) then return false, name .. "[" .. index .. "]: invalid identifier" end
	end
	return true
end

function Deathmatch.static.ValidateLoadoutSettings(config)
	local rules = config.scenario
	local valid, reason = BaseCombatScenario.ValidateSettings(config)
	if not valid then return false, reason end
	if not minigames.Settings.IsInteger(rules.duration, 10, 3600) then return false, "scenario.duration: expected integer 10-3600" end
	valid, reason = validateList(rules.weaponClasses, "scenario.weaponClasses", 1)
	if not valid then return false, reason end
	return validateList(rules.attachments, "scenario.attachments", 0, 32)
end

function Deathmatch.static.ValidateSettings(config)
	if not minigames.Settings.IsInteger(config.scenario.killLimit, 1, 1000) then return false, "scenario.killLimit: expected integer 1-1000" end
	return Deathmatch.ValidateLoadoutSettings(config)
end

local function finite(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function structured(value)
	local kind = type(value)
	return kind == "table" or kind == "userdata" or kind == "Vector" or kind == "Angle"
end

local function copyLevelRuntime(projection)
	if type(projection) ~= "table" or type(projection.map) ~= "string" or projection.map == ""
		or type(projection.arena) ~= "table" or type(projection.spawns) ~= "table" then
		return nil, "level: compiled Deathmatch projection required"
	end

	local source = projection.arena
	if not structured(source.mins) or not structured(source.maxs) then return nil, "level.arena: missing bounds" end

	local arena, reason = BaseCombatScenario.BuildArena(source)
	if not arena then return nil, reason end

	local count = 0
	for index in pairs(projection.spawns) do
		if not finite(index) or index % 1 ~= 0 or index < 1 then return nil, "level.spawns: invalid array" end

		count = count + 1
	end

	if count < 2 or count > 64 then return nil, "level.spawns: expected 2 to 64 spawns" end

	local positions, angles = {}, {}
	for index = 1, count do
		local spawn = projection.spawns[index]
		if type(spawn) ~= "table" or not spawn.pos or not spawn.angles then return nil, "level.spawns: missing position or angles" end

		local pos, angle = spawn.pos, spawn.angles
		if not arena:Contains(pos) then return nil, "level.spawns: outside arena or invalid position" end
		if not structured(angle) or not finite(angle.p) or not finite(angle.y) or not finite(angle.r) then
			return nil, "level.spawns: invalid angles"
		end

		positions[index] = Vector(pos.x, pos.y, pos.z)
		angles[index] = Angle(angle.p, angle.y, angle.r)
	end

	return arena, positions, angles
end

function Deathmatch.static.ValidateLevelSettings(config, projection)
	local arena, reason = copyLevelRuntime(projection)
	if not arena then return false, reason end
	if config.common.maxPlayers > #projection.spawns then return false, "common.maxPlayers: exceeds spawn count" end

	return true
end

function Deathmatch:ApplySettings(config)
	local arena, positions, angles = copyLevelRuntime(self.levelRuntime)
	if not arena then return false, positions end
	if config.common.maxPlayers > #positions then return false, "common.maxPlayers: exceeds spawn count" end

	local common, scenario = config.common, config.scenario
	self.minPlayers, self.maxPlayers, self.botCount = common.minPlayers, common.maxPlayers, common.botCount
	self.killLimit, self.timeout = scenario.killLimit, scenario.duration
	self.weaponClasses = table.iCopyShallow(scenario.weaponClasses)
	self.attachments = table.iCopyShallow(scenario.attachments)
	self.arena = arena
	self.arenaMins, self.arenaMaxs = arena:GetBounds()
	self.arenaCenter = (self.arenaMins + self.arenaMaxs) * .5
	self.arenaRadius = math.sqrt(self.arenaCenter:DistToSqr(self.arenaMaxs))
	self.spawnPositions, self.spawnAngles = positions, angles
	return true
end

function Deathmatch:StartCommand(pl, cmd)
	if not pl:GetNWBool("match_" .. self.scenarioId) then return end
	if pl:Alive() and not pl:GetNWBool("match_round_ending") then return end

	-- Both realms must suppress the same input or weapon prediction replays shots.
	cmd:ClearMovement()
	cmd:ClearButtons()
end

function Deathmatch:ClearLevel()
	self.arena, self.arenaMins, self.arenaMaxs, self.arenaCenter, self.arenaRadius = nil, nil, nil, nil, nil
	self.spawnPositions, self.spawnAngles = nil, nil
end

minigames.Register("deathmatch", Deathmatch)

