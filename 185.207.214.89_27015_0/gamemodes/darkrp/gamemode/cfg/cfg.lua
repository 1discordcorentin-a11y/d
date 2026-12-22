-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/cfg.lua
if SERVER then include("gmodrp_bridge/server/bootstrap.lua") end
rp.cfg.StartMoney 		= 15000
rp.cfg.OrgCost 			= 100000

rp.cfg.AdvertCost		= 100

rp.cfg.HungerRate 		= 1850

rp.cfg.DoorTaxMin		= 10
rp.cfg.DoorTaxMax		= 500
rp.cfg.DoorCostMin		= 100
rp.cfg.DoorCostMax 		= 2000

rp.cfg.PropLimit 		= 350


rp.cfg.RagdollDelete	= 60

rp.cfg.ChangeJobTime	= 20

rp.cfg.EventMasters = (SERVER and GmodRPBridge.Config.List("event_props") or {})

rp.cfg.EventMasterPropLimit = 1000

rp.cfg.PropLimitOverrides = {}

-- Speed
rp.cfg.WalkSpeed 		= 180
rp.cfg.RunSpeed 		= 315

-- Printers
rp.cfg.PrintDelay 		= 200
rp.cfg.PrintAmount 		= 500
rp.cfg.InkCost 			= 250

-- Hits
rp.cfg.HitExpire		= 600
rp.cfg.HitCoolDown 		= 300
rp.cfg.HitMinCost 		= 1000
rp.cfg.HitMaxCost 		= 50000

-- Afk
rp.cfg.AfkDemote 		= (60*60)*1
rp.cfg.AfkPropRemove 	= (60*60)*3
rp.cfg.AfkDoorSell 		= (60*60)*3

-- Lotto
rp.cfg.MinLotto 		= 1000
rp.cfg.MaxLotto 		= 1000000


-- Item Lab

rp.cfg.ItemLabMaxMetal		= 3

rp.cfg.ItemLabMetalPrice 	= 500

rp.cfg.ItemLabTimeFactor 	= 14

rp.cfg.CreditSale 		= ''
rp.cfg.CreditsURL 		= ''

rp.cfg.GroupURL 		= ''
rp.cfg.SteamURL         = ''
rp.cfg.SiteURL          = ''

rp.cfg.LockdownTime 	= 600

rp.cfg.DefaultLaws 		= [[
Денежные Принтеры: Тюрьма
Нелегал: Тюрьма
Убийство, Взлом: Тюрьма
Оружие: Тюрьма
Оскорбление госсов: Тюрьма]]

rp.cfg.LockdownSounds = 'komchas.mp3'
if SERVER then resource.AddFile('sound/komchas.mp3') end

rp.cfg.DisallowDrop = {
	weapon_bangun = true,
	arrest_stick 	     = true,
	door_ram 		     = true,
	gmod_camera 	     = true,
	gmod_tool 		     = true,
	keys 			     = true,
	med_kit 		     = true,
	pocket 			     = true,
	stunstick 		     = false,
	unarrest_stick 	     = false,
	weapon_keypadchecker = true,
	phone                = true,
	weapon_physcannon    = true,
	weapon_physgun 	     = true,
	weaponchecker 	     = true,
	weapon_fists 	     = true,
	itemstore_pickup     = true,
	heavy_shield		 = true,
	riot_shield  		 = true
}

rp.cfg.AdminWeapons = {
	'weapon_keypadchecker'
}

rp.cfg.DefaultWeapons = {
	'weapon_physcannon',
	'weapon_physgun',
	'gmod_tool',
	'phone',
	'keys',
	'itemstore_pickup',
	'weapon_fists'
}

rp.cfg.TextSrceenFonts = {
	"Tahoma"
}

-- Automated announcements
if (CLIENT) then

	local text = Color(255, 255, 255)
	local lime = Color(0, 255, 100)
	local orange = Color(255, 180, 10)

	rp.cfg.AnnouncementDelay = 120
	rp.cfg.Announcements = {
		//{text, "Хотите поддержать сервер? Нажмите: F6  или напишите /donate !"},
		//{text, "Наш сервер в Discord: https://discord.gg/ddaYdet9h6"},
		//{text, "Наша группа VK: https://vk.me/gmodrpdrp"},
		//{text, "Если вы хотите написать жалобу пропишите @ <Сообщение> и вам помогут! Не спамьте в ooc или advert!"},
		//{text, "Что бы открыть меню банды нажмите: С -> Банды"},
		//{text, "Включить вид от третьего лица можно на клавишу: F1"},
	}
