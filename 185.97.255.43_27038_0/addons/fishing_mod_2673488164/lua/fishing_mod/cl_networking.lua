-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/cl_networking.lua
-- ============================================================================
-- IRONCLAD FISHING MOD V2.0 — CLIENT NET RECEIVERS (ZERO TICK SPAM!)
-- ============================================================================
fishingmod.InfoTable = fishingmod.InfoTable or {}
fishingmod.InfoTable.Catch = fishingmod.InfoTable.Catch or {}
fishingmod.InfoTable.Bait = fishingmod.InfoTable.Bait or {}
fishingmod.GoldenBiteActive = false

local function FriedToFriendly(num)
    local n = tonumber(num) or 0
    if n <= 0 then return "Свежий"
    elseif n < 200 then return "Слегка подогрет"
    elseif n <= 750 then return "Идеально прожарен (+30%)"
    else return "Подгорел" end
end

net.Receive("FM_Notify", function()
    local msg = net.ReadString()
    local col = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
    chat.AddText(Color(0, 210, 255), "[РЫБАЛКА] ", col, msg)
end)

net.Receive("FM_PlayerSync", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local exp     = net.ReadUInt(32)
    local catches = net.ReadUInt(32)
    local money   = net.ReadUInt(32)
    local length  = net.ReadUInt(8)
    local rspeed  = net.ReadUInt(8)
    local slen    = net.ReadUInt(16)
    local force   = net.ReadUInt(16)
    local combo   = net.ReadUInt(8)
    local golden  = net.ReadBool()
    local spawned = net.ReadBool()

    fishingmod.GoldenBiteActive = golden
    ply.fishingmod = ply.fishingmod or {}
    local oldLvl = ply.fishingmod.level or fishingmod.ExpToLevel(exp)
    local newLvl = fishingmod.ExpToLevel(exp)

    ply.fishingmod.exp           = exp
    ply.fishingmod.catches       = catches
    ply.fishingmod.money         = money
    ply.fishingmod.length        = length
    ply.fishingmod.reel_speed    = rspeed
    ply.fishingmod.string_length = slen
    ply.fishingmod.force         = force
    ply.fishingmod.combo         = combo
    ply.fishingmod.level         = newLvl
    ply.fishingmod.percent       = fishingmod.PercentToNextLevel(exp)
    ply.fishingmod.expleft       = fishingmod.ExpLeft(exp)

    if newLvl > oldLvl and not spawned then
        surface.PlaySound("ambient/levels/canals/windchime2.wav")
    end
end)

net.Receive("FM_CatchInfo", function()
    local idx      = net.ReadUInt(16)
    local friendly = net.ReadString()
    local rarity   = net.ReadString()
    local owner    = net.ReadString()
    local fried    = net.ReadUInt(16)
    local value    = net.ReadUInt(32)

    local rInfo = (fishingmod.Rarities and fishingmod.Rarities[rarity]) or { name = "Обычный", col = Color(200, 210, 230) }
    fishingmod.InfoTable.Catch[idx] = {
        friendly = friendly,
        rarity   = rInfo.name,
        col      = rInfo.col,
        owner    = owner,
        cooked   = FriedToFriendly(fried),
        value    = value,
    }
end)

net.Receive("FM_BaitInfo", function()
    local idx      = net.ReadUInt(16)
    local friendly = net.ReadString()
    local owner    = net.ReadString()
    fishingmod.InfoTable.Bait[idx] = {
        friendly = friendly,
        owner    = owner,
    }
end)

-- Лёгкая очистка кэша раз в 5 секунд вместо каждого тика!
timer.Create("Fishingmod_CleanInfoCache", 5, 0, function()
    for k, _ in pairs(fishingmod.InfoTable.Catch) do
        if not IsValid(Entity(k)) then fishingmod.InfoTable.Catch[k] = nil end
    end
    for k, _ in pairs(fishingmod.InfoTable.Bait) do
        if not IsValid(Entity(k)) then fishingmod.InfoTable.Bait[k] = nil end
    end
end)

