-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/11_totem.lua
fishingmod.AddCatch({
    friendly = "Трофейный тотем",
    rarity   = "rare",
    type     = "prop_physics",
    models   = {
        "models/props_lab/huladoll.mdl",
        "models/props_combine/breenglobe.mdl",
    },
    size     = 10,
    rareness = 6400,
    yank     = 290,
    mindepth = 120,
    maxdepth = 20000,
    expgain  = 140,
    levelrequired = 5,
    remove_on_release = false,
    value    = 240,
    bait     = { "models/props_lab/huladoll.mdl" },
})