end

-- Drug buyers
rp.cfg.DrugBuyers = {
	rp_downtown_sup_b5c = {
		Pos = Vector(-3004.500000, -1586.200073, -193.900009),
		Ang = Angle(0, 0, 0),
	},
	rp_bangclaw = {
		Pos = Vector(-463.250000, 461.250000, 72.843750),
		Ang = Angle(0.000, 136.571, 0.000),
	},
	rp_downtown_v4c_v2 = {
		Pos = Vector(-2279.300049, -154.300003, -195.968750),
		Ang = Angle(0, -90, 0),
	},
}
rp.cfg.DrugBuyers['rp_downtown_sup_b5c_night'] = rp.cfg.DrugBuyers['rp_bangclaw']


rp.cfg.CopShops = {
    rp_bangclaw = {
        Pos = Vector(4128, -640, 72),
        Ang = Angle(0, 0, 0)
    },
    rp_downtown_tits_v2 = {
        Pos = Vector(-1696.877563, 344.566833, 84.031250),
        Ang = Angle(0, -90, 0)
    },
}
rp.cfg.GunBuyers = {
    rp_bangclaw = {
        Pos = Vector(4251, -1119, 72),
        Ang = Angle(0, 90, 0)
    },
    rp_downtown_tits_v2 = {
        Pos = Vector(-1641.652344, 344.328583, 84.031250),
        Ang = Angle(0, -90, 0)
    },
}

rp.cfg.MethBuyers = {
    rp_bangclaw = {
        Pos = Vector(47.776630, 1203.029297, 136.031250),
        Ang = Angle(0, 48.169037, 0)
    },
    rp_downtown_tits_v2 = {
        Pos = Vector(4033.165283, 4190.826660, -131.968750),
        Ang = Angle(0, -140, 0)
    },
}

rp.cfg.HitmanMenu = {
    rp_bangclaw = {
        Pos = Vector(3885, -877, 72),
        Ang = Angle(0, 180, 0)
    },
    rp_downtown_tits_v2 = {
        Pos = Vector(-456.031250, -2358.399658, -131.968750),
        Ang = Angle(0, -180, 0)
    },
}


-- Spawn
rp.cfg.SpawnDisallow = {
	prop_physics		= true,
	ent_textscreen 		= true,
	metal_detector		= true,
	gmod_light 			= true,
	gmod_lamp 			= true,
	keypad 				= true,
	gmod_button 		= true,
	gmod_cameraprop 	= true
}

rp.cfg.Spawns = {
	rp_downtown_sup_b5c = {
		Vector(102, 422, -196), -- bottom upper left corner
		Vector(-3104.312500, 2990.656250, 293.406250),  -- top lower right corner
	},
	rp_bangclaw = {
	Vector(-1323.871948, -1385.331543, 273.726654),
	Vector(-1706.707031, -998.280640, 16.774708)
	},
	rp_downtown_v4c_v2 = {
		Vector(-1458.207153, -1125.442261, -189.593948),
		Vector(-2340.600098, -2010.300049, 466.449402),
	},
}
rp.cfg.Spawns['rp_downtown_sup_b5c_night'] = rp.cfg.Spawns['rp_bangclaw']

rp.cfg.TeamSpawns = rp.cfg.TeamSpawns or {
	[game.GetMap()]= {}
}

rp.cfg.SpawnPos = rp.cfg.SpawnPos or {
		rp_bangclaw = {
			Vector(-80, -2435, 74),
			Vector(50, -2435, 74),
			Vector(180, -2435, 74),
			Vector(290, -2435, 74),
			Vector(-50, -2530, 74),
			Vector(80, -2530, 74),
			Vector(210, -2530, 74),
			Vector(300, -2630, 74)
		},
}
rp.cfg.SpawnPos['rp_downtown_sup_b5c_night'] = rp.cfg.SpawnPos['rp_bangclaw']

-- Jail
rp.cfg.WantedTime		= 180
rp.cfg.WarrantTime		= 180
rp.cfg.ArrestTime	 	= 180

rp.cfg.Jails = {
	rp_downtown_sup_b5c = {
		Vector(-3057, -641, -200),
		Vector(-2198, 425, 200),
	},
	rp_bangclaw = {
		Vector(-5347, -1503, -336),
		Vector(5347, -55, 584),
	},
	rp_downtown_v4c_v2 = {
		Vector(-2513, 22, -210),
		Vector(-1994, 372, -38),
	},
}
rp.cfg.Jails['rp_downtown_sup_b5c_night'] = rp.cfg.Jails['rp_bangclaw']

