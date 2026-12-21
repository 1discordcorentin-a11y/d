-- oink.industries
-- lua source: lua/effects/rb655_nyan_tracer.lua
local rainbow=Material("nyan/rainbow")

function EFFECT:Init(data)
self.Position=data:GetStart()
self.EndPos=data:GetOrigin()
self.WeaponEnt=data:GetEntity()
self.Attachment=data:GetAttachment()
self.StartPos=self:GetTracerShootPos(self.Position,self.WeaponEnt,self.Attachment)
self:SetRenderBoundsWS(self.StartPos,self.EndPos)

self.Dir=(self.EndPos - self.StartPos):GetNormalized()
self.Dist=self.StartPos:Distance(self.EndPos)
self.LifeTime=1 -(1/ self.Dist)
self.DieTime=CurTime()+self.LifeTime
end

function EFFECT:Think()
return CurTime()<self.DieTime
end

function EFFECT:Render()
local v1=(CurTime()- self.DieTime)/ self.LifeTime
 local v2=(self.DieTime - CurTime())/ self.LifeTime
 local a=self.EndPos - self.Dir*math.min(1 -(v1*self.Dist),self.Dist)

render.SetMaterial(rainbow)
render.DrawBeam(a,self.EndPos,v2*6,0,self.Dist/ 10,Color(255,255,255,v2*255))
end
