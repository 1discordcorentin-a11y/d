-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/12_combine_trophy.lua
fishingmod.AddCatch({
    friendly = "Элитный трофей Альянса",
    rarity   = "epic",
    type     = "prop_physics",
    models   = {
        "models/items/combine_rifle_ammo01.mdl",
        "models/combine_scanner.mdl",
    },
    size     = 14,
    rareness = 9500,
    yank     = 520,
    mindepth = 150,
    maxdepth = 20000,
    expgain  = 220,
    levelrequired = 7,
    remove_on_release = false,
    value    = 390,
    bait     = { "models/items/combine_rifle_ammo01.mdl", "models/items/battery.mdl" },
})

