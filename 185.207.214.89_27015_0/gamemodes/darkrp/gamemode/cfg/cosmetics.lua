-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/cosmetics.lua
--[[
gamemodes/rp_base/gamemode/cfg/cosmetics.lua
--]]
/*
-- THIS IS AN EXAMPLE OK

rp.hats.Add {
	name = 'NAME', -- ur retarded if u dont know what this 1 is, make sure the name is unique, shit will break if its not
	price = 2500000, -- ur retarded if u dont know what this 1 is
	model = 'models/player/items/scout/scout_hair.mdl', -- leave this 1 alone
	skin = 0, -- leave this 1 alone

	-- these are all optional, dont add them if u dont need them. If you do need them and there's multiple skins for one model you can paste them for all skins of that model
	offpos = Vector(0, 0, 0), -- if the pos is off (X, Y, Z)
	offang = Angle(0, 0, 0), -- if the angle is off (PITCH, YAW, ROLL)
	scale = 1.0, -- model scale, can be more or less than 1
	infooffset = 0, -- how far your player info is offset, this isnt usually needed
}

*/

-- rp.hats.Categories = {
	-- ['Purchased'] = 1,
	-- ['Head Warmers'] = 2,
	-- ['Trucker Hats'] = 3,
	-- ['Oddities'] = 4,
	-- ['Ball Caps'] = 5,
	-- ['Scarves'] = 6,
	-- ['Slight Flex'] = 7,
	-- [''I See Your Point'] = 8,
	-- ['Dose Cancer Cancellation'] = 9,
	-- ['Hipster Phase'] = 10,
	-- ['Smitty Werbenjagermanjensen\'s Collection'] = 11,
	-- ['Ugly Solutions'] = 12,
	-- ['Обертывающие Решеня'] = 13,
	-- ['Skull And Bones'] = 14,
	-- ['Маски'] = 15,
	-- ['$ Rich People Attire $'] = 16,
	-- ['Hotline Danktown'] = 17,
	-- ['Hats You Can\'t Afford'] = 18
-- }

rp.hats.Categories = {
	['Купленные'] = 1,
	['Кепки'] = 2,
	['Бейсболки'] = 3,
	['Шарфы'] = 4,
	['Небольшой изгиб'] = 5,
	['Я вижу вашу точку зрения!'] = 6,
	['Отмена рака дозы'] = 7,
	['Фаза Хипстера'] = 8,
	['Коллекция Смитти ВербенДжигерДженсона'] = 9,
	['Гадкие Решения'] = 10,
	['Обертывающие Решеня'] = 11,
	['Череп и Кости'] = 12,
	['Маски'] = 13,
	['Горячая линия'] = 14,
	['$ Одежда богатых людей $'] = 15,
	['Рюкзаки'] = 16
	-- ['Шапки, которые ты не можешь себе позволить'] = 16
}

local APPAREL_HATS, APPAREL_MASKS, APPAREL_GLASSES, APPAREL_SCARVES = 1, 2, 3, 4

-- GTA

rp.hats.Add {
	name 	 = 'Черный ранец',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_1.mdl',
	skin 	 = 0,
	offpos = Vector(3.514, -0.024, -1.17),
	offang = Angle(0.663, 5.042, -175.674),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(0.977, 1, 1.086),
	scale = 0.937,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Военный ранец',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_1.mdl',
	skin 	 = 1,
	offpos = Vector(3.514, -0.024, -1.17),
	offang = Angle(0.663, 5.042, -175.674),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(0.977, 1, 1.086),
	scale = 0.937,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Стильный рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_2.mdl',
	skin 	 = 0,
	offpos = Vector(4.261, 0.027, -1.131),
	offang = Angle(178.168, 1.859, 6.825),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.717, 1.085),
	scale = 1.035,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Модный рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_2.mdl',
	skin 	 = 1,
	offpos = Vector(4.261, 0.027, -1.131),
	offang = Angle(178.168, 1.859, 6.825),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.717, 1.085),
	scale = 1.035,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Школьный рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_2.mdl',
	skin 	 = 2,
	offpos = Vector(4.261, 0.027, -1.131),
	offang = Angle(178.168, 1.859, 6.825),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.717, 1.085),
	scale = 1.035,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Походный рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_3.mdl',
	skin 	 = 0,
	offpos = Vector(3.461, -0.072, -1.929),
	offang = Angle(2.344, 1.443, -177.352),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.679, 1.021),
	scale = 1.124,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Горный рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_3.mdl',
	skin 	 = 1,
	offpos = Vector(3.461, -0.072, -1.929),
	offang = Angle(2.344, 1.443, -177.352),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.679, 1.021),
	scale = 1.124,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Альпинистский рюкзак',
	category = 'Рюкзаки',
	type = APPAREL_SCARVES,
	price 	 = 595,
	model	 = 'models/modified/backpack_3.mdl',
	skin 	 = 2,
	offpos = Vector(3.461, -0.072, -1.929),
	offang = Angle(2.344, 1.443, -177.352),
	bone = "ValveBiped.Bip01_Spine2",
	shape = Vector(1, 0.679, 1.021),
	scale = 1.124,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Свирепый Кадьяк',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/bear.mdl',
	skin 	 = 0,
	offpos = Vector(0, 0, 2),
	offang = Angle(2, 0, 0),
	scale = 1.0,
	infooffset = 10
}

