-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_editor/client/cl_storage.lua
local levels = DarkRP.Minigames.Levels
local codec = DarkRP.SceneDocument.Codec
local storage = {}
DarkRP.MinigamesEditor.Storage = storage

function storage.Filename(path)
	local name = type(path) == "string" and path:match("^event_levels/([a-zA-Z0-9_-]+)$")
	if levels.Storage.Path(name) then return name .. ".json" end
end

function storage.SceneTarget(scenarioId, options)
	local sceneName = options.sceneName or "level_" .. scenarioId
	local filename = options.filename
	if filename ~= nil and type(filename) ~= "string" then return nil, "Invalid event_levels filename" end
	if filename and filename:sub(-5) == ".json" then filename = filename:sub(1, -6) end
	if type(sceneName) ~= "string" or #sceneName > 120 or not levels.Storage.Path(sceneName) then return nil, "Invalid event_levels filename" end
	local path, reason = levels.Storage.Path(filename or game.GetMap() .. "_" .. sceneName)
	if not path then return nil, reason end
	return sceneName, path
end

function storage.Encode(scenarioId, definition, sceneName, export, camera)
	local normalized, context = levels.ValidateDocument(scenarioId, definition, {draft = true, map = game.GetMap()})
	if not normalized then return nil, context end
	local ok, contents = pcall(function()
		if export then return codec.Export(definition) end
		local pose
		if camera then
			local pos, ang = camera.origin, camera.angles
			pose = {x = pos.x, y = pos.y, z = pos.z, pitch = ang.p, yaw = ang.y, roll = ang.r}
		end
		return codec.ToJSON(definition, {scene = sceneName, map = context.descriptor.map, editorCamera = pose})
	end)
	if not ok then return nil, tostring(contents) end
	if #contents > levels.MaxFileBytes then return nil, "Level file exceeds " .. levels.MaxFileBytes .. " bytes" end
	return contents
end

function storage.Write(path, contents, export)
	if not storage.Filename(path) then return false, "Invalid event_levels filename (maximum 123 characters)" end
	if type(contents) ~= "string" or #contents > levels.MaxFileBytes then return false, "Level file exceeds " .. levels.MaxFileBytes .. " bytes" end
	path = path .. (export and ".txt" or ".json")
	local ok, reason = pcall(function()
		file.CreateDir("event_levels")
		file.Write(path, contents)
		assert(file.Read(path, "DATA") == contents, "Write failed: " .. path)
	end)
	if not ok then return false, tostring(reason) end
	return true, path
end

