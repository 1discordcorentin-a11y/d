-- oink.industries
-- lua source: lua/autorun/dclegends_supergirl_pm.lua
player_manager.AddValidModel( "DC Legends Supergirl", "models/DCLegends/Supergirl.mdl" )
player_manager.AddValidHands( "DC Legends Supergirl", "models/DCLegends/Supergirl_Arms.mdl", 0, "0" )

local Category = "DC Legends"
local NPC = {    Name = "Supergirl", 
                Class = "npc_citizen", 
                Model = "models/DCLegends/Supergirl.mdl",                 
Health = "250",                 KeyValues = { citizentype = 4 },                 
Category = Category }  list.Set( "NPC", "DCLegends_Supergirl_NPC", NPC ) 

