-- oink.industries
-- lua source: addons/cloud-gaming/lua/autorun/cloud-gaming-shit.lua
if (SERVER) then
	AddCSLuaFile()
	AddCSLuaFile("cloud-gaming-shit/cloud.lua")
end

include("cloud-gaming-shit/cloud.lua")
