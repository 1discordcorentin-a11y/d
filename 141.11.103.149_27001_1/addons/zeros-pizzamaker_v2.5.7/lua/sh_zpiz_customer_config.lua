-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/sh_zpiz_customer_config.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

zpiz = zpiz or {}
zpiz.config = zpiz.config or {}

zpiz.config.Customer = {
    // How much does the player gets payed if he delivers a burned pizza
    BurnedPizzaPenalty = 0.2, //20%

    // The Interval at which new customers get spawned
    RespawnRate = 2,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

    // How many Customers can one Player have at once
    Limit = 3,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

    // Time in seconds we add to the bake time of the pizza for the Customer do wait.
    ExtraWaitTime = 100
}

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

// Customers
///////////////////////
// Some Data for our customers
zpiz.config.Customers = {
    [1] = {
        Model = "models/Humans/Group01/male_07.mdl", // The Customer Model
        SitAnim = {"silo_sit"}, // The Customer Sit Animations
        ServAnim = {"cheer1", "cheer2"} // The Customer gets Pizza Animations
    },
    [2] = {
        Model = "models/Humans/Group01/male_08.mdl",
        SitAnim = {"sitchair1", "silo_sit"},
        ServAnim = {"cheer1", "cheer2"}
    },
    [3] = {
        Model = "models/Humans/Group01/male_09.mdl",
        SitAnim = {"silo_sit"},
        ServAnim = {"cheer1", "cheer2"}
    },
    [4] = {
        Model = "models/Humans/Group01/Female_01.mdl",
        SitAnim = {"sitchair1", "silo_sit"},
        ServAnim = {"cheer1", "heal"}
    },
    [5] = {
        Model = "models/Humans/Group01/Female_02.mdl",
        SitAnim = {"sitchair1", "silo_sit"},
        ServAnim = {"cheer1", "heal"}
    },
    [6] = {
        Model = "models/Humans/Group01/Female_03.mdl",
        SitAnim = {"sitchair1", "silo_sit"},
        ServAnim = {"cheer1", "heal"}
    },
    [7] = {
        Model = "models/Humans/Group01/Male_01.mdl",
        SitAnim = {"silo_sit"},
        ServAnim = {"cheer1", "cheer2"}
    },
    [8] = {
        Model = "models/alyx.mdl",
        SitAnim = {"d1_t03_sit_bed"},
        ServAnim = {"cheer1", "heal"}
    },
    [9] = {
        Model = "models/gman_high.mdl",
        SitAnim = {"silo_sit"},
        ServAnim = {"tiefidget", "lintpick"}
    },
    [10] = {
        Model = "models/Kleiner.mdl",
        SitAnim = {"silo_sit"},
        ServAnim = {"heal"}
    }
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

