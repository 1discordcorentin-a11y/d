-- oink.industries
-- lua source: addons/rp_accesories/lua/accessory_list.lua
SH_SLOT_HEAD = 1
SH_SLOT_EYES = 2
SH_SLOT_MOUTH = 4
SH_SLOT_BACK = 8
SH_SLOT_NECK = 16
SH_SLOT_SHOES = 32

SH_ACC.List = {}

local precached = {}

function SH_ACC:AddAccessory(id, data)
	local mdl = data.mdl
	local slots = data.slot or data.slots

	assert(id and id ~= "", "empty accessory id")
	assert(mdl and id ~= "", "empty model name")
	assert(slots and slots > 0, "unassigned slot")

	local name = data.name or "Accessory"
	local price = data.price or 0

	local skin = data.skin or 0
	local bodygroups = data.bodygroups or {}
	local material = data.material or ""
	local color = data.color or Color(255, 255, 255)
	local scale = data.scale or 1
	local canPurchase = data.canPurchase or nil
	local canSell = data.canSell or nil
	local usergroups = data.usergroups or nil
	local steamids = data.steamids or nil
	local donate = data.donate or nil
	local isHidden = data.hidden

	assert(self.List[id] == nil, "accessory with id '" .. id .. "' already exists")

	self.List[id] = {
		id = id,
		mdl = mdl:lower(),
		slots = slots,

		name = name,
		hidden = isHidden,
		price = price,

		skin = skin,
		bodygroups = bodygroups,
		material = material,
		donate = donate,
		color = color,
		scale = scale,

		canPurchase = canPurchase,
		canSell = canSell,
		usergroups = usergroups,
		steamids = steamids,
	}

	if (!precached[mdl]) then
		//util.PrecacheModel(mdl)
		precached[mdl] = true
	end

	return self.List[id]
end

function SH_ACC:GetAccessory(id)
	return self.List[id]
end

function SH_ACC:CopyAccessory(id, acc, data)
	local newacc = table.Copy(acc)
	for k, v in pairs (data) do
		newacc[k] = v
	end

	return self:AddAccessory(id, newacc)
end

local New = function(...)
	return SH_ACC:AddAccessory(...)
end

local Copy = function(...)
	return SH_ACC:CopyAccessory(...)
end

