-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_tablet_guardian.lua
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("pp/air_support/devices/sh_field_stations.lua")
end

include("pp/air_support/devices/sh_field_stations.lua")(ENT, "pp_tablet_guardian")