rp.cfg.JailPos = {
	rp_bangclaw = {
		Vector(4330, -1040, 234),
		Vector(4158, -1040, 234),
		Vector(3990, -1040, 234),
	},
}

-- Dumpsters
rp.cfg.Dumpsters = {
	rp_bangclaw = {
		//{Vector(4254.531250, -3098.843750, 100.437500), Angle(0.000, 90.352, 0.000)},
		//{Vector(5227.375000, -4186.812500, 102.437500), Angle(0.000, 90.000, 0.000)},
		//{Vector(-1245.500000, -549.000000, 100.843750), Angle(0.000, -89.995, 0.000)},
		//{Vector(-474.093750, 1266.562500, 98.750000), Angle(0.000, 179.764, 0.000)}
	},
}
rp.cfg.Dumpsters['rp_downtown_sup_b5c_night'] = rp.cfg.Dumpsters['rp_bangclaw']

rp.cfg.Theaters = {
rp_downtown_tits_v1 = {
		Screen = {
			Pos = Vector(-1925, 2128, 100),
			Ang = Angle(0,0,90),
			Scale = 0.25
		},
		Projector = {
			Pos = Vector(-1833.575562, 1707, -131),
			Ang = Angle(-0.000, 185, -0.000),
		},
	}
}


local hour = (60 * 60)
rp.cfg.PlayTimeRanks = {

	{'Новичок', 0},
	{'Новичок v2', (hour * 5)},
	{'Как туда пройти', (hour * 10)},
	{'Учащийся', (hour * 15)},
	{'Ботан', (hour * 20)},
	{'Подросток', (hour * 25)},
	{'Скоро стану крутым', (hour * 30)},
	{'Знающий', (hour * 35)},
	{'Someone', (hour * 40)},
	{'Партизан', (hour * 45)},
	{'Сертифицированный', (hour * 50)},
	{'Любитель пистолетов', (hour * 55)},
	{'Бандитофобик', (hour * 60)},
	{'Солдат', (hour * 65)},
	{'Капо', (hour * 70)},
	{'Деловой', (hour * 75)},
	{'Консильере', (hour * 80)},
	{'Студент', (hour * 85)},
	{'мэн', (hour * 90)},
	{'Острый человек', (hour * 95)},
	{'Бамбукоед', (hour * 100)},
	{'Всезнайка', (hour * 150)},
	{'Профессионал', (hour * 200)},
	{'Активич', (hour * 250)},
	{'Токсик кид', (hour * 300)},
	{'С4 enjoyner', (hour * 350)},
	{'Олененок бэмби', (hour * 400)},
	{'Неваляшка', (hour * 420)},
	{'Плохой ездок', (hour * 450)},
	{'Большой кэш в кошельке', (hour * 500)},
	{'Легальный', (hour * 550)},
	{'Интелегентный интелегент', (hour * 600)},
	{'Бани хопэр', (hour * 650)},
	{'Читаюзер', (hour * 700)},
	{'Питомец наборных', (hour * 750)},
	{'Строитель', (hour * 800)},
	{'Сбитый кэмпер', (hour * 850)},
	{'нигар', (hour * 900)},
	{'Горевший', (hour * 950)},
	{'400 IQ', (hour * 1000)},
	{'Я пришел из небытья', (hour * 1100)},
	{'Опалоумевший', (hour * 1200)},
	{'Дабл фак', (hour * 1300)},
	{'Трай хардер', (hour * 1400)},
	{'Чем я занимаюсь в свой жизни', (hour * 1500)},
	{'Пикапер', (hour * 1600)},
	{'Детектив', (hour * 1700)},
	{'Мощный', (hour * 1800)},
	{'Ламборджини', (hour * 1900)},
	{'Дарк рпшкер', (hour * 2000)},
	{'Тёлка дрейн', (hour * 2500), ':heart:'},
	{'Педик', (hour * 3000)},
	{'Много времени', (hour * 3500)},
	{'Меня много кто знает', (hour * 4500)},
	{'Кто-нибудь остановите меня', (hour * 5000), ':star:'},
	{'Гоняю.', (hour * 5500)},
	{'Бигнейм', (hour * 6000)},
	{'Типичный гарисмодер', (hour * 6500)},
	{'Мистер роблокс', (hour * 7000)},
	{'Инженер', (hour * 7500)},
	{'Мистер пепси', (hour * 8000)},
	{'Это илон мэск?', (hour * 8500)},
	{'Про 9000!', (hour * 9000)},
	{'Вротердам', (hour * 9500)},
	{'эу вася че за аппарат', (hour * 10000), ':crown:'},
	{'дет инсайт', (hour * 11000)},
	{'афк мастер', (hour * 12000)},
	{'Corndogger', (hour * 13000)},
	{'обезьяна', (hour * 14000)},
	{'бананоед', (hour * 15000), ':gem:'},
	{'Сугар дэди', (hour * 16000)},
	{'Шалабол', (hour * 17000)},
	{'Плахой парниша', (hour * 18000)},
	{'глобал', (hour * 19000)},
	{'я натурал а вы геи', (hour * 25000), ':dumb:'},
	{'у меня нет личной жизни', (hour * 35000), ':smarked:'},

}

