-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/deliveries/sh_cfg.lua
Cloud.Delivery = Cloud.Delivery or {}
-- 0 = no minimum headcount to use deliveries. Set to 20 to restore the old gate.
Cloud.Delivery.MinPlayersOnline = 0

Cloud.Delivery.Items = {
	["ket"] = 6000,
	["heroin"] = 8000,
	["crack"] = 4000,
	["coke"] = 9000,
}

Cloud.Delivery.Drops = {
	["crack"] = 1,
	["ket"] = 2,
	["heroin"] = 3,
	["coke"] = 4,
}

Cloud.Delivery.Cooldown = 60
Cloud.Delivery.LegBaseTime = 45
Cloud.Delivery.LegUnitsPerSecond = 60
Cloud.Delivery.MinHop = 4000
Cloud.Delivery.RouteChoices = 3
Cloud.Delivery.StartSpeed = 150
Cloud.Delivery.SpeedPerDrop = 30

Cloud.Delivery.Chutes = {
	[Cloud.MapName] = {
		{pos = Vector(-296, 8288, -84), ang = Angle(0, 0, 0), where = "in Oaky Land"},
		{pos = Vector(3168, 5888, -196), ang = Angle(0, 90, 0), where = "in Oaky Land"},
		{pos = Vector(-5184, 3768, -196), ang = Angle(0, 90, 0), where = "in Industrial"},
		{pos = Vector(544, 1850, -196), ang = Angle(0, 90, 0), where = "north of spawn"},
		{pos = Vector(1280, -6576, -196), ang = Angle(0, 0, 0), where = "near Residential"},
		{pos = Vector(-4064, 3768, -196), ang = Angle(0, 90, 0), where = "in Industrial"},
		{pos = Vector(1888, 7048, -196), ang = Angle(0, 90, 0), where = "in Oaky Land"},
		{pos = Vector(672, 7048, -196), ang = Angle(0, 90, 0), where = "in Oaky Land"},
		{pos = Vector(-1952, -10031, -196), ang = Angle(0, 90, 0), where = "in Suburban"},
	},
}

function Cloud.Delivery.DropPay(stake, drop, drops)
	return math.Round(stake * 2 * drop / drops)
end

function Cloud.Delivery.RunPay(stake, drops)
	local total = 0
	for drop = 1, drops do
		total = total + Cloud.Delivery.DropPay(stake, drop, drops)
	end
	return total
end

Cloud.IncludeSV("sv_deliveries.lua")
Cloud.IncludeCL("cl_deliveries.lua")
