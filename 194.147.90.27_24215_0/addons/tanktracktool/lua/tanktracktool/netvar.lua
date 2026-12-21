-- oink.industries
-- lua source: addons/tanktracktool/lua/tanktracktool/netvar.lua




local tanktracktool=tanktracktool
local net,hook,util,math,string,table,scripted_ents,Entity,IsValid,istable,isfunction=
net,hook,util,math,string,table,scripted_ents,Entity,IsValid,istable,isfunction

tanktracktool.netvar=tanktracktool.netvar||{}
local netvar=tanktracktool.netvar





local netmsg_netvars_edit="tanktracktool_edit"
local netmsg_netvars_data="tanktracktool_sync"
local netmsg_netvars_link="tanktracktool_link"

















































































































































do




 net.Receive(netmsg_netvars_edit,function(len)
local ent=Entity(net.ReadUInt(16))
if!netvar.isValid(ent)||!isfunction(ent.netvar_set)then return end

 local tbl=net.ReadTable()
ent:netvar_set(tbl[1],tbl[2],tbl[3])

if tanktracktool.loud(tanktracktool.loud_edit)then
 tanktracktool.note(string.format("receiving edit\nent: %s\n",tostring(ent)))
end
 end)





net.Receive(netmsg_netvars_data,function(len)
local ent=Entity(net.ReadUInt(16))
if!netvar.isValid(ent)then return end

 local size=net.ReadUInt(32)
local data=net.ReadData(size)

ent.netvar.values=util.JSONToTable(util.Decompress(data))
ent:netvar_callback("netvar_syncData",ent.netvar.values)

if tanktracktool.loud(tanktracktool.loud_data)then
 tanktracktool.note(string.format("receiving data\nent: %s\n",tostring(ent)))
end
 end)





net.Receive(netmsg_netvars_link,function(len)
local ent=Entity(net.ReadUInt(16))
if!netvar.isValid(ent)then return end

 local t=net.ReadTable()

ent.netvar.entities=nil
 ent.netvar.entindex=t
 ent:netvar_callback("netvar_syncLink",ent.netvar.entindex)

if tanktracktool.loud(tanktracktool.loud_link)then
 tanktracktool.note(string.format("receiving link\nent: %s\n",tostring(ent)))
end
 end)






hook.Add("NotifyShouldTransmit","tanktracktool_resync",function(ent,bool)
if bool then
 ent.netvar_syncData=nil
 ent.netvar_syncLink=nil
 end
 end)

hook.Add("OnGamemodeLoaded","tanktracktool_resync",function()
for k,ent in ipairs(ents.GetAll())do
 ent.netvar_syncData=nil
 ent.netvar_syncLink=nil
 end
 end)





function netvar.transmitEdit(ent,name,index,val)
if!netvar.isValid(ent)then return end

 net.Start(netmsg_netvars_edit)
net.WriteUInt(ent:EntIndex(),16)
net.WriteTable({name,index,val})
net.SendToServer()

if tanktracktool.loud(tanktracktool.loud_edit)then
 tanktracktool.note(string.format("sending edit request\nent: %s\nvar: %s\nidx: %s\nval: %s\n",tostring(ent),tostring(name),tostring(index),tostring(newval)))
end
 end





 function netvar.transmitData(ent)
if!netvar.isValid(ent)then return end

 net.Start(netmsg_netvars_data)
net.WriteUInt(ent:EntIndex(),16)
net.SendToServer()

if tanktracktool.loud(tanktracktool.loud_data)then
 tanktracktool.note(string.format("sending data request\nent: %s\n",tostring(ent)))
end
 end





 function netvar.transmitLink(ent,tbl)
if!netvar.isValid(ent)then return end

 net.Start(netmsg_netvars_link)
net.WriteUInt(ent:EntIndex(),16)
net.WriteUInt(tbl&&1||0,2)
if tbl then net.WriteTable(tbl)end
 net.SendToServer()