rp.cfg.Havygun = {"m9k_ithacam37","m9k_m1918bar","m9k_winchester73","m9k_acr","m9k_scar","m9k_m416","m9k_vikhr","m9k_auga3","m9k_tar21","m9k_amd65","m9k_ak74", "m9k_val","m9k_f2000","m9k_fal","m9k_jackhammer","m9k_remington7615p","m9k_psg1","m9k_ares_shrike","m9k_fg42","m9k_m249lmg","m9k_m3","m9k_browningauto5","m9k_spas12","m9k_m24","m9k_sl8","m9k_aw50","m9k_m60","m9k_pkm","m9k_svu","m9k_intervention","m9k_m98b","m9k_barret_m82","m9k_dragunov","m9k_svt40","m9k_1887winchester","m9k_usas","m9k_1897winchester","m9k_striker12","m9k_remington870","m9k_mossberg590","m9k_dbarrel","swb_ak47","swb_awp","swb_famas","swb_g3sg1","swb_galil","swb_m249","swb_m3super90","swb_m4a1","swb_sg550","swb_sg552","swb_aug","swb_scout","swb_xm1014","m9k_ak47","m9k_m4a1","m9k_g36","m9k_l85","m9k_m14sp","m9k_m16a4_acog","m9k_an94","m9k_g3a3","m9k_famas","swb_ak47","swb_awp","swb_famas", "swb_p90", "swb_g3sg1", "swb_galil", "swb_m249", "swb_m3super90", "swb_m4a1", "swb_sg550", "swb_sg552", "swb_aug", "swb_scout", "swb_xm1014"}
rp.cfg.Litegun = {"m9k_honeybadger","m9k_bizonp19","m9k_smgp90","m9k_mp5","m9k_mp7","m9k_ump45","m9k_usc","m9k_kac_pdw","m9k_vector","m9k_magpulpdr","m9k_mp40","m9k_mp5sd","m9k_mp9","m9k_sten","m9k_thompson","m9k_uzi"}
rp.cfg.Vzri = {"weapon_c4","weapon_hegrenade"}

