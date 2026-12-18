-- oink.industries
-- lua source: addons/hct_christmas_tree/lua/hct_config.lua
if SERVER then
	resource.AddWorkshop( "574929825" )  				-- This addon use Content for Xmas Tree http://steamcommunity.com/sharedfiles/filedetails/?id=574929825
end

--[[
	Sorry for my English.
]]

HXmasconfig = HXmasconfig or {}

--[[
								Models settings
]]

HXmasconfig.TreeModels = 								-- Random tree models
{
	"models/cloud/kn_xmastree.mdl",
}

HXmasconfig.PresentModels = 							-- Random present models
{
	"models/katharsmodels/present/type-1/big/present.mdl",
	"models/katharsmodels/present/type-1/big/present2.mdl",
	"models/katharsmodels/present/type-1/big/present3.mdl",
	"models/katharsmodels/present/type-2/big/present.mdl",
	"models/katharsmodels/present/type-2/big/present2.mdl",
	"models/katharsmodels/present/type-2/big/present3.mdl",
}



--[[
								Rarity and items settings
]]

HXmasconfig.RarityColor =								-- Rarity RGB color for print in chat
{ 
	["common"] 		= Color(176, 195, 217),
	["uncommon"] 	= Color(94, 152, 217),
	["rare"] 		= Color(75, 105, 255),
	["mystical"] 	= Color(136, 71, 255),
	["legendary"] 	= Color(211, 44, 230),
	["immortal"] 	= Color(228, 174, 57),
}

HXmasconfig.RarityRate =								-- Rarity rate. You can write any value. 
{ 														-- 	Example:
	["common"] 		= 50,								--	["common"] 		= 200,
	["uncommon"] 	= 25,								--	["uncommon"] 	= 100,
	["rare"] 		= 12,								--	["rare"] 		= 50,
	["mystical"] 	= 6,								--	["mystical"] 	= 24,
	["legendary"] 	= 3,								--	["legendary"] 	= 12,
	["immortal"] 	= 1,								--	["immortal"] 	= 6,
}

HXmasconfig.EntityItemsUse = false						-- Turn on EntityItems
HXmasconfig.EntityItems = {								-- Rarity by common, uncommon, rare, mystical, legendary, immortal. EntityItems by entity class. Name for chat print.
	{"common",		"m9k_ares_shrike",			"AK-47"},	-- For example defaults DarkRP weapon
	{"uncommon",	"m9k_fg42",		"Desert Eagle"},
	{"rare",		"m9k_minigun",	"FiveSeven"},
	{"mystical",	"m9k_m1918bar", 		"Glock"},
	{"legendary",	"m9k_m249lmg", 			"M42"},
	{"immortal",	"m9k_m60", 		"Mac-10"},
}




HXmasconfig.DrakRPMoneyUse = true						-- Turn on DarkRP money
HXmasconfig.DrakRPCurrencyUse = false					-- Currency DarkRP before value
HXmasconfig.DrakRPMoney = {								-- Rarity by common, uncommon, rare, mystical, legendary, immortal. Value. Name for chat print after value.
	{"common",		50000,		""},
	{"uncommon",	180000,		""},
	{"rare",		220000,		""},
	{"mystical",	350000,		""},
	{"legendary",	590000,		""},
	{"immortal",	860000,		""},
}

HXmasconfig.DrakRPDonateUse = true						-- Turn on DarkRP money
HXmasconfig.DrakRPDonate = {								-- Rarity by common, uncommon, rare, mystical, legendary, immortal. Value. Name for chat print after value.
	{"common",		"dcash", 5},						
	{"uncommon",	"dcash", 10},
	{"rare",		"dcash", 20},
	{"mystical",	"dcash", 30},
	{"legendary",	"dcash", 50},
	{"immortal",	"dcash", 100},
 	{"legendary",	"others", "prop_limit_15"},
	{"immortal",	"others", "perma_ammo"},
}



