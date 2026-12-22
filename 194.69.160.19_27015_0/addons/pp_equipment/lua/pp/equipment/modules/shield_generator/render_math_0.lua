-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/render_math.lua
if SERVER then
    AddCSLuaFile()
    return
end

CORAL_MATH = CORAL_MATH or {}
local M = CORAL_MATH

function M.PseudoRand(seed)
    local x = math.sin(seed * 12.9898) * 43758.5453
    return x - math.floor(x)
end

local REPAIR_FLICKER = {
    MIN = 0.45,
    HZ  = 16,
}

local PseudoRand = M.PseudoRand

function M.RepairFlicker(now, seed)
    return REPAIR_FLICKER.MIN + (1 - REPAIR_FLICKER.MIN) * PseudoRand(math.floor(now * REPAIR_FLICKER.HZ) + (seed or 0))
end

function M.TriPerimeterPos(o, u)
    u = u % 1
    if u < 0 then u = u + 1 end
    local d = u * o.P
    if d < o.L1 then
        return LerpVector(d / o.L1, o.v1, o.v2)
    elseif d < o.L1 + o.L2 then
        return LerpVector((d - o.L1) / o.L2, o.v2, o.v3)
    else
        return LerpVector((d - o.L1 - o.L2) / o.L3, o.v3, o.v1)
    end
end

function M.LerpColor(t, c1, c2)
    return Color(Lerp(t, c1.r, c2.r), Lerp(t, c1.g, c2.g), Lerp(t, c1.b, c2.b))
end

