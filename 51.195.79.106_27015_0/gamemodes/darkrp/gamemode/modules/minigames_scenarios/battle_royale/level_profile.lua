-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/battle_royale/level_profile.lua
local levels = DarkRP.Minigames.Levels
local boundary = DarkRP.Minigames.ArenaBoundary

return {
	components = {brArena = boundary.VisualFields, brSpawn = {order = true}},
	roles = {brArena = true, brSpawn = true},
	editorKinds = {
		{kind = "brArena", title = "BR Arena", polygon = true, single = true,
			inspector = boundary.VisualInspector, getPolygonCaps = boundary.GetPolygonCaps},
		{kind = "brSpawn", title = "BR Spawn", ordered = true},
		{kind = "duplicate", title = "Duplicate"},
	},
	Compile = function(context)
		local arena, arenaId, boundaryVisuals
		for _, entityId in ipairs(context.graph.ids) do
			local components = context.graph.entities[entityId].components
			local path = "entity " .. entityId
			if components.polygonVolume then
				assert(components.brArena, path .. ".polygonVolume: requires brArena")
			end

			if components.brArena then
				assert(not arenaId, path .. ".brArena: expected at most one arena")
				assert(components.polygonVolume, path .. ".brArena: requires polygonVolume")
				arena, arenaId = context.volumes[entityId], entityId
				assert(arena, path .. ".polygonVolume: missing compiled volume")
				boundaryVisuals = boundary.CompileVisuals(components.brArena, path .. ".brArena")
			end
		end

		assert(context.draft or arenaId, "brArena: expected exactly one arena")
		local spawns = {}
		-- The dummy's built-in arena may be empty; authored spawn order still stays contiguous.
		for _, spawn in ipairs(levels.Ordered(context, "brSpawn", 0, 64)) do
			local path = "entity " .. spawn.id .. ".brSpawn"
			local authoredAngles = spawn.entity.components.transform.ang
			assert(not authoredAngles or authoredAngles.r == 0, path .. ".angles.roll: authored roll must be zero")
			assert(math.abs((spawn.ang.r + 180) % 360 - 180) <= .0001, path .. ".angles.roll: world roll must be zero")
			assert(context.draft or not arena or arena:Contains(spawn.pos), path .. ".pos: outside arena")
			for _, previous in ipairs(spawns) do
				assert(spawn.pos:DistToSqr(previous.pos) >= 1, path .. ".pos: spawn positions must be at least 1 unit apart")
			end

			table.insert(spawns, {pos = Vector(spawn.pos), angles = Angle(spawn.ang.p, spawn.ang.y, 0)})
		end

		return {map = context.descriptor.map, arena = arena, spawns = spawns, boundaryVisuals = boundaryVisuals}
	end,
}

