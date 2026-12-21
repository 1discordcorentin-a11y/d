-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/race/level_profile.lua
local Levels = DarkRP.Minigames.Levels

return {
	components = {
		raceSpawn = {order = true},
		raceGate = {order = true, a = true, b = true, roadPoint = true, approachDistance = true, exitDistance = true},
	},
	roles = {raceSpawn = true, raceGate = true},
	editorKinds = {
		{kind = "raceSpawn", title = "Race Spawn", ordered = true, rulePreview = true},
		{kind = "raceGate", title = "Race Gate", ordered = true,
			points = {
				{field = "a", name = "A", pos = Vector(0, -128, 0)},
				{field = "b", name = "B", pos = Vector(0, 128, 0)},
				{field = "roadPoint", name = "Road Point", pos = Vector()},
			},
			fields = {approachDistance = 180, exitDistance = 180},
		},
		{kind = "duplicate", title = "Duplicate"},
	},
	Compile = function(context)
		local spawns, gates = {}, {}
		for _, spawn in ipairs(Levels.Ordered(context, "raceSpawn", 2, 64)) do
			for _, previous in ipairs(spawns) do
				assert(spawn.pos:DistToSqr(previous.pos) >= 1,
					"entity " .. spawn.id .. ".raceSpawn.pos: spawn positions must be at least 1 unit apart")
			end

			table.insert(spawns, {pos = Vector(spawn.pos), angles = Angle(spawn.ang)})
		end

		for _, gate in ipairs(Levels.Ordered(context, "raceGate", 2, 64)) do
			local path = "entity " .. gate.id .. ".raceGate"
			local a = Levels.Point(context, gate.id, gate.data.a, "raceGate.a")
			local b = Levels.Point(context, gate.id, gate.data.b, "raceGate.b")
			local roadPoint = Levels.Point(context, gate.id, gate.data.roadPoint, "raceGate.roadPoint")
			local x, y = b.x - a.x, b.y - a.y
			local length = math.sqrt(x * x + y * y)
			assert(length >= 1, path .. ".a/b: XY edge must be at least 1 unit long")
			local direction = gate.ang:Forward()
			local directionLength = math.sqrt(direction.x * direction.x + direction.y * direction.y)
			assert(directionLength >= .01, path .. ".transform.ang: forward must have a horizontal direction")
			direction = Vector(direction.x / directionLength, direction.y / directionLength, 0)
			local normal = Vector(-y / length, x / length, 0)
			local alignment = normal:Dot(direction)
			assert(math.abs(alignment) >= .0001, path .. ".transform.ang: forward is parallel to the gate edge")
			if alignment < 0 then normal = -normal end

			local distances = {}
			for _, field in ipairs({"approachDistance", "exitDistance"}) do
				local distance = gate.data[field]
				if distance == nil then distance = 180 end
				assert(type(distance) == "number" and distance == distance and distance >= 1 and distance <= 4096,
					path .. "." .. field .. ": expected a finite number in 1..4096")
				distances[field] = distance
			end

			table.insert(gates, {
				a = a, b = b, roadPoint = roadPoint, normal = normal, direction = direction,
				approachDistance = distances.approachDistance, exitDistance = distances.exitDistance,
			})
		end

		return {map = context.descriptor.map, spawns = spawns, gates = gates}
	end,
}