HXmasconfig.PointShop2ItemsUse = false					-- Turn on PointShop2 Items
HXmasconfig.PointShop2Items = {  						-- Rarity by common, uncommon, rare, mystical, legendary, immortal. PointShop2 items by print name.
	{"common",		"Шапка Сомбреро"},					-- For example defaults PointShop2 items
	{"common",		"Шапка Эльф"},
	{"common",		"Очки Протез глаза"},
	{"common",		"Checkout | Кепка оранжевая"},
	{"uncommon",	"Binco | Шляпа серая"},
	{"uncommon",	"Binco | Шапка красная"},
	{"uncommon",	"Payday | Маска пришелец"},
	{"uncommon",	"Vespucci | Маска синяя"},
	{"uncommon",	"Vespucci | Маска слоновая кость"},
	{"uncommon",	"Suburban | Кепка вишневая"},
	{"uncommon",	"Suburban | Шапка синяя"},
	{"uncommon",	"Binco | Очки"},
	{"uncommon",	"Suburban | Наушники розовые"},
	{"rare",		"Suburban | Очки коричневые"},
	{"rare",		"Ponsonbys | Шарф серый"},
	{"rare",		"Рюкзак Маленький серый"},
	{"rare",		"Рюкзак Средний коричневый"},
	{"rare",		"Рюкзак большой красный"},
	{"rare",		"След Патроны"},
	{"rare",		"След День"},
	{"rare",		"След Вода"},
	{"rare",		"Маска Котик"},
	{"rare",		"Маска Череп белая"},
	{"rare",		"След Сос"},
	{"rare",		"Маска Пакет черынй"},
	{"mystical",	"Ponsonbys | Очки фиолетовые"},
	{"mystical",	"Маска Ниндзя черная"},
	{"mystical",	"Маска Печенька"},
	{"mystical",	"Бандана"},
	{"mystical",	"Ponsonbys | Шляпа черно-красная"},
	{"legendary",	"Vape | Фруктовый"},
	{"legendary",	"Зима 2017 | Ключ обычный"},
	{"legendary",	"Зима 2017 | Ключ редкий"},
	{"legendary",	"Зима 2017 | Ключ очень редкий"},
	{"immortal",	"Нож Боуи | Пыльник"},
	{"immortal",	"Тычковые ножи | Оттенки серого"},
	{"immortal",	"Нож-бабочка | Пиксельный камуфляж «Лес»"},
}

HXmasconfig.PointShop2PointsUse = false					-- Turn on PointShop2 Points
HXmasconfig.PointShop2Points = {						-- Rarity by common, uncommon, rare, mystical, legendary, immortal. Value. Type, by "standard" or "premium". Name for chat print after value.
	{"common",		20,		"standard",		" Поинтов"},
	{"uncommon",	40,		"standard",		" Поинтов"},
	{"rare",		80,		"standard",		" Поинтов"},
	{"mystical",	160,	"standard",		" Поинтов"},
	{"legendary",	320,	"standard",		" Поинтов"},
	{"immortal",	640,	"standard",		" Поинтов"},
}

HXmasconfig.PointShopItemsUse = false					-- Turn on PointShop Items
HXmasconfig.PointShopItems = {  						-- Rarity by common, uncommon, rare, mystical, legendary, immortal. PointShop items id.
	{"common",		"afro"},							-- For example defaults PointShop items
	{"uncommon",	"bombhead"},
	{"rare",		"kleiner"},
	{"mystical",	"electric"},
	{"legendary",	"gravgun"},
	{"immortal",	"clockmask"},
}

HXmasconfig.PointShopPointsUse = false					-- Turn on PointShop Points
HXmasconfig.PointShopPoints = {							-- Rarity by common, uncommon, rare, mystical, legendary, immortal. Value. Name for chat print after value.
	{"common",		10,	" Pointshop points"},
	{"uncommon",	20,	" Pointshop points"},
	{"rare",		30,	" Pointshop points"},
	{"mystical",	40,	" Pointshop points"},
	{"legendary",	50,	" Pointshop points"},
	{"immortal",	60,	" Pointshop points"},
}

HXmasconfig.TTTCreditsUse = false						-- Turn on TTT Credits
HXmasconfig.TTTCredits = {								-- Rarity by common, uncommon, rare, mystical, legendary, immortal. Value. Name for chat print after value.
	{"common",		1,	" Credits"},
	{"uncommon",	2,	" Credits"},
	{"rare",		3,	" Credits"},
	{"mystical",	4,	" Credits"},
	{"legendary",	5,	" Credits"},
	{"immortal",	6,	" Credits"},
}

--[[
								Tree settings
]]

--[[ LATER
HXmasconfig.TreeCount = 1								-- Count of tree
HXmasconfig.TreeReSpawnServerTimeUse = true				-- If u want to respawn tree by SERVER time.
HXmasconfig.TreeReSpawnServerTime = {					-- Respawn by SERVER time. Check your SERVER TIME!!!!! Must be HH:MM
	"04:00", 
	"05:00", 
	"06:00"
}]]

HXmasconfig.TreeSpawnOnStartServer = true				-- If true tree spawn on server loading
HXmasconfig.TreeReSpawnTime = {1800, 5400}			-- Respawn every random {MIN, MAX}(seconds) time 
HXmasconfig.TreePresentDistance = 45 					-- Distance present to tree, 45 optimal for use present
HXmasconfig.TreeScale = 4								-- Tree model scale
HXmasconfig.TreeCollide = false							-- Tree collade 
HXmasconfig.TreeReSpawnNoPresents = false				-- If true respawn timer start if presents count under tree = 0. If false respawn by timer and remove presents under tree.
HXmasconfig.TreePresentCheckTime = 300					-- Tree check present in sphere(seconds), if present = 0 then start respawn timer

