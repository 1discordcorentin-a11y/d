-- oink.industries
-- lua source: addons/addons_misc/lua/sh_zpn_config_shop.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

zpn = zpn or {}
zpn.config = zpn.config or {}
zpn.config.Shop = {}
local function AddItem(data) return table.insert(zpn.config.Shop,data) end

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

AddItem({

    // What kind of item is this?
    type = "type_weapon",
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

    // The Entity / Weapon Class / HatID / UB3ID / ItemID
    class = "zpn_partypopper",

    // The Item name
    name = "Pumpkin Popper",

    // Some info about this item
    desc = "Perfect for Halloween! Limited time only.",

    // The path to Model
    model = "models/zerochain/props_pumpkinnight/zpn_partypopper.mdl",

    // The Field of view for displaying the model (Usefull if the model is very small)
    model_fov = 13,

    // The Skin for the Model
    model_skin = 0,

    // The path to the png icon, set to nil to use the model instead
    icon = nil,

    // The Price
    price = 1250,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

    // How much should we give the player? (Used for stuff like Health, Armor, Points)
    amount = 1,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

    // Can be used to overwrite the item color
    color = zpn.Theme.Shop.itm_bg_color,

    // What ranks are allowed to buy this item? Leave empty to allowe everyone to buy it.
    ranks = {},

    // Should the item be free after he purchased it once?
    permanent = true,
    hidden = Cloud.Season ~= "halloween",

	// If set to true then the shop item can be only bought one time by the player and then never again
	ontime = false,

	/*
	// NOTE This can be used to restrict the item for any other reason
	check = function(ply)
		if ply:Nick() == "Tom" then
			return true
		else
			return false , "This can only be purchased by Tom!"
		end
	end
	*/
})

