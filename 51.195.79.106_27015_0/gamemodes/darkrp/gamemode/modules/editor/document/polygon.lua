-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/editor/document/polygon.lua
local function compilePolygons(document, definition, options)
	local transforms, graph = document.WorldTransforms(definition, options)
	assert(transforms, graph)
	local volumes, owners = {}, {}
	for _, entityId in ipairs(graph.ids) do
		local entity = graph.entities[entityId]
		local data = entity.components.polygonVolume
		if data then
			local path = "entity " .. entityId .. ".polygonVolume"
			assert(entity.components.transform, path .. ": requires transform")
			assert(type(data.vertices) == "table", path .. ".vertices: expected ordered references")
			assert(document.IsFinite(data.minHeight) and document.IsFinite(data.maxHeight), path .. ": expected finite heights")
			local count = 0
			for index in pairs(data.vertices) do
				assert(document.IsFinite(index) and index >= 1 and index % 1 == 0, path .. ".vertices: invalid array index")
				count = count + 1
			end
			assert(count >= 3 and count == #data.vertices, path .. ".vertices: expected at least three dense references")
			assert(not options or not options.maxPolygonVertices or count <= options.maxPolygonVertices, path .. ".vertices: budget exceeded")
			local ancestorId = entityId
			while ancestorId ~= 0 do
				local ancestor = graph.entities[ancestorId]
				local transform = ancestor.components.transform or {}
				local angles = transform.ang or angle_zero
				assert(angles.p == 0 and angles.r == 0, path .. ": volume and ancestors require yaw-only rotation")
				assert(transform.attachment == nil and transform.scale == nil, path .. ": attachments and scale are unsupported")
				assert(not ancestor.components.oscillation and not ancestor.components.script, path .. ": moving ancestors are unsupported")
				ancestorId = graph.parents[ancestorId]
			end

			local vertices = {}
			for index = 1, count do
				local pointId = data.vertices[index]
				local point = graph.entities[pointId]
				assert(point and document.IsFinite(pointId) and pointId >= 1 and pointId % 1 == 0, path .. ".vertices[" .. index .. "]: missing point")
				assert(graph.parents[pointId] == entityId, path .. ".vertices[" .. index .. "]: point must be a direct child")
				assert(not owners[pointId], path .. ".vertices[" .. index .. "]: point is already owned")
				owners[pointId] = entityId
				local transform = point.components.transform
				assert(transform and (not transform.pos or transform.pos.z == 0), path .. ".vertices[" .. index .. "]: requires XY transform")
				assert(transform.attachment == nil and transform.scale == nil
					and not point.components.oscillation and not point.components.script, path .. ": moving points are unsupported")
				vertices[index] = Vector(transforms[pointId].pos)
			end

			local base = transforms[entityId].pos.z
			local volume, reason = DarkRP.Polygon.Build(vertices, base + data.minHeight, base + data.maxHeight)
			assert(volume, path .. ": " .. tostring(reason))
			volumes[entityId] = volume
		end
	end
	return volumes
end

return function(document)
	function document.ValidatePolygons(definition, options)
		local ok, volumes = pcall(compilePolygons, document, definition, options)
		if not ok then return nil, tostring(volumes) end
		return volumes
	end

	function document.CompilePolygon(definition, entityId, options)
		local volumes, message = document.ValidatePolygons(definition, options)
		if not volumes then return nil, message end
		if not volumes[entityId] then return nil, "entity " .. tostring(entityId) .. ": missing polygonVolume" end
		return volumes[entityId]
	end
end

