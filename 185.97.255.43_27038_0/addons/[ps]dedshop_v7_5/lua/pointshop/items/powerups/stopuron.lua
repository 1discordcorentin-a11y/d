-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/powerups/stopuron.lua
ITEM.Name = 'Анти-урон от падения'
ITEM.Price = 25000
ITEM.Model = 'models/props_junk/GlassBottle01a.mdl'
ITEM.Bone = 'ValveBiped.Bip01_Spine2'

-- Глобальный хук один раз
hook.Add("EntityTakeDamage", "FallDamageBlock", function(victim, dmginfo)
    if victim:IsPlayer() and dmginfo:IsFallDamage() then
        if victim._HasFallDamageItem then
            dmginfo:SetDamage(0)
        end
    end
end)

function ITEM:OnEquip(ply, modifications)
    ply._HasFallDamageItem = true
end

function ITEM:OnHolster(ply)
    ply._HasFallDamageItem = false
end

function ITEM:OnSell(ply)
    ply._HasFallDamageItem = false
end

function ITEM:ModifyClientsideModel(ply, model, pos, ang)
    return model, pos, ang
end

