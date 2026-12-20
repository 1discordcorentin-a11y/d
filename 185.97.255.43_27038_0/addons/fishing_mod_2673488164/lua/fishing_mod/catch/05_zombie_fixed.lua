-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/catch/05_zombie_fixed.lua
-- 100% исправленная модель зомби для Linux (lowercase пути HL2 — БЕЗ ERROR!)
fishingmod.AddCatch({
    friendly = "Утопленный зомби",
    rarity   = "uncommon",
    type     = "prop_ragdoll",
    models   = {
        "models/zombie/classic.mdl",
        "models/zombie/fast.mdl",
        "models/zombie/poison.mdl",
    },
    size     = 14,
    rareness = 3400,
    yank     = 320,
    mindepth = 100,
    maxdepth = 20000,
    expgain  = 60,
    levelrequired = 2,
    remove_on_release = false,
    value    = 90,
    bait     = { "models/gibs/hgibs.mdl", "models/weapons/w_bugbait.mdl" },
})

