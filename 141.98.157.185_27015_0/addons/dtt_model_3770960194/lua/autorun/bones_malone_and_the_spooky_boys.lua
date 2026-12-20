-- oink.industries
-- lua source: addons/dtt_model_3770960194/lua/autorun/bones_malone_and_the_spooky_boys.lua
local bones = "models/rattle/em_boys/bones_malone.mdl"

list.Set("PlayerOptionsModel", "Bones Malone", bones)
player_manager.AddValidModel("Bones Malone", bones)
player_manager.AddValidHands(
    "Bones Malone",
    "models/rattle/em_boys/c_arms_skully.mdl",
    0,
    "00000000"
)

local NPC = {
    Name = "Bones Malone",
    Class = "npc_citizen",
    KeyValues = { citizentype = 4 },
    Model = bones,
    Health = "1000",
    Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun" },
    Category = "Spooky Skeletons"
}

list.Set("NPC", "BONEsmalone", NPC)

local NPC =
{
	Name = "Spooky Boi",
	Class = "npc_citizen",
	KeyValues =
	{
		citizentype = 4
	},
	Model = "models/rattle/em_boys/spooky_boys.mdl",
	Health = "1000",
    Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun"},	
	Category = "Spooky Skeletons"
}

list.Set( "NPC", "Spookyboy", NPC )

--- Spawnmenu

list.Set("ContentCategoryIcons", "Spooky Skeletons", "icon/bones.png")

