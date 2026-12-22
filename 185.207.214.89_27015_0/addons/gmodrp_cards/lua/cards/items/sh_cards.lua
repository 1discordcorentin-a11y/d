-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/items/sh_cards.lua
Cards:NewCard( 'rare_25k')
  :SetName( '25.000 долларов' )
  :SetSource( 'Money', 25000 )
  :SetIcon( WebMaterial( 'donate/icons/money/25k.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_15rub' )
  :SetName( '15 рублей' )
  :SetSource( 'Funds', 15 )
  :SetIcon( WebMaterial( 'donate/icons/coins_1.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_2luckyfuel' )
  :SetName( '2 топлива удачи' )
  :SetSource( 'LuckyFuel', 2 )
  :SetIcon( WebMaterial( 'daily_bonus/luckyfuel.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_100k')
  :SetName( '100.000 долларов' )
  :SetSource( 'Money', 100000 )
  :SetIcon( WebMaterial( 'donate/icons/money/100k.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_vip_perma' )
  :SetName( 'VIP навсегда' )
  :SetSource( 'IGS', 'vip_perma' )
  :SetIcon( WebMaterial( 'donate/icons/privileges/vip.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_unban' )
  :SetName( 'Разбан' )
  :SetSource( 'IGS', 'unban' )
  :SetIcon( WebMaterial( 'donate/icons/unban.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_300rub' )
  :SetName( '300 рублей' )
  :SetSource( 'Funds', 300 )
  :SetIcon( WebMaterial( 'donate/icons/coins_2.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_nothing' )
  :SetName( 'Ничего' )
  :SetSource( 'Nothing' )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_random_craft' )
  :SetName( 'Случайный крафт' )
  :SetSource( 'RandomCraft', {
    'Рюко Матой',
    'Уолтер Вайт',
    'Гантелька',
    'Рио',
    'Набор анимаций',
    'BigBabyTape',
    'Spacesuit',
    'Девочка зайка',
    'Адам',
    'Сочная блондинка',
    'Snoop Dogg',
    'Набор организации Тень',
    'Джейсон'
  } )
  :SetIcon( WebMaterial( 'daily_bonus/prize.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'rare_500rub' )
  :SetName( '500 рублей' )
  :SetSource( 'Funds', 500 )
  :SetIcon( WebMaterial( 'donate/icons/coins_3.png', 'smooth' ) )
  :SetRarity( 'rare' )

Cards:NewCard( 'epic_2500rub' )
  :SetName( '2500 рублей' )
  :SetSource( 'Funds', 2500 )
  :SetIcon( WebMaterial( 'donate/icons/coins_5.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'epic_1kk')
  :SetName( '1.000.000 долларов' )
  :SetSource( 'Money', 1000000 )
  :SetIcon( WebMaterial( 'donate/icons/money/1kk.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'weapon_taser' )
  :SetName( 'Электрошокер' )
  :SetSource( 'IGS', 'weapon_taser' )
  :SetModel( 'models/defcon/taser/w_taser.mdl' )
  :SetRarity( 'epic' )

Cards:NewCard( 'console_server' )
  :SetName( 'SuperAdmin' )
  :SetSource( 'IGS', 'console_server' )
  :SetIcon( WebMaterial( 'donate/icons/privileges/sadmin.png', 'smooth' ) )
  :SetRarity( 'epic' )



Cards:NewCard( 'epic_random_craft' )
  :SetName( 'Случайный крафт' )
  :SetSource( 'RandomCraft', {
    'Рюко Матой',
    'Уолтер Вайт',
    'Гантелька',
    'Рио',
    'Набор анимаций',
    'BigBabyTape',
    'Spacesuit',
    'Девочка зайка',
    'Адам',
    'Сочная блондинка',
    'Snoop Dogg',
    'Набор организации Тень',
    'Джейсон'
  } )
  :SetIcon( WebMaterial( 'daily_bonus/prize.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'epic_2luckyfuel' )
  :SetName( '5 топлива удачи' )
  :SetSource( 'LuckyFuel', 5 )
  :SetIcon( WebMaterial( 'daily_bonus/luckyfuel.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'epic_1000rub' )
  :SetName( '1000 рублей' )
  :SetSource( 'Funds', 1000 )
  :SetIcon( WebMaterial( 'donate/icons/coins_4.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'epic_pudge' )
  :SetName( 'Рецепт "Пудж"' )
  :SetSource( 'MCraftsRecipe', 'Пудж' )
  :SetIcon( WebMaterial( 'donate/icons/pudge2.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'epic_steve' )
  :SetName( 'Рецепт "Стив"' )
  :SetSource( 'MCraftsRecipe', 'Стив' )
  :SetIcon( WebMaterial( 'donate/icons/steve2.png', 'smooth' ) )
  :SetRarity( 'epic' )

Cards:NewCard( 'legendary_5000rub' )
  :SetName( '5000 рублей' )
  :SetSource( 'Funds', 5000 )
  :SetIcon( WebMaterial( 'donate/icons/coins_5.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'legendary_30kk')
  :SetName( '30.000.000 долларов' )
  :SetSource( 'Money', 30000000 )
  :SetIcon( WebMaterial( 'donate/icons/money/10kk.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'legendary_randomlimitcraft' )
  :SetName( 'Случайный лимитированный крафт' )
  :SetSource( 'RandomCraft', {
    'Дьяволица',
    'Девочка-космос',
    'Демон',
    'Killua',
    'JoJo',
    'Соник',
    'Танос',
    'Tatsumaki',
    'Вайфу',
    'Фурри',
    'Мистер икс',
    'Рошан',
    'Power',
    'Человек-бензопила'
  } )
  :SetIcon( WebMaterial( 'daily_bonus/prize.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'legendary_1500rub' )
  :SetName( '1500 рублей' )
  :SetSource( 'Funds', 1500 )
  :SetIcon( WebMaterial( 'donate/icons/coins_4.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'legendary_tuntuntunsahur' )
  :SetName( 'Рецепт "Тун Тун Тун Сахур"' )
  :SetSource( 'MCraftsRecipe', 'Тун Тун Тун Сахур' )
  :SetIcon( WebMaterial( 'donate/icons/tuntuntunsahur.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'legendary_eren_jaeger' )
  :SetName( 'Рецепт "Эрен Йегер"' )
  :SetSource( 'MCraftsRecipe', 'Эрен Йегер' )
  :SetIcon( WebMaterial( 'donate/icons/erenjaeger.png', 'smooth' ) )
  :SetRarity( 'legendary' )

Cards:NewCard( 'weapon_cowboy' )
  :SetName( 'Ковбойка' )
  :SetSource( 'IGS', 'weapon_cowboy' )
  :SetModel( 'models/weapons/w_357.mdl' )
  :SetRarity( 'legendary' )

Cards:NewCard( 'm9k_lugeradm' )
  :SetName( 'Пистоль' )
  :SetSource( 'IGS', 'm9k_lugeradm' )
  :SetModel( 'models/weapons/w_luger_p08.mdl' )
  :SetRarity( 'legendary' )



Cards:NewCard( 'legendary_15luckyfuel' )
  :SetName( '15 топлива удачи' )
  :SetSource( 'LuckyFuel', 15 )
  :SetIcon( WebMaterial( 'daily_bonus/luckyfuel.png', 'smooth' ) )
  :SetRarity( 'legendary' )
