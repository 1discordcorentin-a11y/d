-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/03_river_melon.lua
fishingmod.AddCatch({
    friendly = "Речной арбуз",
    rarity   = "common",
    type     = "prop_physics",
    models   = { "models/props_junk/watermelon01.mdl" },
    size     = 10,
    rareness = 1400,
    yank     = 130,
    mindepth = 60,
    maxdepth = 20000,
    expgain  = 25,
    levelrequired = 0,
    remove_on_release = false,
    value    = 42,
    bait     = { "models/props_junk/watermelon01.mdl", "models/props_junk/popcan01a.mdl" },
})

