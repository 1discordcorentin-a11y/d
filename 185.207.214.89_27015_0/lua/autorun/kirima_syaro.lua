-- oink.industries
-- lua source: lua/autorun/kirima_syaro.lua
player_manager.AddValidModel( "Kirima Syaro", "models/mowgli/Miracle_Girls_Festival/Kirima_Syaro/Kirima_Syaro_player.mdl" );
player_manager.AddValidHands( "Kirima Syaro", "models/mowgli/Miracle_Girls_Festival/Kirima_Syaro/Kirima_Syaro_arms.mdl", 0, "00000000" )

local Category = "Miracle Girls Festival"

local NPC = { 	Name = "Kirima Syaro - Friendly", 
				Class = "npc_citizen",
				Model = "models/mowgli/Miracle_Girls_Festival/Kirima_Syaro/Kirima_Syaro_npc_f.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
				Category = Category	}

list.Set( "NPC", "Kirima_f", NPC )

local Category = "Miracle Girls Festival"

local NPC = { 	Name = "Kirima Syaro - Hostile", 
				Class = "npc_combine_s",
				Model = "models/mowgli/Miracle_Girls_Festival/Kirima_Syaro/Kirima_Syaro_npc_h.mdl",
				Squadname = "Enemies",
				Numgrenades = "3",
				Health = "100",
				Category = Category	}

list.Set( "NPC", "Kirima_h", NPC )
