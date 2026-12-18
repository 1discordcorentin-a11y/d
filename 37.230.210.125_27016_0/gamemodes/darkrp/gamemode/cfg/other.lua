-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/other.lua
gmrp = {}

gmrp.npcauctionnpc = {			
	["pos"] = Vector(1623.968750, -240.996521, -67-64),
	["ang"] = Angle(0, -180, 0),
	["Name"]= "Аукцион",	
}
gmrp.npcbusinessconf = {
	["maxprice"] = 1000000
}
gmrp.npcbusiness = {	
	rp_danktown_gmrp = {
		[1] = {	
			["max"] = 15,
			["pos"] = Vector(914, 907, -129-64),
			["ang"] = Angle(0, 180, 0),
			["Name"]= "Игорь",
		},	
		[2] = {	
			["max"] = 17,
			["pos"] = Vector(-1040, -1190, -129-64),
			["ang"] = Angle(0, -180, 0),
			["Name"]= "Денис",
		},	
		[3] = {	
			["max"] = 15,
			["pos"] = Vector(1667, -1118, -99-64),
			["ang"] = Angle(0, 180, 0),
			["Name"]= "Николай",
		},	
		[4] = {	
			["max"] = 30,
			["pos"] = Vector(-621, -3569, -131-64),
			["ang"] = Angle(0, 0, 0),
			["Name"]= "Леонид",
		},
		[5] = {	
			["max"] = 20,
			["pos"] = Vector(3183, 400, -125.-64),
			["ang"] = Angle(0, -180, 0),
			["Name"]= "Ахмед",
		},		
	},
	rp_bangclaw = {

		[1] = {	
			["max"] = 15,
			["pos"] = Vector(413, -2526, 136-64),
			["ang"] = Angle(0, -51, 0),
			["Name"]= "Игорь",
		},	
		[2] = {	
			["max"] = 17,
			["pos"] = Vector(-1287, -1438, 136-64),
			["ang"] = Angle(0, 0, 0),
			["Name"]= "Денис",
		},	
		[3] = {	
			["max"] = 15,
			["pos"] = Vector(720, 1519, 136-64),
			["ang"] = Angle(0, -51, 0),
			["Name"]= "Николай",
		},	
		[4] = {	
			["max"] = 30,
			["pos"] = Vector(4624, -3135, 136-64),
			["ang"] = Angle(0, 48, 0),
			["Name"]= "Леонид",
		},
		[5] = {	
			["max"] = 20,
			["pos"] = Vector(5847, 160, -111-64),
			["ang"] = Angle(0, -180, 0),
			["Name"]= "Ахмед",
		},	


	}
}

gmrp.SaleDonate = 1

local SaleDays = {
	["01/05/2019"] = 0.8,
	["02/05/2019"] = 0.8,
	["03/05/2019"] = 0.8,
	["04/05/2019"] = 0.8,
	["05/05/2019"] = 0.8,
}


local TimeString = os.date( "%d/%m/%Y" , os.time() )
if SaleDays[TimeString] then 
	gmrp.SaleDonate = SaleDays[TimeString]
end 

gmrp.bostidl = {
    ["STEAM_0:1:441380711"] = true,
    ["STEAM_0:0:441544557"] = true,
    ["STEAM_0:1:441394812"] = true,
    ["STEAM_0:0:441432852"] = true,
    ["STEAM_0:1:441319566"] = true,
    ["STEAM_0:0:441304169"] = true,
    ["STEAM_0:1:441433790"] = true,
    ["STEAM_0:0:441323994"] = true,
    ["STEAM_0:0:441362244"] = true,
    ["STEAM_0:0:441335656"] = true,
    ["STEAM_0:0:441433786"] = true,
    ["STEAM_0:0:441362951"] = true,
    ["STEAM_0:1:441313456"] = true,
    ["STEAM_0:1:441417121"] = true,
    ["STEAM_0:1:441295775"] = true,
    ["STEAM_0:1:441418473"] = true,
    ["STEAM_0:0:441442705"] = true,
    ["STEAM_0:1:441339658"] = true,
    ["STEAM_0:1:441410012"] = true,
    ["STEAM_0:1:441403175"] = true,
    ["STEAM_0:1:441433199"] = true,
    ["STEAM_0:1:519165583"] = true,
    ["STEAM_0:0:519197255"] = true,
    ["STEAM_0:0:519168412"] = true,
    ["STEAM_0:1:519126600"] = true,
    ["STEAM_0:1:441230421"] = true,
    ["STEAM_0:1:441365172"] = true,
}
