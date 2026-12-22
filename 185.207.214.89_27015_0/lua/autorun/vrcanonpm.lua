-- oink.industries
-- lua source: lua/autorun/vrcanonpm.lua
--Add player model
player_manager.AddValidModel( "Anon", "models/darcinda/anon/anon.mdl" )

--Add Category
local Category = "VRChat"

--Friendly NPC
local NPC = 
{
    Name = "Anon - Friendly",
    Class = "npc_citizen",
	Model = "models/darcinda/anon/anon.mdl",
	Health = "250",
	KeyValues = { citizentype = 4 },
	Category = Category
}
list.Set( "NPC", "Anon_npc_friendly", NPC )

--Hostile
local NPC = 
{
    Name = "Anon - Hostile",
	Class = "npc_combine_s",
	Model = "models/darcinda/anon/anon.mdl",
	Health = "250",
	Category = Category
}
list.Set( "NPC", "Anon_npc_hostile", NPC )

