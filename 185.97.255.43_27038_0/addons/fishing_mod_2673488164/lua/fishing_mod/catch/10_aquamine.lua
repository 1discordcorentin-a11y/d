-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/10_aquamine.lua
fishingmod.AddCatch({
    friendly = "Морская мина",
    rarity   = "rare",
    type     = "prop_physics",
    models   = { "models/combine_helicopter/helicopter_bomb01.mdl" },
    size     = 13,
    rareness = 5800,
    yank     = 420,
    mindepth = 130,
    maxdepth = 20000,
    expgain  = 125,
    levelrequired = 4,
    remove_on_release = false,
    value    = 200,
    bait     = { "models/props_junk/propanecanister001a.mdl" },
})

