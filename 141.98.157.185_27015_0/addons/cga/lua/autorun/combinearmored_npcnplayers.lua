-- oink.industries
-- lua source: addons/cga/lua/autorun/combinearmored_npcnplayers.lua
local nextName
local dnNPCs = {}
hook.Add("PlayerSpawnNPC","DNspawngetname",function(pl,name,wepName) nextName = name end)
 
hook.Add("PlayerSpawnedNPC","DNspawnupdatemodel",function(pl,npc)
        if(!nextName) then return end
        if(dnNPCs[nextName]) then
                local min,max = npc:GetCollisionBounds()
                local hull = npc:GetHullType()
                npc:SetModel(dnNPCs[nextName])
                npc:SetSolid(SOLID_BBOX)
                npc:SetHullType(hull)
                npc:SetHullSizeNormal()
                npc:SetCollisionBounds(min,max)
                npc:DropToFloor()
        end
        nextName = nil
end)
 
list.Set( "NPC", "npc_police_armored", {
	Name = "Metro Police Armored",
	Class = "npc_metropolice",
	Category = "Combine",
	Health = 40,
	Model = "models/police_armored.mdl",
	Weapons = { "weapon_smg1" },
	KeyValues = { SquadName = "overwatch" }
})
dnNPCs["npc_police_armored"] = "models/police_armored.mdl" 
 
list.Set( "NPC", "npc_police_elite_armored", {
	Name = "Metro Police Elite Armored",
	Class = "npc_metropolice",
	Category = "Combine",
	Health = 40,
	Model = "models/police_elite_armored.mdl",
	Weapons = { "weapon_smg1" },
	KeyValues = { SquadName = "overwatch" }
})
dnNPCs["npc_police_elite_armored"] = "models/police_elite_armored.mdl" 

list.Set( "NPC", "npc_police_elite", {
	Name = "Metro Police Elite",
	Class = "npc_metropolice",
	Category = "Combine",
	Health = 40,
	Model = "models/police_elite.mdl",
	Weapons = { "weapon_smg1", "weapon_stunstick" , "weapon_pistol"},
	KeyValues = { SquadName = "overwatch" }
})
dnNPCs["npc_police_elite"] = "models/police_elite.mdl"

