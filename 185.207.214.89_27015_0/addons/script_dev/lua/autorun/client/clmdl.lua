-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/clmdl.lua
local function source(fn)
	if type(fn) ~= "function" or not debug or not debug.getinfo then return end
	local ok, info = pcall(debug.getinfo, fn, "S")
	if not ok or not info then return end
	if info.what == "C" then return "C" end
	return (info.source or ""):gsub("\\", "/")
end

local function up(fn, name)
	if type(fn) ~= "function" or not debug or not debug.getupvalue then return end
	for i = 1, 8 do
		local ok, key, value = pcall(debug.getupvalue, fn, i)
		if not ok or not key then return end
		if key == name then return value end
	end
end

local oldModel, oldProp = ClientsideModel, ents.CreateClientProp
local oldRemoved = (hook.GetTable().EntityRemoved or {}).clmdl
local modelSource, propSource, removedSource = source(oldModel), source(oldProp), source(oldRemoved)
local createModel, createProp = oldModel, oldProp
local cached = {}

if oldRemoved then
	if not modelSource or not modelSource:match("autorun/client/clmdl%.lua$") then return end
	if propSource ~= modelSource or removedSource ~= modelSource then return end
	cached = up(oldRemoved, "cached")
	if type(cached) ~= "table" or up(oldModel, "cached") ~= cached or up(oldProp, "cached") ~= cached then return end
	createModel = up(oldModel, "createModel")
	createProp = up(oldProp, "createProp")
end

if source(createModel) ~= "C" or source(createProp) ~= "C" then return end

local count, nextSweep = 0, 0
local function recount()
	count = 0
	for ent in pairs(cached) do
		if IsValid(ent) then
			count = count + 1
		else
			cached[ent] = nil
		end
	end
end

if oldRemoved then recount() end

local function remember(ent)
	if not IsValid(ent) or cached[ent] then return ent end
	if count >= 8000 and RealTime() >= nextSweep then
		nextSweep = RealTime() + 5
		recount()
	end
	if count < 8000 then
		cached[ent] = true
		count = count + 1
	end
	return ent
end

local function model(path, group)
	return remember(createModel(path, group))
end

local function prop(path)
	return remember(createProp(path))
end

local function removed(ent)
	if cached[ent] then
		cached[ent] = nil
		count = count - 1
	end
end

hook.Add("EntityRemoved", "clmdl", removed)
ClientsideModel, ents.CreateClientProp = model, prop

