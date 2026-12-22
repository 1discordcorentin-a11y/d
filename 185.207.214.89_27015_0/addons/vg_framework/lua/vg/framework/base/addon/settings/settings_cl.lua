-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/settings/settings_cl.lua
local ADDON = vg.getAddonMeta()

function ADDON:GetDefault(name)
    return self.defaults[name]
end

net.Receive('vg.addon.setting.sync', function()
    if not IsValid(LocalPlayer()) then return end

    local addonName = net.ReadString()
    local name = net.ReadString()
    local setting = vg.net.readTable()
    setting = setting[1]

    local addon = vg.getAddon(addonName)
    if not addon then return end

    
    addon.defaults[name] = setting
    hook.Run('vg.setting.updated', addonName)
end)

net.Receive('vg.addon.setting.syncAll', function()
    if not IsValid(LocalPlayer()) then return end
    
    local addonName = net.ReadString()
    local settings = vg.net.readTable()
    local isRefresh = net.ReadBool()

    local addon = vg.getAddon(addonName)
    if not addon then return end

    for name, setting in pairs(settings) do
        addon.defaults[name] = setting

        local configSetting = addon.configSettings[name]
        if addon.configSettings[name] and not configSetting.custom then
            addon:CreateSetting(name, setting)
        end
    end

    if isRefresh then
        hook.Run('vg.setting.updated', addonName)
    else
        hook.Run('vg.settings.initializedDefaults', addonName)
    end
end)
