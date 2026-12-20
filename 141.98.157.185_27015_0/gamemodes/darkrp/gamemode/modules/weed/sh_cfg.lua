-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/weed/sh_cfg.lua
Weed = Weed or {}
Cloud.Weed = Weed

Weed.StardawgOuncePrice = 22000 -- MIN PRICE
DarkRP.AddNotifyType("Weed", Color(51, 221, 51))
Prices.Register("weed", 22000, 32000, 10, 300)

local extended = {x1 = 409.391266, y1 = 8254.112305, x2 = 2336.420898, y2 = 8388.039063, z1=-250, z2=310}
local farm = {x1 = 5600, y1 = -362.783142, x2 = 6166.537109, y2 = 525.620422, z1=-250, z2=310}
local industrial = {x1 = -5094.030762, y1 = 1628.103882, x2 = -4788.031250, y2 = 2597.968750, z1=-250, z2=310}
local residential = {x1 = -4602.940918, y1 = -4614.000488, x2 = -3721.484619, y2 = -4024.231445, z1=-250, z2=310}
local sewers = {x1 = 762.660217, y1 = 3864.031250, x2 = 1116.001587, y2 = 4235.361816, z1=-500, z2=-250}
local suburban = {x1 = -3923.856445, y1 = -9050.676758, x2 = -3564.378906, y2 = -8738.786133, z1=-250, z2=310}
local underground_garage = {x1 = -5087.545410, y1 = -1839.668945, x2 = -4830.237793, y2 = -1108.761963, z1=-500, z2=-300}

local gazza_zones = {extended, farm, industrial, residential, sewers, suburban, underground_garage}

local function AddGazzaZones()
	for _, zone in ipairs(gazza_zones) do
		Cloud.Zone.AddNoPropZone(zone)
	end
end

if Cloud && Cloud.Zone then
	AddGazzaZones()
else
	hook.Add("Zones.Load", "Gazza.Zones", AddGazzaZones)
end
