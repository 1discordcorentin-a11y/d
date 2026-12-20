-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/15_ichthyosaur.lua
fishingmod.AddCatch({
    friendly = "Королевский Ихтиозавр",
    rarity   = "mythic",
    type     = "prop_ragdoll",
    models   = { "models/antlion_guard.mdl" },
    size     = 24,
    rareness = 34000,
    yank     = 1100,
    mindepth = 200,
    maxdepth = 20000,
    expgain  = 900,
    levelrequired = 15,
    remove_on_release = false,
    value    = 1500,
    bait     = { "models/props_lab/jar01a.mdl", "models/gibs/hgibs.mdl" },
})

