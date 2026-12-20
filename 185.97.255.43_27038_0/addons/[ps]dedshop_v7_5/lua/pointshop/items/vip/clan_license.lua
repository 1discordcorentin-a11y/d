-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/vip/clan_license.lua
ITEM.Name = 'Клан'
ITEM.Price = 20000000 -- Установи свою цену
ITEM.Material = 'icon16/shield.png' -- Иконка в магазине
ITEM.Key = 'leadership_access' -- Тот самый ID, который ищет скрипт
ITEM.Description = 'Дает право создать собственный клан и управлять им.'

function ITEM:OnBuy(ply)
	ply:ChatPrint("Вы приобрели лицензию лидера! Теперь вы можете создать клан через !клан")
end

function ITEM:OnSell(ply)
end
