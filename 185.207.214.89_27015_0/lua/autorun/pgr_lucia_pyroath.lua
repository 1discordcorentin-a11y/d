-- oink.industries
-- lua source: lua/autorun/pgr_lucia_pyroath.lua
player_manager.AddValidModel( "Punishing: Gray Raven Lucia - Pyroath", "models/Lucia_Pyroath/PGR/rstar/Lucia_Pyroath/Lucia_Pyroath.mdl" );
player_manager.AddValidHands( "Punishing: Gray Raven Lucia - Pyroath", "models/Lucia_Pyroath/PGR/rstar/Lucia_Pyroath/arms/Lucia_Pyroath_arms.mdl", 0, "00000000" )

local Category = "R. Star's Models"


local NPC =
{
	Name = "Punishing: Gray Raven Lucia - Pyroath (Friendly)",
	Class = "npc_citizen",
	Health = "100",
	KeyValues = { citizentype = 4 },
	Model = "models/Lucia_Pyroath/PGR/rstar/Lucia_Pyroath/Lucia_Pyroath_npc.mdl",
	Category = Category
}

list.Set( "NPC", "PGR_Lucia_Pyroath_friendly", NPC )



local NPC =
{
	Name = "Punishing: Gray Raven Lucia - Pyroath (Enemy)",
	Class = "npc_combine_s",
	Health = "100",
	Numgrenades = "4",
	Model = "models/Lucia_Pyroath/PGR/rstar/Lucia_Pyroath/Lucia_Pyroath_npc.mdl",
	Weapons = { "weapon_pistol" },
	Category = Category
}

list.Set( "NPC", "PGR_Lucia_Pyroath_enemy", NPC )
