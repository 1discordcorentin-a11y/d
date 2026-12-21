-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_davy_crockett_explo.lua
ENT.Type="anim"

ENT.PrintName="Nuke"
ENT.Author="Teta_Bonita"

ENT.Spawnable=false
ENT.AdminOnly=true
ENT.DisableDuplicator=true




if GetConVarString("nuke_yield")==""then
 CreateConVar("nuke_yield",200,false)
CreateConVar("nuke_waveresolution",0.2,false)
CreateConVar("nuke_ignoreragdoll",1,false)
CreateConVar("nuke_breakconstraints",1,false)
CreateConVar("nuke_disintegration",1,false)
CreateConVar("nuke_damage",100,false)
CreateConVar("nuke_epic_blastwave",1,false)
end












































































































































































































































































































































































 do
 local sndWaveBlast="ambient/levels/streetwar/city_battle11.wav"
local sndWaveIncoming="ambient/levels/labs/teleport_preblast_suckin1.wav"
local sndSplode="ambient/explosions/explode_6.wav"
local sndRumble="ambient/explosions/exp1.wav"
local sndPop="weapons/pistol/pistol_fire3.wav"


function ENT:Initialize()
self.Yield=(GetConVarNumber("nuke_yield")||100)/ 100
 self.SplodeDist=1000
 self.BlastSpeed=4000
 self.lastThink=CurTime()+0.2
 self.SplodeTime=self.lastThink+7*self.Yield

 if self.Yield>0.13 then
 self.HasPlayedIncomingSnd=false
 self.HasPlayedBlastSnd=false
 self.HasPlayedSlopdeSnd=false

 surface.PlaySound(sndRumble)
else
 self.HasPlayedIncomingSnd=true
 self.HasPlayedBlastSnd=true
 self.HasPlayedSlopdeSnd=true
 self.SplodeTime=0
 self.lastThink=CurTime()+999

 self:PlayPopSound()
end
 end

 function ENT:Think()
if CurTime()- self.lastThink<0.1 then return end
 local FTime=CurTime()- self.lastThink
 self.lastThink=CurTime()

self.SplodeDist=self.SplodeDist+self.BlastSpeed*FTime

 local EntPos=EntPos||self:GetPos()
local CurDist=(EntPos - LocalPlayer():GetPos()):Length()
local volume=7e5/ CurDist

 if CurDist<900+self.BlastSpeed then
 self.HasPlayedIncomingSnd=true
 end

 if!self.HasPlayedSlopdeSnd then
 timer.Simple(CurDist/ 18e3,function()
if volume>400 then
 surface.PlaySound(sndSplode)
return
 end

 if volume<60 then volume=60 end

 LocalPlayer():EmitSound(sndSplode,volume,100)
end)

self.HasPlayedSlopdeSnd=true
 end

 if self.lastThink<self.SplodeTime then
 if(!self.HasPlayedIncomingSnd)&&self.SplodeDist+self.BlastSpeed*1.6>CurDist then
 surface.PlaySound(sndWaveIncoming)
self.HasPlayedIncomingSnd=true
 end

 if(!self.HasPlayedBlastSnd)&&self.SplodeDist+self.BlastSpeed*0.2>CurDist then
 surface.PlaySound(sndWaveBlast)
self.HasPlayedBlastSnd=true
 end
 end
 end

 function ENT:PlayPopSound(ent)
timer.Simple(0.05,function()ent:EmitSound(sndPop,500,100)end)
end

 function ENT:Draw()

end
end
