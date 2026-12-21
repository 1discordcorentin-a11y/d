-- oink.industries
-- lua source: lua/autorun/tdmcars_saleen.lua
local PrVeh = "prop_vehicle_jeep"
local Cat = "TDM Cars"

local V = {
			Name = "Saleen S281", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Saleen S281 2000 by TheDanishMaster",
				Model = "models/tdmcars/sal_s281_00.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/sal_s281_00.txt"
							}
			}
list.Set("Vehicles", "sal_s281_00tdm", V)

local V = {
			Name = "Saleen S281E", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Saleen S281E 2006 by TheDanishMaster",
				Model = "models/tdmcars/sal_s281_06.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/sal_s281e_06.txt"
							}
			}
list.Set("Vehicles", "sal_s281e_06tdm", V)

local V = {
			Name = "Saleen S331", 
			Class = PrVeh,
			Category = Cat,
			Author = "TheDanishMaster, Turn 10",
			Information = "A drivable Saleen S331 Supercab by TheDanishMaster",
				Model = "models/tdmcars/sal_s331_supercab.mdl",
							KeyValues = {
							vehiclescript	=	"scripts/vehicles/TDMCars/sal_s331_supercab.txt"
							}
			}
list.Set("Vehicles", "sal_s331_supercabtdm", V)

