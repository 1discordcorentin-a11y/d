-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/player_class/player_sandbox.lua

AddCSLuaFile()
DEFINE_BASECLASS("player_default")

do

 CreateConVar("cl_playercolor","0.24 0.34 0.41",{FCVAR_ARCHIVE,FCVAR_USERINFO,FCVAR_DONTRECORD},"The value is a Vector - so between 0-1 - not between 0-255")
CreateConVar("cl_weaponcolor","0.30 1.80 2.10",{FCVAR_ARCHIVE,FCVAR_USERINFO,FCVAR_DONTRECORD},"The value is a Vector - so between 0-1 - not between 0-255")
CreateConVar("cl_playerskin","0",{FCVAR_ARCHIVE,FCVAR_USERINFO,FCVAR_DONTRECORD},"The skin to use, if the model has any")
CreateConVar("cl_playerbodygroups","0",{FCVAR_ARCHIVE,FCVAR_USERINFO,FCVAR_DONTRECORD},"The bodygroups to use, if the model has any")

end

local PLAYER={}

PLAYER.DuckSpeed=0.1
PLAYER.UnDuckSpeed=0.1




PLAYER.TauntCam=TauntCamera()




PLAYER.SlowWalkSpeed=100
PLAYER.WalkSpeed=200
PLAYER.RunSpeed=400




function PLAYER:SetupDataTables()

BaseClass.SetupDataTables(self)

end


function PLAYER:Loadout()



self.Player:RemoveAllAmmo()

if cvars.Bool("sbox_weapons",true)then

 self.Player:GiveAmmo(256,"Pistol",true)
self.Player:GiveAmmo(256,"SMG1",true)
self.Player:GiveAmmo(5,"grenade",true)
self.Player:GiveAmmo(64,"Buckshot",true)
self.Player:GiveAmmo(32,"357",true)
self.Player:GiveAmmo(32,"XBowBolt",true)
self.Player:GiveAmmo(6,"AR2AltFire",true)
self.Player:GiveAmmo(100,"AR2",true)

self.Player:Give("weapon_crowbar")
self.Player:Give("weapon_pistol")
self.Player:Give("weapon_smg1")
self.Player:Give("weapon_frag")
self.Player:Give("weapon_physcannon")
self.Player:Give("weapon_crossbow")
self.Player:Give("weapon_shotgun")
self.Player:Give("weapon_357")
self.Player:Give("weapon_rpg")
self.Player:Give("weapon_ar2")






end

 self.Player:Give("gmod_tool")
self.Player:Give("gmod_camera")
self.Player:Give("weapon_physgun")

self.Player:SwitchToDefaultWeapon()

end

function PLAYER:SetModel()

BaseClass.SetModel(self)

local skin=self.Player:GetInfoNum("cl_playerskin",0)
self.Player:SetSkin(skin)

local bodygroups=self.Player:GetInfo("cl_playerbodygroups")
if bodygroups==nil then bodygroups=""end

 local groups=string.Explode(" ",bodygroups)
for k=0,self.Player:GetNumBodyGroups()- 1 do
 self.Player:SetBodygroup(k,tonumber(groups[ k+1])||0)
end

end




function PLAYER:Spawn()

BaseClass.Spawn(self)

local plyclr=self.Player:GetInfo("cl_playercolor")
self.Player:SetPlayerColor(Vector(plyclr))

local wepclr=Vector(self.Player:GetInfo("cl_weaponcolor"))
if wepclr:Length()<0.001 then
 wepclr=Vector(0.001,0.001,0.001)
end
 self.Player:SetWeaponColor(wepclr)

end




function PLAYER:ShouldDrawLocal()

if self.TauntCam:ShouldDrawLocalPlayer(self.Player,self.Player:IsPlayingTaunt())then return true end

end




function PLAYER:CreateMove(cmd)

if self.TauntCam:CreateMove(cmd,self.Player,self.Player:IsPlayingTaunt())then return true end

end




function PLAYER:CalcView(view)

if self.TauntCam:CalcView(view,self.Player,self.Player:IsPlayingTaunt())then return true end



end




local JUMPING

function PLAYER:StartMove(move)



if bit.band(move:GetButtons(),IN_JUMP)~=0&&bit.band(move:GetOldButtons(),IN_JUMP)==0&&self.Player:OnGround()then
 JUMPING=true
 end

end

function PLAYER:FinishMove(move)


if JUMPING then

 local forward=move:GetAngles()
forward.p=0
 forward=forward:Forward()






local speedBoostPerc=((!self.Player:Crouching())&&0.5)||0.1

 local speedAddition=math.abs(move:GetForwardSpeed()*speedBoostPerc)
local maxSpeed=move:GetMaxSpeed()*(1+speedBoostPerc)
local newSpeed=speedAddition+move:GetVelocity():Length2D()


if newSpeed>maxSpeed then
 speedAddition=speedAddition -(newSpeed - maxSpeed)
end


 if move:GetVelocity():Dot(forward)<0 then
 speedAddition=-speedAddition
 end


 move:SetVelocity(forward*speedAddition+move:GetVelocity())
end

 JUMPING=nil

end

player_manager.RegisterClass("player_sandbox",PLAYER,"player_default")
