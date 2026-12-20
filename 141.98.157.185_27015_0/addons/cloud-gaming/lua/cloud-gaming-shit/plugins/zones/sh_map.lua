-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/zones/sh_map.lua
local resi = {x1 = -4689, y1 = -8091.961914, x2 = 1043.267700, y2 = -4252.555176, z1 = -250, z2=500}
local industi = {x1 = -6928.829102, y1 = 425.958618, x2 = -2494.544189, y2 = 7247.366211, z1 = -250, z2=500}
local oaky = {x1 = -1092, y1 = 4460, x2 = 3557, y2 = 8375, z1 = -250, z2=500}
local hobo = {x1 = 1728, x2 = 4942, y1 = 2477, y2 = 4426, z1 = -250, z2=500}
local farm = {x1 = 4105, x2= 7232, y1=381, y2= 2500, z1=-240, z2=500}
local meth = {x1=2000, x2=4050, y1=180, y2=2010, z1=-240, z2=500}
local beach_sand = {x1=8000, x2=15900, y1=-12380, y2=-615, z1=-1000, z2=500}
local beach = {x1=2069, x2=7763, y1=-7385, y2=-659, z1=-1000, z2=500}
local casino = {x1 = 410, x2 = 1306, y1 = -3163, y2 = -1529, z1 = -250, z2=500}
local fountain = {x1 = -4529, x2 = -1047, y1 = -2831, y2 = -120, z1 = -250, z2=700}
local bank = {
    {x1 = -3954.96875, x2 = -3020.0183105469, y1 = -2457.5578613281, y2 = -486.03125, z1 = -510, z2 = -334.24523925781},
    {x1 = -3729.990234375, x2 = -3001.7170410156, y1 = -2431.3625488281, y2 = -1325.6585693359, z1 = -190, z2 = 62.540405273438},
}
local shipwreck = {x1 = 6370.018555, y1 = -7093.827637, z1 = -396.020172, x2 = 7942.357422, y2 = -6000.816895, z2 = 43.503384}
local sewers = {x1 = -1520, x2 = 1120, y1 = 480, y2 = 4240, z1 = -1050, z2 = -250}
local police_dept = {x1 = -1048, x2 = -2509, y1 = -119, y2 = 1125, z1 = -250, z2 = 700}
local suburban = {x1 = -4648.740723, y1 = -10872.970703, x2 = 4035.896973, y2 = -8629.770508, z1 = -250, z2 = 500}
local underground_garage = {x1 = -6002.963867, y1 = -3054.564453, x2 = -3840.498291, y2 = 116.045807, z1 = -600, z2 = -300}

local maps = {
    [Cloud.MapName] = {
        ["residential"] =  resi,
        ["industrial"] = industi,
        ["oaky land"] = oaky,
        ["hoboville"] = hobo,
        ["farm"] = farm,
        ["beach"] = beach,
        ["casino"] = casino,
        ["sand island"] = beach_sand,
        ["fountain"] = fountain,
        ["bank"] = bank,
		["meth buyer"] = meth,
		["ship wreck"] = shipwreck,
        ["sewers"] = sewers,
        ["police department"] = police_dept,
        ["suburban"] = suburban,
        ["underground garage"] = underground_garage,
    }
}
Cloud.Zone.MapAreas = maps[game.GetMap()]

local format = {}
Cloud.Zone.MapIndex = {}
for k, v in pairs(maps[game.GetMap()]) do
    table.insert(format, v)
    Cloud.Zone.MapIndex[v.x1 or v[1].x1] = k
end
Cloud.Zone.Map = format 

function Cloud.Zone.Find(ply)
    for k, v in pairs(Cloud.Zone.MapAreas) do
        if Cloud.Zone.IsIn(ply:GetPos(), v) then
            return k
        end
    end
    return "unknown"
end

function Cloud.Zone.FindFromPos(pos)
    for k, v in pairs(Cloud.Zone.MapAreas) do
        if Cloud.Zone.IsIn(pos, v) then
            return k
        end
    end
end
