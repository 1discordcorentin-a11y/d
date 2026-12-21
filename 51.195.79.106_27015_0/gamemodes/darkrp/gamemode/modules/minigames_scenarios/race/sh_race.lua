-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/race/sh_race.lua
local minigames = DarkRP.Minigames
if minigames.active and minigames.active.scenarioId == "race" then minigames.active:Finish("reload") end

local Race = minigames.scenarios.race or class(minigames.Scenario)
assert(Race.parent == minigames.Scenario, "Race must inherit Scenario")
Race.laps = 1
Race.countdown = 5
Race.timeout = 300
Race.botCount = 1
Race.minPlayers = 1
Race.maxPlayers = 8
Race.static.capacity = 8
Race.static.defaultLevelId = "rockford_city"

Race.static.settingsDefaults = {
	scenarioId = "race",
	common = {minPlayers = 1, maxPlayers = 8, botCount = 1, music = "shuffle"},
	scenario = {laps = 1, countdown = 5, duration = 300, vehicleClass = "bmwm5e60tdm"},
}

if CLIENT then
	function Race.static:AddSettingsFields(form)
		form:AddScenarioField("laps", 1, 100)
		form:AddScenarioField("countdown", 0, 60)
		form:AddScenarioField("duration", 10, 7200)
		form:AddScenarioField("vehicleClass")
	end
end

function Race.static.ValidateSettings(config)
	local rules, settings = config.scenario, minigames.Settings
	if not settings.IsInteger(rules.laps, 1, 100) then return false, "scenario.laps: expected integer 1-100" end
	if not settings.IsInteger(rules.countdown, 0, 60) then return false, "scenario.countdown: expected integer 0-60" end
	if not settings.IsInteger(rules.duration, 10, 7200) then return false, "scenario.duration: expected integer 10-7200" end
	if not settings.IsIdentifier(rules.vehicleClass) then return false, "scenario.vehicleClass: invalid identifier" end
	return true
end

local function finite(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function copyVector(value)
	assert(finite(value.x) and finite(value.y) and finite(value.z), "invalid vector")
	return Vector(value.x, value.y, value.z)
end

local function arrayCount(values)
	assert(type(values) == "table", "missing array")
	local count = 0
	for index in pairs(values) do
		assert(finite(index) and index % 1 == 0 and index >= 1, "invalid array index")
		count = count + 1
	end

	assert(count >= 2 and count <= 64, "invalid array count")
	for index = 1, count do assert(values[index] ~= nil, "sparse array") end
	return count
end

local function copyLevelRuntime(projection)
	local success, runtime = pcall(function()
		assert(type(projection) == "table" and type(projection.map) == "string" and projection.map ~= "", "missing map")
		local result = {map = projection.map, spawns = {}, gates = {}}
		for index = 1, arrayCount(projection.spawns) do
			local spawn = projection.spawns[index]
			local angles = spawn.angles
			assert(finite(angles.p) and finite(angles.y) and finite(angles.r), "invalid angles")
			result.spawns[index] = {pos = copyVector(spawn.pos), angles = Angle(angles.p, angles.y, angles.r)}
		end

		for index = 1, arrayCount(projection.gates) do
			local gate = projection.gates[index]
			assert(finite(gate.approachDistance) and finite(gate.exitDistance), "invalid gate distances")
			result.gates[index] = {
				a = copyVector(gate.a), b = copyVector(gate.b), normal = copyVector(gate.normal),
				direction = copyVector(gate.direction), roadPoint = copyVector(gate.roadPoint),
				approachDistance = gate.approachDistance, exitDistance = gate.exitDistance,
			}
		end

		return result
	end)
	if not success then return nil, "level: invalid compiled Race projection: " .. tostring(runtime) end

	return runtime
end

function Race.static.ValidateLevelSettings(config, projection)
	local runtime, reason = copyLevelRuntime(projection)
	if not runtime then return false, reason end
	if config.common.maxPlayers > #runtime.spawns then return false, "common.maxPlayers: exceeds spawn count" end

	return true
end

function Race:ApplySettings(config)
	local runtime, reason = copyLevelRuntime(self.levelRuntime)
	if not runtime then return false, reason end
	if config.common.maxPlayers > #runtime.spawns then return false, "common.maxPlayers: exceeds spawn count" end

	local common, scenario = config.common, config.scenario
	runtime.vehicleClass = scenario.vehicleClass
	local vehicleMins, vehicleMaxs

	if SERVER then
		local definition = list.Get("Vehicles")[scenario.vehicleClass]
		if not definition then return false, "missing_vehicle" end
		local probe = ents.Create("prop_dynamic")
		if not IsValid(probe) then return false, "missing_vehicle" end

		local success, mins, maxs = pcall(function()
			probe:SetModel(definition.Model)
			return probe:GetModelBounds()
		end)
		probe:Remove()
		if not success or not mins or not maxs then return false, "missing_vehicle" end

		for _, axis in ipairs({"x", "y", "z"}) do
			if not (mins[axis] > -math.huge and maxs[axis] < math.huge and mins[axis] < maxs[axis]) then
				return false, "missing_vehicle"
			end
		end

		vehicleMins = Vector(mins.x, mins.y, mins.z)
		vehicleMaxs = Vector(maxs.x, maxs.y, maxs.z)
	end

	if SERVER then self.vehicleMins, self.vehicleMaxs = vehicleMins, vehicleMaxs end

	self.minPlayers, self.maxPlayers, self.botCount = common.minPlayers, common.maxPlayers, common.botCount
	self.laps, self.countdown, self.timeout = scenario.laps, scenario.countdown, scenario.duration
	self.vehicleClass, self.track = scenario.vehicleClass, runtime
	return true
end

function Race:ClearLevel()
	self.track, self.vehicleMins, self.vehicleMaxs = nil, nil, nil
end

function Race:GetRouteWaypoints(firstGate, pos)
	firstGate = firstGate or 1
	local waypoints = {}
	for index = firstGate, #self.track.gates do
		local gate = self.track.gates[index]
		-- Cross within the gate on its directed road lane, not on the centre divider.
		local crossing = gate.roadPoint - gate.normal * (gate.roadPoint - gate.a):Dot(gate.normal)
		local approach = crossing - gate.normal * (gate.approachDistance or 180)
		local exit = crossing + gate.normal * (gate.exitDistance or 180)
		-- Once inside this gate's approach, keep guiding through it, not back
		-- to a waypoint already behind the car on a one-way road.
		if index ~= firstGate or not pos or (pos - approach):Dot(gate.normal) < 0
			or not Race.CrossedGate(gate, pos, exit) then
			table.insert(waypoints, approach)
		end

		table.insert(waypoints, exit)
	end

	return waypoints
end

-- Sweep the vehicle centre through the finite vertical gate, not a radius around it.
function Race.static.CrossedGate(gate, previous, current)
	local before = (previous - gate.a):Dot(gate.normal)
	local after = (current - gate.a):Dot(gate.normal)
	if before > 0 or after <= 0 then return end

	local fraction = -before / (after - before)
	local hit = previous + (current - previous) * fraction
	local edge = gate.b - gate.a
	local lengthSquared = edge.x * edge.x + edge.y * edge.y
	if lengthSquared <= 0 then return end

	local along = ((hit.x - gate.a.x) * edge.x + (hit.y - gate.a.y) * edge.y) / lengthSquared
	if along < 0 or along > 1 then return end

	local ground = gate.a.z + (gate.b.z - gate.a.z) * along
	if hit.z < ground - 32 or hit.z > ground + 160 then return end

	return fraction
end

minigames.Register("race", Race)

