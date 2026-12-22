-- oink.industries
-- lua source: addons/donate_menu/lua/donate/spins/items/sh_items.lua
donate.Spins:NewItem( 'rare_50rub' )
  :SetName( '50 рублей' )
  :SetSource( 'Funds', 50 )
  :SetIcon( WebMaterial( 'donate/icons/coins_2.png', 'smooth' ) )

donate.Spins:NewItem( 'rare_75k' )
  :SetName( '75.000 долларов' )
  :SetSource( 'Money', 75000 )
  :SetIcon( WebMaterial( 'donate/icons/money/100k.png', 'smooth' ) )

donate.Spins:NewItem( 'rare_vip_perma' )
  :SetName( 'VIP навсегда' )
  :SetSource( 'IGS', 'vip_perma' )
  :SetIcon( WebMaterial( 'donate/icons/privileges/vip.png', 'smooth' ) )

donate.Spins:NewItem( 'nothing' )
  :SetName( 'Ничего' )
  :SetSource( 'Nothing' )

donate.Spins:NewItem( 'rare_250rub' )
  :SetName( '250 рублей' )
  :SetSource( 'Funds', 250 )
  :SetIcon( WebMaterial( 'donate/icons/coins_3.png', 'smooth' ) )

donate.Spins:NewItem( 'rare_10rub' )
  :SetName( '10 рублей' )
  :SetSource( 'Funds', 10 )
  :SetIcon( WebMaterial( 'donate/icons/coins_1.png', 'smooth' ) )

donate.Spins:NewItem( 'rare_luckyfuel' )
  :SetName( '1 топливо удачи' )
  :SetSource( 'LuckyFuel', 1 )
  :SetIcon( WebMaterial( 'daily_bonus/luckyfuel.png', 'smooth' ) )

donate.Spins:NewItem( 'epic_1000rub' )
  :SetName( '1000 рублей' )
  :SetSource( 'Funds', 1000 )
  :SetIcon( WebMaterial( 'donate/icons/coins_5.png', 'smooth' ) )

donate.Spins:NewItem( 'epic_300k' )
  :SetName( '300.000 долларов' )
  :SetSource( 'Money', 300000 )
  :SetIcon( WebMaterial( 'donate/icons/money/100k.png', 'smooth' ) )

donate.Spins:NewItem( 'epic_random_craft' )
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

donate.Spins:NewItem( 'epic_luckyfuel' )
  :SetName( '5 топлива удачи' )
  :SetSource( 'LuckyFuel', 5 )
  :SetIcon( WebMaterial( 'daily_bonus/luckyfuel.png', 'smooth' ) )

donate.Spins:NewItem( 'epic_100rub' )
  :SetName( '100 рублей' )
  :SetSource( 'Funds', 100 )
  :SetIcon( WebMaterial( 'donate/icons/coins_4.png', 'smooth' ) )

donate.Spins:NewItem( 'legendary_3500rub' )
  :SetName( '3500 рублей' )
  :SetSource( 'Funds', 3500 )
  :SetIcon( WebMaterial( 'donate/icons/coins_5.png', 'smooth' ) )

donate.Spins:NewItem( 'legendary_7kk' )
  :SetName( '7.000.000 долларов' )
  :SetSource( 'Money', 7000000 )
  :SetIcon( WebMaterial( 'donate/icons/money/10kk.png', 'smooth' ) )

donate.Spins:NewItem( 'legendary_spinoraptor' )
  :SetName( 'Рецепт "Спинозавр"' )
  :SetSource( 'MCraftsRecipe', 'Спинозавр' )
  :SetIcon( WebMaterial( 'donate/icons/spinoraptor.png', 'smooth' ) )

donate.Spins:NewItem( 'weapon_c4' )
  :SetName( 'C4' )
  :SetSource( 'IGS', 'weapon_c4' )
  :SetModel( 'models/weapons/w_c4.mdl' )

