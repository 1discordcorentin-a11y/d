-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/upgrades.lua
-- Misc
rp.shop.Add('Сумка с патронами', 'perma_ammo')
	:SetCat('Основное')
	:SetDesc('При каждом возрождении вам выдаётся сумка с 500 патронами каждого вида.')
	:SetPrice(100)
	:SetStackable(false)
	:SetOnBuy(function(self, pl)
		pl:GiveAmmos(500, true)
	end)
	:AddHook('PlayerUpgradesLoaded', function(pl)
		pl:GiveAmmos(500, true)
	end)
	:AddHook('PlayerLoadout', function(pl)
		pl:GiveAmmos(500, true)
	end)
	
rp.shop.Add('Большой инвентарь', 'pocket_space_2')
	:SetCat('Основное')
	:SetDesc('Место в твоей сумке повысится на 2 слота.\nМожно докупать.')
	:SetPrice(50)
	:SetGetPrice(function(self, pl)
		local cost = 0
		if pl:HasUpgrade(self:GetUID()) then
			cost = self.Price * (pl:GetUpgradeCount(self:GetUID()) * 0.5)
		end
		return self.Price + cost
	end)	


rp.shop.Add('Лимит пропов', 'prop_limit_15')
	:SetCat('Основное')
	:SetDesc('Добавлен к вашему лимиту + 15 пропов.\nМожно докупать.')
	:SetPrice(40)
	:SetGetPrice(function(self, pl)
		return ((pl:GetUpgradeCount('prop_limit_15') + 1) * self.Price)
	end)

	


--[[local sayings = {
	'# is a sexy beast!',
	'# has paid $1.50 to look cool in front of everyone',
	'# is love # is life',
	'° ͜ʖ ͡° # ͡° ͜ʖ ͡°',
	'Everyone tell # how cool they are',
	'Winner winner chicken dinner! # bought an announcement!',
	'# is as cool as a cucumber',
	'# has spent $1.50 so I, the server, must inform you all that they are cool',
}
rp.shop.Add('Announcement', 'announcement')
	:SetCat('Основное')
	:SetDesc('If you\'re bored and have $1.50 to blow, you may as well buy this and let the whole server know how cool you are.')
	:SetPrice(150)
	:SetOnBuy(function(self, pl)
		local msg = string.gsub(sayings[math.random(#sayings)], '#', pl:Name())
		RunConsoleCommand('ba', 'tellall', msg)
	end)
]]---
-- Cash Packs

rp.shop.Add('$100,000', '100k_RP_Cash')
	:SetCat('Валюта')
	:SetDesc('Добавляет $100,000 на твой аккаунт')
	:SetPrice(60)
	:SetOnBuy(function(self, pl)
		pl:AddMoney(100000)
	end)

rp.shop.Add('$500,000', '500k_RP_Cash')
	:SetCat('Валюта')
	:SetDesc('Добавляет $500,000 на твой аккаунт')
	:SetPrice(220)
	:SetOnBuy(function(self, pl)
		pl:AddMoney(500000)
	end)

rp.shop.Add('$700,000', '700k_RP_Cash')
	:SetCat('Валюта')
	:SetDesc('Добавляет $700,000 на твой аккаунт')
	:SetPrice(300)
	:SetOnBuy(function(self, pl)
		pl:AddMoney(700000)
	end)

rp.shop.Add('$1,000,000', '1_5kk_RP_Cash')
	:SetCat('Валюта')
	:SetDesc('Добавляет $1,000,000 на твой аккаунт.')
	:SetPrice(450)
	:SetOnBuy(function(self, pl)
		pl:AddMoney(1000000)
	end)

rp.shop.Add('$4,500,000', '4_5kk_RP_Cash')
	:SetCat('Валюта')
	:SetDesc('Добавляет $4,500,000 на твой аккаунт.')
	:SetPrice(1500)
	:SetOnBuy(function(self, pl)
		pl:AddMoney(4500000)
	end)
	

-- Ranks
rp.shop.Add('VIP - 30d', 'VIP')
	:SetCat('Привилегии')
	:SetDesc([[
		VIP на 30 дней
		При покупке другой привилегии эта удалится автоматически
		Возможности:
		VIP-профессии
		30 дополнительных пропов
		Покупка брони и аптечек
		Advanced Duplicator
		И всё остальное, что будет добавлено для VIP-персон в будущем
	]])
	:SetPrice(70)
	:SetCanBuy(function(self, pl)
		return !pl:IsVIP(), 'Вы уже VIP!'
	end)
	:SetOnBuy(function(self, pl)
		if !pl:IsAdmin() then
			RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'vip', '30d', 'user') 
		end
	end)
	:SetNetworked(true)
	

rp.shop.Add('VIP навсегда', 'VIP')
	:SetCat('Привилегии')
	:SetDesc([[
		VIP навсегда
		При покупке другой привилегии эта удалится автоматически
		Возможности:
		VIP-профессии
		30 дополнительных пропов
		Покупка брони и аптечек
		Advanced Duplicator
		И всё остальное, что будет добавлено для VIP-персон в будущем
	]])
	:SetPrice(210)
	:SetCanBuy(function(self, pl)
		if pl:IsAdmin() then
			return false, 'Вы уже VIP!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		if !pl:IsAdmin() then
			RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'vip')
		end
	end)
	:SetNetworked(true)
	
	
rp.shop.Add('Модератор - 30d', 'moderator30d')
	:SetCat('Привилегии')
	:SetDesc([[
		Модератор на 30 дней
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP
		200 дополнительных пропов
		Просмотр логов сервера через консоль
		Доступ к ответам на жалобы
		Доступ к профессиям «Админ» и «Модератор»
		Возможность джайла до 45 минут
		Нет возможности забанить игрока
		]])
	:SetPrice(210)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "dmoderator" or pl:GetUserGroup() == "dadmin" or pl:GetUserGroup() == "sadmind" or pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'dmoderator', '30d', 'user')
	end)