/*
rp.hats.Add {
	name 	 = 'models/sal/buffalo.mdl #0',
	category = 'Realism',
	price 	 = 10,
	model	 = 'models/sal/buffalo.mdl',
	skin 	 = 0,
	infooffset = 10
}
*/

rp.hats.Add {
	name 	 = 'Кот Котенок',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/cat.mdl',
	skin 	 = 0,
	offpos = Vector(-0.181, 0.118, 2.117),
	offang = Angle(0, 0, 0),
	scale = 1.104,
	shape = Vector(1.045, 1.035, 1.018),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Хитрый Лис',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/fox.mdl',
	skin 	 = 0,
	offpos = Vector(0.364, 0.132, 1.16),
	offang = Angle(2, 0, 0),
	scale = 1,
	shape = Vector(1.151, 1.031, 1.091),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пряничный Человечек',
	category = '$ Одежда богатых людей $',
	type = APPAREL_MASKS,
	price 	 = 45000001,
	model	 = 'models/sal/gingerbread.mdl',
	skin 	 = 0,
	offpos = Vector(0.5, 0, 2),
	offang = Angle(0, 6, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Свободный Орел',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/hawk_1.mdl',
	skin 	 = 0,
	offpos = Vector(-0.782, 0.097, -1.152),
	offang = Angle(0, 0, 0),
	scale = 1.057,
	shape = Vector(1.18, 1.08, 1.045),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темный Орел',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/hawk_2.mdl',
	skin 	 = 0,
	offpos = Vector(0.347, 0.09, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.13, 1.05, 1.105),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Мистер Сова',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/owl.mdl',
	skin 	 = 0,
	offpos = Vector(-0.681, 0.06, -0.169),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.18, 1.09, 1.15),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Интелегентный пингвин',
	category = '$ Одежда богатых людей $',
	type = APPAREL_MASKS,
	price 	 = 99999999,
	model	 = 'models/sal/penguin.mdl',
	skin 	 = 0,
	offpos = Vector(1, -0.5, 1),
	offang = Angle(2, 15, 0),
	scale = 1.05,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Поросенок',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/pig.mdl',
	skin 	 = 0,
	offpos = Vector(0.569, -0.005, 1.152),
	offang = Angle(4, 0, 0),
	scale = 1,
	shape = Vector(1.172, 1.034, 1.086),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Кровавый Поросенок',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/pig.mdl',
	skin 	 = 1,
	offpos = Vector(0.569, -0.005, 1.152),
	offang = Angle(4, 0, 0),
	scale = 1,
	shape = Vector(1.172, 1.034, 1.086),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Злой Волк',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/wolf.mdl',
	skin 	 = 0,
	offpos = Vector(0, 0, 1),
	offang = Angle(4, 0, 0),
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #1!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 0,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #2!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 1,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #3!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 2,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #4!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 3,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #5!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 4,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Он был #6!',
	category = 'Коллекция Смитти ВербенДжигерДженсона',
	price 	 = 22500000,
	model	 = 'models/sal/acc/fix/beerhat.mdl',
	skin 	 = 5,
	offpos = Vector(0, -0.3, 3.5),
	offang = Angle(2, 5, 0),
	scale = 1.0,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Синие Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 0,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Дикое Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 1,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Дикое Лицо Милосердия 2',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 2,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Дикое Лицо Милосердия 3',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 3,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Дикое Лицо Милосердия 4',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 4,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Королевское Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 5,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Мертвое Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 6,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Мертвое Лицо Милосердия 2',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 7,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Огненное Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 8,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Огненное Лицо Милосердия 2',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 9,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Огненное Лицо Милосердия 3',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 10,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темное Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 11,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Кожаное Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 12,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Кожаное Лицо Милосердия 2',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 13,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Хоккейное Лицо Милосердия',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/sal/acc/fix/mask_2.mdl',
	skin 	 = 14,
	offpos = Vector(0.195, 0.06, 2.023),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Лицо Гибели',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 0,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Зеленая Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 1,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Огненная Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 2,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Зеленая Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 3,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темная Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 4,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Точная Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 5,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 6,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Электрическая Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 7,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Деревянная Погибель',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 3500000,
	model	 = 'models/sal/acc/fix/mask_4.mdl',
	skin 	 = 8,
	offpos = Vector(0.214, 0.06, 1.609),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.065, 0.96, 0.94),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белый Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 0,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серый Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 1,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черный Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 2,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темно-Синий Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 3,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красный Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 4,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Зеленый Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 5,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Розовый Шарф',
	category = 'Шарфы',
	type 	 = APPAREL_SCARVES,
	price 	 = 100000,
	model	 = 'models/sal/acc/fix/scarf01.mdl',
	skin 	 = 6,
	offpos = Vector(2.766, 0.056, -25.204),
	offang = Angle(2.04, 39.03, 6.414),
	bone = "ValveBiped.Bip01_Neck1",
	scale = 1.1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет Up-n-Atom',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 0,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет Улыбок',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 1,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Грустный пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 2,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Веселый пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 3,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Погладь кота\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 4,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Пасть\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 5,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Застенчивый пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 6,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет Burger Shot',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 7,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"КМП\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 8,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Дьявольский пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 9,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Полицейский пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 10,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Монстр\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 11,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Разъяренный пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 12,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Зиг-Заг\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 13,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Череп\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 14,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Песик\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 15,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Розовый пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 16,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"НЛО\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 17,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"На помощь\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 18,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет-головоломка',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 19,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"Фак Ю\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 20,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Элегантный пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 21,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет с наклейками',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 22,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет Красота',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 23,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Романтичный пакет',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 24,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Пакет \"В отключке\"',
	category = 'Гадкие Решения',
	type = APPAREL_MASKS,
	price 	 = 2500000,
	model	 = 'models/sal/halloween/bag.mdl',
	skin 	 = 25,
	offpos = Vector(0, 0, 2.36),
	offang = Angle(0, 0, 0),
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бежевый клюв',
	category = 'Я вижу вашу точку зрения!',
	type = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/sal/halloween/doctor.mdl',
	skin 	 = 0,
	offpos = Vector(-2.127, -0.227, 0.127),
	offang = Angle(0, 16.077, 0),
	scale = 1,
	shape = Vector(1.31, 1.16, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белый клюв',
	category = 'Я вижу вашу точку зрения!',
	type = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/sal/halloween/doctor.mdl',
	skin 	 = 1,
	offpos = Vector(-2.127, -0.227, 0.127),
	offang = Angle(0, 16.077, 0),
	scale = 1,
	shape = Vector(1.31, 1.16, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маскарадный клюв',
	category = 'Я вижу вашу точку зрения!',
	type = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/sal/halloween/doctor.mdl',
	skin 	 = 2,
	offpos = Vector(-2.127, -0.227, 0.127),
	offang = Angle(0, 16.077, 0),
	scale = 1,
	shape = Vector(1.31, 1.16, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Полицейская лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap1.mdl',
	skin 	 = 0,
	offpos = Vector(0.416, 0.142, 1.202),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.1, 1.055, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Лента с черными стрелками',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap1.mdl',
	skin 	 = 1,
	offpos = Vector(0.416, 0.142, 1.202),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.1, 1.055, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Лента \'Опасная Зона\'',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap1.mdl',
	skin 	 = 2,
	offpos = Vector(0.416, 0.142, 1.202),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.1, 1.055, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красно-белая лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap1.mdl',
	skin 	 = 3,
	offpos = Vector(0.416, 0.142, 1.202),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.1, 1.055, 1.015),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap2.mdl',
	skin 	 = 0,
	offpos = Vector(0.952, 0.115, 1.344),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.055, 1.035, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap2.mdl',
	skin 	 = 1,
	offpos = Vector(0.952, 0.115, 1.344),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.055, 1.035, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светло-серая лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap2.mdl',
	skin 	 = 2,
	offpos = Vector(0.952, 0.115, 1.344),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.055, 1.035, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Разноцветная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/headwrap2.mdl',
	skin 	 = 3,
	offpos = Vector(0.952, 0.115, 1.344),
	offang = Angle(5, 0, 0),
	scale = 1,
	shape = Vector(1.055, 1.035, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска обезьяны коричневая',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/monkey.mdl',
	skin 	 = 0,
	offpos = Vector(-0.403, 0.052, 1.719),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.075, 1.045, 1.025),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска обезьяны черная',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/monkey.mdl',
	skin 	 = 1,
	offpos = Vector(-0.403, 0.052, 1.719),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.075, 1.045, 1.025),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска обезьяны зеленая',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/monkey.mdl',
	skin 	 = 2,
	offpos = Vector(-0.403, 0.052, 1.719),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.075, 1.045, 1.025),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска обезьяны белая',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/monkey.mdl',
	skin 	 = 3,
	offpos = Vector(-0.403, 0.052, 1.719),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.075, 1.045, 1.025),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черная плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 0,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 1,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бежевая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 2,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Коречнево-белая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 3,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 4,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Камуфляжная плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 5,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красно-белая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 6,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-белая плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 7,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-черная плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 8,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Розово-камуфляжная плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 9,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Желто-синяя плотная лента',
	category = 'Обертывающие Решеня',
	type = APPAREL_MASKS,
	price 	 = 27500000,
	model	 = 'models/sal/halloween/ninja.mdl',
	skin 	 = 10,
	offpos = Vector(0.078, -0.417, 1.747),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.06, 1.045, 1.01),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серый череп',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/sal/halloween/skull.mdl',
	skin 	 = 0,
	offpos = Vector(-0.085, 0.055, 3.086),
	offang = Angle(0, 0, 0),
	scale = 1.033,
	shape = Vector(1.1, 1.055, 1.055),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Коричневый череп',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/sal/halloween/skull.mdl',
	skin 	 = 1,
	offpos = Vector(-0.085, 0.055, 3.086),
	offang = Angle(0, 0, 0),
	scale = 1.033,
	shape = Vector(1.1, 1.055, 1.055),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светло-коричневый череп',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/sal/halloween/skull.mdl',
	skin 	 = 2,
	offpos = Vector(-0.085, 0.055, 3.086),
	offang = Angle(0, 0, 0),
	scale = 1.033,
	shape = Vector(1.1, 1.055, 1.055),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черный череп',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/sal/halloween/skull.mdl',
	skin 	 = 3,
	offpos = Vector(-0.085, 0.055, 3.086),
	offang = Angle(0, 0, 0),
	scale = 1.033,
	shape = Vector(1.1, 1.055, 1.055),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска монстра',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/zombie.mdl',
	skin 	 = 0,
	offpos = Vector(0.434, -0.213, 1.78),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.042, 1, 1.03),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая маска монстра',
	category = 'Горячая линия',
	type = APPAREL_MASKS,
	price 	 = 400000,
	model	 = 'models/sal/halloween/zombie.mdl',
	skin 	 = 1,
	offpos = Vector(0.434, -0.213, 1.78),
	offang = Angle(0, 0, 0),
	scale = 1.065,
	shape = Vector(1.042, 1, 1.03),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бандана',
	category = 'Небольшой изгиб',
	type = APPAREL_MASKS,
	price 	 = 12500000,
	model	 = 'models/modified/bandana.mdl',
	skin 	 = 0,
	offpos = Vector(-1.912, -0.328, -1.85),
	offang = Angle(0, 0, 0),
	scale = 1.1,
	shape = Vector(1.181, 1.13, 1),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темные очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 0,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светло-темные очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 1,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Зеленые очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 2,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Коричневые очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 3,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светло-коричневые очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 4,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светлые очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses01.mdl',
	skin 	 = 5,
	offpos = Vector(-0.831, 0.151, 3.371),
	offang = Angle(-0.58, 0, 5.08),
	scale = 1.067,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Светло-коричневые очки 2',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses02.mdl',
	skin 	 = 0,
	offpos = Vector(0.146, 0.151, 3.425),
	offang = Angle(-0.58, 0, 5.08),
	scale = 0.989,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красные очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses02.mdl',
	skin 	 = 1,
	offpos = Vector(0.146, 0.151, 3.425),
	offang = Angle(-0.58, 0, 5.08),
	scale = 0.989,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белые очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses02.mdl',
	skin 	 = 2,
	offpos = Vector(0.146, 0.151, 3.425),
	offang = Angle(-0.58, 0, 5.08),
	scale = 0.989,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черные очки',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses02.mdl',
	skin 	 = 3,
	offpos = Vector(0.146, 0.151, 3.425),
	offang = Angle(-0.58, 0, 5.08),
	scale = 0.989,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Очки хипстера',
	category = 'Я вижу вашу точку зрения!',
	type 	 = APPAREL_GLASSES,
	price 	 = 1500000,
	model	 = 'models/modified/glasses02.mdl',
	skin 	 = 4,
	offpos = Vector(0.146, 0.151, 3.425),
	offang = Angle(-0.58, 0, 5.08),
	scale = 0.989,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 0,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черная шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 1,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белая шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 2,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бежевая шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 3,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красная шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 4,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-красная шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 5,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Коричневая шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 6,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-синяя шляпа',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat01_fix.mdl',
	skin 	 = 7,
	offpos = Vector(-0.18, -0.13, 5.45),
	offang = angle_zero,
	scale = 1,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красная полосатая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat03.mdl',
	skin 	 = 0,
	offpos = Vector(-0.054, -0.173, 6.123),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Фиолетовая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat03.mdl',
	skin 	 = 1,
	offpos = Vector(-0.054, -0.173, 6.123),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красная шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat03.mdl',
	skin 	 = 2,
	offpos = Vector(-0.054, -0.173, 6.123),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat03.mdl',
	skin 	 = 3,
	offpos = Vector(-0.054, -0.173, 6.123),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая полосатая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat03.mdl',
	skin 	 = 4,
	offpos = Vector(-0.054, -0.173, 6.123),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черная шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat04.mdl',
	skin 	 = 0,
	offpos = Vector(-0.786, -0.378, 5.257),
	offang = Angle(0, 10.34, 1.15),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat04.mdl',
	skin 	 = 1,
	offpos = Vector(-0.786, -0.378, 5.257),
	offang = Angle(0, 10.34, 1.15),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Белая полосатая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat04.mdl',
	skin 	 = 2,
	offpos = Vector(-0.786, -0.378, 5.257),
	offang = Angle(0, 10.34, 1.15),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Полосатая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat04.mdl',
	skin 	 = 3,
	offpos = Vector(-0.786, -0.378, 5.257),
	offang = Angle(0, 10.34, 1.15),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Голубая шапка',
	category = 'Фаза Хипстера',
	price 	 = 200000,
	model	 = 'models/modified/hat04.mdl',
	skin 	 = 4,
	offpos = Vector(-0.786, -0.378, 5.257),
	offang = Angle(0, 10.34, 1.15),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Розовая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat05.mdl',
	skin 	 = 1,
	offpos = Vector(0.421, -0.217, 5.85),
	offang = angle_zero,
	scale = 1.096,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бейсболка Таксиста',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat06.mdl',
	skin 	 = 0,
	offpos = Vector(-0.058, 0.09, 5.787),
	offang = angle_zero,
	scale = 1.05,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-зеленая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 0,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-зеленая бейсболка 2',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 1,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-серая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 2,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черно-белая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 3,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-зеленая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 4,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темная бело-зеленая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 5,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-бордовая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 6,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Серо-голубая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 7,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-коричневая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 8,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Темная бело-зеленая бейсболка 2',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 9,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красно-коричневая бейсболка',
	category = 'Бейсболки',
	price 	 = 7500000,
	model	 = 'models/modified/hat07.mdl',
	skin 	 = 100000,
	offpos = Vector(0.01, -0.172, 5.771),
	offang = Angle(0, 6.89, 0),
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Оранжевая кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 0,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-синяя кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 1,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-коричневая кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 2,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-коричневая кепка 2',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 3,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-красная кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 4,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-зеленая кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 5,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Черная кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 6,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-черная кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 7,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-черная кепка 2',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 8,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-коричневая кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 9,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-серая кепка',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 10,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Бело-коричневая кепка 2',
	category = 'Кепки',
	price 	 = 2500000,
	model	 = 'models/modified/hat08.mdl',
	skin 	 = 11,
	offpos = Vector(-0.282, -0.143, 4.796),
	offang = angle_zero,
	scale = 1.04,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Красные наушники',
	category = 'Отмена рака дозы',
	price 	 = 17500000,
	model	 = 'models/modified/headphones.mdl',
	skin 	 = 0,
	offpos = Vector(0.207, -0.216, 2.832),
	offang = angle_zero,
	scale = 0.91,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Фиолетовые наушники',
	category = 'Отмена рака дозы',
	price 	 = 17500000,
	model	 = 'models/modified/headphones.mdl',
	skin 	 = 1,
	offpos = Vector(0.207, -0.216, 2.832),
	offang = angle_zero,
	scale = 0.91,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Зеленые наушники',
	category = 'Отмена рака дозы',
	price 	 = 17500000,
	model	 = 'models/modified/headphones.mdl',
	skin 	 = 2,
	offpos = Vector(0.207, -0.216, 2.832),
	offang = angle_zero,
	scale = 0.91,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Желтые наушники',
	category = 'Отмена рака дозы',
	price 	 = 17500000,
	model	 = 'models/modified/headphones.mdl',
	skin 	 = 3,
	offpos = Vector(0.207, -0.216, 2.832),
	offang = angle_zero,
	scale = 0.91,
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска Убийц',
	category = 'Маски',
	type = APPAREL_MASKS,
	price 	 = 32500000,
	model	 = 'models/modified/mask5.mdl',
	skin 	 = 0,
	offpos = Vector(0.13, 0.064, 1.535),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1.045, 0.97, 0.95),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска теней',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/modified/mask6.mdl',
	skin 	 = 0,
	offpos = Vector(-0.04, 0.06, -0.058),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1, 0.97, 0.97),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска света',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/modified/mask6.mdl',
	skin 	 = 1,
	offpos = Vector(-0.04, 0.06, -0.058),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1, 0.97, 0.97),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска костей',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/modified/mask6.mdl',
	skin 	 = 2,
	offpos = Vector(-0.04, 0.06, -0.058),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1, 0.97, 0.97),
	infooffset = 10
}

