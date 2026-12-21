-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/core/sh_resources.lua
local minigames = DarkRP.Minigames or {}
DarkRP.Minigames = minigames

local resources = {}
minigames.Resources = resources

function resources.Initialize(match)
	match.entities = {}
	match.timers = {}
	match.hooks = {}
	match.nextResourceId = 0
end

function resources.NextId(match)
	match.nextResourceId = match.nextResourceId + 1
	return "DarkRP.Match." .. match.id .. "." .. match.nextResourceId
end

function resources.TrackEntity(match, ent)
	assert(match:IsActive(), "Cannot track resources of an inactive match")
	assert(IsValid(ent), "Expected a valid match-owned entity")
	assert(not ent:IsPlayer(), "Cannot own a player as a match resource")

	if not table.iHasValue(match.entities, ent) then table.insert(match.entities, ent) end
	return ent
end

function resources.Timer(match, delay, repetitions, callback)
	assert(match:IsActive(), "Cannot track resources of an inactive match")
	assert(type(callback) == "function", "Expected a match timer callback")

	local id = match:_ResourceId()
	table.insert(match.timers, id)
	timer.Create(id, delay, repetitions, function()
		if match:IsActive() then match:_Call(callback) end
	end)
	return id
end

local function hookResult(match, success, ...)
	if not success then match:Finish("error") return end
	return ...
end

function resources.Hook(match, name, callback)
	assert(match:IsActive(), "Cannot track resources of an inactive match")
	assert(type(callback) == "function", "Expected a match hook callback")

	local id = match:_ResourceId()
	table.insert(match.hooks, {name = name, id = id})
	hook.Add(name, id, function(...)
		if not match:IsActive() then return end
		return hookResult(match, minigames._Call(callback, match, ...))
	end)
	return id
end

function resources.RemoveCallbacks(match)
	for _, id in ipairs(match.timers) do
		minigames._Call(timer.Remove, id)
	end
	for _, resource in ipairs(match.hooks) do
		minigames._Call(hook.Remove, resource.name, resource.id)
	end
end

function resources.RemoveEntities(match)
	for index, ent in backipairs(match.entities) do
		table.remove(match.entities, index)
		if IsValid(ent) then minigames._Call(ent.Remove, ent) end
	end
	match.timers = {}
	match.hooks = {}
end

