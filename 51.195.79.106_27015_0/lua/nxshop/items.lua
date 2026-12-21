-- oink.industries
-- lua source: lua/nxshop/items.lua
AddCSLuaFile()

do -- subscriptions & currency
	do -- drp prem
		nxshop.createItem("darkrp_premium", {
			title = "Roleplay Premium",
			category = "subscriptions",
			description = "#darkrp_premium_desc",
			expires = 30,
			icon = "nxserv/rpprem3.png",
			model = "models/grinchfox/rp/premium.mdl",
			regionLock = true,
			giftable = true,
			alternative = {
				{price = "darkrp_premium_3m", expires = 3 * 30},
				{price = "darkrp_premium_6m1f", expires = 6 * 30},
				{price = "darkrp_premium_12m2f", expires = 12 * 30},
			},
			gamemode = "darkrp",
			region = {"ru", "eu"},
		})
	end

	do -- ttt prem
		nxshop.createItem("terrortown_premium", {
			title = "Полярный Premium",
			category = "subscriptions",
			description = [[Получите больше возможностей с подпиской Полярный Premium!

	* Вы сможете зайти на сервер в обход лимита игроков
	* Двойная сила голоса в голосованиях за карту и RTV
	* Функция номинации любой карты для следующего голосования (кроме недавно сыгранных)
	* Возможность применить особый шрифт имени в списке игроков и в чате
	* Карма восстанавливается на 20% быстрее]],
			expires = 30,
			icon = "nxserv/polar_prem.png",
			regionLock = true,
			availableSince = 20191123,
			giftable = true,
			alternative = {
				{price = "terrortown_premium_3m", expires = 3 * 30},
				{price = "terrortown_premium_6m1f", expires = 6 * 30},
				{price = "terrortown_premium_12m2f", expires = 12 * 30},
			},
			gamemode = "terrortown",
			region = {"ru"},
		})
	end

	do -- DarkRP currency
		nxshop.createItem("moneypack1", {
			title = "#moneypack_title|500,000 kr",
			amount = 5e5,
			category = "subscriptions",
			description = "#moneypack_desc",
			icon = "nxserv/moneypack.png",
			notunique = true,
			moneyPack = true,
			gamemode = "darkrp",
			region = {"ru", "eu"},
			color = "green",
			size = 0.7,
		})

		nxshop.createItem("moneypack2", {
			title = "#moneypack_title|2,000,000 kr",
			amount = 2e6,
			category = "subscriptions",
			description = "#moneypack_desc",
			icon = "nxserv/moneypack.png",
			notunique = true,
			moneyPack = true,
			gamemode = "darkrp",
			region = {"ru", "eu"},
			color = "blue",
			size = 0.8,
		})

		nxshop.createItem("moneypack3", {
			title = "#moneypack_title|10,000,000 kr",
			amount = 10e6,
			category = "subscriptions",
			description = "#moneypack_desc",
			icon = "nxserv/moneypack.png",
			notunique = true,
			moneyPack = true,
			gamemode = "darkrp",
			region = {"ru", "eu"},
			color = "purple",
			size = 0.9,
		})

		nxshop.createItem("moneypack4", {
			title = "#moneypack_title|50,000,000 kr",
			amount = 50e6,
			category = "subscriptions",
			description = "#moneypack_desc",
			icon = "nxserv/moneypack.png",
			notunique = true,
			moneyPack = true,
			gamemode = "darkrp",
			region = {"ru", "eu"},
			ab_test = "A",
			color = "gold",
			size = 1,
			noSell = true,
		})

		nxshop.createItem("moneypack5", {
			title = "#moneypack_title|25,000,000 kr",
			amount = 25e6,
			category = "subscriptions",
			description = "#moneypack_desc",
			icon = "nxserv/moneypack.png",
			notunique = true,
			moneyPack = true,
			gamemode = "darkrp",
			region = {"ru", "eu"},
			ab_test = "B",
			color = "gold",
			size = 1,
			noSell = true,
		})
	end
end

