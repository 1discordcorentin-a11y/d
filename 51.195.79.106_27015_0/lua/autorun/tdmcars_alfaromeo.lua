-- oink.industries
-- lua source: lua/autorun/tdmcars_alfaromeo.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "TDM Cars"

local V = {
			Name = "Alfa Romeo GTV6", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Alfa Romeo GTV6 by TheDanishMaster",
				Model = "models/tdmcars/alf_gtv6_86.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/alf_gtv6_86.txt"
							}
			}
list.Set("Vehicles", "alf_gtv6_86tdm", V)

local V = {
			Name = "Alfa Romeo Giulietta", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Alfa Romeo Giulietta by TheDanishMaster",
				Model = "models/tdmcars/alfa_giulietta.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/alfa_giulietta.txt"
							}
			}
list.Set("Vehicles", "alfa_giuliettatdm", V)

local V = {
			Name = "Alfa Romeo 33 Stradale", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Alfa Romeo 33 Stradale by TheDanishMaster",
				Model = "models/tdmcars/alfa_stradale.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/alfa_stradale.txt"
							}
			}
list.Set("Vehicles", "alfa_stradaletdm", V)


