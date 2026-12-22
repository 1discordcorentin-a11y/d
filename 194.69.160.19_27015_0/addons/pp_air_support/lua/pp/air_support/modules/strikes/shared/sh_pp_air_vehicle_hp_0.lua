-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_pp_air_vehicle_hp.lua
-- Les valeurs de coque et de bouclier appartiennent aux classes LVS.
if SERVER then
    AddCSLuaFile()
    for _, name in ipairs({"he", "heavy", "fire", "smoke"}) do
        resource.AddFile("materials/pp_air_support/strikes/" .. name .. ".png")
    end
end

return true

