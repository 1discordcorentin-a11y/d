-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/editor/document/graph.lua
local document = {}

function document.IsFinite(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function document.ComposeTransform(pos, ang, parentPos, parentAng)
	-- Native LocalToWorld introduces rotation-matrix rounding even for an identity rotation.
	if parentAng.p == 0 and parentAng.y == 0 and parentAng.r == 0 then
		return Vector(pos.x + parentPos.x, pos.y + parentPos.y, pos.z + parentPos.z), Angle(ang)
	end
	return LocalToWorld(pos, ang, parentPos, parentAng)
end

local function validId(value, maximum)
	return document.IsFinite(value) and value >= 1 and value % 1 == 0 and (not maximum or value <= maximum)
end

local function buildGraph(definition, options)
	assert(type(definition) == "table", "scene: expected a document")
	assert(type(definition.entities) == "table", "scene.entities: expected an entity dictionary")
	local graph = {ids = {}, order = {}, parents = {}, depths = {}, entities = definition.entities}
	local seen = {[definition] = true, [definition.entities] = true}
	local function claim(value, path)
		assert(type(value) == "table", path .. ": expected a table")
		assert(not seen[value], path .. ": shared or cyclic definition table")
		seen[value] = true
	end

	for entityId, entity in pairs(definition.entities) do
		assert(validId(entityId, options.maxId), "scene.entities: invalid entity ID " .. tostring(entityId))
		local path = "entity " .. entityId
		claim(entity, path)
		assert(entity.name == nil or type(entity.name) == "string", path .. ".name: expected a string")
		assert(not options.maxNameLength or not entity.name or #entity.name <= options.maxNameLength, path .. ".name: too long")
		local parent = entity.parent
		if parent == nil then parent = 0 end
		assert(parent == 0 or validId(parent, options.maxId), path .. ".parent: invalid entity ID")
		assert(parent == 0 or definition.entities[parent] ~= nil, path .. ".parent: missing entity " .. tostring(parent))
		graph.parents[entityId] = parent
		claim(entity.components, path .. ".components")

		for name, data in pairs(entity.components) do
			assert(type(name) == "string", path .. ".components: expected component names")
			assert(not options.components or options.components[name], path .. "." .. name .. ": unknown component")
			claim(data, path .. "." .. name)
			if options.validateComponent then options.validateComponent(entityId, name, data, definition) end
		end

		local transform = entity.components.transform
		if transform then
			assert(transform.pos == nil or isvector(transform.pos), path .. ".transform.pos: expected a Vector")
			assert(transform.ang == nil or isangle(transform.ang), path .. ".transform.ang: expected an Angle")

			for _, axis in ipairs({"x", "y", "z"}) do
				assert(not transform.pos or document.IsFinite(transform.pos[axis]), path .. ".transform.pos." .. axis .. ": non-finite coordinate")
			end

			for _, axis in ipairs({"p", "y", "r"}) do
				assert(not transform.ang or document.IsFinite(transform.ang[axis]), path .. ".transform.ang." .. axis .. ": non-finite angle")
			end
		end

		table.insert(graph.ids, entityId)
		assert(not options.maxEntities or #graph.ids <= options.maxEntities, "scene.entities: entity budget exceeded")
	end

	table.sort(graph.ids)
	for _, entityId in ipairs(graph.ids) do
		local chain, pending, cursor = {}, {}, entityId
		while cursor ~= 0 and not graph.depths[cursor] do
			assert(not pending[cursor], "entity " .. cursor .. ".parent: cycle")
			pending[cursor] = true
			table.insert(chain, cursor)
			assert(not options.maxDepth or #chain <= options.maxDepth, "entity " .. entityId .. ".parent: depth budget exceeded")
			cursor = graph.parents[cursor]
		end

		local depth = graph.depths[cursor] or 0
		for index = #chain, 1, -1 do
			local childId = chain[index]
			depth = depth + 1
			assert(not options.maxDepth or depth <= options.maxDepth, "entity " .. childId .. ".parent: depth budget exceeded")
			graph.depths[childId] = depth
			table.insert(graph.order, childId)
		end
	end

	if definition.activeCamera ~= nil then
		local camera = definition.entities[definition.activeCamera]
		assert(validId(definition.activeCamera, options.maxId) and camera and camera.components.camera, "scene.activeCamera: missing camera entity")
	end

	return graph
end

-- Graph validation is independent of consumer field/component policy and native resources.
function document.Validate(definition, options)
	local ok, graph = pcall(buildGraph, definition, options or {})
	if not ok then return nil, tostring(graph) end
	return graph
end

function document.WorldTransforms(definition, options)
	local graph, message = document.Validate(definition, options)
	if not graph then return nil, message end
	local transforms = {}
	for _, entityId in ipairs(graph.order) do
		local data = graph.entities[entityId].components.transform or {}
		local pos, ang = Vector(data.pos or vector_origin), Angle(data.ang or angle_zero)
		local parent = transforms[graph.parents[entityId]]
		if parent then pos, ang = document.ComposeTransform(pos, ang, parent.pos, parent.ang) end
		transforms[entityId] = {pos = pos, ang = ang}
	end
	return transforms, graph
end

function document.GetWorldTransform(definition, entityId, options)
	local transforms, message = document.WorldTransforms(definition, options)
	if not transforms then return nil, message end
	local transform = transforms[entityId]
	if not transform then return nil, "scene: missing entity " .. tostring(entityId) end
	return transform.pos, transform.ang
end

return document

