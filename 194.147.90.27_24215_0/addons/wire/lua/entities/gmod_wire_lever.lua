-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_lever.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Analog Lever"
ENT.WireDebugName="Lever"

function ENT:CalcAngle(shootPos,shootDir)
local myPos=self:GetPos()
local right=self:GetRight()

local planeHitPos=self:WorldToLocal(shootPos+shootDir*((myPos - shootPos):Dot(right)/ shootDir:Dot(right)))

self.Ang=math.Clamp(math.deg(math.atan2(planeHitPos[1],planeHitPos[3])),-45,45)
end

 do

 function ENT:Initialize()
self.RBMin,self.RBMax=self:GetRenderBounds()
self.RBMin:Add(Vector(-30,0,0))
self.RBMax:Add(Vector(30,0,60))
end

 function ENT:Draw()
if!IsValid(self.csmodel)then
 self.csmodel=ClientsideModel("models/props_wasteland/tram_lever01.mdl",RENDERGROUP_BOTH)
self.csmodel:SetParent(self)
self.NextRBUpdate=0
 end


 self.User=self:GetNWEntity("User",NULL)
if IsValid(self.User)then
 self:CalcAngle(self.User:GetShootPos(),self.User:GetAimVector())
else
 self.Ang=self:GetNWFloat("Ang",0)
end

 local lever_ang=Angle(self.Ang,0,0)
local ang=self:LocalToWorldAngles(lever_ang)
local pos=self:LocalToWorld(lever_ang:Up()*21)

render.Model({
model=self.csmodel:GetModel(),
pos=pos,
angle=ang
},self.csmodel)

BaseClass.Draw(self)
end

 function ENT:Think()
if CurTime()>=(self.NextRBUpdate||0)then
 self.NextRBUpdate=CurTime()+10
 self:SetRenderBounds(self.RBMin,self.RBMax)
end

 local isClicking=LocalPlayer():KeyDown(IN_USE)||LocalPlayer():KeyDown(IN_ATTACK)
if isClicking&&!self.wasClicking&&IsValid(self.csmodel)then
 local aimPos=LocalPlayer():GetShootPos()
if aimPos:DistToSqr(self:GetPos())<100^2 then
 local rayPos=util.IntersectRayWithOBB(
aimPos,
LocalPlayer():GetAimVector()*100,
self.csmodel:GetPos(),
self.csmodel:GetAngles(),
self.csmodel:OBBMins()- Vector(2,2,2),
self.csmodel:OBBMaxs()+Vector(2,2,2)
)
if rayPos then
 net.Start("wire_lever_activate")
net.WriteEntity(self)
net.SendToServer()
end
 end
 end
 self.wasClicking=isClicking


 end






























































































































































































end
