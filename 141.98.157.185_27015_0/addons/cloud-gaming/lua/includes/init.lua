-- oink.industries
-- lua source: addons/cloud-gaming/lua/includes/init.lua
-- Init
if (SERVER) then
	AddCSLuaFile()
	AddCSLuaFile("cloud-gaming-shit/cloud_preload.lua")
	AddCSLuaFile("_init.lua")
end
include("cloud-gaming-shit/cloud_preload.lua")
include("_init.lua")