if tanktracktool.loud(tanktracktool.loud_link)then
 tanktracktool.note(string.format("sending link request\nent: %s\n",tostring(ent)))
end
 end

end





function netvar.isValid(ent)
if!IsValid(ent)then return false end
 if!scripted_ents.IsBasedOn(ent:GetClass(),"base_tanktracktool")then
 if ent:GetClass()~="base_tanktracktool"then return false end
 end
 return true
end

function netvar.canEdit(ent,ply)
if!netvar.isValid(ent)then return false end
 return hook.Run("CanProperty",ply,"tanktracktool",ent)
end

function netvar.canLink(ent,ply)
return hook.Run("CanProperty",ply,"tanktracktool",ent)
end





netvar.sanitizer={}

function netvar.sanitizer.bool(value,data)
return tobool(value)&&1||0
end

function netvar.sanitizer.instance(value,data)
value=math.floor(math.abs((tonumber(value||0)||0)+0.5))
if value>data.max then value=data.max elseif value<data.min then value=data.min end
 return value
end

function netvar.sanitizer.int(value,data)
value=math.floor(math.abs((tonumber(value||0)||0)+0.5))
if data.max&&value>data.max then value=data.max elseif data.min&&value<data.min then value=data.min end
 return value
end

function netvar.sanitizer.float(value,data)
value=tonumber(value||0)||0
 if data.max&&value>data.max then value=data.max elseif data.min&&value<data.min then value=data.min end
 return value
end

function netvar.sanitizer.string(value,data)
if data.numeric then value=tostring(tonumber(value||0)||0)else value=tostring(value||"")||""end
 if string.len(value)<255 then return value else return string.sub(value,1,255)end
end

function netvar.sanitizer.color(value,data)
local col=string.ToColor(netvar.sanitizer.string(value,data))
return string.format("%d %d %d %d",col.r,col.g,col.b,col.a)
end

function netvar.sanitizer.combo(value,data)
value=netvar.sanitizer.string(value,data)
if istable(data.values)then
 return data.values[value]&&value||data.def||""
end
 return value||data.def||""
end

function netvar.sanitizer.array(value,data)
if!istable(value)then value={}end

 local t={}

for i=1,data.count do
 t[i]=netvar.sanitizer.string(value[i],data)||""
end

 return t
end

function netvar.sanitizer.vector(value,data,angle)
value=angle&&Angle(value)||Vector(value)

if data.max then
 if value.x>data.max.x then value.x=data.max.x end
 if value.y>data.max.y then value.y=data.max.y end
 if value.z>data.max.z then value.z=data.max.z end
 end
 if data.min then
 if value.x<data.min.x then value.x=data.min.x end
 if value.y<data.min.y then value.y=data.min.y end
 if value.z<data.min.z then value.z=data.min.z end
 end

 if data.normalize then value:Normalize()end

 return value
end

function netvar.sanitizer.angle(value,data)
return netvar.sanitizer.vector(value,data,true)
end





function netvar.new()
local meta={data={s={},n={}}}

function meta:category(name)
self.data.category=name
 self.data.subcategory=nil
 end

 function meta:subcategory(name)
self.data.subcategory=name
 end

 function meta:get(name)
return self.data.n[self.data.s[name]]
end

 function meta:getparent(name)
return self:get(name).parent
 end

 function meta:exists(name)
return self:get(name)~=nil
 end

 function meta:type(name)
return self:get(name).type
 end

 function meta:var(name,type,data)
type=string.lower(type)
data=data||{}
data.id=name
 data.type=type

 do
 data.category=self.data.category
 data.subcategory=self.data.subcategory




 end

 assert(!self:exists(name),"pre-existing variable name")
assert(netvar.sanitizer[type]~=nil,"non-existing variable type")

local t=table.insert(self.data.n,{name=name,type=type,data=data||{}})
self.data.s[name]=t
 return self.data.n[t]
