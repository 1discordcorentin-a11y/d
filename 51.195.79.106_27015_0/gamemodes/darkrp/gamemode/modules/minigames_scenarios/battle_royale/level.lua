-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/battle_royale/level.lua
local entities = {
	[10] = {
		name = "Level", parent = 0,
		components = {
			eventLevel = {version = 1, scenarioId = "battle_royale", map = "rp_rockford_nx_build500", name = "Rockford Battle Royale"},
		},
	},
	[100] = {
		name = "BR Arena", parent = 0,
		components = {
			transform = {pos = Vector(), ang = Angle()},
			polygonVolume = {vertices = {}, minHeight = -1024, maxHeight = 11136},
			brArena = {drawFloor = true, drawCeiling = false},
		},
	},
}

-- pubg_barrier/data.lua corner points; closure follows rules/08_event_border.md in battleroyale-handoff.
-- Terrain-only samples are omitted: the arena is a closed prism, not the original open wall mesh.
for index, pos in ipairs({
	Vector(-15359.0, 4131.7),
	Vector(-14587.7, 4131.7),
	Vector(-13448.9, 4131.7),
	Vector(-12310.7, 4131.7),
	Vector(-11506.3, 3327.3),
	Vector(-10368.2, 3327.3),
	Vector(-9229.4, 3327.3),
	Vector(-8090.6, 3327.3),
	Vector(-6951.8, 3327.3),
	Vector(-5813.0, 3327.3),
	Vector(-4674.5, 3327.3),
	Vector(-3688.6, 2758.1),
	Vector(-2884.3, 1953.8),
	Vector(-2884.3, 815.3),
	Vector(-2884.3, -323.5),
	Vector(-2884.3, -1461.9),
	Vector(-2713.0, -2608.5),
	Vector(-2712.9, -3727.0),
	Vector(-2712.9, -4865.8),
	Vector(-2712.8, -6004.6),
	Vector(-2712.8, -7143.4),
	Vector(-2712.8, -8282.2),
	Vector(-2712.7, -9421.0),
	Vector(-2712.7, -10559.4),
	Vector(-2143.8, -11544.7),
	Vector(-1022.8, -11742.4),
	Vector(115.6, -11742.4),
	Vector(1254.4, -11742.5),
	Vector(2393.2, -11742.4),
	Vector(3531.6, -11742.3),
	Vector(4517.2, -12311.3),
	Vector(5655.5, -12311.3),
	Vector(6793.8, -12311.3),
	Vector(7928.7, -12212.0),
	Vector(9049.9, -12014.3),
	Vector(10161.4, -11767.9),
	Vector(11224.6, -11359.7),
	Vector(12287.1, -10951.9),
	Vector(13272.9, -11521.0),
	Vector(14259.1, -12090.4),
	Vector(15245.3, -12659.8),
	Vector(16231.5, -13229.2),
	-- Extend east, then around the north edge, back to the western endpoint.
	Vector(16384, -13229.2),
	Vector(16384, 16384),
	Vector(-16384, 16384),
	Vector(-16384, 4131.7),
}) do
	local id = 100 + index * 10
	entities[id] = {
		name = "Arena Vertex " .. index, parent = 100,
		components = {transform = {pos = pos, ang = Angle()}},
	}
	table.insert(entities[100].components.polygonVolume.vertices, id)
end

entities[561] = {
	name = "BR Spawn", parent = 0,
	components = {
		transform = {pos = Vector(8335.169921875, 3383.922607421875, 1544.031005859375), ang = Angle(0, 1.526320219039917, 0)},
		brSpawn = {order = 1},
	},
}
entities[562] = {
	name = "BR Spawn", parent = 0,
	components = {
		transform = {pos = Vector(8929.6201171875, 3217.322998046875, 1544.0308837890625), ang = Angle(0, -178.47354125976563, 0)},
		brSpawn = {order = 2},
	},
}
entities[563] = {
	name = "BR Spawn", parent = 0,
	components = {
		transform = {pos = Vector(8944.748046875, 3926.7783203125, 1544.0311279296875), ang = Angle(0, -126.07343292236328, 0)},
		brSpawn = {order = 3},
	},
}

return {entities = entities}

