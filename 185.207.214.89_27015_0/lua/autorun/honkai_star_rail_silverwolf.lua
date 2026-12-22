-- oink.industries
-- lua source: lua/autorun/honkai_star_rail_silverwolf.lua
player_manager.AddValidModel( "Honkai: Star Rail Silverwolf", "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/Silverwolf.mdl" );
player_manager.AddValidHands( "Honkai: Star Rail Silverwolf", "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/arms/Silverwolf_arms.mdl", 0, "00000000" )

local Category = "R. Star's Models"


local NPC =
{
	Name = "Honkai: Star Rail Silverwolf (Friendly)",
	Class = "npc_citizen",
	Health = "100",
	KeyValues = { citizentype = 4 },
	Model = "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/Silverwolf_npc.mdl",
	Category = Category
}

list.Set( "NPC", "honkai_star_rail_Silverwolf_friendly", NPC )



local NPC =
{
	Name = "Honkai: Star Rail Silverwolf (Enemy)",
	Class = "npc_combine_s",
	Health = "100",
	Numgrenades = "4",
	Model = "models/Silverwolf/honkai_star_rail/rstar/Silverwolf/Silverwolf_npc.mdl",
	Weapons = { "weapon_pistol" },
	Category = Category
}

list.Set( "NPC", "honkai_star_rail_Silverwolf_enemy", NPC )
