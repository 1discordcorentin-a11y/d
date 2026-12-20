-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/02_supply_med.lua
fishingmod.AddCatch({
    friendly = "Аптечка из глубин",
    rarity   = "common",
    type     = "item_healthkit",
    models   = { "models/items/healthkit.mdl" },
    size     = 8,
    rareness = 1600,
    yank     = 110,
    mindepth = 50,
    maxdepth = 20000,
    expgain  = 22,
    levelrequired = 0,
    remove_on_release = false,
    value    = 35,
    bait     = "none",
})

