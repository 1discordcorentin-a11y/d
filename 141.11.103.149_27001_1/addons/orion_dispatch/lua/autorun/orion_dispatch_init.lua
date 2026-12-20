-- oink.industries
-- lua source: addons/orion_dispatch/lua/autorun/orion_dispatch_init.lua
-- Orion Dispatch - Main Autorun

OrionDispatch = OrionDispatch or {}
OrionDispatch.Version = "1.0.0"
OrionDispatch.Prefix = "[Orion Dispatch]"

-- Shared: chargé des deux côtés
local function LoadShared()
	local files = file.Find("orion_dispatch/shared/*.lua", "LUA")
	for _, f in ipairs(files) do
		local path = "orion_dispatch/shared/" .. f
		if SERVER then AddCSLuaFile(path) end
		include(path)
	end
end

-- Server: chargé uniquement côté serveur
local function LoadServer()
	local files = file.Find("orion_dispatch/server/*.lua", "LUA")
	for _, f in ipairs(files) do
		include("orion_dispatch/server/" .. f)
	end
end

-- Client: AddCSLuaFile côté serveur, include côté client
local function LoadClient()
	local files = file.Find("orion_dispatch/client/*.lua", "LUA")
	for _, f in ipairs(files) do
		local path = "orion_dispatch/client/" .. f
		if SERVER then
			AddCSLuaFile(path)
		else
			include(path)
		end
	end
end

LoadShared()

if SERVER then
	LoadServer()
end

LoadClient()

if SERVER then
	print(OrionDispatch.Prefix .. " v" .. OrionDispatch.Version .. " loaded.")
end