rp.shop.Add('Модератор навсегда', 'moderator')
	:SetCat('Привилегии')
	:SetDesc([[
		Модератор навсегда
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP
		200 дополнительных пропов
		Просмотр логов сервера через консоль
		Доступ к ответам на жалобы
		Доступ к профессиям «Админ» и «Модератор»
		Возможность джайла до 45 минут
		Нет возможности забанить игрока
		Перед покупкой ознакомьтесь с правилами администрации
		]])
	:SetPrice(450)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "dadmin" or pl:GetUserGroup() == "sadmind" or pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'dmoderator')
	end)


rp.shop.Add('Администратор - 30d', 'adm30d')
	:SetCat('Привилегии')
	:SetDesc([[
		Администратор на 30 дней
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP и донатного модератора
		Возможность бана игрока до недели
		]])
	:SetPrice(450)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "dadmin" or pl:GetUserGroup() == "sadmind" or pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'dadmin', '30d', 'user')
	end)
	
rp.shop.Add('Администратор - Навсегда', 'adm0d')
	:SetCat('Привилегии')
	:SetDesc([[
		Администратор навсегда
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP и донатного модератора
		Возможность бана игрока до недели
		]])
	:SetPrice(1000)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "sadmind" or pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'dadmin')
	end)	
	
rp.shop.Add('Суперадмин - 30d', 'sadad30d')
	:SetCat('Привилегии')
	:SetDesc([[
		Суперадмин на 30 дней
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP, донатного модератора и донатного администратора
		Возможность выдачи оружия в соответствии с темой на форуме: Описание донат услуг
		]])
	:SetPrice(1000)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "sadmind" or pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'sadmind')
	end)	
	
rp.shop.Add('Суперадмин - Навсегда', 'sadadmd0')
	:SetCat('Привилегии')
	:SetDesc([[
		Суперадмин навсегда
		При покупке другой привилегии эта удалится автоматически
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
        Возможности VIP, донатного модератора и донатного администратора
		Возможность выдачи оружия в соответствии с темой на форуме: Описание донат услуг
		]])
	:SetPrice(1500)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже имеете привилегию!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'sadmind')
	end)	
	
	
	
