-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/08_stove.lua
fishingmod.AddCatch({
    friendly = "Походная плита",
    rarity   = "rare",
    type     = "prop_physics",
    models   = { "models/props_c17/furniturestove001a.mdl" },
    size     = 16,
    rareness = 4800,
    yank     = 380,
    mindepth = 120,
    maxdepth = 20000,
    expgain  = 95,
    levelrequired = 3,
    remove_on_release = false,
    value    = 150,
    bait     = { "models/props_c17/metalpot001a.mdl", "models/props_c17/metalpot002a.mdl" },
})

