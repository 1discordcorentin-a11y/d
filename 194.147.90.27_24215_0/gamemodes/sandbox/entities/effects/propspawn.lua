-- oink.industries
-- lua source: gamemodes/sandbox/entities/effects/propspawn.lua

local cl_drawspawneffect=CreateConVar("cl_drawspawneffect","1",{FCVAR_ARCHIVE},"Whether to draw the spawn effect when spawning objects.")

local matRefract=Material("models/spawn_effect")

function EFFECT:Init(data)

if!cl_drawspawneffect:GetBool()then return end



 self.Time=0.5
 self.LifeTime=CurTime()+self.Time

 local ent=data:GetEntity()

if!IsValid(ent)then return end
 if!ent:GetModel()then return end

 self.ParentEntity=ent
 self:SetModel(ent:GetModel())
self:SetPos(ent:GetPos())
self:SetAngles(ent:GetAngles())
self:SetParent(ent)

self.OldRenderOverride=self.ParentEntity.RenderOverride
 self.ParentEntity.SpawnEffect=self
 self.ParentEntity.RenderOverride=self.RenderParent


end

function EFFECT:Think()

if!cl_drawspawneffect:GetBool()then return false end
 if!IsValid(self.ParentEntity)then return false end

 local PPos=self.ParentEntity:GetPos()
self:SetPos(PPos+(EyePos()- PPos):GetNormalized())

if self.LifeTime>CurTime()then
 return true
 end


 if self.ParentEntity.RenderOverride==self.RenderParent then
 self.ParentEntity.RenderOverride=self.OldRenderOverride
 end
 self.ParentEntity.SpawnEffect=nil

 return false

end

function EFFECT:Render()
end

function EFFECT:RenderOverlay(entity,flags)

local Fraction=(self.LifeTime - CurTime())/ self.Time
 Fraction=math.Clamp(Fraction,0,1)








local EyeNormal=entity:GetPos()- EyePos()
local Distance=EyeNormal:Length()
EyeNormal:Normalize()

local Pos=EyePos()+EyeNormal*Distance*0.01


 local bClipping=self:StartClip(entity,1.2)
cam.Start3D(Pos,EyeAngles())


if render.GetDXLevel()>=80 then

 matRefract:SetFloat("$refractamount",Fraction*0.1)


render.UpdateRefractTexture()


render.MaterialOverride(matRefract)
entity:DrawModel(flags)
render.MaterialOverride()

end


 cam.End3D()
render.PopCustomClipPlane()
render.EnableClipping(bClipping)

end

function EFFECT:RenderParent(flags)

if!IsValid(self)then return end
 if!IsValid(self.SpawnEffect)then self.RenderOverride=nil return end

 local bClipping=self.SpawnEffect:StartClip(self,1)

self:DrawModel(flags)

render.PopCustomClipPlane()
render.EnableClipping(bClipping)


local isDepthPass=(bit.band(flags,STUDIO_SSAODEPTHTEXTURE)!=0||bit.band(flags,STUDIO_SHADOWDEPTHTEXTURE)!=0)
local shouldDraw=bit.band(flags,STUDIO_RENDER)!=0

 if shouldDraw&&!isDepthPass then
 self.SpawnEffect:RenderOverlay(self,flags)
end

end

function EFFECT:StartClip(model,spd)

local mn,mx=model:GetRenderBounds()
local Up=(mx - mn):GetNormalized()
local Bottom=model:GetPos()+mn
 local Top=model:GetPos()+mx

 local Fraction=(self.LifeTime - CurTime())/ self.Time
 Fraction=math.Clamp(Fraction/ spd,0,1)

local Lerped=LerpVector(Fraction,Bottom,Top)

local normal=Up
 local distance=normal:Dot(Lerped)

local bEnabled=render.EnableClipping(true)
render.PushCustomClipPlane(normal,distance)

return bEnabled

end
