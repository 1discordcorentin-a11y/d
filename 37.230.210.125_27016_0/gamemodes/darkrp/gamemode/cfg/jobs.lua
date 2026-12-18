-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/jobs.lua
﻿local citizens = {
	'models/player/Group01/Female_01.mdl',
	'models/player/Group01/Female_02.mdl',
	'models/player/Group01/Female_03.mdl',
	'models/player/Group01/Female_04.mdl',
	'models/player/Group01/Female_06.mdl',
	'models/player/group01/male_01.mdl',
	'models/player/Group01/Male_02.mdl',
	'models/player/Group01/male_03.mdl',
	'models/player/Group01/Male_04.mdl',
	'models/player/Group01/Male_05.mdl',
	'models/player/Group01/Male_06.mdl',
	'models/player/Group01/Male_07.mdl',
	'models/player/Group01/Male_08.mdl',
	'models/player/Group01/Male_09.mdl',
	'models/player/Group02/male_02.mdl',
	'models/player/Group02/male_04.mdl',
	'models/player/Group02/male_06.mdl',
	'models/player/Group02/male_08.mdl',
}

local gangsters = {
	'models/player/Group03/Female_01.mdl',
	'models/player/Group03/Female_02.mdl',
	'models/player/Group03/Female_03.mdl',
	'models/player/Group03/Female_04.mdl',
	'models/player/Group03/Male_01.mdl',
	'models/player/Group03/Male_02.mdl',
	'models/player/Group03/Male_03.mdl',
	'models/player/Group03/Male_04.mdl',
	'models/player/Group03/Male_05.mdl',
	'models/player/Group03/Male_06.mdl',
	'models/player/Group03/Male_07.mdl',
	'models/player/Group03/Male_08.mdl',
	'models/player/Group03/Male_09.mdl'
}


TEAM_CITIZEN = rp.addTeam('Гражданин', {
	color = Color(20, 150, 20),
	model = citizens,
	weapons = {},
	description = [[
	Базовый общественный слой. 
	У вас нет предопределенной роли в жизни города.
	]],
	command = 'citizen',
	max = 0,
	salary = 45,
	hasLicense = false,
	candemote = false
})

TEAM_COOK = rp.addTeam('Повар', {
	color = Color(200,95,94),
	model = citizens,
	description = [[
	Обеспечьте город едой и напитками,
	сотрудничая с фермером и закупая товары отдельно.
	Готовьте, используя плиту.
	Используйте фантазию, например, обустройте пиццерию 
	или поставьте фургончик с хот-догами.
	Перед игрой ознакомьтесь с пунктом 6.16. правил FastRP. 
	]],
	weapons = {},
	command = 'cook',
	max = 0,
	category = "Бизнес",
	salary = 45,
	admin = 0,
	candemote = true,
	cook = true
})

TEAM_FERMER = rp.addTeam('Фермер', {
	color = Color(51,66,16),
	model = citizens,
	description = [[
	Закупайте семена, выращивайте продукты.
	Обустройте фермерские угодья, зарабатывайте на продаже еды,
	выставив прилавок или продавая с рук в руки.
	Сотрудничайте с поварами, которым так нужны некоторые ингредиенты.
	]],
	weapons = {},
	command = 'fermer',
	category = "Бизнес",
	max = 0,
	salary = 45,
	admin = 0,
	candemote = false,
	cook = true
})


TEAM_CAZINO = rp.addTeam('Владелец казино', {
	color = Color(150,170,200),
	description = [[ 
		Жеванный крот этого казино.
		Перед игрой ознакомьтесь с пунктом 6.23. правил FastRP.
		]],
	model = citizens,
	weapons = {},
	command = 'cazino',
	max = 3,
	salary = 45,
	jaildemote = true,
	hasLicense = false,
	candemote = true
})

TEAM_ADMIN = rp.addTeam('Администратор', {
	color =  Color(51,128,255),
	catagory = 'Администрация',
	description = [[
	Это Нон-РП профессия.
	Данная профессия для Администрации сервера.
	Данная профессия имеет отличительный скин.
	Если вы хотите быть АФК, то смените профессию на гражданина.
	Перед администрированием ознакомьтесь с правилами FastRP.
	]],
	model = 'models/player/combine_super_soldier.mdl',
	weapons = {'unarrest_baton', 'weapon_keypadchecker', 'weaponchecker', 'moneychecker'},
	command = 'staff',
	max = 0,
	noddis = 1,
	salary = 0,
	candemote = false,
	jaildemote = true,
	hasLicense = true,
	CannotOwnDoors = true,
	PlayerSpawn = function(pl) pl:StripWeapon("weapon_rpfists") end,
	customCheck = function(pl) return pl:HasAccess('a') end, 
	CustomCheckFailMsg = 'JobNeedsAdmin'
})

