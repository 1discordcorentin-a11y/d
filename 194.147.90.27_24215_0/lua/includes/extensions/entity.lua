-- oink.industries
-- lua source: lua/includes/extensions/entity.lua

local meta=FindMetaTable("Entity")


if!meta then return end

function meta:SetSpawnFlags(flags)
self:SetKeyValue("spawnflags",flags)
end

function meta:AddSpawnFlags(flags)
self:SetKeyValue("spawnflags",bit.bor(self:GetSpawnFlags(),flags))
end

function meta:RemoveSpawnFlags(flags)
self:SetKeyValue("spawnflags",bit.band(self:GetSpawnFlags(),bit.bnot(flags)))
end

function meta:GetShouldPlayPickupSound()
return self.m_bPlayPickupSound||false
end

function meta:SetShouldPlayPickupSound(bPlaySound)
self.m_bPlayPickupSound=tobool(bPlaySound)||false
end




function meta:__index(key)




local val=meta[ key]
if val!=nil then return val end




 local tab=meta.GetTable(self)
if tab then
 local tabval=tab[ key]
if tabval!=nil then return tabval end
 end





 if key=="Owner"then return meta.GetOwner(self)end

 return nil

end




function meta:GetVar(name,default)

local Val=self:GetTable()[ name]
if Val==nil then return default end

 return Val

end






















function meta:IsConstrained()

do return self:GetNWBool("IsConstrained")end
















end




function meta:SetVar(name,value)

self:GetTable()[ name]=value

end






function meta:CallOnRemove(name,func,...)

local mytable=self:GetTable()
mytable.OnDieFunctions=mytable.OnDieFunctions||{}

mytable.OnDieFunctions[ name]={Name=name,Function=func,Args={...}}

end





function meta:RemoveCallOnRemove(name)

local mytable=self:GetTable()
mytable.OnDieFunctions=mytable.OnDieFunctions||{}
mytable.OnDieFunctions[ name]=nil

end




local function DoDieFunction(ent)

if!ent.OnDieFunctions then return end

 for name,data in pairs(ent.OnDieFunctions)do


 if data&&data.Function then

 ProtectedCall(data.Function,ent,unpack(data.Args))

end

 end

end

hook.Add("EntityRemoved","DoDieFunction",DoDieFunction)

function meta:PhysWake()

local phys=self:GetPhysicsObject()
if!IsValid(phys)then return end

 phys:Wake()

end


function meta:GetColor()

return Color(self:GetColor4Part())

end

function meta:SetColor(col)


if!col then
 return self:SetColor4Part(255,255,255,255)
end

 self:SetColor4Part(col.r,col.g,col.b,col.a)

end

function meta:GetChildBones(bone)

local bonecount=self:GetBoneCount()
if bonecount==0||bonecount<bone then return end

 local bones={}

for k=0,bonecount - 1 do
 if self:GetBoneParent(k)!=bone then continue end
 table.insert(bones,k)
end

 return bones

end

function DTVar_ReceiveProxyGL(ent,name,id,val)
if ent.CallDTVarProxies then
 ent:CallDTVarProxies(name,id,val)
end
end

function meta:InstallDataTable()

self.dt={}
local typetable={}
local datatable={}
local keytable={}
local dtmeta={}
local editing={}

dtmeta.__index=function(ent,key)

local dt=datatable[ key]
if dt==nil then return end

 return dt.GetFunc(self,dt.index,key)

end

 dtmeta.__newindex=function(ent,key,value)

local dt=datatable[ key]
if dt==nil then return end

 dt.SetFunc(self,dt.index,value)

end

 local function FindUnusedIndex(typename)

local tbl=typetable[ typename]
if!tbl then return 0 end

 for i=0,31 do
 if!tbl[i]then return i end
 end

 end

 self.IsDTVarSlotUsed=function(ent,typename,index)

local tbl=typetable[ typename]
if!tbl||!tbl[index]then return false end
 return true

 end

 self.DTVar=function(ent,typename,index,name)

if isstring(index)&&!name then
 name=index
 index=FindUnusedIndex(typename)
elseif!index&&isstring(name)then
 index=FindUnusedIndex(typename)
end

 local SetFunc=ent[ "SetDT".. typename]
local GetFunc=ent[ "GetDT".. typename]

if!SetFunc||!GetFunc then
 MsgN("Couldn't addvar ",name," - type ",typename," is invalid!")
return
 end

 local data={
index=index,
name=name,
SetFunc=SetFunc,
GetFunc=GetFunc,
typename=typename,
Notify={}
}

typetable[ typename]=typetable[ typename]||{}
typetable[ typename][ index]=data
 datatable[ name]=data

 return data

 end




 self.GetEditingData=function()
return editing
 end




 self.SetupEditing=function(ent,name,keyname,data)

if!data then return end

 if!data.title then data.title=name end

 editing[ keyname]=data

 end

 self.SetupKeyValue=function(ent,keyname,kvtype,setfunc,getfunc,other_data)

keyname=keyname:lower()

keytable[ keyname]={
KeyName=keyname,
Set=setfunc,
Get=getfunc,
Type=kvtype
}

if other_data then

 table.Merge(keytable[ keyname],other_data)

end

 end

 local CallProxies=function(ent,tbl,name,oldval,newval)

for i=1,#tbl do
 tbl[ i](ent,name,oldval,newval)
end

 end

 self.CallDTVarProxies=function(ent,typename,index,newVal)

