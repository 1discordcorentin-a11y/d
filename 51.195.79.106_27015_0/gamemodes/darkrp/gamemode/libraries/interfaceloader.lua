-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/libraries/interfaceloader.lua
-- Variables that maintain the existing stubs and hooks
local stubs = {}

-- Delay the calling of methods until the functions are implemented
local delayedCalls = {}

local realm -- State variable to manage the realm of the stubs

--[[-------------------------------------------------------------------------
When a stub is called, the calling of the method is delayed
---------------------------------------------------------------------------]]
local function notImplemented(name, args, thisFunc)
	if stubs[name] and stubs[name].metatable[name] ~= thisFunc then -- when calling the not implemented function after the function was implemented
		return stubs[name].metatable[name](unpack(args))
	end
	delayedCalls[name] = delayedCalls[name] or {}
	table.insert(delayedCalls[name], args)

	return nil -- no return value because the method is not implemented
end

--[[-------------------------------------------------------------------------
Generate a stub
---------------------------------------------------------------------------]]
function DarkRP.stub(tbl)
	tbl.realm = tbl.realm or realm
	stubs[tbl.name] = tbl

	local function retNotImpl(...)
		return notImplemented(tbl.name, {...}, retNotImpl)
	end

	return retNotImpl
end

--[[-------------------------------------------------------------------------
Retrieve the stubs
---------------------------------------------------------------------------]]
function DarkRP.getStubs()
	return stubs
end

--[[-------------------------------------------------------------------------
Call the cached methods
---------------------------------------------------------------------------]]
function DarkRP.finish()
	local calls = table.Copy(delayedCalls) -- Loop through a copy, so the notImplemented function doesn't get called again
	for name, log in pairs(calls) do
		if not stubs[name] then ErrorNoHalt("Calling non-existing stub \"" .. name .. "\"") continue end

		for _, args in pairs(log) do
			stubs[name].metatable[name](unpack(args))
		end
	end

	delayedCalls = {}
end

--[[-------------------------------------------------------------------------
Load the interface files
---------------------------------------------------------------------------]]
local function loadInterfaces()
	local root = GM.FolderName .. "/gamemode/modules"

	local _, folders = file.Find(root .. "/*", "LUA")

	DarkRP.VECTOR = FindMetaTable("Vector")

	for _, folder in SortedPairs(folders, true) do
		local interfacefile = string.format("%s/%s/%s_interface.lua", root, folder, "%s")
		local client = string.format(interfacefile, "cl")
		local shared = string.format(interfacefile, "sh")
		local server = string.format(interfacefile, "sv")

		if file.Exists(shared, "LUA") then
			if SERVER then AddCSLuaFile(shared) end
			realm = "Shared"
			include(shared)
		end

		if SERVER and file.Exists(client, "LUA") then
			AddCSLuaFile(client)
		end

		if SERVER and file.Exists(server, "LUA") then
			realm = "Server"
			include(server)
		end

		if CLIENT and file.Exists(client, "LUA") then
			realm = "Client"
			include(client)
		end
	end

	DarkRP.VECTOR = nil
end
loadInterfaces()
