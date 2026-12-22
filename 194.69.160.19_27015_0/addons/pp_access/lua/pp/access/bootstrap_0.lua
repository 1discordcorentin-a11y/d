-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/bootstrap.lua
if SERVER then
    AddCSLuaFile("autorun/pp_access_loader.lua")
    AddCSLuaFile("entities/pp_access_hacker_drop/cl_init.lua")
    AddCSLuaFile("entities/pp_access_hacker_drop/shared.lua")
    AddCSLuaFile("pp/access/bootstrap.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_access.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_admin.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_hacking.lua")
    AddCSLuaFile("pp/access/modules/doors/entries/pp_access_loader.lua")
    AddCSLuaFile("pp/access/modules/doors/sh_admin_contract.lua")
    AddCSLuaFile("pp/access/modules/doors/sh_config.lua")
    AddCSLuaFile("pp/access/modules/doors/sh_services.lua")
    AddCSLuaFile("weapons/weapon_pp_access_hacker/shared.lua")
end
local entries={
    ["223"]="pp/access/modules/doors/entries/pp_access_loader.lua",
}
return function(key)
    local path=entries[key]
    if not path then error("pp_access unknown entry: "..tostring(key),0) end
    local result=include(path)
    if result~=true then error("pp_access incomplete entry: "..path,0) end
    return result
end

