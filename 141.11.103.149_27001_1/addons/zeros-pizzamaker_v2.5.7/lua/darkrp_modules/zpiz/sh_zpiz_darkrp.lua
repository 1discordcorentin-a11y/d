-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/darkrp_modules/zpiz/sh_zpiz_darkrp.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

TEAM_ZPIZ_CHEF = DarkRP.createJob("Cuisinier", {
    color = Color(0, 128, 255, 255),
    model = {""},
    description = [[Cuisinier en ville!]],
    weapons = {"pulse_inventory","weapon_pulse_phone","pulse_portefeuille"},
    command = "zpiz_pizzachef01",
    max = 4,
    salary = 5,
    admin = 0,
    vote = false,
    category = "Civil",
    hasLicense = false
})
                                                                                                                                                                                                                                                                               




-- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

DarkRP.createCategory{
    name = "PizzaChef",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 107, 0, 255),
    canSee = function(ply) return true end,
    sortOrder = 104
}

DarkRP.createEntity("Four à pizza", {
    ent = "zpiz_oven",
    model = "models/zerochain/props_pizza/zpizmak_oven.mdl",
    price = 250,
    max = 3,
    cmd = "buyzpiz_PizzaOven",
    allowed = TEAM_ZPIZ_CHEF,
    category = "PizzaChef"
})

DarkRP.createEntity("Frigo", {
    ent = "zpiz_fridge",
    model = "models/props_c17/FurnitureFridge001a.mdl",
    price = 100,
    max = 1,
    cmd = "buyzpiz_fridge",
    allowed = TEAM_ZPIZ_CHEF,
    category = "PizzaChef"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

--DarkRP.createEntity("CustomerTable", {
--    ent = "zpiz_customertable",
--    model = "models/props_c17/FurnitureTable001a.mdl",
--    price = 200,
----    max = 3,
 --   cmd = "buyzpiz_customertable",
 --   allowed = TEAM_ZPIZ_CHEF,
 --   category = "PizzaChef"
--})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

--DarkRP.createEntity("OpenSign", {
 --   ent = "zpiz_opensign",
 --   model = "models/props_trainstation/TrackSign02.mdl",
 --   price = 50,
 ---   max = 1,
--    cmd = "buyzpiz_opensign",
--    allowed = TEAM_ZPIZ_CHEF,
 --   category = "PizzaChef"
--})

