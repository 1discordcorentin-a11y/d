-- oink.industries
-- lua source: addons/jumpgame/lua/entities/ent_jumpgame/cl_init.lua
include("shared.lua")

local maths=math.sin

local rat=Material("effects/com_shield002a")
local overmat=Material("sprops/textures/sprops_wood4")
local ingamemat=Material("entities/ent_jumpgame.png","smooth")

local offset_vector=Vector(0,0,80)

function ENT:Draw()
render.MaterialOverride(overmat)

self:DrawModel()

render.MaterialOverride()


if!IsValid(LocalPlayer())then return end

 local s=maths(SysTime())
local selfpos=self:GetPos()

local dis=LocalPlayer():GetPos():Distance(selfpos)
if dis<60||dis>1024 then return end

 if self:GetNW2Float("InGame",0)==0 then
 render.SetMaterial(ingamemat)
render.DrawQuadEasy(selfpos+Vector(0,0,40+s*4),-EyeAngles():Forward(),32+s*2,32+s*2,color_white,180)
end

 local y=(LocalPlayer():GetPos()- selfpos):Angle().y
 local list=GetJumpGameScore()

cam.Start3D2D(selfpos+offset_vector,Angle(0,y+90,90),0.1)
surface.SetDrawColor(0,0,0,220)

surface.DrawRect(-250,-250,500,440)
surface.SetMaterial(rat)
surface.SetDrawColor(150,150,150)
surface.DrawTexturedRect(-245,-245,490,430)

local t="Jump Game"
surface.SetTextColor(200,200,255)

if self:GetNW2Float("InGame",0)==1 then
 t="Занято"
surface.SetTextColor(200,50*s+50,50*s+50)
end

 surface.SetFont("Jump_Game")

surface.SetTextPos(-surface.GetTextSize(t)/ 2,-240)
surface.DrawText(t)

surface.SetFont("Jump_Game_Small")

if list[1]~=nil then
 local t=list[1][2]..": "..list[1][1]

surface.SetTextColor(255,215,0)
surface.SetTextPos(-surface.GetTextSize(t)/ 2,-170)
surface.DrawText(t)
else
 local t="No Data"
surface.SetTextColor(255,215,0)
surface.SetTextPos(-surface.GetTextSize(t)/ 2,-170)
surface.DrawText(t)
end

 local x,y=0,0

 for k,v in pairs(list)do
 if k~=1&&k~=20 then
 y=y+1

 if y>9 then
 y=1
 x=1
 end

 local t=k..") "..string.sub(v[2],0,9)

surface.SetFont("Jump_Game_Mini")
surface.SetTextColor(255,255,255)
surface.SetTextPos(-230+(x*250),-160+(y*34))

surface.DrawText(t)

surface.SetTextPos(-60+(x*250),-160+(y*34))
surface.DrawText(v[1])
end
 end

 cam.End3D2D()
end
