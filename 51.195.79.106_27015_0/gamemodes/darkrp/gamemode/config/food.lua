-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/food.lua
DarkRP.createFood(DarkRP.getPhrase("burger"), {
	key = "burger",
	model = "models/food/burger.mdl",
	energy = 25,
	price = 25,
	color = Color(230,192,64),
	noSell = GAMEMODE.Config.halloween,
})
DarkRP.createFood(DarkRP.getPhrase("hotdog"), {
	key = "hotdog",
	model = "models/food/hotdog.mdl",
	energy = 25,
	price = 25,
	color = Color(230,160,96),
	noSell = GAMEMODE.Config.halloween,
})
--[[
DarkRP.createFood("Банан", {
	model = "models/props/cs_italy/bananna.mdl",
	energy = 25,
	price = 25
})
DarkRP.createFood("Вязка бананов", {
	model = "models/props/cs_italy/bananna_bunch.mdl",
	energy = 25,
	price = 25
})
]]
DarkRP.createFood(DarkRP.getPhrase("watermelon"), {
	key = "watermelon",
	model = "models/props_junk/watermelon01.mdl",
	energy = 25,
	price = 25,
	color = Color(64,128,72),
	noSell = GAMEMODE.Config.halloween,
})
DarkRP.createFood(DarkRP.getPhrase("water_bottle"), {
	key = "water_bottle",
	model = "models/props_junk/GlassBottle01a.mdl",
	energy = 25,
	price = 25,
	color = Color(128,192,192),
	noSell = GAMEMODE.Config.halloween,
})
DarkRP.createFood(DarkRP.getPhrase("soda"), {
	key = "soda",
	model = "models/props_junk/PopCan01a.mdl",
	energy = 25,
	price = 25,
	color = Color(64,128,192),
	noSell = GAMEMODE.Config.halloween,
})
--[[
DarkRP.createFood(DarkRP.getPhrase("water_bottle"), {
	model = "models/props_junk/garbage_plasticbottle003a.mdl",
	energy = 25,
	price = 25,
	color = Color(128,192,192)
})
]]
DarkRP.createFood(DarkRP.getPhrase("milk"), {
	key = "milk",
	model = "models/props_junk/garbage_milkcarton002a.mdl",
	energy = 25,
	price = 25,
	color = Color(240,230,220),
	noSell = GAMEMODE.Config.halloween,
})
--[[
DarkRP.createFood(DarkRP.getPhrase("water_bottle"), {
	model = "models/props_junk/garbage_glassbottle001a.mdl",
	energy = 25,
	price = 25,
	color = Color(128,192,192)
})
DarkRP.createFood(DarkRP.getPhrase("water_bottle"), {
	model = "models/props_junk/garbage_glassbottle002a.mdl",
	energy = 25,
	price = 25,
	color = Color(128,192,192)
})
DarkRP.createFood(DarkRP.getPhrase("water_bottle"), {
	model = "models/props_junk/garbage_glassbottle003a.mdl",
	energy = 25,
	price = 25,
	color = Color(128,192,192)
})
]]
DarkRP.createFood(DarkRP.getPhrase("orange"), {
	key = "orange",
	model = "models/grinchfox/rp/orange.mdl",
	energy = 25,
	price = 25,
	color = Color(200,100,0),
	noSell = GAMEMODE.Config.halloween,
})
DarkRP.createFood(DarkRP.getPhrase("pumpkin"), {
	key = "pumpkin",
	model = "models/grinchfox/foliage/pumpkin01a.mdl",
	energy = 25,
	price = 25,
	color = Color(230,192,64),
	noSell = not GAMEMODE.Config.halloween,
})