-- darkrp cars
hook.AddRun("PostGamemodeLoaded", "nxcars", function()
	if not nxcars then return end

	local buyOverride = function(button, item, color)
		net.Start("NxBuyCar")
			net.WriteBool(false)
			net.WriteString(item.class)
			net.WriteUInt(color.r, 8)
			net.WriteUInt(color.g, 8)
			net.WriteUInt(color.b, 8)
		net.SendToServer()
	end

	local order = table.ClearKeys(_G.list.Get("Vehicles"), true)
	ray.SortByMember(order, "Name")

	for k, d in pairs(order) do
		if nxcars[d.__key] then
			local class = d.__key
			local price = nxcars[class]

			if d then
				if CLIENT then
					nxshop.createItem(class, {
						title = d.Name,
						category = "cars",
						icon = class == "helicopter" and "vgui/entities/helicopter" or "nxserv/tdmcars/" .. class .. ".png",
						model = d.Model,
						description = class == "helicopter" and DarkRP.getPhrase("heli_shop_description") or nil,
						price = price,
						cur = "darkrp",
						colorable = true,
						buyOverride = buyOverride,
						getPrice = function()
							return math.ceil(nxcars[class] * (class ~= "helicopter" and LocalPlayer():GetNWBool("DARKRP_PREMIUM") and .9 or 1))
						end
					})
				else
					--resource.AddFile("materials/nxserv/tdmcars/" .. class .. ".png")
				end
			end
		end
	end
end)