rp.hats.Add {
	name 	 = 'Маска природы',
	category = 'Череп и Кости',
	type = APPAREL_MASKS,
	price 	 = 300000,
	model	 = 'models/modified/mask6.mdl',
	skin 	 = 3,
	offpos = Vector(-0.04, 0.06, -0.058),
	offang = Angle(0, 0, 0),
	scale = 1,
	shape = Vector(1, 0.97, 0.97),
	infooffset = 10
}


-- if (CLIENT) then
-- 	local function RenderSpawnIcon_Prop( model, pos, middle, size )

-- 		if ( size < 900 ) then
-- 			size = size * ( 1 - ( size / 900 ) )
-- 		else
-- 			size = size * ( 1 - ( size / 4096 ) )
-- 		end

-- 		size = math.Clamp( size, 5, 1000 )

-- 		local ViewAngle = Angle( 25, 220, 0 )
-- 		local ViewPos = pos + ViewAngle:Forward() * size * -15
-- 		local view = {}

-- 		view.fov		= 4 + size * 0.04
-- 		view.origin		= ViewPos + middle
-- 		view.znear		= 1
-- 		view.zfar		= ViewPos:Distance( pos ) + size * 2
-- 		view.angles		= ViewAngle

-- 		return view

-- 	end

-- 	-- tf2
-- 	local function tf2Generic(a, b, c, d)  b.z = 15 return RenderSpawnIcon_Prop(a, b, c, d * 0.125) end -- some of these are kinda off
-- 	local function tf2Generic2(a, b, c, d)  b.z = 0 return RenderSpawnIcon_Prop(a, b, c, d * 0.125) end

