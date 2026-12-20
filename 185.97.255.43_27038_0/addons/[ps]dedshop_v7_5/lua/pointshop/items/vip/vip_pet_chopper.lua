-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/vip_pet_chopper.lua
-- ============================================================================
-- DEDSHOP V7.5 — VIP-Питомец: Атакующая вертушка
-- Выдаётся эксклюзивно Супер-Администратором (раздел VIP)
-- ============================================================================

ITEM.Name = 'VIP-Питомец: Атакующая вертушка'
ITEM.Price = 0
ITEM.Model = 'models/combine_helicopter.mdl'
ITEM.SingleUse = false
ITEM.Description = 'Уникальная боевая мини-вертушка. Летает рядом с владельцем и поддерживает огнём (200 ХП, мягкий урон 1-2 ед., авто-возрождение через 60 сек).'

function ITEM:OnEquip(ply, modifications)
    if SERVER and IsValid(ply) then
        if (ply._icPetEquipCD or 0) > CurTime() then return end
        ply._icPetEquipCD = CurTime() + 0.5
        if XDE_SpawnShopPet then
            XDE_SpawnShopPet(ply, 'sent_she_chopper')
        else
            if IsValid(ply) then
                ply:ChatPrint("[DedShop] Ошибка: модуль питомцев dedjo не загружен на сервере!")
            end
        end
    end
end

function ITEM:OnHolster(ply)
    if SERVER and XDE_RemoveShopPet then
        XDE_RemoveShopPet(ply, 'sent_she_chopper')
    end
end

-- Покупка закрыта для всех игроков — выдача только через Супер-Администратора (Management)
function ITEM:CanPlayerBuy(ply)
    return false, "Этот VIP-питомец не продается. Выдается эксклюзивно Супер-Администратором!"
end

-- Продажа закрыта
function ITEM:CanPlayerSell(ply)
    return false
end

