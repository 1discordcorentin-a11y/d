-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_gyroscope.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Gyroscope"
ENT.WireDebugName="Gyroscope"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"Out180")
end

 do

 function ENT:Think()
BaseClass.Think(self)

if self:GetModel()=="models/bull/various/gyroscope.mdl"then

 local lineOfNodes=self:WorldToLocal((Vector(0,0,1):Cross(self:GetUp())):GetNormal()+self:GetPos())

self:SetPoseParameter("rot_yaw",math.deg(math.atan2(lineOfNodes[2],lineOfNodes[1])))
self:SetPoseParameter("rot_roll",-math.deg(math.acos(self:GetUp():DotProduct(Vector(0,0,1)))||0))
end

 local ang=self:GetAngles()
if ang.p<0&&!self:GetOut180()then ang.p=ang.p+360 end
 if ang.y<0&&!self:GetOut180()then ang.y=ang.y+360 end
 if ang.r<0&&!self:GetOut180()then ang.r=ang.r+360
 elseif ang.r>180&&self:GetOut180()then ang.r=ang.r - 360 end
 self:ShowOutput(ang.p,ang.y,ang.r)

self:NextThink(CurTime()+0.04)
return true
 end

 function ENT:ShowOutput(p,y,r)
self:SetOverlayText(string.format("Angles = %.3f, %.3f, %.3f",p,y,r))
end

 return
end
