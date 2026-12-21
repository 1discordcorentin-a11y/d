-- oink.industries
-- lua source: lua/entities/glide_repair_ray.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="#tool.glide_repair_ray.name"
ENT.Category="Glide"

ENT.Spawnable=false
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
self:NetworkVar("Float","RepairCapacity")
self:NetworkVar("Float","RepairDistance")
self:NetworkVar("Bool","IsRepairBlocked")
end

do
 local ray={}

local traceData={
output=ray,
filter={NULL,"player"},
mask=MASK_PLAYERSOLID
}

function ENT:GetRepairRay()
traceData.start=self:GetPos()
traceData.endpos=traceData.start+self:GetUp()*self:GetRepairDistance()
traceData.filter[1]=self

 util.TraceLine(traceData)

return ray
 end
end

local cvarMaxCapacity=GetConVar("glide_repair_ray_max_capacity")

do
 function ENT:Initialize()
self:SetRenderBounds(Vector(-10,-10,-10),Vector(10,10,600))
end

 local matBeam=Material("tripmine_laser")
local strInfo="%s\n%d / %d"

function ENT:Draw(flags)
self:DrawModel(flags)

local ply=LocalPlayer()
local myPos=self:GetPos()

if myPos:DistToSqr(ply:GetPos())<500000&&!self:GetIsRepairBlocked()then
 local ray=self:GetRepairRay()

render.SetMaterial(matBeam)
render.DrawBeam(myPos,ray.HitPos,6,0,10,self:GetColor())

if ply:GetEyeTrace().Entity==self then
 AddWorldTip(nil,string.format(strInfo,language.GetPhrase("tool.glide_repair_ray.name"),
self:GetRepairCapacity(),cvarMaxCapacity:GetInt()),nil,myPos,nil)
end
 end
 end
end

 do return end
