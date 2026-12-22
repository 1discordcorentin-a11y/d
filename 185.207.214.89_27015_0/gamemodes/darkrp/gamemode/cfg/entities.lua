-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/entities.lua
-- VIP +

rp.AddEntity("Телевизор [ВИП+]", {
  ent = "cinema_prop",
  model = "models/hunter/plates/plate2x3.mdl",
  price = 25000,
  max = 1,
  cmd = "buytvcinema",
  pocket = false,
  customCheck = function(pl) return pl:IsVIP() end,
})

rp.AddEntity("Аптечка [ВИП+]", {
	catagory = 'ВИП+',
	ent = "item_healthvial",
	model = "models/Items/HealthKit.mdl",
	price = 500,
	max = 1,
	cmd = "buyhil",
	pocket = false,
	customCheck = function(pl) return pl:IsVIP() end,
})

//rp.AddEntity("Картина", {
//	ent = "ent_picture",
//	model = "models/hunter/plates/plate1x1.mdl",
//	price = 1500,
//	max = 1,
//	cmd = "buyimage",
//	pocket = false,
//})

rp.AddEntity("Радио", {
	ent = "media_radio",
	model = "models/props_lab/citizenradio.mdl",
	price = 10000,
	max = 1,
	cmd = "buyradio",
	pocket = false,
})

rp.AddEntity("Броня [ВИП+]", {
	catagory = 'ВИП+',
	ent = "item_battery",
	model = "models/Items/battery.mdl",
	price = 500,
	max = 1,
	cmd = "buyar",
	pocket = false,
	customCheck = function(pl) return pl:IsVIP() end,
})


rp.AddEntity("Героин", {
	ent = "durgz_heroine",
	model = "models/katharsmodels/syringe_out/syringe_out.mdl",
	price = 400,
	max = 1,
	cmd = "buyitemdrugHeroine",
	allowed = {TEAM_NARKOS},
})

for _, drink in ipairs({
	{"beer", "Пивная станция", 4000},
	{"wine", "Винная бочка", 6000},
	{"whiskey", "Бутыль виски", 9000},
	{"vodka", "Бутыль водки", 7000},
}) do
	rp.AddEntity(drink[2], {
		ent = "rp_bar_" .. drink[1],
		model = "models/gmodrp/bar/" .. drink[1] .. "_station.mdl",
		price = drink[3],
		max = 1,
		cmd = "buybar" .. drink[1],
		allowed = {TEAM_BARTENDER},
		pocket = false,
	})
end

for _, supply in ipairs({
	{"beer", "Пивной кег · 4 порции", 440},
	{"wine", "Бочонок вина · 3 порции", 480},
	{"whiskey", "Запас виски · 4 порции", 1040},
	{"vodka", "Запас водки · 3 порции", 630},
}) do
	rp.AddEntity(supply[2], {
		ent = "rp_bar_supply_" .. supply[1],
		model = "models/gmodrp/bar/" .. supply[1] .. "_supply.mdl",
		price = supply[3],
		max = 3,
		cmd = "buybarsupply" .. supply[1],
		allowed = {TEAM_BARTENDER},
		pocket = false,
	})
end

--[[
	Давно уже не работает. Нет такого энтити в drugsmod, если вернуть, то
	при попытке покупки на весь сервер будет писать cmd этой команды
]]
-- rp.AddEntity("PSP", {
-- 	ent = "durgz_pcp",
-- 	model = "models/props_junk/popcan01a.mdl",
-- 	price = 350,
-- 	max = 1,
-- 	cmd = "buyitemdrugPSP",
-- 	allowed = {TEAM_NARKOS},
-- })

rp.AddEntity("Вода", {
	ent = "durgz_water",
	model = "models/props_junk/popcan01a.mdl",
	price = 5,
	max = 2,
	cmd = "buyitemdrugWater",
	allowed = {TEAM_NARKOS},
})

rp.AddEntity("LSD", {
	ent = "durgz_lsd",
	model = "models/smile/smile.mdl",
	price = 1250,
	max = 2,
	cmd = "buyitemdrugLSD",
	allowed = {TEAM_NARKOS},
})