rp.shop.Add('Owner - Навсегда', 'spon')
	:SetCat('Привилегии')
	:SetDesc([[
		Список команд доступен на нашем форуме в теме «Команды администрации»
		Перед покупкой ознакомьтесь с правилами администрации
		Возможности:
		Расширенный спавн оружия
        Возможности всех покупных привилегий
		Возможность перехода в Админмод
		Жалобы на Вас может принимать только проверенный персонал, при этом
		в случае Вашего очевидного нарушения, Вы обязаны сами наказать себя
		]])
	:SetPrice(4000)
	:SetCanBuy(function(self, pl)
		if pl:GetUserGroup() == "sponsor" then
			return false, 'Вы уже owner!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'setgroup', pl:SteamID(), 'sponsor')
	end)	



--- ranks

rp.shop.Add('Паркур ивент', 'event_parkour')
	:SetCat('Ивенты')
	:SetDesc('Всем игрокам выдаётся сила паркура')
	:SetPrice(140)
	:SetCanBuy(function(self, pl)
		if rp.EventIsRunning('parkour') then
			return false, 'Ивент уже запущен!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'startevent', 'Parkour', '30mi')
	end)

rp.shop.Add('VIP-ивент', 'event_vip')
	:SetCat('Ивенты')
	:SetDesc('Все игроки на время ивента становятся VIP.')
	:SetPrice(350)
	:SetCanBuy(function(self, pl)
		if rp.EventIsRunning('vip') then
			return false, 'Ивент уже запущен!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'startevent', 'VIP', '30mi')
	end)

rp.shop.Add('Ивент зарплаты', 'event_salary')
	:SetCat('Ивенты')
	:SetDesc('Все получают зарплату в двойном размере')
	:SetPrice(100)
	:SetCanBuy(function(self, pl)
		if rp.EventIsRunning('salary') then
			return false, 'Ивент уже запущен!'
		end
		return true
	end)
	:SetOnBuy(function(self, pl)
		RunConsoleCommand('ba', 'startevent', 'salary', '30mi')
	end)



-- Perma Weapons
rp.shop.Add('Камера', 'perma_camera')
	:SetCat('Оружие навсегда')
	:SetPrice(30)
	:SetWeapon('gmod_camera')

rp.shop.Add('Монтировка', 'perma_crowbar')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('weapon_crowbar')
	:SetIcon('models/weapons/w_crowbar.mdl')

rp.shop.Add('AWP', 'perma_awp')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('swb_awp')
	:SetIcon('models/weapons/w_snip_awp.mdl')
--[[
rp.shop.Add('M249', 'perma_m249')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('swb_m249')
	:SetIcon('models/weapons/w_mach_m249para.mdl')
]]

rp.shop.Add('SIG Sauer P229R', 'perma_sig')
	:SetCat('Оружие навсегда')
	:SetPrice(100)
	:SetWeapon('m9k_sig_p229r')
	:SetIcon('models/weapons/w_sig_229r.mdl')
	
	
rp.shop.Add('P08 Luger', 'perma_luger')
	:SetCat('Оружие навсегда')
	:SetPrice(150)
	:SetWeapon('m9k_luger')
	:SetIcon('models/weapons/w_luger_p08.mdl')

rp.shop.Add('Glock 18', 'perma_glock')
	:SetCat('Оружие навсегда')
	:SetPrice(150)
	:SetWeapon('m9k_glock')
	:SetIcon('models/weapons/w_dmg_glock.mdl')
	
	rp.shop.Add('S&W Model 500', 'perma_sw500')
	:SetCat('Оружие навсегда')
	:SetPrice(200)
	:SetWeapon('m9k_model500')
	:SetIcon('models/weapons/w_sw_model_500.mdl')
	
rp.shop.Add('Desert Eagle', 'perma_deagle')
	:SetCat('Оружие навсегда')
	:SetPrice(230)
	:SetWeapon('m9k_deagle')
:SetIcon('models/weapons/w_tcom_deagle.mdl')	

rp.shop.Add('Raging Bull - Scoped', 'perma_taurus')
	:SetCat('Оружие навсегда')
	:SetPrice(230)
	:SetWeapon('m9k_scoped_taurus')
:SetIcon('models/weapons/w_raging_bull_scoped.mdl')
	
rp.shop.Add('МП-40', 'perma_mp40')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('m9k_mp40')
	:SetIcon('models/weapons/w_mp40smg.mdl')
	
	
rp.shop.Add('Kriss Vector', 'perma_vek')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('m9k_vector')
	:SetIcon('models/weapons/w_kriss_vector.mdl')

