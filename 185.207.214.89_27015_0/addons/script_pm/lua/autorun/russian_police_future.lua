-- oink.industries
-- lua source: addons/script_pm/lua/autorun/russian_police_future.lua
player_manager.AddValidModel( "RUS Police Future", "models/kerry/player/police_ru_future.mdl" )
list.Set( "PlayerOptionsModel", "RUS Police Future", "models/kerry/player/police_ru_future.mdl" )

local Category = "Police NPCs"
local NPC = { 	Name = "RUS Police Future", 
				Class = "npc_combine_s",
				Model = "models/kerry/npc/police_ru_future_npc.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
                                Category = Category    }
list.Set( "NPC", "police_ru_future", NPC )


