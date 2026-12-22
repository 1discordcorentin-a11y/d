-- oink.industries
-- lua source: addons/script_igsmodification/lua/igs/settings/sh_additems.lua
// Айтемы

--[[
addons/vpr-igs/lua/igs/settings/sh_additems.lua
--]]
--[[-------------------------------------------------------------------------
    Обязательные методы:
        :SetPrice()*3
        :SetTerm()
        :SetDescription()

    Популярные:
        :SetStackable()
        :SetCategory()
        :SetIcon()
        :SetOnActivate()
        :SetNetworked()
        :SetHighlightColor()
        :SetDiscountedFrom()*3

    Подробнее и все остальные:
        gm-donate.ru/docs

    Бесплатная быстрая помощь и настройка:
        gm-donate.ru/support
---------------------------------------------------------------------------]]


/****************************************************************************
    Разрешаем покупать отмычку только донатерам (DarkRP)
    Доступ навсегда за 1 рубль
    https://img.qweqwe.ovh/1493244432112.png -- частичное объяснение
****************************************************************************/

-- IGS("Отмычка", "otmichka") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
--  -- 1 рубль
--  :SetPrice(1*3)
--
--  -- 0 - одноразовое (Т.е. купил, выполнилось OnActivate и забыл. Полезно для валюты)
--  -- 30 - месяц, 7 - неделя и т.д. :SetPerma() вместо :SetTerm() чтобы услуга была навсегда
--  :SetTerm(30)
--
--  -- тут пишем реальный КЛАСС ЭНТИТИ, который указан в shipments.lua
--  :SetDarkRPItem("lockpick")
--
--  -- ОПИСАНИЕ отобразится в подробностях донат итема
--  :SetDescription("Разрешает вам покупать отмычку")
--
--  -- КАТЕГОРИЯ в магазине
--  :SetCategory("Оружие")
--
--  -- квадратная ИКОНКА (Не обязательно). Отобразится на главной странице. Может быть с прозрачностью
--  :SetIcon("http://i.imgur.com/4zfVs9s.png")
--
--  -- БАННЕР 1000х400 (Не обязательно). Отобразится в подробностях итема
--  :SetImage("http://i.imgur.com/RqsP5nP.png")



/****************************************************************************
    Игровая валюта для DarkRP
    Срок нет смысла указывать
    Для удобства суммы объединены в группу (Не категорию)
****************************************************************************/

local extrapercent = 5

math.OldRound = math.OldRound or math.Round
local old = math.OldRound
math.Round = function(...)
    return math.floor(old(...))
end
--local GROUP = IGS.NewGroup("Игровая валюта")



    IGS("25 тысяч", "25k_deneg"):SetDarkRPMoney(25000)
    :SetPrice(99) -- руб
    :SetDiscountedFrom(198)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/25k.png")
    :SetImage("materials/donate/icons/money/25k.png")
    :SetRarity('rare')
    :SetHighlightColor(Color(59, 130, 246))


    IGS("50 тысяч", "50k_deneg"):SetDarkRPMoney(50000)
    :SetPrice(179) -- руб
    :SetDiscountedFrom(358)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/50k.png")
    :SetImage("materials/donate/icons/money/50k.png")
    :SetRarity('rare')
    :SetHighlightColor(Color(59, 130, 246))

    IGS("100 тысяч", "100k_deneg"):SetDarkRPMoney(100000)
    :SetPrice(299) -- руб
    :SetDiscountedFrom(598)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/100k.png")
    :SetImage("materials/donate/icons/money/100k.png")
    :SetRarity('rare')
    :SetHighlightColor(Color(59, 130, 246))

    IGS("250 тысяч", "200_deneg"):SetDarkRPMoney(250000)
    :SetPrice(649) -- руб
    :SetDiscountedFrom(1298)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/250k.png")
    :SetImage("materials/donate/icons/money/250k.png")
    :SetRarity('very_rare')
    :SetHighlightColor(Color(139, 92, 246))

    IGS("500 тысяч", "500_deneg"):SetDarkRPMoney(500000)
    :SetPrice(1199) -- руб
    :SetDiscountedFrom(2398)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/500k.png")
    :SetImage("materials/donate/icons/money/500k.png")
    :SetRarity('mythic')
    :SetHighlightColor(Color(236, 72, 153))

    IGS("1 миллион", "1leam_deneg"):SetDarkRPMoney(1000000)
    :SetPrice(2199) -- руб
    :SetDiscountedFrom(4398)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/1kk.png")
    :SetImage("materials/donate/icons/money/1kk.png")
    :SetRarity('epic')
    :SetHighlightColor(Color(239, 68, 68))

    IGS("10 миллионов", "10leamov_deneg"):SetDarkRPMoney(10000000)
    :SetPrice(14999) -- руб
    :SetDiscountedFrom(29998)
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/money/10kk.png")
    :SetImage("materials/donate/icons/money/10kk.png")
    :SetRarity('legendary')
    :SetHighlightColor(Color(245, 184, 46))


/****************************************************************************
    Донат группы ULX
    Обратите внимание, иконка и баннер здесь не указаны
    Так делать можно, они просто не будут отображены
****************************************************************************/
-- IGS("VIP на месяц", "vip_na_mesyac"):SetFAdminGroup("vip")
--  :SetPrice(150*3)
--  :SetTerm(30) -- 30 дней
--  :SetCategory("Группы")
--  :SetDescription("С этой покупкой вы станете офигенными, потому что в ней воооот такая куча крутых возможностей")

-- IGS("PREMIUM навсегда", "premium_navsegda"):SetFAdminGroup("premium")
--  :SetPrice(400*3)
--  :SetPerma() -- навсегда
--  :SetCategory("Группы")
--  :SetDescription("А с этой покупкой еще офигеннее, чем с покупкой VIP")

-- IGS("Тестовая операторка", "demo_operator"):SetFAdminGroup("operator")
--  :SetPrice(30*3)
--  :SetTerm(0) -- одноразовое. Можно ввобще убрать строку
--  :SetCategory("Группы")
--  :SetDescription("С этой покупкой вы можете попробовать себя в роли оператора. Права исчезнут после перезахода")


/****************************************************************************
    Донат группы FAdmin
    Здесь цена указана третьим аргументом, вместо :SetPrice
*3    Так делать не обязательно, это лишь микровозможность
****************************************************************************/
IGS("VIP на 1 день", "vip_odin_day"):SetBAdminGroup("vip"):SetHidden()
    :SetPrice(6)
    :SetHighlightColor(Color(255,0,0,255))
    :SetTerm(1)
    :SetMaxPurchases(1)
    :SetIcon("materials/donate/icons/privileges/vip.png")
    :SetImage("materials/donate/icons/privileges/vip.png")
    :SetCategory("Привилегии")
    :SetRarity('rare')
    :SetDescription([[
    - Может брать VIP работы
    - Может пользоваться стакером
    - Имеет определенные особенности
]])

IGS("VIP на 3 дня", "vip_tri_day"):SetBAdminGroup("vip"):SetHidden()
    :SetPrice(8)
    :SetHighlightColor(Color(255,0,0,255))
    :SetDiscountedFrom(187)
    :SetTerm(3)
    :SetIcon("materials/donate/icons/privileges/vip.png")
    :SetImage("materials/donate/icons/privileges/vip.png")
    :SetCategory("Привилегии")
    :SetRarity('rare')
    :SetDescription([[
    - Может брать VIP работы
    - Может пользоваться стакером
    - Имеет определенные особенности
]])

IGS("VIP на 30 дней", "vip_tri_mesyaca"):SetBAdminGroup("vip")
    :SetPrice(67)
    :SetDiscountedFrom(197)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/vip.png")
    :SetImage("materials/donate/icons/privileges/vip.png")
    :SetCategory("Привилегии")
    :SetRarity('rare')
    :SetDescription([[
    - Может брать VIP работы
    - Может пользоваться стакером
    - Имеет определенные особенности
]])

IGS("VIP Навсегда", "vip_perma"):SetBAdminGroup("vip", 4)
    :SetPrice(101):SetDiscountedFrom(140)
    :SetPerma()
    :SetDiscountedFrom(280)
    :SetIcon("materials/donate/icons/privileges/vip.png")
    :SetImage("materials/donate/icons/privileges/vip.png")
    :SetCategory("Привилегии")
    :SetRarity('rare')
    :SetDescription([[
    - Может брать VIP работы
    - Может пользоваться стакером
    - Имеет определенные особенности
]])

IGS("DModerator на 30 дней", "DModerator_tri_mesyaca"):SetBAdminGroup("dmoderator")
    :SetPrice(225)
    :SetDiscountedFrom(620)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/moder.png")
    :SetImage("materials/donate/icons/privileges/moder.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Cтать неведимкой /cloak
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Просматривать логи /logs
    -Все возможности vip
    -Может банить на 1 час!
]])

IGS("DModerator Навсегда", "DModerator_perma"):SetBAdminGroup("dmoderator")
    :SetPrice(307)
    :SetDiscountedFrom(985)
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/moder.png")
    :SetImage("materials/donate/icons/privileges/moder.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Cтать неведимкой /cloak
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Просматривать логи /logs
    -Все возможности vip
    -Может банить на 1 час!
]])

