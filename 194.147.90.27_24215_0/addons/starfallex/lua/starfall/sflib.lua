-- oink.industries
-- lua source: addons/starfallex/lua/starfall/sflib.lua



SF.Modules={}
SF.Types={}
SF.Libraries={}
SF.ResourceCounters={}
SF.Superuser={IsValid=function()return false end,SteamID=function()return "Superuser"end,SteamID64=function()return "Superuser"end}
local dgetmeta=debug.getmetatable
local TypeID=TypeID
local math_Clamp=math.Clamp
local ENT_META,NPC_META,PHYS_META,PLY_META,VEH_META,WEP_META=FindMetaTable("Entity"),FindMetaTable("NPC"),FindMetaTable("PhysObj"),FindMetaTable("Player"),FindMetaTable("Vehicle"),FindMetaTable("Weapon")
local Ent_EntIndex,Ent_Fire,Ent_FollowBone,Ent_GetAngles,Ent_GetAttachment,Ent_GetBonePosition,Ent_GetChildren,Ent_GetClass,Ent_GetCreationID,Ent_GetParent,Ent_GetPos,Ent_GetTable,Ent_IsScripted,Ent_IsValid,Ent_IsWorld,Ent_SetAngles,Ent_SetLocalAngularVelocity,Ent_SetLocalAngles,Ent_SetLocalPos,Ent_SetLocalVelocity,Ent_SetParent,Ent_SetPos=ENT_META.EntIndex,ENT_META.Fire,ENT_META.FollowBone,ENT_META.GetAngles,ENT_META.GetAttachment,ENT_META.GetBonePosition,ENT_META.GetChildren,ENT_META.GetClass,ENT_META.GetCreationID,ENT_META.GetParent,ENT_META.GetPos,ENT_META.GetTable,ENT_META.IsScripted,ENT_META.IsValid,ENT_META.IsWorld,ENT_META.SetAngles,ENT_META.SetLocalAngularVelocity,ENT_META.SetLocalAngles,ENT_META.SetLocalPos,ENT_META.SetLocalVelocity,ENT_META.SetParent,ENT_META.SetPos
local function Ent_IsNPC(ent)return dgetmeta(ent)==NPC_META end
local function Ent_IsPlayer(ent)return dgetmeta(ent)==PLY_META end
local function Ent_IsVehicle(ent)return dgetmeta(ent)==VEH_META end
local function Ent_IsWeapon(ent)return dgetmeta(ent)==WEP_META end

function Ent_SetParent(x,y)Ent_SetParent=ENT_META.SetParent return Ent_SetParent(x,y)end
function Ent_FollowBone(x,y,z)Ent_FollowBone=ENT_META.FollowBone return Ent_FollowBone(x,y,z)end

local Ply_IsSuperAdmin,Ply_Nick,Ply_PrintMessage,Ply_SteamID=PLY_META.IsSuperAdmin,PLY_META.Nick,PLY_META.PrintMessage,PLY_META.SteamID


hook.Add("InitPostEntity","SF_SanitizeTypeMetatables",function()
local function sanitizeTypeMeta(theType,myMeta)
local meta=debug.getmetatable(theType)
if meta then
 for k,v in pairs(meta)do
 if isfunction(v)then
 local myMetaFunc=myMeta&&myMeta[k]
if myMetaFunc then
 meta[k]=function(...)
if SF.runningOps then return myMetaFunc(...)else return v(...)end
 end
 else
 meta[k]=function(...)
if!SF.runningOps then return v(...)end
 end
 end
 elseif istable(v)&&k=="__index"then
 local myMetaFunc=myMeta&&myMeta[k]
if myMetaFunc then
 meta[k]=function(t,k)
if SF.runningOps then return myMetaFunc(t,k)else return rawget(t,k)end
 end
 else
 meta[k]=function(t,k)
if!SF.runningOps then return rawget(t,k)end
 end
 end
 end
 end
 end
 end

 sanitizeTypeMeta(nil)
sanitizeTypeMeta(true)
sanitizeTypeMeta(0)
sanitizeTypeMeta(function()end)
sanitizeTypeMeta(coroutine.create(function()end))

local string_library=SF.SafeStringLib
 local function sf_string_index(self,key)
local val=string_library[key]
if val then
 return val
 else
 local n=tonumber(key)
if n then
 return string_library.sub(self,n,n)
end
 end
 end
 sanitizeTypeMeta("",{__index=sf_string_index})

if!(WireLib&&WireLib.PatchedDuplicator)then
 if WireLib then WireLib.PatchedDuplicator=true end

 local localPos

 local oldSetLocalPos=duplicator.SetLocalPos
 function duplicator.SetLocalPos(pos,...)
localPos=pos
 return oldSetLocalPos(pos,...)
end

 local oldPaste=duplicator.Paste
 function duplicator.Paste(player,entityList,constraintList,...)
local result={oldPaste(player,entityList,constraintList,...)}
local createdEntities,createdConstraints=result[1],result[2]
local data={
EntityList=entityList,ConstraintList=constraintList,
CreatedEntities=createdEntities,CreatedConstraints=createdConstraints,
Player=player,HitPos=localPos,
}
hook.Run("AdvDupe_FinishPasting",{data},1)
return unpack(result)
end
 end
 if CLIENT&&!(WireLib&&WireLib.__old_renderhalos)then
 local old_renderhalos=hook.GetTable().PostDrawEffects.RenderHalos
 if old_renderhalos~=nil then
 hook.Add("PostDrawEffects","RenderHalos",function()
if hook.Run("ShouldDrawHalos")==false then return end

 old_renderhalos()
end)
else
 ErrorNoHalt("RenderHalos detour failed (RenderHalos hook not found)!")
end
 end
end)

local removedHooks=setmetatable({},{__index=function(t,k)local r={}t[k]=r return r end})
hook.Add("EntityRemoved","SF_CallOnRemove",function(ent)
local hooks=removedHooks[ent]
if hooks then
 for k,v in pairs(hooks)do
 if v[1]then v[1](ent)end
 end
 do
 timer.Simple(0,function()
if!Ent_IsValid(ent)then
 for k,v in pairs(hooks)do
 if v[2]then v[2](ent)end
 end
 removedHooks[ent]=nil
 end
 end)


end
 end
end)
function SF.CallOnRemove(ent,key,func,deferedfunc)
removedHooks[ent][key]={func,deferedfunc}
end
function SF.RemoveCallOnRemove(ent,key)
local ret=removedHooks[ent][key]
removedHooks[ent][key]=nil
 if next(removedHooks[ent])==nil then removedHooks[ent]=nil end
 return ret
end





SF.RingQueue={
__index={
push=function(self,item)
if self.writei%self.size+1==self.readi then self:grow()end
 self[self.writei]=item
 self.writei=self.writei%self.size+1
 end,
pop=function(self)
if self.readi==self.writei then return nil end
 local ret=self[self.readi]
self[self.readi]=nil
 self.readi=self.readi%self.size+1
 return ret
 end,
isEmpty=function(self)
return self.readi==self.writei
 end,
front=function(self)
return self[self.readi]
end,
grow=function(self)
if self.writei<self.size then
 for i=self.writei+1,self.size do
 self[i+self.size]=self[i]
self[i]=nil
 end
 self.readi=self.readi+self.size
 end
 self.size=self.size*2
 end,
},
__call=function(t,size)
return setmetatable({readi=1,writei=1,size=size},t)
end
}
setmetatable(SF.RingQueue,SF.RingQueue)

function SF.CvarCallback(cvar,callback,typename,dontInit)
local converter
 if typename=="number"then
 converter=function(x)return tonumber(x)||tonumber(cvar:GetDefault())end
 elseif typename=="string"then
 converter=function(x)return x end
 elseif typename=="boolean"then
 converter=function(x)return tobool(x)end
 else
 error("Unsupported type!")
end
 cvars.RemoveChangeCallback(cvar:GetName(),"sf")
cvars.AddChangeCallback(cvar:GetName(),function(_,_,val)callback(converter(val))end,"sf")
if!dontInit then callback(converter(cvar:GetString()))end
end


function SF.EntityTable(key,destructor,dontwait)
return setmetatable({},{
__newindex=function(t,e,v)
rawset(t,e,v)
if e~=SF.Superuser then
 local function ondestroy()
if t[e]then
 t[e]=nil
 if destructor then destructor(e,v)end
 end
 end
 if SERVER||dontwait then
 SF.CallOnRemove(e,key,ondestroy)
else
 SF.CallOnRemove(e,key,nil,ondestroy)
end
 end
 end
})
end


SF.StructWrapper={
__call=function(p,instance,data,name)
local cache={}
return setmetatable({},{
__index=function(t,k)
if cache[k]then
 return cache[k]
else
 local ret=instance.WrapObject(data[k])
cache[k]=ret
 return ret
 end
 end,
__newindex=function(t,k,v)
cache[k]=v
 end,
__metatable=name,
__tostring=function()return name end,
__printtable=function()
for k,v in pairs(data)do
 if!cache[k]then
 cache[k]=instance.WrapObject(v)
end
 end
 return cache
 end,
})
end
}
setmetatable(SF.StructWrapper,SF.StructWrapper)


