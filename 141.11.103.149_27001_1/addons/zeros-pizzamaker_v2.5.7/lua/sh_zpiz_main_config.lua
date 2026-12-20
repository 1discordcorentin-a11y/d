-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/sh_zpiz_main_config.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

zpiz = zpiz or {}
zpiz.config = zpiz.config or {}
/////////////////////////////////////////////////////////////////////////////

// Bought by 76561199210590857
// Version v2.5.7
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d


/////////////////////////// Zeros Pizzamaker /////////////////////////////

// Developed by ZeroChain:
// http://steamcommunity.com/id/zerochain/
// https://www.gmodstore.com/users/view/76561198013322242

/////////////////////////////////////////////////////////////////////////////


///////////////////////// zclib Config //////////////////////////////////////
/*
	This config can be used to overwrite the main config of zeros libary
*/
zclib.config.Debug = false

// The Currency
zclib.config.Currency = "$"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

// Should the Currency symbol be in front or after the money value?
zclib.config.CurrencyInvert = true

// These Ranks are admins
// If xAdmin, sAdmin or SAM is installed then this table can be ignored
zclib.config.AdminRanks = {
	["superadmin"] = true
}

//zclib.config.CleanUp.SkipOnTeamChange[TEAM_STAFF] = true
/////////////////////////////////////////////////////////////////////////////


// This automaticly blacklists the entities from the pocket swep
if GM and GM.Config and GM.Config.PocketBlacklist then
	GM.Config.PocketBlacklist["zpiz_fridge"] = true
	GM.Config.PocketBlacklist["zpiz_opensign"] = true
	GM.Config.PocketBlacklist["zpiz_oven"] = true
	GM.Config.PocketBlacklist["zpiz_ingredient"] = true
	GM.Config.PocketBlacklist["zpiz_pizza"] = true
	GM.Config.PocketBlacklist["zpiz_plate"] = true
	GM.Config.PocketBlacklist["zpiz_customertable"] = true
	GM.Config.PocketBlacklist["zpiz_animbase"] = true
end

// This enables fast download
zpiz.config.FastDL = false

// What language do we want? en,de,fr,pl,pt,cn
zpiz.config.SelectedLanguage = "fr"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

// Do you want to disable physgun of some entities
zpiz.config.DisablePhysgun = true

// Here you can add all the Jobs that are allowed do interact with the Fridge, Oven and OpenSign (Leave empty do disable the JobRestriction)
zpiz.config.Jobs = {}
if TEAM_ZPIZ_CHEF then zpiz.config.Jobs[TEAM_ZPIZ_CHEF] = true end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

// This defines how much health a entity has, Set it to -1 to disable it
zpiz.config.Damage = {
	["zpiz_fridge"] = -1,
	["zpiz_oven"] = -1,
	["zpiz_opensign"] = -1
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

// Do we want the Health do stop at the Pizza HealthCap?
zpiz.config.HealthCap = false

// This will remove the Owner checks so everyone can use the Pizza Oven,Fridge and Sign
zpiz.config.EquipmentSharing = true

// This will spawn the Money from the Open Sign as Entity instead of sending it directly too the Owner (Only works in DarkRP at the moment)
zpiz.config.RevenueSpawn = true

// Spawns the money entity
zpiz.config.SpawnMoney = function(pos,amount)
	DarkRP.createMoneyBag(pos,amount)
end

zpiz.config.Oven = {
	// How much time till the Pizza got Burned
	BurnTime = 15
}

