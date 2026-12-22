-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/compat/runtime/entries/zz_pp_runtime_fixes.lua
return function(...)
if SERVER then
    AddCSLuaFile("pp/equipment/modules/compat/runtime/entries/zz_pp_runtime_fixes.lua")
    AddCSLuaFile("pp/equipment/modules/compat/runtime/entries/client/zz_pp_runtime_fixes_client.lua")
    AddCSLuaFile("pp/interface/modules/compat/runtime/cl_menu.lua")
    AddCSLuaFile("pp/arsenal/modules/compat/runtime/cl_sw_bombs.lua")
    AddCSLuaFile("pp/equipment/modules/compat/runtime/cl_outfit_visibility.lua")
    PPRuntimeFixes=PPRuntimeFixes or {}
    include("pp/arsenal/modules/compat/runtime/sv_suppression.lua")
end

end