-- 	SpawniconGenFunctions['models/workshop/player/items/heavy/hw2013_heavy_robin/hw2013_heavy_robin.mdl']	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/medic/hw2013_medicmedes/hw2013_medicmedes.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/demo/inquisitor/inquisitor.mdl'] 					= tf2Generic2
-- 	SpawniconGenFunctions['models/workshop/player/items/all_class/dec15_a_well_wrapped_hat/dec15_a_well_wrapped_hat_scout.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/all_class/ai_spacehelmet/ai_spacehelmet_scout.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/pyro/hwn2015_face_of_mercy/hwn2015_face_of_mercy.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/player/items/all_class/xcom_flattop_scout.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/player/items/spy/fez.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/workshop/player/items/spy/short2014_deadhead/short2014_deadhead.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/sniper/thief_sniper_hood/thief_sniper_hood.mdl'] 	= tf2Generic
-- 	SpawniconGenFunctions['models/workshop/player/items/pyro/fall2013_popeyes/fall2013_popeyes.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/player/items/pyro/fireman_helmet.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/player/items/all_class/xms_furcap_scout.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/workshop/player/items/all_class/short2014_tip_of_the_hats/short2014_tip_of_the_hats_scout.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/workshop/player/items/all_class/sbox2014_law/sbox2014_law_scout.mdl'] 	= tf2Generic2
-- 	SpawniconGenFunctions['models/player/items/pyro/pyro_hat.mdl'] 	= tf2Generic2

