-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_gdcwa_matador_90mm.lua
ENT.Type="anim"
ENT.PrintName="90mm High Explosive"
ENT.Author="Generic Default"
ENT.Contact="AIDS"
ENT.Purpose="SPLODE"
ENT.Instructions="LAUNCH"

ENT.Spawnable=false
ENT.AdminOnly=true
ENT.DisableDuplicator=true








































































 do
 function ENT:OnRemove()
if self.emitter then
 self.emitter:Finish()
end
 end

 function ENT:Think()
if self:GetNWBool("smoke")then
 local up=self:GetUp()
local pos=self:GetPos()
local emitter=self.emitter

 if!emitter then
 emitter=ParticleEmitter(pos)
self.emitter=emitter
 end

 for i=0,5 do
 if IsValid(emitter)then
 local particle=emitter:Add("particle/smokesprites_000".. math.random(1,9),pos+(up*-100*i))

if particle then
 particle:SetVelocity(up*-2000+VectorRand(-100,100))
particle:SetDieTime(math.Rand(2,5))
particle:SetStartAlpha(math.Rand(5,7))
particle:SetEndAlpha(0)
particle:SetStartSize(math.Rand(30,40))
particle:SetEndSize(math.Rand(130,150))
particle:SetRoll(math.Rand(0,360))
particle:SetRollDelta(math.Rand(-1,1))
particle:SetColor(200,200,200)
particle:SetAirResistance(200)
particle:SetGravity(Vector(100,0,0))
end
 end
 end
 end
 end
end
