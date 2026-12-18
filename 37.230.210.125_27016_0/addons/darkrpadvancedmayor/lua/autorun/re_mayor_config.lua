-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/re_mayor_config.lua
-- General Config
ADVMayor.RE_Config.VehicleExplodeChance = math.random( 1, 6 ) -- Chance for EACH VEHICLE spawned on the map to explode when the timers goes off. This is for the 'event_badoil' event.  
ADVMayor.RE_Config.CityOutOfFuelTimer = 180 -- Delay before vehicles can buy fuel from gas pumps (ONLY VCMOD) after a failed event. This is for the 'event_fuelproblems' event.


ADVMayor.RE_Config.SyriaDecideWarSeconds = 120 -- Amount of seconds after the mayor answers the question before the war result is decided. It's a 50/50 chance to win.
ADVMayor.RE_Config.SyriaMoneyProfit = 2500 -- Amount of money to give to the mayor if he wins the war in Syria.
ADVMayor.RE_Config.SyriaWeaponToGive = { -- List of weapons they can receive from the event if won.
	"weapon_ak472",
	"weapon_deagle2",
	"weapon_fiveseven2",
	"weapon_glock2",
	"weapon_m42",
	"weapon_mac102",
	"weapon_mp52",
	"weapon_p2282",
	"weapon_pumpshotgun2" -- THE LAST LINE SHOULD NOT HAVE A COMMA AT THE END. BE AWARE OF THIS WHEN EDITING THIS!
}