SF.BurstObject={
__index={
calc=function(self,obj)
local new=math.min(obj.val+(CurTime()- obj.lasttick)*self.rate,self.max)
obj.val=new
 obj.lasttick=CurTime()
return new
 end,
use=function(self,ply,amount)
local obj=self:get(ply)
local new=self:calc(obj)- amount
 if new<0&&ply~=SF.Superuser then
 SF.Throw("The ".. self.name .." burst limit has been exceeded.",3)
end
 obj.val=new
 end,
check=function(self,ply)
local obj=self:get(ply)
return self:calc(obj)
end,
get=function(self,ply)
if ply~=SF.Superuser&&!Ent_IsValid(ply)then SF.Throw("Invalid starfall user",4)end
 local obj=self.objects[ply]
if!obj then
 obj={
val=self.max,
lasttick=0
}
self.objects[ply]=obj
 end
 return obj
 end,
},
__call=function(p,cvarname,limitname,rate,max,ratehelp,maxhelp,scale)
scale=scale||1

 local t={
name=limitname,
objects=SF.EntityTable("burst"..cvarname)
}

local ratename="sf_"..cvarname.."_burstrate"..(CLIENT&&"_cl"||"")
SF.CvarCallback(CreateConVar(ratename,tostring(rate),FCVAR_ARCHIVE,ratehelp),function(val)t.rate=val*scale end,"number")

local maxname="sf_"..cvarname.."_burstmax"..(CLIENT&&"_cl"||"")
SF.CvarCallback(CreateConVar(maxname,tostring(max),FCVAR_ARCHIVE,maxhelp),function(val)t.max=val*scale end,"number")

return setmetatable(t,p)
end
}
setmetatable(SF.BurstObject,SF.BurstObject)


SF.LimitObject={
__index={
use=function(self,ply,amount)
if ply==SF.Superuser then return end
 if Ent_IsValid(ply)then
 local new=self.counters[ply]+amount
 if new>self.max then
 SF.Throw("The ".. self.name .." limit has been reached. (".. self.max ..")",3)
end
 self.counters[ply]=new
 else
 SF.Throw("Invalid starfall user",3)
end
 end,
checkuse=function(self,ply,amount)
if ply==SF.Superuser then return end
 if Ent_IsValid(ply)then
 if self.counters[ply]+amount>self.max then
 SF.Throw("The ".. self.name .." limit has been reached. (".. self.max ..")",3)
end
 else
 SF.Throw("Invalid starfall user",3)
end
 end,
check=function(self,ply)
if ply==SF.Superuser then return self.max end
 if Ent_IsValid(ply)then
 return self.max - self.counters[ply]
else
 SF.Throw("Invalid starfall user",3)
end
 end,
free=function(self,ply,amount)
if ply==SF.Superuser then return end
 if Ent_IsValid(ply)then
 self.counters[ply]=math_Clamp(self.counters[ply]- amount,0,self.max)
end
 end,
get=function(self,ply)
if ply==SF.Superuser then return 0 end
 if Ent_IsValid(ply)then
 return self.counters[ply]
else
 return 0
 end
 end,
},
__call=function(p,cvarname,limitname,max,maxhelp,scale)
local t={
name=limitname,
counters=SF.EntityTable("limit"..cvarname)
}
getmetatable(t.counters).__index=function(t,k)t[k]=0 return 0 end

 scale=scale||1
 local maxname="sf_"..cvarname.."_max"..(CLIENT&&"_cl"||"")
SF.CvarCallback(CreateConVar(maxname,tostring(max),FCVAR_ARCHIVE,maxhelp),function(val)t.max=val*scale if t.max<0 then t.max=math.huge end end,"number")

return setmetatable(t,p)
end
}
setmetatable(SF.LimitObject,SF.LimitObject)


SF.EntManager={
__index={
register=function(self,instance,ent,onremove)
if self.registryByEnt[ent]then return end
 if self.removeCb then SF.CallOnRemove(ent,self.removeCbName,self.removeCb)end
 self.entsByInstance[instance][ent]=true
 self.registryByEnt[ent]={player=instance.player,instance=instance,onremove=onremove}
self:free(instance.player,-1)
end,
unregister=function(self,ent)
local register=self.registryByEnt[ent]
if!register then return end
 self.registryByEnt[ent]=nil
 if self.removeCb then SF.RemoveCallOnRemove(ent,self.removeCbName)end
 self:free(register.player,1)

if register.instance then
 self.entsByInstance[register.instance][ent]=nil
 end
 if register.onremove then
 register.onremove(ent)
end
 end,
remove=function(self,ent)
self:unregister(ent)
if ent:IsValid()then ent:Remove()end
 end,
clear=function(self,instance)
for ent in pairs(self.entsByInstance[instance])do
 self:remove(ent)
end
 end,
deinitialize=function(self,instance,shouldclear)
if!rawget(self.entsByInstance,instance)then return end
 if shouldclear then
 self:clear(instance)
else
 for ent in pairs(self.entsByInstance[instance])do
 self.registryByEnt[ent].instance=nil
 end
 end
 self.entsByInstance[instance]=nil
 end
},
__call=function(p,cvarname,limitname,max,maxhelp,scale,nocallonremove)
local t=SF.LimitObject(cvarname,limitname,max,maxhelp,scale)
t.entsByInstance=setmetatable({},{__index=function(t,k)local r={}t[k]=r return r end})
t.registryByEnt={}
if nocallonremove then
 t.removeCb=false
 else
 t.removeCb=function(ent)t:unregister(ent)end
 t.removeCbName="entmanager"..cvarname
 end
 return setmetatable(t,p)
end
}
setmetatable(SF.EntManager,SF.EntManager)
setmetatable(SF.EntManager.__index,SF.LimitObject)


SF.ResourceHandler={
__index={
use=function(self,ply,key)
if!key then key=1 end
 self.limit:use(ply,1)
local obj=next(self.objects[key])
if obj then
 self.objects[key][obj]=nil
 else
 self.n=self.n+1
 obj=self.allocator(key,self.n)
end
 if self.initializer then self.initializer(key,obj)end
 return obj
 end,
check=function(self,ply)
return self.limit:check(ply)
end,
free=function(self,ply,obj,key)
if!key then key=1 end
 if!self.objects[key][obj]then
 self.limit:free(ply,1)
self.objects[key][obj]=true
 if self.destructor then self.destructor(key,obj)end
 end
 end
},
__call=function(p,cvarname,limitname,max,maxhelp,allocator,initializer,destructor)
local t={
n=0,
allocator=allocator,
initializer=initializer,
destructor=destructor,
objects=setmetatable({},{__index=function(t,k)local r={}t[k]=r return r end}),
limit=SF.LimitObject(cvarname,limitname,max,maxhelp),
}
return setmetatable(t,p)
end
}
setmetatable(SF.ResourceHandler,SF.ResourceHandler)



SF.StringRestrictor={
__index={
check=function(self,value)
for k,v in pairs(self.blacklist)do
 if string.match(value,v)then
 return false
 end
 end
 for k,v in pairs(self.whitelist)do
 if string.match(value,v)then
 return true
 end
 end
 return self.default
 end,
addWhitelistEntry=function(self,value)
if!self.whitelistSet[value]then
 self.whitelistSet[value]=true
 table.insert(self.whitelist,value)
end
 if self.blacklistSet[value]then
 self.blacklistSet[value]=nil
 table.RemoveByValue(self.blacklist,value)
end
 end,
addBlacklistEntry=function(self,value)
if!self.blacklistSet[value]then
 table.insert(self.blacklist,value)
self.blacklistSet[value]=true
 end
 if self.whitelistSet[value]then
 self.whitelistSet[value]=nil
 table.RemoveByValue(self.whitelist,value)
end
 end
},
__call=function(p,allowbydefault)
local t={
whitelistSet={},
whitelist={},
blacklistSet={},
blacklist={},
default=allowbydefault||false,
}
return setmetatable(t,p)
end
}
setmetatable(SF.StringRestrictor,SF.StringRestrictor)

SF.NetValidator={
Players={},
__index={
receive=function(self)
if net.ReadDouble()==self.validation then
 self.successes=self.successes+1
 if self.successes==5 then
 self.success()
self:remove()
end
 end
 end,
tick=function(self)
if Ent_IsValid(self.player)then
 self.validation=math.random()
net.Start("starfall_net_validate")
net.WriteDouble(self.validation)
net.Send(self.player)
else
 self:remove()
end
 end,
remove=function(self)
SF.NetValidator.Players[self.player]=nil
 timer.Remove(self.timername)
end
},
__call=function(p,ply,success)
local t=setmetatable({
player=ply,
timername="sf_net_validate"..Ent_EntIndex(ply),
successes=0,
success=success,
},p)
SF.NetValidator.Players[ply]=t
 timer.Create(t.timername,2,0,function()t:tick()end)
end
}
setmetatable(SF.NetValidator,SF.NetValidator)








do
 net.Receive("starfall_net_validate",function()
net.Start("starfall_net_validate")
net.WriteDouble(net.ReadDouble())
net.SendToServer()
end)
end

local function steamIdToConsoleSafeName(steamid)
local ply=player.GetBySteamID(steamid)
return ply&&Ent_IsValid(ply)&&string.gsub(Ply_Nick(ply),'[%z\x01-\x1f\x7f;"\']',"")||""
end


SF.SavedUserList={
__index={
toline=function(self,steamid,name)
return steamid..","..name.."\n"
end,
add=function(self,steamid)
if self.list[steamid]then return end
 local name=steamIdToConsoleSafeName(steamid)
self.list[steamid]=name

 if self.filename then
 local f=file.Open(self.filename,"a","DATA")
f:Write(self:toline(steamid,name))
f:Close()
end

 if self.onblock then
 self.onblock(steamid)
end
 end,
remove=function(self,steamid)
if!self.list[steamid]then return end
 self.list[steamid]=nil

 if self.filename then
 local f=file.Open(self.filename,"w","DATA")
for steamid,name in pairs(self.list)do
 f:Write(self:toline(steamid,name))
end
 f:Close()
end

 if self.onunblock then
 self.onunblock(steamid)
end
 end,
contains=function(self,steamid)
return self.list[steamid]~=nil
 end,
readFile=function(self)
local f=file.Open(self.filename,"r","DATA")
if f then
 while!f:EndOfFile()do
 local steamid,name=string.match(f:ReadLine(),"([^,%s]+),?([^\n]*)")
if steamid then
 self.list[steamid]=name
 end
 end
 f:Close()
end
 end
},
__call=function(p,prefix,desc,filename,onblock,onunblock,auth)
local obj=setmetatable({
list={},
filename=filename,
onblock=onblock,
onunblock=onunblock
},p)

if filename then
 obj:readFile()
end

 SF.SteamIDConcommand("sf_"..prefix.."_add",function(executor,id)
if auth&&!auth(executor)then
 Ply_PrintMessage(executor,HUD_PRINTCONSOLE,"Not allowed!\n")
return
 end
 obj:add(id)
end,"Add a user to list of ".. desc,false)

SF.SteamIDConcommand("sf_"..prefix.."_remove",function(executor,id)
if auth&&!auth(executor)then
 Ply_PrintMessage(executor,HUD_PRINTCONSOLE,"Not allowed!\n")
return
 end
 obj:remove(id)
end,"Remove a user from list of ".. desc,false,
function(cmd)
local tbl={}
for steamid,name in pairs(obj.list)do
 table.insert(tbl,cmd.." \""..steamid.."\" // \""..name.."\"")
end
 return tbl
 end)

concommand.Add("sf_"..prefix.."_list",function(executor,cmd,args)
local n=0
 for steamid,name in pairs(obj.list)do
 print("\""..steamid.."\" // \""..name.."\"")
n=n+1
 end
 print(n.." players contained in list of "..desc)
end,nil,"List the contents of ".. desc)

return obj
 end
}
setmetatable(SF.SavedUserList,SF.SavedUserList)