rp.cfg.WeaponsLimit = {
    [1] = {"csgo_bayonet_tiger", "weapon_physcannon", "m9k_ak47", "m9k_an94", "m9k_famas", "m9k_g36", "m9k_g3a3", "m9k_l85", "m9k_m14sp", "m9k_ares_shrike", "m9k_fg42", "m9k_m249lmg", "m9k_colt1911", "m9k_coltpython", "m9k_usp", "m9k_m92beretta", "m9k_m3", "m9k_browningauto5", "m9k_spas12", "m9k_aw50", "m9k_sl8", "m9k_m24", "m9k_bizonp19", "m9k_smgp90", "m9k_ump45", "m9k_tec9", "weapon_vape", "swb_357", "swb_ak47", "swb_awp", "swb_deagle", "swb_famas", "swb_fiveseven", "swb_p90", "swb_g3sg1", "swb_glock18", "swb_mp5", "swb_galil", "swb_knife", "swb_m249", "swb_m3super90", "swb_m4a1", "swb_mac10", "swb_p228", "swb_sg550", "swb_sg552", "swb_aug", "swb_scout", "swb_tmp", "swb_usp", "swb_xm1014"},
	[2] = {"m9k_m3","m9k_browningauto5","m9k_spas12","csgo_bayonet_tiger","weapon_bugbait","weapon_physcannon","csgo_butterfly_crimsonwebs","csgo_butterfly_damascus","csgo_butterfly_tiger","csgo_huntsman_damascus","csgo_huntsman_slaughter","csgo_huntsman_tiger","csgo_karambit_crimsonwebs","csgo_karambit_fade","csgo_karambit_tiger","csgo_m9","csgo_m9_crimsonwebs","csgo_m9_damascus","csgo_m9_fade","weapon_ciga_cheap","weapon_ciga_blat","weapon_ciga_pachka_cheap","weapon_ciga_pachka_blat","weapon_ciga_pachka","weapon_ciga","m9k_1887winchester","m9k_1897winchester","m9k_acr","m9k_ak74","m9k_amd65","m9k_val","m9k_f2000","m9k_fal","m9k_m416","m9k_m16a4_acog","m9k_m4a1","m9k_scar","m9k_vikhr","m9k_tar21","m9k_auga3","m9k_m24","m9k_sl8","m9k_m1918bar","m9k_m60","m9k_pkm","m9k_ithacam37","m9k_mossberg590","m9k_jackhammer","m9k_remington870","m9k_striker12","m9k_winchester73","m9k_psg1","m9k_ares_shrike","m9k_fg42","m9k_m249lmg","m9k_aw50","m9k_m98b","m9k_svu","m9k_intervention","m9k_remington7615p","m9k_dragunov","m9k_svt40","m9k_contender","m9k_honeybadger","m9k_mp5","m9k_mp7","m9k_usc","m9k_kac_pdw","m9k_vector","m9k_magpulpdr","m9k_mp40","m9k_mp5sd","m9k_mp9","m9k_sten","m9k_thompson","m9k_uzi","weapon_medkit","itemstore_checker","itemstore_pickup","weaponchecker","weapon_shield","grabej","weapon_radio","weapon_taser","moneychecker","weapon_hegrenade","swb_ump","m9k_deagle","m9k_glock","m9k_hk45","m9k_m29satan","m9k_luger","m9k_ragingbull","m9k_scoped_taurus","m9k_model3russian","m9k_model500","m9k_model627","m9k_sig_p229r", "weapon_vape", "swb_357", "swb_ak47", "swb_awp", "swb_deagle", "swb_famas", "swb_fiveseven", "swb_p90", "swb_g3sg1", "swb_glock18", "swb_mp5", "swb_galil", "swb_knife", "swb_m249", "swb_m3super90", "swb_m4a1", "swb_mac10", "swb_p228", "swb_sg550", "swb_sg552", "swb_aug", "swb_scout", "swb_tmp", "swb_usp", "swb_xm1014"}
}

rp.cfg.RankWeapons = {
    	['stadmin'] = rp.cfg.WeaponsLimit[2],
	['globaladmin'] = rp.cfg.WeaponsLimit[2],
	['curator'] = rp.cfg.WeaponsLimit[2],
	['headcurator'] = rp.cfg.WeaponsLimit[2],
	['sudo-root'] = rp.cfg.WeaponsLimit[2],
}

