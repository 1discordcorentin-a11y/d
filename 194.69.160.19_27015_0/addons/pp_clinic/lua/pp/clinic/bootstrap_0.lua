-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/bootstrap.lua
if SERVER then
    AddCSLuaFile("pp/clinic/bootstrap.lua")
    AddCSLuaFile("pp/clinic/modules/augmentations/entries/pp_augmentations.lua")
    AddCSLuaFile("pp/clinic/modules/reprinting/entries/pp_reprinting_loader.lua")
end
return function(entry)
    if entry=="autorun/pp_augmentations.lua" then
        local execute=include("pp/clinic/modules/augmentations/entries/pp_augmentations.lua")
        if not isfunction(execute) then error("PP clinic incomplete entry: autorun/pp_augmentations.lua",0) end
        return execute()
    elseif entry=="autorun/pp_reprinting_loader.lua" then
        local execute=include("pp/clinic/modules/reprinting/entries/pp_reprinting_loader.lua")
        if not isfunction(execute) then error("PP clinic incomplete entry: autorun/pp_reprinting_loader.lua",0) end
        return execute()
    end
    error("PP clinic unknown entry: "..tostring(entry),0)
end

