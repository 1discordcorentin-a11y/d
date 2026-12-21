-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/deathmatch/level_profile.lua
local minigames = DarkRP.Minigames
local Levels = minigames.Levels
local boundary = minigames.ArenaBoundary
local minDelay, maxDelay = 1, 300
local maxPickups = 32
local itemClasses = {"item_healthkit", "item_healthvial", "item_battery"}

local function pickupKind(kind, title)
	local choices = {}
	for _, className in ipairs(itemClasses) do
		table.insert(choices, {label = className, value = className})
	end
	local weapon = kind == "weaponSpawn"
	return {kind = kind, title = title, defaults = {class = weapon and "weapon_pistol" or itemClasses[1], delay = 15}, inspector = {
		class = {label = "Class", choices = weapon and function() return minigames.GetWeaponChoices() end or choices, searchable = weapon},
		delay = {label = "Respawn Delay (s)", number = {min = minDelay, max = maxDelay, interval = 1}},
	}}
end

return {
	components = {dmArena = boundary.VisualFields, dmSpawn = {order = true, team = true},
		weaponSpawn = {class = true, delay = true}, itemSpawn = {class = true, delay = true}},
	roles = {dmArena = true, dmSpawn = true, weaponSpawn = true, itemSpawn = true},
	editorKinds = {
		{kind = "dmArena", title = "DM Arena", polygon = true, single = true,
			inspector = boundary.VisualInspector, getPolygonCaps = boundary.GetPolygonCaps},
		{kind = "dmSpawn", title = "DM Spawn", ordered = true, defaults = {team = 0}, inspector = {
			team = {label = "Team", default = 0, choices = {{label = "Team 0 (default)", value = 0}, {label = "Team 1", value = 1}}},
		}},
		pickupKind("weaponSpawn", "Weapon Spawn"),
		pickupKind("itemSpawn", "Item Spawn"),
		{kind = "duplicate", title = "Duplicate"},
	},
	Compile = function(context)
		local arena, arenaId, boundaryVisuals
		for _, entityId in ipairs(context.graph.ids) do
			local components = context.graph.entities[entityId].components
			local path = "entity " .. entityId
			if components.polygonVolume then
				assert(components.dmArena, path .. ".polygonVolume: requires dmArena")
			end

			if components.dmArena then
				assert(not arenaId, path .. ".dmArena: expected at most one arena")
				assert(components.polygonVolume, path .. ".dmArena: requires polygonVolume")
				arena, arenaId = context.volumes[entityId], entityId
				assert(arena, path .. ".polygonVolume: missing compiled volume")
				assert(#arena.vertices >= 3 and #arena.vertices <= 64, path .. ".polygonVolume.vertices: expected 3..64 vertices")
				boundaryVisuals = boundary.CompileVisuals(components.dmArena, path .. ".dmArena")
			end
		end

		assert(context.draft or arenaId, "dmArena: expected exactly one arena")
		local spawns = {}
		for _, spawn in ipairs(Levels.Ordered(context, "dmSpawn", 2, 64)) do
			local path = "entity " .. spawn.id .. ".dmSpawn"
			local authoredAngles = spawn.entity.components.transform.ang
			assert(not authoredAngles or authoredAngles.r == 0, path .. ".angles.roll: authored roll must be zero")
			-- Native parent composition can leave tiny roll residue on an upright spawn.
			assert(math.abs((spawn.ang.r + 180) % 360 - 180) <= .0001, path .. ".angles.roll: world roll must be zero")
			assert(context.draft or not arena or arena:Contains(spawn.pos), path .. ".pos: outside arena")
			for _, previous in ipairs(spawns) do
				assert(spawn.pos:DistToSqr(previous.pos) >= 1, path .. ".pos: spawn positions must be at least 1 unit apart")
			end

			local team = spawn.data.team
			assert(team == nil or team == 0 or team == 1, path .. ".team: expected 0 or 1")
			table.insert(spawns, {pos = Vector(spawn.pos), angles = Angle(spawn.ang.p, spawn.ang.y, 0), team = team or 0})
		end

		local pickups = {}
		for _, entityId in ipairs(context.graph.ids) do
			local components = context.graph.entities[entityId].components
			local role = components.weaponSpawn and "weaponSpawn" or components.itemSpawn and "itemSpawn"
			if role then
				local data, transform = components[role], context.transforms[entityId]
				local path = "entity " .. entityId .. "." .. role
				assert(#pickups < maxPickups, "Pickup spawns: expected at most " .. maxPickups .. " points")
				if role == "weaponSpawn" then
					assert(minigames.Settings.IsIdentifier(data.class), path .. ".class: invalid weapon class")
					if SERVER then
						local definition = minigames.GetWeaponDefinition(data.class)
						assert(definition, path .. ".class: unavailable weapon " .. data.class)
					end
				else
					assert(table.iHasValue(itemClasses, data.class), path .. ".class: not on the whitelist")
				end
				assert(DarkRP.SceneDocument.IsFinite(data.delay) and data.delay >= minDelay and data.delay <= maxDelay
					and data.delay % 1 == 0, path .. ".delay: expected integer seconds in " .. minDelay .. ".." .. maxDelay)
				assert(context.draft or arena:Contains(transform.pos), path .. ".pos: outside arena")
				table.insert(pickups, {class = data.class, delay = data.delay, pos = Vector(transform.pos),
					ang = Angle(transform.ang)})
			end
		end
		return {map = context.descriptor.map, arena = arena, spawns = spawns, pickups = pickups, boundaryVisuals = boundaryVisuals}
	end,
}