local t=typetable[ typename]&&typetable[ typename][ index]||nil
 if t then
 CallProxies(ent,t.Notify,t.name,t.GetFunc(ent,index),newVal)
end

 end

 self.NetworkVar=function(ent,typename,index,name,other_data)

if isstring(index)&&(istable(name)||!name)then
 other_data=name
 name=index
 index=FindUnusedIndex(typename)
elseif!index&&isstring(name)then
 index=FindUnusedIndex(typename)
end

 local t=ent.DTVar(ent,typename,index,name)


ent[ "Set".. name]=function(selfent,value)
CallProxies(ent,t.Notify,name,t.GetFunc(ent,index),value)
t.SetFunc(ent,index,value)
end

 ent[ "Get".. name]=function(selfent)
return t.GetFunc(ent,index)
end

 if!other_data then return end



 if other_data.KeyName then
 ent:SetupKeyValue(other_data.KeyName,typename,ent[ "Set".. name],ent[ "Get".. name],other_data)
ent:SetupEditing(name,other_data.KeyName,other_data.Edit)
end

 end





 self.NetworkVarNotify=function(ent,name,func)

if!datatable[ name]then error("calling NetworkVarNotify on missing network var ".. name)end

 table.insert(datatable[ name].Notify,func)

end





 self.NetworkVarElement=function(ent,typename,index,element,name,other_data)

if isstring(index)&&isstring(element)then
 other_data=name
 name=element
 element=index
 index=FindUnusedIndex(typename)
elseif!index&&isstring(name)then
 index=FindUnusedIndex(typename)
end

 local t=ent.DTVar(ent,typename,index,name)
t.element=element

 ent[ "Set".. name]=function(selfent,value)
local old=t.GetFunc(selfent,index)
old[ element]=value
 t.SetFunc(selfent,index,old)
end

 ent[ "Get".. name]=function(selfent)
return t.GetFunc(selfent,index)[ element]
end

 if!other_data then return end



 if other_data.KeyName then
 ent:SetupKeyValue(other_data.KeyName,"float",ent[ "Set".. name],ent[ "Get".. name],other_data)
ent:SetupEditing(name,other_data.KeyName,other_data.Edit)
end

 end

 self.SetNetworkKeyValue=function(ent,key,value)

key=key:lower()

local k=keytable[ key]
if!k then return end

 local v=util.StringToType(value,k.Type)
if v==nil then return end

 k.Set(ent,v)
return true

 end

 self.SetNetworkVarsFromMapInput=function(ent,name,data)

name=name:lower()
if!string.StartsWith(name,"set")then return end

 name=string.sub(name,4)
if name==""then return end


 local k=keytable[ name]
if!k||!k.Edit then return end

 local v=util.StringToType(data,k.Type)
if v==nil then return end


 if k.Edit.type=="VectorColor"then
 v=v/ 255
 end

 k.Set(ent,v)
return true

 end

 self.GetNetworkKeyValue=function(ent,key)

key=key:lower()

local k=keytable[ key]
if!k then return end

 return k.Get(ent)

end




 self.GetNetworkVars=function(ent)

local dt={}

for k,v in pairs(datatable)do


 if v.typename=="Entity"then continue end

 if v.element then
 dt[ k]=v.GetFunc(ent,v.index)[ v.element]
else
 dt[ k]=v.GetFunc(ent,v.index)
end

 end




 if table.IsEmpty(dt)then return nil end

 return dt

 end




 self.RestoreNetworkVars=function(ent,tab)

if!tab then return end


 for k,v in pairs(datatable)do


 if tab[ k]==nil then continue end


 if v.element&&(isangle(tab[ k])||isvector(tab[ k]))then
 tab[ k]=tab[ k][ v.element]
end


 if ent[ "Set".. k]then
 ent[ "Set".. k](ent,tab[ k])
else
 v.SetFunc(ent,v.index,tab[ k])
end

 end

 end

 setmetatable(self.dt,dtmeta)













self.EditValue=function(ent,variable,value)

if!isstring(variable)then return end
 if!isstring(value)then return end





 do

 net.Start("editvariable")
net.WriteEntity(ent)
net.WriteString(variable)
net.WriteString(value)
net.SendToServer()

end










 end

end





































function meta:SetNetworked2VarProxy(name,func)

if!self.NWVarProxies then
 self.NWVarProxies={}
end

 self.NWVarProxies[ name]=func

end

function meta:GetNetworked2VarProxy(name)

if self.NWVarProxies then
 local func=self.NWVarProxies[ name]
if isfunction(func)then
 return func
 end
 end

 return nil

end

meta.SetNW2VarProxy=meta.SetNetworked2VarProxy
meta.GetNW2VarProxy=meta.GetNetworked2VarProxy

hook.Add("EntityNetworkedVarChanged","NetworkedVars",function(ent,name,oldValue,newValue)

if ent.NWVarProxies then
 local func=ent.NWVarProxies[ name]

if isfunction(func)then
 func(ent,name,oldValue,newValue)
end
 end

end)




local vehicle=FindMetaTable("Vehicle")








function vehicle:SetVehicleClass(s)

self:SetDTString(3,s)

end

function vehicle:GetVehicleClass()

return self:GetDTString(3)

end

function vehicle:SetThirdPersonMode(b)

self:SetDTBool(3,b)

end

function vehicle:GetThirdPersonMode()

return self:GetDTBool(3)

end

function vehicle:SetCameraDistance(dist)

self:SetDTFloat(3,dist)

end

function vehicle:GetCameraDistance()

return self:GetDTFloat(3)

end
