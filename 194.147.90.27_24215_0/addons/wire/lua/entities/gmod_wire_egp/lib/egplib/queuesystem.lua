-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/egplib/queuesystem.lua



local EGP=E2Lib.EGP

EGP.Queue=WireLib.RegisterPlayerTable()

function EGP:AddQueueObject(Ent,ply,Function,Object)
if!self.Queue[ply]then self.Queue[ply]={}end
 local n=#self.Queue[ply]
if n>0 then
 local LastItem=self.Queue[ply][n]
if LastItem.Ent==Ent&&LastItem.Action=="Object"then
 for k,v in ipairs(LastItem.Args[1])do
 if v.index==Object.index&&!v.remove then
 if Object.remove then
 LastItem.Args[1][k]=Object
 elseif v.ID~=Object.ID then
 if v.OnRemove then v:OnRemove()end
 local Obj=table.Copy(EGP.Objects[Object.ID])
Obj:Initialize(Object:DataStreamInfo())
Obj.index=v.index
 LastItem.Args[1][k]=Obj
 else
 v:EditObject(Object:DataStreamInfo())
end
 return
 end
 end

 LastItem.Args[1][#LastItem.Args[1]+1]=Object
 else
 self:AddQueue(Ent,ply,Function,"Object",{Object})
end
 else
 self:AddQueue(Ent,ply,Function,"Object",{Object})
end
end

function EGP:AddQueue(Ent,ply,Function,Action,...)
if!self.Queue[ply]then self.Queue[ply]={}end
 local n=#self.Queue[ply]
if n>0 then
 local LastItem=self.Queue[ply][n]
if LastItem.Ent==Ent&&LastItem.Action==Action then
 return
 end
 end
 self.Queue[ply][n+1]={Action=Action,Function=Function,Ent=Ent,Args={...}}
end

function EGP:InsertQueueObjects(Ent,ply,Function,Objects)
if!self.Queue[ply]then self.Queue[ply]={}end
 local n=#self.Queue[ply]
if n>0 then
 local FirstItem=self.Queue[ply][1]
if FirstItem.Ent==Ent&&FirstItem.Action=="Object"then
 local Args=FirstItem.Args
 for k,v in ipairs(Objects)do
 table.insert(Args,v)
end
 else
 self:InsertQueue(Ent,ply,Function,"Object",Objects)
end
 else
 self:InsertQueue(Ent,ply,Function,"Object",Objects)
end
end

function EGP:InsertQueue(Ent,ply,Function,Action,...)
if!self.Queue[ply]then self.Queue[ply]={}end
 table.insert(self.Queue[ply],1,{Action=Action,Function=Function,Ent=Ent,Args={...}})
end

function EGP:GetNextItem(ply)
if!self.Queue[ply]then return false end
 if#self.Queue[ply]<=0 then return false end
 return table.remove(self.Queue[ply],1)
end

local AlreadyChecking=0

function EGP:SendQueueItem(ply)
local NextAction=self:GetNextItem(ply)
if NextAction~=false then
 local Func=NextAction.Function
 local Ent=NextAction.Ent
 local Args=NextAction.Args
 if Args&&#Args>0 then
 Func(Ent,ply,unpack(Args))
else
 Func(Ent,ply)
end

 if CurTime()~=AlreadyChecking then
 AlreadyChecking=CurTime()


local Items=self:GetQueueItemsForScreen(ply,Ent)
if Items&&#Items==0 then
 EGP.RunByEGPQueue=1
 EGP.RunByEGPQueue_Ent=Ent
 EGP.RunByEGPQueue_ply=ply
 for k,v in ipairs(ents.FindByClass("gmod_wire_expression2"))do
 local context=v.context
 if context then
 local owner=context.player

 if E2Lib.isFriend(ply,owner)&&context.data&&context.data.EGP&&context.data.EGP.RunOnEGP&&context.data.EGP.RunOnEGP[Ent]==true then
 v:Execute()
end
 end
 end
 EGP.RunByEGPQueue_ply=nil
 EGP.RunByEGPQueue_Ent=nil
 EGP.RunByEGPQueue=nil
 end
 end
 end
end

timer.Create("EGP_Queue_Process",1,0,function()
local removetab={}
for ply,tab in pairs(EGP.Queue)do
 if IsValid(ply)then
 EGP:SendQueueItem(ply)
else
 removetab[ply]=true
 end
 end
 for ply in pairs(removetab)do EGP.Queue[ply]=nil end
end)

function EGP:GetQueueItemsForScreen(ply,Ent)
if!self.Queue[ply]then return{}end
 local ret={}
for k,v in ipairs(self.Queue[ply])do
 if v.Ent==Ent then
 table.insert(ret,v)
end
 end
 return ret
end