rp.shop.Add('AAC Honey Badger', 'perma_honey')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('m9k_honeybadger')
	:SetIcon('models/weapons/w_aac_honeybadger.mdl')

rp.shop.Add('Tommy Gun', 'perma_tommy')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('m9k_thompson')
	:SetIcon('models/weapons/w_tommy_gun.mdl')
	

rp.shop.Add('M249', 'perma_m249')
	:SetCat('Оружие навсегда')
	:SetPrice(300)
	:SetWeapon('m9k_m249lmg')
	:SetIcon('models/weapons/w_mach_m249para.mdl')
	
	
rp.shop.Add('АК-74', 'perma_ak74')
	:SetCat('Оружие навсегда')
	:SetPrice(400)
	:SetWeapon('m9k_ak74')
	:SetIcon('models/weapons/w_tct_ak47.mdl')


rp.shop.Add('HK 416', 'perma_hk416')
	:SetCat('Оружие навсегда')
	:SetPrice(400)
	:SetWeapon('m9k_m416')
	:SetIcon('models/weapons/w_hk_416.mdl')		
	
rp.shop.Add('СР-3 «Вихрь»', 'perma_vih')
	:SetCat('Оружие навсегда')
	:SetPrice(450)
	:SetWeapon('m9k_vikhr')
:SetIcon('models/weapons/w_dmg_vikhr.mdl')		


rp.shop.Add('M16A4 ACOG', 'perma_m16')
	:SetCat('Оружие навсегда')
	:SetPrice(500)
	:SetWeapon('m9k_m16a4_acog')
:SetIcon('models/weapons/w_dmg_m16ag.mdl')
	
rp.shop.Add('Steyr AUG A3', 'perma_aug')
	:SetCat('Оружие навсегда')
	:SetPrice(520)
	:SetWeapon('m9k_auga3')
	:SetIcon('models/weapons/w_auga3.mdl')		
	
rp.shop.Add('ВС ВАЛ', 'perma_val')
	:SetCat('Оружие навсегда')
	:SetPrice(550)
	:SetWeapon('m9k_val')
	:SetIcon('models/weapons/w_dmg_vally.mdl')	
	
rp.shop.Add('73 Winchester Carbine', 'perma_winche')
	:SetCat('Оружие навсегда')
	:SetPrice(600)
	:SetWeapon('m9k_winchester73')
	:SetIcon('models/weapons/w_winchester_1873.mdl')	
	
rp.shop.Add('SCAR', 'perma_scar')
	:SetCat('Оружие навсегда')
	:SetPrice(600)
	:SetWeapon('m9k_scar')
	:SetIcon('models/weapons/w_fn_scar_h.mdl')
	

rp.shop.Add('F2000AR', 'perma_f2000')
	:SetCat('Оружие навсегда')
	:SetPrice(650)
	:SetWeapon('m9k_f2000')
	:SetIcon('models/weapons/w_fn_f2000.mdl')

	rp.shop.Add('Double Barrel Shotgun', 'perma_dbarrel')
	:SetCat('Оружие навсегда')
	:SetPrice(450)
	:SetWeapon('m9k_dbarrel')
	:SetIcon('models/weapons/w_double_barrel_shotgun.mdl')	
	
	
rp.shop.Add('Mossberg 590', 'perma_mossberg590')
	:SetCat('Оружие навсегда')
	:SetPrice(550)
	:SetWeapon('m9k_mossberg590')
	:SetIcon('models/weapons/w_mossberg_590.mdl')

rp.shop.Add('Remington 870', 'perma_remington ')
	:SetCat('Оружие навсегда')
	:SetPrice(580)
	:SetWeapon('m9k_remington870')
	:SetIcon('models/weapons/w_remington_870_tact.mdl')	
	
rp.shop.Add('Striker 12', 'perma_striker')
	:SetCat('Оружие навсегда')
	:SetPrice(880)
	:SetWeapon('m9k_striker12')
	:SetIcon('models/weapons/w_striker_12g.mdl')

rp.shop.Add('Winchester 1897', 'perma_winchester')
	:SetCat('Оружие навсегда')
	:SetPrice(610)
	:SetWeapon('m9k_1897winchester')
	:SetIcon('models/weapons/w_winchester_1897_trench.mdl')	

