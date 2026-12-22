-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/bootstrap.lua
if SERVER then
    AddCSLuaFile("pp/arsenal/bootstrap.lua")
    AddCSLuaFile("pp/arsenal/modules/progression/entries/pp_arc9_progression_loader.lua")
    AddCSLuaFile("pp/arsenal/modules/bombs/entries/pp_tactical_bombs.lua")
    AddCSLuaFile("pp/arsenal/modules/armory/entries/sh_pp_armory_capacity.lua")
    AddCSLuaFile("pp/arsenal/modules/compat/flamethrower/entries/sh_pp_flamethrower_localization.lua")
end
return function(entry)
    if entry=="autorun/pp_arc9_progression_loader.lua" then
        local execute=include("pp/arsenal/modules/progression/entries/pp_arc9_progression_loader.lua")
        if not isfunction(execute) then error("PP arsenal incomplete entry: autorun/pp_arc9_progression_loader.lua",0) end
        return execute()
    elseif entry=="autorun/pp_tactical_bombs.lua" then
        local execute=include("pp/arsenal/modules/bombs/entries/pp_tactical_bombs.lua")
        if not isfunction(execute) then error("PP arsenal incomplete entry: autorun/pp_tactical_bombs.lua",0) end
        return execute()
    elseif entry=="autorun/sh_pp_armory_capacity.lua" then
        local execute=include("pp/arsenal/modules/armory/entries/sh_pp_armory_capacity.lua")
        if not isfunction(execute) then error("PP arsenal incomplete entry: autorun/sh_pp_armory_capacity.lua",0) end
        return execute()
    elseif entry=="autorun/sh_pp_flamethrower_localization.lua" then
        local execute=include("pp/arsenal/modules/compat/flamethrower/entries/sh_pp_flamethrower_localization.lua")
        if not isfunction(execute) then error("PP arsenal incomplete entry: autorun/sh_pp_flamethrower_localization.lua",0) end
        return execute()
    end
    error("PP arsenal unknown entry: "..tostring(entry),0)
end

