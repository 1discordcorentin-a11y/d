-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/01_junk.lua
fishingmod.AddCatch({
    friendly = "Речной хлам",
    rarity   = "common",
    type     = "prop_physics",
    models   = {
        "models/props_junk/shoe001a.mdl",
        "models/props_junk/garbage_coffeemug001a.mdl",
        "models/props_junk/garbage_glassbottle001a.mdl",
        "models/props_junk/garbage_metalcan001a.mdl",
        "models/props_junk/plasticbucket001a.mdl",
    },
    size     = 6,
    rareness = 950,
    yank     = 80,
    mindepth = 40,
    maxdepth = 20000,
    expgain  = 12,
    levelrequired = 0,
    remove_on_release = false,
    value    = 18,
    bait     = "none",
})