--[[
								Present settings
]]

HXmasconfig.PresentCountAllPlayers = true				-- Count of presents = All players count on the server in respawn tree moment
HXmasconfig.PresentCount = {15, 30}						-- Count of presents random {MIN, MAX}
HXmasconfig.PresentCountForOnePlayer = 1				-- Count of presents for one player. 0 = ∞ presents for one player
HXmasconfig.PresentCountForOnePlayerReload = true		-- If true reload the table with people who took present on respawn tree. If false reload by time.
HXmasconfig.PresentCountForOnePlayerReloadTime	= 60	-- Reload the table with people who took present time
HXmasconfig.PresentCountForOnePlayerErrorMsg 	= { "Вы можете взять только ", " подарок с одной елки" }		-- Error massage if player try to use present twice
HXmasconfig.PesentPesentPrintMsgOnUse = true			-- Switch for print massage for all players in chat
HXmasconfig.PesentPrintMsg 						= { "Игрок ", " нашел под елкой "}				-- Chat print example: Player NICK found under the tree AK-47

--[[
								Tree light settings
]]


HXmasconfig.Lights = true 								-- Turn on garland? 
HXmasconfig.LightsCount = 600							-- Count of the lights
HXmasconfig.LightsSize = 10								-- Size default 10 x 10
HXmasconfig.LightsMultipliedOnScale = true				-- Size in the multiplication tree scale
HXmasconfig.LightsTurns = 10							-- Turns around the tree
HXmasconfig.LightsDistance = 45							-- 45 optimal
HXmasconfig.LightsApex = 100							-- Apex of the tree
HXmasconfig.LightsChangeTime = 1						-- Lights colors change time, 1(seconds) - default
HXmasconfig.LightsRandomColor = true					-- If true Random color - Color(math.random(0,255),math.random(0,255),math.random(0,255)) 
HXmasconfig.LightsColor = 								-- If false, use table color
{
	Color(255, 255, 0),
	Color(255, 0, 0),
	Color(0, 0, 255),
	Color(0, 255, 0),
}

--[[
								Fireworks settings
]]

HXmasconfig.Fireworks = 								-- Table of fireworks{partical, sound}
{
	["red"]			= {"red_green_cone", 					"fireworks/firework_low.wav"},
	["blue"]		= {"firework_blue_small_main", 			"fireworks/firework_medium.mp3"},
	["white"]		= {"white_explosion_firework_main", 	"fireworks/firework_large.mp3"},
	["blue_red"]	= {"blue_red_main", 					"fireworks/firework_large.mp3"},
	["pink"]		= {"purple_pink_main", 					"fireworks/firework_large.mp3"},
	["yellow"]		= {"yellow_white_explosion_main", 		"fireworks/firework_large.mp3"},
}

HXmasconfig.FireworksOnSpawnTree = true					-- Fireworks on spawn tree
HXmasconfig.FireworksCountTree = 3						-- Counts of fireworks 
HXmasconfig.FireworksDelayTree = 5						-- Delay(seconds)
HXmasconfig.FireworksApexTree = {1000, 1500}			-- Random apex random {MIN, MAX}
HXmasconfig.FireworksTree = 							-- Table of fireworks for tree
{
	"red",
	"blue",
	"white",
	"blue_red",
	"pink",
	"yellow",
}

HXmasconfig.FireworksOnUsePresent = true				-- Fireworks on pick present
HXmasconfig.FireworksApexPresent = {1000, 1500}			-- Random apex random {MIN, MAX}
HXmasconfig.FireworksPresent =							-- Table of fireworks for present by rarity
{
	["common"] 		= "red",
	["uncommon"] 	= "blue",
	["rare"] 		= "white",
	["mystical"] 	= "blue_red",
	["legendary"] 	= "pink",
	["immortal"] 	= "yellow",
}

--[[
								Sound settings
]]

HXmasconfig.SoundOnUsePresent = true					-- Sound on pick present
HXmasconfig.SoundPresent =								-- Player sound on pick present by rarity
{ 
	"vo/npc/male01/gotone01.wav", "vo/npc/male01/gotone02.wav",
	"vo/npc/male01/fantastic01.wav", "vo/npc/male01/fantastic02.wav",
	"vo/coast/odessa/male01/nlo_cheer01.wav", "vo/coast/odessa/male01/nlo_cheer02.wav", "vo/coast/odessa/male01/nlo_cheer03.wav", "vo/coast/odessa/male01/nlo_cheer04.wav",
	"vo/npc/Barney/ba_laugh04.wav", "vo/npc/male01/yeah02.wav",
	"vo/npc/male01/likethat.wav",
	"vo/npc/male01/goodgod.wav",
}
