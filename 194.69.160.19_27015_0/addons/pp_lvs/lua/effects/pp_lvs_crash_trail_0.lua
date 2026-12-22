-- oink.industries
-- lua source: addons/pp_lvs/lua/effects/pp_lvs_crash_trail.lua
function EFFECT:Finish()
    if self.Emitter then self.Emitter:Finish() self.Emitter=nil end
end
function EFFECT:Init(data)
    self.Entity=data:GetEntity()
    self.LocalPos=data:GetStart()
    self.Scale=math.Clamp(data:GetScale(),.08,.3)
    self.DieTime=CurTime()+math.Clamp(data:GetMagnitude(),.1,1)
    if not IsValid(self.Entity) then return end
    local pos=self.Entity:LocalToWorld(self.LocalPos)
    if EyePos():DistToSqr(pos)>7000*7000 then return end
    self.Emitter=ParticleEmitter(pos,false)
end
function EFFECT:Think()
    if not self.Emitter or not IsValid(self.Entity) or CurTime()>=self.DieTime then self:Finish() return false end
    if CurTime()<(self.NextParticle or 0) then return true end
    local pos=self.Entity:LocalToWorld(self.LocalPos)
    local far=EyePos():DistToSqr(pos)>3000*3000
    if EyePos():DistToSqr(pos)>7000*7000 then self:Finish() return false end
    self.NextParticle=CurTime()+(far and .2 or .1)
    self.Emitter:SetPos(pos)
    local smoke=self.Emitter:Add("particle/particle_smokegrenade",pos)
    if smoke then
        smoke:SetVelocity(VectorRand()*18+Vector(0,0,30))
        smoke:SetDieTime(1.6) smoke:SetStartAlpha(125) smoke:SetEndAlpha(0)
        smoke:SetStartSize(150*self.Scale) smoke:SetEndSize(280*self.Scale)
        smoke:SetRoll(math.Rand(-3,3)) smoke:SetRollDelta(math.Rand(-.3,.3))
        smoke:SetColor(45,45,45) smoke:SetCollide(false)
    end
    if not far then
        local flame=self.Emitter:Add("effects/fire_cloud1",pos)
        if flame then
            flame:SetVelocity(VectorRand()*15+Vector(0,0,45))
            flame:SetDieTime(.5) flame:SetStartAlpha(210) flame:SetEndAlpha(0)
            flame:SetStartSize(130*self.Scale) flame:SetEndSize(50*self.Scale)
            flame:SetRoll(math.Rand(-3,3)) flame:SetCollide(false)
        end
    end
    return true
end
function EFFECT:Render() end
function EFFECT:OnRemove() self:Finish() end

