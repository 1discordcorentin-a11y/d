-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/shared/ch_garbage_config.lua
CH_GarbageSystem = CH_GarbageSystem or {}
CH_GarbageSystem.Config = CH_GarbageSystem.Config or {}

CH_GarbageSystem.FullTrashContainers = CH_GarbageSystem.FullTrashContainers or {}

--[[
	General Config
	
	Available languages: English: en - French: fr - Danish: da - Russian: ru - Spanish: es - Turkish: tr - German: de
	Available themes: Gray, GMSBlue
--]]
CH_GarbageSystem.Config.Language = "fr" -- Select the language for the addon.

CH_GarbageSystem.Config.Theme = "Gray" -- Set the theme of the script.

CH_GarbageSystem.Config.NotificationTime = 7 -- How many seconds a DarkRP notification appears on the screen for players

CH_GarbageSystem.Config.DistanceTo3D2D = 500000 -- Distance between player and 3d2d overlay where it displays

CH_GarbageSystem.Config.GarbageAdminChatCommand = "!garbageadmin" -- Chat command to open the admin menu.

--[[
	Trash Bin/Dumpsters
--]]
CH_GarbageSystem.Config.SpawnAmountPercentage = 10 -- How many percentages of trash will the bin/dumpster hold on spawn? This is a % out of the TrashEntityMaxWorth

CH_GarbageSystem.Config.AutoGenerateTrash = true -- Should dumpsters and bins automatically have trash added to them?

CH_GarbageSystem.Config.AutoGenerateTrashOptions = { -- Different options for bins and dumpsters if AutoGenerateTrash is enabled.
	["Bins"] = {
		GenerateInterval = 80, -- How many seconds between generating trash
		MinWorthAdd = 20, -- How much trash to add minimum per interval?
		MaxWorthAdd = 100, -- How much trash to add maximum per interval?
	},
	["Dumpsters"] = {
		GenerateInterval = 120, -- How many seconds between generating trash
		MinWorthAdd = 20, -- How much trash to add minimum per interval?
		MaxWorthAdd = 100, -- How much trash to add maximum per interval?
	},
}

--[[
	Garbage Collector
--]]
CH_GarbageSystem.Config.GarbageCollectorTeams = { -- The DarkRP team name that defines garbage collector jobs. Here we use the team we create in ch_garbage_darkrpadds.lua
	["Eboueur"] = true,
	["Garbage Supervisor"] = false,
}

CH_GarbageSystem.Config.EmptyGarbagePercentage = 50 -- Trash dumpsters and trash bins has a worth displayed. The garbage collector gets x percent of that worth when emptying them.
CH_GarbageSystem.Config.CanEmptyWithE = true -- Should garbage collectors be able to empty bins and dumpsters by pressing E on them?
CH_GarbageSystem.Config.CanEmptyFromTruck = true -- Should garbage collectors be able to empty bins and dumpsters by from inside the truck? Configure button below.

CH_GarbageSystem.Config.MaxTruckSpeedEmpty = 5 -- Speed limit for a garbage truck when collecting trash from inside truck with CanEmptyFromTruck is true.

CH_GarbageSystem.Config.CollectingGivesTrashbagSWEP = false -- If this is enabled the garbage collector will receive a trashbag IN HAND when pressing E on container/bins and must empty the bag into their truck.

--[[
	Trash Bag SWEP
--]]
CH_GarbageSystem.Config.StripWeaponOnEmpty = false -- Should we strip the trash bag weapon when emptying it into the bin or let them keep it and reset amount?

--[[
	Garbage Truck
--]]
CH_GarbageSystem.Config.GarbageTruckNPCModel = "models/odessa.mdl" -- Model of the garbage truck NPC.

CH_GarbageSystem.Config.GarbageTruckName = "Brute Trashmaster" -- The name of the garbage truck vehicle as shown in the menu.

-- NOUVEAU : classe / nom du véhicule d'éboueur à faire apparaître.
-- ATTENTION : l'addon d'origine ne lit PAS cette ligne tout seul, le code de création du camion doit l'utiliser.
CH_GarbageSystem.Config.GarbageTruckClass = "brute_trashmaster"

