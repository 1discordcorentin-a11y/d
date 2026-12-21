-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_holoemitter.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Holographic Emitter"
ENT.WireDebugName="Holographic Emitter"

do
 local cvar=CreateClientConVar("cl_wire_holoemitter_maxfadetime",5,true,false)
local keeplatest=CreateClientConVar("wire_holoemitter_keeplatestdot","0",true,false)


local matbeam=Material("tripmine_laser")
local matpoint=Material("sprites/gmdm_pickups/light")

function ENT:Initialize()
self.Points={}
self.RBound=Vector(1024,1024,1024)
end

 function ENT:AddPoint(Pos,Local,Color,DieTime,LineBeam,GroundBeam,Size)
if Local~=nil&&Color~=nil&&DieTime~=nil&&LineBeam~=nil&&GroundBeam~=nil&&Size~=nil then

 local point={}
point.Pos=Pos
 point.Local=Local
 point.Color=Color
 point.LineBeam=LineBeam
 point.GroundBeam=GroundBeam
 point.Size=Size

 if DieTime~=0 then
 point.DieTime=CurTime()+DieTime
 end

 point.SpawnTime=CurTime()
self.Points[#self.Points+1]=point
 end
 end

 net.Receive("WireHoloEmitterData",function(netlen)
local ent=net.ReadEntity()
if!IsValid(ent)||!ent.AddPoint then return end
 local syncinterval=net.ReadFloat()
local count=net.ReadUInt(16)
for i=1,count do
 local pos=net.ReadVector()
local lcl=net.ReadBit()~=0
 local color=Color(net.ReadUInt(8),net.ReadUInt(8),net.ReadUInt(8))
local dietime=net.ReadUInt(16)/100
 local linebeam=net.ReadBit()~=0
 local groundbeam=net.ReadBit()~=0
 local size=net.ReadUInt(16)/100
 timer.Simple(i/count*syncinterval,function()
if IsValid(ent)then
 ent:AddPoint(pos,lcl,color,dietime,linebeam,groundbeam,size)
end
 end)
end
 end)

function ENT:Think()
self:NextThink(CurTime())

if self:GetNWBool("Clear",false)==true then
 self.Points={}
return true
 end

 if!next(self.Points)then return true end


 local p=LocalPlayer():GetPos()
self:SetRenderBoundsWS(p - self.RBound,p+self.RBound)

local cvarnum=cvar:GetFloat()

for k=#self.Points,1,-1 do
 local v=self.Points[k]

if k==#self.Points&&keeplatest:GetBool()then continue end

 if v.DieTime then
 v.Color.a=255-(CurTime()-v.SpawnTime)/(v.DieTime-v.SpawnTime)*255

 if v.DieTime<CurTime()then
 table.remove(self.Points,k)

if self.Points[k-1]then self.Points[k-1].LineBeam=false end
 end
 end

 if cvarnum~=0&&v.SpawnTime+cvarnum<CurTime()then
 table.remove(self.Points,k)

if self.Points[k-1]then self.Points[k-1].LineBeam=false end
 end
 end

 return true
 end

 function ENT:Draw()
BaseClass.Draw(self)

local ent=self:GetNWEntity("Link",false)
if!IsValid(ent)then ent=self end

 local forcelocal=false
 if ent:GetClass()=="gmod_wire_hologrid"then
 local temp=ent:GetNWEntity("reference",false)
if IsValid(temp)then
 ent=temp
 forcelocal=true
 end
 end

 local selfpos=ent:GetPos()

local n=#self.Points

 if n==0||self:GetNWBool("Active",true)==false then return end

 for k=1,n do
 local v=self.Points[k]
local Pos=v.Pos

 if v.Local||forcelocal then
 Pos=ent:LocalToWorld(Pos)
end

 if v.GroundBeam then
 render.SetMaterial(matbeam)
render.DrawBeam(
selfpos,
Pos,
v.Size,
0,1,
v.Color
)
end

 if v.LineBeam&&k<n then
 render.SetMaterial(matbeam)

local NextPoint=self.Points[k+1]
local NextPos=NextPoint.Pos
 if NextPoint.Local||forcelocal then
 NextPos=ent:LocalToWorld(NextPos)
end

 render.DrawBeam(
NextPos,
Pos,
v.Size*2,
0,1,
v.Color
)
end

 render.SetMaterial(matpoint)
render.DrawSprite(
Pos,
v.Size,v.Size,
v.Color
)
end
 end

 return
end
