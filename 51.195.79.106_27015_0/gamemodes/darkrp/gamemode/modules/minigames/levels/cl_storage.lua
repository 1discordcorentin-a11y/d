-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/cl_storage.lua
local levels = DarkRP.Minigames.Levels
local codec = DarkRP.SceneDocument.Codec
local storage = {}
levels.Storage = storage

local function safeName(name, maximum)
	return type(name) == "string" and #name >= 1 and #name <= maximum and name:match("^[a-zA-Z0-9_-]+$") ~= nil
end

function storage.Path(name)
	if not safeName(name, 123) then return nil, "Invalid event_levels filename" end
	return "event_levels/" .. name
end

function storage.Read(filename, scenarioId)
	local name = type(filename) == "string" and filename:match("^([a-zA-Z0-9_-]+)%.json$")
	local path, reason = storage.Path(name)
	if not path then return nil, reason end
	path = path .. ".json"
	local ok, definition, context = pcall(function()
		local size = file.Size(path, "DATA")
		assert(size and size >= 0 and size <= levels.MaxFileBytes, "Level file is missing or exceeds " .. levels.MaxFileBytes .. " bytes")
		local value, metadata = codec.FromJSON(assert(file.Read(path, "DATA")), levels.MaxFileBytes)
		if not scenarioId then scenarioId = assert(levels.GetDescriptor(value), "Missing level descriptor").scenarioId end
		local normalized, result = levels.ValidateDocument(scenarioId, value, {draft = true, map = game.GetMap()})
		assert(normalized, result)
		assert(not metadata.map or metadata.map == result.descriptor.map, "Level file metadata map mismatch")
		result.editorCamera = metadata.editorCamera
		return normalized, result
	end)
	if not ok then return nil, tostring(definition) end
	return definition, context
end

levels.ReadDataFile = storage.Read

function storage.Load(name, scenarioId)
	if not safeName(name, 123) then return nil, "Invalid event_levels filename" end
	return storage.Read(name .. ".json", scenarioId)
end

function storage.List(scenarioId)
	local names = file.Find("event_levels/*.json", "DATA")
	table.sort(names)
	local entries = {}
	for _, filename in ipairs(names) do
		local document, context = storage.Read(filename, scenarioId)
		if document then table.insert(entries, {filename = filename, name = context.descriptor.name}) end
	end
	return entries
end