IGS("DAdmin на 30 дней", "DAdmin_tri_mesyaca"):SetBAdminGroup("dadmin")
    :SetPrice(307)
    :SetDiscountedFrom(985)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/admin.png")
    :SetImage("materials/donate/icons/privileges/admin.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Все возможности dmoderator
    -Кикать игроков /kick
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Cтать неведимкой /cloak
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Просматривать логи /logs
    -Может банить на 1 час!
]])

IGS("DAdmin Навсегда", "DAdmin_perma"):SetBAdminGroup("dadmin")
    :SetPrice(603)
    :SetDiscountedFrom(3500)
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/admin.png")
    :SetImage("materials/donate/icons/privileges/admin.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Все возможности dmoderator
    -Кикать игроков /kick
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Cтать неведимкой /cloak
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Просматривать логи /logs
    -Может банить на 1 час!
]])

IGS("DSAdmin на 30 дней", "DSAdmin_tri_mesyaca"):SetBAdminGroup("dsadmin")
    :SetPrice(603)
    :SetDiscountedFrom(3500)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/dsadmin.png")
    :SetImage("materials/donate/icons/privileges/dsadmin.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Все возможности dadmin
    -Телепорт в админ зону /sit
    -Просматривать логи /logs
    -Менять профессию /setjob
    -Cтать неведимкой /cloak
    -Кикать игроков /kick
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Может банить на 1 час!
]])

IGS("DSAdmin Навсегда", "DSAdmin_perma"):SetBAdminGroup("dsadmin")
    :SetPrice(869)
    :SetDiscountedFrom(4300)
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/dsadmin.png")
    :SetImage("materials/donate/icons/privileges/dsadmin.png")
    :SetCategory("Привилегии")
    :SetRarity('very_rare')
    :SetDescription([[
    -Все возможности dadmin
    -Телепорт в админ зону /sit
    -Просматривать логи /logs
    -Менять профессию /setjob
    -Cтать неведимкой /cloak
    -Кикать игроков /kick
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Может банить на 1 час!
]])

IGS("Curator на 30 дней", "Curator_tri_mesyaca"):SetBAdminGroup("curator")
    :SetPrice(1487)
    :SetDiscountedFrom(5900)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/curator.png")
    :SetImage("materials/donate/icons/privileges/curator.png")
    :SetCategory("Привилегии")
    :SetRarity('mythic')
    :SetDescription([[
    - Может смотреть историю наказаний
    - Может следить за игроками
    - Может телепортировать к себе
    - Может устанавливать работу
    - Может убирать розыск
    - Может вернуть игрока на спавн
    - Может вытащить игрока из тюрьмы
    - может просматривать информацию о игроке
]])

IGS("Curator Навсегда", "Curator_perma"):SetBAdminGroup("curator")
    :SetPrice(1876)
    :SetDiscountedFrom(6700)
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/curator.png")
    :SetImage("materials/donate/icons/privileges/curator.png")
    :SetCategory("Привилегии")
    :SetRarity('mythic')
    :SetDescription([[
    -Все возможности dsadmin
    -Убить игрока /slay
    -Менять профессию /setjob
    -Заморозить игрока /freeze
    -Просматривать логи /logs
    -Снять розыск /unwant
    -Арестовать игрока /arrest
    -Стать неуязвимым /protect
    -Изменить хп /sethealth
    -Изменить броню /setarmor
    -Cтать неведимкой /cloak
    -Следить за игроком /spectate
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Кикать игроков /kick
    -Может банить вплоть до 2 часов!
]])

IGS("Sponsor на 30 дней", "Sponsor_tri_mesyaca"):SetBAdminGroup("sponsor")
    :SetPrice(2230)
    :SetDiscountedFrom(7900)
    :SetHighlightColor(Color(255,0,0,255))
    :SetTerm(30)
    :SetIcon("materials/donate/icons/privileges/sponsor.png")
    :SetImage("materials/donate/icons/privileges/sponsor.png")
    :SetCategory("Привилегии")
    :SetRarity('epic')
    :SetDescription([[
    -Все возможности curator
    -Убить игрока /slay
    -Стать неуязвимым /protect
    -Изменить хп /sethealth
    -Изменить броню /setarmor
    -Cтать неведимкой /cloak
    -Следить за игроком /spectate
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Кикать игроков /kick
    -Менять профессию /setjob
    -Заморозить игрока /freeze
    -Просматривать логи /logs
    -Снять розыск /unwant
    -Арестовать игрока /arrest
    -Снять арест с игрока /unarrest
    -Убить игрока /slay
    -Может банить вплоть до 2 часов!
]])

IGS("Sponsor Навсегда", "Sponsor_perma"):SetBAdminGroup("sponsor")
    :SetPrice(2482)
    :SetDiscountedFrom(8800)
    :SetHighlightColor(Color(255,0,0,255))
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/sponsor.png")
    :SetImage("materials/donate/icons/privileges/sponsor.png")
    :SetCategory("Привилегии")
    :SetRarity('epic')
    :SetDescription([[
    -Все возможности curator
    -Убить игрока /slay
    -Стать неуязвимым /protect
    -Изменить хп /sethealth
    -Изменить броню /setarmor
    -Cтать неведимкой /cloak
    -Следить за игроком /spectate
    -Телепортировать игрока к себе /tp
    -Телепортироваться к игроку /goto
    -Наказать нарушителя /ban
    -Телепорт в админ зону /sit
    -Кикать игроков /kick
    -Менять профессию /setjob
    -Заморозить игрока /freeze
    -Просматривать логи /logs
    -Снять розыск /unwant
    -Арестовать игрока /arrest
    -Снять арест с игрока /unarrest
    -Убить игрока /slay
    -Может банить вплоть до 2 часов!
]])

IGS("SuperAdmin", "console_server"):SetBAdminGroup("sadmin")
    :SetPrice(3990)
    :SetDiscountedFrom(12990)
    :SetHighlightColor(Color(255,0,0,255))
    :SetPerma()
    :SetIcon("materials/donate/icons/privileges/sadmin.png")
    :SetImage("materials/donate/icons/privileges/sadmin.png")
    :SetCategory("Привилегии")
    :SetRarity('legendary')
    :SetDescription([[
    -ВЫ БОГ НА СЕРВЕРЕ!!
    -Все возможности sponsor
    -Абсолютная власть над младшими по званию
    -Расширенный бан на 3 часа!

]])

/****************************************************************************
    Продажа поинтов для Поинтшоп 2
    https://www.gmodstore.com/scripts/view/596
****************************************************************************/
-- IGS("100 донат поинтов","100_points_don"):SetPremiumPoints(100) -- дон поинты
--  :SetPrice(100*3) -- руб
--
-- IGS("1000 обычных поинтов","1000_points"):SetPoints(1000) -- обычные поинты
--  :SetPrice(100*3)



/****************************************************************************
    Продажа уровней и опыта для Leveling System
    https://github.com/vrondakis/Leveling-System
****************************************************************************/
-- IGS("5 уровней","lvl_5"):SetLevels(5)
--  :SetPrice(25*3) -- руб

-- IGS("100 опыта","exp_100"):SetEXP(100)
--  :SetPrice(20*3)



/****************************************************************************
    Доступ к энтити, оружию и машинам через спавнменю
****************************************************************************/
IGS("+10 брони при спавне","ar_boost")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetStackable(true)
    :SetMaxPurchases(15)
    :SetPerma()
    :SetIcon("materials/donate/icons/armor.png")
    :SetImage("materials/donate/icons/armor.png")
    :SetDescription("Добавляет +10 брони при спавне")
    :SetCategory("Остальное")
    :SetRarity('very_rare')
    :SetHighlightColor(Color(139, 92, 246))

hook.Add("PlayerLoadout", "IGS.SpawnArmor", function( ply )
    if eventmenu and eventmenu.EffectsDisabled(ply) then return end
    local ar_boost = ply:HasPurchase('ar_boost')
    if ar_boost then
        timer.Simple(2,function()
            if not IsValid( ply ) then
                return
            end

            local ar = ply:Armor()
            ply:SetArmor(ar + (ar_boost*10))
        end)
    end
end)

IGS("+25 хп при спавне","hp_boost")
    :SetPrice(2199)
    :SetDiscountedFrom(4398)
    :SetStackable(true)
    :SetMaxPurchases(8)
    :SetPerma()
    :SetIcon("materials/donate/icons/health.png")
    :SetImage("materials/donate/icons/health.png")
    :SetDescription("Добавляет +25 хп при спавне")
    :SetCategory("Остальное")
    :SetRarity('mythic')
    :SetHighlightColor(Color(236, 72, 153))

hook.Add("PlayerLoadout", "IGS.SpawnHealth", function( ply )
    if eventmenu and eventmenu.EffectsDisabled(ply) then return end
    local hp_boost = ply:HasPurchase('hp_boost')
    if hp_boost then
        timer.Simple(2,function()
            if not IsValid( ply ) then
                return
            end

            local hp = ply:Health()
            ply:SetHealth(hp + (hp_boost*25))
        end)
    end
end)

