-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/warnings/bootstrap.lua
PPWarnings = PPWarnings or {}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/admin/modules/warnings/sh_contract.lua")
    AddCSLuaFile("pp/admin/modules/warnings/cl_warnings.lua")
end

include("pp/admin/modules/warnings/sh_contract.lua")

if SERVER then
    include("pp/admin/modules/warnings/sv_warnings.lua")
else
    include("pp/admin/modules/warnings/cl_warnings.lua")
end

