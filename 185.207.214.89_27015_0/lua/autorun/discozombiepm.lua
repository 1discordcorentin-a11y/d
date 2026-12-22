-- oink.industries
-- lua source: lua/autorun/discozombiepm.lua
player_manager.AddValidModel( "Disco Zombie", "models/a_thing/pvzgw2/discozombie_pm.mdl" );

list.Set( "PlayerOptionsModel", "Disco Zombie", "models/a_thing/pvzgw2/discozombie_pm.mdl" );


local Category = "PvZGW2"

local NPC = {   
        Name = "Disco Zombie Enemy", 
        Class = "npc_combine_s", 
        Model = "models/a_thing/pvzgw2/discozombie_pm.mdl",                 
        Health = "100",                 
        KeyValues = { citizentype = 4 },                 
        Category = Category,
        Squadname = "Disco Zombie Enemy"
}

list.Set( "NPC", "npc_Disco_Zombieenemy", NPC ) 

local NPC = {   
        Name = "Disco Zombie Friend", 
        Class = "npc_citizen", 
        Model = "models/a_thing/pvzgw2/discozombie_pm.mdl",                 
        Health = "100",                 
        KeyValues = { citizentype = 4 },                 
        Category = Category,
        Squadname = "Disco Zombie Friend"
}

list.Set( "NPC", "npc_Disco_ZombieFriend", NPC ) 



