-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_launched_davycrockett.lua
ENT.Type="anim"
ENT.PrintName=""
ENT.Author=""
ENT.Contact=""
ENT.Purpose=""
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

 for i=0,10 do
 local particle=emitter:Add("particle/smokesprites_000".. math.random(1,9),pos+(up*-100*i))

if particle then
 particle:SetVelocity(up*-2000)
particle:SetDieTime(math.Rand(2,5))
particle:SetStartAlpha(math.Rand(5,8))
particle:SetEndAlpha(0)
particle:SetStartSize(math.Rand(40,50))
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
