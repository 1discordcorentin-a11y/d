-- oink.industries
-- lua source: lua/entities/glide_projectile.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Projectile"

ENT.Spawnable=false
ENT.AdminOnly=false
ENT.VJ_ID_Danger=true

ENT.PhysgunDisabled=true
ENT.DoNotDuplicate=true
ENT.DisableDuplicator=true

local CurTime=CurTime

function ENT:SetupDataTables()
self:NetworkVar("Vector","SmokeColor")
end

 do
 function ENT:Initialize()
self:UpdateModelRenderMultiply()
end

 function ENT:UpdateModelRenderMultiply()
local model=self:GetModel()
self.lastModel=model

 local data=list.Get("GlideProjectileModels")[model]

if!data then
 self:DisableMatrix("RenderMultiply")
return
 end

 local scale=data.scale||1
 local modelScale=self:GetModelScale()
local m=Matrix()
m:SetScale(Vector(scale,scale,scale))

if data.offset then
 m:SetTranslation(data.offset*modelScale*scale)
end

 if data.angle then
 m:SetAngles(data.angle)
end

 self:EnableMatrix("RenderMultiply",m)
end

 local Effect=util.Effect
 local EffectData=EffectData

 function ENT:Think()
if self:WaterLevel()>0 then
 return false
 end

 local model=self:GetModel()

if model~=self.lastModel then
 self:UpdateModelRenderMultiply()
end

 local eff=EffectData()
eff:SetOrigin(self:GetPos())
eff:SetNormal(-self:GetForward())
eff:SetStart(self:GetSmokeColor())
eff:SetScale(1)
Effect("glide_projectile",eff)

self:SetNextClientThink(CurTime()+0.02)

return true
 end
end

 do return end
