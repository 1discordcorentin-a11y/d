-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/config.lua
local carsmaps = {
	"california",
	"downtown_tits",
	"downtown_v4",
	"evocity",
	"gm_construct",
	"nycity",
	"paralake",
	"retribution",
	"rockford",
	"southside",
	"test_framework",
}
GM.Config.cars = true
for carmap in ivalues(carsmaps) do
	if game.GetMap():lower():find(carmap, nil, true) then
		GM.Config.cars = true
		break
	end
end

GM.Config.classicPlayerModels = true

-- Lowercase model path -> bodygroup name. Any occupied listed NXShop slot hides the group.
GM.Config.wearBodygroups = {
	["models/nxserv/player/fire_m03.mdl"] = {
		helmet = {slots = {hat = true}, shown = 0, hidden = 1},
	},
}

-- Set to false to allow minigame registration anywhere, or true to require map bus stops on every map.
GM.Config.minigameBusStopRegistration = game.GetMap():lower():find("rockford", 1, true) ~= nil

-- Entity classes exempt from forced freezing on spawn and physgun drop, and allowed to unfreeze.
GM.Config.unfreezeWhitelist = {
	gmod_balloon = true,
}

-- Anti-spawn grief: time values are in seconds.
GM.Config.antiSpawnGrief = {
	recentDeathWindow = 180, -- Window for counting deaths at a spawn.
	spawnDeathWindow = 60, -- Count deaths within this time after spawning.
	deathThreshold = 5, -- Deaths required to block a spawn.
	spawnCooldown = 300, -- Spawn block duration.
}

GM.Config.elections = {
	termTime = 45 * 60,
	maxPerDay = 3,
	fastVotes = false
}

GM.Config.elections.registrationTime = GM.Config.elections.fastVotes and 5 or 2 * 60
GM.Config.elections.votingTime = GM.Config.elections.fastVotes and 20 or 2 * 60
GM.Config.elections.shortVotingTime = GM.Config.elections.fastVotes and 10 or 1 * 60
GM.Config.elections.botsVote = false
GM.Config.elections.botsRegister = false

-- Fraction of the catalog price refunded when selling owned transport.
GM.Config.carSellMultiplier = 0.5
GM.Config.helicopterSellMultiplier = 0.1
GM.Config.paintprice = 1500
GM.Config.partsprice = 15000
GM.Config.car_lods = true

GM.Config.locale = nxserv.region_lang

GM.Config.serviceCarSkins = {
	police = {
		transittdm = {
			ru = "models/tdmcars/ford_transit/transit_police_ru",
			en = "models/tdmcars/ford_transit/transit_police_en",
		},
		bmwm5e60tdm = {
			ru = "models/tdmcars/bmwm5e60/e60_police_ru",
			en = "models/tdmcars/bmwm5e60/e60_police_en",
		},
	},
	medic = {
		transittdm = {
			ru = "models/tdmcars/ford_transit/transit_ambulance_ru",
			en = "models/tdmcars/ford_transit/transit_ambulance_en",
		},
	},
}

function DarkRP.ApplyServiceCarSkin(ent, carName, teamId)
	local service = teamId == TEAM_POLICE and "police" or teamId == TEAM_MEDIC and "medic"
	local skins = service and DarkRP.Config.serviceCarSkins[service][carName]
	if skins then ent:SetSubMaterial(0, skins[DarkRP.Config.locale] or skins.en) end
end

GM.Config.joblimitmul = 1

if GM.Config.locale == "en" then
	GM.Config.joblimitmul = 2
end

GM.Config.printerServiceEnabled = true
GM.Config.halloween = server.halloween
GM.Config.Winter = server.winter
GM.Config.mediaPlayerEnabled = server.mediaPlayerEnabled
GM.Config.printerOnlyGangsters = false
GM.Config.classicPrinterDuration = true

GM.Config.electricity = {
	generatorTankDuration = 30 * 60, -- Seconds per full tank.
	maxDevicesPerSocket = 4,
	cableLength = 256, -- Maximum distance between socket and device, in Source units.
	cableForceLimit = 3000, -- Physics force limit for breaking the server rope; zero disables force breaks.
}

