-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/entries/pp_arc9_progression_loader.lua
return function(...)
local ppProject = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(ppProject) end
ppProject.RequirePhase("permissions")
ppProject.RequirePhase("runtime")
ppProject.RequirePhase("characters_catalogue")
if SERVER then ppProject.RequirePhase("characters_server") end
PP_ARC9 = PP_ARC9 or {}
PP_ARC9.Version = "1.0.2"

local sharedFiles = {
    "pp/arsenal/modules/progression/sh_config.lua",
    "pp/arsenal/modules/progression/sh_compat.lua",
    "pp/arsenal/modules/progression/sh_core.lua",
    "pp/arsenal/modules/progression/sh_tree_policy.lua",
    "pp/arsenal/modules/progression/sh_incendiary_compat.lua",
    "pp/arsenal/modules/progression/sh_firemode_compat.lua",
    "pp/arsenal/modules/progression/sh_crossbow_capacity.lua",
    "pp/arsenal/modules/progression/sh_countermeasures.lua",
    "pp/arsenal/modules/progression/sh_target_attachment_safety.lua"
}

local function safeInclude(path)
    local ok, err = pcall(include, path)
    if not ok then
        MsgC(Color(255, 90, 90), "[PP ARC9] Échec du chargement de " .. tostring(path) .. " : " .. tostring(err) .. "\n")
    end
end

if SERVER then
    for _, path in ipairs(sharedFiles) do AddCSLuaFile(path) end
    AddCSLuaFile("pp/arsenal/modules/progression/cl_progression.lua")
    AddCSLuaFile("pp/arsenal/modules/progression/cl_settings_fix.lua")
    AddCSLuaFile("pp/arsenal/modules/progression/cl_scope_compat.lua")
    AddCSLuaFile("pp/arsenal/modules/progression/cl_thermal_compat.lua")
end

for _, path in ipairs(sharedFiles) do safeInclude(path) end

if SERVER then
    safeInclude("pp/arsenal/modules/progression/sv_progression.lua")
    safeInclude("pp/arsenal/modules/progression/sv_attachment_guard.lua")
    safeInclude("pp/arsenal/modules/progression/sv_settings_fix.lua")
else
    safeInclude("pp/arsenal/modules/progression/cl_progression.lua")
    safeInclude("pp/arsenal/modules/progression/cl_settings_fix.lua")
    safeInclude("pp/arsenal/modules/progression/cl_scope_compat.lua")
    safeInclude("pp/arsenal/modules/progression/cl_thermal_compat.lua")
end

end

