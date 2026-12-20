-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/13_deep_crystal.lua
fishingmod.AddCatch({
    friendly = "Кристалл Глубин",
    rarity   = "epic",
    type     = "prop_physics",
    models   = {
        "models/props_lab/jar01a.mdl",
        "models/props_combine/breenclock.mdl",
        "models/props_lab/jar01b.mdl",
    },
    size     = 12,
    rareness = 11500,
    yank     = 560,
    mindepth = 160,
    maxdepth = 20000,
    expgain  = 260,
    levelrequired = 9,
    remove_on_release = false,
    value    = 480,
    bait     = { "models/props_lab/jar01b.mdl" },
})

