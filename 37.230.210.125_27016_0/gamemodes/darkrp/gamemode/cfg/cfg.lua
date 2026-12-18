-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/cfg.lua
﻿rp.cfg.StartMoney 		= 25000


rp.cfg.AdvertCost		= 100

rp.cfg.HungerRate 		= 4000 --1800

rp.cfg.DoorTaxMin		= 10
rp.cfg.DoorTaxMax		= 500
rp.cfg.DoorCostMin		= 100
rp.cfg.DoorCostMax 		= 2000

rp.cfg.unarestpriceMin  = 1000
rp.cfg.unarestpriceMax  = 5000

rp.cfg.PropLimit 		= 40

rp.cfg.RagdollDelete	= 60

rp.cfg.ChangeJobTime	= 1

-- Speed
rp.cfg.WalkSpeed 		= 180
rp.cfg.RunSpeed 		= 280

-- Printers
rp.cfg.PrintDelay 		= 200
rp.cfg.PrintAmount 		= 2500
rp.cfg.InkCost 			= 250

-- Hits
rp.cfg.HitExpire		= 600
rp.cfg.HitCoolDown 		= 300
rp.cfg.HitMinCost 		= 10000
rp.cfg.HitMaxCost 		= 1000000

-- Afk
rp.cfg.AfkDemote 		= (60*60)*1
rp.cfg.AfkPropRemove 	= (60*60)*1
rp.cfg.AfkDoorSell 		= (60*60)*1

-- Lotto
rp.cfg.MinLotto 		= 1000
rp.cfg.MaxLotto 		= 2000000

rp.cfg.LockdownTime 	= 600

rp.cfg.DefaultLaws 		= [[
Денежные Принтеры: Тюрьма
Нелегал: Тюрьма
Убийство, Взлом: Тюрьма
Оружие: Тюрьма]]

rp.cfg.LockdownSounds = 'npc/overwatch/cityvoice/f_confirmcivilstatus_1_spkr.wav'


rp.cfg.eventuser = {
	'STEAM_0:1:237227945',
	'STEAM_0:0:432973651',
	'STEAM_0:0:76016912',
	'STEAM_0:0:129298024'
}

rp.cfg.GroupWhiteListTool = {
	[1] = {"root"},
	[2] = {"vip","dmoderator","helper","trainee","dadmin","sadmind","moderator","admin","operator","sponsor","stadmin","globaladmin","superadmin","sudoroot","root"}
}

rp.cfg.BlockedTools = {
    ['rope']           = 1,
    ['physprop']       = 1,
    ['stacker']        = 2,
    ['slider']         = 1,
    ['advdupe2']       = 2,
    ['ballsocket_adv'] = 1,
    ['smartweld']    = 2,
    ['ballsocket']     = 1,
    ['balloon']        = 1,
    --['precision']      = 1,
    ['motor']          = 1,
    ['winch']          = 1,
    ['smartweld']      = 2,
    ['lamp']           = 1,
    ['pulley']         = 1,
    ['axis']           = 1,
    ['creator']        = 1,
	['wheel']          = 1,
	['muscle']         = 1,
	['thruster']       = 1,
	['paint']          = 1,
	--['nocollide']      = 1,
	['leafblower']     = 1,
	['hydraulic']      = 1,
	['finger']         = 1,
	['eyeposer']       = 1,
	['faceposer']      = 1,
	['emitter']        = 1,
	['elastic']        = 1,
	['dynamite']       = 1,
	['invis']          = 1,
	['playermodelizer'] = 1,
	['playercolorizer'] = 1,
	['nocollide_world'] = 1,
	['duplicator']     = 1,
	['hoverball']      = 1,
    ['poly']           = 1,
}


