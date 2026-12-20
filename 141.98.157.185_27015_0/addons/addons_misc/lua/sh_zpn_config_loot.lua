-- oink.industries
-- lua source: addons/addons_misc/lua/sh_zpn_config_loot.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.config = zpn.config or {}
zpn.config.Loot = {}
local function AddLoot(data) return table.insert(zpn.config.Loot,data) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

	This special loot can be found in the presents underneath the christmas tree

*/

/*
    "type_entity" 					= Entity Class
    "type_weapon" 					= Weapon Class
    "type_health" 					= Health
    "type_armor" 					= Armor
    "type_sh_acc" 					= Accessory HatID
    "type_pointshop01" 				= Pointshop01 Points
    "type_pointshop02_standard" 	= Pointshop02 StandardPoints
    "type_pointshop02_premium" 		= Pointshop02 PremiumPoints
    "type_bu3" 						= Blues Unboxing 3
    "type_underdone" 				= Underdone
    "type_easyskins" 				= EasySkins https://www.gmodstore.com/market/view/easy-skins
    "type_mtokens" 					= MTokens https://www.gmodstore.com/market/view/6712
    "type_ass" 						= ASS https://www.gmodstore.com/market/view/advanced-accessory-the-most-advanced-accessory-system
    "type_santosrp_giveitem" 		= SantosRP - GiveItem (.class,.amount)
    "type_wos_item" 				= WOS - Item
    "type_wos_points" 				= WOS - Points
    "type_wos_xp" 					= WOS - XP
    "type_wos_level" 				= WOS - Level
    "type_vrondakis_xp" 			= Vrondakis - XP
    "type_vrondakis_level" 			= Vrondakis - Level
    "type_glorified_xp" 			= Glorified - XP
    "type_glorified_level" 			= Glorified - Level
    "type_essentials_xp" 			= Essentials - XP
    "type_essentials_level" 		= Essentials - Level
    "type_elite_xp" 				= Elite - XP
    "type_sreward_token" 			= sReward - Tokens
	"type_zpc2_coin" 				= ZerosPyrocrafter 2 - PyroCoins
	"type_lua" 						= LUA
	"type_voidcase_item" 		= Voidcases https://www.gmodstore.com/market/view/voidcases-unboxing-system
*/

AddLoot({
	type = "type_health",
	dropchance = 25,
	notify = "You got 25 health!",
	amount = 25,
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

AddLoot({
	type = "type_lua",
	dropchance = 25,
	notify = "You found 25 candy!",
	lua = function(ply)
		zpn.Candy.AddPoints(ply, 25)
	end,
})

AddLoot({
	type = "type_lua",
	dropchance = 5,
	lua = function(ply)
		GiftShop.AssignCurrency(ply, 25, Cloud.Season)
	end,
})




////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////// DO NOT TOUCH ANYTHING BELLOW THIS LINE! THANK YOU (╯°□°）╯︵ ┻━┻ //////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// Recalculates the final chance for all the items in the list
local function roundChance(what, precision) return math.floor(what * math.pow(10, precision) + 0.5) / math.pow(10, precision) end

local totalChance = 0
for k, v in pairs(zpn.config.Loot) do totalChance = totalChance + v.dropchance end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

for k, v in pairs(zpn.config.Loot) do
	local chance = roundChance((100 / totalChance) * v.dropchance, 2)
	v.dropchance = chance
end