rp.shop.Add('USAS', 'perma_usas')
	:SetCat('Оружие навсегда')
	:SetPrice(1380)
	:SetWeapon('m9k_usas')
	:SetIcon('models/weapons/w_usas_12.mdl')	


rp.shop.Add('Winchester 87', 'perma_winchester87')
	:SetCat('Оружие навсегда')
	:SetPrice(900)
	:SetWeapon('m9k_1887winchester')
	:SetIcon('models/weapons/w_winchester_1887.mdl')


rp.shop.Add('SVT 40', 'perma_svt40')
	:SetCat('Оружие навсегда')
	:SetPrice(500)
	:SetWeapon('m9k_svt40')
	:SetIcon('models/weapons/w_svt_40.mdl')
	
	
rp.shop.Add('SVD Dragunov', 'perma_svd')
	:SetCat('Оружие навсегда')
	:SetPrice(650)
	:SetWeapon('m9k_dragunov')
	:SetIcon('models/weapons/w_svd_dragunov.mdl')		

rp.shop.Add('Barret M82', 'perma_barret')
	:SetCat('Оружие навсегда')
	:SetPrice(950)
	:SetWeapon('m9k_barret_m82')
	:SetIcon('models/weapons/w_barret_m82.mdl')

rp.shop.Add('Barret M82B', 'perma_barret82')
	:SetCat('Оружие навсегда')
	:SetPrice(950)
	:SetWeapon('m9k_m98b')
	:SetIcon('models/weapons/w_barrett_m98b.mdl')

rp.shop.Add('Intervention', 'perma_int')
	:SetCat('Оружие навсегда')
	:SetPrice(850)
	:SetWeapon('m9k_intervention')
	:SetIcon('models/weapons/w_snip_int.mdl')

rp.shop.Add('Dragunov SVU', 'perma_svu')
	:SetCat('Оружие навсегда')
	:SetPrice(800)
	:SetWeapon('m9k_svu')
	:SetIcon('models/weapons/w_dragunov_svu.mdl')	
			
rp.shop.Add('PKM', 'perma_pkm')
	:SetCat('Оружие навсегда')
	:SetPrice(800)
	:SetWeapon('m9k_pkm')
	:SetIcon('models/weapons/w_mach_russ_pkm.mdl')

rp.shop.Add('M60 Machine Gun', 'perma_m60')
	:SetCat('Оружие навсегда')
	:SetPrice(800)
	:SetWeapon('m9k_m60')
	:SetIcon('models/weapons/w_m60_machine_gun.mdl')	
	
			
rp.shop.Add('Отмычка', 'lockpick')
	:SetCat('Оружие навсегда')
	:SetPrice(140)
	:SetWeapon('lockpick')
	:SetIcon('models/weapons/w_crowbar.mdl')
	
	
rp.shop.Add('Взломщик', 'keypad_cracker')
	:SetCat('Оружие навсегда')
	:SetPrice(140)
	:SetWeapon('keypad_cracker')
	:SetIcon('models/weapons/w_c4.mdl')
			

