-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/ent_coral_shield/cl_init.lua
include("shared.lua")

local fragments = {}
for index = 1, 6 do
    local path = string.format("pp/equipment/modules/shield_generator/client_bundle_%02d.lua", index)
    local fragment = include(path)
    if not isstring(fragment) then
        ErrorNoHalt("[PP Shield Generator] Fragment client invalide : " .. path .. "\n")
        return
    end
    fragments[index] = fragment
end

local compiled = CompileString(table.concat(fragments), "pp_shield_generator/client_bundle", false)
if isfunction(compiled) then
    compiled()
else
    ErrorNoHalt("[PP Shield Generator] Compilation du rendu client impossible : " .. tostring(compiled) .. "\n")
end