if (SH_ACC.Addons["572310302"]) then
	-- Head
	local a = New("symbolcap1", {name = "Кепка [Gray F]", price = 350000, mdl = "models/modified/hat07.mdl", slot = SH_SLOT_HEAD})
	Copy("symbolcap2", a, {name = "Кепка [Black F]", skin = 1})
	Copy("symbolcap3", a, {name = "Кепка [Light Gray C]", skin = 2})
	Copy("symbolcap4", a, {name = "Кепка [White LS]", skin = 3})
	Copy("symbolcap5", a, {name = "Кепка [Green Feud]", skin = 4})
	Copy("symbolcap6", a, {name = "Кепка [Kaki Magnetics]", skin = 5})
	Copy("symbolcap7", a, {name = "Кепка [Brown OG]", skin = 6})
	Copy("symbolcap8", a, {name = "Кепка [Blue Stank]", skin = 7})
	Copy("symbolcap9", a, {name = "Кепка [Olive Knight]", skin = 8})
	Copy("symbolcap10", a, {name = "Кепка [Dark Blue Monkey]", skin = 9})
	Copy("symbolcap11", a, {name = "Кепка [Dark Green Football]", skin = 10})

	a = New("symbolcap12", {name = "Кепка [Orange LH]", price = 150000, mdl = "models/modified/hat08.mdl", slot = SH_SLOT_HEAD})
	Copy("symbolcap13", a, {name = "Кепка [Censored]", skin = 1})
	Copy("symbolcap14", a, {name = "Кепка [The Nut House]", skin = 2})
	Copy("symbolcap15", a, {name = "Кепка [Rusty Browns]", skin = 3})
	Copy("symbolcap16", a, {name = "Кепка [Bishop's]", skin = 4})
	Copy("symbolcap17", a, {name = "Кепка [247]", skin = 5})
	Copy("symbolcap18", a, {name = "Кепка [Fruit Basket]", skin = 6})
	Copy("symbolcap19", a, {name = "Кепка [Ron]", skin = 7})
	Copy("symbolcap20", a, {name = "Кепка [Meteorite]", skin = 8})
	Copy("symbolcap21", a, {name = "Кепка [Dusche Gold]", skin = 9})
	Copy("symbolcap22", a, {name = "Кепка [Vespucci Beach]", skin = 10})
	Copy("symbolcap23", a, {name = "Кепка [Orang-O-Tang]", skin = 11})

	a = New("beerhat1", {name = "Пивной Щлем [Pisswasser]", price = 455000, mdl = "models/sal/acc/fix/beerhat.mdl", slot = SH_SLOT_HEAD})
	Copy("beerhat2", a, {name = "Пивной Щлем [Supa Wet]", skin = 1})
	Copy("beerhat3", a, {name = "Пивной Щлем [Patriot]", skin = 2})
	Copy("beerhat4", a, {name = "Пивной Щлем [Benedict]", skin = 3})
	Copy("beerhat5", a, {name = "Пивной Щлем [Blarneys]", skin = 4})
	Copy("beerhat6", a, {name = "Пивной Щлем [J Lager]", skin = 5})

	a = New("headphones1", {name = "Наушники [Красные]", price = 200000, mdl = "models/modified/headphones.mdl", slot = SH_SLOT_HEAD})
	Copy("headphones2", a, {name = "Наушники [Розовые]", skin = 1})
	Copy("headphones3", a, {name = "Наушники [Зеленые]", skin = 2})
	Copy("headphones4", a, {name = "Наушники [Желтые]", skin = 3})

	--New("chefhat", {name = "Шляпа Шефа", price = 62500, mdl = "models/sal/acc/fix/cheafhat.mdl", slot = SH_SLOT_HEAD})
	a = New("chefhat", {name = "Шляпа Шефа", price = 625000, mdl = "models/sal/acc/fix/cheafhat.mdl", slot = SH_SLOT_HEAD})
	a.scale = 1.09

	a = New("fedora1", {name = "Федора [Серый]", price = 555000, mdl = "models/modified/hat01_fix.mdl", slot = SH_SLOT_HEAD})
	Copy("fedora2", a, {name = "Федора [Черный]", skin = 1})
	Copy("fedora3", a, {name = "Федора [Белый]", skin = 2})
	Copy("fedora4", a, {name = "Федора [Желтый]", skin = 3})
	Copy("fedora5", a, {name = "Федора [Красный]", skin = 4})
	Copy("fedora6", a, {name = "Федора [Черный/Красный]", skin = 5})
	Copy("fedora7", a, {name = "Федора [Коричневый/Белый]", skin = 6})
	Copy("fedora8", a, {name = "Федора [Синий/черный]", skin = 7})

	a = New("beanie1", {name = "Шапка [Красные полосы]", price = 425000, mdl = "models/modified/hat03.mdl", slot = SH_SLOT_HEAD})
	Copy("beanie2", a, {name = "Шапка [Синий]", skin = 1})
	Copy("beanie3", a, {name = "Шапка [Красный]", skin = 2})
	Copy("beanie4", a, {name = "Шапка [Белый]", skin = 3})
	Copy("beanie5", a, {name = "Шапка [Черные полосы]", skin = 4})

	a = New("woolhat1", {name = "Шапка из шерсти [Черный]", price = 300000, mdl = "models/modified/hat04.mdl", slot = SH_SLOT_HEAD})
    a.scale = 1.05
	Copy("woolhat2", a, {name = "Шапка из шерсти [Серый]", skin = 1})
	Copy("woolhat3", a, {name = "Шапка из шерсти [Серые полосы]", skin = 2})
	Copy("woolhat4", a, {name = "Шапка из шерсти [Ямайка]", skin = 3})
	Copy("woolhat5", a, {name = "Шапка из шерсти [Тёмно-синий]", skin = 4})

	--New("flatcap", {name = "Кепарик", price = 12500, mdl = "models/modified/hat06.mdl", slot = SH_SLOT_HEAD})
	a = New("flatcap", {name = "Кепарик", price = 125000, mdl = "models/modified/hat06.mdl", slot = SH_SLOT_HEAD})
	a.scale = 1.07

	-- Eyes
	a = New("glasses1", {name = "Очки [Серый]", price = 650000, mdl = "models/modified/glasses01.mdl", slot = SH_SLOT_EYES})
	a.scale = 1.10
	Copy("glasses2", a, {name = "Очки [Белый]", skin = 1})
	Copy("glasses3", a, {name = "Очки [Зеленый]", skin = 2})
	Copy("glasses4", a, {name = "Очки [Коричневый]", skin = 3})
	Copy("glasses5", a, {name = "Очки [Оранжевый]", skin = 4})
	Copy("glasses6", a, {name = "Очки [Светло-серый]", skin = 5})

	New("plaguedoctor", {name = "Маскарадная маска", price = 2000000, slot = SH_SLOT_EYES, mdl = "models/sal/halloween/doctor.mdl"})

	a = New("balletmask1", {name = "Балетная маска [Белый]", price = 850000, slot = SH_SLOT_EYES, mdl = "models/sal/acc/fix/mask_1.mdl"})
	a.scale = 1.057
	Copy("balletmask2", a, {name = "Балетная маска [Синий]", skin = 1})
	Copy("balletmask3", a, {name = "Балетная маска [Черный]", skin = 2})
	Copy("balletmask4", a, {name = "Балетная маска [Серый]", skin = 3})
	Copy("balletmask5", a, {name = "Балетная маска [Желтый]", skin = 4})
	Copy("balletmask6", a, {name = "Балетная маска [Черный 2]", skin = 5})

	-- Mouth
	New("bandana", {name = "Черная бандана", price = 800000, slot = SH_SLOT_MOUTH, mdl = "models/modified/bandana.mdl"})

	--New("rndana", {name = "Радужная бандана", price = 6500000, slot = SH_SLOT_MOUTH, mdl = "models/modified/bandana.mdl", material = "models/asapgaming/moneyprinter/lights_c"})

	-- Neck
	a = New("scarf1", {name = "Шарф [Белый]", price = 4000000, mdl = "models/sal/acc/fix/scarf01.mdl", slot = SH_SLOT_NECK})
	Copy("scarf2", a, {name = "Шарф [Серый]", skin = 1})
	Copy("scarf3", a, {name = "Шарф [Черный]", skin = 2})
	Copy("scarf4", a, {name = "Шарф [Тёмно-синий]", skin = 3})
	Copy("scarf5", a, {name = "Шарф [Красный]", skin = 4})
	Copy("scarf6", a, {name = "Шарф [Зеленый]", skin = 5})
	Copy("scarf7", a, {name = "Шарф [Розовый]", skin = 6})
	Copy("scarf8", a, {name = "Шарф [Радужный]", material = "models/asapgaming/moneyprinter/lights_c"})
	Copy("scarf9", a, {name = "Шарф [Звезды]", material = "models/props_lab/warp_sheet"})
	Copy("scarf10", a, {name = "Шарф [Огонь]", material = "models/props_lab/cornerunit_cloud"})

	-- Whole head
	New("catmask", {name = "Кошачья маска", price = 5500000, scale = 1.05, slot = SH_SLOT_HEAD, mdl = "models/sal/cat.mdl"})
	New("bearmask", {name = "Маска медведя", price = 5500000, slot = SH_SLOT_HEAD, mdl = "models/sal/bear.mdl"})
	New("foxmask", {name = "Маска лисы", price = 5500000, scale = 1.05, slot = SH_SLOT_HEAD, mdl = "models/sal/fox.mdl"})
	New("owlmask", {name = "Маска совы", price = 5500000, slot = SH_SLOT_HEAD, mdl = "models/sal/owl.mdl"})
	New("wolfmask", {name = "Маска волка", price = 5500000, slot = SH_SLOT_HEAD, mdl = "models/sal/wolf.mdl"})
	New("pinmask", {name = "Маска Пингвина", price = 5000000, scale = 1.05, slot = SH_SLOT_HEAD, mdl = "models/sal/penguin.mdl"})

	a = New("monkeymask1", {name = "Маска обезьяны [Обычный]", price = 6000000, slot = SH_SLOT_HEAD, mdl = "models/sal/halloween/monkey.mdl"})
	a.scale = 1.2
	Copy("monkeymask2", a, {name = "Маска обезьяны [Горилла]", skin = 1})
	Copy("monkeymask3", a, {name = "Маска обезьяны [Зомби]", skin = 2})
	Copy("monkeymask4", a, {name = "Маска обезьяны [Пожилая]", skin = 3})

	a = New("eaglemask1", {name = "Маска орла [Белый]", price = 2500000, slot = SH_SLOT_HEAD, mdl = "models/sal/hawk_1.mdl"})
	a.scale = 1.05
	Copy("eaglemask2", a, {name = "Маска орла [Коричневый]", mdl = "models/sal/hawk_2.mdl"})

	a = New("paperbag1", {name = "Бумажный пакет", price = 600000, slot = SH_SLOT_HEAD, mdl = "models/sal/halloween/bag.mdl"})
	Copy("paperbag2", a, {name = "Бумажный пакет [Скалить зубы]", skin = 1})
	Copy("paperbag3", a, {name = "Бумажный пакет [Плачущий]", skin = 2})
	Copy("paperbag4", a, {name = "Бумажный пакет [Улыбка]", skin = 3})
	Copy("paperbag5", a, {name = "Бумажный пакет [Босс]", skin = 4})
	Copy("paperbag6", a, {name = "Бумажный пакет [Зубы]", skin = 5})
	Copy("paperbag7", a, {name = "Бумажный пакет [Робкий]", skin = 6})
	Copy("paperbag8", a, {name = "Бумажный пакет [Burger Shot]", skin = 7})
	Copy("paperbag9", a, {name = "Бумажный пакет [Пожалуйста, убей Меня]", skin = 8})
	Copy("paperbag10", a, {name = "Бумажный пакет [Сатана]", skin = 9})
	Copy("paperbag11", a, {name = "Бумажный пакет [Свинья]", skin = 10})
	Copy("paperbag12", a, {name = "Бумажный пакет [Высунув язык]", skin = 11})
	Copy("paperbag13", a, {name = "Бумажный пакет [Сердитый]", skin = 12})
	Copy("paperbag14", a, {name = "Бумажный пакет [Смущенный]", skin = 13})
	Copy("paperbag15", a, {name = "Бумажный пакет [Смерть]", skin = 14})
	Copy("paperbag16", a, {name = "Бумажный пакет [Собака]", skin = 15})
	Copy("paperbag17", a, {name = "Бумажный пакет [Призрак]", skin = 16})
	Copy("paperbag18", a, {name = "Бумажный пакет [Инопланетянин]", skin = 17})
	Copy("paperbag19", a, {name = "Бумажный пакет [Помоги мне]", skin = 18})
	Copy("paperbag20", a, {name = "Бумажный пакет [Прямоугольники]", skin = 19})
	Copy("paperbag21", a, {name = "Бумажный пакет [Средний палец]", skin = 20})
	Copy("paperbag22", a, {name = "Бумажный пакет [Джентльмен]", skin = 21})
	Copy("paperbag23", a, {name = "Бумажный пакет [Наклейки]", skin = 22})
	Copy("paperbag24", a, {name = "Бумажный пакет [Пикассо]", skin = 23})
	Copy("paperbag25", a, {name = "Бумажный пакет [Черное сердце]", skin = 24})
	Copy("paperbag26", a, {name = "Бумажный пакет [Черный]", skin = 25})

	-- Face (Eyes + Mouth)
	New("gingerbread", {name = "Маска Пряни", price = 15000000, scale = 1.05, slot = SH_SLOT_HEAD, mdl = "models/sal/gingerbread.mdl"})

	a = New("headwrap1", {name = "Повязка на голову [Серые бинты]", price = 800000, mdl = "models/sal/halloween/headwrap2.mdl", slot = SH_SLOT_HEAD})
	a.scale = 1.1
	Copy("headwrap2", a, {name = "Повязка на голову [Черные бинты]", skin = 1})
	Copy("headwrap3", a, {name = "Повязка на голову [Белые бинты]", skin = 2})
	Copy("headwrap4", a, {name = "Повязка на голову [Радужные бинты]", skin = 3})
	Copy("headwrap5", a, {name = "Повязка на голову [Не пересекайте]", mdl = "models/sal/halloween/headwrap1.mdl"})

	a = New("hockeymask1", {name = "Хоккейная маска [Пожалуйста, Останови Меня]", price = 470000, slot = SH_SLOT_HEAD, mdl = "models/modified/mask5.mdl"})
	a.scale = 1

	a = New("hockeymask2", {name = "Хоккейная маска [Пулевые отверстия]", price = 475000, slot = SH_SLOT_HEAD, mdl = "models/sal/acc/fix/mask_2.mdl"})
	a.scale = 1.03

	Copy("hockeymask3", a, {name = "Хоккейная маска [Собака]", skin = 1})
	Copy("hockeymask4", a, {name = "Хоккейная маска [Кошка]", skin = 2})
	Copy("hockeymask5", a, {name = "Хоккейная маска [Собака 2]", skin = 3})
	Copy("hockeymask6", a, {name = "Хоккейная маска [Собака 3]", skin = 4})
	Copy("hockeymask7", a, {name = "Хоккейная маска [Корона]", skin = 5})
	Copy("hockeymask8", a, {name = "Хоккейная маска [Гнилой зомби]", skin = 6})
	Copy("hockeymask9", a, {name = "Хоккейная маска [Мерзкий зомби]", skin = 7})
	Copy("hockeymask10", a, {name = "Хоккейная маска [Огненный череп]", skin = 8})
	Copy("hockeymask11", a, {name = "Хоккейная маска [Кошмарный череп]", skin = 9})
	Copy("hockeymask12", a, {name = "Хоккейная маска [Электрический череп]", skin = 10})
	Copy("hockeymask13", a, {name = "Хоккейная маска [Череп]", skin = 11})
	Copy("hockeymask14", a, {name = "Хоккейная маска [Сшитый]", skin = 12})
	Copy("hockeymask15", a, {name = "Хоккейная маска [Бледно прошитый]", skin = 13})
	Copy("hockeymask16", a, {name = "Хоккейная маска [X]", skin = 14})

	a = New("skullmask1", {name = "Маска Черепа [Черный]", price = 760000, slot = SH_SLOT_HEAD, mdl = "models/modified/mask6.mdl"})
	a.scale = 0.9
	Copy("skullmask2", a, {name = "Маска Черепа [Серый]", skin = 1})
	Copy("skullmask3", a, {name = "Маска Черепа [Белый]", skin = 2})
	Copy("skullmask4", a, {name = "Маска Черепа [темно-зеленый]", skin = 3})

	a = New("pigmask1", {name = "Маска свиньи [Обычный]", price = 956000, slot = SH_SLOT_HEAD, mdl = "models/sal/pig.mdl"})
	a.scale = 1.11
	Copy("pigmask2", a, {name = "Маска свиньи [Кровавый]", skin = 1})

	a = New("warriormask1", {name = "Маска воина [Металл]", price = 950000, slot = SH_SLOT_HEAD, mdl = "models/sal/acc/fix/mask_4.mdl"})
	a.scale = 1.07
	Copy("warriormask2", a, {name = "Маска воина [Схема]", skin = 1})
	Copy("warriormask3", a, {name = "Маска воина [Расплавленный]", skin = 2})
	Copy("warriormask4", a, {name = "Маска воина [Фиолетовый]", skin = 3})
	Copy("warriormask5", a, {name = "Маска воина [Карбон]", skin = 4})
	Copy("warriormask6", a, {name = "Маска воина [Цель]", skin = 5})
	Copy("warriormask7", a, {name = "Маска воина [Бетон]", skin = 6})
	Copy("warriormask8", a, {name = "Маска воина [Гром]", skin = 7})

	a = New("ninja1", {name = "Маска ниндзя [Черный]", price = 685000, slot = SH_SLOT_HEAD, mdl = "models/sal/halloween/ninja.mdl"})
	a.scale = 1.1
	Copy("ninja2", a, {name = "Маска ниндзя [Белый]", skin = 1})
	Copy("ninja3", a, {name = "Маска ниндзя [Загар]", skin = 2})
	Copy("ninja4", a, {name = "Маска ниндзя [L.S Benders]", skin = 3})
	Copy("ninja5", a, {name = "Маска ниндзя [Справедливость]", skin = 4})
	Copy("ninja6", a, {name = "Маска ниндзя [Лесной камуфляж]", skin = 5})
	Copy("ninja7", a, {name = "Маска ниндзя [Красные полосы]", skin = 6})
	Copy("ninja8", a, {name = "Маска ниндзя [Love Fist]", skin = 7})
	Copy("ninja9", a, {name = "Маска ниндзя [T.P.I]", skin = 8})
	Copy("ninja10", a, {name = "Маска ниндзя [Розовый камуфляж]", skin = 9})
	Copy("ninja11", a, {name = "Маска ниндзя [Полиция]", skin = 10})
	--Copy("ninja12", a, {name = "Маска ниндзя [Радуга]", material = "models/asapgaming/moneyprinter/lights_c"})


	-- Back
	a = New("backpack1", {name = "Рюкзак [Красный]", price = 6000000, mdl = "models/modified/backpack_1.mdl", slot = SH_SLOT_BACK})
	Copy("backpack2", a, {name = "Рюкзак [Черный]", skin = 1})
	Copy("backpack3", a, {name = "Рюкзак [Оранжевый]", skin = 2})


	-- Customs
	a = New("stahilman", {name = "Рейнджер-ветеран НКР", price = 1, mdl = "models/stahilman/ncr_veteran_helmet/ncr_veteran_helmet.mdl", slot = SH_SLOT_HEAD})
    a.scale = 1.05
	a.steamids = {
		['STEAM_0:1:237227945'] = true,
		['STEAM_0:0:453902831'] = true
	}

	a = New("solarsystem", {name = "Солнечная система", price = 1, slot = SH_SLOT_NECK, mdl = "models/stahilman/joskiy_solar_system/joskiy_solar_system.mdl"})
	a.scale = 3
	a.steamids = {
		['STEAM_0:1:237227945'] = true,
		['STEAM_0:0:453902831'] = true
	}

	a = New("angelicwings", {name = "Ангельские крылья", price = 1, slot = SH_SLOT_BACK, mdl = "models/vindictus/wings/angel_wings.mdl"})
	a.scale = 0.5
	a.steamids = {
		['STEAM_0:1:237227945'] = true,
		['STEAM_0:0:453902831'] = true
	}
	
	a = New("cutehat", {name = "Милый котик", price = 1, slot = SH_SLOT_HEAD, mdl = "models/cathat/cathat.mdl"})
	a.scale = 0.9
	a.steamids = {
		['STEAM_0:0:129298024'] = true,
		['STEAM_0:0:453902831'] = true
	}
	
	a = New("blackangelicwings", {name = "Крылья Тёмного Ангела", price = 1, slot = SH_SLOT_BACK, mdl = "models/stahilman/black_angel_wings/black_angel_wings.mdl"})
    a.scale = 0.4
    a.steamids = {
       ['STEAM_0:1:237227945'] = true,
       ['STEAM_0:0:453902831'] = true,
       ['STEAM_0:0:432973651'] = true,
       ['STEAM_0:0:76016912'] = true
}

