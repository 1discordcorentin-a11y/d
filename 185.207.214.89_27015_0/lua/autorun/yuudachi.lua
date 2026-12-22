-- oink.industries
-- lua source: lua/autorun/yuudachi.lua
player_manager.AddValidModel( "yuudachi", "models/daniao/yuudachi/yuudachi_player.mdl" );
player_manager.AddValidHands( "yuudachi", "models/daniao/yuudachi/yuudachi_arms.mdl", 0, "00000000" )

local Category = "Yuudachi Abyss Front"

local NPC = { 	Name = "yuudachi - Friendly", 
				Class = "npc_citizen",
				Model = "models/daniao/yuudachi/yuudachi_player.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
				Weapons = { "weapons_smg1" },
				Category = Category	}

list.Set( "NPC", "yuudachi_friendly", NPC )

local Category = "Yuudachi Abyss Front"

local NPC = { 	Name = "yuudachi - Hostile", 
				Class = "npc_combine_s",
				Model = "models/daniao/yuudachi/yuudachi_player.mdl",
				Squadname = "yuudachi",
				Numgrenades = "3",
				Health = "100",
				Category = Category	}

list.Set( "NPC", "yuudachi_hostile", NPC )