rp.cfg.DisallowDrop = {
	arrest_stick 	= true,
	door_ram 		= true,
	gmod_camera 	= true,
	gmod_tool 		= true,
	keys 			= true,
	med_kit 		= true,
	stunstick 		= false,
	unarrest_stick 	= false,
	weapon_keypadchecker = true,
	weapon_physcannon = true,
	weapon_physgun 	= true,
	weaponchecker 	= true,
	sent_tablet		= true,
	weapon_rpfists 	= true
}
rp.cfg.DefaultWeapons = {
	'weapon_physcannon',
	'weapon_rpfists',
	'weapon_physgun',
	'gmod_tool',
	'keys',
	'pocket'
}

rp.cfg.TextSrceenFonts = {
	'Tahoma'
}

-- Badmin Vars

rp.cfg.IDserv = "RP"

rp.cfg.AdminBase = {
	rp_downtown_tits_v2 = {
		Pos = Vector(-57, 97, 12656)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(2838, -5434, -139)
	},
	rp_danktown_gmrp = {
		Pos = Vector(2, -2035, -1129)
	},
	rp_bangclaw = {
		Pos = Vector(2401, 1913, 165)
	},
}

rp.cfg.AdminJail = {
	rp_downtown_tits_v2 = {
		Pos = Vector(-707, 1, 12224)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(-719, 313, 12288)
	},
	rp_danktown_gmrp = {
		Pos = Vector(525, -1197, -1124)
	},
	rp_bangclaw = {
		Pos = Vector(-1393, 1743, 203)
	},
}
-- Automated announcements
if (CLIENT) then
	rp.cfg.AnnouncementDelay = 300
	rp.cfg.Announcements = {
		'На сервере работает Авто донат F4 --> Донат, либо /upgrades в чат.',
        'Есть жалоба или вопрос? Напишите в чате @ и текст вашего сообщения. Жалоба активна 10 минут.',
        'Правила и банлист на нашем сайте: https://fastrp.ru',
        'Авторестарт в 4:00 по мск',
        'Дискорд канал нашего сервера: https://discord.gg/sNYa8vt',
		'Информация о промокодах в нашем дс: https://discord.gg/sNYa8vt'
	}
end




--baill macine
rp.cfg.BailMachines = {
rp_bangclaw = {
        [1] = {
			Pos = Vector(4001.195313, -895.773560, 140),
			Ang = Angle(-0, 0, -0),
		},
		[2] = {
			Pos = Vector(1106, 2670, 245),
			Ang = Angle(-0, 180, -0),
		},
},		
rp_downtown_v4c_v2 = {
		Pos = Vector(-2834.797852, -469.279388, 52.031250),
		Ang = Angle(0, 0, 0)
	},
rp_downtown_tits_v1 = {
		{
			Pos = Vector(-1488, -8, -95),
			Ang = Angle(-0, 90, -0),
		},
	},	

}


