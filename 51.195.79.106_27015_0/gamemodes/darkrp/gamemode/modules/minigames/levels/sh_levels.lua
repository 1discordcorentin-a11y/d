-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/sh_levels.lua
local minigames = DarkRP.Minigames
minigames.Levels = minigames.Levels or {catalog = {}}
local levels = minigames.Levels

local document = DarkRP.SceneDocument
local codec = document.Codec
local commonComponents = {
	transform = {pos = true, ang = true},
	duplicate = {path = true, sha1 = true},
	eventLevel = {version = true, scenarioId = true, map = true, name = true},
	polygonVolume = {vertices = true, minHeight = true, maxHeight = true},
}
local graphLimits = {maxEntities = 512, maxDepth = 16, maxId = 2147483647, maxPolygonVertices = 64}
local duplicateFlags = {"originalPosition", "originalAngles", "destructible", "stability"}
local duplicateTransform = {pos = true, ang = true}
for _, flag in ipairs(duplicateFlags) do duplicateTransform[flag] = true end
local duplicateRoot = "adv_duplicator/"
levels.DuplicateSnapshotDir = "minigame_duplicates"
local devices = {CON = true, PRN = true, AUX = true, NUL = true, ["CONIN$"] = true, ["CONOUT$"] = true}
local rockfordPrefix = "rp_rockford_nx"
levels.MaxWireBytes = 32768
levels.MaxFileBytes = 262144
levels.MaxDuplicatePlacements = 32

function levels.IsDuplicateLibraryPath(relative)
	if type(relative) ~= "string" or #relative == 0 or #relative > 512 or relative:sub(1, 1) == "/" or relative:sub(-1) == "/" then return false end
	if relative:find("//", 1, true) or relative:find('[%c\\:*?"<>|~]') or not utf8.len(relative) then return false end

	for segment in relative:gmatch("[^/]+") do
		if #segment > 255 or segment:match("^[ .]") or segment:match("[ .]$") then return false end
		-- Win32 device aliases are reserved even before another extension (including superscript 1/2/3).
		local stem = segment:match("^[^.]+"):upper():gsub(" +$", ""):gsub("\194[\185\178\179]$", "1")
		if devices[stem] or stem:match("^COM[0-9]$") or stem:match("^LPT[0-9]$") then return false end
	end

	return true
end

function levels.DuplicateSnapshotHash(path)
	local hash = path:match("^" .. levels.DuplicateSnapshotDir .. "/([a-f0-9]+)%.txt$")
	if hash and #hash == 64 then return hash end
end