-- Anciennes valeurs (camion SligWolf), gardées en secours si le code n'utilise pas GarbageTruckClass :
CH_GarbageSystem.Config.GarbageTruckModel = "models/sligwolf/garbagetruck/sw_truck.mdl" -- Model of the garbage truck itself.
CH_GarbageSystem.Config.GarbageTruckVehicleScript = "scripts/vehicles/sligwolf/sw_truck.txt" -- Vehicle script for the garbage truck.
CH_GarbageSystem.Config.GarbageTruckSkin = 1 -- Skin of the garbage truck.
CH_GarbageSystem.Config.GarbageTruckColor = Color( 70, 70, 70, 255 ) -- Color of the garbage truck.
CH_GarbageSystem.Config.GarbageTruckHealth = 300 -- Health of the garbage truck.

CH_GarbageSystem.Config.EmptyGarbageButton = IN_ZOOM -- The button you use from inside the truck to empty trash containers (Default = ZOOM (H)). Here is a full list: https://wiki.facepunch.com/gmod/Enums/IN
CH_GarbageSystem.Config.PickupRadiusSize = 250 -- Area size the garbage truck "searches" in when trying to empty trash.

CH_GarbageSystem.Config.MaxTrucks = 6 -- The maximum amount of garbage trucks there can be on the server at once.

--[[
	Trash Max Worth
--]]
CH_GarbageSystem.Config.TrashEntityMaxWorth = { -- How much can each entity add up in total value before being full.
	["ch_garbage_small_trashbag"] = 4,
	["ch_garbage_medium_trashbag"] = 4,
	["ch_garbage_large_trashbag"] = 4,
	["ch_garbage_trash_bag"] = 4, -- This is the trash bag weapon.
	["ch_garbage_trash_bin"] = 4,
	["ch_garbage_trash_dumpster"] = 12,
}

--[[
	Random Generated Trash
--]]
CH_GarbageSystem.Config.GeneratedTrashModels = { -- Randomized model for the generated trash. You can add any model you'd like.
	"models/props_junk/metal_paintcan001a.mdl",
	"models/props_junk/plasticbucket001a.mdl",
	"models/Gibs/wood_gib01d.mdl",
	"models/props_c17/computer01_keyboard.mdl",
	"models/props_c17/tools_wrench01a.mdl",
	"models/props_junk/PopCan01a.mdl",
}

CH_GarbageSystem.Config.GeneratedTrashSpawnInterval = 10 -- How many seconds between triggering each spawner?
CH_GarbageSystem.Config.ChanceOfSpawning = 50 -- Percentage chance for EACH trash spawner?
CH_GarbageSystem.Config.TrashNearbyBlockDistance = 5000 -- If another trash entity is found within this distance then we BLOCK the trash spawning.

--[[
	HUD
--]]
CH_GarbageSystem.Config.DisplayFullContainers = true -- Should we display full containers on garbage collectors HUD?

CH_GarbageSystem.Config.DrawDetailedHUD = true -- Should we draw detailed HUD with distance or just an icon? true is distance false is icon


--[[
	Entities Health
--]]
CH_GarbageSystem.Config.EntitiesHealth = { -- Set health for trash bags, trash bins and dumpsters.
	["ch_garbage_trash"] = 50,
	["ch_garbage_small_trashbag"] = 75,
	["ch_garbage_medium_trashbag"] = 100,
	["ch_garbage_large_trashbag"] = 150,
	["ch_garbage_trash_bin"] = 250,
	["ch_garbage_trash_dumpster"] = 500,
}

--[[
	Donator Settings
--]]
CH_GarbageSystem.Config.EnableDonatorBonus = false -- If this feature should be enabled or not . Enables bonus on scrapping vehicles based on ranks.

CH_GarbageSystem.Config.DonatorBonuses = {
	["superadmin"] = 1,
	["admin"] = 1,
	["gold"] = 1,
	["vip"] = 1,
}

--[[
	XP Support
	See gmodstore description for supported addons
--]]
CH_GarbageSystem.Config.TrashIntoDumpsterOrBinXP = 50 -- Amount of XP given when throwing trash / trash bags into a dumpster or bin.
CH_GarbageSystem.Config.EmptyTrashContainerXP = 50 -- Amount of XP given when emptying dumpster or bin as garbage collector.

CH_GarbageSystem.Config.RewardPercentageXP = 10 -- If this is set above 0 it will reward a percentage of XP depends on how full the trash bin/dumpster is. The above configs will act as the maximum