-- 	SpawniconGenFunctions['models/workshop/player/items/heavy/jul13_bear_necessitys/jul13_bear_necessitys.mdl'] = function(a, b, c, d) b.z = 40 b.y = -12 return RenderSpawnIcon_Prop(a, b, c, d * 0.25) end


-- 	-- custom
-- 	SpawniconGenFunctions['models/modified/hat08.mdl']		= function(a, b, c, d) b.z = -35 return RenderSpawnIcon_Prop(a, b, c, d * 0.15) end

-- 	SpawniconGenFunctions['models/sal/acc/fix/scarf01.mdl']	= function(a, b, c, d) b.z = -19 return RenderSpawnIcon_Prop(a, b, c, d * 0.25) end

-- 	SpawniconGenFunctions['models/modified/bandana.mdl']	= function(a, b, c, d) b.z = -31 return RenderSpawnIcon_Prop(a, b, c, d * 0.15) end

-- 	SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl'] 	= function(a, b, c, d) b.z = -34 return RenderSpawnIcon_Prop(a, b, c, d * 0.16) end
-- 	SpawniconGenFunctions['models/sal/acc/fix/mask_2.mdl']	= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/modified/mask5.mdl'] 		= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/modified/mask6.mdl'] 		= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/sal/pig.mdl'] 			= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/sal/acc/fix/beerhat.mdl']	= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/modified/hat03.mdl']		= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/sal/gingerbread.mdl']		= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/sal/hat01_fix.mdl'] 		= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']
-- 	SpawniconGenFunctions['models/sal/penguin.mdl']			= SpawniconGenFunctions['models/sal/acc/fix/mask_4.mdl']