IGS("Smart Pistol из Titanfall", "smartpistol")
    :SetPrice(6499)
    :SetDiscountedFrom(12998)
    :SetWeapon("mp_weapon_smart_pistol")
    :SetIcon("models/weapons/p2011sp/w_p2011sp.mdl", true)
    :SetCategory("Оружие")
    :SetPerma()
    :SetDescription("Пистолет с автоприцелом - твой ключ к безупречным победам! Убивай врагов без единого промаха!")
    :SetRarity('legendary')

IGS("Разбан", "unban")
    :SetPrice(999)
    :SetDiscountedFrom(1998)
    :SetStackable(true)
    :SetIcon("materials/donate/icons/unban.png")
    :SetImage("materials/donate/icons/unban.png")
    :SetDescription([[Мгновенный разбан - вернись в игру и мсти своим врагам прямо сейчас! (permaban не снимается)]])
    :SetCategory("Остальное")
    :SetRarity('rare')
    :SetHighlightColor(Color(59, 130, 246))
    :SetOnBuy(function(ply)
        ply:ChatPrint("Для разбана напишите /donate и перейдите в 'Инвентарь'")
    end)
    :SetCanActivate( function( ply )
        if !ply:IsBanned() then
            return "Вы не в бане!"
        end
    end )
    :SetOnActivate(function(pl)
        ba.bans.Unban(pl:SteamID64(), "Покупка разбана")
    end)

IGS("Double Barrel Shotgun", "shotbarrel") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetWeapon("m9k_dbarrel")
    :SetDescription("Убойная мощь в твоих руках! Один выстрел - и враг повержен! Идеально для ближнего боя!")
    :SetCategory("Оружие")
    :SetRarity('epic')
    :SetIcon("models/weapons/w_double_barrel_shotgun.mdl", true)

IGS("SVD Dragunov", "m9k_dragunovv") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(2899)
    :SetDiscountedFrom(5798)
    :SetPerma()
    :SetWeapon("m9k_dragunov")
    :SetDescription("Легендарная снайперская винтовка - точность и мощь для идеального выстрела! Уничтожай врагов издалека!")
    :SetCategory("Оружие")
    :SetRarity('epic')
    :SetIcon("models/weapons/w_svd_dragunov.mdl", true)

IGS("AAC Honey Badger", "m9k_honeybadgerr") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetWeapon("m9k_honeybadger")
    :SetDescription("Бесшумная смерть! Эта штурмовая винтовка с глушителем - твой секретный козырь в бою!m9k_honeybadger")
    :SetCategory("Оружие")
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_aac_honeybadger.mdl", true)

IGS("AK-74", "m9k_ak74k") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma()
    :SetWeapon("m9k_ak74")
    :SetDescription("Легендарный автомат - твой надежный спутник в любых сражениях! Стань королем опасных районов!")
    :SetCategory("Оружие")
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_tct_ak47.mdl", true)

IGS("HK 416", "wep_m9k_m416"):SetWeapon("m9k_m416")
    :SetPrice(1899)
    :SetDiscountedFrom(3798)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Профессиональный штурмовой автомат - идеальный баланс точности и огневой мощи!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_hk_416.mdl", true)

IGS("SR-3M Vikhr", "wep_m9k_vikhr"):SetWeapon("m9k_vikhr")
    :SetPrice(1899)
    :SetDiscountedFrom(3798)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Мощный автомат для любых задач - управляй боем с SR-3M Vikhr и доминируй!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_dmg_vikhr.mdl", true)

IGS("M16A4 ACOG", "wep_m9k_m16a4_acog"):SetWeapon("m9k_m16a4_acog")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Точность снайпера в штурмовой винтовке! Прицел ACOG для идеальных попаданий!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_dmg_m16ag.mdl", true)

IGS("AS VAL", "wep_m9k_val"):SetWeapon("m9k_val")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Бесшумное превосходство! Специальный автомат для секретных операций!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_dmg_vally.mdl", true)

IGS("F2000", "wep_m9k_f2000"):SetWeapon("m9k_f2000")
    :SetPrice(2399)
    :SetDiscountedFrom(4798)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Футуристический дизайн и смертоносная эффективность - покори врагов с F2000!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_fn_f2000.mdl", true)

IGS("SVT 40", "wep_m9k_svt40"):SetWeapon("m9k_svt40")
    :SetPrice(1899)
    :SetDiscountedFrom(3798)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Легендарный самозарядный карабин - классика, проверенная временем, в твоих руках!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_svt_40.mdl", true)

IGS("Barret M98B", "wep_m9k_m98b"):SetWeapon("m9k_m98b")
    :SetPrice(2499)
    :SetDiscountedFrom(4998)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Король снайперского оружия - уничтожай цели на невероятных дистанциях одним выстрелом!")
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_barrett_m98b.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("PKM", "wep_m9k_pkm"):SetWeapon("m9k_pkm")
    :SetPrice(2399)
    :SetDiscountedFrom(4798)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Неудержимая огневая мощь - подави противника шквалом пуль и стань мастером боя!")
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_mach_russ_pkm.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("M60 Machine Gun", "wep_m9k_m60"):SetWeapon("m9k_m60")
    :SetPrice(2499)
    :SetDiscountedFrom(4998)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Легендарный пулемет - доминируй на поле боя с непрекращающимся огнем!")
    :SetRarity('epic')
    :SetIcon("models/weapons/w_m60_machine_gun.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Dragunov SVU", "wep_m9k_svu"):SetWeapon("m9k_svu")
    :SetPrice(2799)
    :SetDiscountedFrom(5598)
    :SetPerma()
    :SetCategory("Оружие")
    :SetDescription("Мощная и тихая снайперская винтовка с улучшенной баллистикой - точность на дальних дистанциях!")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_dragunov_svu.mdl", true)

IGS("M82A1 Barret | Royal Dragon", "royaldragon") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(4999)
    :SetDiscountedFrom(9998)
    :SetPerma()
    :SetWeapon("royaldragon")
    :SetDescription("Легендарная скорострельная винтовка в эксклюзивном исполнении - такая мощь заставит завидовать любого!")
    :SetCategory("Оружие")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetIcon("models/weapons/w_barrett_m98b.mdl", true)
    :SetRarity('epic')
    --:SetImage("https://i.imgur.com/zubPBe8.jpg")

IGS("KRISS Vector", "m9k_vector")
    :SetPrice(251)
    :SetDiscountedFrom(502)
    :SetPerma()
    :SetHidden()
    :SetWeapon("m9k_vector")
    :SetCategory("Оружие")
    :SetDescription("Компактный и смертоносный пистолет-пулемет для ближнего боя - исключительная огневая мощь!")
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_kriss_vector.mdl", true)

IGS("Mauser M1896 | Royal Dragon", "mauserdragon") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(749)
    :SetDiscountedFrom(1498)
    :SetPerma()
    :SetWeapon("mauserdragon")
    :SetDescription("Икона военной истории - точный и надежный пистолет для ценителей классики!")
    :SetCategory("Оружие")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('rare')
    :SetIcon("models/weapons/w_royl_p228.mdl", true)

IGS("Barret M82", "m9k_barret_m82m") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(2799)
    :SetDiscountedFrom(5598)
    :SetPerma()
    :SetWeapon("m9k_barret_m82")
    :SetDescription("Король крупнокалиберных винтовок - уничтожай любого с одного выстрела!")
    :SetCategory("Оружие")
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_barret_m82.mdl", true)

IGS("Desert Eagle", "m9k_deaglee") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(459)
    :SetDiscountedFrom(918)
    :SetPerma()
    :SetWeapon("m9k_deagle")
    :SetDescription("Крайне мощный пистолет - почувствуй серебряную силу в своих руках!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_tcom_deagle.mdl", true)

IGS("Raging Bull", "m9k_ragingbullk") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(599)
    :SetDiscountedFrom(1198)
    :SetPerma()
    :SetWeapon("m9k_ragingbull")
    :SetDescription("Убойный револьвер с увеличенным калибром - преврати врагов в пыль!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_taurus_raging_bull.mdl", true)

IGS("Minigun", "m9k_minigunn") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(7999)
    :SetDiscountedFrom(15998)
    :SetPerma()
    :SetWeapon("m9k_minigun")
    :SetDescription("Смертоносная машина для убийств - подави противника шквалом огня!")
    :SetCategory("Оружие")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_m134_minigun.mdl", true)

