-- oink.industries
-- lua source: gamemodes/base/gamemode/player_class/player_default.lua

AddCSLuaFile()

include("taunt_camera.lua")

local PLAYER={}

PLAYER.DisplayName="Default Class"

PLAYER.SlowWalkSpeed=200
PLAYER.WalkSpeed=400
PLAYER.RunSpeed=600
PLAYER.CrouchedWalkSpeed=0.3
PLAYER.DuckSpeed=0.3
PLAYER.UnDuckSpeed=0.3
PLAYER.JumpPower=200
PLAYER.CanUseFlashlight=true
PLAYER.MaxHealth=100
PLAYER.MaxArmor=100
PLAYER.StartHealth=100
PLAYER.StartArmor=0
PLAYER.DropWeaponOnDie=false
PLAYER.TeammateNoCollide=true
PLAYER.AvoidPlayers=true
PLAYER.UseVMHands=true







function PLAYER:SetupDataTables()
end







function PLAYER:Init()
end







function PLAYER:Spawn()
end







function PLAYER:Loadout()

self.Player:Give("weapon_pistol")
self.Player:GiveAmmo(255,"Pistol",true)

end

function PLAYER:SetModel()

local cl_playermodel=self.Player:GetInfo("cl_playermodel")
local modelname=player_manager.TranslatePlayerModel(cl_playermodel)
util.PrecacheModel(modelname)
self.Player:SetModel(modelname)

end

function PLAYER:Death(inflictor,attacker)
end


function PLAYER:CalcView(view)end
function PLAYER:CreateMove(cmd)end
function PLAYER:ShouldDrawLocal()end


function PLAYER:StartMove(cmd,mv)end
function PLAYER:Move(mv)end
function PLAYER:FinishMove(mv)end









function PLAYER:ViewModelChanged(vm,old,new)
end








function PLAYER:PreDrawViewModel(vm,weapon)
end








function PLAYER:PostDrawViewModel(vm,weapon)
end







function PLAYER:GetHandsModel()



local playermodel=player_manager.TranslateToPlayerModelName(self.Player:GetModel())
return player_manager.TranslatePlayerHands(playermodel)

end

player_manager.RegisterClass("player_default",PLAYER,nil)
