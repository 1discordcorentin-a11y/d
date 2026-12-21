-- oink.industries
-- lua source: lua/entities/glide_gtav_avenger.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_plane_vtol"
ENT.PrintName="Avenger"

ENT.MaxChassisHealth=1500
ENT.VTOLTransitionTime=3.5

DEFINE_BASECLASS("base_glide_plane_vtol")


do
 ENT.CameraOffset=Vector(-900,0,200)

ENT.StartSound="glide/helicopters/start_2.wav"

ENT.PropSoundPath="gtav/avenger/prop.wav"
ENT.PropSoundLevel=85
 ENT.PropSoundVolume=0.5
 ENT.PropSoundMinPitch=50
 ENT.PropSoundMaxPitch=90

 ENT.EngineSoundPath="gtav/avenger/engine.wav"
ENT.EngineSoundLevel=85
 ENT.EngineSoundVolume=0.3
 ENT.EngineSoundMinPitch=90
 ENT.EngineSoundMaxPitch=120

 ENT.ExhaustSoundPath=""
ENT.DistantSoundPath=""

ENT.BassSoundSet="Glide.HeavyRotor.Bass"
ENT.MidSoundSet="Glide.HeavyRotor.Mid"
ENT.HighSoundSet="Glide.HeavyRotor.High"

ENT.RotorBeatInterval=0.089
 ENT.BassSoundVol=0.4
 ENT.MidSoundVol=0.2
 ENT.HighSoundVol=0.5

 ENT.StrobeLights={
{offset=Vector(235,0,-88),blinkTime=0},
{offset=Vector(-380,139,178),blinkTime=0.1}
}

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.elevatorBone=self:LookupBone("elevator")
self.aileronRBone=self:LookupBone("aileron_r")
self.aileronLBone=self:LookupBone("aileron_l")
self.rudderRBone=self:LookupBone("rudder_r")
self.rudderLBone=self:LookupBone("rudder_l")
self.boneEngineL=self:LookupBone("engine_l")
self.boneEngineR=self:LookupBone("engine_r")
end

 ENT.ExhaustPositions={Vector(),Vector()}
ENT.EngineFireOffsets={{offset=Vector()},{offset=Vector()}}

local ang=Angle()

function ENT:OnUpdateAnimations()
if!self.boneEngineL then return end


 ang[1]=0
 ang[2]=0
 ang[3]=self:GetElevator()*-15

 self:ManipulateBoneAngles(self.elevatorBone,ang)

ang[1]=self:GetRudder()*15
 ang[2]=0
 ang[3]=0

 self:ManipulateBoneAngles(self.rudderLBone,ang)
self:ManipulateBoneAngles(self.rudderRBone,ang)

local aileron=self:GetAileron()

ang[1]=aileron*1.1
 ang[2]=aileron*-1
 ang[3]=aileron*15

 self:ManipulateBoneAngles(self.aileronRBone,ang)

ang[1]=aileron*-0.3
 ang[2]=aileron*-1
 ang[3]=aileron*-15

 self:ManipulateBoneAngles(self.aileronLBone,ang)

ang[1]=0
 ang[2]=0
 ang[3]=(1 - self:GetVerticalFlight())*90

 self:ManipulateBoneAngles(self.boneEngineL,ang)
self:ManipulateBoneAngles(self.boneEngineR,ang)


local m=self:GetBoneMatrix(self.boneEngineL)
if!m then return end

 ang=m:GetAngles()

local exhaustPositions=self.ExhaustPositions
 local fireOffsets=self.EngineFireOffsets

 local up=ang:Up()
local rt=ang:Right()
local fw=ang:Forward()

exhaustPositions[1]=self:WorldToLocal(m:GetTranslation()+up*30+rt*115+fw*30)
fireOffsets[1]={offset=exhaustPositions[1],angle=ang}

m=self:GetBoneMatrix(self.boneEngineR)
up=ang:Up()
rt=ang:Right()
fw=ang:Forward()

exhaustPositions[2]=self:WorldToLocal(m:GetTranslation()+up*30+rt*115 - fw*30)
fireOffsets[2]={offset=exhaustPositions[2],angle=ang}
end
end
