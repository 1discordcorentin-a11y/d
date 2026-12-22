-- oink.industries
-- lua source: lua/autorun/kaesar_saticiaasuna.lua
player_manager.AddValidModel( "Saticia Asuna", "models/kaesar/saticia_asuna/saticia_asuna.mdl" );
player_manager.AddValidHands( "Saticia Asuna", "models/kaesar/saticia_asuna/c_arms_saticia_asuna.mdl", 0, "00000000" )

local Category = "Kaesar!"

local NPC = { 	Name = "Saticia Asuna - Friendly", 
				Class = "npc_citizen",
				Model = "models/kaesar/saticia_asuna/saticia_asuna_npc.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
				Category = Category	}

list.Set( "NPC", "npc_saticia_asuna_f", NPC )

local Category = "Kaesar!"

local NPC = { 	Name = "Saticia Asuna - Hostile", 
				Class = "npc_combine_s",
				Model = "models/kaesar/saticia_asuna/saticia_asuna_npc.mdl",
				Squadname = "Enemies",
				Numgrenades = "3",
				Health = "100",
				Category = Category	}

list.Set( "NPC", "npc_saticia_asuna_h", NPC )
