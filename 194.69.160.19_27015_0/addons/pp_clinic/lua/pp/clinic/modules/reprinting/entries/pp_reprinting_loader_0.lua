-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/reprinting/entries/pp_reprinting_loader.lua
return function(...)
PPReprint = PPReprint or {}
if SERVER then
    AddCSLuaFile("pp/clinic/modules/reprinting/sh_config.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/sh_core.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/cl_cinematic.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/cl_capsule_fx.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/cl_module_boot.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/sh_character_boot.lua")
end
include("pp/clinic/modules/reprinting/sh_config.lua")
include("pp/clinic/modules/reprinting/sh_core.lua")
include("pp/clinic/modules/reprinting/sh_character_boot.lua")
if SERVER then
    include("pp/clinic/modules/reprinting/sv_capsules.lua")
    include("pp/clinic/modules/reprinting/sv_reprinting.lua")
else
    include("pp/clinic/modules/reprinting/cl_cinematic.lua")
    include("pp/clinic/modules/reprinting/cl_module_boot.lua")
    include("pp/clinic/modules/reprinting/cl_capsule_fx.lua")
end

end

