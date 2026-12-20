-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/06_radio.lua
fishingmod.AddCatch({
    friendly = "Старинное радио",
    rarity   = "uncommon",
    type     = "prop_physics",
    models   = { "models/props_lab/citizenradio.mdl" },
    size     = 12,
    rareness = 2900,
    yank     = 180,
    mindepth = 80,
    maxdepth = 20000,
    expgain  = 50,
    levelrequired = 1,
    remove_on_release = false,
    value    = 78,
    bait     = { "models/props_lab/tpplug.mdl" },
})

