-- oink.industries
-- lua source: addons/pp_appearance/lua/pp/appearance/bootstrap.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/appearance/modules/wardrobe/bootstrap.lua")
    AddCSLuaFile("pp/appearance/modules/wardrobe/client/cl_wardrobe.lua")
    AddCSLuaFile("pp/appearance/modules/wardrobe/client/cl_wardrobe_admin.lua")
    AddCSLuaFile("pp/appearance/modules/wardrobe/shared/sh_wardrobe_policy.lua")
end
local M = {}
function M.Wardrobe()
    return include("pp/appearance/modules/wardrobe/bootstrap.lua")
end
return M

