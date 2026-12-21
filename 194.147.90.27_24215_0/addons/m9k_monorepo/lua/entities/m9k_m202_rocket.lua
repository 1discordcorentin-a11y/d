-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_m202_rocket.lua
ENT.Type="anim"
ENT.PrintName="M74 Incindiary"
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
 local forward=self:GetForward()
local pos=self:GetPos()
local emitter=self.emitter

 if!emitter then
 emitter=ParticleEmitter(pos)
self.emitter=emitter
 end

 if IsValid(emitter)then
 local particle=emitter:Add("particle/smokesprites_000".. math.random(1,9),pos+(forward*-120))
if particle then
 particle:SetVelocity(forward*-2000+VectorRand(-100,100))
particle:SetDieTime(math.Rand(2,5))
particle:SetStartAlpha(math.Rand(7,10))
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
