-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/entry_shared.lua
if SERVER then AddCSLuaFile("pp/interface/modules/afk_system/client/cl_status.lua") AddCSLuaFile("pp/interface/bootstrap.lua") end
local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("hud_core")
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.Version = "2.19.0"

local clientFiles = {
    "pp/interface/modules/hud/sh_config.lua",
    "pp/interface/modules/hud/cl_theme.lua",
    "pp/interface/modules/hud/cl_core.lua",
    "pp/interface/modules/hud/cl_hud_control.lua",
    "pp/interface/modules/hud/cl_notifications.lua",
    "pp/interface/modules/hud/cl_weaponselect.lua",
    "pp/interface/modules/hud/cl_crosshair.lua",
    "pp/interface/modules/hud/cl_chatbox.lua",
    "pp/interface/modules/hud/cl_scoreboard.lua",
    "pp/interface/modules/hud/cl_staff_noclip.lua",
    "pp/interface/modules/hud/cl_support.lua",
    "pp/interface/modules/hud/cl_pause_palette.lua",
    "pp/interface/modules/hud/cl_pause_menu.lua",
    "pp/interface/modules/camera/cl_scene_cinematic.lua",
    "pp/interface/modules/hud/cl_hud.lua",
}

local function PP_HUD_SafeInclude(path)
    local ok, err = pcall(include, path)
    if ok and err~=true then ok=false err="incomplete file" end
    if not ok then
        MsgC(Color(255, 90, 90), "[pp_custom_hud] Échec du chargement : " .. tostring(path) .. "\n" .. tostring(err) .. "\n")
        return false
    end
    return true
end

if SERVER then
    for _, path in ipairs(clientFiles) do
        AddCSLuaFile(path)
    end

    include("pp/interface/modules/hud/sh_config.lua")
    PP_HUD_SafeInclude("pp/interface/modules/hud/sv_support.lua")
end

if CLIENT then
    PP.HUD.BeginCustomLoading()
    local complete=true
    for _,path in ipairs(clientFiles) do
        if not PP_HUD_SafeInclude(path) then complete=false end
    end
    PP.HUD.CustomFilesLoaded=complete
end
return true

