-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/vehicles/sh_load.lua
Cloud.Vehicles = Cloud.Vehicles or {}

Cloud.Vehicles.ToBuy = {
	-- Unlocked with gang prestige token (Gangs.Config.PrestigeShop.gokart); not wallet-purchasable.
	-- spawnClass must match list.Get("Vehicles") (e.g. cg_gokart); gang color is applied after spawn.
	["sw_gokart"] = {
		prestigeOnly = true,
		name = "Gang Go-Kart",
		order = 2,
		tip = "Gang colour. Hold Shift to boost.",
		model = "models/cg/gokart/gokart.mdl",
		spawnClass = "cg_gokart",
		kart = true,
	},
	["sw_gokart_personal"] = {
		name = "Go-Kart",
		order = 1,
		tip = "Shift to boost. Lock it with your keys.",
		price = 125000000,
		noSell = true,
		model = "models/cg/gokart/gokart.mdl",
		spawnClass = "cg_gokart",
		stockColor = Color(255, 255, 255),
		kart = true,
	},
	["sw_jetski"] = {
		name = "Jet Ski",
		order = 3,
		tip = "Spawns in the water behind Vinny.",
		price = 150000000,
		noSell = true,
		model = "models/inaki/vehicles/kaw_jetski.mdl",
		spawnClass = "vehicle_kaw_jetski",
		stockColor = Color(255, 0, 0),
	},
}

Cloud.Vehicles.ColorPrices = {
	paint = 10000000,
	underglow = 10000000,
}
Cloud.Vehicles.EngineUpgradePrice = 10000000

function Cloud.Vehicles.ToColor(savedColor)
	return Color(savedColor.red, savedColor.green, savedColor.blue)
end

function Cloud.Vehicles.FindEquippedColor(customization, colorType)
	for _, savedColor in ipairs(customization.colors) do
		if savedColor.type == colorType and savedColor.equipped then return savedColor end
	end
end

nw.Register "vehicle"
	:Write(net.WriteBool)
	:Read(net.ReadBool)
    :SetLocalPlayer()

Cloud.IncludeCL("cl_vehicles.lua")
Cloud.IncludeSV("sv_vehicles.lua")
Cloud.IncludeSH("sh_gokart.lua")
Cloud.IncludeCL("cl_gokart.lua")
Cloud.IncludeSV("sv_gokart.lua")