do -- TTT
	nxshop.createItem("crowbar_pickaxe", {
		title = "Diamond Pickaxe",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_midplus",
		model = "models/mc/weapons/w_pickaxe_diamond.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_sword", {
		title = "Diamond Sword",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_midplus",
		model = "models/mc/weapons/w_sword_diamond.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_hammer", {
		title = "Claw Hammer",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_low",
		model = "models/weapons/tfa_nmrih/w_tool_barricade.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_pan", {
		title = "Frying Pan",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_low",
		model = "models/weapons/hl2meleepack/w_pan.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_katana", {
		title = "Katana",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_mid",
		model = "models/weapons/w_cotana.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_thor", {
		title = "Thor Hammer",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_midplus",
		model = "models/thormer/w_knife_t.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_bat", {
		title = "Baseball Bat",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_mid",
		model = "models/weapons/tfa_nmrih/w_me_bat_metal.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_fireaxe", {
		title = "Fire Axe",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_mid",
		model = "models/weapons/tfa_nmrih/w_me_axe_fire.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_sledge", {
		title = "Sledgehammer",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_mid",
		model = "models/weapons/tfa_nmrih/w_me_sledge.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("crowbar_spade", {
		title = "Spade",
		category = "weapons",
		slot = "crowbar",
		usePriceOf = "_wep_low",
		model = "models/weapons/tfa_nmrih/w_me_spade.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("magnetostick_magic", {
		title = "Magic Stick",
		category = "weapons",
		slot = "magnetostick",
		usePriceOf = "_wep_mid",
		model = "models/weapons/gidzco/w_godronstick.mdl",
		availableSince = 20191123,
		gamemode = "terrortown",
	})

	nxshop.createItem("magnetostick_kinesis", {
		title = "Telekinesis",
		category = "weapons",
		slot = "magnetostick",
		usePriceOf = "_wep_midplus",
		model = "models/props_lab/binderredlabel.mdl",
		presentHoldtype = "magic",
		viewport_dist = 96,
		viewport_attachment = "chest",
		availableSince = 20191123,
		gamemode = "terrortown",
	})
end


--------------------------------------------------------------------------------------------
-- HATS
--------------------------------------------------------------------------------------------

local function CreateSkinnedHats(name, base, ...)
	nxshop.createItem(name, base)
	for _, skin in pairs({...}) do
		local skinname = skin.name
		skin.name = nil
		local skinhat = table.Copy(base)
		for k,v in pairs(skin) do skinhat[k]=v end
		nxshop.createItem(name.."_"..skinname, skinhat)
	end
end

local submat_scarftips_nocolor = {}
submat_scarftips_nocolor[7] = "models/grinchfox/body_wear/scarftips_nocolor"

--------------------------------------------------------------------------------------------

nxshop.createItem("hat_caphat_hall", {
	title = "Glowing Halloween Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_special_bodywear",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_hall"
	},
	description = "Glows in the dark!",
	season = "halloween",
})

nxshop.createItem("cloak_low_hall", {
	title = "Glowing Halloween Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_special_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/cloak_hall"
	},
	description = "Glows in the dark!",
	season = "halloween",
})

nxshop.createItem("cloak_hall", {
	title = "Glowing Halloween Cloak Vampire",
	category = "hats",
	slot = "back",
	usePriceOf = "_special_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	--bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/cloak_hall"
	},
	description = "Glows in the dark!",
	season = "halloween",
})

nxshop.createItem("hat_caphat_maga", {
	title = "MAGA Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_special_bodywear",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_maga"
	},
	description = "MAKE AMERICA GREAT AGAIN",
	--noSell = true,
})

nxshop.createItem("hat_caphat_maga2", {
	title = "MAGA Full Text Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_special_bodywear",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_maga2"
	},
	description = "MAKE AMERICA GREAT AGAIN",
	--noSell = true,
})

nxshop.createItem("hat_caphat_bear", {
	title = "Polar Bear Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_animated_bodywear",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_bear"
	},
	description = "Look at him go, taking it slow",
})

nxshop.createItem("scarf_porange", {
	title = "Pumpkin-Orange Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_free",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(184,95,0),
	submat = submat_scarftips_nocolor,
	description = "Happy Halloween!",
	season = "halloween",
	noSell = true,
})


-------------------------------------------------------------

CreateSkinnedHats("hat_bandana",{
	title = "White Mask Bandana",
	category = "hats",
	slot = "face",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/gangwrap.mdl",
	skin = 0,
	--attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0.05, -2.9),
},{
	name = "color_red",
	title = "Red Mask Bandana",
	color = Color(230,96,16)
},{
	name = "color_green",
	title = "Green Mask Bandana",
	color = Color(96,230,16)
},{
	name = "color_blue",
	title = "Blue Mask Bandana",
	color = Color(16,128,230)
},{
	name = "color_gray",
	title = "Dark Mask Bandana",
	color = Color(100,100,100)
},{
	name = "color_cold",
	title = "Cold-Gray Mask Bandana",
	color = Color(96,100,120)
},{
	name = "color_warm",
	title = "Warm-Gray Mask Bandana",
	color = Color(120,100,96)
},{
	name = "color_black",
	title = "Black Mask Bandana",
	color = Color(32,32,32)
},{
	name = "camo",
	title = "Mask Bandana Camo",
	usePriceOf = "_textured_hat",
	skin = 6
},{
	name = "cortix_snow",
	title = "Mask Bandana Cortix Snow",
	usePriceOf = "_textured_hat",
	skin = 7
},{
	name = "cortix_forest",
	title = "Mask Bandana Cortix Forest",
	usePriceOf = "_textured_hat",
	skin = 8
},{
	name = "red",
	title = "Mask Bandana Red Pattern",
	usePriceOf = "_textured_hat",
	skin = 1
},{
	name = "purple",
	title = "Mask Bandana Purple Pattern",
	usePriceOf = "_textured_hat",
	skin = 2
},{
	name = "green",
	title = "Mask Bandana Green Pattern",
	usePriceOf = "_textured_hat",
	skin = 3
},{
	name = "think",
	title = "Thinking Mask Bandana",
	usePriceOf = "_textured_hat",
	skin = 11
},{
	name = "bandetto",
	title = "Glowing Mask Bandana Bandetto",
	usePriceOf = "_special_hat",
	skin = 4
},{
	name = "bandetto_black",
	title = "Glowing Mask Bandana Black Bandetto",
	usePriceOf = "_special_hat",
	skin = 5
},{
	name = "skull",
	title = "Glowing Mask Bandana Skull Outline",
	usePriceOf = "_special_hat",
	skin = 9
},{
	name = "skull2",
	title = "Glowing Mask Bandana Skull",
	usePriceOf = "_special_hat",
	skin = 10
},{
	name = "kiss",
	title = "Glowing Mask Bandana Kiss",
	usePriceOf = "_special_hat",
	skin = 12
})

nxshop.createItem("scarf_ru", {
	title = "Russian Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 0,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/scarf_ru"
	},
	dontshow_web = true,
})

nxshop.createItem("scarf_ussr", {
	title = "USSR Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 0,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/scarf_ussr"
	},
	-- noSell = true,
	dontshow_web = true,
})

nxshop.createItem("scarf_ua", {
	title = "Ukrainian Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 0,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/scarf_ua"
	},
	dontshow_web = true,
})

