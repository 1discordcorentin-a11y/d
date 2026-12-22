-- oink.industries
-- lua source: addons/script_pm/lua/autorun/robber.lua
player_manager.AddValidModel( "Robber",                     "models/player/Spike/Robber.mdl" )
list.Set( "PlayerOptionsModel",  "Robber",                     "models/player/Spike/Robber.mdl" ) 
player_manager.AddValidHands( "Robber", "models/player/Spike/RobberArms.mdl", 0, "00000000" )
--Add NPC
local Category = "Spike's NPCs"

local NPC = { 	Name = "Robber", 
				Class = "npc_citizen",
				Model = "models/player/Spike/Robber.mdl",
				Health = "250",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "RobberAlly", NPC )

local Category = "Spike's NPCs"

local NPC = { 	Name = "Robber", 
				Class = "npc_combine_s",
				Model = "models/player/Spike/Robber.mdl",
				Health = "250",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "RobberHostile", NPC )