end



if (SH_ACC.Addons["148215278"]) then
	-- Head
	a = New("strawhat", {name = "Соломенная шляпа", price = 556999, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/strawhat.mdl"})
	a.scale = 0.9

	a = New("sunhat", {name = "Солнечная шляпа", price = 850000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/sunhat.mdl"})
	a.scale = 0.9

	a = New("cowboyhat", {name = "Ковбойская шляпа", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/cowboyhat.mdl"})
	a.scale = 0.8

	a = New("catears", {name = "Кошачьи ушки", price = 1008000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/cat_ears.mdl"})
	a.scale = 0.5

	--New("bunnyears", {name = "Заячьи ушки", price = 2000000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/bunny_ears.mdl"})

	a = New("afro", {name = "Афро", price = 3000000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/afro.mdl"})
	a.scale = 0.9

	a = New("cathat1", {name = "Кошачья шляпа [Черный]", price = 463000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/cat_hat.mdl"})
	a.scale = 0.78
	Copy("cathat2", a, {name = "Кошачья шляпа [Белый]", skin = 1})

	a = New("bearhat", {name = "Медвежья шляпа", price = 469000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/bear_hat.mdl"})
	a.scale = 0.78
	Copy("froghat", a, {name = "Лягушачья шляпа", mdl = "models/captainbigbutt/skeyler/hats/frog_hat.mdl", scale = 0.63})

	a = New("maidheadband", {name = "Повязка горничной", price = 656000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/maid_headband.mdl"})
	a.scale = 0.78
	
	Copy("heartband", a, {name = "Повязка Сердце", mdl = "models/captainbigbutt/skeyler/hats/heartband.mdl"})
	Copy("starband", a, {name = "Повязка Звезды", mdl = "models/captainbigbutt/skeyler/hats/starband.mdl"})
	
	New("partyhat", {name = "Шляпа для вечеринки", price = 613000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/partyhat.mdl"})

	-- Eyes
	a = New("sunglasses", {name = "Солнцезащитные очки", price = 825000, slot = SH_SLOT_EYES, mdl = "models/captainbigbutt/skeyler/accessories/glasses04.mdl"})
	a.scale = 0.85

	New("aviators", {name = "Авиаторы", price = 100000, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/aviators.mdl"})
	New("shuttershades", {name = "Жалюзи", price = 100000, slot = SH_SLOT_EYES, mdl = "models/captainbigbutt/skeyler/accessories/glasses03.mdl"})
	New("starglasses", {name = "Звездные очки", price = 100000, scale = 1.05, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/starglasses.mdl"})
    --New("rbators", {name = "Авиаторы", price = 1000000, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/aviators.mdl", material = "models/asapgaming/moneyprinter/lights_c"})
	a = New("3dglasses", {name = "3D-очки", price = 625000, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/3dglasses.mdl"})
	a.scale = 1.15

	-- Head
	a = New("deadmaus", {name = "Шляпа Deadmaus", price = 600000000, slot = SH_SLOT_HEAD, mdl = "models/captainbigbutt/skeyler/hats/deadmau5.mdl"})
	a.scale = 0.85

	-- Back
	New("fairywings", {name = "Крылья феи", price = 63000000, slot = SH_SLOT_BACK, mdl = "models/gmod_tower/fairywings.mdl"})
end

if (SH_ACC.Addons["166177187"]) then
	-- Whole head (Head + Eyes + Mouth)
	a = New("horsemask1", {name = "Маска Коня [Коричневый]", price = 2800000, slot = SH_SLOT_HEAD, mdl = "models/horsie/horsiemask.mdl"})
	Copy("horsemask2", a, {name = "Маска Коня [Черный]", skin = 1})
end


if (SH_ACC.Addons["158532239"]) then
	-- Hat
	a = New("beret1", {name = "Берет [Красный]", price = 855000, slot = SH_SLOT_HEAD, mdl = "models/fallout 3/polish_beret.mdl"})
	Copy("beret2", a, {name = "Берет [Черный]", skin = 1})
	Copy("beret3", a, {name = "Берет [Зеленый]", skin = 2})
end

if (SH_ACC.Addons["551144079"]) then
	-- Hat
	a = New("bikehelmet1", {name = "Велосипедный шлем [Черный]", price = 1000000, slot = SH_SLOT_HEAD, mdl = "models/dean/gtaiv/helmet.mdl"})
	Copy("bikehelmet2", a, {name = "Велосипедный шлем [Серый]", skin = 1})
	Copy("bikehelmet3", a, {name = "Велосипедный шлем [Белый]", skin = 2})
	Copy("bikehelmet4", a, {name = "Велосипедный шлем [Красный]", skin = 3})
	Copy("bikehelmet5", a, {name = "Велосипедный шлем [Оранжевый]", skin = 4})
	Copy("bikehelmet6", a, {name = "Велосипедный шлем [Желтый]", skin = 5})
	Copy("bikehelmet7", a, {name = "Велосипедный шлем [Зеленый]", skin = 6})
	Copy("bikehelmet8", a, {name = "Велосипедный шлем [Синий]", skin = 7})
	Copy("bikehelmet9", a, {name = "Велосипедный шлем [Розовый]", skin = 8})
	--Copy("bikehelmet10", a, {name = "Велосипедный шлем [Радуга]", skin = 9, price = 10000})
	Copy("bikehelmet11", a, {name = "Велосипедный шлем [Звезды]", skin = 10, price = 10000})
	Copy("bikehelmet12", a, {name = "Велосипедный шлем [Градиент]", skin = 11, price = 10000})
	Copy("bikehelmet13", a, {name = "Велосипедный шлем [Америка]", skin = 12, price = 10000})
	Copy("bikehelmet14", a, {name = "Велосипедный шлем [Черная полоса]", skin = 13, price = 10000})
	Copy("bikehelmet15", a, {name = "Велосипедный шлем [Белая полоса]", skin = 14, price = 10000})
end

if (SH_ACC.Addons["826536617"]) then
	a = New("pumpkinhat", {name = "Тыквенная шляпа", price = 1500000, slot = SH_SLOT_HEAD, mdl = "models/props/pumpkin_z.mdl"})
	a.scale = 0.55
end

a = New("78G64138", {name = "Противогаз", price = 1580000, slot = SH_SLOT_HEAD, mdl = "models/barneyhelmet_faceplate.mdl"})
a.scale = 1.05

a = New("792LIGHT", {name = "Уличный фонарь", price = 2900000000, slot = SH_SLOT_HEAD, mdl = "models/props_phx/misc/t_light_head.mdl"})
a.scale = 0.25

a = New("7CAMERA2", {name = "Камера", price = 74385000, slot = SH_SLOT_HEAD, mdl = "models/dav0r/camera.mdl"})
a.scale = 0.5

a = New("SERV486", {name = "СервБот", price = 150000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/servbothead/servbothead.mdl"})
a.scale = 0.75

a = New("HOTDOG44", {name = "Телевизионщик", price = 4000000000, slot = SH_SLOT_HEAD, mdl = "models/stahilman/televisioner/televisioner.mdl"})
a.scale = 1.13



a = New("APPLE5", {name = "Яблоко", price = 150000000, slot = SH_SLOT_HEAD, mdl = "models/apple.mdl"})
a.scale = 1.9

a = New("marshmello", {name = "Маршмелло", price = 25000000, slot = SH_SLOT_HEAD, mdl = "models/eternalrealm/marshmello_helmet.mdl"})
a.scale = 1

a = New("VAMPWING", {name = "Крылья вампира", price = 1, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/vampire.mdl"})
a.scale = 1.05
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

--a = New("VM45INGF", {name = "Крылья вампира", price = 15500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/vampire.mdl", material = "models/asapgaming/moneyprinter/lights_c"})

a = New("RAVWING", {name = "Крылья ворона", price = 1, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/raven.mdl"})
a.scale = 1.05
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("GHOWING", {name = "Крылья зимнего упыря", price = 1, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/winterghoul.mdl"})
a.scale = 1.05
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("DARWING", {name = "Темные крылья викинга", price = 1, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/darkviking.mdl"})
a.scale = 1.05
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}



a = New("MOTHWING", {name = "Крылья мотылька", price = 1, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/moth.mdl"})
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("noviy_god_shapka", {name = "Новый Год - Шапка", price = 1, slot = SH_SLOT_HEAD, mdl = "models/stahilman/noviy_god/ng_shapka.mdl"})
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("noviy_god_girlyanda", {name = "Новый Год - Гирлянда", price = 1, slot = SH_SLOT_NECK, mdl = "models/stahilman/noviy_god/girlyanda.mdl"})
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("malacopter", {name = "Вертолёт (ST-Admin)", price = 1, slot = SH_SLOT_MOUTH, mdl = "models/stahilman/stadmin/malacopter.mdl"})
a.scale = 0.04
a.usergroups = {
  ["root"] = true,
  ["superadmin"] = true,
  ["operator"] = true,
  ["stadmin"] = true
}

a = New("noviy_god_snegovik", {name = "Новый Год - Снеговик", price = 1, slot = SH_SLOT_BACK, mdl = "models/stahilman/noviy_god/snegovik.mdl"})
a.scale = 0.33
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("6969LOL", {name = "Рождественский дух", price = 290000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/winterholiday.mdl"})
a.scale = 1.5

a = New("BOOMBOX", {name = "БУМБОКС", price = 350000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/exercisemale.mdl"})

a = New("SANTAK69", {name = "Рождественские подарки", price = 300000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/tacticalsanta.mdl"})

a = New("FAT944KYS", {name = "Картофель фри", price = 300000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/burger.mdl"})

a = New("JETPACK3", {name = "ДЖЕТПАК", price = 300000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/jetpack.mdl"})

a = New("WOWJA33", {name = "Рюкзак с кроликом", price = 220000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/animaljackets.mdl"})
a.scale = 1.21

a = New("SHAKYS5", {name = "Летний Единорог", price = 250000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/summerunicorn.mdl"})
a.scale = 1.51



a = New("MUNYBAG", {name = "Денежный мешок", price = 18500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/heist.mdl"})
a.scale = 1.2

--[[ a = New("EGGMAN69", {name = "Пасхальное ЯЙЦО", price = 1000000, donate = true, slot = SH_SLOT_HEAD, mdl = "models/konnie/asapgaming/fortnite/backpacks/hardboiled.mdl"})
a.scale = 0.96--]] 



a = New("PIZZA420", {name = "Коробка пиццы", price = 13500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/pizzapit.mdl"})

a = New("MATHS69", {name = "Калькулятор", price = 200000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/nerdmale.mdl"})
a.scale = 1.2

a = New("RES5W", {name = "Спасательный круг", price = 220000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/summermale.mdl"})
a.scale = 1.2

a = New("SNOWNIG", {name = "Снеговик", price = 220000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/snowman.mdl"})
a.scale = 1.1

a = New("ANGRY20", {name = "Пряня", price = 250000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/gingerbreadmale.mdl"})
a.scale = 1.2

a = New("SPOOPY69", {name = "Тыквеный рюкзак", price = 16500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/bearhalloween.mdl"})
a.scale = 1.2

a = New("BATOOF3", {name = "Бита с рюкзаком", price = 200000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/streetracercobra.mdl"})
a.scale = 1.1

a = New("THIEF220", {name = "Рюкзак вора", price = 89000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/jailbirds.mdl"})
a.scale = 1.2

a = New("SUSHI420", {name = "Сушная лавка", price = 220000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/sushichefmale.mdl"})
a.scale = 1.15

a = New("PENGB6", {name = "Рюкзак летучая мышь", price = 200000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/penguin.mdl"})
a.scale = 1.2

a = New("SHRKL3", {name = "Акулий баллон", price = 260000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/scubamale.mdl"})
a.scale = 1.2



a = New("PWRRAN69", {name = "Красный шлем", price = 400000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/viewtifuljoehelmet/viewtifuljoehelmet.mdl"})
a.scale = 0.7

a = New("COOKBACK", {name = "Печенье", price = 89000000, slot = SH_SLOT_BACK, mdl = "models/mcmodelpack/items/biscuit.mdl"})
a.scale = 0.8

a = New("SCARHAT4", {name = "Жуткая шляпа", price = 3550000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/halloween_nightmarehat.mdl"})
a.scale = 0.9

a = New("UNIHAT69", {name = "Шляпа с единорогом", price = 65000000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/balloonicorn_nojiggle.mdl"})
a.scale = 0.7

--[[ a = New("LLHAT554", {name = "Кроличья шляпа", price = 1850069, slot = SH_SLOT_HEAD, mdl = "models/prop/llenn_hat.mdl"})
a.scale = 0.9--]] 

a = New("JACKPOG5", {name = "Отбойный молоток", price = 13500000, slot = SH_SLOT_BACK, mdl = "models/asapgaming/jackhammer/w_jackhammer.mdl"})


a = New("PICK4AXE", {name = "Кирка", price = 3700000, slot = SH_SLOT_BACK, mdl = "models/asapgaming/pickaxe/w_pickaxe.mdl"})

a = New("SHASAP5", {name = "Сюрикен", price = 12500000, slot = SH_SLOT_BACK, mdl = "models/asapgaming/arcstar/w_arcstar_black.mdl"})
a.scale = 2


a = New("CAPEMINE5", {name = "Minecon 2011 Cape", price = 270000000, slot = SH_SLOT_BACK, mdl = "models/mcmodelpack/mobs/cape.mdl"})
a.scale = 0.8


a = New("DICKHAT55", {name = "Шляпа диктатора", price = 175000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/generalpepperhat/generalpepperhat.mdl"})
a.scale = 0.8

a = New("MOOSH69", {name = "Шляпка гриба", price = 13000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/toadhat/toadhat.mdl"})
a.scale = 0.4

a = New("CHICK52", {name = "Куриная шляпка", price = 100000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/billyhatcherhat/billyhatcherhat.mdl"})

a = New("POKESKUL", {name = "Кубический череп", price = 4000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/cuboneskull/cuboneskull.mdl"})

a = New("KATBACK4", {name = "Рюкзак с катаной", price = 3000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/streetracer.mdl"})
a.scale = 1.2

a = New("SHRKBACK5", {name = "Акула", price = 90000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/shark.mdl"})
a.scale = 1.2

a = New("SHIBACK34", {name = "Рюкзак суши", price = 66666666, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/sushichef.mdl"})
a.scale = 1.2

a = New("BAMBOO4", {name = "Бамбук", price = 16000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/bearpanda.mdl"})
a.scale = 1.2

a = New("FIRE242", {name = "Шляпа с фейерверками", price = 80000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/bearindependence.mdl"})

a = New("GTRPL50", {name = "Гитара", price = 80000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/hippieguitar.mdl"})
a.scale = 1.1

a = New("PN412", {name = "Пианино", price = 42000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/garageband.mdl"})
a.scale = 1.2

a = New("KITKAT50", {name = "Кошка с катаной", price = 75000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/bluesamurai.mdl"})
a.scale = 1.2

a = New("MEDPACK5", {name = "Медицинский рюкзак", price = 50000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/medic.mdl"})

a = New("KITEARS3", {name = "Кошачьи ушки", price = 500000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/catears.mdl"})

a = New("GRADHAT60", {name = "Шляпа выпускника", price = 2000000, slot = SH_SLOT_HEAD, mdl = "models/player/items/humans/graduation_cap.mdl"})
a.scale = 1.09

a = New("WCHHAT34", {name = "Шляпа ведьмы", price = 850000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/witchhat.mdl"})

a = New("DFTPNKT", {name = "Бесшабашный Панк Томас", price = 18000000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/daftpunk/thomas.mdl"})
a.scale = 1.05

a = New("WIZHAT50", {name = "Шляпа волшебника", price = 12750000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/blackmage/blackmage_hat.mdl"})
a.scale = 0.37

a = New("MARHAT41", {name = "Шляпа Марио", price = 1005000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/mariohat/mariohat.mdl"})
a.scale = 0.95

a = New("LUIHAT12", {name = "Шляпа Луиджи", price = 1005000, slot = SH_SLOT_HEAD, mdl = "models/lordvipes/luigihat/luigihat.mdl"})
a.scale = 0.95

a = New("DETBAC5", {name = "Рюкзак детектива", price = 55000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/detectivedarkmale.mdl"})
a.scale = 1.2



a = New("DINORAWR2", {name = "Дино Рюкзак", price = 260000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/dino.mdl"})
a.scale = 1.1

a = New("OLDBACK7", {name = "Старый рюкзак", price = 13500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/madcommander.mdl"})

a = New("SRVBAK54", {name = "Рюкзак для выживания", price = 16500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/militaryfashion.mdl"})

a = New("STH42BAK", {name = "Рюкзак-невидимка", price = 16500000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/modernmilitary.mdl"})

a = New("HDPHN555", {name = "Необычные наушники", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/headphones.mdl"})

a = New("RBTBK4", {name = "Рюкзак робота-поджигателя", price = 75000000, slot = SH_SLOT_BACK, mdl = "models/konnie/asapgaming/fortnite/backpacks/robot.mdl"})

a = New("MTCH45E", {name = "Усы", price = 650000, slot = SH_SLOT_MOUTH, mdl = "models/captainbigbutt/skeyler/accessories/mustache.mdl"})

a = New("DORBIG46", {name = "Большой Дорито", price = 10000000, slot = SH_SLOT_BACK, mdl = "models/props/dorito.mdl"})

a = New("QUV876", {name = "Колчан", price = 37000000, slot = SH_SLOT_BACK, mdl = "models/player/dewobedil/christine/props/quiver.mdl"})
a.scale = 1.3

--Shoes
a = New("LSNEK1", {name = "Кроссовки ", price = 10000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/arrows/arrows_l.mdl"})
a.scale = 1.15
Copy("LSNEK2", a, {name = "Розовые кроссовки", skin = 1})
Copy("LSNEK4", a, {name = "Белые кроссовки", skin = 3})

a = New("TRNL1", {name = "Черные кроссовки", price = 20000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/trainers/trainers_l.mdl"})
a.scale = 1.2
Copy("TRNL2", a, {name = "Синие кроссовки", skin = 1})
Copy("TRNL3", a, {name = "Розовые кроссовки", skin = 2})
Copy("TRNL4", a, {name = "Фиолетовые кроссовки", skin = 3})

a = New("TRLBTL1", {name = "Розовые ботинки", price = 40000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/trail_boots/trail_boots_l.mdl"})
a.scale = 1.25
Copy("TRLBTL2", a, {name = "Синие ботинки", skin = 1})
Copy("TRLBTL3", a, {name = "Черные ботинки", skin = 2})
Copy("TRLBTL4", a, {name = "Желтые ботинки", skin = 3})

-- Hi-Horses
a = New("HRSL1", {name = "Коричневые тяги", price = 45000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/hi_horses/hi_horses_l.mdl"})
a.scale = 1.1
Copy("HRSL2", a, {name = "Фиолетовые тяги", skin = 1})
Copy("HRSL3", a, {name = "Красные тяги", skin = 2})
Copy("HRSL4", a, {name = "Розовые тяги", skin = 3})
Copy("HRSL5", a, {name = "Синие тяги", skin = 4})

-- Brogues
a = New("BRGSL1", {name = "Коричневые башмаки", price = 20000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/brogues/brogues_l.mdl"})
a.scale = 1.25
Copy("BRGSL2", a, {name = "Черные башмаки", skin = 2})

-- Clown Shoes
a = New("CLWNSL1", {name = "Синие клоунские туфли", price = 30000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/casuals/casuals_l.mdl"})
a.scale = 1.4
Copy("CLWNSL2", a, {name = "Фиолетовые клоунские туфли", skin = 1})

-- Down Boots
a = New("DWNBR1", {name = "Синие пуховые сапоги", price = 21000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/down_boots/down_boots_r.mdl"})
a.scale = 1.4
Copy("DWNBR2", a, {name = "Белые пуховые сапоги", skin = 1})

-- Moccasins
a = New("MOCCSL1", {name = "Синие мокасиныs", price = 54000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/moccasins/moccasins_l.mdl"})
a.scale = 1.4
Copy("MOCCSL2", a, {name = "Желтые мокасины", skin = 1})

-- Moto Boots
a = New("MOTBL1", {name = "Синие мотоботинки", price = 50000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/moto_boots/moto_boots_l.mdl"})
a.scale = 1.5
Copy("MOTBL2", a, {name = "Желтые мотоботинки", skin = 1})

-- Armor boots
a = New("ARMB1", {name = "Зеленые бронированные сапоги", price = 65000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/octovalley/armor_boots/armor_boots_l.mdl"})
a.scale = 1.2


-- Small Rain Boots
a = New("SRINBTL1", {name = "Белые непромокаемые сапоги", price = 35000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/rain_boots/small_rain_boots_l.mdl"})
a.scale = 1.4


a = New("SLPNSR1", {name = "Синие слипоны", price = 41000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/slip_ons/slip_ons_r.mdl"})
a.scale = 1.4

-- Power Boots
a = New("PWRBTL1", {name = "Силовые ботинки", price = 45000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/unique/power_boots/power_boots_l.mdl"})
a.scale = 1.1

-- School Shoes
a = New("SCHLSL1", {name = "Школьная обувь", price = 25000000, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/unique/school_shoes/school_shoes_male_l.mdl"})
a.scale = 1.3

-- Work Boots
a = New("WRKBTSL1", {name = "Красные рабочие ботинки", price = 59999999, slot = SH_SLOT_SHOES, mdl = "models/asapgaming/shoes/work_boots/work_boots_l.mdl"})
a.scale = 1.3
Copy("WRKBTSL2", a, {name = "Коричневые рабочие ботинки", skin = 1})


a = New("CRAB54", {name = "Хедкраб", price = 45000000, slot = SH_SLOT_HEAD, mdl = "models/nova/w_headcrab.mdl"})
a.scale = 0.65

a = New("SCHDG1", {name = "Надувная голова [Муж]", price = 825000, slot = SH_SLOT_HEAD, mdl = "models/maxofs2d/balloon_gman.mdl"})

a = New("SCFDA31", {name = "Надувная голова [Жен]", price = 825000, slot = SH_SLOT_HEAD, mdl = "models/maxofs2d/balloon_mossman.mdl"})

a = New("FKDK41", {name = "Утиный круг", price = 21000000, slot = SH_SLOT_BACK, mdl = "models/captainbigbutt/skeyler/accessories/duck_tube.mdl"})
a.scale = 1.25

a = New("GLS13V", {name = "Солнцезащитные очки 2", price = 25000, slot = SH_SLOT_EYES, mdl = "models/captainbigbutt/skeyler/accessories/glasses02.mdl"})

a = New("SMGL14S", {name = "Умные очки", price = 100000, slot = SH_SLOT_EYES, mdl = "models/captainbigbutt/skeyler/accessories/glasses01.mdl"})

a = New("MNC13S", {name = "Монокль", price = 2000000, slot = SH_SLOT_EYES, mdl = "models/captainbigbutt/skeyler/accessories/monocle.mdl"})

a = New("HLKG312", {name = "Очки кляйнера", price = 100000, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/klienerglasses.mdl"})

a = New("SBG31A", {name = "Спортивные очки", price = 100000, slot = SH_SLOT_EYES, mdl = "models/gmod_tower/snowboardgoggles.mdl"})
a.scale = 1.10

a = New("KCA21", {name = "Бриллиант на башке", price = 95000000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/king_boos_crown.mdl"})
a.scale = 0.7

a = New("POG31RD", {name = "Богатый диктатор", price = 7000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/wmong/soldier/soldier_garrison/soldier_garrison.mdl"})

a = New("PGH1A1", {name = "Панковские очки + прическа", price = 265000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/caged/scout/spr18_punks_pomp/spr18_punks_pomp.mdl"})
a.scale = 1.19

a = New("DMG13S", {name = "Темная Волшебная шляпа", price = 1800000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/voodu/demo/hwn2016_spirit_of_the_bombing_past/hwn2016_spirit_of_the_bombing_past.mdl"})
a.scale = 1.05

a = New("WH75A", {name = "Волчья шляпа", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/items/sniper/lone_wolf/lone_wolf.mdl"})
a.scale = 0.8

a = New("BROSS14", {name = "Боб Росс", price = 7000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/items/engineer/joy_of_engineering/joy_of_engineering.mdl"})
a.scale = 0.95

a = New("CREP31A", {name = "Шляпа с глазом", price = 2000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/bewlo/demo/dec2014_viking_helmet/dec2014_viking_helmet.mdl"})

a = New("RKC1A", {name = "Корона", price = 1, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/enoth/soldier/hwn2018_vampire_vanquisher/hwn2018_vampire_vanquisher.mdl"})
a.usergroups = {
	["root"] = true,
	["superadmin"] = true,
	["operator"] = true
}

a = New("DDM143", {name = "Маска СКУФА", price = 20000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/items/spy/spy_civilian_mask/spy_civilian_mask.mdl"})
a.scale = 1.16

a = New("HPGL1A", {name = "Гипно-очки", price = 50000000, slot = SH_SLOT_EYES, mdl = "models/player/hypos/spy/derby_hat.mdl"})

a = New("DEG331", {name = "Двухглазые очки", price = 950000, slot = SH_SLOT_EYES, mdl = "models/player/eyers/spy/spy_eyeera_beard.mdl"})
a.scale = 1.05

a = New("PPRH1A", {name = "Шлем спецназа", price = 300000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/items/all_class/riothelm/riothelm_demo.mdl"})

a = New("RGM1AA", {name = "Противогаз спецназа", price = 6500000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/riswa/all_class/fall17_bananades/fall17_bananades_demo.mdl"})
a.scale = 1.10

a = New("BDM13", {name = "Борода", price = 450000, slot = SH_SLOT_MOUTH, mdl = "models/workshop/player/nbear/all_class/jul13_macho_mann_glasses/jul13_macho_mann_glasses_demo.mdl"})

a = New("GBHOB13", {name = "Борода Гэндальфа", price = 23000000, slot = SH_SLOT_MOUTH, mdl = "models/workshop/player/wizet/all_class/fall2013_the_cuban_coverup/fall2013_the_cuban_coverup_heavy.mdl"})

a = New("GHHOB69", {name = "Шляпа Гэндальфа", price = 1009000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/wizet/all_class/hwn2016_pestering_jester/hwn2016_pestering_jester_heavy.mdl"})
a.scale = 1.08

a = New("SDWCM5", {name = "Сэндвич-маска", price = 50000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/sanvi/heavy/hw2013_horned_honcho/hw2013_horned_honcho.mdl"})
a.scale = 1

a = New("BBM1AA", {name = "Маска бейсбольного мяча", price = 1600000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/knuko/scout/dec2014_marauders_mask/dec2014_marauders_mask.mdl"})

a = New("EGGG1AS", {name = "Очки инженера", price = 1275000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/hdhut/all_class/dec16_readers_choice/dec16_readers_choice_engineer.mdl"})
a.scale = 1.05

a = New("SRH1GA", {name = "Гарнитура для стрельбы", price = 300000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/firag/all_class/bak_teufort_knight/bak_teufort_knight_engineer.mdl"})
a.scale = 1.05

a = New("AFGL1A", {name = "Афро + Очки", price = 850000, slot = SH_SLOT_HEAD, mdl = "models/player/dreys/demo/demo_afro.mdl"})

a = New("RBHD13A", {name = "Голова робота", price = 5000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/bukot/engineer/sf14_tiny_texan/sf14_tiny_texan.mdl"})
a.scale = 1.05

a = New("ARPDS12A", {name = "Наушники AirPods", price = 570000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/airbu/all_class/dec15_a_well_wrapped_hat/dec15_a_well_wrapped_hat_demo.mdl"})
a.scale = 1

a = New("BBH1AV", {name = "Шлем боевой птицы", price = 250000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/capta/soldier/sf14_the_battle_bird/sf14_the_battle_bird.mdl"})


a = New("DNC1AAG", {name = "Болван", price = 200000, slot = SH_SLOT_HEAD, mdl = "models/player/duncy/heavy/heavy_bill.mdl"})

a = New("SBAAZ13", {name = "Очень грустный мальчик", price = 975000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/cotra/spy/skullmask/skullmask.mdl"})
a.scale = 1.12

a = New("VHB1AFX", {name = "Очень счастливый мальчик", price = 975000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/cotra/spy/sf14_spy_facepeeler/sf14_spy_facepeeler.mdl"})
a.scale = 1.12

a = New("HRASG13", {name = "Большие наушники [Красные]", price = 365000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/items/all_class/beat_blasters/beat_blasters_pyro.mdl"})
a.scale = 0.95

a = New("CHB145S", {name = "Ковбойская шляпа [Коричневая]", price = 145000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/woodi/all_class/hw2013_leather_face/hw2013_leather_face_engineer.mdl"})

a = New("REGAA13", {name = "Защитные очки робо-инженера", price = 1275000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/fuvis/engineer/hwn2015_mechanical_engineer/hwn2015_mechanical_engineer.mdl"})
a.scale = 1.05

a = New("IDOGAY13", {name = "Шапка-коала", price = 500000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/coala/sniper/sf14_marsupial_man/sf14_marsupial_man.mdl"})
a.scale = 1.1

a = New("SFIGS16", {name = "Sci-Fi очки", price = 1550000, slot = SH_SLOT_EYES, mdl = "models/player/spaceboys_visor/scout/fwk_scout_3d.mdl"})

a = New("KFC56A", {name = "Ведро куриных крылышек", price = 3900000, slot = SH_SLOT_HEAD, mdl = "models/player/chcmg/scout/xms_scout_elf_hat.mdl"})
a.scale = 1.1

a = New("GFAZ134", {name = "Шляпа охотника", price = 1550000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/swums/sniper/fall2013_brimfull_of_bullets/fall2013_brimfull_of_bullets.mdl"})
a.scale = 1.05

--a = New("HRH13AZ", {name = "Тяжелый шлем спецназовца", price = 10000000, slot = SH_SLOT_HEAD, mdl = "models/player/hrtbl/demo/drinking_hat.mdl"})

a = New("JHSA13", {name = "Дорожный боров", price = 715000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hoges/spy/fall2013_superthief.mdl"})
a.scale = 1.1

a = New("AR51", {name = "ЗОНА 51", price = 195000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/zciso/all_class/fwk_cowboyhat/fwk_cowboyhat_engineer.mdl"})

a = New("PHJG14", {name = "Шляпа с пропеллером", price = 925000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/popel/all_class/horace_demoman.mdl"})

a = New("F5FI7MT", {name = "Sci-Fi шлем", price = 450000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hyhem/all_class/horace/horace_heavy.mdl"})

a = New("W5MUS1", {name = "Волнистые усы", price = 450000, slot = SH_SLOT_MOUTH, mdl = "models/workshop/player/waahs/engineer/hwn2015_western_beard/hwn2015_western_beard.mdl"})

a = New("AR51GL9", {name = "ЗОНА 51 Очки", price = 425000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/aeyer/all_class/hwn2016_spooktacles/hwn2016_spooktacles_demo.mdl"})

a = New("HAZ41A", {name = "Красный шлем", price = 500000, slot = SH_SLOT_HEAD, mdl = "models/player/vespa/spy/derby_hat.mdl"})

a = New("ADV69HAT", {name = "Шляпа для приключений", price = 225000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/canop/all_class/spr17_legendary_lid/spr17_legendary_lid_scout.mdl"})

a = New("69BD69", {name = "Водитель автобуса", price = 305000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/bussy/all_class/eotl_furcap/eotl_furcap_demo.mdl"})
a.scale = 1.05

a = New("AWRG1G", {name = "Стрела ", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/player/arows/spy/spy_spamara_beard.mdl"})
a.scale = 1.05

a = New("CBG1AZ", {name = "Картонные очки", price = 350000, slot = SH_SLOT_EYES, mdl = "models/workshop/player/spiff/scout/invasion_cadet_visor/invasion_cadet_visor.mdl"})

a = New("PH78PH", {name = "Кастрюля на голову", price = 425000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/potom/medic/dec2014_surgeons_shako/dec2014_surgeons_shako.mdl"})

a = New("CH1AGG", {name = "Шляпа командира", price = 420000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/comie/heavy/jul13_katyusha.mdl"})

a = New("RE71GL", {name = "Очки для чтения", price = 115000, slot = SH_SLOT_EYES, mdl = "models/workshop_partner/player/browl/all_class/tomb_readers/tomb_readers_demo.mdl"})

--[[ a = New("SLH1AKK", {name = "Солдатская шляпа", price = 666000, slot = SH_SLOT_HEAD, mdl = "models/workshop_partner/player/camoz/sniper/thief_sniper_hood/thief_sniper_hood.mdl"})
a.scale = 1.1--]] 

a = New("RUS1AAZ", {name = "Ушанка [Короткая]", price = 380000, slot = SH_SLOT_HEAD, mdl = "models/player/resto/heavy/heavy_ushanka.mdl"})
a.scale = 0.9

a = New("BH844G", {name = "Байкерский шлем", price = 650000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hellr/all_class/dec2014_copilot_2014/dec2014_copilot_2014_demo.mdl"})

a = New("GOD5AAF", {name = "Сломанные рога", price = 850000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_demo.mdl"})
a.scale = 0.9

a = New("OMG51HO", {name = "Длинные рога", price = 1000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_engineer.mdl"})
a.scale = 0.9

a = New("G45HORN", {name = "Козлиные рога", price = 950000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_heavy.mdl"})
a.scale = 0.9

a = New("G56FORN", {name = "Козлиные рога [Огненные]", price = 15450000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_heavy.mdl", material = "models/props_lab/cornerunit_cloud"})
a.scale = 0.9

a = New("R67FORN", {name = "Козлиные рога", price = 9500000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_heavy.mdl", material = "models/asapgaming/moneyprinter/lights_c"})
a.scale = 0.9

a = New("DEV17HOR", {name = "Рога сатаны", price = 975000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_medic.mdl"})
a.scale = 0.9

a = New("UNI135G", {name = "Рог единорога", price = 617000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_pyro.mdl"})

a = New("SLL6H", {name = "Маленькие рожки", price = 500000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_scout.mdl"})
a.scale = 0.9

a = New("DVL02A", {name = "Дьявольские рога", price = 775000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_sniper.mdl"})
a.scale = 0.95

a = New("MH1AMH", {name = "Безумные рога", price = 1000000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_soldier.mdl"})

a = New("SP5SA1", {name = "Заостренные рога", price = 745000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/hhorn/all_class/hw2013_all_skull_necklace/hw2013_all_skull_necklace_spy.mdl"})

a = New("DGBP1G", {name = "Рюкзак с собакой", price = 28000000, slot = SH_SLOT_BACK, mdl = "models/workshop/player/mcgin/demo/robo_demo_chest/robo_demo_chest.mdl"})

a = New("22USZ1", {name = "Ушанка [Длинная]", price = 452000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/warm5/all_class/dec16_woolen_warmer/dec16_woolen_warmer_demo.mdl"})

a = New("CLD41A", {name = "Длинный шарф", price = 2000000, slot = SH_SLOT_NECK, mdl = "models/workshop/player/scais/spy/sf14_spy_facepeeler.mdl"})
a.scale = 1.1

a = New("AZ51POT", {name = "Дуршлаг на голову", price = 650000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/funty/pyro/invasion_a_head_full_of_hot_air/invasion_a_head_full_of_hot_air.mdl"})

--a = New("AS2CI51Z", {name = "Sci-Fi Шлем спецназа", price = 1250000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/debre/all_class/bak_teufort_knight/bak_teufort_knight_heavy.mdl"})

a = New("P3R5TH", {name = "Пиратская шляпа", price = 451000, slot = SH_SLOT_HEAD, mdl = "models/player/minat/demo/demo_cap.mdl"})

a = New("WAA411G", {name = "Спасатель", price = 42000000, slot = SH_SLOT_BACK, mdl = "models/workshop/player/powat/scout/jul13_skater_boy/jul13_skater_boy.mdl"})
a.scale = 1.2

a = New("WR44RH", {name = "Кивер", price = 550000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/swatc/all_class/hwn2016_pestering_jester/hwn2016_pestering_jester_heavy.mdl"})
a.scale = 1.1

a = New("42HO4AT", {name = "Летняя шляпа", price = 285000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/tropi/all_class/fall17_scholar/fall17_scholar_demo.mdl"})

a = New("5WS5H5", {name = "Зимняя солдатская шапка", price = 442000, slot = SH_SLOT_HEAD, mdl = "models/workshop/player/witan/all_class/dec16_woolen_warmer/dec16_woolen_warmer_demo.mdl"})

a = New("WT31HAT", {name = "Еще одна шляпа ведьмы", price = 970000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/enchanted_hat.mdl"})
a.scale = 0.46

a = New("FS2H11H", {name = "Рыбья голова", price = 1500000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/fresh_fish_head.mdl"})
a.scale = 0.55

a = New("PC11SSC", {name = "Корона принцессы", price = 88850000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/pearlescent_crown.mdl"})
a.scale = 0.4

a = New("A51RAREA", {name = "ЗОНА 51", price = 1250000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/power_mask.mdl"})
a.scale = 0.5

a = New("S1M558", {name = "Sci-Fi Маска [Черная]", price = 963000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/power_mask_mki.mdl"})
a.scale = 0.5
Copy("S2M669", a, {name = "Sci-Fi Маска [Серая]", skin = 1})


a = New("NJH14", {name = "Шляпа ниндзя", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/squinja_mask.mdl"})
a.scale = 0.5

a = New("S1E55EH", {name = "Стальной шлем", price = 875000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/steel_helm.mdl"})
a.scale = 0.55


--[[ a = New("GL55WH", {name = "Радужный кепарик", price = 103000000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/cap/blowfish_newsie.mdl", material = "models/asapgaming/moneyprinter/lights_c"})
a.scale = 0.4

a = New("5GW5US", {name = "Радужная ушанка", price = 203250000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/cap/pilot_hat.mdl", material = "models/asapgaming/moneyprinter/lights_c"})
a.scale = 0.45--]] 

--[[ a = New("77C55F", {name = "Милая рыбка", price = 2900000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/anglerfish_mask.mdl"})
a.scale = 0.47--]] 

--[[ a = New("S87D6HM", {name = "Солдатский шлем", price = 1650000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/helmet/moist_ghillie_helmet.mdl"})
a.scale = 0.46--]] 
--[[ 
a = New("CR61NIG", {name = "Милый шлем робота", price = 1950000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/eye_of_justice.mdl"})
a.scale = 0.55--]] 

a = New("SEX6FISH", {name = "Сексуальная рыбка", price = 15000000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/fierce_fishskull.mdl"})
a.scale = 0.55

a = New("WL567M", {name = "Сварочная маска", price = 2925000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/salmon_run/welding_mask.mdl"})
a.scale = 0.5

a = New("2G0G1G9", {name = "2019 Очки", price = 30000000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/festival/new_years_glasses_dx.mdl"})
a.scale = 0.43

--[[ a = New("N7V71H", {name = "Шлем ночного видения", price = 1500000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/helmet/stealth_goggles.mdl"})
a.scale = 0.45--]] 

a = New("GL78WH", {name = "Светящиеся рога", price = 2300000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/lil_devil_horns_female.mdl", skin = 1})
a.scale = 0.4

--[[ a = New("BE71EM", {name = "Маска пчеловода", price = 20000000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/salmon_run/beekeeper_hat.mdl"})
a.scale = 0.4--]] 

a = New("A6RGBA", {name = "Вечеринка", price = 15000000, slot = SH_SLOT_NECK, mdl = "models/tomato/splatoon/gear/headgear/hero_mode/hero_headphones.mdl"})
a.scale = 0.5

--[[ a = New("CH61TR", {name = "Рождественская елка", price = 2000000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/festive_party_cone.mdl"})
a.scale = 0.58--]] 

a = New("G74AS31", {name = "Желтый противогаз", price = 1200000, slot = SH_SLOT_MOUTH, mdl = "models/tomato/splatoon/gear/headgear/mask/painter_mask.mdl"})
a.scale = 0.52

a = New("BR1445T", {name = "Армейский берет", price = 550000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/knit/special_forces_beret.mdl"})
a.scale = 0.42

a = New("1S69B11", {name = "Бандана с черепом [Черная]", price = 655000, slot = SH_SLOT_MOUTH, mdl = "models/tomato/splatoon/gear/headgear/mask/bandana.mdl"})
a.scale = 0.43

Copy("3S69B33", a, {name = "Бандана с черепом [Серая]", skin = 2})

--[[ a = New("161G54M", {name = "Военный противогаз", price = 6500000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/mask/gas_mask.mdl"})
a.scale = 0.5--]] 

--[[ a = New("W11AFG", {name = "Акваланг", price = 4000000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/snorkel_splash_goggles.mdl"})
a.scale = 0.43--]] 

a = New("FS5HH41", {name = "Рыбацкая шляпа", price = 325000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/patched_hat.mdl"})
a.scale = 0.47
Copy("FS5HH52", a, {name = "Рыбацкая шляпа [Черный]", skin = 1})
Copy("FS5HH63", a, {name = "Рыбацкая шляпа [Белый]", skin = 2})

a = New("H71CKH", {name = "Хоккейный шлем", price = 785000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/helmet/hockey_helmet.mdl"})
a.scale = 0.55

a = New("B161KH", {name = "Велосипедный шлем", price = 750000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/helmet/sports_helmet.mdl"})
a.scale = 0.4

a = New("E11D7G", {name = "Острый шлем", price = 895000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/festival/jetflame_crest.mdl"})
a.scale = 0.45

a = New("A69L7G", {name = "Инопланетные очки", price = 1725000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/festival/hivemind_antenna.mdl"})
a.scale = 0.43

a = New("S46DG41", {name = "Малиново-красные очки", price = 650000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/octoglasses.mdl"})
a.scale = 0.45

a = New("H621BP5", {name = "Веселая тыква", price = 450000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/festival/pumpkin_mask.mdl"})
a.scale = 0.55

a = New("4FH68", {name = "Футбольный шлем", price = 965000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/helmet/tackle_helmet.mdl"})
a.scale = 0.45

a = New("BBB87H", {name = "Шляпа с помпоном", price = 330000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/knit/bobble_hat.mdl"})
a.scale = 0.48

--[[ a = New("514PG", {name = "Очки пилота", price = 1755000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/pilot_goggles.mdl"})
a.scale = 0.4--]] 

--[[ a = New("RS4CS", {name = "Ретро очки", price = 345000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/retro_specs.mdl"})
a.scale = 0.4--]] 

a = New("C4SD5S", {name = "Круглые очки", price = 985000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/sv925_circle_shades.mdl"})
a.scale = 0.43

--[[ a = New("SW6GGG", {name = "Очки для плавания", price = 999999, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/swim_goggles.mdl"})
a.scale = 0.4--]] 

a = New("T48SDS", {name = "Зеркальные очки", price = 425000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/tinted_shades.mdl"})
a.scale = 0.41

a = New("5E478G", {name = "Крутые солнцезащитные очки", price = 832000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/double_egg_shades.mdl"})
a.scale = 0.44

--[[ a = New("M11NGS", {name = "Лунные очки", price = 1000000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/full_moon_glasses.mdl"})
a.scale = 0.4--]] 

a = New("H9R9G4", {name = "Очки в полуободке", price = 680000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/half_rim_glasses.mdl"})
a.scale = 0.43

a = New("KA18KA", {name = "18K Авиаторы", price = 800000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/eyewear/18k_aviators.mdl"})
a.scale = 0.45

--[[ a = New("785CBG", {name = "Крутые Мужские очки", price = 2000000, slot = SH_SLOT_EYES, mdl = "models/tomato/splatoon/gear/headgear/hero_mode/octoling_shades.mdl"})
a.scale = 0.4--]] 

a = New("7H7H7H7", {name = "Тепличная шляпа", price = 550000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/hothouse_hat.mdl"})
a.scale = 0.44

a = New("J8GL4H", {name = "Шляпа в стиле джунглей", price = 880000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/jungle_hat.mdl"})
a.scale = 0.45

a = New("M5TH5T", {name = "Шляпа всадника", price = 615000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/mountie_hat.mdl"})
a.scale = 0.45

--[[ a = New("CIHT", {name = "Походная шляпа", price = 985000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/camping_hat.mdl"})
a.scale = 0.4--]] 

a = New("B87KHT", {name = "Широкополая шляпа", price = 1250000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/bucket_hat.mdl"})
a.scale = 0.42

a = New("85BLH4", {name = "Шляпа-колокол", price = 875000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/bell_hat.mdl"})
a.scale = 0.43

a = New("3S4FH8", {name = "Шляпа-сафари", price = 958000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/safari_hat.mdl"})
a.scale = 0.45

a = New("6M6FED", {name = "Бандитская федора", price = 605000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/splash_mob_fedora.mdl"})
a.scale = 0.42

a = New("S1A7WH", {name = "Соломенная шляпа", price = 925000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/straw_boater.mdl"})
a.scale = 0.42

a = New("1A4DVH", {name = "Шляпа для приключений", price = 985000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/treasure_hunter.mdl"})
a.scale = 0.44

a = New("T4L9H9", {name = "Шляпа-тюльпан", price = 495000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/hat/tulip_parasol.mdl"})
a.scale = 0.45

a = New("7H4BAN", {name = "Бандана на голову", price = 953000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/salmon_run/workers_head_towel.mdl"})
a.scale = 0.44

a = New("DRWHT6", {name = "Шляпа художника", price = 657000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/npcs/jellyfish/drawing_hat.mdl"})
a.scale = 0.4

--[[ a = New("4F6MSK", {name = "Маска", price = 825000, slot = SH_SLOT_MOUTH, mdl = "models/tomato/splatoon/gear/headgear/mask/facemask.mdl"})
a.scale = 0.47--]] 

a = New("8W4HT1", {name = "Рабочий шлем", price = 895000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/npcs/jellyfish/work_helmet.mdl"})
a.scale = 0.44

a = New("7B7EA7R", {name = "Серьги-колокольчики", price = 1003000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/npcs/squid_sisters/callie_earrings.mdl"})
a.scale = 0.38

a = New("NAAN7VIL", {name = "Наковальня", price = 55000000, slot = SH_SLOT_HEAD, mdl = "models/mcmodelpack/entities/anvil.mdl"})
a.scale = 0.25

a = New("R3A45E", {name = "Серьги со стрелками", price = 1003000, slot = SH_SLOT_HEAD, mdl = "models/tomato/splatoon/gear/headgear/amiibo/octo_clip_ons.mdl"})
a.scale = 0.35

a = New("8LGHD9", {name = "Голова из Лего", price = 30000000, slot = SH_SLOT_HEAD, mdl = "models/gmod_tower/legohead.mdl"})

a = New("BGH894", {name = "Бургер", price = 50000000, slot = SH_SLOT_HEAD, mdl = "models/food/burger.mdl"})
a.scale = 2.5

--[[ a = New("7CH741", {name = "Конусообразная шляпа", price = 1000000, slot = SH_SLOT_HEAD, mdl = "models/props_junk/TrafficCone001a.mdl"})
a.scale = 0.7--]] 

a = New("7DR9G5", {name = "Круг из пончика", price = 12000000, slot = SH_SLOT_BACK, mdl = "models/noesis/donut.mdl"})
a.scale = 1.2

a = New("BO98HD", {name = "Голова бомба", price = 45000000, slot = SH_SLOT_HEAD, mdl = "models/dynamite/dynamite.mdl"})
a.scale = 1.2

a = New("7WM94H", {name = "Голова арбуз", price = 19000000, slot = SH_SLOT_HEAD, mdl = "models/props_junk/watermelon01.mdl"})
a.scale = 0.9

--[[ a = New("11C7GT", {name = "Сигарета", price = 850000, slot = SH_SLOT_MOUTH, mdl = "models/pissedmeoff.mdl"})
a.scale = 0.7--]] 

--donate


a = New("set1wings", {name = "Set 1: Крылья", price = 1, mdl = "models/stahilman/set1/wings/set1_wings.mdl", slot = SH_SLOT_BACK})
    a.scale = 0.45
	a.steamids = {
    ['STEAM_0:1:599543176'] = true,
    ['STEAM_0:0:432973651'] = true,
    ['STEAM_0:0:76016912'] = true
}

a = New("set1laurel", {name = "Set 1: Лавры", price = 1, slot = SH_SLOT_HEAD, mdl = "models/stahilman/set1/laurel/set1_laurel.mdl"})
a.scale = 0.75
a.steamids = {
    ['STEAM_0:1:599543176'] = true,
    ['STEAM_0:0:432973651'] = true,
    ['STEAM_0:0:76016912'] = true
}