rp.AddEntity("Ампула с вирусом", {
    ent = "death_ampule",
    model = "models/smile/smile.mdl",
    price = 500,
    max = 1,
    cmd = "buyampt",
    allowed = {TEAM_SHADOW2}
})

rp.AddEntity("Антидот", {
    ent = "death_antidote",
    model = "models/smile/smile.mdl",
    price = 500,
    max = 1,
    cmd = "buyantt",
    allowed = {TEAM_SHADOW2}
})

rp.AddEntity("Mushroom", {
	ent = "durgz_mushroom",
	model = "models/ipha/mushroom_small.mdl",
	price = 1250,
	max = 2,
	cmd = "buyitemdrugmushroom",
	allowed = {TEAM_NARKOS},
})

-- rp.AddEntity("Кокаин", {
--	ent = "durgz_cocaine",
--	model = "models/cocn.mdl",
--	price = 850,
--	max = 2,
--	cmd = "buyitemdrugcocaine",
--	allowed = {TEAM_NARKOS},
-- })

rp.AddEntity("Травка", {
	ent = "durgz_weed",
	model = "models/katharsmodels/contraband/zak_wiet/zak_wiet.mdl",
	price = 850,
	max = 2,
	cmd = "buyitemdrugweed",
	allowed = {TEAM_NARKOS},
})

rp.AddEntity("Кабель", {
    ent = "ch_bitminer_power_cable",
    model = "models/craphead_scripts/bitminers/utility/plug.mdl",
    price = 500,
    max = 12,
    --catagory = "Битмайнеры",
    cmd = "buypowercable",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Генератор", {
    ent = "ch_bitminer_power_generator",
    model = "models/craphead_scripts/bitminers/power/generator.mdl",
    price = 2500,
    max = 4,
    --catagory = "Битмайнеры",
    cmd = "buypowergenerator",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Солнечная панель", {
    ent = "ch_bitminer_power_solar",
    model = "models/craphead_scripts/bitminers/power/solar_panel.mdl",
    price = 3500,
    max = 4,
    --catagory = "Битмайнеры",
    cmd = "buysolarpanel",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Сумматор", {
    ent = "ch_bitminer_power_combiner",
    model = "models/craphead_scripts/bitminers/power/power_combiner.mdl",
    price = 1000,
    max = 3,
    --catagory = "Битмайнеры",
    cmd = "buypowercombiner",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Радиоизотопный термоэлектрический генератор", {
    ent = "ch_bitminer_power_rtg",
    model = "models/craphead_scripts/bitminers/power/rtg.mdl",
    price = 8000,
    max = 2,
    --catagory = "Битмайнеры",
    cmd = "buynucleargenerator",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Компьютер", {
    ent = "ch_bitminer_shelf",
    model = "models/craphead_scripts/bitminers/rack/rack.mdl",
    price = 10000,
    max = 2,
    --catagory = "Битмайнеры",
    cmd = "buyminingshelf",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Обновление «Охлаждение ур. 1»", {
    ent = "ch_bitminer_upgrade_cooling1",
    model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_1.mdl",
    price = 3000,
    max = 1,
    --catagory = "Битмайнеры",
    cmd = "buycooling1",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Обновление «Охлаждение ур. 2»", {
    ent = "ch_bitminer_upgrade_cooling2",
    model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_2.mdl",
    price = 4000,
    max = 1,
    --catagory = "Битмайнеры",
    cmd = "buycooling2",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Обновление «Охлаждение ур. 3»", {
    ent = "ch_bitminer_upgrade_cooling3",
    model = "models/craphead_scripts/bitminers/utility/cooling_upgrade_3.mdl",
    price = 6500,
    max = 1,
    --catagory = "Битмайнеры",
    cmd = "buycooling3",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Майнер", {
    ent = "ch_bitminer_upgrade_miner",
    model = "models/craphead_scripts/bitminers/utility/miner_solo.mdl",
    price = 2500,
    max = 2,
    --catagory = "Битмайнеры",
    cmd = "buysingleminer",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Обновление «RGB подсветка»", {
    ent = "ch_bitminer_upgrade_rgb",
    model = "models/craphead_scripts/bitminers/utility/rgb_kit.mdl",
    price = 5000,
    max = 1,
    --catagory = "Битмайнеры",
    cmd = "buyrgbkit",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Источник питания", {
    ent = "ch_bitminer_upgrade_ups",
    model = "models/craphead_scripts/bitminers/utility/ups_solo.mdl",
    price = 4000,
    max = 2,
    --catagory = "Битмайнеры",
    cmd = "buyupsupgrade",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Топливо", {
    ent = "ch_bitminer_power_generator_fuel",
    model = "models/craphead_scripts/bitminers/utility/jerrycan.mdl",
    price = 500,
    max = 2,
    --catagory = "Битмайнеры",
    cmd = "buygeneratorfuel",
    allowed = {TEAM_BITMINER}
})