function levels.IsDuplicatePath(path)
	if type(path) ~= "string" or #path > 512 or path:sub(-4) ~= ".txt" then return false end
	if levels.DuplicateSnapshotHash(path) then return true end
	if path:sub(1, #duplicateRoot) ~= duplicateRoot then return false end
	local relative = path:sub(#duplicateRoot + 1)
	local owner = relative:match("^([^/]+)/")
	if not game.SinglePlayer() and (not owner or owner ~= owner:lower()) then return false end
	return levels.IsDuplicateLibraryPath(relative)
end

function levels.IsDuplicateReference(ref)
	return type(ref) == "table" and levels.IsDuplicatePath(ref.path) and type(ref.sha1) == "string"
		and #ref.sha1 == 40 and ref.sha1:match("^[0-9a-f]+$") ~= nil
		and (not SERVER or (levels.SignDuplicatePath ~= nil and levels.SignDuplicatePath(ref.path) == ref.sha1))
end

function levels.IsMapCompatible(levelMap, currentMap)
	if type(levelMap) ~= "string" or type(currentMap) ~= "string" then return false end
	return levelMap == currentMap or (levelMap:sub(1, #rockfordPrefix) == rockfordPrefix
		and currentMap:sub(1, #rockfordPrefix) == rockfordPrefix)
end

local function fields(value, allowed, path)
	assert(type(value) == "table", path .. ": expected a table")
	for key in pairs(value) do assert(allowed[key], path .. ": unknown field " .. tostring(key)) end
end

local function validateName(value, path, required)
	if value == nil and not required then return end
	assert(type(value) == "string" and #value <= 512, path .. ": expected at most 128 UTF-8 characters")
	local count = utf8.len(value)
	assert(type(count) == "number" and count <= 128 and (not required or count > 0), path .. ": expected 1..128 UTF-8 characters")
end

function levels.GetLevelScenarioId(scenarioId)
	local scenario = minigames.scenarios[scenarioId]
	return scenario and scenario.levelScenarioId or scenarioId
end

local function profileFor(scenarioId)
	local scenario = minigames.scenarios[scenarioId]
	return scenario and scenario.levelProfile
end

function levels.RegisterProfile(scenarioId, profile)
	local scenario = assert(minigames.scenarios[scenarioId], "Level profile requires a registered scenario")
	assert(type(profile) == "table" and type(profile.Compile) == "function", "Invalid level profile")
	assert(type(profile.components) == "table" and type(profile.roles) == "table", "Level profile requires component and role policy")
	scenario.static.levelProfile = profile
end

function levels.Ordered(context, role, minimum, maximum)
	local records, count = {}, 0
	for _, entityId in ipairs(context.graph.ids) do
		local entity = context.definition.entities[entityId]
		local data = entity.components[role]
		if data then
			local path = "entity " .. entityId .. "." .. role
			local order = data.order
			assert(document.IsFinite(order) and order >= 1 and order % 1 == 0 and order <= maximum, path .. ".order: invalid order")
			assert(not records[order], path .. ".order: duplicate order")
			assert(entity.components.transform, path .. ": requires transform")
			local transform = context.transforms[entityId]
			records[order] = {id = entityId, entity = entity, data = data, pos = Vector(transform.pos), ang = Angle(transform.ang)}
			count = count + 1
		end
	end
	assert(count <= maximum and (context.draft or count >= minimum), role .. ": requires " .. minimum .. ".." .. maximum .. " entries")
	for index = 1, count do assert(records[index], role .. ".order: sequence must be contiguous 1..N") end
	return records
end

function levels.Point(context, ownerId, pointId, field)
	local path = "entity " .. ownerId .. "." .. field
	assert(document.IsFinite(pointId) and pointId >= 1 and pointId % 1 == 0, path .. ": invalid point ID")
	local point = context.definition.entities[pointId]
	assert(point and point.parent == ownerId and point.components.transform, path .. ": requires a direct child point with transform")
	assert(not context.pointOwners[pointId], path .. ": point is already owned")
	fields(point.components, {transform = true}, path .. ": point components")
	context.pointOwners[pointId] = ownerId
	return Vector(context.transforms[pointId].pos)
end

local function validate(scenarioId, source, options)
	local profile = assert(profileFor(scenarioId), "Scenario does not support scene levels")
	assert(type(source) == "table", "level: expected a scene document")
	assert(not source.arena and not source.spawns and not source.track, "Legacy arena/spawns/track levels are unsupported; use a scene document")
	local normalized = codec.Decode(codec.Encode(source))
	fields(normalized, {entities = true}, "level")
	local graph, reason = document.Validate(normalized, graphLimits)
	assert(graph, reason)
	local descriptor, componentCount = nil, 0
	for _, entityId in ipairs(graph.ids) do
		local entity = normalized.entities[entityId]
		local path = "entity " .. entityId
		fields(entity, {name = true, parent = true, components = true}, path)
		validateName(entity.name, path .. ".name")
		local roleCount = 0
		for name, data in pairs(entity.components) do
			local allowed = commonComponents[name] or profile.components[name]
			if name == "transform" and entity.components.duplicate then allowed = duplicateTransform end
			assert(allowed, path .. "." .. name .. ": unknown component")
			fields(data, allowed, path .. "." .. name)
			componentCount = componentCount + 1
			assert(componentCount <= 2048, "level: component budget exceeded")
			if name == "duplicate" or profile.roles[name] then roleCount = roleCount + 1 end
		end
		assert(roleCount <= 1, path .. ": conflicting level roles")
		assert(entity.components.transform or entity.components.eventLevel, path .. ": requires transform")

		if entity.components.duplicate then
			assert(levels.IsDuplicateReference(entity.components.duplicate), path .. ".duplicate: invalid path or SHA-1")
			assert(not entity.components.polygonVolume, path .. ".duplicate: cannot carry polygonVolume")
			local transform = entity.components.transform
			assert(transform, path .. ".duplicate: requires transform")
			for _, flag in ipairs(duplicateFlags) do
				assert(transform[flag] == nil or type(transform[flag]) == "boolean", path .. ".transform." .. flag .. ": expected boolean")
			end
		end

		if entity.components.eventLevel then
			assert(not descriptor, path .. ".eventLevel: duplicate descriptor")
			assert(not entity.components.transform and roleCount == 0 and not entity.components.polygonVolume, path .. ".eventLevel: descriptor cannot carry geometry")
			descriptor = entity.components.eventLevel
		end
	end
	assert(descriptor, "level.eventLevel: missing descriptor")
	assert(descriptor.version == 1, "eventLevel.version: unsupported format version")
	local levelScenarioId = levels.GetLevelScenarioId(scenarioId)
	assert(levels.GetLevelScenarioId(descriptor.scenarioId) == levelScenarioId, "eventLevel.scenarioId: scenario mismatch")
	descriptor.scenarioId = levelScenarioId
	assert(type(descriptor.map) == "string" and #descriptor.map >= 1 and #descriptor.map <= 128
		and descriptor.map:match("^[a-zA-Z0-9_-]+$"), "eventLevel.map: invalid map")
	validateName(descriptor.name, "eventLevel.name", true)
	assert(not options.map or levels.IsMapCompatible(descriptor.map, options.map), "eventLevel.map: level belongs to another map")
	local transforms
	transforms, reason = document.WorldTransforms(normalized, graphLimits)
	assert(transforms, reason)
	local placements
	for _, entityId in ipairs(graph.ids) do
		local transform = transforms[entityId]
		for _, axis in ipairs({"x", "y", "z"}) do
			assert(document.IsFinite(transform.pos[axis]) and math.abs(transform.pos[axis]) <= 32768,
				"entity " .. entityId .. ".transform: world coordinate outside -32768..32768")
		end

		local duplicate = normalized.entities[entityId].components.duplicate
		if duplicate then
			placements = placements or {}
			assert(#placements < levels.MaxDuplicatePlacements, "level: duplicate placement limit exceeded")
			local authored = normalized.entities[entityId].components.transform
			local placement = {path = duplicate.path, sha1 = duplicate.sha1, pos = Vector(transform.pos), ang = Angle(transform.ang)}
			for _, flag in ipairs(duplicateFlags) do placement[flag] = authored[flag] == true end
			table.insert(placements, placement)
		end
	end
	local volumes
	volumes, reason = document.ValidatePolygons(normalized, graphLimits)
	assert(volumes, reason)
	local context = {definition = normalized, graph = graph, transforms = transforms, descriptor = descriptor,
		volumes = volumes, pointOwners = {}, draft = options.draft == true}
	for ownerId, volume in pairs(volumes) do
		assert(volume.mins.z >= -32768 and volume.maxs.z <= 32768, "entity " .. ownerId .. ".polygonVolume: world height outside -32768..32768")
		for _, pointId in ipairs(normalized.entities[ownerId].components.polygonVolume.vertices) do
			fields(normalized.entities[pointId].components, {transform = true}, "entity " .. pointId .. ": polygon point components")
			context.pointOwners[pointId] = ownerId
		end
	end
	context.projection = profile.Compile(context)
	assert(type(context.projection) == "table", "Level profile did not return a projection")
	if placements then context.projection.duplicates = placements end
	-- Runtime start checks use the active map; the document keeps its authored map.
	if options.map and context.projection.map == descriptor.map then
		context.projection.map = options.map
	end
	return normalized, context
end

function levels.ValidateDocument(scenarioId, definition, options)
	local ok, normalized, context = pcall(validate, scenarioId, definition, options or {})
	if not ok then return nil, tostring(normalized) end
	return normalized, context
end

-- Normalize the whole request before compiling authoritative geometry, including native float32 values.
function levels.NormalizeWire(value)
	local ok, normalized, size = pcall(function()
		codec.Encode(value)
		local bytes = sfs.encode(value)
		assert(type(bytes) == "string" and #bytes <= levels.MaxWireBytes, "Level request exceeds 32768 encoded bytes")
		local canonical, reason = sfs.decode(bytes, levels.MaxWireBytes)
		assert(canonical, reason)
		codec.Encode(canonical)
		return canonical, #bytes
	end)
	if not ok then return nil, tostring(normalized) end
	return normalized, size
end

function levels.Compile(scenarioId, definition, options)
	local readyOptions = {map = options and options.map or game.GetMap()}
	local normalized, reason = levels.ValidateDocument(scenarioId, definition, readyOptions)
	if not normalized then return nil, reason end
	normalized, reason = levels.NormalizeWire(normalized)
	if not normalized then return nil, reason end
	local context
	normalized, context = levels.ValidateDocument(scenarioId, normalized, readyOptions)
	if not normalized then return nil, context end
	return normalized, context.projection
end

function levels.GetDescriptor(definition)
	for _, entity in pairs(definition.entities) do
		if entity.components.eventLevel then return entity.components.eventLevel end
	end
end

function levels.RegisterBuiltin(id, definition)
	assert(type(id) == "string" and id:match("^[a-z][a-z0-9_]*$"), "Invalid built-in level ID")
	local descriptor = assert(levels.GetDescriptor(definition), "Built-in level has no descriptor")
	local normalized, context = levels.ValidateDocument(descriptor.scenarioId, definition)
	assert(normalized, context)
	descriptor = context.descriptor
	levels.catalog[id] = {document = normalized, scenarioId = descriptor.scenarioId, map = descriptor.map, name = descriptor.name}
end

function levels.GetBuiltins(scenarioId, map)
	scenarioId = levels.GetLevelScenarioId(scenarioId)
	local entries = {}
	for id, entry in pairs(levels.catalog) do
		if (not scenarioId or scenarioId == entry.scenarioId) and (not map or levels.IsMapCompatible(entry.map, map)) then
			table.insert(entries, {id = id, scenarioId = entry.scenarioId, map = entry.map, name = entry.name})
		end
	end
	table.sort(entries, function(first, second) return first.id < second.id end)
	return entries
end

function levels.ValidatePK3Reference(scenarioId, source)
	fields(source, {kind = true, hash = true, bspPath = true}, "level.pk3")
	assert(scenarioId == "deathmatch" or scenarioId == "instagib", "level.pk3: unsupported scenario")
	assert(minigames.PK3 and minigames.PK3.ValidKey(source.hash, source.bspPath), "level.pk3: invalid archive hash or BSP path")
end

function levels.BuildPK3Document(scenarioId, source, map)
	-- Model bounds are local; the parser has already translated the player starts.
	local mins, maxs = map.mins + map.offset, map.maxs + map.offset
	assert(mins.x < maxs.x and mins.y < maxs.y and mins.z < maxs.z, "level.pk3: invalid bounds")
	assert(#map.spawns >= 2 and #map.spawns <= 64, "level.pk3: expected 2..64 player starts")

	local entities = {
		{parent = 0, components = {eventLevel = {version = 1, scenarioId = levels.GetLevelScenarioId(scenarioId),
			map = game.GetMap(), name = source.bspPath:match("[^/]+$"):sub(1, 128)}}},
		{parent = 0, components = {transform = {pos = Vector(0, 0, mins.z)},
			polygonVolume = {vertices = {3, 4, 5, 6}, minHeight = 0, maxHeight = maxs.z - mins.z},
			dmArena = {drawFloor = false, drawCeiling = false}}},
	}
	for _, pos in ipairs({Vector(mins.x, mins.y, 0), Vector(maxs.x, mins.y, 0), Vector(maxs.x, maxs.y, 0), Vector(mins.x, maxs.y, 0)}) do
		table.insert(entities, {parent = 2, components = {transform = {pos = pos}}})
	end
	for order, spawn in ipairs(map.spawns) do
		table.insert(entities, {parent = 0, components = {transform = {pos = Vector(spawn.pos), ang = Angle(spawn.ang)}, dmSpawn = {order = order}}})
	end
	return {entities = entities}
end

local function resolvePK3(scenarioId, source)
	assert(SERVER, "level.pk3: only the server can resolve archives")
	levels.ValidatePK3Reference(scenarioId, source)
	local map, reason = minigames.PK3.GetMap(source.hash, source.bspPath)
	assert(map, reason or "level.pk3: map unavailable")
	return levels.BuildPK3Document(scenarioId, source, map), {kind = "pk3", hash = source.hash, bspPath = source.bspPath}
end

function levels.ResolveSource(scenarioId, source)
	local ok, definition, provenance = pcall(function()
		assert(type(source) == "table", "level.source: expected a source")
		if source.kind == "builtin" then
			fields(source, {kind = true, id = true}, "level.source")
			local entry = levels.catalog[source.id]
			assert(entry and entry.scenarioId == levels.GetLevelScenarioId(scenarioId), "level.source: unknown built-in level")
			return codec.Decode(codec.Encode(entry.document)), {kind = "builtin", id = source.id}
		end
		if source.kind == "pk3" then return resolvePK3(scenarioId, source) end
		assert(source.kind == "upload", "level.source: expected builtin, upload or pk3")
		fields(source, {kind = true, document = true}, "level.source")
		return codec.Decode(codec.Encode(source.document)), {kind = "upload"}
	end)
	if not ok then return nil, tostring(definition) end
	return definition, provenance
end

