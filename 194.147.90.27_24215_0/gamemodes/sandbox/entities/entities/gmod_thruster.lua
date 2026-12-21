-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_thruster.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.PrintName="Thruster"

do
 CreateConVar("cl_drawthrusterseffects","1",0,"Should Sandbox Thruster effects be visible?")
end

function ENT:SetupDataTables()

self:NetworkVar("String",0,"Effect")
self:NetworkVar("Vector",0,"Offset")
self:NetworkVar("Bool",0,"On")


self.IsOn=self.GetOn

end

function ENT:Initialize()

do

 self.ShouldDraw=true


 local mx,mn=self:GetRenderBounds()
self:SetRenderBounds(mn+Vector(0,0,128),mx)

self.Seed=math.Rand(0,10000)



























end

end

 do
 function ENT:DrawEffects()

if!self:GetOn()then return end
 if self.ShouldDraw==false then return end

 if self:GetEffect()==""||self:GetEffect()=="none"then return end

 for id,t in pairs(list.GetForEdit("ThrusterEffects"))do
 if t.thruster_effect!=self:GetEffect()||!t.effectDraw then continue end

 t.effectDraw(self)

break
 end

 end

 ENT.WantsTranslucency=true
 function ENT:DrawTranslucent(flags)

BaseClass.DrawTranslucent(self,flags)

self:DrawEffects()

end
end

function ENT:Think()

BaseClass.Think(self)






do

 self.ShouldDraw=GetConVarNumber("cl_drawthrusterseffects")!=0

 if!self:GetOn()then self.OnStart=nil return end
 self.OnStart=self.OnStart||CurTime()

if self.ShouldDraw==false then return end
 if self:GetEffect()==""||self:GetEffect()=="none"then return end

 for id,t in pairs(list.GetForEdit("ThrusterEffects"))do
 if t.thruster_effect!=self:GetEffect()||!t.effectThink then continue end

 t.effectThink(self)

break
 end

 end

end

 do




 function ENT:GetEmitter(Pos,b3D)

if self.Emitter&&self.EmitterIs3D==b3D&&self.EmitterTime>CurTime()then
 return self.Emitter
 end

 if IsValid(self.Emitter)then
 self.Emitter:Finish()
end

 self.Emitter=ParticleEmitter(Pos,b3D)
self.EmitterIs3D=b3D
 self.EmitterTime=CurTime()+2
 return self.Emitter

 end
end

function ENT:OnRemove()

if IsValid(self.Emitter)then
 self.Emitter:Finish()
end

 if self.Sound then
 self.Sound:Stop()
end

end


































































































































































































list.Set("ThrusterEffects","#thrustereffect.none",{thruster_effect="none"})

local matHeatWave=Material("sprites/heatwave")
local matFire=Material("effects/fire_cloud1")

local clrFireBlue=Color(0,0,255,128)
local clrFireWhite=Color(255,255,255,128)
local clrFireWhiteEmpty=Color(255,255,255,0)
local clrFireEmpty=Color(0,0,0,0)

list.Set("ThrusterEffects","#thrustereffect.flames",{
thruster_effect="fire",
effectDraw=function(self)
local vOffset=self:LocalToWorld(self:GetOffset())
local vNormal=(vOffset - self:GetPos()):GetNormalized()

local scroll=self.Seed+(CurTime()*-10)


scroll=scroll%1000

 local size=self:OBBMaxs()- self:OBBMins()
size=math.min(size.x,size.y,50)

local Scale=math.Clamp((CurTime()- self.OnStart)*5,0,1)

render.SetMaterial(matFire)

render.StartBeam(3)
render.AddBeam(vOffset,size*Scale,scroll,clrFireBlue)
render.AddBeam(vOffset+vNormal*60*Scale,32*Scale,scroll+1,clrFireWhite)
render.AddBeam(vOffset+vNormal*148*Scale,32*Scale,scroll+3,clrFireWhiteEmpty)
render.EndBeam()

scroll=scroll*0.5

 render.UpdateRefractTexture()
render.SetMaterial(matHeatWave)
render.StartBeam(3)
render.AddBeam(vOffset,size*Scale,scroll,clrFireBlue)
render.AddBeam(vOffset+vNormal*32*Scale,32*Scale,scroll+2,color_white)
render.AddBeam(vOffset+vNormal*128*Scale,48*Scale,scroll+5,clrFireEmpty)
render.EndBeam()


scroll=scroll*1.3
 render.SetMaterial(matFire)
render.StartBeam(3)
render.AddBeam(vOffset,size*Scale,scroll,clrFireBlue)
render.AddBeam(vOffset+vNormal*60*Scale,16*Scale,scroll+1,clrFireWhite)
render.AddBeam(vOffset+vNormal*148*Scale,16*Scale,scroll+3,clrFireWhiteEmpty)
render.EndBeam()
end
})

local matPlasma=Material("effects/strider_muzzle")

local clrPlasmaBlue=Color(0,255,255,255)
local clrPlasmaBlueEmpty=Color(0,255,255,0)

