-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/cooking/entries/pp_cooking.lua
return function(...)
local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then project.RequirePhase("use_holds") end
PPCooking=PPCooking or {}
for _,name in ipairs({"sh_config.lua","sh_cooking.lua"}) do
    if SERVER then AddCSLuaFile("pp/consumables/modules/cooking/"..name) end
    include("pp/consumables/modules/cooking/"..name)
end
if SERVER then
    AddCSLuaFile("pp/consumables/modules/cooking/cl_menu.lua")
    include("pp/consumables/modules/cooking/sv_cooking.lua")
else include("pp/consumables/modules/cooking/cl_menu.lua") end

end