TEAM_MOD = rp.addTeam('Модератор', {
	color = Color(51, 128, 255),
	catagory = 'Администрация',
	description = [[
	Это Нон-РП профессия.
	Данная профессия для Администрации сервера.
	Данная профессия имеет отличительный скин.
	Если вы хотите быть АФК, то смените профессию на гражданина.
	Перед администрированием ознакомьтесь с правилами FastRP.
	]],
	model = 'models/player/barney.mdl',
	weapons = {'unarrest_baton', 'weapon_keypadchecker', 'weaponchecker', 'moneychecker'},
	command = 'staffmod',
	max = 0,
	salary = 0,
	admin = 0,
	noddis = 1,
	jaildemote = true,
	CannotOwnDoors = true,
	candemote = false,
	mayorCanSetSary = false,
	PlayerSpawn = function(pl) pl:StripWeapon("weapon_rpfists") end,
	customCheck = function(pl) return pl:HasAccess('m') end,
	CustomCheckFailMsg = 'JobNeedsAdmin',
	selldoors = true,
})

--
-- Hobos
--
local spawnHobo = function(pl)
	--pl:SetHunger(25)
end
local hobo_spawns = {
	rp_bangclaw = {Vector(2435, -3402, -280), Vector(2343, -3739, -280), Vector(2520, -3259, -280), Vector(2338, -3327, -280)},
	rp_downtown_sup_b5c = {Vector(-2120, -1521, -196), Vector(-1824, -1254, -196), Vector(-1580, -1514, -196), Vector(-1841, -1786, -196)},
	rp_downtown_tits_v1 = {Vector(1048.583374, 1679.541138, -373.968750), Vector(962.079407, 2009.634277, -373.968750), Vector(938.343689, 2187.462646, -373.968750), Vector(1002.586731, 1475.668945, -373.968750)}
}

TEAM_HOBOKING = rp.addTeam('Глав бомж', {
	color = Color(80, 45, 0),
	catagory = 'Бездомные',
	description = [[
	Вы король бомжей этого города.
	Перед игрой ознакомьтесь с пунктом 6.7. правил FastRP.
	]],
	model = 'models/player/corpse1.mdl',
	GetRelationships = function() return {TEAM_HOBOKING, TEAM_HOBO} end,
	weapons = {'weapon_bugbait', 'weapon_ciga_blat'},
	command = 'hoboking',
	max = 1,
	salary = 0,
	spawns = hobo_spawns,
	hasLicense = false,
	candemote = false,
	jaildemote = true,
	hobo = true,
	CannotOwnDoors = true,
	PlayerSpawn = spawnHobo
})

TEAM_HOBO = rp.addTeam('Бомж', {
	color = Color(80, 45, 0),
	catagory = 'Бездомные',
	description = [[
	Вы бомж, ниже некуда.
	Перед игрой ознакомьтесь с пунктом 6.7. правил FastRP.
	]],
	model = 'models/player/corpse1.mdl',
	GetRelationships = function() return {TEAM_HOBOKING, TEAM_HOBO} end,
	weapons = {'weapon_bugbait'},
	command = 'hobo',
	max = 0,
	salary = 0,
	hasLicense = false,
	spawns = hobo_spawns,
	candemote = false,
	hobo = true,
	CannotOwnDoors = true,
	PlayerSpawn = spawnHobo
})

local police_spawns = {
	rp_downtown_tits_v1 = {Vector(-1895.916870, 270.159485, -110.924683), Vector(-1944.450195, 206.960419, -111.098419)},
	rp_bangclaw = {Vector(4300, -599, 72),Vector(4286, -775, 72),Vector(4277, -994, 72)}
}

