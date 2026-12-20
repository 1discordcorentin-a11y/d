-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_door_groups.lua
/*---------------------------------------------------------------------------
/*---------------------------------------------------------------------------
Door groups
---------------------------------------------------------------------------
The server owner can set certain doors as owned by a group of people, identified by their jobs.


HOW TO MAKE A DOOR GROUP:
AddDoorGroup("NAME OF THE GROUP HERE, you will see this when looking at a door", Team1, Team2, team3, team4, etc.)
---------------------------------------------------------------------------*/


AddDoorGroup("Cops and Mayor only", TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR, TEAM_SWAT, TEAM_SWATS, TEAM_SWATC, TEAM_SWATM)
AddDoorGroup("Government Pharmacy", TEAM_PHARMACIST, TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR, TEAM_SWAT, TEAM_SWATM, TEAM_SS, TEAM_VANGUARD)
AddDoorGroup("DJ Only", TEAM_DISCO)
AddDoorGroup("Casino", TEAM_CASINO)
AddDoorGroup("Terrorist", TEAM_TERRORIST, TEAM_TERRORISTD, TEAM_TERRORISTL)
