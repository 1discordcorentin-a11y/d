-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/autorun/fmodtosbox.lua
function ProcessCommandRod(ply)
local sent = scripted_ents.GetStored( "fishing_rod" )
 			if ( sent ) then
 				local sent = sent.t
				local trace = {}
				trace.start = ply:GetShootPos()
				trace.endpos = trace.start + (ply:GetAimVector() * 1024)
				trace.filter = ply
				local tr = util.TraceLine( trace ) 
 				
 				local entity = sent:SpawnFunction( ply, tr )
				entity.fishowner = ply
 					
 					if ply:GetVar( "gofish_".. "fishing_rod", nil ) != nil and ply:GetVar( "gofish_".. "fishing_rod", nil ):IsValid() then
 						ply:GetVar( "gofish_".. "fishing_rod", nil ):Remove()
 					end
 					ply:SetVar( "gofish_".. "fishing_rod", entity )
 			end
	end
concommand.Add("ProcessCommandRod" , ProcessCommandRod )

function ProcessCommandHook(ply)
local sent = scripted_ents.GetStored( "fishing_hook" )
 			if ( sent ) then
 				local sent = sent.t
				local trace = {}
				trace.start = ply:GetShootPos()
				trace.endpos = trace.start + (ply:GetAimVector() * 1024)
				trace.filter = ply
				local tr = util.TraceLine( trace ) 
 				
 				local entity = sent:SpawnFunction( ply, tr )
				entity.fishowner = ply
 					
 					if ply:GetVar( "gofish_".. "fishing_hook", nil ) != nil and ply:GetVar( "gofish_".. "fishing_hook", nil ):IsValid() then
 						ply:GetVar( "gofish_".. "fishing_hook", nil ):Remove()
 					end
 					ply:SetVar( "gofish_".. "fishing_hook", entity )
 			end
	end
concommand.Add("ProcessCommandHook" , ProcessCommandHook )

function ProcessCommandBait(ply)
local sent = scripted_ents.GetStored( "fishing_bait" )
 			if ( sent ) then
 				local sent = sent.t
				local trace = {}
				trace.start = ply:GetShootPos()
				trace.endpos = trace.start + (ply:GetAimVector() * 1024)
				trace.filter = ply
				local tr = util.TraceLine( trace ) 
 				
 				local entity = sent:SpawnFunction( ply, tr )
				entity.fishowner = ply
 					
 					if ply:GetVar( "gofish_".. "fishing_bait", nil ) != nil and ply:GetVar( "gofish_".. "fishing_bait", nil ):IsValid() then
 						ply:GetVar( "gofish_".. "fishing_bait", nil ):Remove()
 					end
 					ply:SetVar( "gofish_".. "fishing_bait", entity )
 			end
	end
concommand.Add("ProcessCommandBait" , ProcessCommandBait )


