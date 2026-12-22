-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/crash/entries/zz_pp_lvs_crash_safety.lua
if CLIENT and PPLVSCrash and isfunction(PPLVSCrash.CameraCleanup) then PPLVSCrash.CameraCleanup() end
if SERVER then
 AddCSLuaFile("pp/lvs/modules/crash/entries/zz_pp_lvs_crash_safety.lua")
 AddCSLuaFile("pp/lvs/modules/crash/sh_config.lua")
 AddCSLuaFile("pp/lvs/modules/crash/cl_camera.lua")
end
local number=include("pp/lvs/modules/crash/sh_config.lua")
local path=SERVER and "pp/lvs/modules/crash/sv_crash.lua" or "pp/lvs/modules/crash/cl_camera.lua"
local install=include(path)
if not isfunction(number) or not isfunction(install) then error("PPLVSCrash incomplete include: "..path) end
install(PPLVSCrash,number)
return true