AddItem({
    type = "type_weapon",
    class = "zpn_partypopper01",
    name = "Pumpkin Slayer",
    desc = "Smashes pumpkins! Limited time only.",
    model = "models/zerochain/props_pumpkinnight/zpn_partypopper.mdl",
    model_skin = 1,
    model_fov = 13,
    price = 1550,
    amount = 1,
    permanent = true,
    hidden = Cloud.Season ~= "halloween",
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

AddItem({
    type = "type_entity",
    class = "zpn_slapper_default",
    name = "Slapper - Bounce",
    desc = "Makes the victim bounce!",
    model = "models/zerochain/props_pumpkinnight/zpn_slapper.mdl",
    model_fov = 15,
    model_skin = 0,
    price = 25,
    permanent = false,
})

AddItem({
    type = "type_entity",
    class = "zpn_slapper_candy",
    name = "Slapper - Candy",
    desc = "Slaps the candy out of the victim!",
    model = "models/zerochain/props_pumpkinnight/zpn_slapper.mdl",
    model_fov = 15,
    model_skin = 1,
    price = 150,
    permanent = false,
})

for k,v in pairs(zpn.config.Masks) do
	AddItem({
		type = "type_lua",
		name = v.name,
		desc = v.desc,
		model = v.mdl,
		model_angle = Angle(0,0,0),
		model_fov = 18,
		price = v.price,
		hidden = Cloud.Season ~= "halloween",
		lua = function(ply)
			zpn.Mask.Equipt(ply,k, true)
		end,
		// permanent = true,
	})
end

AddItem({
    type = "type_lua",
    name = "Gift Shop Points",
    desc = "Trade 100 candy for 100 Gift Shop points.",
    model = GiftR.GetModel(),
    price = 100,
    amount = 100,
    giftshop_points = 100,
    lua = function() end,
})

AddItem({
	type = "type_weapon",
	class = "pyrozooka",
	name = "Pyrozooka",
	desc = "Christmas only! Fires fireworks. Removed when the Christmas update ends.",
	model = "models/zerochain/pyrozooka/w_pyrozooka.mdl",
	model_skin = 0,
	model_fov = 24,
	price = 1550,
	amount = 1,
	permanent = true,
	permanent_label = "Christmas only",
	season_only = "christmas",
	hidden = Cloud.Season ~= "christmas",
})


/*
    //////////////////////
    //Shop Item Exambles//
    //////////////////////

    ASS https://www.gmodstore.com/market/view/advanced-accessory-the-most-advanced-accessory-system
    AddItem({
        type = "type_ass",
        class = 1, // UniqueID
        name = "Pumpkin Hat",
        desc = "A nice hat!",
        model = "models/props/pumpkin_z.mdl",
        price = 25,
        amount = 1,
        model_skin = 1,
        model_fov = 13,
        permanent = true,
    })


    SH Accessory HatID https://www.gmodstore.com/market/view/3781
    AddItem({
        type = "type_sh_acc",
        class = "pumpkinhat",
        name = "Pumpkin Hat",
        desc = "A nice hat!",
        model = "models/props/pumpkin_z.mdl",
        price = 25,
        amount = 1,
        model_skin = 1,
        model_fov = 13,
        permanent = true,
    })


    Pointshop01 Points https://github.com/adamdburton/pointshop
    AddItem({
        type = "type_pointshop01",
        name = "PS1 Points",
        desc = "Some Pointshop points!",
        icon = Material("materials/zerochain/zpn/ui/zpn_p01_icon.png", "smooth"),
        price = 10,
        amount = 5,
    })


    Pointshop02 StandardPoints https://github.com/Kamshak/Pointshop2
    AddItem({
        type = "type_pointshop02_standard",
        name = "PS2 StandardPoints",
        desc = "Some Pointshop2 points!",
        icon = Material("materials/zerochain/zpn/ui/zpn_p02_icon.png", "smooth"),
        price = 10,
        amount = 5,
    })

    Pointshop02 PremiumPoints https://github.com/Kamshak/Pointshop2
    AddItem({
        type = "type_pointshop02_premium",
        name = "PS2 PremiumPoints",
        desc = "Some Pointshop2 PremiumPoints!",
        icon = Material("materials/zerochain/zpn/ui/zpn_p02+_icon.png", "smooth"),
        price = 50,
        amount = 5,
    })
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

    BluesUnboxing3 https://www.gmodstore.com/market/view/5306
    AddItem({
        type = "type_bu3",
        class = "weaponid",
        name = "Butterflyknife",
        desc = "Cool Knife!",
        model = "models/props/butterflyknife.mdl",
        price = 150,
        amount = 1,
        model_skin = 1,
        model_fov = 13,
        permanent = true,
    })

    EasySkins https://www.gmodstore.com/market/view/easy-skins
    AddItem({
        type = "type_easyskins",
        skin_name = "Graffiti",
        name = "Graffiti",
        price = 25,
        amount = 1,
        ranks = {
            ["superadmin"] = true,
            ["VIP"] = true,
        },
    })


    mTokens https://www.gmodstore.com/market/view/6712
    AddItem({
        type = "type_mtokens",
        name = "mTokens",
        desc = "Some mTokens!",
        icon = Material("materials/zerochain/zpn/ui/zpn_p01_icon.png", "smooth"),
        price = 25,
        amount = 1,
    })

	ZerosPyrocrafter 2 - PyroCoins https://www.gmodstore.com/market/view/zero-s-pyrocrafter-2-firework-script
    AddItem({
        type = "type_zpc2_coin",
        name = "PyroCoins",
        desc = "Those coins can be used to unbox new effects!",
        icon = Material("materials/zerochain/zpc2/ui/zpc2_pyrocoin.png", "smooth"),
        price = 10,
        amount = 1,
    })

	Lua Examble
	AddItem({
		type = "type_lua",
		name = "Fire",
		desc = "Its just fire.",
		icon = Material("materials/zerochain/zerolib/ui/icon_hot.png", "smooth"),
		price = 1,
		lua = function(ply)
			ply:Ignite(3,1)
		end,
	})

	// Voidcase Examble
	// NOTE You dont need to specify the name, desc or icon / model, its gonna get that data from the Voidcase item config
	AddItem({
		type = "type_voidcase_item",
		price = 1,
		item_id = 1,
		amount = 3,
	})

    //////////////////////
    //////////////////////
*/

