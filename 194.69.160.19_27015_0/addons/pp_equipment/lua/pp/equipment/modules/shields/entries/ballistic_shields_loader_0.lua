-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shields/entries/ballistic_shields_loader.lua
return function(...)
if SERVER then
	AddCSLuaFile("pp/equipment/modules/shields/cl_bs_util.lua")
	AddCSLuaFile( "pp/equipment/modules/shields/sh_bs_util.lua" )
	AddCSLuaFile( "pp/equipment/modules/shields/sh_bs_lang.lua" )
	AddCSLuaFile("pp/equipment/modules/shields/sh_config.lua")
	AddCSLuaFile("pp/equipment/modules/shields/sh_bs_blocking.lua")
	resource.AddWorkshop("1819166858")
	resource.AddFile("resource/fonts/bfhud.ttf")
end
include( "pp/equipment/modules/shields/sh_config.lua" )
include("pp/equipment/modules/shields/sh_bs_blocking.lua")
include( "pp/equipment/modules/shields/cl_bs_util.lua" )
include( "pp/equipment/modules/shields/sh_bs_util.lua" )
include( "pp/equipment/modules/shields/sh_bs_lang.lua" )
if SERVER then include("pp/equipment/modules/shields/sv_bs_util.lua") end

end