rp.shop.Add('RPG', 'perma_rpg')
	:SetCat('Оружие навсегда')
	:SetPrice(3000)
	:SetWeapon('weapon_rpg')
	:SetDesc('Не каждый можете себе это позволить.')
	:SetOnBuy(function(self, pl)
		local weps = pl:GetVar('PermaWeapons')
		weps[#weps + 1] = wep
		pl:SetVar('PermaWeapons', weps)

		RunConsoleCommand('ba', 'tellall', 'Большое спасибо ' .. pl:Name() .. ' за покупку RPG! Ты крутой!')
	end)

	
rp.shop.Add('Штык-нож', 'csgo_m9')
:SetCat('Ножи')
:SetPrice(300)
:SetWeapon('csgo_m9')
:SetIcon('models/weapons/w_csgo_m9.mdl')

rp.shop.Add('Штык-нож | Дамасская сталь', 'csgo_m9_damascus')
:SetCat('Ножи')
:SetPrice(300)
:SetSkin(4)
:SetWeapon('csgo_m9_damascus')
:SetIcon('models/weapons/w_csgo_m9.mdl')

rp.shop.Add('Штык-нож | Зуб тигра', 'csgo_bayonet_tiger')
:SetCat('Ножи')
:SetPrice(300)
:SetSkin(9)
:SetWeapon('csgo_bayonet_tiger')
:SetIcon('models/weapons/w_csgo_bayonet.mdl')

rp.shop.Add('Штык-нож | Кровавая паутина', 'csgo_m9_crimsonwebs')
:SetCat('Ножи')
:SetPrice(300)
:SetSkin(3)
:SetWeapon('csgo_m9_crimsonwebs')
:SetIcon('models/weapons/w_csgo_m9.mdl')

rp.shop.Add('Штык-нож | Градиент', 'csgo_m9_fade')
:SetCat('Ножи')
:SetPrice(300)
:SetSkin(6)
:SetWeapon('csgo_m9_fade')
:SetIcon('models/weapons/w_csgo_m9.mdl')

rp.shop.Add('Охотничий нож | Дамасская сталь', 'csgo_huntsman_damascus')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(4)
:SetWeapon('csgo_huntsman_damascus')
:SetIcon('models/weapons/w_csgo_tactical.mdl')

rp.shop.Add('Охотничий нож | Зуб тигра', 'csgo_huntsman_tiger')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(9)
:SetWeapon('csgo_huntsman_tiger')
:SetIcon('models/weapons/w_csgo_tactical.mdl')

rp.shop.Add('Охотничий нож | Кровавая паутина', 'csgo_huntsman_slaughter')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(8)
:SetWeapon('csgo_huntsman_slaughter')
:SetIcon('models/weapons/w_csgo_tactical.mdl')

rp.shop.Add('Нож-бабочка | Дамасская сталь', 'csgo_butterfly_damascus')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(4)
:SetWeapon('csgo_butterfly_damascus')
:SetIcon('models/weapons/w_csgo_butterfly.mdl')

rp.shop.Add('Нож-бабочка | Зуб тигра', 'csgo_butterfly_tiger')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(9)
:SetWeapon('csgo_butterfly_tiger')
:SetIcon('models/weapons/w_csgo_butterfly.mdl')

rp.shop.Add('Нож-бабочка | Кровавая паутина', 'csgo_butterfly_crimsonwebs')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(3)
:SetWeapon('csgo_butterfly_crimsonwebs')
:SetIcon('models/weapons/w_csgo_butterfly.mdl')

rp.shop.Add('Керамбит | Зуб тигра', 'csgo_karambit_tiger')
:SetCat('Ножи')
:SetPrice(350)
:SetSkin(9)
:SetWeapon('csgo_karambit_tiger')
:SetIcon('models/weapons/w_csgo_karambit.mdl')

rp.shop.Add('Керамбит | Кровавая паутина', 'csgo_karambit_crimsonwebs')
:SetCat('Ножи')
:SetPrice(380)
:SetSkin(3)
:SetWeapon('csgo_karambit_crimsonwebs')
:SetIcon('models/weapons/w_csgo_karambit.mdl')

rp.shop.Add('Керамбит | Градиент', 'csgo_karambit_fade')
:SetCat('Ножи')
:SetPrice(380)
:SetSkin(6)
:SetWeapon('csgo_karambit_fade')
:SetIcon('models/weapons/w_csgo_karambit.mdl')	

	
rp.shop.Add('Вейп', 'vape')
	:SetCat('Развлечения')
	:SetPrice(100)
	:SetWeapon('weapon_vape')
	:SetIcon('models/swamponions/vape.mdl')
	
rp.shop.Add('Аптечка', 'heal')
	:SetCat('Развлечения')
	:SetPrice(200)
	:SetWeapon('weapon_medkit')
	:SetIcon('models/weapons/w_medkit.mdl')	
	
rp.shop.Add('Сигарета', 'ciga')
	:SetCat('Развлечения')
	:SetPrice(50)
	:SetWeapon('weapon_ciga_blat')
	:SetIcon('models/mordeciga/mordes/ciga.mdl')

	
	rp.shop.Add('Спиннер', 'spiner')
	:SetCat('Развлечения')
	:SetPrice(100)
	:SetWeapon('weapon_fidget')
	:SetIcon('models/props_workshop/fidget_spinner.mdl')



hook.Call('rp.AddUpgrades', GAMEMODE)