-- 	SpawniconGenFunctions['models/sal/hawk_1.mdl']			= function(a, b, c, d) b.z = -13 return RenderSpawnIcon_Prop(a, b, c, d * 0.36) end
-- 	SpawniconGenFunctions['models/sal/hawk_2.mdl']			= SpawniconGenFunctions['models/sal/hawk_1.mdl']
-- 	SpawniconGenFunctions['models/sal/owl.mdl']				= SpawniconGenFunctions['models/sal/hawk_1.mdl']
-- 	SpawniconGenFunctions['models/sal/wolf.mdl']			= SpawniconGenFunctions['models/sal/hawk_1.mdl']
-- 	SpawniconGenFunctions['models/sal/fox.mdl']				= SpawniconGenFunctions['models/sal/hawk_1.mdl']
-- 	SpawniconGenFunctions['models/sal/cat.mdl']				= SpawniconGenFunctions['models/sal/hawk_1.mdl']
-- 	SpawniconGenFunctions['models/sal/bear.mdl']			= SpawniconGenFunctions['models/sal/hawk_1.mdl']


-- 	SpawniconGenFunctions['models/modified/glasses01.mdl'] 	= function(a, b, c, d) b.x = 1 b.z = -37 return RenderSpawnIcon_Prop(a, b, c, d * 0.11) end
-- end




