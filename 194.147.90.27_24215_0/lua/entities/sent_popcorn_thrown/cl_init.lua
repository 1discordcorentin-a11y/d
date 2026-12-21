-- oink.industries
-- lua source: lua/entities/sent_popcorn_thrown/cl_init.lua
include("shared.lua")

ENT.PrintName="Кинутый попкор"

local kernel_vector=Vector(0,0,-200)

local function kernel_init(particle,velocity)
particle:SetVelocity(velocity)
particle:SetGravity(kernel_vector)
particle:SetDieTime(math.Rand(5,10))
particle:SetStartSize(2)
particle:SetEndSize(0)
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetCollide(true)
particle:SetBounce(0.25)
particle:SetRoll(math.Rand(-3,3))
particle:SetRollDelta(math.Rand(-30,30))
end

function ENT:Initialize()
self.emitter=ParticleEmitter(self:GetPos())
end

function ENT:OnRemove()
self.emitter:Finish()
end

function ENT:Think()
if!self.emitter:IsValid()then self.emitter=ParticleEmitter(self:GetPos())end
 self.emitter:SetPos(self:GetPos())

local particle=self.emitter:Add("particle/popcorn-kernel",self:GetPos()+VectorRand(-4,4))
if particle then kernel_init(particle,VectorRand()*15)end
 self:SetNextClientThink(CurTime()+0.05)

return true
end

net.Receive("popcorn_explosion",function()
local pos=net.ReadVector()
local norm=-net.ReadVector()
local velocity=net.ReadVector()
local emitter=ParticleEmitter(pos)

for i=1,150 do
 local particle=emitter:Add("particle/popcorn-kernel",pos)

if particle then
 kernel_init(particle,(norm+VectorRand()):GetNormalized()*math.Rand(0,200)+velocity)
end
 end

 emitter:Finish()
end)
