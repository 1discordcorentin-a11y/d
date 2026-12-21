-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_gimbal.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Gimbal"
ENT.WireDebugName="Gimbal"

do
 local function DrawOutlinedBeam(start_pos,end_pos,size,color)
render.DrawBeam(start_pos,end_pos,size+0.2,0,1,color_black)
render.DrawBeam(start_pos,end_pos,size,0,1,color)
end

 function ENT:DrawWorldTip()
BaseClass.DrawWorldTip(self)

cam.Start3D()
local origin=self:GetPos()
local mins,maxs=self:GetModelRenderBounds()

local forward=self:GetForward()
forward:Mul(math.max(math.abs(mins[1]),maxs[1]))

local right=self:GetRight()
right:Mul(math.max(math.abs(mins[2]),maxs[2]))

local up=self:GetUp()
up:Mul(math.max(math.abs(mins[3]),maxs[3]))

render.SetColorMaterialIgnoreZ()
DrawOutlinedBeam(origin,origin+forward,0.2,Color(255,100,100))
DrawOutlinedBeam(origin,origin+right,0.2,Color(100,255,100))
DrawOutlinedBeam(origin,origin+up,0.2,Color(100,100,255))

render.DrawSphere(origin,0.35,8,8,color_black)
render.DrawSphere(origin,0.2,8,8,Color(255,150,50))
cam.End3D()
end

 return
end