SF.Parent={
__index={
parentTypes={
entity={
applyParent=function(self)
Ent_SetParent(self.ent,self.parent)
end,
removeParent=function(self)
Ent_SetParent(self.ent)
end,
updateTransform=function(self)
self.pos,self.ang=WorldToLocal(Ent_GetPos(self.ent),Ent_GetAngles(self.ent),Ent_GetPos(self.parent),Ent_GetAngles(self.parent))
end,
applyTransform=function(self)
local pos,ang=LocalToWorld(self.pos,self.ang,Ent_GetPos(self.parent),Ent_GetAngles(self.parent))
Ent_SetPos(self.ent,pos)
Ent_SetAngles(self.ent,ang)
end,
},
attachment={
applyParent=function(self)
Ent_SetParent(self.ent,self.parent)
Ent_Fire(self.ent,"SetParentAttachment",self.param[1],0.01)
end,
removeParent=function(self)
Ent_SetParent(self.ent)
end,
updateTransform=function(self)
local attach=Ent_GetAttachment(self.parent,self.param[2])
self.pos,self.ang=WorldToLocal(Ent_GetPos(self.ent),Ent_GetAngles(self.ent),attach.Pos,attach.Ang)
end,
applyTransform=function(self)
Ent_SetLocalPos(self.ent,self.pos)
Ent_SetLocalAngles(self.ent,self.ang)
end,
},
bone={
applyParent=function(self)
Ent_FollowBone(self.ent,self.parent,self.param)
self:applyTransform()
end,
removeParent=function(self)
Ent_FollowBone(self.ent,NULL,0)
end,
updateTransform=function(self)
local bonepos,boneang=Ent_GetBonePosition(self.parent,self.param)
self.pos,self.ang=WorldToLocal(Ent_GetPos(self.ent),Ent_GetAngles(self.ent),bonepos,boneang)
end,
applyTransform=function(self)
Ent_SetLocalPos(self.ent,self.pos)
Ent_SetLocalAngles(self.ent,self.ang)
end,
}
},

setParent=function(self,parent,type,param)
if Ent_IsValid(self.parent)then
 Ent_GetTable(self.parent).sfParent.children[self.ent]=nil
 self:removeParent()
end
 if parent then
 self.parent=parent
 self.param=param
 setmetatable(self,self.parentTypes[type])

Ent_GetTable(parent).sfParent.children[self.ent]=self
 self:updateTransform()
self:applyParent()
else
 self.parent=nil
 self.param=nil
 self.applyParent=nil
 self.removeParent=nil
 end
 Ent_SetLocalVelocity(self.ent,self.localVel)
Ent_SetLocalAngularVelocity(self.ent,self.localAngVel)
end,

fix=function(self)
local cleanup=true
 if Ent_IsValid(self.parent)then
 cleanup=false
 end
 for child,data in pairs(self.children)do
 if Ent_IsValid(child)then
 data:applyTransform()
data:applyParent()
cleanup=false

 local sfParent=Ent_GetTable(child).sfParent
 if sfParent then
 sfParent:fix()
end
 else
 self.children[child]=nil
 end
 end
 if cleanup then
 Ent_GetTable(self.ent).sfParent=nil
 end
 end,
},

Get=function(ent,create)
local sfParent=Ent_GetTable(ent).sfParent
 if!sfParent&&create then
 sfParent=setmetatable({
ent=ent,
children={},
localVel=Vector(),
localAngVel=Angle()
},SF.Parent)
Ent_GetTable(ent).sfParent=sfParent
 end
 return sfParent
 end,

__call=function(meta,child,parent,type,param)
if parent then
 if SF.ParentChainTooLong(parent,child)then SF.Throw("Parenting chain cannot exceed 16 or crash may occur",3)end
 SF.Parent.Get(parent,true)
SF.Parent.Get(child,true):setParent(parent,type,param)
else
 local sfParent=Ent_GetTable(child).sfParent
 if sfParent then sfParent:setParent()else Ent_SetParent(child)end
 end
 end
}
setmetatable(SF.Parent,SF.Parent)

setmetatable(SF.Parent.__index.parentTypes.entity,SF.Parent)
SF.Parent.__index.parentTypes.entity.__index=SF.Parent.__index.parentTypes.entity

setmetatable(SF.Parent.__index.parentTypes.attachment,SF.Parent)
SF.Parent.__index.parentTypes.attachment.__index=SF.Parent.__index.parentTypes.attachment

setmetatable(SF.Parent.__index.parentTypes.bone,SF.Parent)
SF.Parent.__index.parentTypes.bone.__index=SF.Parent.__index.parentTypes.bone

 do

hook.Add("NotifyShouldTransmit","SF_HologramParentFix",function(ent)
local sfParent=Ent_GetTable(ent).sfParent
 if sfParent then sfParent:fix()end
end)

