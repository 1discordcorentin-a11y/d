-- oink.industries
-- lua source: addons/ch_garbage_system/lua/autorun/ch_garbage_system_initialize.lua
-- INITIALIZE SCRIPT
if SERVER then
	for k, v in ipairs( file.Find( "ch_garbage_system/shared/*.lua", "LUA" ) ) do
		include( "ch_garbage_system/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_garbage_system/shared/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_garbage_system/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_garbage_system/server/*.lua", "LUA" ) ) do
		include( "ch_garbage_system/server/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_garbage_system/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_garbage_system/client/" .. v )
	end
end

if CLIENT then
	for k, v in ipairs( file.Find( "ch_garbage_system/shared/*.lua", "LUA" ) ) do
		include( "ch_garbage_system/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_garbage_system/client/*.lua", "LUA" ) ) do
		include( "ch_garbage_system/client/" .. v )
	end
end
