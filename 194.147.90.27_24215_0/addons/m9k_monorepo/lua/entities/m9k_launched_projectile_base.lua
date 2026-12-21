-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_launched_projectile_base.lua
ENT.Type="anim"
ENT.PrintName="M9k Launched Projectile Base"

ENT.Spawnable=false
ENT.AdminOnly=true
ENT.DisableDuplicator=true

ENT.FlightDrop=(80*52.5)/ 66

ENT.ExplosionEffectMagnitude=14
ENT.ExplosionEffectScale=2

ENT.ExplosionRadius=150
ENT.ExplosionDamage=350
































































































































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

 for i=0,4 do
 if IsValid(emitter)then
 local particle=emitter:Add("particle/smokesprites_000".. math.random(1,9),pos+(up*-120*i))

if particle then
 particle:SetVelocity(up*-2000+VectorRand(-100,100))
particle:SetDieTime(math.Rand(2,3))
particle:SetStartAlpha(math.Rand(3,5))
particle:SetEndAlpha(0)
particle:SetStartSize(math.Rand(30,40))
particle:SetEndSize(math.Rand(80,90))
particle:SetRoll(math.Rand(0,360))
particle:SetRollDelta(math.Rand(-1,1))
particle:SetColor(150,150,150)
particle:SetAirResistance(200)
particle:SetGravity(Vector(100,0,0))
end
 end
 end
 end
 end
end