SF.RenderStack={
__index={
create=function(self,data)
return setmetatable({
run=self.runDirty,
data=data,
},self.objindex)
end,

runDirty=function(self,flags)
local pushes={self.maincode[1]}
local pops={self.maincode[3]}
for _,v in ipairs(self.properties)do
 pushes[#pushes+1],pops[#pops+1]=v(self.data)
end

 local code={}
for i=1,#pushes do
 code[#code+1]=pushes[i]
end
 code[#code+1]=self.maincode[2]
for i=#pops,1,-1 do
 code[#code+1]=pops[i]
end

 self.renderfunc=CompileString(table.concat(code," "),"RenderStack")()
self.run=self.runClean
 self:run(flags)
end,

runClean=function(self,flags)
self.renderfunc(self.data,flags)
end,

makeDirty=function(self)
self.run=self.runDirty
 end,
},
__call=function(p,maincode,properties)
local ret=setmetatable({
maincode=maincode,
properties=properties
},p)
ret.objindex={__index=ret}
return ret
 end
}
setmetatable(SF.RenderStack,SF.RenderStack)

SF.HttpTextureRequest={
__index={
INIT=function(self,new)return new~=self.LOAD&&new~=self.DESTROY end,
LOAD=function(self,new)return new~=self.LAYOUT&&new~=self.DESTROY end,
LAYOUT=function(self,new)return new~=self.RENDER&&new~=self.LAYOUT&&new~=self.DESTROY end,
RENDER=function(self,new)return new~=self.DESTROY end,
DESTROY=function(self,new)return true end,

badnewstate=function(self,new)
if(self.instance&&self.instance.error)&&new~=self.DESTROY then self:destroy()return true end
 if self:state(new)then return true end
 self.state=new
 return false
 end,

load=function(self,textureloader)
if textureloader then self.textureloader=textureloader end
 if self:badnewstate(self.LOAD)then return end

 self.textureloader.Panel:AddFunction("sf","imageLoaded",function(w,h)
timer.Simple(0,function()self:layout(w,h)end)
end)
self.textureloader.Panel:AddFunction("sf","imageErrored",function()
timer.Simple(0,function()self:destroy()end)
end)
self.textureloader.Panel:RunJavascript(
[[img.removeAttribute("width");
			img.removeAttribute("height");
			img.style.left="0px";
			img.style.top="0px";
			img.src="]].. string.JavascriptSafe(self.url).. [[";]]
)
end,

layout=function(self,w,h)
if self:badnewstate(self.LAYOUT)then return end

 if self.usedlayout then self:render()return end

 if self.callback then
 self.callback(w,h,function(x,y,w,h,pixelated)
self:applyLayout(x,y,w,h,pixelated)
end)
end

 if!self.usedlayout then
 self.usedlayout=true
 if self.texture then
 self:render()
else
 timer.Simple(0,function()self:destroy(true)end)
end
 end
 end,

applyLayout=function(self,x,y,w,h,pixelated)
if self.usedlayout then SF.Throw("You can only use layout once",3)end
 SF.CheckLuaType(x,TYPE_NUMBER,2)
SF.CheckLuaType(y,TYPE_NUMBER,2)
SF.CheckLuaType(w,TYPE_NUMBER,2)
SF.CheckLuaType(h,TYPE_NUMBER,2)
if pixelated~=nil then SF.CheckLuaType(pixelated,TYPE_BOOL,2)end
 self.usedlayout=true
 self.textureloader.Panel:RunJavascript([[
				img.style.left=']]..x..[[px';img.style.top=']]..y..[[px';img.width=]]..w..[[;img.height=]]..h..[[;img.style.imageRendering=']]..(pixelated&&"pixelated"||"auto")..[[';
				renderImage();
			]])
end,

render=function(self)
if self:badnewstate(self.RENDER)then return end
 local frame=0
 hook.Add("PreRender",self.renderstr,function()
self.textureloader.Panel:UpdateHTMLTexture()

if frame<2 then frame=frame+1 return end
 local mat=self.textureloader.Panel:GetHTMLMaterial()
if mat then
 render.PushRenderTarget(self.texture)
render.Clear(0,0,0,0,false,false)
cam.Start2D()
surface.SetMaterial(mat)
surface.SetDrawColor(255,255,255)
surface.DrawTexturedRect(0,0,1024,1024)
cam.End2D()
render.PopRenderTarget()
end
 hook.Remove("PreRender",self.renderstr)
timer.Simple(0,function()self:destroy(true)end)
end)
end,

destroy=function(self,success)
if self:badnewstate(self.DESTROY)then return end
 if success then
 if self.donecallback then self.donecallback()end
 else
 if self.callback then self.callback()end
 end
 self.textureloader:pop()
end,
},
__call=function(t,url,instance,texture,callback,donecallback)
local ret=setmetatable({
url=url||error("Expected url input!"),
instance=instance||false,
texture=texture||false,
callback=callback||false,
donecallback=donecallback||false,
usedlayout=false,
state=t.INIT,
},t)
ret.renderstr="SF_HTMLPanelCopyTexture"..string.format("%p",ret)
return ret
 end
}
setmetatable(SF.HttpTextureRequest,SF.HttpTextureRequest)

SF.HttpTextureLoader={
__index={
initialize=function(self,request)
local Panel=vgui.Create("DHTML")
Panel:SetSize(1024,1024)
Panel:SetMouseInputEnabled(false)
Panel:SetHTML(
[[<html style="overflow:hidden"><body><script>
			if (!requestAnimationFrame)
				var requestAnimationFrame = webkitRequestAnimationFrame;
			function renderImage(){
				requestAnimationFrame(function(){
					requestAnimationFrame(function(){
						document.body.offsetWidth
						requestAnimationFrame(function(){
							sf.imageLoaded(img.width, img.height);
						});
					});
				});
			}
			var img = new Image();
			img.style.position="absolute";
			img.onload = renderImage;
			img.onerror = function (){sf.imageErrored();}
			document.body.appendChild(img);
			</script></body></html>]])
Panel:Hide()
Panel.OnFinishLoadingDocument=function()self:nextRequest()end
 self.Panel=Panel

 self.queue:push(request)
self.request=self.request_postInit
 end,

request_postInit=function(self,request)
self.queue:push(request)
if request==self.queue:front()then self:nextRequest()end
 end,

nextRequest=function(self)
local nextRequest=self.queue:front()
if nextRequest then
 timer.Simple(0,function()nextRequest:load(self)end)
timer.Create(self.timeoutstr,10,1,function()nextRequest:destroy()end)
else
 timer.Remove(self.timeoutstr)
end
 end,

pop=function(self)
self.queue:pop()
self:nextRequest()
end,
},
__call=function(p)
local ret=setmetatable({
queue=SF.RingQueue(128),
},p)
ret.request=ret.initialize
 ret.timeoutstr="SF_URLTextureTimeout"..string.format("%p",ret)
return ret
 end
}
setmetatable(SF.HttpTextureLoader,SF.HttpTextureLoader)

SF.G_HttpTextureLoader=SF.HttpTextureLoader()
end


SF.Errormeta={
__tostring=function(t)return t.message end,
__metatable="SFError"
}

SF.AutoGrowingTable={
__index=function(t,k)local r=SF.AutoGrowingTable()t[k]=r return r end,
__call=function(t)return setmetatable({},SF.AutoGrowingTable)end
}
setmetatable(SF.AutoGrowingTable,SF.AutoGrowingTable)


function SF.MakeError(msg,level,uncatchable,prependinfo,userdata)
level=1+(level||1)
local info=debug.getinfo(level,"Sl")
if!info then
 info={short_src="",currentline=0}
prependinfo=false
 end
 if!isstring(msg)then msg="(error object is not a string)"end

 local traceback=debug.traceback("",level)
local lines={}
for v in string.gmatch(traceback,"[^\n]+")do
 if string.find(v,"[C]: in function 'xpcall'",1,true)then break end
 lines[#lines+1]=v
 end
 traceback=table.concat(lines,"\n")

return setmetatable({
uncatchable=false,
file=info.short_src,
line=info.currentline,
message=prependinfo&&(info.short_src..":"..info.currentline..": "..msg)||msg,
uncatchable=uncatchable,
traceback=traceback,
userdata=userdata
},SF.Errormeta)
end

function SF.GetLines(str)
local current_pos=1
 local lineN=0
 return function()
local start_pos,end_pos=string.find(str,"\r?\n",current_pos)
if start_pos then
 local ret=string.sub(str,current_pos,start_pos - 1)
current_pos=end_pos+1
 lineN=lineN+1
 return lineN,ret
 else
 return nil
 end
 end
end





do
 local registered_instances={}
local gmod_hooks={}

local function getHookFunc(instances,hookname,customargfunc,customretfunc)

if customargfunc then
 if customretfunc then
 return function(...)
local result
 for instance,_ in pairs(instances)do
 local canrun,customargs=customargfunc(instance,...)
if canrun then
 local tbl=instance:runScriptHookForResult(hookname,unpack(customargs))
local sane={customretfunc(instance,tbl,...)}
if#sane>0 then result=sane end
 end
 end
 if result then
 return unpack(result)
end
 end
 else
 return function(...)
for instance,_ in pairs(instances)do
 local canrun,customargs=customargfunc(instance,...)
if canrun then
 instance:runScriptHook(hookname,unpack(customargs))
end
 end
 end
 end
 else
 if customretfunc then
 return function(...)
local result
 for instance,_ in pairs(instances)do
 local tbl=instance:runScriptHookForResult(hookname,unpack(instance.Sanitize({...})))
local sane={customretfunc(instance,tbl,...)}
if#sane>0 then result=sane end
 end
 if result then
 return unpack(result)
end
 end
 else
 return function(...)
for instance,_ in pairs(instances)do
 instance:runScriptHook(hookname,unpack(instance.Sanitize({...})))
end
 end
 end
 end
 end


 SF.HookTable={
__index={
add=function(self,index,func)
if!(self.hooks[index]||self.hookstoadd[index])||self.hookstoremove[index]then
 if self.n>=128 then SF.Throw("Max hooks limit reached",3)end
 self.n=self.n+1
 self.hookstoremove[index]=nil
 end
 self.hookstoadd[index]=func
 self.pairs=self.dirtyPairs
 end,
remove=function(self,index)
if(self.hooks[index]||self.hookstoadd[index])&&!self.hookstoremove[index]then
 self.n=self.n - 1
 self.hookstoadd[index]=nil
 self.hookstoremove[index]=true
 self.pairs=self.dirtyPairs
 end
 end,
exists=function(self,index)
return self.hooks[index]~=nil||self.hookstoadd[index]~=nil
 end,
isEmpty=function(self)
return self.n==0
 end,
dirtyPairs=function(self)
for k,v in pairs(self.hookstoremove)do
 self.hooks[k]=nil
 self.hookstoremove[k]=nil
 end
 for k,v in pairs(self.hookstoadd)do
 self.hooks[k]=v
 self.hookstoadd[k]=nil
 end
 self.pairs=self.cleanPairs
 return pairs(self.hooks)
end,
cleanPairs=function(self)
return pairs(self.hooks)
end,
run=function(self,instance,...)
for _,v in self:pairs()do
 instance:runFunction(v,...)
end
 end
},
__call=function(p)
return setmetatable({
hooks={},
hookstoadd={},
hookstoremove={},
n=0,
pairs=p.cleanPairs
},p)
end
}
setmetatable(SF.HookTable,SF.HookTable)









function SF.hookAdd(realname,hookname,customargfunc,customretfunc,gmoverride)
hookname=string.lower(hookname||realname)
registered_instances[hookname]={}
if gmoverride then
 local hookfunc=getHookFunc(registered_instances[hookname],hookname,customargfunc,customretfunc)

local gmfunc
 local originalfunc=GAMEMODE["SF"..realname]
if originalfunc then
 gmfunc=originalfunc
 else
 gmfunc=GAMEMODE[realname]
GAMEMODE["SF"..realname]=gmfunc
 end

 if gmfunc then
 GAMEMODE[realname]=function(gm,...)
local a,b,c,d,e,f=hookfunc(...)
if a~=nil then return a,b,c,d,e,f
 else return gmfunc(gm,...)end
 end
 else
 GAMEMODE[realname]=function(gm,...)
return hookfunc(...)
end
 end
 else
 gmod_hooks[hookname]={realname,customargfunc,customretfunc}
end
 end

 function SF.HookAddInstance(instance,hookname)
local instances=registered_instances[hookname]
if instances then
 if next(instances)==nil then
 local gmod_hook=gmod_hooks[hookname]
if gmod_hook then
 local realname,customargfunc,customretfunc=unpack(gmod_hook)
local hookfunc=getHookFunc(instances,hookname,customargfunc,customretfunc)
hook.Add(realname,"SF_Hook_"..hookname,hookfunc)
end
 end
 instances[instance]=true
 end
 end

 function SF.HookRemoveInstance(instance,hookname)
local instances=registered_instances[hookname]
if instances&&instances[instance]then
 instances[instance]=nil
 if!next(instances)then
 local gmod_hook=gmod_hooks[hookname]
if gmod_hook then
 hook.Remove(gmod_hook[1],"SF_Hook_".. hookname)
end
 end
 end
 end

 function SF.HookDestroyInstance(instance)
for hookname,instances in pairs(registered_instances)do
 if instances[instance]then
 instances[instance]=nil
 if!next(instances)then
 local gmod_hook=gmod_hooks[hookname]
if gmod_hook then
 hook.Remove(gmod_hook[1],"SF_Hook_".. hookname)
end
 end
 end
 end
 end
end






function SF.SteamIDConcommand(name,callback,helptext,findplayer,completionlist)
concommand.Add(name,function(executor,cmd,arg)
local retval=arg[1]
if!retval then
 Ply_PrintMessage(executor,HUD_PRINTCONSOLE,"Missing steam id\n")
return
 end
 if!string.match(retval,"%D")then
 retval=util.SteamIDFrom64(retval)||""
end
 if!string.match(retval,"^STEAM_")then
 Ply_PrintMessage(executor,HUD_PRINTCONSOLE,"Invalid steam id\n")
return
 end
 if findplayer then
 retval=player.GetBySteamID(retval)
if!retval then
 Ply_PrintMessage(executor,HUD_PRINTCONSOLE,"Player not found\n")
return
 end
 end

 callback(executor,retval)

end,completionlist||function(cmd)
local tbl={}
for _,ply in pairs(player.GetHumans())do
 local steamid=Ply_SteamID(ply)
table.insert(tbl,cmd.." \""..steamid.."\" // \""..steamIdToConsoleSafeName(steamid).."\"")
end
 return tbl
 end,helptext)
end


function SF.Require(name)
if util.IsBinaryModuleInstalled(name)then
 local ok,err=pcall(require,name)

if ok then
 return true
 else
 ErrorNoHalt(err .. "\n")
return false
 end
 end

 return false
end


function SF.CompileString(script,identifier,handle_error)
if!string.match(script,"%S")then return function()end end
 if string.match(script,"%f[%w_]repeat%f[^%w_].*%f[%w_]continue%f[^%w_].*%f[%w_]until%f[^%w_]")then
 return "Using 'continue' in a repeat-until loop has been banned due to a glua bug."
end
 return CompileString(script,identifier,handle_error)
end


function SF.FileWrite(path,data)
file.CreateDir(string.GetPathFromFilename(path))
file.Write(path,data)
return file.Read(path)==data
end

function SF.DeleteFolder(folder)
local folders={folder}
while#folders>0 do
 local folder=folders[#folders]
local files,directories=file.Find(folder.."/*","DATA")
for I=1,#files do
 file.Delete(folder .. "/".. files[I])
end
 if#directories==0 then
 file.Delete(folder)
folders[#folders]=nil
 else
 for I=1,#directories do
 folders[#folders+1]=folder .. "/".. directories[I]
end
 end
 end
end





function SF.Throw(msg,level,uncatchable,userdata)
local level=1+(level||1)
error(SF.MakeError(msg,level,uncatchable,true,userdata),level)
end






function SF.ThrowTypeError(expected,got,level,msg)
local level=1+(level||1)
local funcname=debug.getinfo(level-1,"n").name||"<unnamed>"
SF.Throw((msg&&#msg>0&&(msg .. " ")||"").. "Type mismatch (Expected ".. expected .. ", got ".. got .. ") in function ".. funcname,level)
end


SF.TYPENAME={
[TYPE_NONE]="Invalid type",
[TYPE_NIL]="nil",
[TYPE_BOOL]="boolean",
[TYPE_LIGHTUSERDATA]="light userdata",
[TYPE_NUMBER]="number",
[TYPE_STRING]="string",
[TYPE_TABLE]="table",
[TYPE_FUNCTION]="function",
[TYPE_USERDATA]="userdata",
[TYPE_THREAD]="thread",
[TYPE_ENTITY]="Entity",
[TYPE_VECTOR]="Vector",
[TYPE_ANGLE]="Angle",
[TYPE_PHYSOBJ]="PhysObj",
[TYPE_SAVE]="ISave",
[TYPE_RESTORE]="IRestore",
[TYPE_DAMAGEINFO]="CTakeDamageInfo",
[TYPE_EFFECTDATA]="CEffectData",
[TYPE_MOVEDATA]="CMoveData",
[TYPE_RECIPIENTFILTER]="CRecipientFilter",
[TYPE_USERCMD]="CUserCmd",
[TYPE_SCRIPTEDVEHICLE]="ScriptedVehicle",
[TYPE_MATERIAL]="IMaterial",
[TYPE_PANEL]="Panel",
[TYPE_PARTICLE]="CLuaParticle",
[TYPE_PARTICLEEMITTER]="CLuaEmitter",
[TYPE_TEXTURE]="ITexture",
[TYPE_USERMSG]="bf_read",
[TYPE_CONVAR]="ConVar",
[TYPE_IMESH]="IMesh",
[TYPE_MATRIX]="VMatrix",
[TYPE_SOUND]="CSoundPatch",
[TYPE_PIXELVISHANDLE]="pixelvis_handle_t",
[TYPE_DLIGHT]="dlight_t",
[TYPE_VIDEO]="IVideoWriter",
[TYPE_FILE]="File",
[TYPE_LOCOMOTION]="CLuaLocomotion",
[TYPE_PATH]="PathFollower",
[TYPE_NAVAREA]="CNavArea",
[TYPE_SOUNDHANDLE]="IGModAudioChannel",
[TYPE_NAVLADDER]="CNavLadder",
[TYPE_PARTICLESYSTEM]="CNewParticleEffect",
[TYPE_PROJECTEDTEXTURE]="ProjectedTexture",
[TYPE_PHYSCOLLIDE]="PhysCollide",
[TYPE_SURFACEINFO]="SurfaceInfo",
[TYPE_COLOR]="Color"
}




function SF.TypeName(typeid)
return assert(SF.TYPENAME[typeid],"Type not defined")
end

function SF.CheckLuaType(val,typ,level,msg)
if TypeID(val)~=typ then
 assert(isnumber(typ))
level=(level||1)+2
 SF.ThrowTypeError(SF.TypeName(typ),SF.GetType(val),level,msg)
end
end


function SF.CheckValidNumber(val,level,msg)
if TypeID(val)~=TYPE_NUMBER then SF.ThrowTypeError(SF.TypeName(TYPE_NUMBER),SF.GetType(val),(level||1)+2,msg)end
 if val~=val then SF.Throw((msg&&#msg>0&&(msg .. " ")||"").. "Input number is nan!",(level||1)+2)end
end

function SF.EntIsReady(ent)
if Ent_IsWorld(ent)then return true end
 if!Ent_IsValid(ent)then return false end


 local class=Ent_GetClass(ent)
if class=="player"then
 return Ent_IsPlayer(ent)
elseif class=="starfall_processor"then
 return Ent_GetTable(ent).Compile~=nil
 elseif class=="starfall_hologram"then
 return Ent_GetTable(ent).SetClip~=nil
 elseif class=="starfall_prop"then
 return Ent_GetTable(ent).BuildPhysics~=nil
 elseif class=="starfall_screen"||class=="starfall_hud"then
 return Ent_IsScripted(ent)
else
 return true
 end
end

SF.WaitForEntity={
waiting=setmetatable({},{__index=function(t,k)local r={}t[k]=r return r end}),
add=function(self,index,creationIndex,callback)
local ent=Entity(index)
if SF.EntIsReady(ent)&&Ent_GetCreationID(ent)==creationIndex then
 ProtectedCall(callback,ent)
else
 if table.IsEmpty(self.waiting)then
 hook.Add("Think","SF_WaitingForEntities",function()self:check()end)
end
 local t=self.waiting[index]
t[#t+1]={creationIndex=creationIndex,callback=callback,timeout=CurTime()+5}
end
 end,
check=function(self)
local time=CurTime()
for index,tbl in pairs(self.waiting)do
 local ent=Entity(index)
if SF.EntIsReady(ent)then
 local creationIndex=Ent_GetCreationID(ent)
for i=#tbl,1,-1 do
 local v=tbl[i]
if creationIndex==v.creationIndex then
 ProtectedCall(v.callback,ent)
table.remove(tbl,i)
elseif time>=v.timeout then
 table.remove(tbl,i)
end
 end
 else
 for i=#tbl,1,-1 do
 if time>=tbl[i].timeout then
 table.remove(tbl,i)
end
 end
 end
 if#tbl==0 then self.waiting[index]=nil end
 end
 if table.IsEmpty(self.waiting)then
 hook.Remove("Think","SF_WaitingForEntities")
end
 end,
checkCount=function(self,max)
local total=0
 for index,tbl in pairs(self.waiting)do
 total=total+#tbl
 if total>max then return false end
 end
 return true
 end
}

function SF.WaitForAllArgs(numarg,func)
local inputs={}
return function(...)
for i=1,numarg do
 local v=select(i,...)
if v~=nil then inputs[i]=v end
 end
 for i=1,numarg do
 if inputs[i]==nil then return end
 end
 func(unpack(inputs))
end
end


local playerinithooks={}
hook.Add("PlayerInitialSpawn","SF_PlayerInitialize",function(ply)
SF.NetValidator(ply,function()
for _,v in ipairs(playerinithooks)do v(ply)end
 end)
end)
function SF.WaitForPlayerInit(func)
playerinithooks[#playerinithooks+1]=func
end


do
 local TYPE_TABLEREF=50
 local TYPE_TABLESEQ=51
 local TYPE_TABLEHASH=52
 local TYPE_NUMBER8=53
 local TYPE_NUMBER8NEG=54
 local TYPE_NUMBER16=55
 local TYPE_NUMBER16NEG=56
 local TYPE_NUMBER32=57
 local TYPE_NUMBER32NEG=58

 local pairs_,instance_,tableLoopupCtr,tableLookup,ss

 local typetostringfuncs={}
local function typeToString(val)
typetostringfuncs[TypeID(val)](val)
end

 local function errorType(x)error("Invalid type ".. SF.GetType(x))end
 for i=0,255 do typetostringfuncs[i]=errorType end
 typetostringfuncs[TYPE_NUMBER]=function(x)
if math.floor(x)==x then
 local typeoffset
 if x<0 then typeoffset=1 x=-x else typeoffset=0 end
 if x<0x100 then ss:writeInt8(TYPE_NUMBER8+typeoffset)ss:writeInt8(x)
elseif x<0x10000 then ss:writeInt8(TYPE_NUMBER16+typeoffset)ss:writeInt16(x)
elseif x<0x100000000 then ss:writeInt8(TYPE_NUMBER32+typeoffset)ss:writeInt32(x)
else ss:writeInt8(TYPE_NUMBER)ss:writeDouble(x)
end
 else
 ss:writeInt8(TYPE_NUMBER)ss:writeDouble(x)
end
 end
 typetostringfuncs[TYPE_STRING]=function(x)ss:writeInt8(TYPE_STRING)ss:writeInt32(#x)ss:write(x)end
 typetostringfuncs[TYPE_BOOL]=function(x)ss:writeInt8(TYPE_BOOL)ss:writeInt8(x&&1||0)end
 typetostringfuncs[TYPE_ENTITY]=function(x)ss:writeInt8(TYPE_ENTITY)ss:writeInt16(Ent_EntIndex(x))end
 typetostringfuncs[TYPE_VECTOR]=function(x)ss:writeInt8(TYPE_VECTOR)for i=1,3 do ss:writeFloat(x[i])end end
 typetostringfuncs[TYPE_ANGLE]=function(x)ss:writeInt8(TYPE_ANGLE)for i=1,3 do ss:writeFloat(x[i])end end
 typetostringfuncs[TYPE_COLOR]=function(x)ss:writeInt8(TYPE_COLOR)ss:writeInt8(x.r)ss:writeInt8(x.g)ss:writeInt8(x.b)ss:writeInt8(x.a)end
 typetostringfuncs[TYPE_MATRIX]=function(x)ss:writeInt8(TYPE_MATRIX)for k,v in ipairs{x:Unpack()}do ss:writeFloat(v)end end
 typetostringfuncs[TYPE_TABLE]=function(val)
if instance_ then
 local unwrapped=instance_.UnwrapObject(val)
if unwrapped then return typeToString(unwrapped)end
 end

 if IsColor(val)then return typetostringfuncs[TYPE_COLOR](val)end

 local lookup=tableLookup[val]
if lookup then
 ss:writeInt8(TYPE_TABLEREF)
ss:writeInt32(lookup)
return
 end
 tableLookup[val]=tableLoopupCtr
 tableLoopupCtr=tableLoopupCtr+1

 local nseq=1
 local nhash=0
 for key,value in pairs(val)do
 if key==nseq then nseq=nseq+1
 else nhash=nhash+1
 end
 end

 if nseq>1 then
 if nhash>0 then
 ss:writeInt8(TYPE_TABLE)
ss:writeInt32(nseq - 1)
for i=1,nseq-1 do
 typeToString(val[i])
end
 nseq=1
 ss:writeInt32(nhash)
for key,value in pairs_(val)do
 if key==nseq then nseq=nseq+1 else
 typeToString(key)
typeToString(value)
end
 end
 else
 ss:writeInt8(TYPE_TABLESEQ)
ss:writeInt32(nseq - 1)
for i=1,nseq-1 do
 typeToString(val[i])
end
 end
 else
 if nhash>0 then
 ss:writeInt8(TYPE_TABLEHASH)
nseq=1
 ss:writeInt32(nhash)
for key,value in pairs_(val)do
 if key==nseq then nseq=nseq+1 else
 typeToString(key)
typeToString(value)
end
 end
 else
 ss:writeInt8(TYPE_TABLESEQ)
ss:writeInt32(0)
end
 end
 end

 local stringtotypefuncs={}
local stringToType

 local function errorType()error("Invalid type while decoding!")end
 for i=0,255 do stringtotypefuncs[i]=errorType end
 stringtotypefuncs[TYPE_NUMBER]=function()return ss:readDouble()end
 stringtotypefuncs[TYPE_STRING]=function()return ss:read(ss:readUInt32())end
 stringtotypefuncs[TYPE_BOOL]=function()return ss:readUInt8()==1 end
 stringtotypefuncs[TYPE_ENTITY]=function()return Entity(ss:readUInt16())end
 stringtotypefuncs[TYPE_VECTOR]=function()return Vector(ss:readFloat(),ss:readFloat(),ss:readFloat())end
 stringtotypefuncs[TYPE_ANGLE]=function()return Angle(ss:readFloat(),ss:readFloat(),ss:readFloat())end
 stringtotypefuncs[TYPE_COLOR]=function()return Color(ss:readUInt8(),ss:readUInt8(),ss:readUInt8(),ss:readUInt8())end
 stringtotypefuncs[TYPE_MATRIX]=function()
local t={}for i=1,16 do t[i]=ss:readFloat()end
 local m=Matrix()m:SetUnpacked(unpack(t))
return m
 end
 stringtotypefuncs[TYPE_TABLE]=function()
local t={}
for i=1,ss:readUInt32()do
 t[i]=stringToType()
end
 for i=1,ss:readUInt32()do
 local key,val=stringToType(),stringToType()
t[key]=val
 end
 tableLookup[#tableLookup+1]=t
 return t
 end
 stringtotypefuncs[TYPE_TABLEREF]=function()
return tableLookup[ss:readUInt32()]
end
 stringtotypefuncs[TYPE_TABLESEQ]=function()
local t={}
for i=1,ss:readUInt32()do
 t[i]=stringToType()
end
 tableLookup[#tableLookup+1]=t
 return t
 end
 stringtotypefuncs[TYPE_TABLEHASH]=function()
local t={}
for i=1,ss:readUInt32()do
 local key,val=stringToType(),stringToType()
t[key]=val
 end
 tableLookup[#tableLookup+1]=t
 return t
 end
 stringtotypefuncs[TYPE_NUMBER8]=function()return ss:readUInt8()end
 stringtotypefuncs[TYPE_NUMBER8NEG]=function()return -ss:readUInt8()end
 stringtotypefuncs[TYPE_NUMBER16]=function()return ss:readUInt16()end
 stringtotypefuncs[TYPE_NUMBER16NEG]=function()return -ss:readUInt16()end
 stringtotypefuncs[TYPE_NUMBER32]=function()return ss:readUInt32()end
 stringtotypefuncs[TYPE_NUMBER32NEG]=function()return -ss:readUInt32()end



 function SF.TableToString(tbl,instance,sorted)
pairs_=sorted&&SortedPairs||pairs
 instance_=instance
 tableLoopupCtr=1
 tableLookup={}
ss=SF.StringStream()

typeToString(tbl)

local ret=ss:getString()
tableLookup=nil
 ss=nil
 return ret
 end


 function SF.StringToTable(str,instance)
instance_=instance
 tableLookup={}
ss=SF.StringStream(str)

if instance then
 function stringToType()
local val=stringtotypefuncs[ss:readUInt8()]()
return instance.WrapObject(val)||val
 end
 else
 function stringToType()
return stringtotypefuncs[ss:readUInt8()]()
end
 end

 local ret=stringToType()
tableLookup=nil
 ss=nil
 return ret
 end
end



function SF.GetType(val)
local meta=dgetmeta(val)
return meta&&isstring(meta.__metatable)&&meta.__metatable||type(val)
end

local shaderBlacklist={
["LightmappedGeneric"]=true,
}
local materialBlacklist={
["pp/copy"]=true,
["debug/debugluxels"]=true,
["effects/ar2_altfire1"]=true,
}
SF.allowedRenderGroups={
[RENDERGROUP_OPAQUE]=true,
[RENDERGROUP_TRANSLUCENT]=true,
[RENDERGROUP_BOTH]=true,
[RENDERGROUP_VIEWMODEL]=true,
[RENDERGROUP_VIEWMODEL_TRANSLUCENT]=true
}




function SF.CheckMaterial(material)
if material==""then return end
 if#material>260 then return false end
 material=string.StripExtension(SF.NormalizePath(string.gsub(string.lower(material),"\x00.*","")))
if materialBlacklist[material]then return false end
 local mat=Material(material)
if shaderBlacklist[mat:GetShader()||""]then return false end
 return mat
end

function SF.CheckModel(model,ply,prop)
if#model>260 then SF.Throw("Model path too long!",3)end
 model=SF.NormalizePath(string.gsub(string.lower(model),"\x00.*",""))
if string.GetExtensionFromFilename(model)~="mdl"||(SERVER&&(!util.IsValidModel(model)||(prop&&!util.IsValidProp(model))))then SF.Throw("Invalid model: "..model,3)end
 if ply~=SF.Superuser&&hook.Run("PlayerSpawnObject",ply,model)==false then SF.Throw("Not allowed to use model: "..model,3)end
 return model
end

SF.UniqueSounds=setmetatable({},{__index=function(t,k)local r={[1]=0}t[k]=r return r end})
local maxUniqueSounds=CreateConVar("sf_sounds_unique_max"..(CLIENT&&"_cl"||""),"200",FCVAR_ARCHIVE,"The maximum number of unique sounds paths allowed")

function SF.CheckSound(ply,path)

if#path>260 then SF.Throw("Sound path too long!",3)end
 if string.match(path,"[\"?']")then SF.Throw("Sound path contains invalid characters!",3)end


 local flags,checkpath=string.match(path,"^([^%w_/%.]*)(.*)")
if#flags>2||string.match(flags,"[^@#<>%^%)]")then
 SF.Throw("Invalid sound flags! "..flags,3)
end

 if ply~=SF.Superuser then
 local UserUniqueSounds=SF.UniqueSounds[Ply_SteamID(ply)]
if!UserUniqueSounds[checkpath]then
 if UserUniqueSounds[1]>=maxUniqueSounds:GetInt()then
 SF.Throw("The unique sounds limit has been reached.",3)
end
 UserUniqueSounds[checkpath]=true
 UserUniqueSounds[1]=UserUniqueSounds[1]+1
 end
 end
end

function SF.CheckRagdoll(model)
if#model>260 then return false end
 model=SF.NormalizePath(string.gsub(string.lower(model),"\x00.*",""))
if util.IsValidRagdoll(model)then
 return model
 end
 return false
end

local drawEntityClasses={
["starfall_prop"]=true,
["prop_physics"]=true,
["prop_ragdoll"]=true,
["prop_vehicle_jeep"]=true,
["prop_vehicle_airboat"]=true,
["prop_vehicle_prisoner_pod"]=true,
}
function SF.CanDrawEntity(ent)
return drawEntityClasses[Ent_GetClass(ent)]&&!Ent_IsValid(Ent_GetParent(ent))&&Ent_GetTable(ent).RenderOverride==nil
end


function SF.ChoosePath(path,curpath,testfunc)
if string.sub(path,1,1)=="/"then
 path=SF.NormalizePath(path)
if testfunc(path)then return path end
 else
 local relativepath=SF.NormalizePath(curpath .. path)
if testfunc(relativepath)then
 return relativepath
 else
 path=SF.NormalizePath(path)
if testfunc(path)then return path end
 end
 end
end


function SF.NormalizePath(path)
local null=string.find(path,"\x00",1,true)
if null then path=string.sub(path,1,null-1)end

 local pathtbl={}
for s in string.gmatch(path,"[^/\\]+")do
 if s~="."&&s~=""then
 if s==".."then
 pathtbl[#pathtbl]=nil
 else
 pathtbl[#pathtbl+1]=s
 end
 end
 end
 return table.concat(pathtbl,"/")
end

function SF.GetExecutingPath()
local curdir
 local stackLevel=3
 repeat
 local info=debug.getinfo(stackLevel,"S")
if!info then break end

 curdir=string.match(info.short_src,"^SF:(.*)")
stackLevel=stackLevel+1
 until curdir
 return curdir
end


function SF.ParentChainTooLong(parent,child)
local index=parent
 local parentLength=0
 while Ent_IsValid(index)do
 if index==child then return true end
 parentLength=parentLength+1
 index=Ent_GetParent(index)
end

 local function getChildLength(curchild,count)
if count>16 then return count end
 local max=count
 for k,v in pairs(Ent_GetChildren(curchild))do
 if v==parent then return 17 end
 max=math.max(max,getChildLength(v,count+1))
end
 return max
 end
 local childLength=getChildLength(child,1)

return parentLength+childLength>16
end


function SF.clampPos(pos)
pos[1]=math_Clamp(pos[1],-16384,16384)
pos[2]=math_Clamp(pos[2],-16384,16384)
pos[3]=math_Clamp(pos[3],-16384,16384)
return pos
end

function SF.CheckVector(v)
if v[1]<-1e12||v[1]>1e12||v[1]~=v[1]||
v[2]<-1e12||v[2]>1e12||v[2]~=v[2]||
v[3]<-1e12||v[3]>1e12||v[3]~=v[3]then
 SF.Throw("Input vector too large or NaN",3)
end
end

function SF.CheckNumber(n)
if n<-1e12||n>1e12||n~=n then
 SF.Throw("Input number too large or NaN",3)
end
end

local dumbtrace={
FractionLeftSolid=0,
HitNonWorld=true,
Fraction=0,
Entity=NULL,
HitPos=Vector(0,0,0),
HitNormal=Vector(0,0,0),
HitBox=0,
Normal=Vector(1,0,0),
Hit=true,
HitGroup=0,
MatType=0,
StartPos=Vector(0,0,0),
PhysicsBone=0,
WorldToLocal=Vector(0,0,0),
}
function SF.dumbTrace(entity,pos)
if entity then dumbtrace.Entity=entity end
 if pos then dumbtrace.HitPos=pos end
 return dumbtrace
end

SF.IsHUDActive=SERVER&&function(ent,ply)
if ply==nil then error("Missing player arg")end
 local tbl=Ent_GetTable(ent)if tbl==nil then return false end
 tbl=tbl.ActiveHuds if tbl==nil then return false end
 return tbl[ply]==true
end
||function(ent)
local tbl=Ent_GetTable(ent)if tbl==nil then return false end
 tbl=tbl.ActiveHuds if tbl==nil then return false end
 return tbl[LocalPlayer()]==true
end


local soundsMap={
["DRIP1"]=0,[0]="ambient/water/drip1.wav",
["DRIP2"]=1,[1]="ambient/water/drip2.wav",
["DRIP3"]=2,[2]="ambient/water/drip3.wav",
["DRIP4"]=3,[3]="ambient/water/drip4.wav",
["DRIP5"]=4,[4]="ambient/water/drip5.wav",
["ERROR1"]=5,[5]="buttons/button10.wav",
["CONFIRM1"]=6,[6]="buttons/button3.wav",
["CONFIRM2"]=7,[7]="buttons/button14.wav",
["CONFIRM3"]=8,[8]="buttons/button15.wav",
["CONFIRM4"]=9,[9]="buttons/button17.wav",
["SILENT"]=10,
}
local notificationsMap={
["GENERIC"]=0,
["ERROR"]=1,
["UNDO"]=2,
["HINT"]=3,
["CLEANUP"]=4,
}





























do

 function SF.AddNotify(ply,msg,type,duration,sound)
if ply==LocalPlayer()then
 print(msg)
GAMEMODE:AddNotify(msg,notificationsMap[type],duration)
if soundsMap[sound]then
 local path=soundsMap[soundsMap[sound]]
if path then
 surface.PlaySound(path)
end
 end
 end
 end

 net.Receive("starfall_addnotify",function()
local msg,type,duration,sound=net.ReadString(),net.ReadUInt(8),net.ReadFloat(),net.ReadUInt(8)
print(msg)
GAMEMODE:AddNotify(msg,type,duration)
if soundsMap[sound]then
 local path=soundsMap[soundsMap[sound]]
if path then
 surface.PlaySound(path)
end
 end
 end)

function SF.HTTPNotify(ply,url)
local plyStr
 if ply==SF.Superuser then
 plyStr="Superuser"
elseif Ent_IsValid(ply)then
 plyStr=Ply_Nick(ply).. " [".. Ply_SteamID(ply).. "]"
else
 plyStr="Invalid user"
end
 MsgC(Color(255,255,0),"SF HTTP: ".. plyStr .. ": requested url ",Color(255,255,255),url,"\n")
end

 net.Receive("starfall_print",function()
local console=net.ReadBool()
local recv={}
for i=1,net.ReadUInt(32)do
 recv[i]=net.ReadType()
end
 if console then
 table.insert(recv,"\n")
MsgC(unpack(recv))
else
 chat.AddText(unpack(recv))
end
 end)
end


do
 local middleclass={
_VERSION='middleclass v4.1.1',
_DESCRIPTION='Object Orientation for Lua',
_URL='https://github.com/kikito/middleclass',
_LICENSE=[[
		MIT LICENSE

		Copyright (c) 2011 Enrique García Cota

		Permission is hereby granted, free of charge, to any person obtaining a
		copy of this software and associated documentation files (the
		"Software"), to deal in the Software without restriction, including
		without limitation the rights to use, copy, modify, merge, publish,
		distribute, sublicense, and/or sell copies of the Software, and to
		permit persons to whom the Software is furnished to do so, subject to
		the following conditions:

		The above copyright notice and this permission notice shall be included
		in all copies or substantial portions of the Software.

		THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
		OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
		MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
		IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
		CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
		TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
		SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
		]]
}

local function _createIndexWrapper(aClass,f)
if f==nil then
 return aClass.__instanceDict
 else
 return function(self,name)
local value=aClass.__instanceDict[name]

if value~=nil then
 return value
 elseif isfunction(f)then
 return(f(self,name))
else
 return f[name]
end
 end
 end
 end

 local function _propagateInstanceMethod(aClass,name,f)
f=name=="__index"&&_createIndexWrapper(aClass,f)||f
 aClass.__instanceDict[name]=f

 for subclass in pairs(aClass.subclasses)do
 if rawget(subclass.__declaredMethods,name)==nil then
 _propagateInstanceMethod(subclass,name,f)
end
 end
 end

 local function _declareInstanceMethod(aClass,name,f)
aClass.__declaredMethods[name]=f

 if f==nil&&aClass.super then
 f=aClass.super.__instanceDict[name]
end

 _propagateInstanceMethod(aClass,name,f)
end

 local function _tostring(self)return "class ".. self.name end
 local function _call(self,...)return self:new(...)end

 local function _createClass(name,super)
local dict={}
dict.__index=dict

 local aClass={name=name,super=super,static={},
__instanceDict=dict,__declaredMethods={},
subclasses=setmetatable({},{__mode='k'})}

if super then
 setmetatable(aClass.static,{
__index=function(_,k)
local result=rawget(dict,k)
if result==nil then
 return super.static[k]
end
 return result
 end
})
else
 setmetatable(aClass.static,{__index=function(_,k)return rawget(dict,k)end})
end

 setmetatable(aClass,{__index=aClass.static,__tostring=_tostring,
__call=_call,__newindex=_declareInstanceMethod})

return aClass
 end

 local function _includeMixin(aClass,mixin)
assert(istable(mixin),"mixin must be a table")

for name,method in pairs(mixin)do
 if name~="included"&&name~="static"then aClass[name]=method end
 end

 for name,method in pairs(mixin.static||{})do
 aClass.static[name]=method
 end

 if isfunction(mixin.included)then mixin:included(aClass)end
 return aClass
 end

 local DefaultMixin={
__tostring=function(self)return "instance of ".. tostring(self.class)end,

initialize=function(self,...)end,

isInstanceOf=function(self,aClass)
return istable(aClass)
&&istable(self)
&&(self.class==aClass
||istable(self.class)
&&isfunction(self.class.isSubclassOf)
&&self.class:isSubclassOf(aClass))
end,

static={
allocate=function(self)
assert(istable(self),"Make sure that you are using 'Class:allocate' instead of 'Class.allocate'")
return setmetatable({class=self},self.__instanceDict)
end,

new=function(self,...)
assert(istable(self),"Make sure that you are using 'Class:new' instead of 'Class.new'")
local instance=self:allocate()
instance:initialize(...)
return instance
 end,

subclass=function(self,name)
assert(istable(self),"Make sure that you are using 'Class:subclass' instead of 'Class.subclass'")
assert(isstring(name),"You must provide a name(string) for your class")

local subclass=_createClass(name,self)

for methodName,f in pairs(self.__instanceDict)do
 _propagateInstanceMethod(subclass,methodName,f)
end
 subclass.initialize=function(instance,...)return self.initialize(instance,...)end

 self.subclasses[subclass]=true
 self:subclassed(subclass)

return subclass
 end,

subclassed=function(self,other)end,

isSubclassOf=function(self,other)
return istable(other)&&
istable(self.super)&&
(self.super==other||self.super:isSubclassOf(other))
end,

include=function(self,...)
assert(istable(self),"Make sure you that you are using 'Class:include' instead of 'Class.include'")
for _,mixin in ipairs({...})do _includeMixin(self,mixin)end
 return self
 end
}
}

local checkluatype=SF.CheckLuaType
 function SF.Class(name,super)
checkluatype(name,TYPE_STRING)
if super~=nil then checkluatype(super,TYPE_TABLE)end
 return super&&super:subclass(name)||_includeMixin(_createClass(name),DefaultMixin)
end
end


do
 local function checkregex(data,pattern)
local limits={[0]=50000000,15000,500,150,70,40}
local stripped,nrepl,nrepl2

 stripped,nrepl=string.gsub(pattern,"%%.","")

stripped,nrepl2=string.gsub(stripped,"%[.-%]","")

stripped=string.gsub(stripped,"[()]","")

local n=0 for i in string.gmatch(stripped,"[%+%-%*]")do n=n+1 end
 local msg
 if n<=#limits then
 if#data*(#stripped+nrepl - n+nrepl2)>limits[n]then msg=n.." ext search length too long ("..limits[n].." max)"else return end
 else
 msg="too many extenders"
end
 SF.Throw("Regex is too complex! ".. msg,3)
end
 SF.CheckPattern=checkregex

 local checkluatype=SF.CheckLuaType
 local string_library={}
string_library.byte=string.byte
 string_library.char=string.char
 string_library.comma=string.Comma string_library.Comma=string.Comma
 string_library.dump=string.dump
 string_library.endsWith=string.EndsWith string_library.EndsWith=string.EndsWith
 function string_library.format(s,...)
checkluatype(s,TYPE_STRING)
for i=1,select("#",...)do
 if istable(select(i,...))then SF.Throw("Cannot use table in string.format!",2)end
 end
 return string.format(s,...)
end
 string_library.formattedTime=string.FormattedTime string_library.FormattedTime=string.FormattedTime
 string_library.getChar=string.GetChar string_library.GetChar=string.GetChar
 string_library.getExtensionFromFilename=string.GetExtensionFromFilename string_library.GetExtensionFromFilename=string.GetExtensionFromFilename
 string_library.getFileFromFilename=string.GetFileFromFilename string_library.GetFileFromFilename=string.GetFileFromFilename
 string_library.getPathFromFilename=string.GetPathFromFilename string_library.GetPathFromFilename=string.GetPathFromFilename
 function string_library.explode(pattern,data,withpattern)
if withpattern then
 checkluatype(data,TYPE_STRING)
checkluatype(pattern,TYPE_STRING)
checkregex(data,pattern)
end
 return string.Explode(pattern,data,withpattern)
end
 string_library.Explode=string_library.explode
 function string_library.find(data,pattern,start,noPatterns)
if!noPatterns then
 checkluatype(data,TYPE_STRING)
checkluatype(pattern,TYPE_STRING)
checkregex(data,pattern)
end
 return string.find(data,pattern,start,noPatterns)
end
 function string_library.match(data,pattern,start)
checkluatype(data,TYPE_STRING)
checkluatype(pattern,TYPE_STRING)
checkregex(data,pattern)
return string.match(data,pattern,start)
end
 function string_library.gmatch(data,pattern)
checkluatype(data,TYPE_STRING)
checkluatype(pattern,TYPE_STRING)
checkregex(data,pattern)
return string.gmatch(data,pattern)
end
 string_library.gfind=string_library.gmatch
 function string_library.gsub(data,pattern,replacement,max)
if debug.getinfo(128)then error("stack overflow")end
 checkluatype(data,TYPE_STRING)
checkluatype(pattern,TYPE_STRING)
checkregex(data,pattern)
return string.gsub(data,pattern,replacement,max)
end
 string_library.implode=string.Implode string_library.Implode=string.Implode
 local function javascriptSafe(str)
checkluatype(str,TYPE_STRING)
return string.JavascriptSafe(str)
end
 string_library.replace=string.Replace string_library.Replace=string.Replace
 string_library.javascriptSafe=javascriptSafe string_library.JavascriptSafe=javascriptSafe
 string_library.left=string.Left string_library.Left=string.Left
 string_library.len=string.len
 string_library.lower=string.lower
 string_library.niceSize=string.NiceSize string_library.NiceSize=string.NiceSize
 string_library.niceTime=string.NiceTime string_library.NiceTime=string.NiceTime
 local function patternSafe(str)
checkluatype(str,TYPE_STRING)
return string.PatternSafe(str)
end
 string_library.patternSafe=patternSafe string_library.PatternSafe=patternSafe
 string_library.reverse=string.reverse
 string_library.right=string.Right string_library.Right=string.Right
 string_library.setChar=string.SetChar string_library.SetChar=string.SetChar
 string_library.split=string.Split string_library.Split=string.Split
 string_library.startWith=string.StartWith string_library.StartWith=string.StartWith
 string_library.startsWith=string.StartsWith string_library.StartsWith=string.StartsWith
 string_library.stripExtension=string.StripExtension string_library.StripExtension=string.StripExtension
 string_library.sub=string.sub
 string_library.toMinutesSeconds=string.ToMinutesSeconds string_library.ToMinutesSeconds=string.ToMinutesSeconds
 string_library.toMinutesSecondsMilliseconds=string.ToMinutesSecondsMilliseconds string_library.ToMinutesSecondsMilliseconds=string.ToMinutesSecondsMilliseconds
 string_library.toTable=string.ToTable string_library.ToTable=string.ToTable
 function string_library.trim(str,c)
if c~=nil then checkluatype(c,TYPE_STRING)c=c.."*"else c="%s*"end checkregex(str,c)
local _,start=string.find(str,"^"..c)
local stop=string.find(str,c.."$")
return string.sub(str,start+1,stop - 1)
end
 string_library.Trim=string_library.trim
 function string_library.trimLeft(str,c)
if c~=nil then checkluatype(c,TYPE_STRING)c=c.."*"else c="%s*"end checkregex(str,c)
local _,start=string.find(str,"^"..c)
return string.sub(str,start+1)
end
 string_library.TrimLeft=string_library.trimLeft
 function string_library.trimRight(str,c)
if c~=nil then checkluatype(c,TYPE_STRING)c=c.."*"else c="%s*"end checkregex(str,c)
local stop=string.find(str,c.."$")
return string.sub(str,1,stop - 1)
end
 string_library.TrimRight=string_library.trimRight
 string_library.upper=string.upper
 string_library.normalizePath=SF.NormalizePath


 string_library.utf8char=utf8.char
 string_library.utf8codepoint=utf8.codepoint
 string_library.utf8codes=utf8.codes
 string_library.utf8force=utf8.force
 string_library.utf8len=utf8.len
 string_library.utf8offset=utf8.offset

 local max_rep=1000000
 function string_library.rep(str,rep,sep)
if#str*rep+(sep&&#sep||0)*rep>max_rep then SF.Throw("Max string.rep length is ".. max_rep,2)end

 return string.rep(str,rep,sep)
end
 SF.SafeStringLib=string_library
end






include("instance.lua")
include("preprocessor.lua")
include("permissions/core.lua")
include("editor/editor.lua")
include("transfer.lua")
do
 include("toolscreen.lua")
end

do
 local function compileModule(source,path)
local ok,init=xpcall(function()local r=(source&&CompileString(source,path)||CompileFile(path))r=r&&r()return r end,debug.traceback)
if!ok then
 ErrorNoHalt("[SF] Attempt to load bad module: ".. path .. "\n".. init .. "\n")
init=nil
 end
 return init
 end

 local function addModule(name,path,shouldrun)
local source,init






 do
 if shouldrun then
 init=compileModule(nil,path)
end
 end
 local tbl=SF.Modules[name]
if!tbl then tbl={}SF.Modules[name]=tbl end
 tbl[path]={source=source,init=init}
end

 local function loadModules(folder,shouldrun)
local l=file.Find(folder.."*.lua","LUA")
for _,filename in pairs(l)do
 local path=folder..filename
 addModule(string.StripExtension(filename),path,shouldrun)
end
 end

 hook.Add("Initialize","SF",function()
loadModules("starfall/libs_sh/",SERVER||CLIENT)
loadModules("starfall/libs_sv/",SERVER)
loadModules("starfall/libs_cl/",CLIENT)
SF.Permissions.includePermissions()
SF.Permissions.loadPermissions()







hook.Remove("Initialize","SF")
end)





















































































do
 net.Receive("sf_receivelibrary",function(len)
net.ReadStarfall(nil,function(ok,data)
if ok then
 SF.ReloadingLibrary=true
 SF.Modules[data.mainfile]={}
print("Reloaded library: ".. data.mainfile)
for k,code in pairs(data.files)do
 local modname,path=string.match(k,"(.+):(.+)")
local t=SF.Modules[modname]
if!t then t={}SF.Modules[modname]=t end
 local shouldrun
 if string.find(path,"starfall/libs_sv",1,true)then
 shouldrun=SERVER
 elseif string.find(path,"starfall/libs_sh",1,true)then
 shouldrun=true
 elseif string.find(path,"starfall/libs_cl",1,true)then
 shouldrun=CLIENT
 end
 local t2=t[path]
if!t2 then t2={}t[path]=t2 end
 t2.source=code
 if shouldrun then
 t2.init=compileModule(code,path)
SF.Permissions.loadPermissions()
end
 end
 SF.ReloadingLibrary=false
 end
 end)
end)
end
end
