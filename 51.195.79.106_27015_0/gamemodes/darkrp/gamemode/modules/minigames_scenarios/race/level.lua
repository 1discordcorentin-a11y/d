-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/race/level.lua
local entities = {
	[10] = {
		name = "Level", parent = 0,
		components = {
			eventLevel = {version = 1, scenarioId = "race", map = "rp_rockford_nx_build500", name = "Rockford City"},
		},
	},
}

for row = 0, 3 do
	for column, x in ipairs({-6843, -6596}) do
		local order = row * 2 + column
		entities[100 + order * 10] = {
			name = "Grid " .. order, parent = 0,
			components = {
				transform = {pos = Vector(x, -5030 - row * 340, 8), ang = Angle(0, 0, 0)},
				raceSpawn = {order = order},
			},
		}
	end
end

for order, gate in ipairs({
	{
		a = Vector(-7281.569336, -2620.304199, .03125), b = Vector(-7282.723633, -2113.830322, .03125),
		yaw = 180, roadPoint = Vector(-7296, -2256, 0), approachDistance = 180, exitDistance = 180,
	},
	{
		a = Vector(-8995.767578, -2736.998535, .03125), b = Vector(-9466.943359, -2729.529297, .03125),
		yaw = -90, roadPoint = Vector(-9360, -2752, 0), approachDistance = 64, exitDistance = 180,
	},
	{
		a = Vector(-7105.830078, -6607.317871, .03125), b = Vector(-7101.210449, -7031.457031, .031219),
		yaw = 0, roadPoint = Vector(-6976, -6928, 0), approachDistance = 180, exitDistance = 64,
	},
	{
		a = Vector(-6971.749512, -4811.802734, .03125), b = Vector(-6470.327148, -4809.402344, .03125),
		yaw = 90, roadPoint = Vector(-6592, -6256, 0), approachDistance = 180, exitDistance = 180,
	},
}) do
	local ownerId = order * 1000
	local ang = Angle(0, gate.yaw, 0)
	entities[ownerId] = {
		name = order == 4 and "Finish Gate" or "Gate " .. order, parent = 0,
		components = {
			transform = {pos = gate.a, ang = ang},
			raceGate = {
				order = order, a = ownerId + 10, b = ownerId + 20, roadPoint = ownerId + 30,
				approachDistance = gate.approachDistance, exitDistance = gate.exitDistance,
			},
		},
	}

	for pointIndex, field in ipairs({"a", "b", "roadPoint"}) do
		local pos = WorldToLocal(gate[field], Angle(), gate.a, ang)
		entities[ownerId + pointIndex * 10] = {
			name = "Gate " .. order .. " " .. field, parent = ownerId,
			components = {transform = {pos = pos, ang = Angle()}},
		}
	end
end

return {entities = entities}