-- Traffic fines: money in kr, durations in seconds, distances in Source units.
GM.Config.TrafficFines = {
	SpeedLimit = 70, -- Default until changed by the mayor (km/h).
	Amount = 3000,
	Lifetime = 2 * 24 * 60 * 60,
	IssueGrace = 20 * 60,
	JoinGrace = 30 * 60,
	CheckInterval = 10,
	VehicleCooldown = 60,
	RadarCooldown = 2,
	RadarRange = 5400,
	NoticeDuration = 6,
	terminalCooldown = 1,
	terminalDistance = 128,
	receiptDuration = 6,
}

-- Halloween

GM.Config.zombieReward = 50
GM.Config.antlionReward = 400
GM.Config.carkillReduction = 0.25

--[[-------------------------------------------------------------------------
Hitmenu module
---------------------------------------------------------------------------]]
-- The minimum price for a hit
GM.Config.minHitPrice = 1000
-- The maximum price for a hit
GM.Config.maxHitPrice = 50000

GM.Config.minHitPriceJob = {}

--[[-------------------------------------------------------------------------
Hungermod module
---------------------------------------------------------------------------]]
GM.Config.hunger = true

darkrp.StockSettings = {
	npc_trader_food = {maxstock = 3, restock = 10 * 60},
	npc_trader_ammo = {maxstock = 2, restock = 5 * 60},
	npc_trader_lockpick = {maxstock = 1, restock = 20 * 60},
	npc_trader_radio = {maxstock = 1, restock = 20 * 60},
	npc_trader_extinguisher = {maxstock = 1, restock = 20 * 60},
	npc_trader_fuel = {maxstock = 1, restock = 20 * 60},
	npc_trader_pistol = {maxstock = 1, restock = 20 * 60},
	npc_trader_crt = {maxstock = 1, restock = 20 * 60},
	npc_trader_power_strip = {maxstock = 1, restock = 20 * 60},
	npc_trader_generator = {maxstock = 1, restock = 20 * 60},

	money_printer_package = {
		maxstock = 4,
		restock = 20 * 60,
	},

	life = {
		maxstock = 2,
		restock = 8 * 60,
		networked = true,
	},

	mayor_limit = {
		maxstock = GM.Config.elections.maxPerDay,
		restock = math.Round(24 / GM.Config.elections.maxPerDay * 60 * 60),
		networked = true,
	},

	demote = {
		maxstock = 1,
		restock = 5 * 60,
	},

	shop_resource = {
		maxstock = 4,
		restock = 5 * 60,
	},

	-- cooldowns against hacks
	dropammo = {
		maxstock = 50,
		restock = 120,
	},

	spawncar = {
		maxstock = 10,
		restock = 10,
	},
}

GM.Config.gangMinMembers = 2
GM.Config.busClass = "bustdm"


-- Hide unfamiliar names on nametags, in chat and voice. Coworkers know each other without a face introduction.
GM.Config.hideUnknownNames = true
-- Mutual gaze requires a clear line between the players' eyes.
GM.Config.faceNameRange = 175 -- Maximum eye-to-eye distance in Source units.
GM.Config.faceNameHalfAngle = 45 -- Degrees from each player's aim direction (half the cone width).
-- Seconds of mutual gaze needed to recognize a name (minimum 0.25).
GM.Config.faceNameDuration = 2.5
GM.Config.faceNameResetOnInterrupt = false -- false: pause progress until the same players make eye contact again.
GM.Config.faceNameCheckInterval = 0.25 -- Seconds between server checks during mutual gaze.
-- Returning within this distance resets the forgetting timer; looking at each other is not required.
GM.Config.faceNameMemoryRange = 2048 -- Distance between player positions in Source units.
GM.Config.faceNameForgetAfter = 240 -- Consecutive seconds outside the memory range.