rp.AddEntity("Бомба", {
	ent = "ent_timebomb",
	model = "models/weapons/w_c4_planted.mdl",
	allowed = {TEAM_MOB},
	price = 125000,
	max = 1,
	cmd = "buyitemsbomb",
})

rp.AddEntity("Верёвка для рук", {
	ent = "weapon_cuff_rope",
	model = "models/weapons/c_bugbait.mdl",
	price = 1500,	
	allowed = {TEAM_MOB, TEAM_MAFIA, TEAM_CYBER, TEAM_VOR, TEAM_VORS, TEAM_MOB, TEAM_NASILNIK, TEAM_EMAFIA, TEAM_MANIAK, TEAM_SLAVER, TEAM_SANSIK, TEAM_DURA, TEAM_REBECCA, TEAM_CHROMIUM},
	max = 2,
	cmd = "buyverevka",
})

rp.AddEntity("Денежный Принтер", {
    ent = "derma_printer",
    model = "models/phoenixprinters/dermaprinter.mdl",
    price = 5000,
    max = 3,
    cmd = "buyprinter",
    catagory = "Принтеры",
    allowed = {TEAM_MAFIA, TEAM_CYBER, TEAM_MOB, TEAM_EMAFIA, TEAM_VORS, TEAM_DURA, TEAM_REBECCA, TEAM_CHROMIUM, TEAM_TERROR, TEAM_KOKONA, TEAM_MADARA, TEAM_TERROR, TEAM_DURA, TEAM_MAFIOZI, TEAM_GHOSTZ, TEAM_THOR, TEAM_ZAHVAT},
    pocket = false
})

rp.AddEntity("Фотоапарат", {
	ent = "gmod_camera",
	model = "models/maxofs2d/camera.mdl",
	price = 1250,	
	max = 1,
	cmd = "buycamera",
})

rp.AddEntity("Кастрюля для мета", {
	catagory = 'Изготовка мета',
	ent = "eml_spot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 400,
	max = 4,
	cmd = "buyspot",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
})

rp.AddEntity("Верёвка", {
	ent = "ent_poop", 
	model = "models/props/cs_office/Snowman_arm.mdl", 
	price = 200, 
	max = 1, 
	cmd = "buyrope",
    pocket = false,
    onSpawn = function(self, pl)
    	self:Remove()    
    	pl:Give('weapon_cuff_rope')
	end
})


rp.AddEntity("Кастрюля для Фосфора", {
	catagory = 'Изготовка мета',
	ent = "eml_pot",
	model = "models/props_c17/metalPot001a.mdl",
	price = 400,
	max = 4,
	cmd = "buyp111212112t",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
})

rp.AddEntity("Соль", {
	catagory = 'Изготовка мета',
	ent = "eml_salt",
	model = "models/props_junk/garbage_milkcarton002a.mdl",
	price = 300,
	max = 4,
	cmd = "buysalt",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
})

rp.AddEntity("Вода", {
	catagory = 'Изготовка мета',
	ent = "eml_water",
	model = "models/props_junk/garbage_plasticbottle003a.mdl",
	price = 300,
	max = 2,
	cmd = "buywat",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
})
rp.AddEntity("Жидкая сера", {
	catagory = 'Изготовка мета',
	ent = "eml_sulfur",
	model = "models/props_lab/jar01b.mdl",
	price = 300,
	max = 2,
	cmd = "buysul",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
})

