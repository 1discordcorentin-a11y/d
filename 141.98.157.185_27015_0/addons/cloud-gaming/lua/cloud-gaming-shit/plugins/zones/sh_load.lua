-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/zones/sh_load.lua
Cloud.Zone = Cloud.Zone or {}

local spawnStripMain = {x1 = -224.33578491211, x2 = 1655.4288330078, y1 = -1406.9637451172, y2 = -560.26635742188, z1 = -250, z2=576.03125}
local spawnStripSecondary = {x1 = -201, x2 = 397, y1 = -4700, y2 = -1156, z1 = -250, z2=500}
local casino = {x1 = 410, x2 = 1306, y1 = -3163, y2 = -1529, z1 = -250, z2=500}
local spawnBlock = {x1 = 650, x2 = 1350, y1 = -600, y2 = -350, z1 = -250, z2=500}
local alley1, alley2 = {x1 = -600, x2 = -200, y1 = -2425, y2 = -1778, z1 = -250, z2=500}, {x1 = -1150, x2 = -403, y1 = -2425, y2 = -2310, z1 = -250, z2=500}
local skybox = {x1 = -15254, x2 = -7115, y1 = -15027, y2 = -9236, z1 = -700, z2=2000}
local npcHall = {x1 = 1340, x2 = 1888, y1 = -1470, y2 = -1166, z1 = -250, z2 = 60}

Cloud.Zone.NoPropAreas = {
	spawnStripMain,
    spawnStripSecondary,
    spawnBlock,
	casino,
	alley1,
    alley2,
	npcHall,
	skybox
}

function Cloud.Zone.Create(vec1, vec2)
	local x1, x2
	if vec1.x < vec2.x then
		x1 = vec1.x
		x2 = vec2.x
	else
		x1 = vec2.x
		x2 = vec1.x
	end

	local y1, y2
	if vec1.y < vec2.y then
		y1 = vec1.y
		y2 = vec2.y
	else
		y1 = vec2.y
		y2 = vec1.y
	end

	local z1, z2
	if vec1.z < vec2.z then
		z1 = vec1.z
		z2 = vec2.z
	else
		z1 = vec2.z
		z2 = vec1.z
	end
	return {x1=x1,x2=x2,y1=y1,y2=y2,z1=z1,z2=z2}
end

if SERVER then
	local pos1, pos2
	Dev.Command("zone", function(ply)
		if !pos1 then
			pos1 = ply:GetPos()
		else
			pos2 = ply:GetPos()
			PrintTable(Cloud.Zone.Create(pos1, pos2))
			pos1, pos2 = nil, nil
		end
	end)
end

function Cloud.Zone.AddNoPropZone(zone)
	table.insert(Cloud.Zone.NoPropAreas, zone)
end

local spawnStripMain2 = {x1 = -220, x2 = 1350, y1 = -2100, y2 = -600, z1 = -250, z2=500}
local spawnStripSecondary2 = {x1 = -220, x2 = 397, y1 = -2100, y2 = -1125, z1 = -250, z2=500}

Cloud.Zone.SafeAreas = {
    spawnBlock,
    spawnStripMain2,
    casino,
    npcHall,
    //spawnStripSecondary2
}

Cloud.Zone.SpawnAreas = {spawnBlock, spawnStripMain2}

local function IsInZone(pos, zone)
    if zone[1] then
        for _, box in ipairs(zone) do
            if IsInZone(pos, box) then return true end
        end
        return false
    end
    return pos.z > zone.z1 && pos.z < zone.z2 && pos.x > zone.x1 && pos.x < zone.x2 && pos.y > zone.y1 && pos.y < zone.y2
end
Cloud.Zone.IsIn = IsInZone

local function PosInZones(pos, zones)
    for _, zone in pairs(zones) do
        if IsInZone(pos, zone) then
            return true
        end
    end
    return false
end

local function IsInZones(ent, zones)
    local currentPos = ent:GetPos()
	return PosInZones(currentPos, zones)
end

function Cloud.Zone.InNoPropZone(ent)
    return IsInZones(ent, Cloud.Zone.NoPropAreas)
end

function Cloud.Zone.BannedPosition(pos)
    return PosInZones(pos, Cloud.Zone.NoPropAreas)
end

function Cloud.Zone.IsProtected(ply)
    if ply.LeftSafeZone then return false end
    return IsInZones(ply, Cloud.Zone.SafeAreas)
end

function Cloud.Zone.PositionInSafeAreas(pos)
	return PosInZones(pos, Cloud.Zone.SafeAreas)
end

function Cloud.Zone.InMapArea(ply, area)
    return IsInZone(ply:GetPos(), Cloud.Zone.MapAreas[area])
end

Cloud.IncludeSH("sh_map.lua")
Cloud.IncludeSV("sv_zones.lua")
Cloud.IncludeSV("sv_entity_explosion.lua")
Cloud.IncludeSV("sv_circle.lua")
Cloud.IncludeSV("sv_boost.lua")
Cloud.IncludeCL("cl_zones.lua")

hook.Run("Zones.Load")
