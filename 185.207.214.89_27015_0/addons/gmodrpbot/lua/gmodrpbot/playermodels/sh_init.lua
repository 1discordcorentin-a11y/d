-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/playermodels/sh_init.lua
local PLAYER = FindMetaTable('Player')

function PLAYER:IsWearingShopModel()
    local products = self:GetNetVar('mb_products')
    if not products then return false end

    local model = string.lower(self:GetModel())
    for id in pairs(products) do
        local info = MCrafts.Models[id]
        if info and string.lower(info.model) == model then return true end
    end

    return false
end

hook.Add("Move", "MB_ModelRunSpeed", function(ply, mv)
    if not ply:IsSprinting() or ply:GetMoveType() ~= MOVETYPE_WALK then return end
    if not ply:IsWearingShopModel() then return end
    if eventmenu and eventmenu.EffectsDisabled(ply) then return end
    if ply:GetNWBool('isHandcuffed') or ply:IsZiptied() or ply:IsCarrying() then return end

    local speed = math.min(mv:GetMaxClientSpeed(), mv:GetMaxSpeed()) * 1.25
    mv:SetMaxClientSpeed(speed)
    mv:SetMaxSpeed(speed)
end)

function PLAYER:HasUniqueModel()
    local model = string.lower(self:GetModel())

    local custom = self:GetNetVar('PlayerModels')
    if custom ~= nil then
        for _, item in ipairs(custom) do
            local info = MCrafts.Models[item]
            if info == nil then continue end

            local this = info.model
            if this == nil then continue end

            this = string.lower(this)
            if model ~= this then continue end

            return true
        end
    end

    for _, info in pairs(MCrafts.lists) do
        local limit = info.limit or info.recipe
        if limit == nil then continue end

        local this = info.target
        if this == nil then continue end

        this = string.lower(this)
        if model ~= this then continue end

        return true
    end

    return false
end