IGS("Ковбойка 1337", "weapon_cowboy1"):SetWeapon("swb_357_a")
    :SetPrice(19999)
    :SetDiscountedFrom(39998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetHighlightColor(Color(255,215,0))
    :SetDescription("Легендарный револьвер - выстрелы которого спобоны уничтожать врагов с одной пули. ИМБА!")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_357.mdl", true)
    :SetHidden()

IGS("Ковбойка 1337", "weapon_cowboy"):SetWeapon("swb_357_a")
    :SetPrice(19999)
    :SetDiscountedFrom(39998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetHighlightColor(Color(255,215,0))
    :SetDescription("Легендарный револьвер - выстрелы которого спобоны уничтожать врагов с одной пули. ИМБА!")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_357.mdl", true)

IGS("Пистоль", "m9k_lugeradm"):SetWeapon("m9k_lugeradm")
    :SetPrice(24999)
    :SetDiscountedFrom(49998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetHighlightColor(Color(255,215,0))
    :SetDescription("Этот скорострельный зверь способен уничтожать целые клана в одиночку - попробуй его и ты!")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_luger_p08.mdl", true)

IGS("RPG", "ree_rpgsuka")
  :SetPrice(5999)
  :SetDiscountedFrom(11998)
  :SetPerma()
    :SetHighlightColor(Color(255,0,0)) -- руб
  :SetWeapon("weapon_rpg")
  :SetCategory("Оружие")
  :SetDescription("Мощный гранатомет, наносящий колоссальный урон! Уничтожай толпы врагов выстрелом и стань хозяином поля боя!")
  :SetRarity('legendary')
  :SetIcon("models/weapons/w_rocket_launcher.mdl", true)

IGS("AK-47 | Золотая коллекция ", "weapon_shitty_gold_akkk") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetWeapon("weapon_shitty_gold_ak")
    :SetDescription("Легендарный автомат в золотом исполнении - символ силы и статуса!")
    :SetCategory("Оружие")
    :SetRarity('mythic')
    :SetIcon("models/weapons/w_rif_ak47_gold.mdl", true)

IGS("C4", "weapon_c4") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(11999)
    :SetDiscountedFrom(23998)
    :SetPerma()
    :SetWeapon("weapon_c4")
    :SetDescription("Мощная взрывчатка с таймером, идеально подходящая для разрушения вражеских построек и баз! Ломай преграды и готовься к рейду, оставляя врагов в шоке!")
    :SetCategory("Оружие")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_c4.mdl", true)



IGS("AK-47 | Вулкан", "vulkandayn") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1699)
    :SetDiscountedFrom(3398)
    :SetPerma()
    :SetWeapon("clt_akvlcn")
    :SetDescription("Огненный автомат с уникальным дизайном - жги врагов плазменным огнем!")
    :SetCategory("Оружие")
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_vulakclt.mdl", true)

IGS("Отмычка навсегда", "otmichka")
    :SetPrice(159)
    :SetDiscountedFrom(318)
    :SetPerma()
    :SetWeapon("lockpick")
    :SetCategory("Оружие")
    :SetDescription("Универсальный инструмент для взлома - открой любые двери")
    :SetRarity('rare')
    :SetIcon("models/weapons/c_crowbar.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Keypad Cracker навсегда", "keypadcracker")
    :SetPrice(389)
    :SetDiscountedFrom(778)
    :SetPerma()
    :SetWeapon("keypad_cracker")
    :SetCategory("Оружие")
    :SetDescription("Профессиональный инструмент для взлома кодовых замков - доступ к любым системам!")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_c4.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Аптечка", "medikkit")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetWeapon("weapon_medkit")
    :SetDescription("Незаменимый помощник в бою! Быстро восстанавливает здоровье")
    :SetRarity('legendary')
    :SetIcon("models/weapons/w_medkit.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Паркур", "climb_swepp"):SetWeapon("climb_swep")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Набор навыков паркура - передвигайся по карте как профессионал, достигая любых высот!")
    :SetIcon("models/weapons/c_superphyscannon.mdl", true) -- true значит, что указана моделька, а не ссылка
    :SetRarity('mythic')

IGS("SG552", "wep_arbalet")
    :SetPrice(889)
    :SetDiscountedFrom(1778)
    :SetPerma()
    :SetWeapon("ptp_cs_sg552")
    :SetCategory("Оружие")
    :SetDescription("Мощная штурмовая винтовка с превосходными характеристиками - доминируй на любой дистанции!")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_rif_sg552.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Скорострельный Дробовик", "wep_drobovik")
    :SetPrice(162+math.Round(20/100 * extrapercent))
    :SetDiscountedFrom(239)
    :SetPerma()
    :SetWeapon("ptp_cs_autoshotgun")
    :SetCategory("Оружие")
    :SetDescription("Убойный дробовик для ближнего боя - зачищай базы врагов в секунды!")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_shot_xm1014.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Пистолет Deagle", "wep_deagle")
    :SetPrice(699)
    :SetDiscountedFrom(1398)
    :SetPerma()
    :SetWeapon("ptp_cs_deagle")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Мощный пистолет с высокой убойной силой - точность и сила в твоих руках!")
    :SetIcon("models/weapons/w_pist_deagle.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Пистолет Пулемет TMP", "wep_tmp")
    :SetPrice(1199)
    :SetDiscountedFrom(2398)
    :SetPerma()
    :SetWeapon("ptp_cs_tmp") -- fas2_sks
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Компактный пистолет-пулемет для городского боя - подави противника огнем!")
    :SetIcon("models/weapons/w_smg_tmp.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Снайперская Винтовка Scout", "wep_scout")
    :SetPrice(1049)
    :SetDiscountedFrom(2098)
    :SetPerma()
    :SetWeapon("ptp_cs_scout")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Точная снайперская винтовка для профессионалов - один выстрел, один kill!")
    :SetIcon("models/weapons/w_snip_scout.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Stunstick", "wep_stunstick")
    :SetPrice(239)
    :SetDiscountedFrom(478)
    :SetPerma()
    :SetWeapon("weapon_stunstick")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Нелетальное оружие для контроля - обезвреживай врагов без смертельного исхода!")
    :SetIcon("models/weapons/w_stunbaton.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Galil", "ptp_cs_galil")
    :SetPrice(789)
    :SetDiscountedFrom(1578)
    :SetPerma()
    :SetWeapon("ptp_cs_galil")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Надежный автомат для любого боя - баланс точности и огневой мощи!")
    :SetIcon("models/weapons/w_rif_galil.mdl", true)

//IGS("Крюк", "realistic_hook")
//    :SetPrice(73)
//    :SetDiscountedFrom(55)
//    :SetPerma()
//    :SetWeapon("realistic_hook")
//    :SetCategory("Оружие")
//    :SetDescription("Этот крюк позволит вам забраться на любую возвышенность, его запрещено просто так давать другим игрокам.")
//    :SetIcon("models/weapons/w_eq_eholster.mdl", true)

--IGS("Пистолет Glock", "ptp_cs_glock")
--    :SetPrice(24+math.Round(12/100 * extrapercent))
--    :SetDiscountedFrom(240)
--    :SetPerma()
--    :SetWeapon("ptp_cs_glock")
--    :SetCategory("Оружие")
--    :SetDescription("Разрешает спавнить это оружие через спавн меню в любое время. Запрещено выдавать другим игрокам.")
--    :SetIcon("models/weapons/w_pist_glock18.mdl", true)

--IGS("AK-47", "ptp_cs_ak47")
--    :SetPrice(33+math.Round(15/100 * extrapercent))
--    :SetDiscountedFrom(299)
--    :SetPerma()
--    :SetWeapon("ptp_cs_ak47")
--    :SetCategory("Оружие")
--    :SetDescription("Разрешает спавнить это оружие через спавн меню в любое время. Запрещено выдавать другим игрокам. Кстати, мы тут недавно урон увеличили АК, можешь заценить :)")
--    :SetIcon("models/weapons/w_rif_ak47.mdl", true)

IGS("AWP", "ptp_cs_awp")
    :SetPrice(1299)
    :SetDiscountedFrom(2598)
    :SetPerma()
    :SetWeapon("ptp_cs_awp")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetDescription("Легендарная снайперская винтовка - точность и мощность для идеальных попаданий!")
    :SetIcon("models/weapons/w_snip_awp.mdl", true)

IGS("Glock 18 | Fade", "glockfade") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
  :SetPrice(699)
  :SetDiscountedFrom(1398)
    :SetPerma()
    :SetWeapon("clt_glck18_fde")
    :SetDescription("Элегантный пистолет с высокой скорострельностью - стань королем ближнего боя!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_pistol_fm.mdl", true)

IGS("Glock 18 | Candy Apple", "glockapple"):SetHidden() -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
  :SetPrice(169)
  :SetDiscountedFrom(338)
    :SetPerma()
    :SetWeapon("clt_glck18_cda")
    :SetDescription("Стильный пистолет в уникальном исполнении - красота и функциональность!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_pist_glock18.mdl", true)

IGS("Баллистический щит", "shield1")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetWeapon("heavy_shield")
    :SetDescription("Максимальная защита от вражеского огня - твой надежный щит в бою!")
    :SetCategory("Оружие")
    :SetRarity('epic')
    :SetIcon("models/bshields/hshield.mdl", true)

IGS("Полицейский щит", "shield2")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetWeapon("riot_shield")
    :SetDescription("Легкий защитный щит для тактического применения - маневренность и безопасность!")
    :SetCategory("Оружие")
    :SetRarity('epic')
    :SetIcon("models/bshields/rshield.mdl", true)

IGS("Мобильный щит", "shield3")
    :SetPrice(5999)
    :SetDiscountedFrom(11998)
    :SetPerma()
    :SetWeapon("deployable_shield")
    :SetDescription("Тактический щит с возможностью установки - создавай собственные баррикады!")
    :SetCategory("Оружие")
    :SetRarity('legendary')
    :SetIcon("models/bshields/dshield.mdl", true)

IGS("Вейп", "vapeds") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(399)
    :SetDiscountedFrom(798)
    :SetPerma()
    :SetWeapon("weapon_vape")
    :SetDescription("Стильный вейп для истинных ценителей!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/swamponions/vape.mdl", true)

IGS("AWP | Азимов", "weapon_csgo_awp_asiimov"):SetHidden()
    :SetPrice(309)
    :SetDiscountedFrom(618)
    :SetPerma()
    :SetWeapon("awp_asiimov")
    :SetDescription("Эксклюзивная снайперская винтовка в особом исполнении - статус и сила!")
    :SetCategory("Оружие")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_snip_awp_fm.mdl", true)

IGS("AWP | История дракона ", "weapon_csgo_awp_dragon_lore") -- второй параметр ДОЛЖЕН!!!!!!!! быть уникальным(Не повторяться с другими итемамы!) и на латиннице
    :SetPrice(1799)
    :SetDiscountedFrom(3598)
    :SetPerma()
    :SetWeapon("awpdragon")
    :SetDescription("Легендарная AWP в мифическом исполнении - властвуй над полем боя!")
    :SetCategory("Оружие")
    :SetRarity('rare')
     :SetIcon("models/weapons/w_snip_awp.mdl", true)

IGS("Магнум из HL2", "magnun_hl2")
    :SetPrice(649)
    :SetDiscountedFrom(1298)
    :SetPerma()
    :SetCategory("Оружие")
    :SetWeapon("weapon_357")
    :SetDescription("Мощный револьвер с разрушительной силой - превращай врагов в пыль!")
    :SetIcon("models/weapons/w_357.mdl", true)
    :SetRarity('rare')

IGS("Арбалет из HL2", "arbaletept_hl2")
    :SetPrice(1199)
    :SetDiscountedFrom(2398)
    :SetPerma()
    :SetCategory("Оружие")
    :SetWeapon("weapon_crossbow")
    :SetDescription("Тихое и смертоносное оружие - точность и бесшумность в одном!")
    :SetIcon("models/weapons/w_crossbow.mdl", true)
    :SetRarity('very_rare')

IGS("Гранаты из HL2", "granadeshit_hl2"):SetWeapon("weapon_frag")
    :SetPrice(2749)
    :SetDiscountedFrom(5498)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Коллекция тактических гранат - контролируй территорию!")
    :SetRarity('mythic')
    :SetIcon("models/Items/grenadeAmmo.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Мины из HL2", "weapon_slamm"):SetWeapon("weapon_slam")
    :SetPrice(3999)
    :SetDiscountedFrom(7998)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Тактические мины для защиты территории - ставь и уничтожай противников!")
    :SetRarity('epic')
    :SetIcon("models/weapons/w_slam.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Медицинский VAPE", "vape_medic")
    :SetPrice(499)
    :SetDiscountedFrom(998)
    :SetPerma()
    :SetCategory("Оружие")
    :SetWeapon("weapon_vape_medicinal")
    :SetGlobal(true)
    :SetRarity('rare')
    :SetDescription("Инновационный медицинский прибор - лечи себя в удовольствие")
    :SetIcon("models/swamponions/vape.mdl", true)

--IGS("Говницо Бомжа", "govno_bomz")
--    :SetPrice(16)
--    :SetPerma()
--    :SetCategory("Оружие")
--    :SetWeapon("weapon_bugbait")
--    :SetGlobal(true)
--    :SetDescription("Разрешает спавнить это оружие через спавн меню в любое время. Запрещено выдавать другим игрокам. Кстати, мы тут недавно урон увеличили АК, можешь заценить :)")
--    :SetIcon("models/weapons/w_bugbait.mdl", true)

/****************************************************************************
    Использование инструментов
****************************************************************************/
IGS("Говорилка", "govorilka")
    :SetPrice(499)
    :SetDiscountedFrom(998)
    :SetTerm()
    :SetIcon("materials/donate/icons/govorilka.png")
    :SetImage("materials/donate/icons/govorilka.png")
    :SetDescription("Ваш текст будет озвучиватся")
    :SetRarity('rare')
    :SetHighlightColor(Color(59, 130, 246))
    :SetCategory("Остальное")

IGS("USAS", "wep_drobovik"):SetWeapon("m9k_usas")
    :SetPrice(2999)
    :SetDiscountedFrom(5998)
    :SetPerma() -- навсегда
    :SetHighlightColor(Color(255,0,0))
    :SetCategory("Оружие")
    :SetDescription("Убойный автомат-дробовик - уничтожай врагов на любой дистанции!")
    :SetRarity('epic')
    :SetIcon("models/weapons/w_usas_12.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Colt Python", "m9k_coltpython")
    :SetPrice(181)
    :SetDiscountedFrom(362)
    :SetPerma()
    :SetHidden()
    :SetWeapon("m9k_coltpython")
     :SetCategory("Оружие")
    :SetDescription("Идеален для точной стрельбы на средних дистанциях. Добавь классику в свою коллекцию!")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_colt_python.mdl", true)

IGS("P08 Luger", "wep_m9k_luger"):SetWeapon("m9k_luger")
    :SetPrice(399)
    :SetDiscountedFrom(798)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetDescription("Немецкий самозарядный пистолет - Стань обладателем настоящего исторического оружия!")
    :SetRarity('rare')
    :SetIcon("models/weapons/w_luger_p08.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Ares Strike", "ptp_cs_para")
    :SetPrice(204)
    :SetDiscountedFrom(408)
    :SetPerma()
    :SetHidden()
    :SetWeapon("m9k_ares_shrike")
     :SetCategory("Оружие")
     :SetRarity('legendary')
    :SetDescription("Смертоносная машина для убийств - подави противника шквалом огня!")
    :SetIcon("models/weapons/w_mach_m249para.mdl", true)

IGS("Steyr AUG A3", "wep_m9k_auga3"):SetWeapon("m9k_auga3")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma() -- навсегда
    :SetCategory("Оружие")
    :SetRarity('very_rare')
    :SetDescription("Модульная штурмовая винтовка  - универсальный инструмент для спецподразделений и сил специального назначения!")
    :SetIcon("models/weapons/w_auga3.mdl", true) -- true значит, что указана моделька, а не ссылка

IGS("Intervention", "ree_lapua")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_intervention")
    :SetRarity('very_rare')
    :SetDescription("Крупнокалиберный снайперский винчестер - идеален для выполнения ответственных задач на дальних дистанциях!")
    :SetIcon("models/weapons/w_snip_awp.mdl", true)

IGS("SCAR", "m9k_scar")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_scar")
    :SetRarity('epic')
    :SetDescription("Воплощение современных военных технологий - идеальный выбор для любого бойца!")
    :SetIcon("models/weapons/w_fn_scar_h.mdl", true)

IGS("Striker-12", "m9k_striker12")
    :SetPrice(2499)
    :SetDiscountedFrom(4998)
    :SetPerma()
    -- :SetHidden()
     :SetCategory("Оружие")
    :SetWeapon("m9k_striker12")
    :SetRarity('epic')
    :SetDescription("Мощный самозарядный дробовик - идеален для ближнего боя.")
    :SetIcon("models/weapons/w_striker_12g.mdl", true)

IGS("73 Winchester Carabin", "m9k_winchester73")
    :SetPrice(1590)
    :SetDiscountedFrom(3180)
    :SetPerma()
    -- :SetHidden()
     :SetCategory("Оружие")
    :SetWeapon("m9k_winchester73")
    :SetRarity('very_rare')
    :SetDescription("Надёжный карабин с высокой точностью стрельбы на средних дистанциях - верный спутник настоящих ковбоев и стрелков!")
    :SetIcon("models/weapons/w_winchester_1873.mdl", true)

IGS("87 Winchester", "m9k_1887winchester")
    :SetPrice(2399)
    :SetDiscountedFrom(4798)
    :SetPerma()
    -- :SetHidden()
     :SetCategory("Оружие")
    :SetWeapon("m9k_1887winchester")
    :SetRarity('epic')
    :SetDescription("Многозарядное ружьё с внушительной огневой мощью - классика, проверенная временем!")
    :SetIcon("models/weapons/w_winchester_1887.mdl", true)

IGS("PSG 1", "m9k_psg1")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    -- :SetHidden()
     :SetCategory("Оружие")
    :SetWeapon("m9k_psg1")
    :SetRarity('very_rare')
    :SetDescription("Немецкий снайперский винтарь с исключительной точностью стрельбы - идеален для точных выстрелов на средних и больших дистанциях!")
    :SetIcon("models/weapons/w_hk_psg1.mdl", true)

IGS("Mossberg 590", "ree_sawedoff")
    :SetPrice(999)
    :SetDiscountedFrom(1998)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_mossberg590")
    :SetRarity('rare')
    :SetDescription("Мощное помповое ружьё - идеален для самообороны и ближнего боя.")
    :SetIcon("models/weapons/w_mossberg_590.mdl", true)

IGS("Tommy Gun", "m9k_thompson")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_thompson")
    :SetRarity('very_rare')
    :SetDescription("Пистолет-пулемёт Томпсона - идеален для ближнего боя и штурмовых операций!")
    :SetIcon("models/weapons/w_tommy_gun.mdl", true)

IGS("SPAS-12", "m9k_spas12")
    :SetPrice(2199)
    :SetDiscountedFrom(4398)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_spas12")
    :SetHighlightColor(Color(255,0,0)) -- руб
    :SetRarity('mythic')
    :SetDescription("Универсальное ружьё специального назначения - идеален для ближнего боя!")
    :SetIcon("models/weapons/w_spas_12.mdl", true)

IGS("MP-40", "m9k_mp40")
    :SetPrice(1199)
    :SetDiscountedFrom(2398)
    :SetPerma()
     :SetCategory("Оружие")
    :SetWeapon("m9k_mp40")
    :SetRarity('very_rare')
    :SetDescription("Пистолет-пулемёт - Идеален для ближнего боя и исторических реконструкций!")
    :SetIcon("models/weapons/w_mp40smg.mdl", true)

local legacyLogo = IGS("Свой логотип", "logocustom")
    :SetPrice(125)
    :SetDiscountedFrom(399)
    :SetPerma()
    :SetCategory("Остальное")
    :SetIcon("materials/donate/icons/unban.png")
    :SetImage("materials/donate/icons/unban.png")
    :SetRarity('rare')
    :SetDescription("Позволяет выбрать любую картинку для лого с imgur.")
    :SetNetworked(true)

if legacyLogo.SetCanSee then
    legacyLogo:SetCanSee(false)
else
    legacyLogo:SetHidden(true)
end

//IGS("Своя модель на месяц", "skinworkshop")
//    :SetPrice(1477)
//    :SetDiscountedFrom(1999)
//    :SetTerm(30)
//    :SetCategory("Остальное")
//    :SetIcon("materials/mrp_donate/items/unban.png")
//    :SetImage("materials/mrp_donate/items/unban.png")
//    :SetDescription("Позволяет выбрать любую модель из Workshop \n и использовать её в игре в течение месяца. \n Модель можно изменять раз в день.")
//    :SetNetworked(true)
//
//    IGS("PTP - Grenade", "ptp_weapon_grenade")
//    :SetWeapon("ptp_weapon_grenade")
//    :SetPrice(2634)
//    :SetDiscountedFrom(6569)
//    :SetTerm(30)
//    :SetDescription("Купи меня!")
//    :SetIcon("models/weapons/w_eq_fraggrenade.mdl", true)
//    :SetCategory("Оружие")

IGS("Электрошокер", "weapon_taser")
    :SetWeapon("weapon_taser")
    :SetPrice(5999)
    :SetDiscountedFrom(11998)
    :SetPerma()
    :SetDescription("Нелетальное оружие для контроля - обезвреживай врагов без смертельного исхода!")
    :SetRarity('legendary')
    :SetIcon("models/defcon/taser/w_taser.mdl", true)
    :SetCategory("Оружие")

IGS("DSR50", "bender_dsr50")
    :SetWeapon("bender_dsr50")
    :SetPrice(2499)
    :SetDiscountedFrom(4998)
    :SetPerma()
    :SetDescription("Это оружие не видно в руке!")
    :SetRarity('very_rare')
    :SetIcon("models/weapons/w_dsr50_sd.mdl",true)
    :SetCategory("Оружие")

IGS("XM214 Microgun", "weapon_hwy_mg")
    :SetWeapon("weapon_hwy_mg")
    :SetPrice(9999)
    :SetDiscountedFrom(19998)
    :SetPerma()
    :SetDescription("Самый смертоносный многоствольный пулемёт - станьте обладателем настоящего военного оружия")
    :SetIcon("models/weapons/w_hwy_mg.mdl",true)
    :SetRarity('legendary')
    :SetCategory("Оружие")

IGS("Двойной прыжок", "doublejump")
    :SetPrice(2999)
    :SetDiscountedFrom(5998)
    :SetPerma()
    :SetIcon("materials/donate/icons/doublejump.png")
    :SetImage("materials/donate/icons/doublejump.png")
     :SetCategory("Остальное")
     :SetRarity('epic')
    :SetHighlightColor(Color(239, 68, 68))
    :SetNetworked()

--[[IGS("Двойной прыжок 30 дней", "doublejump30")
    :SetPrice(495)
    :SetDiscountedFrom(1359)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/doublejump.png")
    :SetImage("materials/donate/icons/doublejump.png")
     :SetCategory("Остальное")
     :SetRarity('epic')
    :SetNetworked()]]

    IGS("5% Доп. урона!", "5extradamage")
    :SetPrice(1499)
    :SetDiscountedFrom(2998)
    :SetPerma()
     :SetCategory("Остальное")
     :SetIcon("materials/donate/icons/ammo.png")
     :SetImage("materials/donate/icons/ammo.png")
    :SetStackable(true)
    :SetRarity('very_rare')
    :SetHighlightColor(Color(139, 92, 246))
    :SetNetworked()

IGS("5% Доп. урона! 30 дней", "5extradamage30"):SetHidden()
    :SetPrice(616)
    :SetDiscountedFrom(1899)
    :SetTerm(30)
     :SetCategory("Остальное")
     :SetIcon("materials/donate/icons/ammo.png")
     :SetImage("materials/donate/icons/ammo.png")
    :SetStackable(true)
    :SetRarity('epic')
    :SetNetworked()

IGS("10% Доп. урона!", "10extradamage")
    :SetPrice(3499)
    :SetDiscountedFrom(6998)
    :SetPerma()
     :SetCategory("Остальное")
     :SetIcon("materials/donate/icons/ammo2.png")
     :SetImage("materials/donate/icons/ammo2.png")
    :SetStackable(true)
    :SetRarity('epic')
    :SetHighlightColor(Color(239, 68, 68))
    :SetNetworked()

IGS("10% Доп. урона! 30 дней", "10extradamage30"):SetHidden()
    :SetPrice(829)
    :SetDiscountedFrom(2199)
    :SetTerm(30)
    :SetIcon("materials/donate/icons/ammo2.png")
    :SetImage("materials/donate/icons/ammo2.png")
     :SetCategory("Остальное")
    :SetStackable(true)
    :SetRarity('legendary')
    :SetNetworked()

IGS("Анти-падение", "nofalldamage")
    :SetPrice(1999)
    :SetDiscountedFrom(3998)
    :SetPerma()
    :SetIcon("materials/donate/icons/doublejump.png")
    :SetImage("materials/donate/icons/doublejump.png")
     :SetCategory("Остальное")
    :SetStackable(false)
    :SetRarity('mythic')
    :SetHighlightColor(Color(236, 72, 153))
    :SetNetworked()

--IGS("Battle-Pass", "battlepass")
--    :SetPrice(249*3)
--    :SetDiscountedFrom(449*3)
--    :SetPerma()
--    :SetCategory("Остальное")
--    :SetStackable(false)
--    :SetNetworked()
--    :SetIcon("https://i.imgur.com/w2dbbou.png")
--    :SetImage("https://i.imgur.com/w2dbbou.png")
--    :SetOnActivate(function (ply)
--        ply:SetMetadata("BP:Access", true)
--    end)
--
--IGS("BP 1LVL", "battlepass_1lvl")
--    :SetPrice(79*3)
--    :SetDiscountedFrom(169*3)
--    :SetPerma()
--    :SetCategory("Остальное")
--    :SetStackable(true)
--    :SetNetworked()
--    :SetIcon("https://i.imgur.com/nFeZB9Q.png")
--    :SetImage("https://i.imgur.com/nFeZB9Q.png")
--    :SetOnActivate(function (ply)
--        ply:AddBPLevel(1)
--    end)
    --[[
    :SetOnBuy(function (ply)
        ply:SH_AddAccessory(v.id)
    end)
    ]]


        IGS("M9 Bayonet Knife | Crimson Webs", "m9_Crimson_Web"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_bayonet.mdl", true)
        :SetWeapon("csgo_m9_crimsonwebs")
        :SetDescription("Купите себе красивый: M9 Bayonet Knife | Crimson Webs!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/GEVL0wp.png")

    IGS("Butterfly Knife | Slaughter", "butterfly_slaughter"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_butterfly.mdl", true)
        :SetWeapon("csgo_butterfly_slaughter")
        :SetDescription("Купите себе красивый: Butterfly Knife | Slaughter!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/IDd41Eq.png")


    IGS("Karambit Knife | Lore", "kerambit_lore"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_karambit.mdl", true)
        :SetWeapon("csgo_karambit_lore")
        :SetDescription("Купите себе красивый: Karambit Knife | Lore!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/5IEdmCz.png")


    IGS("Huntsman Knife | Damascus Steel", "huntsman_damaclus")
        :SetPrice(699)
        :SetDiscountedFrom(1398)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_tactical.mdl", true)
        :SetWeapon("csgo_huntsman_damascus")
        :SetDescription("Купите себе красивый: Huntsman Knife | Damascus Steel!")
        :SetCategory("Оружие")
        :SetRarity('rare')
        --:SetImage("https://imgur.com/ETuMuEt.png")


    IGS("Flip Knife | Ultraviolet", "flit_ultraviolet"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_flip.mdl", true)
        :SetWeapon("csgo_flip_ultraviolet")
        :SetDescription("Купите себе красивый: Flip Knife | Ultraviolet!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/LtcpS2Q.png")


    IGS("Gut Knife | Lore", "gut_lore"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_gut.mdl", true)
        :SetWeapon("csgo_gut_lore")
        :SetDescription("Купите себе красивый: Gut Knife | Lore!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/rh0DWcU.png")



    IGS("Karambit Knife | Autotronic", "kerambit_autotronic"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_karambit.mdl", true)
        :SetWeapon("csgo_karambit_autotronic")
        :SetDescription("Купите себе красивый: Karambit Knife | Autotronic!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/6i1eHRb.png")


    IGS("Bowie knife | Crimson Web", "bowie_crimsonweb"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_bowie.mdl",true)
        :SetWeapon("csgo_bowie_crimsonwebs")
        :SetDescription("Купите себе красивый: Bowie knife | Crimson Web!")
        :SetCategory("Оружие")
        :SetRarity('legendary')


    IGS("Bayonet Knife | Lore", "bayonet_lore"):SetHidden()
        :SetPrice(952)
        :SetDiscountedFrom(1904)
        :SetPerma()
        :SetIcon("models/weapons/w_csgo_bayonet.mdl",true)
        :SetWeapon("csgo_bayonet_lore")
        :SetDescription("Купите себе красивый: Bayonet Knife | Lore!")
        :SetCategory("Оружие")
        :SetRarity('legendary')
        --:SetImage("https://imgur.com/5IEdmCz.png")
-- Hats

/*
IGS("Кибер мафия", "cyber_mafia")
    :SetPrice(10074)
    :SetDiscountedFrom(15000)
    :SetDarkRPTeams("cyber")
    :SetPerma()
    :SetIcon("materials/mrp_donate/items/moder.png")
    :SetImage("materials/mrp_donate/items/moder.png")
    :SetCategory("Донат работы")
    :SetDescription([[
    - Вы получаете работу Кибер мафия
]])

IGS("Бульдозер", "bulldozer")
    :SetPrice(10074)
    :SetDiscountedFrom(15000)
    :SetDarkRPTeams("bull")
    :SetPerma()
    :SetIcon("materials/mrp_donate/items/moder.png")
    :SetImage("materials/mrp_donate/items/moder.png")
    :SetCategory("Донат работы")
    :SetDescription([[
    - Вы получаете работу Бульдозер
]])

IGS("Viper", "viper")
    :SetPrice(6296)
    :SetDiscountedFrom(8999)
    :SetDarkRPTeams("viper")
    :SetPerma()
    :SetIcon("materials/mrp_donate/items/moder.png")
    :SetImage("materials/mrp_donate/items/moder.png")
    :SetCategory("Донат работы")
    :SetDescription([[
    - Вы получаете работу Viper
]])*/
IGS("Armorkit", "armorkit")
    :SetPrice(1749)
    :SetDiscountedFrom(3498)
    :SetPerma()
    :SetWeapon("weapon_armorkit")
    :SetCategory("Оружие")
    :SetDescription("Разрешает спавнить это оружие через спавн меню в любое время. Запрещено выдавать другим игрокам.")
    :SetIcon("models/items/battery.mdl", true)
    :SetRarity('legendary')

IGS("Сумка с патронами", "ammos")
    :SetPrice(5999)
    :SetDiscountedFrom(11998)
    :SetPerma()
    :SetWeapon("ammogiver")
    :SetCategory("Оружие")
    :SetDescription("Разрешает спавнить это оружие через спавн меню в любое время. Запрещено выдавать другим игрокам.")
    :SetIcon("models/items/battery.mdl", true)
    :SetRarity('epic')

//IGS("+10 к лимиту пропов", "10proplimit")
//    :SetPrice(221)
//    :SetStackable(true)
//    :SetPerma()
//    :SetDescription("Увеличение лимита пропов на 10 (МАКСИМУМ 600)")
//    :SetCategory("Лимиты")
//
//IGS("+50 к лимиту пропов", "50proplimit")
//    :SetPrice(1111)
//    :SetStackable(true)
//    :SetPerma()
//    :SetDescription("Увеличение лимита пропов на 10 (МАКСИМУМ 600)")
//    :SetCategory("Лимиты")

//local acc = IGS.NewGroup("Аксессуары")
//local acctable = {}
//
//acctable["beerhat1"] = 69
//acctable["scarf5"] = 40
//acctable["scarf6"] = 29
//acctable["symbolcap12"] = 49
//acctable["paperbag4"] = 49
//acctable["catmask"] = 69
//acctable["balletmask5"] = 79
//acctable["beanie1"] = 59
//acctable["beerhat4"] = 29
//acctable["symbolcap13"] = 69
//acctable["paperbag5"] = 29
//acctable["3dglasses"] = 49
//acctable["beerhat2"] = 29
//acctable["eaglemask1"] = 29
//acctable["cathat2"] = 59
//acctable["froghat"] = 79
//acctable["ninja6"] = 29
//acctable["owlmask"] = 29
//acctable["ninja9"] = 59
//acctable["paperbag12"] = 69
//acctable["bearhat"] = 69
//acctable["paperbag13"] = 69
//acctable["skullmask2"] = 69
//acctable["skullmask1"] = 59
//acctable["scarf4"] = 49
//acctable["balletmask4"] = 29
//acctable["hockeymask11"] = 79
//acctable["pd2mask_arnold"] = 69
//acctable["paperbag7"] = 79
//acctable["symbolcap1"] = 49
//acctable["symbolcap16"] = 79
//acctable["backpackcamp2"] = 49
//acctable["backpackmil2"] = 59
//acctable["paperbag20"] = 69
//acctable["symbolcap17"] = 69
//acctable["scarf7"] = 69
//acctable["deadmaus"] = 69
//acctable["headphones4"] = 29
//acctable["ninja7"] = 69
//acctable["beerhat6"] = 49
//acctable["symbolcap20"] = 69
//acctable["warriormask6"] = 69
//acctable["paperbag17"] = 69
//acctable["paperbag21"] = 79
//acctable["paperbag22"] = 49
//acctable["beanie2"] = 49
//acctable["paperbag23"] = 69
//acctable["symbolcap2"] = 69
//acctable["hockeymask7"] = 69
//acctable["respirator"] = 29
//acctable["fedora4"] = 79
//acctable["symbolcap10"] = 79
//acctable["fedora5"] = 79
//acctable["paperbag19"] = 79
//acctable["woolhat2"] = 79
//acctable["symbolcap11"] = 79
//acctable["tophat"] = 59
//acctable["beret1"] = 69
//acctable["woolhat3"] = 79
//acctable["bikehelmet7"] = 49
//acctable["hockeymask16"] = 79
//acctable["paperbag16"] = 49
//acctable["balletmask1"] = 49
//acctable["beret2"] = 59
//acctable["hockeymask14"] = 79
//acctable["paperbag18"] = 69
//acctable["cathat1"] = 79
//acctable["bikehelmet15"] = 59
//acctable["bikehelmet14"] = 69
//acctable["bikehelmet13"] = 49
//acctable["woolhat1"] = 49
//acctable["pd2mask_jeanclaude"] = 29
//acctable["paperbag2"] = 79
//acctable["warriormask8"] = 19
//acctable["glasses5"] = 79
//acctable["bikehelmet10"] = 79
//acctable["bikehelmet9"] = 89
//acctable["headwrap4"] = 69
//acctable["paperbag3"] = 79
//acctable["starglasses"] = 69
//acctable["bikehelmet6"] = 69
//acctable["bikehelmet5"] = 59
//acctable["paperbag1"] = 49
//acctable["strawhat"] = 49
//acctable["balletmask3"] = 59
//acctable["bikehelmet2"] = 79
//acctable["symbolcap9"] = 79
//acctable["headwrap5"] = 29
//acctable["chefhat"] = 59
//acctable["backpackmil1"] = 79
//acctable["headwrap2"] = 79
//acctable["foxmask"] = 69
//acctable["pd2mask_thehog"] = 59
//acctable["headphones2"] = 69
//acctable["symbolcap3"] = 29
//acctable["pd2mask_mark"] = 79
//acctable["pd2mask_chuck"] = 59
//acctable["bikehelmet12"] = 69
//acctable["backpackcamp1"] = 69
//acctable["sunhat"] = 29
//acctable["afro"] = 29
//acctable["symbolcap8"] = 79
//acctable["backpackcamp3"] = 69
//acctable["pd2mask_dolph"] = 29
//acctable["pd2mask_babyrhino"] = 69
//acctable["paperbag26"] = 69
//acctable["beret3"] = 49
//acctable["piratehat"] = 79
//acctable["horsemask2"] = 49
//acctable["horsemask1"] = 69
//acctable["fairywings"] = 49
//acctable["hockeymask6"] = 79
//acctable["glasses4"] = 79
//acctable["bikehelmet8"] = 69
//acctable["glasses1"] = 69
//acctable["paperbag11"] = 69
//acctable["backpack2"] = 29
//acctable["hockeymask1"] = 49
//acctable["aviators"] = 29
//acctable["backpack3"] = 69
//acctable["ninja10"] = 79
//acctable["partyhat"] = 79
//acctable["zcap"] = 69
//acctable["starband"] = 79
//acctable["glasses6"] = 29
//acctable["hockeymask5"] = 79
//acctable["symbolcap18"] = 29
//acctable["gingerbread"] = 29
//acctable["maidheadband"] = 69
//acctable["bunnyears"] = 49
//acctable["ninja4"] = 29
//acctable["hockeymask4"] = 59
//acctable["symbolcap19"] = 79
//acctable["cowboyhat"] = 59
//acctable["symbolcap7"] = 69
//acctable["fedora2"] = 59
//acctable["scarf1"] = 49
//acctable["bikehelmet4"] = 9
//acctable["scarf2"] = 29
//acctable["wolfmask"] = 9
//acctable["ushanka"] = 69
//acctable["fedora3"] = 79
//acctable["glasses3"] = 69
//acctable["sunglasses"] = 69
//acctable["ninja11"] = 79
//acctable["headphones3"] = 69
//acctable["backpack1"] = 49
//acctable["ninja8"] = 79
//acctable["ninja5"] = 79
//acctable["catears"] = 69
//acctable["ninja3"] = 69
//acctable["hockeymask2"] = 29
//acctable["hockeymask10"] = 69
//acctable["fedora1"] = 49
//acctable["ninja2"] = 59
//acctable["headwrap3"] = 59
//acctable["paperbag8"] = 79
//acctable["ninja1"] = 29
//acctable["hockeymask13"] = 69
//acctable["bikehelmet11"] = 79
//acctable["warriormask1"] = 69
//acctable["pd2mask_monkeybusiness"] = 59
//acctable["paperbag9"] = 59
//acctable["paperbag10"] = 79
//acctable["glasses2"] = 69
//acctable["balletmask6"] = 69
//acctable["skullmask4"] = 69
//acctable["warriormask2"] = 29
//acctable["beerhat5"] = 69
//acctable["monkeymask1"] = 79
//acctable["hockeymask15"] = 79
//acctable["pigmask1"] = 79
//acctable["warriormask3"] = 49
//acctable["skullmask3"] = 79
//acctable["hockeymask12"] = 79
//acctable["woolhat5"] = 79
//acctable["bikehelmet1"] = 79
//acctable["beanie4"] = 79
//acctable["flatcap"] = 29
//acctable["beanie3"] = 69
//acctable["woolhat4"] = 59
//acctable["fedora6"] = 69
//acctable["shuttershades"] = 29
//acctable["monkeymask4"] = 79
//acctable["warriormask5"] = 29
//acctable["pigmask2"] = 79
//acctable["paperbag25"] = 69
//acctable["symbolcap5"] = 79
//acctable["balletmask2"] = 59
//acctable["symbolcap4"] = 29
//acctable["symbolcap6"] = 69
//acctable["headwrap1"] = 49
//acctable["eaglemask2"] = 49
//acctable["fedora7"] = 29
//acctable["bearmask"] = 59
//acctable["symbolcap21"] = 49
//acctable["warriormask7"] = 69
//acctable["monkeymask3"] = 79
//acctable["wrenchmask"] = 49
//acctable["bandana"] = 69
//acctable["paperbag24"] = 59
//acctable["headphones1"] = 49
//acctable["scarf3"] =  69
//acctable["fedora8"] = 69
//acctable["beanie5"] = 59
//acctable["monkeymask2"] = 69
//acctable["plaguedoctor"] = 79
//acctable["santapenguin"] = 559
//acctable["symbolcap22"] = 49
//acctable["hockeymask3"] = 69
//acctable["warriormask4"] = 59
//acctable["paperbag6"] = 59
//acctable["bikehelmet3"] = 29
//acctable["hockeymask9"] = 59
//acctable["symbolcap23"] = 59
//acctable["symbolcap14"] = 79
//acctable["paperbag14"] = 69
//acctable["paperbag15"] = 49
//acctable["beerhat3"] = 79
//acctable["hockeymask8"] = 59
//acctable["heartband"] = 69
//acctable["symbolcap15"] = 79
//acctable["smile"] = 99
//acctable['mushroom'] = 99
//
//for k,v in pairs(SH_ACC.List) do
//    v.canPurchase = function (ply)
//        return IGS.PlayerPurchases(ply)[v.id]
//    end
//    v.isdonate = true
//    v.price = 0
//
//    acc:AddItem(
//        IGS(v.name,v.id)
//            :SetPrice(acctable[v.id])
//            :SetDiscountedFrom(acctable[v.id] * 4)
//            :SetPerma()
//            :SetStackable(false)
//            :SetNetworked()
//            //:SetIcon(v.mdl,true)
//            :SetCategory("Аксессуары")
//            :SetDescription("Купите себе: " .. v.name)
//            :SetOnActivate(function (ply)
//                ply:SH_AddAccessory(v.id)
//            end)
//    )
//end

-- наценка
 for _, v in pairs(IGS.ITEMS.STORED) do
    if not istable(v) then
        continue
    end

    if v.category ~= "Оружие" and v.category ~= "Остальное" then
        v.price = v.price + math.Round(v.price / 100 * 30)
    end
end

--for k,v in pairs(IGS.ITEMS.STORED) do
--    if not (istable(v)) then return end
--    local item = IGS.GetItemByUID(v.uid)
--    v.price = v.price + math.Round(v.price/100 * 15)
--end

--[[
for k,v in pairs(IGS.ITEMS.STORED) do
    if not (istable(v)) then return end
    local item = IGS.GetItemByUID(v.uid)
    if(item.icon) then
        if(item.icon.isModel) then
            if(item.category == "Оружие" or item.category == "Оружие" or item.category == "Остальное") then
                item:SetIcon("https://i.imgur.com/zNFALMw.png")
                item:SetImage("https://i.imgur.com/zNFALMw.png")
            else
                item.icon = nil
            end
        end
    end
end
]]

-- Hooks

hook.Add("CanOutfit", "IGS.skinworkshop", function(pl, mdl, wsid)
    if eventmenu and eventmenu.SkinDisabled(pl) then return false end
    if SERVER and not IGS.PlayerPurchases(pl)['skinworkshop'] then
        pl:ChatPrint("Вы не купили это в /donate!")
        return false
    end
    if CLIENT and pl == LocalPlayer() and not IGS.PlayerPurchases(pl)['skinworkshop'] then
        return false
    end
    return true
end)

if(SERVER) then

    hook.Add("EntityTakeDamage","DamageBonus",function (targ,dmg)
        if eventmenu and eventmenu.EffectsDisabled(dmg:GetAttacker()) then return end
        local att = dmg:GetInflictor()
        if(targ == NULL or att == NULL or targ == nil or att == nil) then
            return
        end
        if(att == targ) then
            return
        end
        if not (IGS.PlayerPurchases(att)["5extradamage"] != nil or IGS.PlayerPurchases(att)["5extradamage30"] != nil or IGS.PlayerPurchases(att)["10extradamage"] != nil or IGS.PlayerPurchases(att)["10extradamage30"] != nil) then
           // print("error")
            return
        end
            local mult = 1
            if(IGS.PlayerPurchases(att)["5extradamage"]) then
                mult = mult + .05*(IGS.PlayerPurchases(att)["5extradamage"])
            end
            if(IGS.PlayerPurchases(att)["5extradamage30"]) then
                mult = mult + .05*(IGS.PlayerPurchases(att)["5extradamage30"])
            end
            if(IGS.PlayerPurchases(att)["10extradamage"]) then
                mult = mult + .1*(IGS.PlayerPurchases(att)["10extradamage"])
            end
            if(IGS.PlayerPurchases(att)["10extradamage30"]) then
                mult = mult + .1*(IGS.PlayerPurchases(att)["10extradamage30"])
            end
            dmg:ScaleDamage(mult)
    end)

    hook.Add("EntityTakeDamage","NoDonateJumpFallDamage",function (ply,dmginfo)
        if eventmenu and eventmenu.EffectsDisabled(ply) then return end
        if not (ply:IsPlayer()) then return end
        if not (dmginfo:IsFallDamage()) then return end
        if (tonumber(IGS.PlayerPurchases(ply)["nofalldamage"]) or 0) > 0 then
            return true
        end
    end)
end