-- allowrpnames - Allow Players to Set their RP names using the /rpname command.
GM.Config.allowrpnames 					= true
-- allowvnocollide - Enable/disable the ability to no-collide a vehicle (for security).
GM.Config.allowvnocollide 				= false
-- babygod - people spawn godded (prevent spawn killing)
GM.Config.babygod 						= true
GM.Config.babygod_bots 					= false
-- canforcedooropen - whether players can force an unownable door open with lockpick or battering ram or w/e
GM.Config.canforcedooropen				= true
-- chatsounds - sounds are played when some things are said in chat
GM.Config.chatsounds					= true
-- customjobs - Enable/disable the /job command (personalized job names).
GM.Config.customjobs 					= true
-- showdeaths - Display kill information in the upper right corner of everyone's screen.
GM.Config.showdeaths 					= false
-- detective_dna_time
GM.Config.detective_dna_time			= 4 * 60
-- detective_stay_time
GM.Config.detective_stay_time			= 8 * 60
GM.Config.morguePosition = game.GetMap():lower():find("rockford", 1, true) and Vector(320, -4840, 64) or nil
GM.Config.morgueRadius = 200
GM.Config.morgueBodyReward = 2000
GM.Config.morgueNoLivesReward = 250
-- doorwarrants - Enable/disable Warrant requirement to enter property.
GM.Config.doorwarrants 					= true
-- droppocketarrest - Enable/disable whether people drop the stuff in their pockets when they get arrested.
GM.Config.droppocketarrest 				= true
-- droppocketdeath - Enable/disable whether people drop the stuff in their pockets when they die.
GM.Config.droppocketdeath 				= true
-- dropweapondeath - Enable/disable whether people drop their current weapon when they die.
GM.Config.dropweapondeath 				= false
-- enforceplayermodel - Whether or not to force players to use their role-defined character models.
GM.Config.enforceplayermodel 			= true
-- letters - Enable/disable letter writing / typing.
GM.Config.letters 						= true
-- lockdown - Enable/Disable initiating lockdowns for mayors.
GM.Config.lockdown						= true
--- lockpickfading - Enable/disable the lockpicking of fading doors
GM.Config.lockpickfading				= true
--
GM.Config.losemoneyondeath				= true
-- lottery - Enable/disable creating lotteries for mayors
GM.Config.lottery 						= true
-- mayor_danger_time
GM.Config.mayor_danger_time				= 10 * 60
GM.Config.mayor_danger_time_increase	= 5 * 60
-- needwantedforarrest - Enable/disable Cops can only arrest wanted people.
GM.Config.needwantedforarrest 			= false
-- norespawn - Enable/Disable that people don't have to respawn when they change job.
GM.Config.norespawn 					= true
-- npcarrest - Enable/disable arresting npc's
GM.Config.npcarrest 					= false
-- propertytax - Enable/disable property tax.
GM.Config.propertytax 					= true
-- proppaying - Whether or not players should pay for spawning props.
GM.Config.proppaying 					= false
-- propspawning - Enable/disable props spawning for non-admins.
GM.Config.propspawning 					= true
-- respawninjail - Enable/disable whether people can respawn in jail when they die
GM.Config.respawninjail 				= true
-- restrictdrop - Enable/disable restricting the weapons players can drop. Setting this to true disallows weapons from shipments from being dropped
GM.Config.restrictdrop 					= false
-- shouldResetLaws - Enable/Disable resetting the laws back to the default law set when the mayor changes
GM.Config.shouldResetLaws 				= true
--
GM.Config.stripweaponsonjobchange 		= false
-- telefromjail - Enable/disable teleporting from jail.
GM.Config.telefromjail 					= true
-- teletojail - Enable/disable teleporting to jail.
GM.Config.teletojail 					= true
-- unlockdoorsonstart - Enable/Disable unlocking all doors on map start.
GM.Config.unlockdoorsonstart 			= false

