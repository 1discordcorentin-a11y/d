-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/sh_config.lua
PS.Config = {}

-- Редактируйте ниже

PS.Config.CommunityName = "ДЕДУШКА | Песочница"

PS.Config.DataProvider = 'pdata'

PS.Config.Branch = 'https://raw.github.com/adamdburton/pointshop/master/' -- Master — самая стабильная ветка, используется для проверки версии.
PS.Config.CheckVersion = false -- Хотите получать уведомления, когда доступна новая версия Pointshop?

PS.Config.ShopKey = 'F3' -- Любая клавиша в верхнем регистре или пусто, чтобы отключить
PS.Config.ShopCommand = 'ps_shop' -- Консольная команда для открытия магазина, оставьте пустым чтобы отключить
PS.Config.ShopChatCommand = '!shop' -- Чат-команда для открытия магазина, оставьте пустым чтобы отключить

PS.Config.NotifyOnJoin = true -- Уведомлять ли игроков о магазине при появлении?

PS.Config.PointsOverTime = true -- Давать ли игрокам поинты со временем?
PS.Config.PointsOverTimeDelay = 1 -- Если да, то с каким интервалом (в минутах)?
PS.Config.PointsOverTimeAmount = 10 -- И сколько поинтов выдавать за этот интервал?

PS.Config.AdminCanAccessAdminTab = false -- Могут ли админы заходить во вкладку администратора?
PS.Config.SuperAdminCanAccessAdminTab = true -- Могут ли супер-админы заходить во вкладку администратора?

PS.Config.CanPlayersGivePoints = true -- Могут ли игроки передавать поинты другим игрокам?
PS.Config.DisplayPreviewInMenu = true -- Могут ли игроки видеть предпросмотр предметов в меню?

PS.Config.PointsName = 'Поинты' -- Как называются поинты?
PS.Config.SortItemsBy = 'Name' -- Как сортировать предметы? Установите 'Price', чтобы сортировать по цене.

-- Редактируйте ниже, если знаете, что делаете

PS.Config.CalculateBuyPrice = function(ply, item)
    -- Здесь можно задать разные вычисления для цены покупки предмета.
    -- Ниже приведены несколько примеров, раскомментируйте их для использования.
    
    -- Всё за полцены для админов:
    -- if ply:IsAdmin() then return math.Round(item.Price * 0.5) end
    
    -- 25% скидка для группы 'donators'
    -- if ply:IsUserGroup('donators') then return math.Round(item.Price * 0.75) end
    
    return item.Price
end

PS.Config.CalculateSellPrice = function(ply, item)
    return math.Round(item.Price * 0.75) -- 75% или 3/4 (округлённо) от оригинальной цены предмета
end


