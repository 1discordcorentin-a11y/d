-- oink.industries
-- lua source: gamemodes/base/gamemode/shared.lua












include("obj_player_extend.lua")

include("gravitygun.lua")
include("player_shd.lua")
include("animations.lua")
include("player_class/player_default.lua")

GM.Name="Base Gamemode"
GM.Author="Garry Newman"
GM.Email="garrynewman@gmail.com"
GM.Website="www.garry.tv"
GM.TeamBased=false





function GM:KeyPress(player,key)
end





function GM:KeyRelease(player,key)
end





function GM:PlayerConnect(name,address)
end





function GM:PropBreak(attacker,prop)
end





function GM:PhysgunPickup(ply,ent)


if ent:IsPlayer()then return false end

 return true
end





function GM:PhysgunDrop(ply,ent)
end




function GM:GetGameDescription()
return self.Name
end




function GM:Saved()
end




function GM:Restored()
end







function GM:EntityRemoved(ent)
end





function GM:Tick()
end





function GM:OnEntityCreated(Ent)
end






function GM:EntityKeyValue(ent,key,value)
end





function GM:CreateTeams()





if!GAMEMODE.TeamBased then return end

 TEAM_BLUE=1
 team.SetUp(TEAM_BLUE,"Blue Team",Color(0,0,255))
team.SetSpawnPoint(TEAM_BLUE,"ai_hint")

TEAM_ORANGE=2
 team.SetUp(TEAM_ORANGE,"Orange Team",Color(255,150,0))
team.SetSpawnPoint(TEAM_ORANGE,"sky_camera")

TEAM_SEXY=3
 team.SetUp(TEAM_SEXY,"Sexy Team",Color(255,150,150))
team.SetSpawnPoint(TEAM_SEXY,"info_player_start")

team.SetSpawnPoint(TEAM_SPECTATOR,"worldspawn")

end






function GM:ShouldCollide(Ent1,Ent2)

return true

end







function GM:Move(ply,mv)

if drive.Move(ply,mv)then return true end
 if player_manager.RunClass(ply,"Move",mv)then return true end

end





function GM:SetupMove(ply,mv,cmd)

if drive.StartMove(ply,mv,cmd)then return true end
 if player_manager.RunClass(ply,"StartMove",mv,cmd)then return true end

end




function GM:FinishMove(ply,mv)

if drive.FinishMove(ply,mv)then return true end
 if player_manager.RunClass(ply,"FinishMove",mv)then return true end

end




function GM:PlayerPostThink(ply)

end




function GM:StartEntityDriving(ent,ply)

drive.Start(ply,ent)

end




function GM:EndEntityDriving(ent,ply)

drive.End(ply,ent)

end




function GM:PlayerDriveAnimate(ply)

end




function GM:OnReloaded()
end

function GM:PreGamemodeLoaded()
end

function GM:OnGamemodeLoaded()
end

function GM:PostGamemodeLoaded()
end









function GM:OnViewModelChanged(vm,old,new)

local ply=vm:GetOwner()
if IsValid(ply)then
 player_manager.RunClass(ply,"ViewModelChanged",vm,old,new)
end

end




function GM:CanProperty(pl,property,ent)
return false
end




function GM:EntityFireBullets(ent,bullets)
return true
end
