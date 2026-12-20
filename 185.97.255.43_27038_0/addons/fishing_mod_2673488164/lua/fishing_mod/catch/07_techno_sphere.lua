-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/07_techno_sphere.lua
fishingmod.AddCatch({
    friendly = "Техно-сфера Альянса",
    rarity   = "uncommon",
    type     = "prop_physics",
    models   = { "models/roller.mdl" },
    size     = 11,
    rareness = 3600,
    yank     = 260,
    mindepth = 100,
    maxdepth = 20000,
    expgain  = 65,
    levelrequired = 2,
    remove_on_release = false,
    value    = 105,
    bait     = { "models/props_junk/propanecanister001a.mdl", "models/items/battery.mdl" },
})

