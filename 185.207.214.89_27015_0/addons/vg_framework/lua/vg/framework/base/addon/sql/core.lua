-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/core.lua
local ADDON = vg.getAddonMeta()

vg.database = vg.database or {
    classes = {},
    models = {},
    providers = {},
}

local db = vg.database

function ADDON:SetupProvider(data)
    data = data or {}

    local provider = data.provider or (data.enabled and 'mysql' or 'sqlite')
    data.provider = provider

    self.database = data
    self:Initialize()
end

function ADDON:GetProvider()
    local database = self.database
    
    return database.provider
end

function ADDON:GetProviderData()
    local provider = self:GetProvider()
    
    return db.providers[provider]
end

function ADDON:CreateModel(modelID, data)
    local model = db.model.new(modelID, data, self)
    local providerData = self:GetProviderData()
    
    db.models[modelID] = model

    local query = model:ParseCreateTable() or ''
    providerData:Query(query)

    return model
end

function ADDON:Initialize()
    local database = self.database
    local provider = self:GetProviderData()
    
    provider:Connect(database, function(status)
        if not status then
            self:Print('Failed to connect to database')
            return
        end

        self:Print('Connected to database')
        self:RegisterTable()

        hook.Run('vg.onDatabaseConnected')
    end)
end
