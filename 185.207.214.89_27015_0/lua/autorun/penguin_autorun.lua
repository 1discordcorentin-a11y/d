-- oink.industries
-- lua source: lua/autorun/penguin_autorun.lua
list.Set( "PlayerOptionsModel", "Penguin", "models/Griesmar_WorkShop/SMP/Penguin/Penguin_Player.mdl" )
player_manager.AddValidModel( "Penguin", "models/Griesmar_WorkShop/SMP/Penguin/Penguin_Player.mdl" )
player_manager.AddValidHands( "Penguin", "models/Griesmar_WorkShop/SMP/Penguin/Penguin_Arms.mdl", 0, "00000000" )

local Category = "Griesmar"

local NPC = { 	Name = "Hostile Penguin",
				Class = "npc_combine_s",
				Model = "models/Griesmar_WorkShop/SMP/Penguin/Penguin_NPC.mdl",
				Health = "100",
				Squadname = "PLAGUE",
				Numgrenades = "4",
                                Category = Category    }

list.Set( "NPC", "Hostile_Griesmar_Penguin", NPC )

local NPC = { 	Name = "Friendly Penguin",
				Class = "npc_citizen",
				Model = "models/Griesmar_WorkShop/SMP/Penguin/Penguin_NPC.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
                                Category = Category    }

list.Set( "NPC", "Friendly_Griesmar_Penguin", NPC )