-- Cop shops
rp.cfg.CopShops = {
	rp_downtown_tits_v2 = {
		Vector(-1922, 232, -160),
		Angle(0, 40, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(-2834.797852, -469.279388, 52.031250),
		Ang = Angle(0, 0, 0)
	},
	rp_bangclaw = {
		Pos = Vector(4373, -805, 136),
		Ang = Angle(0, 180, 0)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(-1961.766602, 329.081421, -95.968750),
		Ang = Angle(0, 0, 0),
	},
}

-- Drug buyers
rp.cfg.DrugBuyers = {
	rp_downtown_tits_v2 = {
		Vector(932, -6636, -196),
		Angle(0, -131, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(50.963329, -2409.005615, -435.968750),
		Ang = Angle(0, 45, 0)
	},
	rp_bangclaw = {
		Pos = Vector(211, 1192, 106),
		Ang = Angle(0, 90, 0)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(2464.396973, 8346.344727, -129.463272),
		Ang = Angle(0, -90, 0),
	}
}

rp.cfg.GunBuyers = {
	rp_downtown_tits_v2 = {
		Vector(17, 4208, -196),
		Angle(0, -44, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(2146.662598, 2028.574463, -131.968750),
		Ang = Angle(0, -180, 0)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(-1676.720093, -415.155426, -132.96875),
		Ang = Angle(0, 90, 0),
	},
	rp_bangclaw = {
		Pos = Vector(56, 1207, 136),
		Ang = Angle(0, 90, 0)
	}
}

rp.cfg.MethBuyers = {
	rp_downtown_tits_v2 = {
		Vector(1496, 4210, -196),
		Angle(0, -137, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(2664.780273, -6205.109375, -129.968735),
		Ang = Angle(0, 90, 0)
	},
	
	rp_downtown_tits_v1 = {
		Pos = Vector(2399.969971, 8336.477539, -131.175842),
		Ang = Angle(0, -90, 0),
	},
	rp_bangclaw = {
		Pos = Vector(-800, 2120, -131),
		Ang = Angle(0, 90, 0)
	}
}

rp.cfg.org = {
	rp_bangclaw = {
		Pos = Vector(-1287, -1435, 136),
		Ang = Angle(0, 0, 0)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(3233.975830, 199.031250, -131.968750),
		Ang = Angle(0, 90, 0),
	}
	
}

rp.cfg.HitmanMenu = {
	rp_downtown_tits_v2 = {
		Vector(3619, 1932, -196),
		Angle(0, -136, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(-2935.308105, -2588.408936, -131),
		Ang = Angle(0, 60, 0)
	},
	rp_downtown_tits_v1 = {
		Pos = Vector(3479.032227, 199.031250, -131-64),
		Ang = Angle(0, 90, 0),
	},
	rp_bangclaw = {
		Pos = Vector(-1136, -541, 136),
		Ang = Angle(0, -90, 0)
	}
}

rp.cfg.NPC_Miner = {
	rp_downtown_tits_v2 = {
		Vector(-299, -1648, -710),
		Angle(0, -90, 0),
	},
	rp_danktown_gmrp = {
		Pos = Vector(-4129.406738, -1042.896973, -123.968750),
		Ang = Angle(0, -43, 0)
	},
	rp_bangclaw = {
		Pos = Vector(2802.968750, -3935.738281, -228.319870),
		Ang = Angle(0,180,0)
	}
}



-- Spawn
rp.cfg.SpawnDisallow = {
	prop_physics		= true,
	media_radio 		= true,
	media_tv 			= true,
	ent_textscreen 		= true,
	metal_detector		= true,
	gmod_light 			= true,
	gmod_lamp 			= true,
	derma_printer       = true,
	keypad 				= true,
	gmod_button 		= true,
	metal_detector		= true,
	ent_note		    = true,
	gmod_cameraprop 	= true
}

rp.cfg.Spawns = {
	rp_danktown_gmrp = {
		Vector(110.212761, -566.789917, -125.752632),
		Vector(1633.845703, 86.808685, 259.679138),
	},
	rp_downtown_tits_v1 = {
		Vector(3663, 1472, 111),
		Vector(2827, 221, -293),
	},
	rp_bangclaw = {
		Vector(-124.833389, -3080.005615, 90.205223),
		Vector(372.857483, -2400.031250, 207.958817),
	},
}


rp.cfg.disablenlr = {
    rp_bangclaw = {
		{
		    Vector(4777.704102, -1402.362549, 81.033447),
			Vector(3904.116943, -387.071594, 392.031250),
		},
		{   
 		    Vector(2085.943604, -4237.708008, -292.326233),
			Vector(2596.201660 , -3160.254150, 12.861234),
		}
	},
	rp_downtown_tits_v1 = {
		{
		    Vector(-1522.689209, -179.901550, -148.224411),
			Vector(-2489.312988, 1089.350586, 214.440430),
		},
		{   
 		    Vector(1087.968750, 2286.339355, -354.832489),
			Vector(812.552368 , 1377.917358, -238.716553),
		}
	},
}

rp.cfg.TeamSpawns = rp.cfg.TeamSpawns or {
	[game.GetMap()]= {}
}

rp.cfg.SpawnPos = rp.cfg.SpawnPos or {
	rp_danktown_gmrp = {
		Vector(882, -63, -132),
		Vector(1056, -59, -132),
		Vector(1382, -60, -132),
		Vector(657, -65, -132),
		Vector(435, -65, -132),
		Vector(238, -71, -132),
		Vector(221, -393, -132),
		Vector(438, -399, -132),
		Vector(660, -403, -132),
		Vector(911, -406, -132),
		Vector(1145, -409, -132),
		Vector(1328, -411, -132),
		Vector(1484, -410, -132),
	},
	rp_downtown_tits_v2 = {
		Vector(3104, -675, -204),
		Vector(3099, -803, -204),
		Vector(3098, -964, -204),
		Vector(3097, -1138, -204),
		Vector(3101, -1309, -204),
		Vector(3100, -1478, -204),
		Vector(3100, -1627, -204),
		Vector(3099, -1802, -204),
		Vector(3098, -1949, -204),
		Vector(3097, -2085, -204),
		Vector(3097, -2221, -204),
		Vector(3096, -2368, -204),
		Vector(3095, -2498, -204),
	},
	rp_downtown_tits_v1 = {
		Vector(3504, 313, -131),
		Vector(3167, 323, -131),
		Vector(3538, 644, -131),
		Vector(3579, 1208, -131),
		Vector(3130, 1126, -131),
		Vector(3070, 709, -131),
	},
	rp_bangclaw = {
		Vector(311, -2467, 105),
		Vector(311, -2546, 105),
		Vector(311, -2625, 105),
		Vector(311, -2704, 105),
		Vector(311, -2783, 105),
		Vector(311, -2862, 105),
		Vector(311, -2941, 105),
		Vector(311, -3020, 105),

		Vector(252, -2467, 105),
		Vector(252, -2546, 105),
		Vector(252, -2625, 105),
		Vector(252, -2704, 105),
		Vector(252, -2783, 105),
		Vector(252, -2862, 105),
		Vector(252, -2941, 105),
		Vector(252, -3020, 105),

		Vector(193, -2467, 105),
		Vector(193, -2546, 105),
		Vector(193, -2625, 105),
		Vector(193, -2704, 105),
		Vector(193, -2783, 105),
		Vector(193, -2862, 105),
		Vector(193, -2941, 105),
		Vector(193, -3020, 105),

		Vector(134, -2467, 105),
		Vector(134, -2546, 105),
		Vector(134, -2625, 105),
		Vector(134, -2704, 105),
		Vector(134, -2783, 105),
		Vector(134, -2862, 105),
		Vector(134, -2941, 105),
		Vector(134, -3020, 105),

		Vector(75, -2467, 105),
		Vector(75, -2546, 105),
		Vector(75, -2625, 105),
		Vector(75, -2704, 105),
		Vector(75, -2783, 105),
		Vector(75, -2862, 105),
		Vector(75, -2941, 105),
		Vector(75, -3020, 105),
	},
}


rp.cfg.Screens = {
	rp_danktown_gmrp = {
		{
			Pos = Vector(192.073532, -4152.112305, -119.182449),
			Ang = Angle(-0.022, 90.014, 89.862)
		},
		{
			Pos = Vector(1591.417725, -4824.032227, -121.144485),
			Ang = Angle(-0.005, -89.985, 90.055)
		},
		{
			Pos = Vector(3527.745605, -2360.010986, -117.471344),
			Ang = Angle(-0.004, 89.944, 89.983)
		},
		{
			Pos = Vector(-1505.300049, -471.399994, 57.555000),
			Ang = Angle(-0.000, -0.000, 90.000)
		}
	},
}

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
	},
	rp_danktown_gmrp = {
		Screen = {
			Pos = Vector(-1367.5, -4127, 223),
			Ang = Angle(0,180,90),
			Scale = 0.28
		},
		Projector = {
			BindModel = '*98',
			SoundOrigin = Vector(-1531, -3997, -2),
		},
	}
}


-- Jail
rp.cfg.WantedTime		= 600
rp.cfg.WarrantTime		= 300
rp.cfg.ArrestTime	 	= 300

rp.cfg.Jails = {
	rp_danktown_gmrp = {
		Vector(-3049.686768, 425.731720, 109.784523),
		Vector(-2190.339111, -209.641357, -149.744156),
	},
	rp_downtown_tits_v1 = {
		Vector(-2494, 1089, -160),
		Vector(-735, -903, 308),
	},
	rp_downtown_tits_v1 = {
		Vector(-2494, 1089, -160),
		Vector(-735, -903, 308),
	},
	rp_bangclaw = {
		Vector(5235, -175, -182),
		Vector(3530, -1572, 1924),
	},
}

rp.cfg.JailPos = {
	rp_danktown_gmrp = {
		Vector(-2954, 338, -12),
		Vector(-2736, 335, -12),
		Vector(-2513, 329, -12),
		Vector(-2292, 345, -12),
		Vector(-2289, 347, -156),
		Vector(-2521, 337, -156),
		Vector(-2738, 356, -156),
		Vector(-2952, 344, -155),
	},
	rp_downtown_tits_v1 = {
		Vector(-2422, 986, -95),
		Vector(-2242, 987, -95),
		Vector(-2070, 989, -95),
		Vector(-2203, 487, -95),
		Vector(-2358, 484, -95),
	},
	rp_bangclaw = {
		Vector(4330, -1040, 234),
		Vector(4158, -1040, 234),
		Vector(3990, -1040, 234),
	},
}

-- Dumpsters 
rp.cfg.Dumpsters = {
	rp_danktown_gmrp = {
        {Vector(-3473.023682, -621.017639, -164.129303), Angle(0, -90, 0)},
        {Vector(1837.878784, -2183.080566, -136.959793), Angle(0, 180, 0)},
        {Vector(2523.912354, -618.866028, -168.462128), Angle(0, 90, 0)},
        {Vector(2418.386475, 3345.247070, -169.337662), Angle(0, 0, 0)},
        {Vector(-613.626465, 1706.026367, -420.473206), Angle(0, 0, 0)},
		{Vector(693.275269, 2226.982178, -169.004654), Angle(0, -90, 0)},
		{Vector(2149.878906, 2097.086914, -168.408768), Angle(0, 180, 0)},
	},
	rp_downtown_tits_v1 = {
		{Vector(2589.805664, 4271, -171), Angle(0, -90, 0)},
		{Vector(2053, -1133, -170), Angle(0, 90, 0)},
		{Vector(-302, -1821, -170), Angle(0, 0, 0)},
		{Vector(464, -7100, -171), Angle(0, 90, 0)},
		{Vector(1490, 3716, -170), Angle(0, 90, 0)},
		{Vector(592, 7575, -171), Angle(0, -90, 0)},
	},
	rp_bangclaw = {
        {Vector(3546, -4113, 99), Angle(0, 0, 0)},
        {Vector(5478, -2608, 99), Angle(0, 180, 0)},
        {Vector(796, -1573, 99), Angle(0, -90, 0)},
        {Vector(-1206, -549, 100), Angle(0, -90, 0)},
        {Vector(730, 1217, 99), Angle(0, 0, 0)},
        {Vector(2536, 933, 92), Angle(0, 90, 0)},
    },
}

local hour = (60 * 60)
rp.cfg.PlayTimeRanks = {
	{'Новичок', 0},
	{'Опытный Новичок', (hour * 5)},
	{'Попрошайка', (hour * 10)},
	{'Ученик', (hour * 15)},
	{'Студент', (hour * 20)},
	{'Работяга', (hour * 25)},
	{'Задира', (hour * 30)},
	{'Уличный Хулиган', (hour * 35)},
	{'Ворюга', (hour * 40)},
	{'Кто-то', (hour * 45)},
	{'Опытный Игрок', (hour * 50)},
	{'Пистолетный Хулиган', (hour * 55)},
	{'Трудоголик', (hour * 60)},
	{'Солдат', (hour * 65)},
	{'Главарь', (hour * 70)},
	{'Заместитель Босса', (hour * 75)},
	{'Советник Босса', (hour * 80)},
	{'Уволенный', (hour * 85)},
	{'Да да я!', (hour * 90)},
	{'Скоро что-то будет', (hour * 95)},
	{'Босс', (hour * 100)},
	{'Я знаю все', (hour * 150)},
	{'Профессиональный Гражданин', (hour * 200)},
	{'Организатор', (hour * 250)},
	{'Токсичный', (hour * 300)},
	{'Оружейный Барон', (hour * 350)},
	{'Плакса', (hour * 400)},
	{'Рейдер', (hour * 420)},
	{'Плохой Рейдер', (hour * 450)},
	{'Миллиардер Больших денег', (hour * 500)},
	{'Юридически Отсталый', (hour * 550)},
	{'Незаконно Интеллектуальный', (hour * 600)},
	{'Анимешник', (hour * 650)},
	{'Хентайщик', (hour * 700)},
	{'БДСМ', (hour * 750)},
	{'Строитель', (hour * 800)},
	{'Опытный Строитель', (hour * 850)},
	{'Ниггер', (hour * 900)},
	{'Жопо-Горящий', (hour * 950)},
	{'400 IQ', (hour * 1000)},
	{'Да? и что?', (hour * 1100)},
	{'Чо?', (hour * 1200)},
	{'Дерьмо на Дерьме', (hour * 1300)},
	{'ЛоЛялист', (hour * 1400)},
	{'Вкусное Занятие', (hour * 1500)},
	{'Ламповый', (hour * 1600)},
	{'Детектив', (hour * 1700)},
	{'Святой', (hour * 1800)},
	{'Божественный', (hour * 1900)},
	{'2k', (hour * 2000)},
	{'Привет, я маленькая девочка ', (hour * 2500)},
	{'Что? Где я?', (hour * 3000)},
	{'Великий специалист', (hour * 9100)},
}

rp.cfg.weapontablez = {
	['Пистолеты'] = {
		'swb_357',
		'swb_deagle',
		'swb_fiveseven',
		'swb_glock18',
		'swb_p228',
		'swb_usp',
		--m9k_pistols
		'm9k_colt1911',
		'm9k_coltpython',
		'm9k_deagle',
		'm9k_glock',
		'm9k_usp',
		'm9k_hk45',         
		'm9k_m29satan',    
		'm9k_m92beretta',
		'm9k_luger',
		'm9k_ragingbull',
		'm9k_scoped_taurus',
		'm9k_remington1858',
		'm9k_model3russian',
		'm9k_model500',
		'm9k_model627',
		'm9k_sig_p229r',
		'm9k_tec9',
		'weapon_rpg',
	},
	['ПП'] = {
		'm9k_honeybadger',
		'm9k_bizonp19',
		'm9k_smgp90',
		'm9k_mp5',
		'm9k_mp7',
		'm9k_ump45',
		'm9k_usc',
		'm9k_vector',
		'm9k_magpulpdr',
		'm9k_mp40',
		'm9k_mp5sd',
		'm9k_mp9',
		'm9k_sten',
		'm9k_thompson',
		'm9k_uzi',
		'm9k_kac_pdw',
		--submachines
		'swb_p90',
		'swb_mp5',
		'swb_ump',
		'swb_mac10',
		'swb_tmp',
        },
	['Тяжелое оружие'] = {
		'swb_ak47',
		'swb_famas',
		'swb_galil',
		'swb_m249',
		'swb_m4a1',
		'swb_sg550',
		'swb_sg552',
		'swb_aug',
		-- shotgun
		'swb_m3super90',
		'swb_xm1014',
		-- sniper
		'swb_g3sg1',
		'swb_scout',
		'swb_awp',
		--m9k_srifle
		'm9k_winchester73',
		'm9k_acr',
		'm9k_ak47',
		'm9k_ak74',
		'm9k_amd65',
		'm9k_an94',
		'm9k_val',
		'm9k_f2000',
		'm9k_famas',
		'm9k_fal',
		'm9k_g36',
		'm9k_m416',
		'm9k_g3a3',
		'm9k_l85',
		'm9k_m14sp',
		'm9k_m16a4_acog',
		'm9k_m4a1',
		'm9k_scar',
		'm9k_vikhr',
		'm9k_auga3',
		'm9k_tar21',
		--m9k_sniper
		'm9k_aw50',
		'm9k_barret_m82',
		'm9k_m98b',
		'm9k_svu',
		'm9k_sl8',
		'm9k_intervention',
		'm9k_m24',
		'm9k_psg1',
		'm9k_remington7615p',
		'm9k_dragunov',
		'm9k_svt40',
		--m9k_pulemiti
		'm9k_ares_shrike',
		'm9k_fg42',
		'm9k_minigun',
		'm9k_m1918bar',
		'm9k_m249lmg',
		'm9k_m60',
		'm9k_pkm',
		--m9k_shotgun
		'm9k_m3',
		'm9k_browningauto5',
		'm9k_dbarrel',
		'm9k_ithacam37',
		'm9k_mossberg590',
		'm9k_jackhammer',
		'm9k_remington870',
		'm9k_spas12',
		'm9k_striker12',
		'm9k_usas',
		'm9k_1897winchester',
		'm9k_contender',
		'm9k_1887winchester'
	},
	['Дробовики'] = {
		--m9k_shotgun
		'm9k_m3',
		'm9k_browningauto5',
		'm9k_dbarrel',
		'm9k_ithacam37',
		'm9k_mossberg590',
		'm9k_jackhammer',
		'm9k_remington870',
		'm9k_spas12',
		'm9k_striker12',
		'm9k_usas',
		'm9k_1897winchester',
		'm9k_contender',
		'weapon_hegrenade',
		'm9k_1887winchester',
		'swb_m3super90',
		'swb_xm1014',
        },
	['Холодное оружие'] = {
                'csgo_bayonet_tiger',
		'csgo_butterfly_crimsonwebs',
		'csgo_butterfly_damascus',
		'csgo_butterfly_tiger',
		'csgo_huntsman_damascus',
		'csgo_huntsman_slaughter',
		'csgo_huntsman_tiger',
		'csgo_karambit_crimsonwebs',
		'csgo_karambit_fade',
		'csgo_karambit_tiger',
		'csgo_m9',
		'csgo_m9_crimsonwebs',
		'csgo_m9_damascus',
		'csgo_m9_fade',
		'swb_knife',
		'weapon_crowbar'
        },
	['Взрывчатка'] = {
		'weapon_c4',
		'weapon_hegrenade',
	},	
	['all'] = {},	
}

rp.cfg.allowedW = {
	['TEAM_CITIZEN'] 	= {'Пистолеты','Холодное оружие'},-- гражданин
	['TEAM_ADMIN'] 		= {''}, -- админ
	-- 
	['TEAM_HOBOKING'] 	= {'Пистолеты','Холодное оружие'}, -- глава бомж
	['TEAM_HOBO'] 		= {'Пистолеты','Холодное оружие'}, -- бомж
	-- Gov
	['TEAM_MAYOR'] 		= {'Пистолеты','Холодное оружие'},-- глава города
	['TEAM_POLICE'] 	= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'},
	['TEAM_CHIEF'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'},
	['TEAM_FBR'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, 
	['TEAM_SWAT'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, 
	['TEAM_SWATMED'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, 
	['TEAM_SWATSUP'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, 
	['TEAM_SWATSNIP'] 		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, 
	['TEAM_SWATLEADER'] = {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'},
	--
	['TEAM_VIPMANYAK'] = {'Холодное оружие'},  -- маньяк
	['TEAM_VIPHITMAN'] = {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- наемник вип
	['TEAM_MOBBOSS'] 	= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- глава мафы
	['TEAM_GANGSTER'] 	= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- мафа
	['TEAM_GANGSTERVIP']= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- мафа вип
	['TEAM_THIEF'] 		= {'Пистолеты','Холодное оружие','Взрывчатка'}, -- взломщик 
	['TEAM_THIEFPRO'] 	= {'Пистолеты','ПП','Холодное оружие','Взрывчатка'}, -- взломщик вип 
	['TEAM_GUN'] 		= {'Пистолеты','ПП','Холодное оружие'}, -- продавец оружия
	['TEAM_GUN1'] 		= {'Пистолеты','Дробовики','Холодное оружие'}, -- контрабандист
	['TEAM_BMIDEALER'] 	= {'Пистолеты','ПП','Холодное оружие','Взрывчатка'}, -- нелегальный торговец
	['TEAM_MOD'] 	    = {''}, -- модератор 
	['TEAM_DRUGMAKER'] 	= {'Пистолеты','Холодное оружие'}, -- гровер
	['TEAM_BARTENDER'] 	= {'Пистолеты','Дробовики','Холодное оружие'}, -- бармен
	['TEAM_COOK'] 	= {'Пистолеты','Холодное оружие'}, -- повар
	['TEAM_HITMAN'] 	= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- наемник
	['TEAM_SECURITY'] 	= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- охранник
	['TEAM_BANK'] 		= {'Пистолеты','Холодное оружие'}, -- банкир
	['TEAM_DOCTOR'] 	= {'Пистолеты','Холодное оружие'}, -- врач
	['TEAM_FREERUNNER'] = {'Пистолеты','Холодное оружие'}, -- трейсер
	['TEAM_WHORE'] 		= {'Пистолеты','Холодное оружие'}, -- проститутка
	['TEAM_PIMP'] 		= {'Пистолеты','ПП','Холодное оружие'}, -- сутенер
	-- ['TEAM_BANNED'] = {}, 
	['TEAM_FERMER']		= {'Пистолеты','Холодное оружие'},
	['TEAM_CAZINO']		= {'Пистолеты','Холодное оружие'},
	['TEAM_RADIO']		= {'Пистолеты','Холодное оружие'},
	['TEAM_DJ']		= {'Пистолеты','Холодное оружие'},
	['TEAM_VJ']		= {'Пистолеты','Холодное оружие'},
	['TEAM_KAR']		= {'Пистолеты','Холодное оружие'}, 
	['TEAM_SECURITYV']		= {'Пистолеты','ПП','Тяжелое оружие','Дробовики','Холодное оружие','Взрывчатка'}, -- вип охрана
	['TEAM_BISNES']		= {'Пистолеты','Холодное оружие'}, -- бизнесмен
	['TEAM_MATHMAKER']	= {'Пистолеты','Холодное оружие'}, -- варщик
	['TEAM_MATHMAKERVIP']= {'Пистолеты','ПП','Холодное оружие'}, -- варщик

	
}

rp.cfg.DisableTools = {"sent_light","eml_stove","sent_drug_bag","sent_charger","sent_battery","sent_pot","sent_seed","sent_soil","sent_water_loader","sent_water_pot","sent_water_tank","gambling_machine_spinwheel","media_radio","gambling_machine_basicslots","ent_picture","base_food","base_seed","derma_printer","spawned_shipment","gmrp_gifts","metal_detector","weed_plant","microwave","armor_lab","med_lab"}



