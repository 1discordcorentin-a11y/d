-- oink.industries
-- lua source: addons/script_pm/lua/autorun/gta5gruppe6.lua
player_manager.AddValidModel( "Gruppe 6", "models/gta5/gruppe6/gruppe6pm.mdl" )

local gruppe6_models = {"models/gta5/gruppe6/gruppe6g.mdl","models/gta5/gruppe6/gruppe6.mdl"}	
hook.Add("PlayerSpawnedNPC","RandomBodyGroupgruppe6",function(ply,npc)
if table.HasValue( gruppe6_models, npc:GetModel() )	
then npc:SetBodygroup( 0, math.random(0,7) );
npc:SetBodygroup( 1, math.random(0,2) );
end
end)

local nextName
local tbNPCs = {}

local function AddNPC(category, name, class, model, keyvalues, weapons, spawnflags)
		list.Set("NPC",name,{Name = name,Class = class,Model = model,Category = category,KeyValues = keyvalues,Weapons = weapons, SpawnFlags = spawnflags})
		tbNPCs[name] = model
end

AddNPC("Gruppe 6", "Gruppe 6 (Bad)", "npc_combine_s", "models/gta5/gruppe6/gruppe6.mdl", {citizentype = CT_UNIQUE, SquadName = "us"}, {"weapon_pistol","weapon_smg1"})
AddNPC("Gruppe 6", "Gruppe 6 (Good)", "npc_citizen", "models/gta5/gruppe6/gruppe6g.mdl", {citizentype = CT_UNIQUE, SquadName = "rebels"}, {"weapon_pistol","weapon_smg1"})
