-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/sh_zpiz_pizza_config.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

zpiz = zpiz or {}
zpiz.config = zpiz.config or {}

zpiz.config.Pizza = {}
local function AddPizza(data) return table.insert(zpiz.config.Pizza,data) end

AddPizza({
    // The name of the Pizza
    name = "Margarita",

    // The Ingredients needed.
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1
    },

     // The Time in seconds the Pizza needs do be Baked
    time = 10,

    // The desciption of the Pizza
    desc = "Pizza Traditionnelle !",

    // The price of the Pizza (The ingredient cost gets later added to this value)
    price = 150,

    // How should the Pizza look when its done
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_magarita.png", "smooth"),

    // How high is the Chance that this Pizza gets choosen by a Customer (1-100)
    chance = 50,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

    // How much Health gets the Player if he eats the Pizza
    health = 5,

    // Here you can define the custom health_cap
    health_cap = 100
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

AddPizza({
    name = "Pizza aux épinards",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_SPINAT] = 2,
    },
    time = 15,
    desc = "A really Green Pizza!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_spinat.png", "smooth"),
    chance = 25,
    health = 15,
    health_cap = 100
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

AddPizza({
    name = "Pizza au salami",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_SALAMI] = 2,
    },
    time = 15,
    desc = "A Donkey Pizza!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_salami.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

AddPizza({
    name = "Pizza au olives",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_OLIVES] = 3,
    },
    time = 20,
    desc = "A Italiano Pizza!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_olivia.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})

AddPizza({
    name = "Grande Pizza",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_SALAMI] = 1,
        [ZPIZ_ING_OLIVES] = 1,
        [ZPIZ_ING_EGGPLANT] = 1,
        [ZPIZ_ING_SPINAT] = 1,
        [ZPIZ_ING_PICKLE] = 1,
    },
    time = 120,
    desc = "A Big Pizza!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_grande.png", "smooth"),
    chance = 5,
    health = 60,
    health_cap = 200
})

AddPizza({
    name = "Pizza au Bacon",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_BACON] = 2,
    },
    time = 25,
    desc = "Bacon!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_bacon.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})

AddPizza({
    name = "Pizzaa l'oeuf",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_EGG] = 1,
        [ZPIZ_ING_CHILLI] = 1,
        [ZPIZ_ING_BACON] = 1,
    },
    time = 25,
    desc = "Eggs and more Eggs.",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_egg.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})

AddPizza({
    name = "Pizza au Champignon",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 1,
        [ZPIZ_ING_SPINAT] = 1,
        [ZPIZ_ING_CHILLI] = 1,
        [ZPIZ_ING_MUSHROOM] = 1,
    },
    time = 25,
    desc = "Dont gets you High.",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_mushroom.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})

AddPizza({
    name = "Pizza Hawaï",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 2,
        [ZPIZ_ING_PINEAPPLE] = 1,
    },
    time = 30,
    desc = "Tropical Taste!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_hawai.png", "smooth"),
    chance = 10,
    health = 15,
    health_cap = 100
})

AddPizza({
    name = "Pizza au fromage",
    recipe = {
        [ZPIZ_ING_TOMATO] = 1,
        [ZPIZ_ING_CHEESE] = 3,
    },
    time = 30,
    desc = "A cheese Pizza!",
    price = 30,
    icon = Material("materials/zerochain/zpizmak/ui/pizzas/pizza_cheese.png", "smooth"),
    chance = 10,
    health = 5,
    health_cap = 100
})

