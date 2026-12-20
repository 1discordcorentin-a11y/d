-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/14_ded_chest.lua
fishingmod.AddCatch({
    friendly = "Сундук Дедушки (Клад)",
    rarity   = "legendary",
    type     = "prop_physics",
    models   = {
        "models/props_c17/cashregister01a.mdl",
        "models/props_c17/suitcase_passenger_physics.mdl",
    },
    size     = 16,
    rareness = 22000,
    yank     = 750,
    mindepth = 180,
    maxdepth = 20000,
    expgain  = 500,
    levelrequired = 12,
    remove_on_release = false,
    value    = 950,
    bait     = { "models/props_c17/cashregister01a.mdl" },
})

