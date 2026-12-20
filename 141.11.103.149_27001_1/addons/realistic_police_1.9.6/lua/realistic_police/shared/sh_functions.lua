-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/realistic_police/shared/sh_functions.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/


--[[ Make sure sentence exist and also langage exist]]
function Realistic_Police.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Police.Language[Realistic_Police.Lang]) and Realistic_Police.Language[Realistic_Police.Lang][string] or "Lang Problem"

    if istable(Realistic_Police.Language[Realistic_Police.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Police.Language["en"]) and isstring(Realistic_Police.Language["en"][sentence]) then
        result = Realistic_Police.Language["en"][sentence]
    end

    return result
end

-- [[ Get all vehicles list ]]
function Realistic_Police.GetAllVehicles()
    local vehicles = {}

    Realistic_Police.VehiclesListNames = Realistic_Police.VehiclesListNames or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
    
    for k, v in ipairs(Realistic_Police.VehiclesListNames) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

        for class, v in pairs(list.Get(v)) do
            vehicles[class] = {
                ["Model"] = v["Model"],
                ["Class"] = class,
                ["Name"] = v.Name or class,
            }
        end
    end
    
    for k, v in pairs(list.Get("SWVehicles")) do
        if not isstring(v["EntModel"]) or not isstring(v["ClassName"]) or not isstring(v["PrintName"]) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46
        
        vehicles[v["ClassName"]] = {
            ["Model"] = v["EntModel"],
            ["Class"] = v["ClassName"],
            ["Name"] = v["PrintName"] or k,
            ["SWVehicle"] = true
        }
    end

    for k, v in ipairs(Realistic_Police.VehiclesAddedManually) do
        if not isstring(v["Model"]) or not isstring(v["Class"]) or not isstring(v["Name"]) then continue end
        
        vehicles[v["Class"]] = {
            ["Model"] = v["Model"],
            ["Class"] = v["Class"],
            ["Name"] = v["Name"] or v["Class"],
            [v.VehicleType] = true,
        }
    end

    local getList = scripted_ents.GetList()

    if Glide && istable(Glide) then
        for class, _ in pairs(getList) do

            if scripted_ents.IsBasedOn(class, "base_glide") then
                local vehicleTable = scripted_ents.Get(class)
                if not istable(vehicleTable) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

                local model = vehicleTable["ChassisModel"]
                if not isstring(model) then continue end

                vehicles[class] = {
                    ["Model"] = model,
                    ["Class"] = class,
                    ["Name"] = class,
                    ["GlideVehicle"] = true
                }
            end
        end
    end

    return vehicles
end

function Realistic_Police.IsVehicle(ent)
    if not IsValid(ent) then return false end

    Realistic_Police.VehiclesCached = Realistic_Police.VehiclesCached or Realistic_Police.GetAllVehicles()

    local parent = ent:GetParent()

    if IsValid(parent) then
        ent = parent
    end

    local class = ""

    if ent.GetVehicleClass && isfunction(ent.GetVehicleClass) then
        class = ent:GetVehicleClass()
    else
        class = ent:GetClass()
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    return istable(Realistic_Police.VehiclesCached[class])
end

function Realistic_Police.GetVehicleClass(ent)
    if ent.GetVehicleClass && isfunction(ent.GetVehicleClass) then
        return ent:GetVehicleClass()
    else
        return ent:GetClass()
    end
end

