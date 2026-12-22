-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/core/core_sh.lua
local radialMenu = vg.addons.radialMenu

function radialMenu.getMaxDistance()
    return radialMenu.playerDistance * radialMenu.playerDistanceMultiplier
end

function radialMenu.getDistance(ply, target)
    return ply:GetPos():Distance(target:GetPos())
end

function radialMenu.canUse(ply, target, distance)
    if not IsValid(ply) or not IsValid(target) then return false end
    if not target:IsPlayer() or target == ply then return false end

    local maxDistance = radialMenu.getMaxDistance()
    if distance and distance > maxDistance then return false end

    return radialMenu.getDistance(ply, target) <= maxDistance
end

