-- oink.industries
-- lua source: addons/pp_air_support/lua/autorun/pp_tablet_devices.lua
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("pp/air_support/devices/sh_devices.lua")
	AddCSLuaFile("pp/air_support/devices/sh_multidevice.lua")
	AddCSLuaFile("pp/air_support/devices/sh_zipline.lua")
	AddCSLuaFile("pp/air_support/devices/sh_emitter.lua")
end

include("pp/air_support/devices/sh_devices.lua")
include("pp/air_support/devices/sh_multidevice.lua")
include("pp/air_support/devices/sh_zipline.lua")

