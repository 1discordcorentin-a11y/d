-- oink.industries
-- lua source: lua/effects/bloodstream.lua
util.PrecacheSound("physics/flesh/flesh_bloody_impact_hard1.wav")
util.PrecacheSound("physics/flesh/flesh_squishy_impact_hard1.wav")
util.PrecacheSound("physics/flesh/flesh_squishy_impact_hard2.wav")
util.PrecacheSound("physics/flesh/flesh_squishy_impact_hard3.wav")
util.PrecacheSound("physics/flesh/flesh_squishy_impact_hard4.wav")

local function CollideCallback(particle,hitpos,hitnormal)
if!particle.HitAlready then
 particle.HitAlready=true

 local startpos=hitpos+hitnormal
 hitpos:Sub(hitnormal)

util.Decal("Blood",startpos,hitpos)

particle:SetDieTime(0)
end
end

local vector_offset=Vector(0,0,10)
local vector_gravity=Vector(0,0,-600)

function EFFECT:Init(data)
local pos=data:GetOrigin()
pos:Add(vector_offset)

local emitter=ParticleEmitter(pos)

for i=1,data:GetMagnitude()do
 local particle=emitter:Add("decals/blood".. math.random(1,8),pos+VectorRand()*8)

particle:SetDieTime(math.Rand(3,6))
particle:SetStartAlpha(230)
particle:SetEndAlpha(230)
particle:SetStartSize(math.Rand(10,14))
particle:SetEndSize(10)
particle:SetRoll(math.Rand(0,360))
particle:SetRollDelta(math.Rand(-20,20))
particle:SetAirResistance(5)
particle:SetBounce(0)
particle:SetGravity(vector_gravity)
particle:SetCollide(true)
particle:SetCollideCallback(CollideCallback)
particle:SetLighting(true)
particle:SetColor(255,0,0)
end

 emitter:Finish()
end

function EFFECT:Think()
return false
end

function EFFECT:Render()

end