nxshop.createItem("scarf_fr", {
	title = "French Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 0,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/scarf_fr"
	}
})

nxshop.createItem("scarf_bnr", {
	title = "Belarusian Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_free",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 0,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = {
		[0] = "models/grinchfox/body_wear/scarf_bnr"
	},
	availableSince = 20200812,
	noSell = true,
})

nxshop.createItem("hat_caphat_fbi", {
	title = "FBI Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_fbi"
	}
})

nxshop.createItem("hat_caphat_youtube", {
	title = "YouTube Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_youtube"
	}
})

nxshop.createItem("hat_caphat_niteko", {
	title = "Niteko Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_niteko"
	}
})

nxshop.createItem("hat_caphat_salamon", {
	title = "Salamon Good Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
	submat = {
		[0] = "models/grinchfox/head_wear/caphat_salamon"
	}
})

nxshop.createItem("hat_paperbag", {
	title = "Paperbag",
	category = "hats",
	slot = "face",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/paperbaghat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4.9, 0, -3),
})

nxshop.createItem("hat_witch", {
	title = "Old Witch's Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/witchhat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05,
	viewport_dist = 40
})

nxshop.createItem("hat_kamina", {
	title = "Kamina Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_special_hat",
	model = "models/grinchfox/head_wear/fancyglasses1.mdl",
	attachment = "eyes",
	pos = Vector(-3.7, 0, -3),
})

nxshop.createItem("hat_gunnar", {
	title = "Gunnar Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_special_hat",
	model = "models/grinchfox/head_wear/fancyglasses2.mdl",
	attachment = "eyes",
	pos = Vector(-4 + .3, 0, -3)
})

nxshop.createItem("hat_starview", {
	title = "StarView Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/fancyglasses3.mdl",
	attachment = "eyes",
	pos = Vector(-4, 0, -3)
})

nxshop.createItem("hat_fancyglasses4", {
	title = "Nerd's Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/fancyglasses4.mdl",
	availableSince = 20261116,
	attachment = "eyes",
	pos = Vector(-4, 0, -3)
})

nxshop.createItem("hat_fancyglasses5", {
	title = "Cupid Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_special_hat",
	model = "models/grinchfox/head_wear/fancyglasses5.mdl",
	availableSince = 20261116,
	attachment = "eyes",
	pos = Vector(-4, 0, -3),
})

nxshop.createItem("hat_sunglasses", {
	title = "Dark Sunglasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/sunglasses.mdl",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.8)
})

nxshop.createItem("hat_eyecover", {
	title = "Black Eye Cover",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/eyecover.mdl",
	attachment = "eyes",
	pos = Vector(-3.8, 0, -2.8)
})

nxshop.createItem("hat_santabeard", {
	title = "Santa's Beard",
	category = "hats",
	slot = "face",
	usePriceOf = "_free",
	model = "models/tallmancor/hatnx/boroda.mdl",
	attachment = "mouth",
	ang = Angle(0, 90, 0),
	pos = Vector(-1.5, 0, 0.5),
	availableSince = 20191230,
	noSell = not server.newyear,
	season = "newyear",
})

--local mat_smoke = Material"particles/smokey"
nxshop.createItem("hat_monkeypipe", {
	title = "Monkey Pipe",
	category = "hats",
	slot = "mouth",
	usePriceOf = "_special_hat",
	model = "models/grinchfox/head_wear/smokingpipe_monkey.mdl",
	attachment = "mouth",
	pos = Vector(-5, 0, 0),
	--[[
	ondraw = function( self )

		local ps = self.particles
		if not IsValid(ps) then
			ps = ParticleEmitter( self:GetPos(), false)
			ps:SetNoDraw( not self.is_inworld )
			self.particles = ps
		end
		if not self.nextemmit or self.nextemmit < CurTime() then
			self.nextemmit = CurTime()+math.random(1,8)
			local p,_ = LocalToWorld(
				Vector(7.6,1.8,-0.8),
				Angle(),
				self:GetRenderOrigin() or self:GetPos() or Vector(),
				self:GetRenderAngles() or self:GetAngles() or Angle()
			)
			--debugoverlay.Cross( p, 8, 1, color_white, true )
			local p = ps:Add(mat_smoke,p)
			p:SetColor( 64,255,16 )
			p:SetGravity( Vector(0,0,1) )
			p:SetAirResistance( 0.5 )
			p:SetRollDelta( math.random(100)/100-0.1)
			p:SetDieTime( 10 )
			p:SetLifeTime( 0 )
			p:SetStartSize( 0.1 )
			p:SetEndSize( 16 )
			p:SetStartAlpha( 16 )
			p:SetEndAlpha( 0 )
		end

		self:DrawModel()
		if not self.is_inworld then ps:Draw() end
	end,
	onremove = function( self )
		if self.particles then
			self.particles:Finish()
		end
	end
	]]
})