--[[
Value settings
--]]
-- adminnpcs - Whether or not NPCs should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminnpcs 					= 2
-- adminsents - Whether or not SENTs should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminsents 					= 2
-- adminvehicles - Whether or not vehicles should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminvehicles 				= 0
-- babygodtime - How long the babygod lasts
GM.Config.babygodtime					= 5
-- changejobtime - Minimum amount of seconds a player has to wait before changing job.
GM.Config.changejobtime					= 60 * 4
-- chatsoundsdelay - How long to wait before letting a player emit a sound from their chat again.
-- Leave this on at least a few seconds to prevent people from spamming sounds. Set to 0 to disable.
GM.Config.chatsoundsdelay				= 1
-- demotetime - Number of seconds before a player can rejoin a team after demotion from that team.
GM.Config.demotetime					= 10 * 60
-- doorcost - Sets the cost of a door.
GM.Config.doorcost						= 30
-- doorBrokenRevealDelay - Seconds before a knocked-down door reappears as a repairable wireframe.
GM.Config.doorBrokenRevealDelay = 120
-- doorRepairCost - Cost of repairing a knocked-down door.
GM.Config.doorRepairCost = 100
-- jailtimer - Sets the jailtimer. (in seconds)
GM.Config.jailtimer						= 240
-- lockdowndelay - The amount of time a mayor must wait before starting the next lockdown
GM.Config.lockdowndelay					= 120
-- LotteryFee - mayor's cut
GM.Config.LotteryFee = 0.025
-- LotteryTax - burned cut
GM.Config.LotteryTax = 0.10
-- maxdoors - Sets the max amount of doors one can own.
GM.Config.maxdoors						= 28
-- maxfoods - Sets the max food cartons per Microwave owner.
GM.Config.maxfoods						= 16
-- maxletters - Sets max letters.
GM.Config.maxletters					= 10
-- maxlotterycost - Maximum payment the mayor can set to join a lottery.
GM.Config.maxlotterycost				= 500000
-- maxvehicles - Sets how many vehicles one can buy.
GM.Config.maxvehicles					= 5
-- microwavefoodcost - Sets the sale price of Microwave Food.
GM.Config.microwavefoodcost				= 400
-- minlotterycost - Minimum payment the mayor can set to join a lottery.
GM.Config.minlotterycost				= 30
-- Money packets will get removed if they don't get picked up after a while. Set to 0 to disable
GM.Config.moneyRemoveTime				= 0
-- Maximum outstanding ground cash bundles per server/map. Does not discard legacy cash on import.
GM.Config.groundCashMaxActive			= 1024
-- namechange_cooldown
GM.Config.namechange_cooldown			= 60 * 60 * 24 * 3
-- normalsalary - Sets the starting salary for newly joined players.
GM.Config.normalsalary					= 45
-- npckillpay - Sets the money given for each NPC kill.
GM.Config.npckillpay					= 0
-- paydelay - Sets how long it takes before people get salary
GM.Config.paydelay						= 180
-- pocketitems - Sets the amount of objects the pocket can carry
GM.Config.pocketitems					= 10
--
GM.Config.policeres_cost_warrant = 3
--
GM.Config.policeres_cost_weaponsearch = 1
--
GM.Config.printercost = 8000
-- propcost - How much prop spawning should cost. (prop paying must be enabled for this to have an effect)
GM.Config.propcost						= 10
-- respawntime - Minimum amount of seconds a player has to wait before respawning.
GM.Config.respawntime					= 20
GM.Config.respawntime_bots				= 0
-- searchtime - Number of seconds for which a search warrant is valid.
GM.Config.searchtime					= 60 * 10
-- speedlimit_min
GM.Config.speedlimit_min				= 55
-- speedlimit_max
GM.Config.speedlimit_max				= 200
-- startinghealth - the health when you spawn.
GM.Config.startinghealth				= 100
-- startingmoney - your wallet when you join for the first time.
GM.Config.startingmoney					= 20000
-- vehiclecost - Sets the cost of a vehicle (To own it).
GM.Config.vehiclecost					= 40
-- wantedtime - Number of seconds for which a player is wanted for.
GM.Config.wantedtime					= 60 * 20

-- slowwalkspeed - alt/+walk speed
GM.Config.slowwalkspeed					= 100 -- hl2 = 150
-- walkspeed - Sets the max walking speed.
GM.Config.walkspeed						= 180 -- hl2 = 190
-- runspeed - Sets the max running speed.
GM.Config.runspeed						= 350 -- hl2 = 320
-- runspeed - Sets the max running speed for CP teams
GM.Config.runspeedcp					= 350
-- arrestspeed - Sets the max speed for arrested players.
GM.Config.arrestspeed					= 120

GM.Config.taxiEconomyPricePerMeter = 480 * 60 / (80 * 1000) -- 480 per minute of driving at 80 km/h.
GM.Config.taxiPricePerMeter = {
	economy = GM.Config.taxiEconomyPricePerMeter,
	comfort = GM.Config.taxiEconomyPricePerMeter * 1.5,
	business = GM.Config.taxiEconomyPricePerMeter * 2,
	luxury = GM.Config.taxiEconomyPricePerMeter * 4,
}
GM.Config.taxiBusinessCarPrice = 1500000

