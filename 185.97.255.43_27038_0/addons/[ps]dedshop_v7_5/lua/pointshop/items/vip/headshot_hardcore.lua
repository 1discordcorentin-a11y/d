-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/headshot_hardcore.lua
ITEM.ID = "headshot_hardcore"
ITEM.Name = "1 Headshot"
ITEM.Description = "Мгновенное убийство, при попадании в голову"
ITEM.Price = 0 -- Значение цены больше не используется, так как покупка отключена
ITEM.Model = "models/Gibs/HGIBS.mdl"
ITEM.SingleUse = false

-- Запрещаем покупку предмета в магазине
function ITEM:CanPlayerBuy(ply)
    return false
end

-- Запрещаем продажу предмета
function ITEM:CanPlayerSell(ply)
    return false
end

-- ВКЛЮЧАЕМ ПРИ ЭКИПИРОВКЕ
function ITEM:OnEquip(ply)
    if not SERVER then return end

    local hookName = "PS_HeadshotHardcore_" .. ply:SteamID64()

    hook.Add("ScalePlayerDamage", hookName, function(victim, hitgroup, dmginfo)
        if hitgroup ~= HITGROUP_HEAD then return end

        local attacker = dmginfo:GetAttacker()
        if attacker ~= ply then return end
        if not IsValid(attacker) or not attacker:IsPlayer() then return end

        dmginfo:SetDamage(9999999)
    end)
end

-- ВЫКЛЮЧАЕМ ПРИ СНЯТИИ
function ITEM:OnHolster(ply)
    if not SERVER then return end

    local hookName = "PS_HeadshotHardcore_" .. ply:SteamID64()
    hook.Remove("ScalePlayerDamage", hookName)
end
