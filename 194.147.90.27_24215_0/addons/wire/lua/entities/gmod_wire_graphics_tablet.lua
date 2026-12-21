-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_graphics_tablet.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Graphics Tablet"
ENT.WireDebugName="Graphics Tablet"
ENT.Author="greenarrow"
ENT.Editable=true

ENT.workingDistance=64

local SCREEN_CURSOR=false
local GRAPH_CURSOR=true

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"DrawBackground",{KeyName="DrawBackground",
Edit={type="Boolean",title="#Tool_wire_graphics_tablet_mode",order=1}})
self:NetworkVar("Bool",1,"CursorMode",{KeyName="CursorMode",
Edit={type="Boolean",title="#Tool_wire_graphics_tablet_draw_background",order=2}})
end

 do
 function ENT:Initialize()
self.GPU=WireGPU(self,true)
end

 function ENT:OnRemove()
self.GPU:Finalize()
BaseClass.OnRemove(self)
end

 local function cut_rect(x1,y1,w1,h1,x2,y2,w2,h2)
local x,y=x1>x2&&x1||x2,y1>y2&&y1||y2
 local right1,bottom1,right2,bottom2=x1+w1,y1+h1,x2+w2,y2+h2
 local w,h=(right1<right2&&right1||right2)-x,(bottom1<bottom2&&bottom1||bottom2)-y
 return x,y,w,h
 end

 function ENT:Draw(flags)
self:DrawModel(flags)

local draw_background=self:GetDrawBackground()
self.GPU:RenderToWorld(nil,512,function(x,y,w,h,monitor,pos,ang,res)
if draw_background then
 surface.SetDrawColor(0,0,0,255)
surface.DrawRect(x,y,w,h)
end

 local ply=LocalPlayer()
local trace=ply:GetEyeTraceNoCursor()
local ent=trace.Entity
 if ent:IsValid()then
 local dist=trace.Normal:Dot(trace.HitNormal)*trace.Fraction*-32768
 dist=math.max(dist,trace.Fraction*32768-ent:BoundingRadius())

if dist<self.workingDistance&&ent==self.GPU.Entity then
 local cpos=WorldToLocal(trace.HitPos,Angle(),pos,ang)

local cx=0.5+cpos.x/(res*w)
local cy=0.5-cpos.y/(res*h)

if cx>=0&&cy>=0&&cx<=1&&cy<=1 then
 surface.SetDrawColor(255,255,255,255)



local curSize=16
 local curWidth=2
 local midX,midY=x+cx*w,y+cy*h

 local x1,y1,w1,h1=cut_rect(midX - curSize,midY - curWidth,curSize*2,curWidth*2,x,y,w,h)
local x2,y2,w2,h2=cut_rect(midX - curWidth,midY - curSize,curWidth*2,curSize*2,x,y,w,h)
surface.DrawRect(x1,y1,w1,h1)
surface.DrawRect(x2,y2,w2,h2)
end
 end
 end
 end,draw_background&&nil||0.1)
Wire_Render(self)
end

 return
end
