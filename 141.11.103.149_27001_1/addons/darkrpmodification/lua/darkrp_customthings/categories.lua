-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua
DarkRP.createCategory{
    name = "Civil",
    categorises = "jobs",
    startExpanded = true,
    color = Color(100, 170, 220),
    canSee = function(ply) return true end,
    sortOrder = 1,
}

DarkRP.createCategory{
    name = "Illégal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(180, 65, 65),
    canSee = function(ply) return true end,
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Police",
    categorises = "jobs",
    startExpanded = true,
    color = Color(55, 100, 190),
    canSee = function(ply) return true end,
    sortOrder = 3,
}

DarkRP.createCategory{
    name = "Services",
    categorises = "jobs",
    startExpanded = true,
    color = Color(70, 170, 120),
    canSee = function(ply) return true end,
    sortOrder = 4,
}

DarkRP.createCategory{
    name = "Garbage",
    categorises = "entities",
    startExpanded = true,
    color = Color(70, 70, 70, 255),
    canSee = function(ply) return true end,
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Garbage",
    categorises = "shipments",
    startExpanded = true,
    color = Color(70, 70, 70, 255),
    canSee = function(ply) return true end,
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Garbage",
    categorises = "weapons",
    startExpanded = true,
    color = Color(70, 70, 70, 255),
    canSee = function(ply) return true end,
    sortOrder = 100,
}