list.Set( "NPC", "npc_combine_shotgunner_armored", {
	Name = "Combine Shotgunner Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_shotgunner_armored.mdl",
	Weapons = { "weapon_shotgun" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5 }
})
list.Set( "NPC", "npc_combine_soldier_armored", {
	Name = "Combine Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_soldier_armored.mdl",
	Weapons = { "weapon_smg1", "weapon_ar2"},
	KeyValues = { SquadName = "overwatch", Numgrenades = 5 }
})
list.Set( "NPC", "npc_combine_super_soldier_armored", {
	Name = "Combine Super Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_super_soldier_armored.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_hunter_armored", {
	Name = "Combine Hunter Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 100,
	Model = "models/combine_hunter_armored.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_elite_soldier_armored", {
	Name = "Combine Elite Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_elite_soldier_armored.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_super_shotgunner_armored", {
	Name = "Combine Super Shotgunner Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_super_shotgunner_armored.mdl",
	Weapons = { "weapon_shotgun" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_guard_armored", {
	Name = "Combine Guard Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_guard_armored.mdl",
	Weapons = { "weapon_ar2", "weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_super_elite_soldier_armored", {
	Name = "Combine Super Elite Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_super_elite_soldier_armored.mdl",
	Weapons = { "weapon_ar2", "weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_super_elite_soldier", {
	Name = "Combine Super Elite Soldier",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_super_elite_soldier.mdl",
	Weapons = { "weapon_ar2", "weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_elite_guard_armored", {
	Name = "Combine Elite Guard Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_elite_guard_armored.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_hunter_soldier_armored", {
	Name = "Combine Hunter Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 80,
	Model = "models/combine_hunter_soldier_armored.mdl",
	Weapons = { "weapon_ar2","weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_hunter_soldier", {
	Name = "Combine Hunter Soldier",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 80,
	Model = "models/combine_hunter_soldier.mdl",
	Weapons = { "weapon_ar2","weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_elite_guard", {
	Name = "Combine Elite Guard",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_elite_guard.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_super_shotgunner", {
	Name = "Combine Super Shotgunner",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_super_shotgunner.mdl",
	Weapons = { "weapon_shotgun" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_elite_soldier", {
	Name = "Combine Elite Soldier",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_elite_soldier.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_hunter", {
	Name = "Combine Hunter",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 100,
	Model = "models/combine_hunter.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_heavy", {
	Name = "Combine Heavy",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 200,
	Model = "models/combine_heavy.mdl",
	Weapons = { "weapon_shotgun" , "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920, max_health = 200}
})
list.Set( "NPC", "npc_combine_advisor_guard", {
	Name = "Combine Advisor Guard",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_advisor_guard.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_advisor_guard_armored", {
	Name = "Combine Advisor Guard Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 70,
	Model = "models/combine_advisor_guard_armored.mdl",
	Weapons = { "weapon_ar2" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5, Spawnflags = 17920}
})
list.Set( "NPC", "npc_combine_advisor_guard_soldier", {
	Name = "Combine Advisor Guard Soldier",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_advisor_guard_soldier.mdl",
	Weapons = { "weapon_ar2", "weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})
list.Set( "NPC", "npc_combine_advisor_guard_soldier_armored", {
	Name = "Combine Advisor Guard Soldier Armored",
	Class = "npc_combine_s",
	Category = "Combine",
	Health = 50,
	Model = "models/combine_advisor_guard_soldier_armored.mdl",
	Weapons = { "weapon_ar2", "weapon_smg1" },
	KeyValues = { SquadName = "overwatch", Numgrenades = 5}
})

list.Set( "PlayerOptionsModel", "CombineEliteSoldierArmored", "models/player/combine_elite_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineEliteSoldierArmored", "models/player/combine_elite_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineEliteSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineHunterArmored", "models/player/combine_hunter_armored.mdl" )
player_manager.AddValidModel( "CombineHunterArmored", "models/player/combine_hunter_armored.mdl" )
player_manager.AddValidHands( "CombineHunterArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineShotgunnerArmored", "models/player/combine_shotgunner_armored.mdl" )
player_manager.AddValidModel( "CombineShotgunnerArmored", "models/player/combine_shotgunner_armored.mdl" )
player_manager.AddValidHands( "CombineShotgunnerArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSoldierArmored", "models/player/combine_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineSoldierArmored", "models/player/combine_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSuperSoldierArmored", "models/player/combine_super_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineSuperSoldierArmored", "models/player/combine_super_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineSuperSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "PoliceArmored", "models/player/police_armored.mdl" )
player_manager.AddValidModel( "PoliceArmored", "models/player/police_armored.mdl" )
player_manager.AddValidHands( "PoliceArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSuperShotgunnerArmored", "models/player/combine_super_shotgunner_armored.mdl" )
player_manager.AddValidModel( "CombineSuperShotgunnerArmored", "models/player/combine_super_shotgunner_armored.mdl" )
player_manager.AddValidHands( "CombineSuperShotgunnerArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineGuardArmored", "models/player/combine_guard_armored.mdl" )
player_manager.AddValidModel( "CombineGuardArmored", "models/player/combine_guard_armored.mdl" )
player_manager.AddValidHands( "CombineGuardArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineEliteGuardArmored", "models/player/combine_elite_guard_armored.mdl" )
player_manager.AddValidModel( "CombineEliteGuardArmored", "models/player/combine_elite_guard_armored.mdl" )
player_manager.AddValidHands( "CombineEliteGuardArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineHunterSoldierArmored", "models/player/combine_hunter_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineHunterSoldierArmored", "models/player/combine_hunter_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineHunterSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineHunterSoldier", "models/player/combine_hunter_soldier.mdl" )
player_manager.AddValidModel( "CombineHunterSoldier", "models/player/combine_hunter_soldier.mdl" )
player_manager.AddValidHands( "CombineHunterSoldier", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineEliteGuard", "models/player/combine_elite_guard.mdl" )
player_manager.AddValidModel( "CombineEliteGuard", "models/player/combine_elite_guard.mdl" )
player_manager.AddValidHands( "CombineEliteGuard", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSuperShotgunner", "models/player/combine_super_shotgunner.mdl" )
player_manager.AddValidModel( "CombineSuperShotgunner", "models/player/combine_super_shotgunner.mdl" )
player_manager.AddValidHands( "CombineSuperShotgunner", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineEliteSoldier", "models/player/combine_elite_soldier.mdl" )
player_manager.AddValidModel( "CombineEliteSoldier", "models/player/combine_elite_soldier.mdl" )
player_manager.AddValidHands( "CombineEliteSoldier", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineHunter", "models/player/combine_hunter.mdl" )
player_manager.AddValidModel( "CombineHunter", "models/player/combine_hunter.mdl" )
player_manager.AddValidHands( "CombineHunter", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSuperEliteSoldier", "models/player/combine_super_elite_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineSuperEliteSoldier", "models/player/combine_super_elite_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineSuperEliteSoldier", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineSuperEliteSoldierArmored", "models/player/combine_super_elite_soldier.mdl" )
player_manager.AddValidModel( "CombineSuperEliteSoldierArmored", "models/player/combine_super_elite_soldier.mdl" )
player_manager.AddValidHands( "CombineSuperEliteSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineHeavy", "models/player/combine_heavy.mdl" )
player_manager.AddValidModel( "CombineHeavy", "models/player/combine_heavy.mdl" )
player_manager.AddValidHands( "CombineHeavy", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineAdvisorGuard", "models/player/combine_advisor_guard.mdl" )
player_manager.AddValidModel( "CombineAdvisorGuard", "models/player/combine_advisor_guard.mdl" )
player_manager.AddValidHands( "CombineAdvisorGuard", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineAdvisorGuardArmored", "models/player/combine_advisor_guard_armored.mdl" )
player_manager.AddValidModel( "CombineAdvisorGuardArmored", "models/player/combine_advisor_guard_armored.mdl" )
player_manager.AddValidHands( "CombineAdvisorGuard", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineAdvisorGuardSoldier", "models/player/combine_advisor_guard_soldier.mdl" )
player_manager.AddValidModel( "CombineAdvisorGuardSoldier", "models/player/combine_advisor_guard_soldier.mdl" )
player_manager.AddValidHands( "CombineAdvisorGuardSoldier", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "CombineAdvisorGuardSoldierArmored", "models/player/combine_advisor_guard_soldier_armored.mdl" )
player_manager.AddValidModel( "CombineAdvisorGuardSoldierArmored", "models/player/combine_advisor_guard_soldier_armored.mdl" )
player_manager.AddValidHands( "CombineAdvisorGuardSoldierArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "PoliceElite", "models/player/police_elite.mdl" )
player_manager.AddValidModel( "PoliceElite", "models/player/police_elite.mdl" )
player_manager.AddValidHands( "PoliceElite", "models/weapons/c_arms_combine.mdl", 0, "0" )

list.Set( "PlayerOptionsModel", "PoliceEliteArmored", "models/player/police_elite_armored.mdl" )
player_manager.AddValidModel( "PoliceEliteArmored", "models/player/police_elite_armored.mdl" )
player_manager.AddValidHands( "PoliceEliteArmored", "models/weapons/c_arms_combine.mdl", 0, "0" )