Catchphrase = {
		
		// PROPS (Closed ByPoLaT)
		--{"prop_physics_multiplayer",	"models/props_c17/oildrum001_explosive.mdl"}, -- Explosive Barrel
		--{"prop_physics_multiplayer",	"models/props_wasteland/laundry_cart002.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/Shoe001a.mdl"}, -- Boot ;)
		--{"prop_physics_multiplayer",	"models/props_junk/PlasticCrate01a.mdl"}, -- Plastic Crate
		--{"prop_physics_multiplayer",	"models/props_junk/watermelon01.mdl"}, -- Watermelon
		--{"prop_physics_multiplayer",	"models/props_junk/MetalBucket01a.mdl"}, -- Metal Bucket
		--{"prop_physics_multiplayer",	"models/props_c17/doll01.mdl"}, -- Babeh
		--{"prop_physics_multiplayer",	"models/Gibs/wood_gib01a.mdl"}, -- Wooden Gib 1
		--{"prop_physics_multiplayer",	"models/props_c17/metalPot002a.mdl"}, -- Metal Pot 1
		--{"prop_physics_multiplayer",	"models/props_c17/metalPot001a.mdl"}, -- Metal Pot 2
		--{"prop_physics_multiplayer",	"models/props_c17/streetsign001c.mdl"}, -- Sign 1
		--{"prop_physics_multiplayer",	"models/props_c17/SuitCase001a.mdl"}, -- Suitcase
		--{"prop_physics_multiplayer",	"models/props_junk/cardboard_box003b.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/cardboard_box002b.mdl"},
		--{"prop_physics_multiplayer",	"models/props_lab/kennel_physics.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/wood_crate001a_damaged.mdl"},
		--{"prop_physics_multiplayer",	"models/props_interiors/SinkKitchen01a.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/garbage_metalcan001a.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/garbage_plasticbottle002a.mdl"},
		--{"prop_physics_multiplayer",	"models/props_vehicles/carparts_door01a.mdl"},
		--{"prop_physics_multiplayer",	"models/props_junk/Wheebarrow01a.mdl"},
		--{"prop_physics_multiplayer",	"models/props_c17/TrapPropeller_Blade.mdl"},
		
		// NPCS
		{"npc_antlion",				"models/AntLion.mdl"}, -- Antlion
		{"npc_antlionguard",		"models/antlion_guard.mdl"}, -- Antlion Guard
		{"npc_crow",				"models/Crow.mdl"}, -- Crow
		{"npc_cscanner",			"models/Combine_Scanner.mdl"}, -- City Scanner
		{"npc_fastzombie",			"models/Zombie/Fast.mdl"}, -- Fast Zombie
		{"npc_headcrab", 			"models/headcrabclassic.mdl"}, -- Classic Headcrab
		{"npc_headcrab_black",		"models/headcrabblack.mdl"}, -- Black Headcrab
		{"npc_headcrab_fast", 		"models/headcrab.mdl"}, -- Fast Headcrab
		{"npc_manhack",				"models/manhack.mdl"}, -- Manhack
		{"npc_pigeon",				"models/pigeon.mdl"}, -- Pigeon
		{"npc_poisonzombie",		"models/Zombie/Poison.mdl"}, -- Poison Zombie
		{"npc_rollermine",			"models/Roller.mdl"}, -- Rollermine
		{"npc_seagull",				"models/Seagull.mdl"}, -- Seagull
		{"npc_turret_floor",		"models/Combine_turrets/Floor_turret.mdl"}, -- Floor Turret
		{"npc_vortigaunt",			"models/vortigaunt.mdl"}, -- Vortigaunt
		{"npc_zombie",				"models/Zombie/Classic.mdl"}, -- Zombie
		{"npc_zombie_torso",		"models/Zombie/Classic_torso.mdl"}, -- Zombie Torso
		
		// ARMED NPCS
		{"npc_citizen",			"models/Humans/Group03/Male_01.mdl", 		{"weapon_pistol", "weapon_shotgun", "weapon_smg1"}}, -- Citizen
		{"npc_citizen",			"models/Humans/Group03/Female_01.mdl", 		{"weapon_ar2","weapon_pistol", "weapon_shotgun", "weapon_smg1"}}, -- Citizen
		{"npc_metropolice",		"models/Police.mdl",						{"weapon_pistol", "weapon_stunstick", "weapon_smg1"}}, -- Metropolice
		{"npc_combine_s",		"models/Combine_Soldier.mdl", 				{"weapon_shotgun", "weapon_ar2", "weapon_smg1"}}, -- Combine Soldier
		{"npc_monk",			"models/monk.mdl",							{"weapon_annabelle"}}, -- Father Gregori

	}
	for k,v in pairs(Catchphrase) do
		util.PrecacheModel( v[2] )
	end
	     
