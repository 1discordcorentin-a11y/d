-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/bootstrap.lua
if SERVER then
    AddCSLuaFile("pp/consumables/bootstrap.lua")
    AddCSLuaFile("pp/consumables/modules/alcohol/entries/pp_alcohol.lua")
    AddCSLuaFile("pp/consumables/modules/cooking/entries/pp_cooking.lua")
end
return function(entry)
    if entry=="autorun/pp_alcohol.lua" then
        local execute=include("pp/consumables/modules/alcohol/entries/pp_alcohol.lua")
        if not isfunction(execute) then error("PP consumables incomplete entry: autorun/pp_alcohol.lua",0) end
        return execute()
    elseif entry=="autorun/pp_cooking.lua" then
        local execute=include("pp/consumables/modules/cooking/entries/pp_cooking.lua")
        if not isfunction(execute) then error("PP consumables incomplete entry: autorun/pp_cooking.lua",0) end
        return execute()
    end
    error("PP consumables unknown entry: "..tostring(entry),0)
end

