-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/egplib/transmitreceive.lua



local EGP=E2Lib.EGP

local hasObject
EGP.HookPostInit(function()
hasObject=EGP.HasObject
end)



















































































































































































































































































































































































do
 function EGP:Receive(netlen)
local Ent=net.ReadEntity()
if!self:ValidEGP(Ent)||!Ent.RenderTable then return end

 local Action=net.ReadString()
if Action=="ClearScreen"then
 Ent.RenderTable={}
Ent:EGP_Update()
elseif Action=="SaveFrame"then
 local ply=net.ReadEntity()
local FrameName=net.ReadString()
EGP:SaveFrame(ply,Ent,FrameName)
elseif Action=="LoadFrame"then
 local ply=net.ReadEntity()
local FrameName=net.ReadString()
EGP:LoadFrame(ply,Ent,FrameName)
Ent:EGP_Update()
elseif Action=="SetText"then
 local index=net.ReadInt(16)
local text=net.ReadString()
local bool,_,v=hasObject(Ent,index)
if bool then
 if v:Set("text",text)then Ent:EGP_Update()end
 end
 elseif Action=="AddText"then
 local index=net.ReadInt(16)
local text=net.ReadString()
local bool,_,v=hasObject(Ent,index)
if bool then
 if v:Set("text",v.text .. text)then Ent:EGP_Update()end
 end
 elseif Action=="SetVertex"then
 local index=net.ReadInt(16)
local bool,_,v=hasObject(Ent,index)
if bool then
 local vertices={}

if v.HasUV then
 for i=1,net.ReadUInt(8)do
 local x,y,u,_v=net.ReadInt(16),net.ReadInt(16),net.ReadFloat(),net.ReadFloat()
vertices[i]={x=x,y=y,u=u,v=_v}
end
 else
 for i=1,net.ReadUInt(8)do
 local x,y=net.ReadInt(16),net.ReadInt(16)
vertices[i]={x=x,y=y}
end
 end

 if v:EditObject({vertices=vertices})then Ent:EGP_Update()end
 end
 elseif Action=="AddVertex"then
 local index=net.ReadInt(16)
local bool,_,v=hasObject(Ent,index)
if bool then
 local vertices=table.Copy(v.vertices)

if v.HasUV then
 for i=1,net.ReadUInt(8)do
 local x,y,u,_v=net.ReadInt(16),net.ReadInt(16),net.ReadFloat(),net.ReadFloat()
vertices[#vertices+1]={x=x,y=y,u=u,v=_v}
end
 else
 for i=1,net.ReadUInt(8)do
 local x,y=net.ReadInt(16),net.ReadInt(16)
vertices[#vertices+1]={x=x,y=y}
end
 end

 if v:Set("vertices",vertices)then Ent:EGP_Update()end
 end
 elseif Action=="EditFiltering"then
 if Ent.GPU then
 Ent.GPU.texture_filtering=net.ReadUInt(2)||TEXFILTER.ANISOTROPIC
 end
 elseif Action=="ReceiveObjects"then
 local order_was_changed=false

 for i=1,net.ReadUInt(16)do
 local index=net.ReadInt(16)
if index==0 then break end

 local ID=net.ReadUInt(8)

if ID==0 then
 local bool,k,v=hasObject(Ent,index)
if bool then
 if v.OnRemove then v:OnRemove()end


 for k2,v2 in pairs(Ent.RenderTable)do
 if v2.parent&&v.index&&v2.parent==v.index then
 EGP:UnParent(Ent,v2)
end
 end

 table.remove(Ent.RenderTable,k)
end
 else


 local ChangeOrder_To=net.ReadInt(16)
local ChangeOrder_Dir
 if ChangeOrder_To~=0 then
 ChangeOrder_Dir=net.ReadInt(3)
end

 local current_obj
 local bool,k,v=hasObject(Ent,index)
if bool then
 if v.ID~=ID then
 if v.OnRemove then v:OnRemove()end
 local Obj=table.Copy(EGP.Objects[ID])
local data=Obj:Receive()
Obj:Initialize(data)
Obj.index=index
 Ent.RenderTable[k]=Obj
 if Obj.OnCreate then Obj:OnCreate()end

 current_obj=Obj
 else
 v:EditObject(v:Receive())


if v.parent&&v.parent~=0 then
 EGP:AddParentIndexes(v)
end

 current_obj=v
 end

 v.res=nil
 else
 local Obj=table.Copy(EGP.Objects[ID])
Obj:Initialize(Obj:Receive())
Obj.index=index
 if Obj.OnCreate then Obj:OnCreate()end
 Ent.RenderTable[#Ent.RenderTable+1]=Obj

 current_obj=Obj
 end


 if ChangeOrder_To~=0 then
 order_was_changed=true
 current_obj.ChangeOrder={target=ChangeOrder_To,dir=ChangeOrder_Dir}
end
 end
 end



 if order_was_changed then
 EGP.PerformReorder(Ent)
end

 Ent:EGP_Update()
end
 end
 net.Receive("EGP_Transmit_Data",function(netlen)EGP:Receive(netlen)end)

end



































































































































do
 function EGP:ReceiveDataStream(decoded)
local Ent=decoded.Ent
 local Objects=decoded.Objects

 if self:ValidEGP(Ent)then
 Ent.RenderTable={}
if Ent.GPU then
 Ent.GPU.texture_filtering=decoded.Filtering||TEXFILTER.ANISOTROPIC
 end
 for _,v in pairs(Objects)do
 local Obj=table.Copy(EGP.Objects[v.ID])
Obj:Initialize(v.Settings)

if Obj.parent&&Obj.parent~=0 then
 self:AddParentIndexes(Obj)
end
 Obj.index=v.index
 table.insert(Ent.RenderTable,Obj)
end
 Ent:EGP_Update()
end

 if decoded.IsLastScreen then
 LocalPlayer():ChatPrint("[EGP] Received EGP object reload. ".. decoded.IsLastScreen .. " screens' objects were reloaded.")
end
 end

 net.Receive("EGP_Request_Transmit",function(len,ply)
local amount=net.ReadUInt(16)
local data=net.ReadData(amount)
local tbl=WireLib.von.deserialize(util.Decompress(data,60000))
EGP:ReceiveDataStream(tbl)
end)
end