-- для работы есть файл skill.lua
--[[
rp.skills = {}
rp.skills.SKILL_JAIL = {
	Name = 'Судью на мыло',
	Icon = 'icons/arrest.png',
 	Description = 'Уменьшен срок в тюрьме',
 	MaxLevel = 3,
 	Hooks = {
 		[0] = function() return rp.cfg.ArrestTime        end,
 		[1] = function() return rp.cfg.ArrestTime * 0.85 end,
 		[2] = function() return rp.cfg.ArrestTime * 0.7  end,
 		[3] = function() return rp.cfg.ArrestTime * 0.4  end
 	},
 	Price = {
 		[1] = 1000,
 		[2] = 5000,
 		[3] = 10000
 	}
}

rp.skills.SKILL_GIFT = {
	Name = 'Подарки',
	Icon = 'icons/7291aff5ef1195c9f2cfc18f04e62f2d.png',
	Description = 'x2 Шанс выпадения рпг из подарка',
	Hooks = {
		[0] = function() return 20 end,
		[1] = function() return 40 end,
		[2] = function() return 60 end,
		[3] = function() return 80 end,
	},
	Price = {
		1000,
		5000,
		10000
	}
}

rp.skills.SKILL_HACK = {
	Name = 'Хацкер',
	Icon = 'icons/3b632862e9e25b795d2e6421120990d7.png',
	Description = 'x2 Скорость взлома кейпада',
	MaxLevel = 4,
	Hooks = {
		[0] = function() return 1 end,
		[1] = function() return 0.5 end,
		[2] = function() return 0.35 end,
		[3] = function() return 0.2 end,
	},
	Price = {
	[1]	= 1000,
	[2]	= 3000,
	[3] = 6000,
	[4] = 9000
	}
}
--[[
rp.skills.SKILL_LOCKPICK = {
	Name = 'Домушник',
	Icon = 'icons/6bf0e0ad5c8fa28d306d91c6a82fa1d4.png',
 	Description = 'Экстра-скорость взлома',
 	MaxLevel = 3,
 	Hooks = {
 		[0] = function() return 1                  end,
 		[1] = function() return 0.8                end,
 		[2] = function() return 0.75               end,
 		[3] = function() return 0.65               end
 	},
 	Price = {
 		[1] = 1000,
 		[2] = 5000,
 		[3] = 10000
 	}
}

--я примерно понял как это делать но я тупой
rp.skills.SKILL_HACK = {
	Name = 'Хакер',
	Icon = 'icons/6bf0e0ad5c8fa28d306d91c6a82fa1d4.png',
	Description = 'Скорость взлома кейпада',
	MaxLevel = 4,
	Hooks = {
		[0] = function() return 1 end,
		[1] = function() return 0.5 end,
		[2] = function() return 0.35 end,
		[3] = function() return 0.2 end,
	},
	Price = {
	[1]	= 1000,
	[2]	= 3000,
	[3] = 6000,
	[4] = 9000
	}
}

rp.skills.SKILL_SCAVENGE = {
	Name = 'Мусоршик',
	Icon = 'icons/6bf0e0ad5c8fa28d306d91c6a82fa1d4.png',
	Description = 'Увиличивает шанс выподения',
	Hooks = {
		[0] = function() return 20 end,
		[1] = function() return 40 end,
		[2] = function() return 60 end,
		[3] = function() return 80 end,
	},
	Price = {
		1000,
		5000,
		10000
	}
}

rp.skills.SKILL_HUNGER = {
	Name = 'большой живот',
	Icon = 'sup/gui/skills/hunger.png',
	Description = 'В вас будет вмешатся много еды',
	Hooks = {
		[0] = function(hunger) return  100 end,
		[1] = function(hunger) return 125 end,
		[2] = function(hunger) return 150 end,
		[3] = function(hunger) return 175 end,
		[4] = function(hunger) return 200 end,
	},
	Price = {
		1000,
		5000,
		10000,
		15000
	}
}


rp.skills.SKILL_FALL = {

	Name = 'Лёгкие ноги',
	Icon = 'sup/gui/skills/fall.png',
	Description = 'маленький урон от падения',
	Hooks = {
	--	[0] = function(damage) return damage end,
	--	[1] = function(damage) return damage * 0.9 end,
	--	[2] = function(damage) return damage * 0.85 end,
	--	[3] = function(damage) return damage * 0.8 end,
	},
	Price = {
    [1] = 500,
	[2] = 2500,
	[3] = 5000,
	}
}
--]]


rp.cfg.DeathTypes = {}

local function newType(name) local id = table.insert(rp.cfg.DeathTypes, name) rp.cfg.DeathTypes[name] = id return id end

rp.cfg.DeathTypeStrings = {

	[newType('Default')]		= 'You are dead',

	[newType('Bounty')]			= 'You were killed for a bounty',

	[newType('Falling')]		= 'You fell to your death',

	[newType('Goomba')]			= 'You were freakin\' stomped!',

	[newType('Murder')]			= 'You were murdered',

	[newType('Hunger')]			= 'You starved to death',

	[newType('Overdose')]		= 'You overdosed',

	[newType('Suffocation')]	= 'You died from suffocation',

	[newType('Strangled')]		= 'Your wind pipe has collapsed.',

	[newType('STD')]			= 'You died from a disease',

	[newType('Heroin')]			= 'Addiction is a disease',

	[newType('Suicide')]		= 'You took the easy way out',

	[newType('Burgatron')]		= 'You got eaten.. mmm, tasty!',

	[newType('Bleach')]			= 'Tide pods are better',

	[newType('Methhead')]		= 'Dirty meth heads got ya',

	[newType('Zombie')]			= 'A victim to the undead..',

	[newType('CopSuicide')]		= 'Suicide by cop.. Very Brave..',

	[newType('AntlionGuard')]	= 'Crushed by the Antlion Guard. Ouch.',

	[newType('VOCID-20')]		= 'Should have social distanced!'

}


for _, config in pairs(rp.cfg) do
	if istable(config) and config.rp_bangclaw then
		config.rp_bangclaw_micvol = config.rp_bangclaw
	end
end

if SERVER then resource.AddWorkshop("3826025559") end