GM.Config.shopProfitRange = {-100, 500}
GM.Config.shopDefaultMarkup = 15
GM.Config.shopParcelOrdersEnabled = false -- Pause new customer deliveries without blocking existing handovers or refunds.
GM.Config.shopWarehouseAreaDistance = 400
GM.Config.shopWarehouseRobberyTime = 5

GM.Config.shopPreorderFeePercent = 0.5 -- Percentage of the item total; round the fee up.
GM.Config.shopPreorderRequestTime = 120 -- Seconds for the seller to accept a request.
GM.Config.shopPreorderBuyerLimit = 8
GM.Config.shopPreorderSellerLimit = 32
GM.Config.shopPreorderDeliveryTime = 60 * 10 -- Seconds after acceptance.
GM.Config.shopPreorderPickupTime = 60 * 10 -- Seconds after the reserved goods are ready.
GM.Config.shopMaxPurchaseWeight = 30 -- Kilograms per wholesale order.
GM.Config.shopWarehouseWeight = 120 -- Kilograms, including reservations and paid incoming goods.
GM.Config.shopCourierFee = 2500 -- Flat fee per supplier delivery. Pallet pickup is free.
-- Ascending thresholds; each rate starts at that unit and applies only until the next tier.
GM.Config.shopBulkDiscounts = {
	{quantity = 1, percent = 0},
	{quantity = 5, percent = 5},
	{quantity = 10, percent = 10},
	{quantity = 20, percent = 15},
}
-- Lower marginal discounts for goods eligible for disposal rewards.
GM.Config.shopDisposalDiscounts = {
	{quantity = 1, percent = 0},
	{quantity = 5, percent = 3},
	{quantity = 10, percent = 6},
	{quantity = 20, percent = 9},
}
GM.Config.shopItemWeights = {
	entity = 1,
	shipment = 1,
	weapon = 3.5,
	food = .5, -- Equal-energy servings take the same warehouse space.
	ammo = .75,
	deployable = 12,
	items = {
		["entity:game_table"] = 12,
		["entity:fireworks"] = 1,
		["entity:soccer_ball"] = .45,
		["entity:piano"] = 15,
		["entity:drums"] = 15,
		["entity:trampoline"] = 10,
		["entity:wepdetector"] = 12,
		["entity:turret"] = 15,
		["entity:mediaplayer_small"] = 4,
		["entity:mediaplayer_big"] = 10,
		["entity:mediaplayer_billboard"] = 20,
		["entity:mediaplayer_crt"] = 12,
		["entity:charger_medkit"] = 6,
		["entity:charger_suit"] = 8,
		["entity:charger_battery"] = .5,
		["entity:radar"] = 1,
		["entity:heatmap"] = 1,
		["entity:microwave"] = 10,
		["entity:beer"] = .5,
		["entity:cigarettes"] = .05,
		["entity:lsd"] = .05,
		["entity:att_compm4"] = .3,
		["entity:att_c9"] = .5,
		["entity:att_eotech"] = .3,
		["entity:att_leupold"] = .5,
		["entity:att_pso1"] = .5,
		["entity:att_tritium"] = .1,
		["entity:att_silencer"] = .4,
		["entity:att_sg55x30mag"] = .25,
		["entity:att_sks20mag"] = .25,
		["entity:att_sks30mag"] = .3,
		["entity:fertilizer"] = 1,
		["entity:pot"] = 2,
		["entity:rp_planter_3x1"] = 6,
		["entity:rp_planter_3x3"] = 18,
		["entity:seedbag_orange"] = .1,
		["entity:seedbag_weed"] = .1,
		["shipment:lockpick"] = .3,
		["shipment:nx_flaregun"] = .6,
		["shipment:weapon_vape"] = .2,
		["shipment:nx_medcenter"] = 6,
		["shipment:stunstick"] = .75,
		["shipment:nxw_dv2"] = .3,
		["shipment:nxw_machete"] = .7,
		["shipment:nx_radio"] = .4,
		["shipment:nx_fuel"] = 1.5,
		["shipment:weapon_extinguisher"] = 5,
		["shipment:weapon_rpg"] = 7.5,
		["shipment:nxw_p226"] = 1,
		["shipment:nxw_m1911"] = 1.1,
		["shipment:nxw_glock"] = 1,
		["shipment:nxw_deagle"] = 2,
		["shipment:nxw_ragingbull"] = 1.5,
		["shipment:nxw_mac11"] = 1.5,
		["shipment:nxw_mp5"] = 2.5,
		["shipment:nxw_bizon"] = 2.5,
		["shipment:nxw_ak47"] = 3.5,
		["shipment:nxw_m4a1"] = 3,
		["shipment:nxw_g3a3"] = 4.5,
		["shipment:nxw_sg552"] = 3,
		["shipment:nxw_famas"] = 3.5,
		["shipment:nxw_rk95"] = 3.5,
		["shipment:nxw_m24"] = 5,
		["shipment:nxw_sks"] = 4,
		["shipment:nxw_m3s90"] = 3.5,
		["shipment:nx_frag"] = .5,
		["shipment:molotov"] = .8,
		["shipment:wep_nx_bomb_emp"] = 2,
		["ammo:nx_flare"] = 1,
		["ammo:pistolammo"] = .75,
		["ammo:rifleammo"] = .45,
		["ammo:gaugebuckshot"] = .65,
		["ammo:RPG_Round"] = 8,
	},
} -- Kilograms per catalog unit, not per physical package.

