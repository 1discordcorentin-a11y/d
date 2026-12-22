-- oink.industries
-- lua source: lua/autorun/homermv.lua
//Replace all the "XXX" with your character name.

//         Put your model folder here vvv
player_manager.AddValidModel( "Homer (HQ)", "models/hellinspector/homerharm/homerfm_pm.mdl" );

list.Set( "PlayerOptionsModel", "Homer (HQ)", "models/hellinspector/homerharm/homerfm_pm.mdl" );


local Category = "Homer (HQ)"

local NPC = {   
        Name = "Homer (HQ) Enemy", 
        Class = "npc_combine_s", 
        Model = "models/hellinspector/homerharm/homerfm_pm.mdl",              
        Health = "100",                 
        KeyValues = { citizentype = 4 },                 
        Category = Category,
        Squadname = "Homer HQ Enemy"
}

list.Set( "NPC", "npc_HomerHQenemy", NPC ) 

local NPC = {   
        Name = "Homer (HQ) Friend", 
        Class = "npc_citizen", 
        Model = "models/hellinspector/homerharm/homerfm_pm.mdl",                
        Health = "100",                 
        KeyValues = { citizentype = 4 },                 
        Category = Category,
        Squadname = "Homer HQ Friend"
}

list.Set( "NPC", "npc_HomerHQFriend", NPC ) 



