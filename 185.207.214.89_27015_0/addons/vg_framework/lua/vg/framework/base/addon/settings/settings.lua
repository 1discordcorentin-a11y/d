-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/settings/settings.lua
local ADDON = vg.getAddonMeta()

local pon = vg.pon

local function waitSimple(condition, callback)
    local function check()
        if condition() then
            callback()
        else
            timer.Simple(1, check)
        end
    end

    check()
end

function ADDON:RegisterTable()
    local addonName = self.name

    local data = {
        settingID = 'varchar(255) @id',
        data = 'text',
    }

    self.model = self:CreateModel('vg_settings_' .. addonName, data)

    self.defaults = {}
    self.settings = {}
    self.callbacks = {}

    self:InitializeSettings()
end

function ADDON:GetModel(callback)
    waitSimple(function()
        return self.settingInitialize
    end, function()
        callback(self.model)
    end)
end

function ADDON:CreateSetting(name, setting)
    self:GetModel(function(model)
        if SERVER then
            self.defaults[name] = setting
        end

        local callbacks = self.callbacks[name]
        if callbacks then
            for _, func in pairs(callbacks) do
                func(self.settings[name] or setting)
            end
        end

        if self.settings[name] then return end
        self.settings[name] = setting

        if istable(setting) then
            setting = pon.encode(setting)
        end

        model:Insert({
            settingID = name,
            data = setting
        })

        if SERVER then
            self.defaults[name] = setting

            hook.Run('vg.setting.updated', self, name, setting)
        end
    end)
end

function ADDON:UpdateSetting(name, setting, noSync)
    self.settings[name] = setting

    local callbacks = self.callbacks[name]
    if callbacks then
        for _, func in pairs(callbacks) do
            func(setting)
        end
    end

    if SERVER and not noSync then
        hook.Run('vg.setting.updated', self, name, setting)
    end
    
    if istable(setting) then
        setting = pon.encode(setting)
    end

    local model = self.model
    model:Update({ settingID = name }, { data = setting })
end

function ADDON:GetSetting(name, callback, once)
    self:GetModel(function()
        self.callbacks[name] = self.callbacks[name] or {}

        if not once then
            local data = self.callbacks[name]
            data[#data + 1] = callback
        end

        local setting = self.settings[name]
        callback(setting)
    end)
end

function ADDON:InitializeSettings()
    local model = self.model

    model:Select({})
        :Then(function(data)
            for i = 1, #data do
                local setting = data[i]

                local isEncoded = pon.isEncoded(setting.data)
                if isEncoded then
                    setting.data = pon.decode(setting.data)
                end

                self.settings[setting.settingID] = setting.data
            end

            self.settingInitialize = true
            hook.Run('vg.settings.initialized', self)
        end)
        :Catch(function()
            self.settingInitialize = true
            hook.Run('vg.settings.initialized', self)
        end)
end