do return end
local male_citizens = {TEAM_CITIZEN}
--Clothes

rp.AddClothing('Blue Hoodie', {
	File	= 'm_hoodieblue',
	Price	= 250000,
	Teams  	= male_citizens,
})

rp.AddClothing('Red Hoodie', {
	File	= 'm_hoodiered',
	Price	= 250000,
	Teams  	= male_citizens,
})

rp.AddClothing('Misfits Hoodie', {
	File	= 'm_misfits',
	Price	= 100000,
	Teams  	= male_citizens,
})

rp.AddClothing('Leather Jacket', {
	File	= 'm_leather',
	Price	= 200000,
	Teams  	= male_citizens,
})

rp.AddClothing('Blue Plaid', {
	File	= 'm_pladblue',
	Price	= 500000,
	Teams  	= male_citizens,
})

rp.AddClothing('Red Plaid', {
	File	= 'm_pladred',
	Price	= 500000,
	Teams  	= male_citizens,
})



/*
rp.AddClothing('Bloody', {
	File	= 'm_bloody1',
	Price	= 25000,
	Teams  	= male_citizens
}

rp.AddClothing('Bloody 2', {
	File	= 'm_bloody2',
	Price	= 25000,
	Teams  	= male_citizens
}

rp.AddClothing('Winter Coat', {
	File	= 'm_coat1',
	Price	= 50000,
	Teams  	= male_citizens
}

rp.AddClothing('Casual Coat', {
	File	= 'm_coat2',
	Price	= 50000,
	Teams  	= male_citizens
}

rp.AddClothing('Casual Coat 2', {
	File	= 'm_coat3',
	Price	= 50000,
	Teams  	= male_citizens
}

rp.AddClothing('Business Man', {
	File	= 'm_business',
	Price	= 100000,
	Teams  	= male_citizens
}

rp.AddClothing('Misfits Hoodie', {
	File	= 'm_gang1',
	Price	= 2500000,
	Teams  	= male_citizens
}

rp.AddClothing('Suit', {
	File	= 'm_suit1',
	Price	= 100000,
	Teams  	= male_citizens
}