nxshop.createItem("hat_eyecover_white", {
	title = "Medical Eye Cover",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/eyecover.mdl",
	attachment = "eyes",
	skin = 1,
	pos = Vector(-3.8, 0, -2.8)
})

nxshop.createItem("hat_dealsunglasses", {
	title = "Deal Sunglasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_special_hat",
	model = "models/grinchfox/head_wear/dealglasses_fix.mdl",
	attachment = "eyes",
	pos = Vector(-4.4, 0, -2.9)
})

nxshop.createItem("hat_stereoglasses", {
	title = "Stereo Glasses",
	category = "hats",
	slot = "glasses",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/stereoglasses.mdl",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9)
})

nxshop.createItem("hat_greed", {
	title = "Greedy Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/jewhat.mdl",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_specgreed", {
	title = "Specially Greedy Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/jewhat.mdl",
	attachment = "eyes",
	skin = 1,
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_friday", {
	title = "Jason's Friday Mask",
	category = "hats",
	slot = "face",
	usePriceOf = "_special_hat",
	model = "models/rawjesus/wear/jason.mdl",
	attachment = "eyes",
	pos = Vector(-4, 0, -3)
})

nxshop.createItem("hat_anon", {
	title = "Guy Fawkes Mask",
	category = "hats",
	slot = "face",
	usePriceOf = "_special_hat",
	model = "models/rawjesus/wear/anon.mdl",
	attachment = "eyes",
	pos = Vector(-3.8, 0, -3)
})

