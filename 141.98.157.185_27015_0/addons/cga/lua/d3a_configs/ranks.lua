-- oink.industries
-- lua source: addons/cga/lua/d3a_configs/ranks.lua
local ranks = {
    [12] = {"owner", "*", true},
    [11] = {"manager", "*", true},
    [10] = {"headadmin", "*", true},
    [9] = {"superadmin", "am+s", true},
    [8] = {"admin+", "am+", true},
    [7] = {"nino", "am", true},
    [6] = {"advisor", "am", true},
    [5] = {"admin", "am", true},
    [4] = {"supermod", "am", true},
    [3] = {"mod", "m", true},
    [2] = {"ultimatevip", "", true},
    [1] = {"vip", "", true},
    [0] = {"user", "", true}
}

CGA.Ranks = {
    ByID = {},
    ByName = {}
}

local function FormatFlags(flags)
    local flagsTbl = {}
    for i = 1, #flags do
        flagsTbl[flags[i]] = true
    end
    return flagsTbl
end

for weight, v in pairs(ranks) do
    local name, flags, global = unpack(v)
    local rank = {name = name, weight = weight, flags = FormatFlags(flags), global = global}
    CGA.Ranks.ByID[weight] = rank
    CGA.Ranks.ByName[name] = rank

    if SERVER then
        D3A.Ranks.Register(name, weight, flags, global)
    end
end

function CGA.GetRankFlags(id)
    return CGA.Ranks.ByID[id].flags
end

function CGA.GetRankName(id)
    return CGA.Ranks.ByID[id].name
end
