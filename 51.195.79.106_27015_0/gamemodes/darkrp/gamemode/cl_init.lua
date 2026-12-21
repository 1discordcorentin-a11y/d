-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cl_init.lua
print("\n\n\n---------", os.date())

Blue = Blue or {}
DarkRP = Blue
darkrp = DarkRP

GM.Name = "DarkRP"

DeriveGamemode("sandbox")

--[[
local _include = include
local include = function(...)
	local t = SysTime()
	_include(...)
	t = math.floor((SysTime() - t) * 1000)
	if t >= 10 then
		print((...), t)
	end
end
]]

local function LoadModules(root, gm)
	local files, folders = file.Find(root .. "*", "LUA")
	local loaded = {}

	table.RemoveByValue(folders, "language")
	table.insert(folders, 1, "language")

	function darkrp.require(d)
		if loaded[d] then return end
		loaded[d] = true
		if gm.Config.DisabledModules[d] then return end
		local clientFiles

		for _, f in ipairs(file.Find(root .. d .. "/sh_*.lua", "LUA")) do
			if f == "sh_interface.lua" then continue end
			if f:EndsWith("_dev.lua") and not (server.dev or server.alias == "rudrp2") then continue end
			local manifest = include(root .. d .. "/" .. f)
			if f == "sh_init.lua" and type(manifest) == "table" then clientFiles = manifest.client end
		end
		for _, f in ipairs(clientFiles or file.Find(root .. d .. "/cl_*.lua", "LUA")) do
			if f == "cl_interface.lua" then continue end
			if f:EndsWith("_dev.lua") and not (server.dev or server.alias == "rudrp2") then continue end
			include(root .. d .. "/" .. f)
		end
		if not game.IsDedicated() then
			for _, f in pairs(file.Find(root .. d .. "/_cl_*.lua", "LUA")) do
				if f:EndsWith("_dev.lua") and not (server.dev or server.alias == "rudrp2") then continue end
				include(root .. d .. "/" .. f)
			end
		end
	end

	for _, d in ipairs(folders) do darkrp.require(d) end
end

GM.Config = {} -- mistake? look in init.lua
DarkRP.Config = GM.Config
DarkRP.config = GM.Config

include("config/config.lua")
include("config/restrictions.lua")
include("libraries/fn.lua")
include("libraries/interfaceloader.lua")
include("libraries/disjointset.lua")
DarkRP.Polygon = include("libraries/polygon.lua")
sfs = include("libraries/sfs.lua")
include("libraries/parse_model.lua")
include("libraries/object.lua")
include("libraries/custommesh.lua")
include("libraries/rendertarget.lua")
include("libraries/proceduraltextures.lua")
include("libraries/mapframework.lua")
DarkRP.MenuActions = include("libraries/menu_actions.lua")
include("modules/editor/document/init.lua")

LoadModules(GM.FolderName .. "/gamemode/modules/", GM)

DarkRP.finish()

hook.AddRunWatch("loadCustomDarkRPItems")
local function load()
	print("ld schema")

	local root = GAMEMODE.FolderName .. "/gamemode/config/"
	include(root .. "jobs.lua")
	include(root .. "shipments.lua")
	include(root .. "entities.lua")
	include(root .. "food.lua")
	include(root .. "ammo.lua")

	hook.Run("loadCustomDarkRPItems")
end
hook.Add("Initialize", "GMInit", load)
hook.Add("OnReloaded", "GMInit", load)

print("\n\n\n")

