-- oink.industries
-- lua source: addons/m9k_monorepo/lua/entities/m9k_mad_c4.lua
ENT.Type="anim"
ENT.PrintName="Explosive C4"
ENT.Author="Worshipper"
ENT.Contact="Josephcadieux@hotmail.com"
ENT.Purpose=""
ENT.Instructions=""
ENT.Spawnable=false
ENT.AdminOnly=true
ENT.DisableDuplicator=true
ENT.CanTool=false

function ENT:SetupDataTables()
self:DTVar("Int",0,"Timer")
end

function ENT:Initialize()
self.C4CountDown=self:GetDTInt(0)
self:CountDown()
end

function ENT:CountDown()
if self.C4CountDown>1 then
 self:EmitSound("C4.PlantSound")

self.C4CountDown=self.C4CountDown - 1

 timer.Create("m9kC4CountDown".. self:EntIndex(),1,0,function()
self:CountDown()
end)
else
 self.C4CountDown=0
 timer.Remove("m9kC4CountDown".. self:EntIndex())
end
end

function ENT:OnRemove()
timer.Remove("m9kC4CountDown".. self:EntIndex())
end
















































































 do
 function ENT:Draw()
self:DrawModel()

local FixAngles=self:GetAngles()
local FixRotation=Vector(0,278.5,0)

FixAngles:RotateAroundAxis(FixAngles:Right(),FixRotation.x)
FixAngles:RotateAroundAxis(FixAngles:Up(),FixRotation.y)
FixAngles:RotateAroundAxis(FixAngles:Forward(),FixRotation.z)

local TargetPos=self:GetPos()+(self:GetUp()*7)+(self:GetRight()*-.5)+(self:GetForward()*1.15)

local m,s=self:FormatTime(self.C4CountDown)

self.Text=string.format("%02d",m).. ":".. string.format("%02d",s)

cam.Start3D2D(TargetPos,FixAngles,.07)
draw.SimpleText(self.Text,"CloseCaption_Normal",31,-22,Color(165,0,0,255),1,1)
cam.End3D2D()
end

 function ENT:FormatTime(seconds)
local m=seconds%604800%86400%3600/ 60
 local s=seconds%604800%86400%3600%60

 return math.floor(m),math.floor(s)
end
end
