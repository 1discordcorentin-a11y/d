-- oink.industries
-- lua source: addons/addons_misc/lua/autorun/ch_purge_initialize.lua
-- INITIALIZE SCRIPT

if SERVER then
	for k, v in ipairs( file.Find( "ch_purge/shared/*.lua", "LUA" ) ) do
		include( "ch_purge/shared/" .. v )
		AddCSLuaFile( "ch_purge/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/shared/config/*.lua", "LUA" ) ) do
		include( "ch_purge/shared/config/" .. v )
		AddCSLuaFile( "ch_purge/shared/config/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/server/*.lua", "LUA" ) ) do
		include( "ch_purge/server/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/server/sql/*.lua", "LUA" ) ) do
		include( "ch_purge/server/sql/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_purge/client/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/client/vgui/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_purge/client/vgui/" .. v )
	end
end

if CLIENT then
	for k, v in ipairs( file.Find( "ch_purge/shared/*.lua", "LUA" ) ) do
		include( "ch_purge/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/shared/config/*.lua", "LUA" ) ) do
		include( "ch_purge/shared/config/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/client/*.lua", "LUA" ) ) do
		include( "ch_purge/client/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_purge/client/vgui/*.lua", "LUA" ) ) do
		include( "ch_purge/client/vgui/" .. v )
	end
end
