-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/minigun.lua
ITEM.Name = "minigun"
ITEM.Price = 0 -- Цена 0 для исключения обогащения
ITEM.Model = "models/weapons/w_m134_mg.mdl"
ITEM.WeaponClass = "ryry_m134"
ITEM.SingleUse = false

-- ТОЛЬКО ДЛЯ ВЫДАЧИ АДМИНИСТРАЦИЕЙ
function ITEM:CanPlayerBuy(ply)
    -- Оригинальный код проверки оставлен закомментированным:
    -- if not ply:IsUserGroup("vip") then
    --     ply:ChatPrint("Это оружие доступно только для VIP!")
    --     return false
    -- end
    ply:ChatPrint("Этот предмет можно получить только от администрации!")
    return false
end

-- Запрещаем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

function ITEM:OnBuy(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end

function ITEM:OnEquip(ply)
    ply:Give(self.WeaponClass)
    ply:SelectWeapon(self.WeaponClass)
end

function ITEM:OnHolster(ply)
    ply:StripWeapon(self.WeaponClass)
end

-- Эта функция оставлена для целостности кода, хотя из-за CanPlayerSell она не вызовется
function ITEM:OnSell(ply)
    ply:StripWeapon(self.WeaponClass)
end
