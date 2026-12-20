-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/rainbow_player.lua
ITEM.Name = "Радужный игрок"
ITEM.Price = 0 -- Цена 0
ITEM.Model = "models/props_lab/huladoll.mdl"

-- ПРОВЕРКА ПОКУПКИ
function ITEM:CanPlayerBuy(ply)
    -- Оригинальный код проверки оставлен закомментированным:
    -- if not ply:IsUserGroup("vip") then
    --     ply:ChatPrint("Этот предмет доступен только для VIP!")
    --     return false
    -- end
    ply:ChatPrint("Этот предмет выдается только администрацией!")
    return false
end

-- Запрещаем продажу
function ITEM:CanPlayerSell(ply)
    return false
end

function ITEM:OnEquip(ply)
    ply.PointShop_Rainbow = true
end

function ITEM:OnHolster(ply)
    ply.PointShop_Rainbow = false
    ply:SetColor(Color(255,255,255))
end
