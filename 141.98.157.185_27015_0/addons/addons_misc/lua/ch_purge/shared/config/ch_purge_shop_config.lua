-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/shared/config/ch_purge_shop_config.lua
CH_Purge.Shop["item_ak47"] = {
	Name = "AK-47",
	Model = "models/weapons/w_rif_m4a1.mdl",
	Description = "Purchase an ak47 to strengthen yourself against potential threats during the purge.",
	Price = 7500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_ak472" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_ak472" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_deagle"] = {
	Name = "Deagle",
	Model = "models/weapons/w_pist_deagle.mdl",
	Description = "Purchase a desert eagle to strengthen yourself against potential threats during the purge.",
	Price = 2500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_deagle2" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_deagle2" )
		
		ply:GiveAmmo( 100, "pistol" )
	end,
}

CH_Purge.Shop["item_fiveseven"] = {
	Name = "Fiveseven",
	Model = "models/weapons/w_pist_fiveseven.mdl",
	Description = "Purchase a fiveseven to strengthen yourself against potential threats during the purge.",
	Price = 1750,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_fiveseven2" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_fiveseven2" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_glock"] = {
	Name = "Glock",
	Model = "models/weapons/w_pist_glock18.mdl",
	Description = "Purchase a glock to strengthen yourself against potential threats during the purge.",
	Price = 1500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_glock2" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_glock2" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_m4"] = {
	Name = "M4",
	Model = "models/weapons/w_rif_m4a1.mdl",
	Description = "Purchase an m4-a1 assult rifle to strengthen yourself against potential threats during the purge.",
	Price = 6000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_m42" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_m42" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_mac10"] = {
	Name = "Mac10",
	Model = "models/weapons/w_smg_mac10.mdl",
	Description = "Purchase a mac10 to strengthen yourself against potential threats during the purge.",
	Price = 2750,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_mac102" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_mac102" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_mp5"] = {
	Name = "MP5",
	Model = "models/weapons/w_smg_mp5.mdl",
	Description = "Purchase an MP5 to strengthen yourself against potential threats during the purge.",
	Price = 3250,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_mp52" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_mp52" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_p228"] = {
	Name = "P228",
	Model = "models/weapons/w_pist_p228.mdl",
	Description = "Purchase a P228 pistol to strengthen yourself against potential threats during the purge.",
	Price = 1500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_p2282" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_p2282" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_shotgun"] = {
	Name = "Pump Shotgun",
	Model = "models/weapons/w_shot_m3super90.mdl",
	Description = "Purchase a pump shotgun to strengthen yourself against potential threats during the purge.",
	Price = 2500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_pumpshotgun2" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "weapon_pumpshotgun2" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}

CH_Purge.Shop["item_sniper"] = {
	Name = "Silenced Sniper",
	Model = "models/weapons/w_snip_g3sg1.mdl",
	Description = "Purchase a silenced sniper to strengthen yourself against potential threats during the purge.",
	Price = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "ls_sniper" )
	end,
	CustomCheckFailMessage = "You already have an M4-A1 equipped.",
	BuyFunction = function( ply )
		ply:Give( "ls_sniper" )
		
		ply:GiveAmmo( 100, "smg1" )
	end,
}
