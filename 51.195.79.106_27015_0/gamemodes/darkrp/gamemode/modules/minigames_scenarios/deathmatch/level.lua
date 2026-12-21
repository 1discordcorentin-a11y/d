-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/level.lua
local entities = {
	[10] = {
		name = "Level", parent = 0,
		components = {
			eventLevel = {version = 1, scenarioId = "deathmatch", map = "rp_rockford_nx_build500", name = "Rockford Rooftop"},
		},
	},
	[100] = {
		name = "Rooftop Arena", parent = 0,
		components = {
			transform = {pos = Vector(0, 0, 432), ang = Angle()},
			polygonVolume = {vertices = {110, 120, 130, 140}, minHeight = 0, maxHeight = 176},
			dmArena = {drawFloor = true, drawCeiling = false},
		},
	},
}

for index, pos in ipairs({
	Vector(-8896, -1984, 0), Vector(-6912, -1984, 0),
	Vector(-6912, -576, 0), Vector(-8896, -576, 0),
}) do
	entities[100 + index * 10] = {
		name = "Arena Vertex " .. index, parent = 100,
		components = {transform = {pos = pos, ang = Angle()}},
	}
end

local center = Vector(-7904, -1280, 520)
for order, pos in ipairs({
	Vector(-8736, -1824, 450), Vector(-7072, -1824, 450),
	Vector(-7072, -736, 450), Vector(-8736, -736, 450),
	Vector(-8736, -1280, 450), Vector(-7072, -1280, 450),
}) do
	-- This roof traces to Z=448.03125; legacy placement added two units before aiming.
	local ang = (center - Vector(pos.x, pos.y, 450.03125)):Angle()
	ang.r = 0
	entities[200 + order * 10] = {
		name = "Spawn " .. order, parent = 0,
		components = {transform = {pos = pos, ang = ang}, dmSpawn = {order = order}},
	}
end

return {entities = entities}