rp.AddEntity("Жидкий Йод", {
	catagory = 'Изготовка мета',
	ent = "eml_iodine",
	model = "models/props_lab/jar01b.mdl",
	price = 300,
	max = 2,
	cmd = "buysul1",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
	
})

rp.AddEntity("Кислота", {
	catagory = 'Изготовка мета',
	ent = "eml_macid",
	model = "models/props_junk/garbage_plasticbottle001a.mdl",
	price = 400,
	max = 4,
	cmd = "buyacid",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
	
})

rp.AddEntity("Емкость для кристального йода", {
	catagory = 'Изготовка мета',
	ent = "eml_jar",
	model = "models/props_lab/jar01a.mdl",
	price = 1000,
	max = 2,
	cmd = "buyjar",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
	
})


rp.AddEntity("Плита", {
	catagory = 'Изготовка мета',
	ent = "eml_stove",
	model = "models/props_c17/furnitureStove001a.mdl",
	price = 2500,
	max = 1,
	cmd = "buystove1",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
	
})

rp.AddEntity("Газ", {
	catagory = 'Изготовка мета',
	ent = "eml_gas",
	model = "models/props_c17/canister01a.mdl",
	price = 900,
	max = 1,
	cmd = "buygas",
	pocket = false,
	allowed = {TEAM_MATHMAKER},
	
})

-- Лицензия мэра

--[[rp.AddEntity("Лицензия на оружие", {
    ent = "weapon_licence",
    model = "models/props_lab/clipboard.mdl",
    price = 1000,
    max = 3,
    allowed = {TEAM_MAYOR},
    cmd = "license",
})]]

-- Раздатчики БР/ХП