TEAM_MAYOR = rp.addTeam('Глава города', {
	catagory = 'Правопорядок',
	color = Color(240, 0, 0, 255),
	description = [[
	Вы управляете данным городом. Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.21. правил FastRP.
	Команды:
	/lottery <Количество>
	/wanted <Имя>
	/unwanted <Имя>
	/lockdown
	/addlaw <Строка>
	/removelaw <Строка>
	]],
	model = 'models/player/breen.mdl',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_POLICE, TEAM_CHIEF, TEAM_SWAT, TEAM_SWATLEADER, TEAM_FBR} end,
	weapons = {},
	spawns = {
		rp_downtown_sup_b5c = {Vector(-1826, -526, -12), Vector(-1811, -223, -12)},
		rp_downtown_tits_v1 = {Vector(-1715, 1028, 121)},
		rp_bangclaw = {Vector(614, 2398, 144)}
	},
	command = 'mayor',
	max = 1,
	salary = 1000,
	vote = true,
	candemote = false,
	jaildemote = true,
	hasLicense = true,
	police = true,
	mayor = true,
	CannotOwnDoors = true,
})

TEAM_POLICE = rp.addTeam('Полиция', {
	catagory = 'Правопорядок',
	color = Color(60,80,255),
	description = [[
	Вы следите за порядком в городе
	и за тем, чтобы соблюдались законы Главы Города.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.19. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	model = {'models/player/portal/russian_police3.mdl', 'models/player/portal/russian_police2.mdl', 'models/player/portal/russian_police1.mdl', 'models/player/portal/russian_police4.mdl'},
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_POLICE, TEAM_CHIEF} end,
	weapons = {'weapon_taser', 'arrest_baton', 'm9k_usp', 'stun_baton', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'police',
	max = 8,
	playtime = 7200,
	salary = 50,
	candemote = true,
	hasLicense = true,
	police = true,
	CannotOwnDoors = true,
})

TEAM_CHIEF = rp.addTeam('Начальник Полиции', {
	catagory = 'Правопорядок',
	color = Color(60,80,255),
	description = [[
	Отдавайте приказы сотрудникам полиции.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.18. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	model = 'models/player/portal/russian_police1_armor.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_POLICE, TEAM_CHIEF} end,
	weapons = {'weapon_taser', 'arrest_baton', 'unarrest_baton', 'swb_357', 'weapon_radio', 'm9k_ithacam37', 'stun_baton', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'chief',
	max = 1,
	playtime = 20800,
	salary = 500,
	candemote = true,
	hasLicense = true,
	police = true,
	jaildemote = true,
	PoliceChief = true,
	CannotOwnDoors = true,
	NeedChange = TEAM_POLICE,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(200) end
})


TEAM_FBR = rp.addTeam('Агент FBI', {
	catagory = 'Правопорядок',
	color = Color(98,98,155),
	description = [[
	Вы Федеральное бюро расследований. 
	Вы имеете полномочия расследовать нарушения 
	федерального законодательства города и обеспечивать 
	безопасность государства, страны, нации и главы города.
    Имеет встроенную маскировку.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.17. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
    model = {'models/player/fbi/fbi_01.mdl', 'models/player/fbi/fbi_02.mdl', 'models/player/fbi/fbi_02.mdl', 'models/player/fbi/fbi_02.mdl'},
	--model = 'models/player/swat.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR} end,
	weapons = {'weapon_taser', 'arrest_baton', 'unarrest_baton','weapon_shield', 'm9k_usp', 'm9k_mp7', 'stun_baton', 'door_ram', 'handcuffs', 'weapon_radio', 'weaponchecker'},
	spawns = police_spawns,
	command = 'fbr',
	max = 5,
	vip = true,
	candisguise = true,
	salary = 150,
	candemote = true,
	hasLicense = true,
	police = true,
	PoliceChief = true,
	CannotOwnDoors = true
})

TEAM_SWATMED = rp.addTeam('Спецназ Медик', {
	catagory = 'Правопорядок',
	color = Color(28, 173, 168),
	model = 'models/player/swat.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER} end,
	description = [[
	Задержание опасных преступников и разыскиваемых.
	Если таких нет, вы должны патрулировать.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.20. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	weapons = {'weapon_taser', 'm9k_colt1911', 'weapon_shield', 'm9k_kac_pdw', 'arrest_baton', 'stun_baton', 'med_kit', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'swatmed',
	category = "Правопорядок",
	max = 5,
	salary = 100,
	admin = 0,
	candemote = true,
	hasLicense = true,
	CannotOwnDoors = true,
	police = true,
	canHavy = true,
	selldoors = true,
	playtime = 20800,
	medic = true,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(200) end
})

TEAM_SWATSUP = rp.addTeam('Спецназ Поддержка', {
	catagory = 'Правопорядок',
	color = Color(28, 173, 168),
	model = 'models/player/swat.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER} end,
	description = [[
	Задержание опасных преступников и разыскиваемых.
	Если таких нет, вы должны патрулировать.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.20. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	weapons = {'weapon_taser', 'm9k_deagle', 'weapon_shield', 'm9k_ares_shrike', 'arrest_baton', 'weapon_shield', 'stun_baton', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'swatsup',
	category = "VIP+",
	max = 5,
	salary = 100,
	admin = 0,
	candemote = true,
	hasLicense = true,
	CannotOwnDoors = true,
	police = true,
	vip = true,
	canHavy = true,
	selldoors = true,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(700) end
})

TEAM_SWATSNIP = rp.addTeam('Спецназ Снайпер', {
	catagory = 'Правопорядок',
	color = Color(28, 173, 168),
	model = 'models/player/swat.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER} end,
	description = [[
	Задержание опасных преступников и разыскиваемых.
	Если таких нет, вы должны патрулировать.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.20. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	weapons = {'weapon_taser','handcuffs','m9k_usp', 'weapon_shield', 'm9k_m24', 'arrest_baton', 'stun_baton', 'door_ram', 'weaponchecker'},
	spawns = police_spawns,
	command = 'swatsnip',
	category = "Правопорядок",
	max = 5,
	salary = 100,
	admin = 0,
	candemote = true,
	hasLicense = true,
	police = true,
	CannotOwnDoors = true,
	playtime = 20800,
	vip = false,
	canHavy = true,
	selldoors = true,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(200) end
})


TEAM_SWAT = rp.addTeam('Спецназ', {
	catagory = 'Правопорядок',
	color = Color(28, 173, 168),
	description = [[
	Задержание опасных преступников и разыскиваемых.
	Если таких нет, вы должны патрулировать.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.20. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	model = 'models/player/swat.mdl',
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER} end,
	weapons = {'weapon_taser', 'm9k_colt1911', 'm9k_m4a1', 'weapon_shield', 'arrest_baton', 'stun_baton', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'swat',
	max = 5,
	playtime = 20800,
	salary = 80,
	candemote = true,
	hasLicense = true,
	police = true,
	CannotOwnDoors = true,
	NeedChange = TEAM_POLICE,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(200) end
})

TEAM_SWATLEADER = rp.addTeam('Командир Спецназа', {
	catagory = 'Правопорядок',
	color = Color(28, 173, 168),
	description = [[
	Задержание опасных преступников и разыскиваемых.
	Если таких нет, вы должны патрулировать.
	Является гос. служащим.
	Перед игрой ознакомьтесь с пунктами 6.2. и 6.20. правил FastRP.
	Команды:
	/warrant <Имя>
	/wanted <Имя>
	/unwanted <Имя>
	]],
	model = {
	    'models/player/riot.mdl',
		'models/player/gasmask.mdl',
		'models/player/swat.mdl',
		'models/player/urban.mdl',
	},
	CanRaid = 'С действующим ордером',
	GetRelationships = function() return {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER} end,
	weapons = {'weapon_taser', 'm9k_coltpython', 'weapon_radio', 'm9k_browningauto5', 'm9k_l85', 'weapon_shield', 'm9k_contender', 'arrest_baton', 'unarrest_baton', 'stun_baton', 'door_ram', 'handcuffs', 'weaponchecker'},
	spawns = police_spawns,
	command = 'swatleader',
	max = 1,
	playtime = 20800,
	salary = 100,
	candemote = true,
	jaildemote = true,
	hasLicense = true,
	police = true,
	vip = true,
	PoliceChief = true,
	NeedChange = {TEAM_MAYOR, TEAM_SWAT, TEAM_SWATLEADER},
	CannotOwnDoors = true,
	PlayerSpawn = function(pl) pl:SetArmor(100) pl:GiveAmmos(200) end
})

TEAM_MOBBOSS = rp.addTeam('Глава Мафии', {
	catagory = 'Криминал',
	color = Color(70,70,70),
	description = [[
	Вы преступник этого города.
	Вы можете обьявить войну 
	(с разрешения наборного администратора через @).
	При начале военных действий
	вы становитесь лидером преступного мира,
	после смерти которого война оканчивается.
	Перед игрой ознакомьтесь с пунктом 6.1. правил FastRP.
	]],
	model = 'models/player/gman_high.mdl',
	CanRaid = true,
	CanMug = true,
	CanHostage = true,
	jaildemote = true,
	GetRelationships = function() return {TEAM_MOBBOSS, TEAM_GANGSTERVIP, TEAM_GANGSTER} end,
	weapons = {'moneychecker'},
	command = 'nmobboss',
	max = 1,
	salary = 30,
	candemote = false,
	canrobbery = true
})

TEAM_RADIO = rp.addTeam('Радиоведущий', {
	color = Color(20, 150, 70),
	model = {'models/player/hostage/hostage_03.mdl'},
	description = [[
    Мирная профессия, которая 
	должна освещать события в городе.
	Команда для вещения: /radiobrodact <текст>
	]],
	weapons = {},
	command = 'radio',
	max = 1,
	salary = 80,
	admin = 0,
	jaildemote = true,
	candemote = true,
})

TEAM_GANGSTER = rp.addTeam('Мафия', {
	catagory = 'Криминал',
	description = [[
	Вы преступник этого города.
	Перед игрой ознакомьтесь с пунктом 6.1. правил FastRP.
	]],
	color = Color(70,70,70),
	model = gangsters,
	CanRaid = true,
	CanMug = true,
	CanHostage = true,
	GetRelationships = function() return {TEAM_MOBBOSS, TEAM_GANGSTERVIP, TEAM_GANGSTER} end,
	weapons = {'moneychecker'},
	command = 'gangster',
	max = 15,
	salary = 0,
	candemote = true,
	canrobbery = true
})

TEAM_GANGSTERVIP = rp.addTeam('Мафия', {
	catagory = 'Криминал',
	color = Color(70,70,70),
	description = [[
	Вы преступник этого города.
	Перед игрой ознакомьтесь с пунктом 6.1. правил FastRP.
	]],
	model = gangsters,
	CanRaid = true,
	CanMug = true,
	CanHostage = true,
	GetRelationships = function() return {TEAM_MOBBOSS, TEAM_GANGSTER, TEAM_GANGSTERVIP} end,
	weapons = {'m9k_tec9', 'moneychecker'},
	command = 'vipgangster',
	max = 10,
	vip = true,
	salary = 0,
	candemote = false,
	canrobbery = true,
	PlayerSpawn = function(pl) pl:SetArmor(50) pl:GiveAmmos(200) end
})


TEAM_THIEF = rp.addTeam('Взломщик', {
	catagory = 'Рейдеры',
	color = Color(153, 51, 255, 255),
	model = 'models/player/guerilla.mdl',
	description = [[
	Вы домушник, который проникает в дома.
	Перед игрой ознакомьтесь с пунктом 6.4. правил FastRP.
	]],
	model = 'models/player/guerilla.mdl',
	CanRaid = true,
	weapons = {'lockpick', 'keypad_cracker'},
	command = 'thief',
	max = 4,
	salary = 0,
	candemote = true
})

TEAM_THIEFPRO = rp.addTeam('Взломщик', {
	catagory = 'Рейдеры',
	color = Color(155, 30, 30),
	description = [[
	Вы профессиональный домушник, который проникает в дома.
	Перед игрой ознакомьтесь с пунктом 6.4. правил FastRP.
	]],
	model = 'models/player/phoenix.mdl',
	CanRaid = true,
	weapons = {'lockpick','keypad_cracker'},
	command = 'thiefpro',
	vip = true,
	keypadcracktime = 0.4,
	lockpicktime = 0.45,
	max = 4,
	salary = 0,
	candemote = false
})

TEAM_DJ = rp.addTeam('DJ', {
	color = Color(20, 150, 20),
	model = 'models/player/alyx.mdl',
	description = [[
	Добавьте музыку в этот город.
	Перед игрой ознакомьтесь с пунктом 6.15. правил FastRP.
	]],
	weapons = {},
	command = 'dj',
	max = 4,
	salary = 0,
	admin = 0,
	hasLicense = false,
	candemote = true
})
if (game.GetMap() == "rp_downtown_tits_v1") then 
TEAM_VJ = rp.addTeam('Киномеханик', {
	color = Color(20, 150, 20),
	model = 'models/player/alyx.mdl',
	description = [[
	Делитесь с горожанами новыми видеороликами.
	Перед игрой ознакомьтесь с пунктом 6.15. правил FastRP.
	]],
	weapons = {},
	command = 'vj',
	max = 1,
	salary = 50,
	admin = 0,
	hasLicense = false,
	candemote = false,
	vip = true,
		spawns = {
		rp_downtown_tits_v1 = {Vector(-1812, 1140, -196)}
	}
})
end


TEAM_GUN = rp.addTeam('Продавец оружия', {
	catagory = 'Торговцы',
	description = [[
	Постройте магазин и продавайте оружие.
	Перед игрой ознакомьтесь с пунктом 6.6. правил FastRP.
	]],
	color = Color(255, 140, 0),
	model = 'models/player/monk.mdl',
	weapons = {},
	command = 'gundealer',
	max = 3,
	salary = 45,
	candemote = true,
	hasLicense = false,
	playtime = 3600,
})


TEAM_GUN1 = rp.addTeam('Контрабандист', {
	catagory = 'Торговцы',
	description = [[
	Постройте подпольную лавку и продавайте нелегальное оружие.
	Перед игрой ознакомьтесь с пунктом 6.6. правил FastRP.
	]],
    color = Color(255, 140, 0),
    model = 'models/player/monk.mdl',
    weapons = {'m9k_model3russian'},
    command = 'kontrobandist',
    max = 3,
    salary = 45,
    admin = 0,
    vip = true,
    candemote = true,
    hasLicense = false
})


TEAM_BMIDEALER = rp.addTeam('Нелегальный торговец', {
	catagory = 'Торговцы',
	description = [[
	Постройте подпольную лавку и продавайте нелегальные предметы.
	Перед игрой ознакомьтесь с пунктом 6.6. правил FastRP.
	Команда для изменения цены на раздачике брони: /price <от 1 до 5>
	]],
	color = Color(0, 51, 51),
	model = 'models/player/leet.mdl',
	weapons = {},
	command = 'blackmarketdealer',
	max = 3,
	bmidealer = true,
	salary = 55,
	candemote = true
})

TEAM_BARTENDER = rp.addTeam('Бармен', {
	catagory = 'Торговцы',
	description = [[
	Откройте бар и продавайте алкоголь.
	]],
	color = Color(153, 102, 51),
	model = 'models/player/eli.mdl',
	weapons = {},
	command = 'bartender',
	max = 8,
	salary = 111,
	candemote = true
})



TEAM_HITMAN = rp.addTeam('Наемный убийца', {
	color =  Color(150, 80, 80),
	description = [[
	Выполняйте заказы на убийство.
	Перед игрой ознакомьтесь с пунктом 6.3. правил FastRP.
	]],
	model = 'models/player/arctic.mdl',
	weapons = {},
	catagory = 'Криминал',
	command = 'hitman',
	max = 3,
	candisguise = true,
	salary = 0,
	candemote = true,
	hitman = true
})

TEAM_VIPHITMAN = rp.addTeam('Наемный убийца', {
	color =  Color(150, 80, 80),
	description = [[
	Выполняйте заказы на убийство.
	Перед игрой ознакомьтесь с пунктом 6.3. правил FastRP.
	]],
	model = 'models/player/arctic.mdl',
	weapons = {'swb_tmp', 'csgo_karambit_crimsonwebs'},
	command = 'viphitman',
	max = 3,
	catagory = 'Криминал',
	salary = 0,
	candisguise = true,
	candemote = true,
	vip = true,
	hitman = true
})

TEAM_SECURITY = rp.addTeam('Охранник', {
	color = Color(100, 175, 145, 255),
	description = [[
	Берите плату за оказание охранных услуг.
	Перед игрой ознакомьтесь с пунктом 6.8. правил FastRP.
	]],
	model = 'models/player/odessa.mdl',
	weapons = {'stun_baton'},
	command = 'security',
	max = 0,
	salary = 47,
	candemote = true,
	hirable = true,
	hirePrice = 3000,
})

TEAM_SECURITYV = rp.addTeam('Охранник', {
	color = Color(100, 175, 145, 255),
	model = 'models/player/odessa.mdl',
	description = [[
	Берите плату за оказание охранных услуг.
	Перед игрой ознакомьтесь с пунктом 6.8. правил FastRP.
	]],
	weapons = {'stun_baton', 'weapon_taser'},
	command = 'rentacopv',
	max = 4,
	salary = 47,
	hirable = true,
	canHavy = true,
	hirePrice = 5000,
	vip = true,
	admin = 0,
	candemote = false
})

TEAM_DRUGMAKER = rp.addTeam('Гровер', {
	color = Color(107, 142, 35, 255),
	model = {'models/player/group01/Male_03.mdl', 'models/player/Group01/Male_04.mdl'},
	description = [[
    Любитель ботаники и мира во всём мире.
	Изготовленные наркотики можно продать барыге-NPC.
	Перед игрой ознакомьтесь с пунктом 6.14. правил FastRP.
	]],
	weapons = {'sent_tablet'},
	command = 'drugmaker',
	max = 4,
	salary = 50,
	admin = 0,
	candemote = true,
	mayorCanSetSaly = false
})

TEAM_MATHMAKER = rp.addTeam('Варщик мета', {
	color = Color(107, 142, 35, 255),
	model = citizens,
	description = [[
	Почуствуйте себя Хайзенбергом.
	Изготовленные наркотики можно продать скупщику мета-NPC.
	Перед игрой ознакомьтесь с пунктом 6.14. правил FastRP.
	]],
	weapons = {},
	command = 'mathmaker',
	max = 4,
	salary = 0,
	admin = 0,
	candemote = true,
	mayorCanSetSaly = false
})

TEAM_MATHMAKERVIP = rp.addTeam('Варщик мета', {
	color = Color(107, 142, 35, 255),
	model = citizens,
	description = [[
	Почуствуйте себя Хайзенбергом.
	Изготовленные наркотики можно продать скупщику мета-NPC.
	Перед игрой ознакомьтесь с пунктом 6.14. правил FastRP.
	]],
	weapons = {'m9k_uzi'},
	command = 'mathmakervip',
	max = 4,
	salary = 50,
	vip = true,
	admin = 0,
	candemote = true,
	mayorCanSetSaly = false
})

TEAM_BANK = rp.addTeam('Банкир', {
	color = Color(79, 121, 66),
	description = [[
	Постройте банк и легально храните манипринтеры.
	Перед игрой ознакомьтесь с пунктом 6.11. правил FastRP.
	]],
	model = {'models/player/magnusson.mdl'},
	weapons = {},
	command = 'banker',
	max = 0,
	salary = 45,
	candemote = true,
})

TEAM_DOCTOR = rp.addTeam('Врач', {
    catagory = 'Торговцы',
	color = Color(47, 79, 79),
	description = [[
	Следите за здоровьем горожан.
	Перед игрой ознакомьтесь с пунктом 6.9. правил FastRP.
	Команда для изменения цены на раздачике ХП: /price <от 1 до 5>
	]],
	model = {'models/player/Group03m/male_01.mdl', 'models/player/Group03m/male_02.mdl', 'models/player/Group03m/male_03.mdl', 'models/player/Group03m/male_04.mdl', 'models/player/Group03m/male_05.mdl', 'models/player/Group03m/male_06.mdl', 'models/player/Group03m/male_07.mdl', 'models/player/Group03m/male_08.mdl', 'models/player/Group03m/male_09.mdl', 'models/player/Group03m/female_01.mdl', 'models/player/Group03m/female_02.mdl', 'models/player/Group03m/female_03.mdl', 'models/player/Group03m/female_04.mdl', 'models/player/Group03m/female_05.mdl', 'models/player/Group03m/female_06.mdl'},
	weapons = {'med_kit'},
	command = 'medic',
	max = 0,
	salary = 85,
	candemote = true,
	hasLicense = false,
	medic = true
})

TEAM_FREERUNNER = rp.addTeam('Трейсер', {
	color= Color(47,63,95),
	description = [[
	Паркур, паркур —
	новое движение,
	путь самовыражения,
	молодежное теченье,
	достойно уважения!
	Перед игрой ознакомьтесь с пунктом 6.22. правил FastRP.
	]],
	model = 'models/player/p2_chell.mdl',
	weapons = {'climb_swep'},
	command = 'freerunner',
	max = 0,
	salary = 0,
	candemote = false
})

TEAM_BISNES = rp.addTeam('Бизнесмен', {
	color = Color(47,63,118),
	description = [[
	Организуйте свой бизнес.
	Перед игрой ознакомьтесь с пунктом 6.10. правил FastRP.
	]],
	model = {'models/player/magnusson.mdl'},
	weapons = {},
	command = 'bisnes',
	max = 0,
	salary = 0,
	hasLicense = false
})

TEAM_KAR = rp.addTeam('Карманник', {
	color = Color(100, 100, 20),
	model = citizens,
	description = [[
	Незаметно крадите деньги у людей.
	Перед игрой ознакомьтесь с пунктом 6.13. правил FastRP.
	]],
	weapons = {'gmod_robwepmar'},
	command = 'kar',
	max = 5,
	salary = 0,
	admin = 0,
	candemote = false
})

TEAM_VIPMANYAK = rp.addTeam('Маньяк', {
	color = Color(200, 70, 200),
	model = citizens,
	description = [[
	Совершайте насилие ради насилия.
	Перед игрой ознакомьтесь с пунктом 6.12. правил FastRP.
	]],
	weapons = {'csgo_m9'},
	command = 'manyakvip',
	max = 3,
	salary = 500,
	admin = 0,
	candemote = false,
	candisguise = true,
    vip = true,
	PlayerSpawn = function(pl) pl:SetRunSpeed(300) end
})

 	TEAM_WHORE = rp.addTeam('Проститутка', {
		color = Color(220, 75, 255, 255),
		description = [[
	Удовлетворяйте желания пошлых.
	Команда: /sex
	]],
		model = 'models/player/alyx.mdl',
		GetRelationships = function() return {TEAM_PIMP, TEAM_WHORE} end,
		weapons = {},
		command = 'Prostitute',
		max = 4,
		salary = 0,
		candemote = true,
		Hoe = true
	})


	TEAM_PIMP = rp.addTeam('Сутенер', {
		color = Color(175, 0, 200, 255),
		description = [[
	Вы владелец всех проституток города.
	]],
		model = 'models/player/group01/male_01.mdl',
		GetRelationships = function() return {TEAM_PIMP, TEAM_WHORE} end,
		weapons = {'stun_baton'},
		command = 'pimp',
		max = 1,
		salary = 500,
		jaildemote = true,
		candemote = true,
		vip = true,
		Pimp = true
	})

local banned_spawns = {
	rp_danktown_gmrp = {
		Vector(619, -2083, -1207),
		Vector(565, -1622, -1207),
		Vector(566, -1179, -1207),
	},
	rp_downtown_tits_v1 = {
		Vector(-892, 24, 12288),
		Vector(-888, 225, 12288),
		Vector(-631, 204, 12288),
	},
	rp_bangclaw = {
		Vector(1451, -4445, 136),
		Vector(1258, -4437, 136),
		Vector(1029, -4438, 136),
	},
}

TEAM_BANNED = rp.addTeam('Забанен', {
	color = Color(255,0,0),
	description = [[
	Вам БАН!
	]],
	model = 'models/player/charple.mdl',
	weapons = {},
	spawns = banned_spawns,
	command = 'banned124',
	max = 0,
	salary = 0,
	hasLicense = false,
	candemote = false,
	customCheck = function(pl) return pl:IsBanned() end,  
	CustomCheckFailMsg = 'JobNeedsBanned'
})





rp.AddDoorGroup('Полицейский участок', TEAM_MAYOR, TEAM_POLICE, TEAM_CHIEF, TEAM_SWAT, TEAM_SWATLEADER, TEAM_SWATMED, TEAM_SWATSUP, TEAM_SWATSNIP, TEAM_FBR)
rp.AddDoorGroup('Мэрия', TEAM_MAYOR, TEAM_CHIEF, TEAM_SWATLEADER, TEAM_FBR)

rp.addGroupChat(TEAM_MOBBOSS, TEAM_GANGSTER, TEAM_GANGSTERVIP)
rp.addGroupChat(TEAM_MAYOR, TEAM_MAYOR, TEAM_POLICE, TEAM_CHIEF, TEAM_SWAT, TEAM_SWATLEADER, TEAM_SWATMED, TEAM_SWATSUP, TEAM_SWATSNIP, TEAM_FBR)
rp.addGroupChat(TEAM_HOBOKING, TEAM_HOBO) 

rp.DefaultTeam = TEAM_CITIZEN
