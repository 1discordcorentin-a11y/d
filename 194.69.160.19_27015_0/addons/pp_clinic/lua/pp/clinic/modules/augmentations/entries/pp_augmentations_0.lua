-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/entries/pp_augmentations.lua
return function(...)
local ppProject = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(ppProject) end
ppProject.RequirePhase("permissions")
ppProject.RequirePhase("runtime")
ppProject.RequirePhase("characters_catalogue")
if SERVER then ppProject.RequirePhase("characters_server") end
PP_Augmentations = PP_Augmentations or {}
local shared = {"sh_config.lua", "sh_catalog.lua", "sh_core.lua", "sh_state_codec.lua", "sh_visuals.lua", "sh_bodies.lua", "sh_previews.lua"}
local clients = {"cl_sync.lua", "cl_menu.lua", "cl_effects.lua", "cl_bones.lua", "cl_models.lua", "cl_clinic_controls.lua", "cl_clinic.lua", "cl_vehicle_limbs.lua"}
for _, name in ipairs(shared) do
    if SERVER then AddCSLuaFile("pp/clinic/modules/augmentations/" .. name) end
    include("pp/clinic/modules/augmentations/" .. name)
end
for _, name in ipairs(clients) do
    if SERVER then AddCSLuaFile("pp/clinic/modules/augmentations/" .. name)
    else include("pp/clinic/modules/augmentations/" .. name) end
end
if SERVER then
    include("pp/clinic/modules/augmentations/sv_storage.lua")
    include("pp/clinic/modules/augmentations/sv_sync.lua")
    include("pp/clinic/modules/augmentations/sv_system.lua")

    local A = PP_Augmentations
    local skeletonModel = "models/player/breen.mdl"
    hook.Add("InitPostEntity", "PP.Augmentations.PrecacheLimbs", function()
        if not A.Config.DrawLimbs then return end
        local seen = {[skeletonModel] = true}
        util.IsValidModel(skeletonModel)
        for slot = 1, 4 do
            for _, definition in ipairs(A.Items[slot]) do
                local model = definition.Model
                if isstring(model) and not seen[model] and file.Exists(model, "GAME") then
                    seen[model] = true
                    util.IsValidModel(model)
                end
            end
        end
    end)

    local function addContent(folder)
        local files, dirs = file.Find(folder .. "/*", "GAME")
        for _, name in ipairs(files) do resource.AddFile(folder .. "/" .. name) end
        for _, name in ipairs(dirs) do addContent(folder .. "/" .. name) end
    end
    for _, folder in ipairs({"models/geralts_augmentations", "materials/geralts_augmentations", "materials/models/geralts_augmentations"}) do addContent(folder) end

end

end

