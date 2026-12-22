-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/entry_shared.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("radio_policy")
aradio = aradio or {
    Config = {},
    NetworkAreas = {},
    Channels = {},
}

local function include_dir(dir)
    local files, folders = file.Find(dir .. "*", "LUA")

    for k,v in ipairs(files) do
        local prefix = string.sub(v, 1, 3)
        local file_dir = dir .. v

        if aradio.disable_hitman and string.find(file_dir, "darkweb") then continue end

        if prefix == "sh_" then
            if SERVER then
                AddCSLuaFile(file_dir)
            end
            include(file_dir)
        elseif prefix == "sv_" and SERVER then
            include(file_dir)
        elseif prefix == "cl_" then
            if SERVER then
                AddCSLuaFile(file_dir)
            else
                include(file_dir)
            end
        else
            print("[aradio] Can't include " .. v .. ", wrong prefix")
            continue
        end
    end

    for k, v in ipairs(folders) do
        include_dir(dir .. v .. "/")
    end
end

include("pp/communications/modules/radio/sh_config.lua")

if !aradio.Config then
    print("[ARadio] An error occurred while loading the configuration, check for typing errors")
end

if SERVER then
    resource.AddFile("sound/pp_radio/transmission_static.wav")
    AddCSLuaFile("pp/communications/modules/radio/sh_config.lua")
    AddCSLuaFile("pp/communications/modules/radio/languages/" .. aradio.Config.Lang .. ".lua")
end

include("pp/communications/modules/radio/languages/" .. aradio.Config.Lang .. ".lua")

include_dir("pp/communications/modules/radio/code/")
hook.Run("aradio_PostLoad")

for k, v in pairs(aradio.Config.RadioGroups) do
    aradio.Channels[k] = {
        members = {},
        restrict = true,
    }
end

aradio.PPReady=true
hook.Run("PPARadio.Ready",aradio)
return true

