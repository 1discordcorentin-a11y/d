-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/04_headcrab.lua
fishingmod.AddCatch({
    friendly = "Морской хедкраб",
    rarity   = "uncommon",
    type     = "prop_physics",
    models   = {
        "models/headcrabclassic.mdl",
        "models/headcrabblack.mdl",
        "models/headcrab.mdl",
    },
    size     = 10,
    rareness = 2600,
    yank     = 220,
    mindepth = 80,
    maxdepth = 20000,
    expgain  = 45,
    levelrequired = 1,
    remove_on_release = false,
    value    = 68,
    bait     = { "models/weapons/w_bugbait.mdl", "models/gibs/hgibs.mdl" },
})

