-- oink.industries
-- lua source: lua/entities/glide_hunterchopper.lua
AddCSLuaFile()

ENT.GlideCategory="HL2"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.Author=".kkrill"
ENT.PrintName="Hunter-Chopper"

DEFINE_BASECLASS("base_glide_heli")

ENT.MainRotorOffset=Vector(20,0,65)
ENT.MainRotorAngle=Angle(15,0,0)
ENT.TailRotorOffset=Vector(-218,4,-1.8)
ENT.TailRotorAngle=Angle(90,0,0)

ENT.RenderGroup=RENDERGROUP_BOTH

function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","FiringGun")
end

 do

 ENT.CameraOffset=Vector(-700,0,150)

ENT.DistantSoundPath="NPC_AttackHelicopter.Rotors"
ENT.TailSoundPath="NPC_AttackHelicopter.Rotors"





ENT.BassSoundSet="Glide.MilitaryRotor.Bass"
ENT.MidSoundSet="Glide.MilitaryRotor.Mid"
ENT.HighSoundSet="Glide.MilitaryRotor.High"

ENT.ExhaustPositions={
Vector(20,0,45),
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,80),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-12,93,-55),blinkTime=0},
{offset=Vector(-12,-93,-55),blinkTime=0.1},
{offset=Vector(-246,3,20.5),blinkTime=0.6}
}

ENT.StrobeLightColors={
Color(255,0,0),
Color(255,0,0),
Color(255,0,0),
}

ENT.RotorBeatInterval=0.09

 local ang=Angle(0,0,0)

function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.rotorHull=self:LookupBone("Chopper.Blade_Hull")
self.rotorTail=self:LookupBone("Chopper.Blade_Tail")
self.rotorMain=self:LookupBone("Chopper.Rotor_Blur")
end

 ENT.SpinAngleMain=Angle()
ENT.SpinAngleTail=Angle()


function ENT:Think()
if self.rotorMain then
 local dt=FrameTime()

self.SpinAngleMain.p=(self.SpinAngleMain.p+2000*self:GetPower()*dt)%360

 self:ManipulateBoneAngles(self.rotorMain,self.SpinAngleMain)
self:ManipulateBoneAngles(self.rotorHull,self.SpinAngleMain)

self.SpinAngleTail.r=(self.SpinAngleTail.r+2000*self:GetPower()*dt)%360

 self:ManipulateBoneAngles(self.rotorTail,self.SpinAngleTail)
end

 return BaseClass.Think(self)
end

 function ENT:OnUpdateSounds()
BaseClass.OnUpdateSounds(self)

local sounds=self.sounds

 if self:GetFiringGun()then
 if!sounds.gunFire then
 local gunFire=self:CreateLoopingSound("gunFire","NPC_AttackHelicopter.FireGun",95,self)
gunFire:PlayEx(1.0,100)
end

 elseif sounds.gunFire then
 sounds.gunFire:Stop()
sounds.gunFire=nil


 end
 end

end
