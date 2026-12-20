-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/sh_zpiz_ingredient_config.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

zpiz = zpiz or {}
zpiz.config = zpiz.config or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

zpiz.config.Ingredient = {
    // How many ingredients can each player spawn
    Limit = 50,

    // How long until the ingredient despawn, -1 disables this function
    Despawn = 60
}

// This Sets up our Fridge Shop and also the available Ingredients for Pizza
zpiz.config.Ingredients = {}
local function AddIngredient(data) return table.insert(zpiz.config.Ingredients,data) end

ZPIZ_ING_DOUGH = AddIngredient({
    name = "Pâte",
    model = "models/zerochain/props_pizza/zpiz_pizzadough.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_dough.png", "smooth"),
    desc = "Pâte a pizza",
    limit = 7,
    price = 1
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

ZPIZ_ING_TOMATO = AddIngredient({
    name = "Sauce Tomate",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_tomato.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_tomato.png", "smooth"),
    desc = "",
    price = 1,
    limit = 5,
    color = Color(200, 0, 0)
})

ZPIZ_ING_CHEESE = AddIngredient({
    name = "Fromage",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_cheese.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_cheese.png", "smooth"),
    desc = "",
    price = 1,
    limit = 5,
    color = Color(252, 223, 118)
})

ZPIZ_ING_SPINAT = AddIngredient({
    name = "Épinard",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_spinat.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_spinat.png", "smooth"),
    desc = "",
    price = 5,
    limit = 5,
    color = Color(139, 164, 60)
})

ZPIZ_ING_SALAMI = AddIngredient({
    name = "Salami",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_salami.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_salami.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(131, 23, 29)
})

ZPIZ_ING_OLIVES = AddIngredient({
    name = "Olives",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_olives.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_olive.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(156, 155, 34)
})

ZPIZ_ING_EGGPLANT = AddIngredient({
    name = "Aubergine",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_eggplant.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_eggplant.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(90, 14, 94)
})

ZPIZ_ING_CHILLI = AddIngredient({
    name = "Piment",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_chilli.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_chilli.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(255, 57, 57)
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

ZPIZ_ING_PICKLE = AddIngredient({
    name = "Saumure",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_pickle.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_pickle.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(25, 31, 19)
})

ZPIZ_ING_MUSHROOM = AddIngredient({
    name = "Champignon",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_mushroom.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_mushroom.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(249, 220, 178)
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

ZPIZ_ING_PINEAPPLE = AddIngredient({
    name = "Ananas",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_pineapple.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_pineapple.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(238, 175, 74)
})

ZPIZ_ING_EGG = AddIngredient({
    name = "Œuf",
    model = "models/props_phx/misc/egg.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_egg.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(229, 229, 229)
})

ZPIZ_ING_BACON = AddIngredient({
    name = "Bacon",
    model = "models/zerochain/props_pizza/zpizmak_ingredient_bacon.mdl",
    icon = Material("materials/zerochain/zpizmak/ui/icons/zpizmak_bacon.png", "smooth"),
    desc = "",
    price = 2,
    limit = 5,
    color = Color(118, 29, 33)
})

