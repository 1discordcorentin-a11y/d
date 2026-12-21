-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_oscilloscope.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Oscilloscope"
ENT.WireDebugName="Oscilloscope"

do

 function ENT:SendData()
net.Start("wire_interactiveprop_action")

local data=WireLib.GetInteractiveModel(self:GetModel()).widgets
 net.WriteEntity(self)
for i=1,#data do
 net.WriteFloat(self.InteractiveData[i])
end
 net.SendToServer()
end

 function ENT:GetPanel()
if!self.IsInteractive then return end
 local data=WireLib.GetInteractiveModel(self:GetModel())
return WireLib.GetInteractiveWidgetBody(self,data)
end


 function ENT:AddButton(id,button)
if!self.IsInteractive then return end
 self.Buttons[id]=button
 end

 function ENT:Initialize()
self.GPU=WireGPU(self)


self.InteractiveData={}
self.LastButtons={}
self.Buttons={}
local interactive_model=WireLib.GetInteractiveModel(self:GetModel())
self.IsInteractive=false
 if interactive_model then
 self.IsInteractive=true
 for i=1,#WireLib.GetInteractiveModel(self:GetModel()).widgets do
 self.InteractiveData[i]=0
 end
 end

 self.Nodes={}
end

 function ENT:OnRemove()
self.GPU:Finalize()
BaseClass.OnRemove(self)
end

 function ENT:GetNodeList()
return self.Nodes
 end

 function ENT:AddNode(x,y)
self.Nodes[#self.Nodes+1]={
X=x,
Y=y
}

if#self.Nodes>self:GetNWFloat("Length",50)then
 for i=#self.Nodes,self:GetNWFloat("Length",50),-1 do
 table.remove(self.Nodes,1)
end
 end
 end

 net.Receive("wire_oscilloscope_send_node",function(length)
local ent=net.ReadEntity()
local x=net.ReadFloat()
local y=net.ReadFloat()

if IsValid(ent)&&ent.AddNode then
 ent:AddNode(x,y)
end
 end)

function ENT:Draw(flags)
self:DrawModel(flags)

local length=self:GetNWFloat("Length",50)
local r,g,b=self:GetNWFloat("R"),self:GetNWFloat("G"),self:GetNWFloat("B")
if r==0&&g==0&&b==0 then g=200 end

 self.GPU:RenderToGPU(function()
surface.SetDrawColor(10,20,5,255)
surface.DrawRect(0,0,1024,1024)

local nodes=self:GetNodeList()
for i=1,length do
 local i_next=i+1
 if!nodes[i_next]then continue end

 local nx1=nodes[i].X*512+512
 local ny1=-nodes[i].Y*512+512
 local nx2=nodes[i_next].X*512+512
 local ny2=-nodes[i_next].Y*512+512

 if(nx1-nx2)*(nx1-nx2)+(ny1-ny2)*(ny1-ny2)<512*512 then
 local a=math.max(1,3.75-(3*i)/length)^1.33
 local a2=math.max(1,a/2)

for i=-3,3 do
 surface.SetDrawColor(r/a,g/a,b/a,255)
surface.DrawLine(nx1,ny1+i,nx2,ny2+i)
surface.SetDrawColor(r/a,g/a,b/a,255)
surface.DrawLine(nx1+i,ny1,nx2+i,ny2)
end

 surface.SetDrawColor(r/a2,g/a2,b/a2,255)
surface.DrawLine(nx1,ny1,nx2,ny2)
end
 end

 surface.SetDrawColor(30,120,10,255)
surface.DrawLine(0,256,1024,256)
surface.DrawLine(0,768,1024,768)
surface.DrawLine(256,0,256,1024)
surface.DrawLine(768,0,768,1024)

surface.SetDrawColor(180,200,10,255)
surface.DrawLine(0,512,1024,512)
surface.DrawLine(512,0,512,1024)
end)

self.GPU:Render()
Wire_Render(self)
end

 return
end
