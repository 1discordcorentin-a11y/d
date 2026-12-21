-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/shared/sh_editing.lua
local levels = DarkRP.Minigames.Levels
local editing = {}
DarkRP.MinigamesEditor.Editing = editing
local empty = {kind = "empty", title = "Transform Group"}
DarkRP.MinigamesEditor.DuplicateWire = {catalog = "MinigamesEditor.DuplicateCatalog", import = "MinigamesEditor.DuplicateImport", preview = "MinigamesEditor.DuplicatePreview",
	pageSize = 64, maxPaths = 4096, maxParts = 2048}

function editing.GetKind(scenarioId, kind)
	if kind == "empty" then return empty end
	local scenario = DarkRP.Minigames.scenarios[scenarioId]
	for _, descriptor in ipairs(scenario and scenario.levelProfile and scenario.levelProfile.editorKinds or {}) do
		if descriptor.kind == kind then return descriptor end
	end
end

function editing.GetCreationKinds(scenarioId, definition)
	local kinds = {"empty"}
	local scenario = DarkRP.Minigames.scenarios[scenarioId]
	for _, descriptor in ipairs(scenario and scenario.levelProfile and scenario.levelProfile.editorKinds or {}) do
		local available = true
		if descriptor.single then
			for _, data in pairs(definition.entities) do
				if data.components[descriptor.kind] then available = false break end
			end
		end
		if available then table.insert(kinds, descriptor.kind) end
	end
	return kinds
end

function editing.NextId(definition, count)
	local id = 1
	for entityId in pairs(definition.entities) do id = math.max(id, entityId + 1) end
	if id + (count or 1) - 1 > 2147483647 then return nil end
	return id
end

function editing.OrderedRole(scenarioId, data)
	for role, component in pairs(data.components) do
		local descriptor = editing.GetKind(scenarioId, role)
		if descriptor and descriptor.ordered then return role, component end
	end
end

function editing.PointOwner(scenarioId, definition, pointId)
	for ownerId, data in pairs(definition.entities) do
		for role, component in pairs(data.components) do
			local descriptor = editing.GetKind(scenarioId, role)
			for _, point in ipairs(descriptor and descriptor.points or {}) do
				if component[point.field] == pointId then return ownerId end
			end
		end
	end
end

function editing.SetDuplicateFile(entity, ref)
	entity.name = ref.name or ref.path:match("([^/]+)%.[tT][xX][tT]$")
	entity.components.duplicate = {path = ref.path, sha1 = ref.sha1}
end

function editing.CreateCandidate(scenarioId, definition, kind, transform, duplicateRef)
	if not table.iHasValue(editing.GetCreationKinds(scenarioId, definition), kind) then return nil end
	local descriptor = editing.GetKind(scenarioId, kind)
	if descriptor.polygon then return nil, "Use the polygon constructor" end
	if kind == "duplicate" and not levels.IsDuplicateReference(duplicateRef) then return nil, "Select a duplicate from the library" end
	local id = editing.NextId(definition, 1 + #(descriptor.points or {}))
	if not id then return nil, "Entity ID budget exceeded" end
	local candidate = table.Copy(definition)
	local components = {transform = table.Copy(transform)}
	candidate.entities[id] = {name = descriptor.title, parent = 0, components = components}
	if descriptor.defaults then components[kind] = table.Copy(descriptor.defaults) end
	if kind == "duplicate" then editing.SetDuplicateFile(candidate.entities[id], duplicateRef) end
	if descriptor.ordered then
		local order = 1
		for _, data in pairs(definition.entities) do
			if data.components[kind] then order = order + 1 end
		end
		components[kind] = components[kind] or {}
		components[kind].order = order
	end
	for index, point in ipairs(descriptor.points or {}) do
		components[kind][point.field] = id + index
		candidate.entities[id + index] = {name = point.name, parent = id,
			components = {transform = {pos = Vector(point.pos), ang = Angle()}}}
	end
	return candidate, id
end

function editing.ReorderCandidate(scenarioId, definition, id, newOrder)
	local data = definition.entities[id]
	if not data then return nil end
	local role, component = editing.OrderedRole(scenarioId, data)
	if not role or type(newOrder) ~= "number" or newOrder % 1 ~= 0 then return nil end
	local count = 0
	for _, entity in pairs(definition.entities) do
		if entity.components[role] then count = count + 1 end
	end
	if newOrder < 1 or newOrder > count then return nil end
	if newOrder == component.order then return definition end
	local candidate = table.Copy(definition)
	for entityId, entity in pairs(candidate.entities) do
		local current = entity.components[role]
		if current then
			if entityId == id then
				current.order = newOrder
			elseif component.order < newOrder and current.order > component.order and current.order <= newOrder then
				current.order = current.order - 1
			elseif component.order > newOrder and current.order >= newOrder and current.order < component.order then
				current.order = current.order + 1
			end
		end
	end
	return candidate
end

function editing.DeleteCandidate(scenarioId, definition, id)
	local data = definition.entities[id]
	if not data then return nil end
	if data.components.eventLevel then return nil, "The level descriptor cannot be deleted" end
	if editing.PointOwner(scenarioId, definition, id) then return nil, "Delete the owning entity instead" end
	local removed = {[id] = true}
	for role, component in pairs(data.components) do
		local descriptor = editing.GetKind(scenarioId, role)
		for _, point in ipairs(descriptor and descriptor.points or {}) do removed[component[point.field]] = true end
	end
	for entityId, entity in pairs(definition.entities) do
		if removed[entity.parent] and not (entityId ~= id and removed[entityId] and entity.parent == id) then
			return nil, "Move unrelated children before deleting this object"
		end
	end
	local candidate = table.Copy(definition)
	for entityId in pairs(removed) do candidate.entities[entityId] = nil end
	local role, component = editing.OrderedRole(scenarioId, data)
	if role then
		for _, entity in pairs(candidate.entities) do
			local current = entity.components[role]
			if current and current.order > component.order then current.order = current.order - 1 end
		end
	end
	return candidate
end

function editing.ValidateField(scenarioId, definition, target, key, value)
	local candidate = table.Copy(definition)
	local function replace(source, destination)
		if source == target then destination[key] = value return true end
		for field, child in pairs(source) do
			if istable(child) and not isvector(child) and not isangle(child) and not IsColor(child)
				and replace(child, destination[field]) then return true end
		end
	end
	if not replace(definition, candidate) then return false, "Unknown level field" end
	local normalized, reason = levels.ValidateDocument(scenarioId, candidate, {draft = true, map = game.GetMap()})
	return normalized ~= nil, normalized and nil or reason
end