if SERVER then
game.ConsoleCommand( "sk_max_alyxgun 25\n")
game.ConsoleCommand( "sk_npc_dmg_alyxgun 1.5\n")
game.ConsoleCommand( "sk_plr_dmg_alyxgun 2.5\n")
game.ConsoleCommand( "sk_barnacle_health 35\n")
game.ConsoleCommand( "sk_barney_health 35\n")
game.ConsoleCommand( "sk_bullseye_health 35\n")
game.ConsoleCommand( "sk_citizen_health 15\n")
game.ConsoleCommand( "sk_combine_s_health 50\n")
game.ConsoleCommand( "sk_combine_s_kick 20\n")
game.ConsoleCommand( "sk_combine_guard_health 70\n")
game.ConsoleCommand( "sk_combine_guard_kick 30\n")
game.ConsoleCommand( "sk_strider_health 350\n")
game.ConsoleCommand( "sk_strider_num_missiles1 5\n")
game.ConsoleCommand( "sk_strider_num_missiles2 7\n")
game.ConsoleCommand( "sk_strider_num_missiles3 7\n")
game.ConsoleCommand( "sk_headcrab_health 10\n")
game.ConsoleCommand( "sk_headcrab_melee_dmg 5\n")
game.ConsoleCommand( "sk_headcrab_fast_health 10\n")
game.ConsoleCommand( "sk_headcrab_poison_health 35\n")
game.ConsoleCommand( "sk_manhack_health 25\n")
game.ConsoleCommand( "sk_manhack_melee_dmg 30\n")
game.ConsoleCommand( "sk_metropolice_health 40\n")
game.ConsoleCommand( "sk_metropolice_stitch_reaction 1.0\n")
game.ConsoleCommand( "sk_metropolice_stitch_tight_hitcount 2\n")
game.ConsoleCommand( "sk_metropolice_stitch_at_hitcount 1\n")
game.ConsoleCommand( "sk_metropolice_stitch_behind_hitcount 3\n")
game.ConsoleCommand( "sk_metropolice_stitch_along_hitcount 2\n")
game.ConsoleCommand( "sk_rollermine_shock 20\n")
game.ConsoleCommand( "sk_rollermine_stun_delay 3\n")
game.ConsoleCommand( "sk_rollermine_vehicle_intercept 2\n")
game.ConsoleCommand( "sk_scanner_health 30\n")
game.ConsoleCommand( "sk_scanner_dmg_dive 25\n")
game.ConsoleCommand( "sk_stalker_health 50\n")
game.ConsoleCommand( "sk_stalker_melee_dmg 10\n")
game.ConsoleCommand( "sk_vortigaunt_health 100\n")
game.ConsoleCommand( "sk_vortigaunt_dmg_claw 10\n")
game.ConsoleCommand( "sk_vortigaunt_dmg_rake 25\n")
game.ConsoleCommand( "sk_vortigaunt_dmg_zap 50\n")
game.ConsoleCommand( "sk_vortigaunt_armor_charge 30\n")
game.ConsoleCommand( "sk_zombie_health 50\n")
game.ConsoleCommand( "sk_zombie_dmg_one_slash 25\n")
game.ConsoleCommand( "sk_zombie_dmg_both_slash 50\n")
game.ConsoleCommand( "sk_zombie_poison_health 175\n")
game.ConsoleCommand( "sk_zombie_poison_dmg_spit 20\n")
game.ConsoleCommand( "sk_antlion_health 30\n")
game.ConsoleCommand( "sk_antlion_swipe_damage 5\n")
game.ConsoleCommand( "sk_antlion_jump_damage 5\n")
game.ConsoleCommand( "sk_antlionguard_health 500\n")
game.ConsoleCommand( "sk_antlionguard_dmg_charge 20\n")
game.ConsoleCommand( "sk_antlionguard_dmg_shove 10\n")
game.ConsoleCommand( "sk_ichthyosaur_health 200\n")
game.ConsoleCommand( "sk_ichthyosaur_melee_dmg 8\n")
game.ConsoleCommand( "sk_npc_dmg_dropship 2\n")
game.ConsoleCommand( "sk_apc_health 750\n")
end
