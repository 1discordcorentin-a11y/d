-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_hoverball.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Hoverball"
ENT.WantsTranslucency=true
ENT.WireDebugName="Hoverball"


function ENT:IsOn()return self:GetNWBool("On",false)end

 do

 function ENT:GetZTarget()return self:GetNWFloat("ZTarget",0)end

 local drawhoverballs=CreateConVar("cl_drawhoverballs","1")
local glowmat=Material("sprites/light_glow02_add")

function ENT:DrawTranslucent(flags)
BaseClass.DrawTranslucent(self,flags)
if!drawhoverballs:GetBool()then return end

 if self:IsOn()then
 local Pos=self:GetPos()
local vDiff=(Pos - LocalPlayer():EyePos()):GetNormalized()

local color=Color(70,180,255,255)
render.SetMaterial(glowmat)


render.DrawSprite(Pos - vDiff*2,22,22,color)


local Distance=math.Clamp(math.abs((self:GetZTarget()- Pos.z)*math.sin(RealTime()*20))*0.05,0,1)
color.r=color.r*Distance
 color.g=color.g*Distance
 color.b=color.b*Distance

 render.DrawSprite(Pos+vDiff*4,48,48,color)
render.DrawSprite(Pos+vDiff*4,52,52,color)
end
 end

 return
end