GM.Config.maxShopResources = 2000
GM.Config.averageCannabisPrice = 400

GM.Config.gore = false

--[[-------------------------------------------------------------------------
Other settings
---------------------------------------------------------------------------]]

-- The skin DarkRP uses. Set to "default" to use the GMod default derma theme
GM.Config.DarkRPSkin = "DarkRP"
GM.Config.currency = "%s\194\160kr"
GM.Config.currencySymbol = "kr"
GM.Config.chatCommandPrefix = ""
GM.Config.RulesURL = "https://nxserv.gg/help/rules/legacy/darkrp?lng=" .. GM.Config.locale
GM.Config.RulesAPIURL = "https://nxserv.gg/api/rules"
if CLIENT then
	GM.Config.RulesURL = nxui.baseURL .. "/help/rules/legacy/darkrp?lng=" .. GM.Config.locale
	GM.Config.RulesAPIURL = nxui.baseURL .. "/api/rules"
end

GM.Config.fuelPrice = 10 -- per liter
GM.Config.vehicleRepairPrice = 10 -- per 1% of vehicle integrity
GM.Config.vehicleServiceBatchSteps = 10 -- Max prepaid fuel/repair ticks; unused credit is returned on cancellation.

GM.Config.DisabledModules = {
}

-- The list of weapons that players are not allowed to drop. Items set to true are not allowed to be dropped
GM.Config.DisallowDrop = {
	nx_plug_connector = true,
	arrest_stick = true,
	door_ram = true,
	fun_vac = true,
	gmod_camera = true,
	gmod_tool = true,
	hands = true,
	keys = true,
	pocket = true,
	weapon_keypadchecker = true,
	weapon_policetape = true,
	nx_spike_strip_wep = true,
	weapon_physcannon = true,
	weapon_physgun = true,
	weaponchecker = true,
	zck_snowballswep = true,
	weapon_popcorn = true,
}

-- The list of weapons people spawn with
GM.Config.DefaultWeapons = {
	"weapon_physcannon",
	"weapon_physgun",
	"keys",
	"gmod_camera",
	"selfie_camera",
	"gmod_tool",
}

