-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_ztm_darkrp.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

TEAM_ZTM_TRASHMAN = DarkRP.createJob("Trashman", {
    color = Color(225, 75, 75, 255),
    model = {"models/player/group03/male_04.mdl"},
    description = [[You clean the city.]],
    permissions = {["Can raid"] = false, ["Can mug"] = false, ["Can kidnap"] = false},
    weapons = {"ztm_trashcollector"},
    command = "ztm_trashman",
    max = 6,
    salary = 25,
    admin = 0,
    vote = false,
    category = "Citizens",
    hasLicense = false
})

                                                                                                                                                                                                                                                                                                                                                                                                                                                        -- 76561197970789370

DarkRP.createCategory{
    name = "Trashman",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 107, 0, 255),
    canSee = function(ply) return true end,
    sortOrder = 104
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

DarkRP.createEntity("Trash Burner", {
    ent = "ztm_trashburner",
    model = "models/zerochain/props_trashman/ztm_trashburner.mdl",
    price = 1000,
    max = 1,
    cmd = "buyztm_trashburner",
    allowed = {TEAM_ZTM_TRASHMAN},
    category = "Trashman"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

DarkRP.createEntity("Trash Recycler", {
    ent = "ztm_recycler",
    model = "models/zerochain/props_trashman/ztm_recycler.mdl",
    price = 1000,
    max = 1,
    cmd = "buyztm_recycler",
    allowed = {TEAM_ZTM_TRASHMAN},
    category = "Trashman"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30dbbc77b6f52097810ad6a55580bc1ff0a4c1b9c12944e727195be9e05e8c37