list.Set("ThrusterEffects","#thrustereffect.plasma",{
thruster_effect="plasma",
effectDraw=function(self)

local vOffset=self:LocalToWorld(self:GetOffset())
local vNormal=(vOffset - self:GetPos()):GetNormalized()

local scroll=self.Seed+(CurTime()*-20)


scroll=scroll%1000

 local size=self:OBBMaxs()- self:OBBMins()
size=math.min(size.x,size.y)*1.5

 render.SetMaterial(matPlasma)

scroll=scroll*0.9

 render.StartBeam(3)
render.AddBeam(vOffset,size,scroll,clrPlasmaBlue)
render.AddBeam(vOffset+vNormal*8,size,scroll+0.01,color_white)
render.AddBeam(vOffset+vNormal*64,size,scroll+0.02,clrPlasmaBlueEmpty)
render.EndBeam()

scroll=scroll*0.9

 render.StartBeam(3)
render.AddBeam(vOffset,size,scroll,clrPlasmaBlue)
render.AddBeam(vOffset+vNormal*8,size,scroll+0.01,color_white)
render.AddBeam(vOffset+vNormal*64,size,scroll+0.02,clrPlasmaBlueEmpty)
render.EndBeam()

scroll=scroll*0.9

 render.StartBeam(3)
render.AddBeam(vOffset,size,scroll,clrPlasmaBlue)
render.AddBeam(vOffset+vNormal*8,size,scroll+0.01,color_white)
render.AddBeam(vOffset+vNormal*64,size,scroll+0.02,clrPlasmaBlueEmpty)
render.EndBeam()
end
})

list.Set("ThrusterEffects","#thrustereffect.magic",{
thruster_effect="magic",
effectThink=function(self)

self.SmokeTimer=self.SmokeTimer||0
 if self.SmokeTimer>CurTime()then return end

 self.SmokeTimer=CurTime()+0.01

 local vOffset=self:LocalToWorld(self:GetOffset())
local vNormal=(vOffset - self:GetPos()):GetNormalized()

local size=self:OBBMaxs()- self:OBBMins()

vOffset=vOffset+VectorRand()*math.min(size.x,size.y)/ 3

 local emitter=self:GetEmitter(vOffset,false)
if!IsValid(emitter)then return end

 local particle=emitter:Add("sprites/gmdm_pickups/light",vOffset)
if!particle then return end

 particle:SetVelocity(vNormal*math.Rand(80,160))
particle:SetDieTime(0.5)
particle:SetStartAlpha(255)
particle:SetEndAlpha(255)
particle:SetStartSize(math.Rand(1,3))
particle:SetEndSize(0)
particle:SetRoll(math.Rand(-0.2,0.2))

end
})

list.Set("ThrusterEffects","#thrustereffect.rings",{
thruster_effect="rings",
effectThink=function(self)

self.RingTimer=self.RingTimer||0
 if self.RingTimer>CurTime()then return end
 self.RingTimer=CurTime()+0.01

 local vOffset=self:LocalToWorld(self:GetOffset())
local vNormal=(vOffset - self:GetPos()):GetNormalized()

local size=self:OBBMaxs()- self:OBBMins()

vOffset=vOffset+vNormal*5

 local emitter=self:GetEmitter(vOffset,true)
if!IsValid(emitter)then return end

 local particle=emitter:Add("effects/select_ring",vOffset)
if!particle then return end

 particle:SetVelocity(vNormal*300)
particle:SetLifeTime(0)
particle:SetDieTime(0.2)
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(math.min(size.x,size.y)/ 2)
particle:SetEndSize(10)
particle:SetAngles(vNormal:Angle())
particle:SetColor(math.Rand(10,100),math.Rand(100,220),math.Rand(240,255))

end
})

list.Set("ThrusterEffects","#thrustereffect.smoke",{
thruster_effect="smoke",
effectThink=function(self)

self.SmokeTimer=self.SmokeTimer||0
 if self.SmokeTimer>CurTime()then return end

 self.SmokeTimer=CurTime()+0.015

 local size=self:OBBMaxs()- self:OBBMins()
size=math.min(size.x,size.y)/ 2

 local vOffset=self:LocalToWorld(self:GetOffset())


local vNormalRand=vOffset+(vOffset - self:GetPos()):GetNormalized()*32+VectorRand()*3
 local vNormal=(vNormalRand - self:GetPos()):GetNormalized()

local emitter=self:GetEmitter(vOffset,false)
if!IsValid(emitter)then return end

 local particle=emitter:Add("particles/smokey",vOffset+VectorRand()*3)
if!particle then return end

 local vel_scale=math.Rand(10,30)*10/ math.Clamp(self:GetVelocity():Length()/ 200,1,10)
local velocity=vNormal*vel_scale

 particle:SetVelocity(velocity)
particle:SetDieTime(2.0)
particle:SetGravity(Vector(0,0,32))
particle:SetStartAlpha(math.Rand(50,150))
particle:SetStartSize(size)
particle:SetEndSize(math.Rand(64,128))
particle:SetRoll(math.Rand(-0.2,0.2))
particle:SetColor(200,200,210)

end
})
