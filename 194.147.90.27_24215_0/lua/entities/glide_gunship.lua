-- oink.industries
-- lua source: lua/entities/glide_gunship.lua
AddCSLuaFile()

ENT.GlideCategory="HL2"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Combine Gunship"
ENT.Author=".kkrill"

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

ENT.DistantSoundPath="NPC_CombineGunship.RotorSound"
ENT.TailSoundPath="NPC_CombineGunship.RotorSound"

ENT.BassSoundSet="Glide.MilitaryRotor.Bass"
ENT.MidSoundSet="Glide.MilitaryRotor.Mid"
ENT.HighSoundSet="Glide.MilitaryRotor.High"

ENT.ExhaustPositions={
Vector(-65,0,-8)
}

ENT.EngineFireOffsets={
{offset=Vector(-65,0,-8),angle=Angle(-90,0,0)}
}

ENT.RotorBeatInterval=0.09

 function ENT:OnActivateMisc()
BaseClass.OnActivateMisc(self)

self.rotorMain=self:LookupBone("Gunship.Propeller")
end

 ENT.SpinAngleMain=Angle()

function ENT:Think()
if self.rotorMain then
 local dt=FrameTime()

self.SpinAngleMain.p=(self.SpinAngleMain.p+2000*self:GetPower()*dt)%360

 self:ManipulateBoneAngles(self.rotorMain,self.SpinAngleMain)
end

 return BaseClass.Think(self)
end

 function ENT:OnUpdateSounds()
BaseClass.OnUpdateSounds(self)

local sounds=self.sounds

 if self:GetFiringGun()then
 if!sounds.gunFire then
 local gunFire=self:CreateLoopingSound("gunFire","NPC_CombineGunship.CannonSound",95,self)
gunFire:PlayEx(1.0,100)
end

 elseif sounds.gunFire then
 sounds.gunFire:Stop()
sounds.gunFire=nil
 end
 end

 function ENT:AllowFirstPersonMuffledSound()return false end
end











































































































































































































function ENT:GetFirstPersonOffset()
return Vector(120,0,60)
end