rp.AddShipment("DESERT EAGLE", "models/weapons/w_pist_deagle.mdl", "ptp_cs_deagle", 110000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("FIVE SEVEN", "models/weapons/w_pist_fiveseven.mdl", "ptp_cs_fiveseven", 75000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("P90", "models/weapons/w_smg_p90.mdl", "ptp_cs_p90", 290000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("GLOCK", "models/weapons/w_pist_glock18.mdl", "ptp_cs_glock", 45000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("MP5", "models/weapons/w_smg_mp5.mdl", "ptp_cs_mp5", 165000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("MAC10", "models/weapons/w_smg_mac10.mdl", "ptp_cs_mac10", 290000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("P228", "models/weapons/w_pist_p228.mdl", "ptp_cs_p228", 70000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("USP", "models/weapons/w_pist_usp.mdl", "ptp_cs_usp", 60000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("Нож", "models/weapons/w_knife_t.mdl", "ptp_cs_knife", 65000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("SMG", "models/weapons/w_smg1.mdl", "weapon_smg1", 250000, 5, false, 10500, false, {TEAM_GUN})

rp.AddShipment("AR2", "models/weapons/w_irifle.mdl", "weapon_ar2", 200000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("FAMAS", "models/weapons/w_rif_famas.mdl", "ptp_cs_famas", 450000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("GALIL", "models/weapons/w_rif_galil.mdl", "ptp_cs_galil", 540000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("M3 SUPER 90", "models/weapons/w_shot_m3super90.mdl", "ptp_cs_pumpshotgun", 450000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("STEYR SCOUT", "models/weapons/w_snip_scout.mdl", "ptp_cs_scout", 600000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("Отмычка", "models/weapons/w_crowbar.mdl", "lockpick", 50000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("Кейпад Крякер", "models/weapons/w_c4.mdl", "keypad_cracker", 50000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("Leone Auto", "models/weapons/w_shot_xm1014.mdl", "ptp_cs_autoshotgun", 280000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("AWP", "models/weapons/w_snip_awp.mdl", "ptp_cs_awp", 660000, 5, false, 10500, false, {TEAM_GUN})
rp.AddShipment("AK-47", "models/weapons/w_rif_ak47.mdl", "ptp_cs_ak47", 430000, 5, false, 10500, false, {TEAM_GUN})


rp.AddShipment("Обычный vape (5 Watt)", "models/swamponions/vape.mdl", "weapon_vape", 500, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Шитсу vape (15 Watt)", "models/swamponions/vape.mdl", "weapon_vape_butterfly", 1500, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Фруктовый vape (50 Watt)", "models/swamponions/vape.mdl", "weapon_vape_juicy", 5500, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Американский vape (100 Watt)", "models/swamponions/vape.mdl", "weapon_vape_american", 15000, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Vape с травкой (250 Watt)", "models/swamponions/vape.mdl", "weapon_vape_hallucinogenic", 25000, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Лечебный Vape (550 Watt)", "models/swamponions/vape.mdl", "weapon_vape_medicinal", 45000, 10, false, 1050, false, {TEAM_VAPE})
rp.AddShipment("Золотой Vape (850 Watt)", "models/swamponions/vape.mdl", "weapon_vape_golden", 125000, 10, false, 1050, false, {TEAM_VAPE})

--rp.AddEntity("Раздатчик Брони", "armor_lab", "models/props_combine/suit_charger001.mdl", 5000, 4, "/buyarmorlab", TEAM_BMIDEALER, false)

hook.Call('rp.AddEntities', GAMEMODE)

-- Ammo
rp.AddAmmoType('Buckshot', 'Дробовичные патроны', 'models/Items/BoxBuckshot.mdl', 300, 25)
rp.AddAmmoType('buckshot', 'Дробовичные патроны', 'models/Items/BoxBuckshot.mdl', 300, 25)
rp.AddAmmoType('Pistol', 'Пистолетные патроны', 'models/items/357ammobox.mdl', 250, 25)
rp.AddAmmoType('357', 'Пистолетные патроны', 'models/items/357ammobox.mdl', 250, 25)
rp.AddAmmoType('smg1', 'ПП патроны', 'models/Items/BoxSRounds.mdl', 385, 100)
rp.AddAmmoType('Rifle', 'Автоматные патроны', 'models/Items/BoxSRounds.mdl', 525, 100)
rp.AddAmmoType('RPG_Round', 'РПГ снаряд', 'models/weapons/w_missile_closed.mdl', 1000, 1)
rp.AddAmmoType('pistol', 'Пистолетные патроны', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('SniperPenetratedRound', 'Снайперские Винтовки', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('Sniper Rifle', 'Снайперские Винтовки', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('SniperRound', 'Снайперские Винтовки', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('CombineCannon', 'Патроны для BFG', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('Blundergat', 'Патроны для Blundergat', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('smg1', 'СМГ Патроны', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('ar2', 'Тяжелое Оружие', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('SMG1', 'СМГ Патроны', 'models/Items/BoxBuckshot.mdl', 400, 40)
rp.AddAmmoType('357', 'Пистолетные патроны', 'models/items/357ammobox.mdl', 250, 25)




-- Copshop
--rp.AddCopItem("Щит", {
--	Price = 25000,
--	Weapon = "heavy_shield",
--	Model = "models/bshields/hshield.mdl"
--})
--
--rp.AddCopItem("Коробка патронов", {
--	Price = 500,
--	Model = "models/Items/BoxSRounds.mdl",
--	Callback = function(pl)
--		for k, v in ipairs(rp.ammoTypes) do
--			pl:GiveAmmo(120, v.ammoType, true)
--		end
--	end
--})
--
--rp.AddCopItem("C4", {
--	Price = 35000,
--	Model = "models/weapons/2_c4_planted.mdl",
--	Weapon = "weapon_c4"
--})
--
--
--
--rp.AddCopItem("Аптечка", {
--	Price = 250,
--	Model = "models/Items/HealthKit.mdl",
--	Callback = function(pl)
--		pl:SetHealth(100)
--	end
--})
--
--rp.AddCopItem("Броня", {
--	Price = 300,
--	Model = "models/props_junk/cardboard_box004a.mdl",
--	Callback = function(pl)
--		pl:SetArmor(100)
--	end
--})