end

 function meta:subvar(name,parent,type,data)
type=string.lower(type)
data=data||{}
data.id=name
 data.type=type

 do
 data.category=self.data.category
 data.subcategory=self.data.subcategory




 end

 assert(!self:exists(name),"pre-existing variable name")
assert(netvar.sanitizer[type]~=nil,"non-existing variable type")
assert(type~="instance","subvars cannot be Instance type")
assert(self:exists(parent),"non-existing parent variable")
assert(self:type(parent)=="instance","subvar parents must be Instance type")

local t=table.insert(self.data.n,{name=name,parent=self:get(parent),type=type,data=data||{}})
self.data.s[name]=t
 return self.data.n[t]
end

 return meta
end

function netvar.install(ent,install,default,restore)
if!netvar.isValid(ent)||!istable(install)then return end
 if!istable(restore)then restore=nil end
 if!istable(default)then default=nil end

 ent.netvar={entindex={},values={},variables=install}

for k,var in ipairs(ent.netvar.variables.data.n)do
 local def=var.data.def

 if!var.parent then
 local val=def
 if!restore&&(default&&default[var.name]~=nil)then
 val=default[var.name]
end
 if restore&&restore[var.name]~=nil then
 val=restore[var.name]
end
 ent.netvar.values[var.name]=netvar.sanitizer[var.type](val,var.data)
else
 ent.netvar.values[var.name]={}
local parent=ent.netvar.variables:getparent(var.name)
for index=1,parent.data.max do
 local val=def
 if!restore&&(default&&istable(default[var.name])&&default[var.name][index]~=nil)then
 val=default[var.name][index]
end
 if restore&&istable(restore[var.name])then val=restore[var.name][index]end
 ent.netvar.values[var.name][index]=netvar.sanitizer[var.type](val,var.data)
end
 end
 end





end

function netvar.setVar(ent,name,index,newval,forceUpdate)
if!netvar.isValid(ent)then return end

 local var=ent.netvar.variables:get(name)
if!var then return end

 local newval=netvar.sanitizer[var.type](newval,var.data)
local oldval

 if index then
 if istable(ent.netvar.values[name])&&ent.netvar.values[name][index]~=nil then
 oldval=ent.netvar.values[name][index]
ent.netvar.values[name][index]=newval
 else
 return false
 end
 else
 oldval=ent.netvar.values[name]
ent.netvar.values[name]=newval
 end

 local diff=oldval~=newval








 ent:netvar_callback("netvar_set",name,index,newval,diff)

return name,index,newval,diff
end

function netvar.getVar(ent,name,index)
if!netvar.isValid(ent)then return end

 local var=ent.netvar.variables:get(name)
if!var then return end

 if index then
 if istable(ent.netvar.values[name])&&ent.netvar.values[name][index]~=nil then
 return ent.netvar.values[name][index]
end
 return
 end

 return ent.netvar.values[name]
end







































































































do
 function netvar.addToolLink(e,n1,f1,h1)
if!isstring(n1)then return end
 if!e.tanktracktool_linkData then e.tanktracktool_linkData={}end

 table.insert(e.tanktracktool_linkData,{
name=n1,

tool_filter=isfunction(f1)&&f1||nil,
tool_hud=isfunction(h1)&&h1||nil,
})
end

 function netvar.addToolLinks(e,n1,f1,h1,n2,f2,h2)
if!isstring(n1)then return end
 if!isstring(n2)then return end
 if!e.tanktracktool_linkData then e.tanktracktool_linkData={}end

 table.insert(e.tanktracktool_linkData,{
istable=true,
{
name=n1,
tool_filter=isfunction(f1)&&f1||nil,
tool_hud=isfunction(h1)&&h1||nil,
},
{
name=n2,
tool_filter=isfunction(f2)&&f2||nil,
tool_hud=isfunction(h2)&&h2||nil,
},
})
end
end
