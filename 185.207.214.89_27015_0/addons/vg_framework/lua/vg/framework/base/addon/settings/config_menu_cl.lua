-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/settings/config_menu_cl.lua
local ADDON = vg.getAddonMeta()

ADDON.configCategories = {}
ADDON.configSettings = {}

function ADDON:RegisterConfigCategory(id, categoryName, icon, panelClass, adminOnly)
    local category = {
        id = id,
        name = categoryName,
        icon = icon,
        items = {},
        panelClass = panelClass,
        adminOnly = adminOnly
    }

    self.configCategories[id] = category

    return id
end

function ADDON:RegisterConfigSetting(settingID)
    local setting = {
        addon = self,
        settingID = settingID,
        name = nil,
        icon = nil,
        description = nil,
        type = nil,
        category = 1,
    }

    setmetatable(setting, ADDON)

    self.configSettings[settingID] = setting

    return setting
end

function ADDON:GetConfigSetting(settingID)
    return self.configSettings[settingID]
end

do
    local accessor = vg.accessor

    local function setter(self, field, value)
        self[field] = value

        return self
    end

    local defaults = {
        'name',
        'description',
        'type',
        'icon',
        'values',
        'custom',
        'canChange',
    }

    for _, field in ipairs(defaults) do
        accessor.create(ADDON, field, {
            set = function(self, value)
                setter(self, field, value)
            end
        })
    end

    accessor.create(ADDON, 'category', {
        set = function(self, value)
            local category = self.addon.configCategories[value]
            category.items[self.settingID] = self

            setter(self, 'category', value)
        end
    })
end
