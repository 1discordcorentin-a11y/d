-- oink.industries
-- lua source: lua/autorun/tokyog.lua
player_manager.AddValidModel( "Captain America", "models/hopwire/tokyoghoul/KanekiTorturePM.mdl" );

local Category = "Tokyo Ghoul"

local NPC = { 	Name = "Ken Kaneki", 
				Class = "npc_citizen",
				Model = "models/hopwire/tokyoghoul/KanekiTortureNPC.mdl",
				Health = "40",
				KeyValues = { citizentype = 4 },
				Weapons = { "weapon_ar2", "weapon_smg1", "weapon_shotgun", "weapon_pistol" },
                                Category = Category    }

list.Set( "NPC", "npc_kaneki_npc", NPC )