local laws = {
	en = {
		"Intentional and unintentional murder, causing harm to citizens (except self-defence) and holding locked up against their will is punishable.",
		"It is forbidden to steal and break into people's homes, spoil private and city property, throw clumps of dirt.",
		"Money printers are illegal and must be destroyed. Citizen caught in keeping or carrying printers is subject to arrest, independently from printer's owner.",
		"Carrying and keeping, selling and distribution of weaponry requires license.",
		"It is forbidden to carry weaponry openly in public, even with license.",
		"Production, storage and sale of drugs is prohibited.",
		"Multiple or severe insulting of the forces of law and order is a violation of the law.",
		"Harboring criminals and wanted is a crime.",
		"Trespassing into government establishments is punishable by arrest.",
		"Police can use lethal weapons only when lives of citizens or police officers is at threat.",
		"During the curfew citizens (except city services) must reach their homes and stay inside, unless it's said otherwise during announcement.",
		"Prison escape is punishable by arrest for second term.",
		"The mayor and Police Officers aren't allowed to practice any illegal activity or to participate in criminal groups. Any violator should be kicked from Police and be prosecuted.",
	},
	ru = {
		"Умышленное и неумышленное убийство, причинение вреда гражданам (кроме самообороны) и удержание взаперти против их воли наказуемо.",
		"Запрещено воровать и вламываться в чужие дома, портить частное и городское имущество, кидаться грязью.",
		"Денежные принтеры запрещены и подлежат уничтожению. Гражданин, хранящий или переносящий принтеры, подлежит аресту, вне зависимости от владельца принтера.",
		"Ношение, хранение, продажа, сбыт, применение оружия требуют лицензии.",
		"Запрещается открытое ношение оружия в общественных местах, даже при наличии лицензии.",
		"Производство, хранение и сбыт наркотиков запрещены.",
		"Жесткое или многократное оскорбление сил правопорядка или власти является нарушением закона.",
		"Укрывательство преступников и разыскиваемых является преступлением.",
		"Проникновение в государственные учреждения дальше запрещающей таблички карается арестом.",
		"Полиция может применять летальное оружие только при угрозе для жизни сотрудника полиции или граждан.",
		"Во время комендантского часа граждане (кроме городских служб) обязаны прибыть в свои дома и не покидать их, если иное не указано в пояснении к комендантскому часу.",
		"Сбежавший из тюрьмы заключённый подлежит аресту на повторный срок.",
		"Мэру и Офицерам Полиции запрещается заниматься любой нелегальной деятельностью или участвовать в организованных преступных группировках. Любой провинившийся подлежит увольнению и наказанию.",
	},
	fr = {
		"Les homicides, volontaires, involontaires perturbants l'ordre public (sauf légitime défense) et enfermer des citoyens dans un bâtiment sont interdits.",
		"Il est interdit de voler et de s'introduire chez autrui et de détériorer les bâtiments publics et privés et de les salir avec de la terre.",
		"Les imprimantes à argent sont illégales et doivent être détruites. Les citoyens surpris en possession ou en transport de ces dernières sont sujets à être arrêtés, même s'ils ne sont pas les propriétaires de ces dernières.",
		"La port, la possession, la vente et la distribution d'armes nécessitent une licence d'armes.",
		"Il est interdit de sortir une arme en public, même avec une licence.",
		"La production, le stockage et la vente de drogues sont interdits.",
		"Insulter aux forces de l'ordre est un délit.",
		"Héberger des criminels et des citoyens recherchés est interdit.",
		"Pénétrer dans un bâtiment gouvernemental sans autorisation est passible d'une arrestation.",
		"La Police peut utiliser des armes létales uniquement si la vie d'autrui est en danger.",
		"Durant le couvre-feu (sauf les services de la ville) les citoyens doivent rentrer chez eux et rester à l'intérieur, sauf exceptions données par les forces de l'ordre.",
		"L'évasion de prison est passible d'une seconde arrestation.",
		"Le maire et les policiers ne sont pas autorisés à pratiquer des activités illégales et criminelles.  Any violator should be kicked from Police and be prosecuted.",
		-- Ils ne peuvent par exemple pas s'allier à un groupe de gangsters et utiliser des imprimantes avec eux.
	}
}
GM.Config.DefaultLaws =	laws[GM.Config.locale] or laws.en

-- Properties set to true are allowed to be used. Values set to false or are missing from this list are blocked.
GM.Config.allowedProperties = {
	bodygroups = true,
	collision = true,
	extinguish = false,
	gravity = false,
	ignite = false,
	keepupright = false,
	remover = true,
	skin = true,
	editprimitive = true,
	restvideo_request = true,
	restvideo_pause = true,
	restvideo_resume = true,
	restvideo_stop = true,
	restvideo_seek = true,
	restvideo_lock = true,
	restvideo_skip = true,
	restvideo_vote = true,
	restvideo_copy_url = true,
	restvideo_controls = true,
	restvideo_local = true,
}

