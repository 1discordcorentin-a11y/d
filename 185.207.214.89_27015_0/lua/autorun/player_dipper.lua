-- oink.industries
-- lua source: lua/autorun/player_dipper.lua
/*
	Addon by Nya!
*/

player_manager.AddValidModel( "dipper", "models/Nya/dipper.mdl"	)
list.Set( "PlayerOptionsModel",	"dipper", "models/Nya/dipper.mdl" )


local NPC = {
	Name = "Dipper",
	Class = "npc_citizen",
	Category = "Gravity Falls",
	Model = "models/Nya/dipper.mdl",
	KeyValues = { citizentype = CT_UNIQUE }
}
list.Set( "NPC", "npc_dipper_citizen", NPC )

/*local NPC = {
	Name = "Dipper malvado",
	Class = "npc_combine_s",
	Category = "Gravity Falls",
	Model = "models/Nya/dipper.mdl",
	KeyValues = {}
}
list.Set( "NPC", "npc_dipper_combine", NPC )*/