nxshop.createItem("hat_christmas_red", {
	title = "Red Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(255,0,0),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_christmas_yellow", {
	title = "Yellow Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(255,191,0),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_christmas_green", {
	title = "Green Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(32,200,0),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_christmas_blue", {
	title = "Blue Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(0,96,255),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_christmas_dark", {
	title = "Dark Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(32,32,32),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_christmas_Grey", {
	title = "Gray Christmas Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/christmas_hat.mdl",
	color = Color(200,200,200),
	attachment = "eyes",
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_fedora", {
	title = "Fedora",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/hat1.mdl",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_fedora2", {
	title = "Brown Fedora",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/hat1.mdl",
	skin = 1,
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_tophat", {
	title = "Black Top Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/tophat.mdl",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_tophat2", {
	title = "White Top Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/tophat.mdl",
	skin = 1,
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_tophat3", {
	title = "Expression Top Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/tophat.mdl",
	skin = 2,
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
	scale = 1.05
})

nxshop.createItem("hat_medichat", {
	title = "Blue Medic Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headbaghat1.mdl",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -3),
	scale = 1.05
})

nxshop.createItem("hat_medichat2", {
	title = "Red Medic Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headbaghat1.mdl",
	skin = 1,
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -3),
	scale = 1.05
})

nxshop.createItem("hat_medichat3", {
	title = "Green Medic Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headbaghat1.mdl",
	skin = 2,
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -3),
	scale = 1.05
})

nxshop.createItem("hat_pirate", {
	title = "Pirate Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/phat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
})

nxshop.createItem("hat_pirate2", {
	title = "Pirate Bay Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/phat.mdl",
	skin = 1,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
})

nxshop.createItem("hat_pirate3", {
	title = "GMod Pirate Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/phat.mdl",
	skin = 2,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -2),
})

nxshop.createItem("hat_candybobber", {
	title = "Candybobber",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/candybobber.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	--ang = Angle(90, 0, -90),
	pos = Vector(-4, 0, -3),
})

nxshop.createItem("hat_headwrap_redpat", {
	title = "Red Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_greenpat", {
	title = "Green Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 1,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_bluepat", {
	title = "Blue Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 2,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_purplepat", {
	title = "Elite Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 3,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_blackn", {
	title = "White Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 4,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_white", {
	title = "Black Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 5,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_bag", {
	title = "Bag Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 6,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_headwrap_carpet", {
	title = "Carpet Headwrap",
	category = "hats",
	slot = "face",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/headwrap.mdl",
	skin = 7,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.9),
})

nxshop.createItem("hat_caphat_rf", {
	title = "RockFord Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_topkek", {
	title = "TOP KEK CAP",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 1,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_sippas", {
	title = "Sippa's Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 2,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_mayor", {
	title = "\"Mayor\" Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 3,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_camo", {
	title = "Camo Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 4,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_nx", {
	title = "Cap NX",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 5,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_pornhub", {
	title = "Porn Cap Hub",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 6,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_pine", {
	title = "Pine Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 7,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_pacman", {
	title = "Pacman Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 8,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_caphat_nurse", {
	title = "Nurse Cap",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/caphat.mdl",
	skin = 9,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_rf", {
	title = "RockFord Baseball Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_topkek", {
	title = "Baseball Hat TOP KEK",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 1,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_sippas", {
	title = "Sippa's Baseball Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 2,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_mayor", {
	title = "Baseball Hat \"Mayor\"",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 3,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_camo", {
	title = "Camo Baseball Hat",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 4,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_nx", {
	title = "Baseball Hat NX",
	category = "hats",
	slot = "hat",
	usePriceOf = "_default_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 5,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("hat_baseballhat_pornhub", {
	title = "Porn Baseball Hub",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/head_wear/baseballhat.mdl",
	skin = 6,
	attachment = "anim_attachment_head",
	attachment = "eyes",
	pos = Vector(-4, 0, -2.5),
})

nxshop.createItem("cloak", {
	title = "Vampire Dark Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("cloak_nx", {
	title = "Vampire Cloak NX",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	skin = 1,
	icon_distance = 0.8,
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest"

})
nxshop.createItem("cloak_vampire", {
	title = "Vampire Red Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	skin = 2,
	icon_distance = 0.8,
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest"

})
nxshop.createItem("cloak_combine", {
	title = "Combo-vampire Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	skin = 3,
	icon_distance = 0.8,
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("cloak_low", {
	title = "Dark Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("cloak_low_nx", {
	title = "Cloak NX",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bodygroups = { neck = 1 },
	skin = 1,
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("cloak_low_vampire", {
	title = "Red Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bodygroups = { neck = 1 },
	skin = 2,
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("cloak_low_combine", {
	title = "Combine Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/cloak.mdl",
	bodygroups = { neck = 1 },
	skin = 3,
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest"
})

nxshop.createItem("winter_cloak_red", {
	title = "Red Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(255,0,0)
})

nxshop.createItem("winter_cloak_yellow", {
	title = "Yellow Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(255,200,0)
})

nxshop.createItem("winter_cloak_green", {
	title = "Green Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(32,200,0)
})

nxshop.createItem("winter_cloak_blue", {
	title = "Blue Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(0,96,255)
})

nxshop.createItem("winter_cloak_pink", {
	title = "Pink Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(255,64,160)
})

nxshop.createItem("winter_cloak_black", {
	title = "Black Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(20,20,20)
})

nxshop.createItem("winter_cloak_white", {
	title = "White Winter Cloak",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/winter_cloak.mdl",
	bodygroups = { neck = 1 },
	bonemerge = true,
	icon_distance = 0.8,
	viewport_dist = 96,
	viewport_attachment = "chest",
	color = Color(200,200,200)
})

nxshop.createItem("scarf", {
	title = "Gray Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_nx", {
	title = "Scarf NX",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = nxserv.region_lang == "fr" and 0 or 1,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	submat = nxserv.region_lang == "fr" and {
		[0] = "models/grinchfox/body_wear/scarf_nx_fr"
	} or nil
})

nxshop.createItem("scarf_rainbow", {
	title = "Rainbow Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 2,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_missing", {
	title = "Missing Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 3,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_rasta", {
	title = "Rasta Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 4,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_cmb", {
	title = "Combine Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 5,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_white", {
	title = "White Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest"
})

nxshop.createItem("scarf_red", {
	title = "Red Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(200,0,0),
	submat = submat_scarftips_nocolor
})

nxshop.createItem("scarf_yellow", {
	title = "Yellow Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(200,160,0),
	submat = submat_scarftips_nocolor
})

nxshop.createItem("scarf_green", {
	title = "Green Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(16,160,16),
	submat = submat_scarftips_nocolor
})

nxshop.createItem("scarf_blue", {
	title = "Blue Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(0,160,255),
	submat = submat_scarftips_nocolor
})

nxshop.createItem("scarf_bubblegum", {
	title = "Bubblegum Pink Scarf",
	category = "hats",
	slot = "neck",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/scarf.mdl",
	skin = 6,
	bonemerge = true,
	icon_distance = 0.7,
	viewport_dist = 48,
	viewport_attachment = "chest",
	color = Color(255,174,201),
	submat = submat_scarftips_nocolor
})

nxshop.createItem("sythe", {
	title = "Scythe",
	category = "hats",
	slot = "back",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/sythe.mdl",
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest",
})

nxshop.createItem("sythe_used", {
	title = "Used Scythe",
	category = "hats",
	slot = "back",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/sythe.mdl",
	skin = 1,
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest",
})

nxshop.createItem("sythe_pink", {
	title = "Pink Scythe",
	category = "hats",
	slot = "back",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/sythe.mdl",
	skin = 2,
	bonemerge = true,
	viewport_dist = 96,
	viewport_attachment = "chest",
})

nxshop.createItem("wings_white", {
	title = "White Wings",
	category = "hats",
	slot = "back",
	usePriceOf = "_textured_bodywear",
	model = "models/grinchfox/body_wear/angel_wings.mdl",
	bonemerge = true,
	viewport_dist = 128,
	viewport_attachment = "chest",
})

nxshop.createItem("golden_nimb", {
	title = "Golden Angel Nimb",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/body_wear/angel_nimb.mdl",
	bonemerge = true
})

nxshop.createItem("horns", {
	title = "A pair of Horns",
	category = "hats",
	slot = "hat",
	usePriceOf = "_textured_hat",
	model = "models/grinchfox/body_wear/horns.mdl",
	bonemerge = true,
})

nxshop.createItem("thin_tail", {
	title = "Thin Tail",
	category = "hats",
	slot = "tail",
	usePriceOf = "_default_bodywear",
	model = "models/grinchfox/body_wear/thintail.mdl",
	bonemerge = true,
	viewport_dist = 128,
	viewport_attachment = "chest",
})

do -- Donial
	local scarves = {
		{class = "scarf_candy", title = "Candy Cane Scarf", skin = 0},
		{class = "scarf_nordic", title = "Nordic Scarf", skin = 1},
		{class = "scarf_tartan", title = "Tartan Scarf", skin = 2},
		{class = "scarf_xmas", title = "Christmas Scarf", skin = 3},
		{class = "scarf_frost", title = "Frost Scarf", skin = 4},
		{class = "scarf_ice", title = "Ice Scarf", skin = 5},
		{class = "scarf_bluetartan", title = "Blue Tartan Scarf", skin = 6},
		{class = "scarf_winter", title = "Winter Scarf", skin = 7},
		{class = "scarf_br_gold", title = "Gold Battle Royale Scarf", model = "scarf_br_gold", noSell = true},
		{class = "scarf_br_navy", title = "Navy Battle Royale Scarf", model = "scarf_br_navy", noSell = true},
		{class = "scarf_tryhard", title = "Tryhard Scarf", model = "scarf_tryhard", noSell = true},
	}

	for _, scarf in ipairs(scarves) do
		nxshop.createItem(scarf.class, {
			title = scarf.title,
			availableSince = 20261220,
			category = "hats",
			slot = "neck",
			usePriceOf = "_textured_bodywear",
			model = "models/donial/body_wear/" .. (scarf.model or "scarf") .. ".mdl",
			skin = scarf.skin,
			bonemerge = true,
			icon_distance = 0.7,
			viewport_dist = 48,
			viewport_attachment = "chest",
			noSell = scarf.noSell,
		})
	end

	CreateSkinnedHats("garland_scarf", {
		title = "Garland Scarf",
		availableSince = 20261220,
		category = "hats",
		slot = "neck",
		usePriceOf = "_special_bodywear",
		model = "models/donial/body_wear/garland_scarf.mdl",
		followBone = "ValveBiped.Bip01_Spine4",
		-- Model origin relative to Spine4, including the inverse bind pose.
		pos = Vector(-57.08458, 12.07345, 0),
		ang = Angle(-90, 172.75, 0),
		bonemerge = true,
		icon_distance = 0.7,
		viewport_dist = 48,
		viewport_attachment = "chest",
		noSell = true,
	}, {
		name = "lights",
		title = "Christmas Lights Scarf",
		bodygroups = {fit = 1},
		noSell = false,
	})

	CreateSkinnedHats("hat_colorglasses", {
		title = "Two-Tone Glasses",
		availableSince = 20261220,
		category = "hats",
		slot = "glasses",
		usePriceOf = "_textured_hat",
		model = "models/donial/head_wear/colorglasses.mdl",
		attachment = "eyes",
		ang = Angle(0, 90, 0),
		pos = Vector(-4.62, 0, -2.88),
		scale = Vector(0.97, 1.14, 1),
	}, {
		name = "black",
		title = "Black Lens Glasses",
		skin = 1,
	})

	nxshop.createItem("hat_snowglasses", {
		title = "Snow Goggles",
		availableSince = 20261220,
		category = "hats",
		slot = "glasses",
		usePriceOf = "_textured_hat",
		model = "models/donial/head_wear/snowglasses.mdl",
		attachment = "eyes",
		ang = Angle(0, 90, 0),
		pos = Vector(-4, 0, -2.8),
	})

	nxshop.createItem("hat_rudolph_nose", {
		title = "Rudolph's Nose",
		availableSince = 20261220,
		category = "hats",
		slot = "face",
		usePriceOf = "_special_hat",
		model = "models/donial/head_wear/rudolph_nose.mdl",
		attachment = "eyes",
		ang = Angle(0, 90, 0),
		pos = Vector(-2.45, 0, -3.25),
	})

	CreateSkinnedHats("hat_ushanka", {
		title = "Ushanka",
		availableSince = 20261220,
		category = "hats",
		slot = "hat",
		usePriceOf = "_default_hat",
		model = "models/donial/head_wear/ushanka.mdl",
		attachment = "eyes",
		ang = Angle(0, 90, 0),
		pos = Vector(-3.65, 0, -1.82),
		scale = Vector(0.873, 0.97, 0.97),
	}, {
		name = "leather",
		title = "Leather Ushanka",
		skin = 1,
	}, {
		name = "green",
		title = "Green Ushanka",
		skin = 2,
	}, {
		name = "blue",
		title = "Blue Ushanka",
		skin = 3,
	}, {
		name = "red",
		title = "Red Ushanka",
		skin = 4,
	})

	CreateSkinnedHats("hat_xmas_antlers", {
		title = "Reindeer Antlers",
		availableSince = 20261220,
		category = "hats",
		slot = "hat",
		usePriceOf = "_textured_hat",
		model = "models/donial/head_wear/xmas_antlers.mdl",
		attachment = "eyes",
		ang = Angle(0, 90, 0),
		pos = Vector(-2.5, -0.08, -2.6),
		scale = Vector(0.82, 1, 1),
	}, {
		name = "small",
		title = "Small Reindeer Antlers",
		bodygroups = {style = 1},
		noSell = true,
	})
end

-- Eihiro
nxshop.createItem("hat_mustache", {
	title = "Mustache",
	availableSince = 20261220,
	category = "hats",
	slot = "mouth",
	usePriceOf = "_default_hat",
	model = "models/eihiro/mustache/mustache.mdl",
	attachment = "eyes",
	pos = Vector(-4.6, 0, -3.1),
})

do -- indoingard
	local masks = {
		{name = "nekoarc_mask", title = "Neco-Arc Mask"},
		{name = "witch_mask", title = "Witch Mask"},
		{name = "bat_mask", title = "Bat Mask", pos = Vector(-2.6, 0, -2.4)},
		{name = "spider_mask", title = "Spider Mask", pos = Vector(-2.6, 0, -2.4)},
	}

	for _, mask in ipairs(masks) do
		nxshop.createItem("hat_" .. mask.name, {
			title = mask.title,
			availableSince = 20261220,
			category = "hats",
			slot = "face",
			price = 350000,
			cur = "darkrp",
			model = "models/indoingard/" .. mask.name .. ".mdl",
			attachment = "eyes",
			pos = mask.pos or Vector(-4, 0, -2),
		})
	end
end

