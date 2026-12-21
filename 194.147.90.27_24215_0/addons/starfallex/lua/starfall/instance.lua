-- oink.industries
-- lua source: addons/starfallex/lua/starfall/instance.lua






local dsethook,dgethook=debug.sethook,debug.gethook
local dgetmeta=debug.getmetatable
local SysTime=SysTime

local ENTMETA=FindMetaTable("Entity")
local Ent_IsValid,Ent_IsWorld=ENTMETA.IsValid,ENTMETA.IsWorld









do
 SF.cpuQuota=CreateConVar("sf_timebuffer_cl",0.006,FCVAR_ARCHIVE,"The max average the CPU time can reach.")
SF.cpuOwnerQuota=CreateConVar("sf_timebuffer_cl_owner",0.015,FCVAR_ARCHIVE,"The max average the CPU time can reach for your own chips.")
SF.cpuBufferN=CreateConVar("sf_timebuffersize_cl",100,FCVAR_ARCHIVE,"The window width of the CPU time quota moving average.")
SF.cpuGlobalQuota=CreateConVar("sf_timebuffer_cl_global",0,FCVAR_ARCHIVE,"The max total average CPU time of all players combined. 0 disables the limit.")
SF.softLockProtection=CreateConVar("sf_timebuffersoftlock_cl",1,FCVAR_ARCHIVE,"Enable Cpu-time limiting on other player's chips.")
SF.softLockProtectionOwner=CreateConVar("sf_timebuffersoftlock_cl_owner",1,FCVAR_ARCHIVE,"Enable Cpu-time limiting on your own chips.")
SF.softLockProtectionSuperUser=CreateConVar("sf_timebuffersoftlock_superuser",0,{FCVAR_ARCHIVE,FCVAR_REPLICATED},"Determines whether CPU checks should be done for superusers as well?")
SF.RamCap=CreateConVar("sf_ram_max_cl",1500000,FCVAR_ARCHIVE,"If ram exceeds this limit (in kB), starfalls will be terminated")
SF.CvarEnabled=CreateConVar("sf_enabled_cl","1",{FCVAR_ARCHIVE,FCVAR_USERINFO,FCVAR_DONTRECORD},"Enable clientside starfall")
SF.CvarNotifyErrors=CreateConVar("sf_notify_cl","3",FCVAR_ARCHIVE,"Chip error notification level (0=off, 1=self only, 2=filter common spam, 3=all)")
end
local ramlimit
SF.CvarCallback(SF.RamCap,function(val)ramlimit=val end,"number")
local globalquota
SF.CvarCallback(SF.cpuGlobalQuota,function(val)globalquota=val end,"number")

SF.Instance={}
SF.Instance.__index=SF.Instance



SF.allInstances={}












do
 SF.playerInstances=setmetatable({},{__index=function()return{}end})
end

local plyPrecacheTimeBurst=SF.BurstObject("model_precache_time","Model precache time",5,0.2,"The rate allowed model precache time regenerates.","Amount of allowed model precache time.")

function SF.Instance.Compile(code,mainfile,player,entity,superuser)
local ok,message=hook.Run("StarfallCanCompile",code,mainfile,player,entity)
if ok==false then return false,{message=message||"StarfallCanCompile hook returned false!",traceback=""}end
 if CLIENT&&!SF.CvarEnabled:GetBool()then return false,{message="Clientside disabled",traceback=""}end

 local instance=setmetatable({},SF.Instance)
instance.entity=entity
 instance.data={}
instance.cpustatestack={}
instance.stackn=0
 instance.sfhooks={}
instance.hooks={}
instance.scripts={}
instance.source=code
 instance.mainfile=mainfile
 instance.requires={}
instance.permissionOverrides={}

local ok,ppdata=pcall(SF.Preprocessor,code)
if!ok then return false,{message=ppdata,traceback=""}end
 instance.ppdata=ppdata


 if player:IsWorld()||(CLIENT&&superuser)then
 player=SF.Superuser





 end
 instance.player=player
 instance.playerid=player:SteamID()
instance.playerid64=player:SteamID64()

if player==SF.Superuser then
 instance:setCheckCpu(SF.softLockProtectionSuperUser:GetBool()&&SF.softLockProtection:GetBool())
else


 do
 if SF.BlockedUsers:contains(player:SteamID())then
 return false,{message="User has blocked this player's starfalls",traceback=""}
end

 if LocalPlayer()==player then
 instance:setCheckCpu(SF.softLockProtectionOwner:GetBool())
else
 instance:setCheckCpu(SF.softLockProtection:GetBool())
end
 end
 end

 local ok,err=xpcall(instance.BuildEnvironment,debug.traceback,instance)
if!ok then
 return false,{message="",traceback=err}
end

 for filename,fdata in pairs(ppdata.files)do

 if fdata.datafile then continue end


 if#fdata.precachemodels>0 then
 local startTime=SysTime()
for _,model in pairs(fdata.precachemodels)do
 local ok,err=pcall(plyPrecacheTimeBurst.use,plyPrecacheTimeBurst,instance.player,0)
if!ok then return false,err end
 ok,model=pcall(SF.CheckModel,model,instance.player)
if!ok then return false,model end
 util.PrecacheModel(model)
local newTime=SysTime()
local timeUsed=newTime - startTime
 startTime=newTime

 local obj=plyPrecacheTimeBurst:get(instance.player)
obj.val=obj.val - timeUsed
 end
 end


 if CLIENT&&fdata.owneronly&&LocalPlayer()~=player then continue end


 local serverorclient=fdata.serverorclient
 if(serverorclient=="server"&&CLIENT)||(serverorclient=="client"&&SERVER)then continue end

 local func=SF.CompileString(fdata.code,"SF:"..filename,false)
if isstring(func)then
 return false,{message=func,traceback=""}
end
 debug.setfenv(func,instance.env)

instance.scripts[filename]=func
 end

 hook.Run("StarfallPostInstanceCompile",instance)

return true,instance
end

function SF.Instance:AddHook(name,func)
local hook=self.sfhooks[name]
if hook then
 hook[#hook+1]=func
 else
 self.sfhooks[name]={func}
end
end

function SF.Instance:RunHook(name,...)
local hook=self.sfhooks[name]
if hook then
 for i=1,#hook do
 hook[i](...)
end
 end
end

function SF.RegisterLibrary(name)
SF.Libraries[name]=true
end

function SF.RegisterType(name,weakwrapper,weaksensitive,target_metatable,supertype,customwrappers)
SF.Types[name]={
weakwrapper=weakwrapper,
weaksensitive=weaksensitive,
target_metatable=target_metatable,
supertype=supertype,
customwrappers=customwrappers,
}
end


SF.WrappedEntities={}

function SF.Instance:CleanupWrappedEnt(ent)
for _,meta in ipairs(self.entityMetas)do
 local wrap=meta.sensitive2sf[ent]
if wrap then
 meta.sensitive2sf[ent]=nil
 meta.sf2sensitive[wrap]=nil
 end
 end
end

function SF.Instance:CreateWrapper(metatable,typedata)

local wrap,unwrap


 if typedata.customwrappers then
 wrap,unwrap=typedata.customwrappers(self.CheckType,metatable)
elseif typedata.weakwrapper=="entity"then
 table.insert(self.entityMetas,metatable)

local sf2sensitive,sensitive2sf={},{}
metatable.sensitive2sf=sensitive2sf
 metatable.sf2sensitive=sf2sensitive

 if metatable.supertype then
 local supersensitive2sf=metatable.supertype.sensitive2sf
 local supersf2sensitive=metatable.supertype.sf2sensitive
 function wrap(value)
if value==nil then return nil end
 if sensitive2sf[value]then return sensitive2sf[value]end


 if Ent_IsValid(value)then SF.WrappedEntities[value]=true
 elseif!Ent_IsWorld(value)then value=NULL end

 local tbl=setmetatable({},metatable)
sensitive2sf[value]=tbl
 sf2sensitive[tbl]=value
 supersensitive2sf[value]=tbl
 supersf2sensitive[tbl]=value
 return tbl
 end
 else
 function wrap(value)
if value==nil then return nil end
 if sensitive2sf[value]then return sensitive2sf[value]end
 SF.WrappedEntities[value]=true
 local tbl=setmetatable({},metatable)
sensitive2sf[value]=tbl
 sf2sensitive[tbl]=value
 return tbl
 end
 end
 function unwrap(value)
local ret=sf2sensitive[value]
return ret||self.CheckType(value,metatable,2)||SF.Throw("Object no longer valid",3)
end
 else
 local sf2sensitive=setmetatable({},{__mode=(typedata.weakwrapper&&"k"||"")..(typedata.weaksensitive&&"v"||"")})
local sensitive2sf=setmetatable({},{__mode=(typedata.weaksensitive&&"k"||"")..(typedata.weakwrapper&&"v"||"")})
metatable.sensitive2sf=sensitive2sf
 metatable.sf2sensitive=sf2sensitive

 if metatable.supertype then
 local supersensitive2sf=metatable.supertype.sensitive2sf
 local supersf2sensitive=metatable.supertype.sf2sensitive
 function wrap(value)
if value==nil then return nil end
 if sensitive2sf[value]then return sensitive2sf[value]end
 local tbl=setmetatable({},metatable)
sensitive2sf[value]=tbl
 sf2sensitive[tbl]=value
 supersensitive2sf[value]=tbl
 supersf2sensitive[tbl]=value
 return tbl
 end
 else
 function wrap(value)
if value==nil then return nil end
 if sensitive2sf[value]then return sensitive2sf[value]end
 local tbl=setmetatable({},metatable)
sensitive2sf[value]=tbl
 sf2sensitive[tbl]=value
 return tbl
 end
 end
 function unwrap(value)
local ret=sf2sensitive[value]
return ret||self.CheckType(value,metatable,2)||SF.Throw("Object no longer valid",3)
end
 end

 if typedata.target_metatable then
 self.object_wrappers[typedata.target_metatable]=wrap
 end
 self.object_unwrappers[metatable]=unwrap

 metatable.Wrap=wrap
 metatable.Unwrap=unwrap
end

function SF.Instance:BuildEnvironment()
self.Libraries={}
self.Types={}
self.env={}
self.entityMetas={}

local object_wrappers={}
local object_unwrappers={}
self.object_wrappers=object_wrappers
 self.object_unwrappers=object_unwrappers

 function self.CheckType(val,typ,level)
local meta=dgetmeta(val)
if meta~=typ&&(meta==nil||meta.supertype~=typ||object_unwrappers[meta]==nil)then
 assert(istable(typ)&&typ.__metatable&&isstring(typ.__metatable))
level=(level||1)+2
 SF.ThrowTypeError(typ.__metatable,SF.GetType(val),level)
end
 end

 function self.IsSFType(val)
local metatable=dgetmeta(val)
return metatable&&object_unwrappers[metatable]~=nil
 end


 local safe_types={
[TYPE_NUMBER]=true,
[TYPE_STRING]=true,
[TYPE_BOOL]=true,
[TYPE_NIL]=true,
}

local function WrapObject(object)
local metatable=dgetmeta(object)
if metatable then
 local wrap=object_wrappers[metatable]
if wrap then
 return wrap(object)
else

 if object_unwrappers[metatable]then
 return object
 end
 end
 end

 if safe_types[TypeID(object)]then
 return object
 end

 if metatable&&metatable.__index&&object.IsSFHologram then
 return self.Types.Hologram.Wrap(object)
end
 end
 self.WrapObject=WrapObject

 local function UnwrapObject(object)
local metatable=dgetmeta(object)
if metatable then
 local unwrap=object_unwrappers[metatable]
if unwrap then
 return unwrap(object)
end
 end
 if safe_types[TypeID(object)]then
 return object
 end
 end
 self.UnwrapObject=UnwrapObject

 function self.Sanitize(original)
local completed_tables={}

local function RecursiveSanitize(tbl)
local return_list={}
completed_tables[tbl]=return_list
 for key,value in pairs(tbl)do
 local keyt=TypeID(key)
local valuet=TypeID(value)
if!safe_types[keyt]then
 key=WrapObject(key)||(keyt==TYPE_TABLE&&(completed_tables[key]||RecursiveSanitize(key))||nil)
if key==nil then continue end
 end
 if!safe_types[valuet]then
 value=WrapObject(value)||(valuet==TYPE_TABLE&&(completed_tables[value]||RecursiveSanitize(value))||nil)
end
 return_list[key]=value
 end
 return return_list
 end

 return RecursiveSanitize(original)
end

 function self.Unsanitize(original)
local completed_tables={}

local function RecursiveUnsanitize(tbl)
local return_list={}
completed_tables[tbl]=return_list
 for key,value in pairs(tbl)do
 if TypeID(key)==TYPE_TABLE then
 key=UnwrapObject(key)||completed_tables[key]||RecursiveUnsanitize(key)
if key==nil then continue end
 end
 if TypeID(value)==TYPE_TABLE then
 value=UnwrapObject(value)||completed_tables[value]||RecursiveUnsanitize(value)
end
 return_list[key]=value
 end
 return return_list
 end

 return RecursiveUnsanitize(original)
end

 for name,_ in pairs(SF.Libraries)do
 self.Libraries[name]={}
end

 for name,typedata in pairs(SF.Types)do
 local methods={}
local metatable={__metatable=name,__index=methods,supertype=typedata.supertype,Methods=methods}
self.Types[name]=metatable
 end

 for name,meta in pairs(self.Types)do
 if meta.supertype then
 local supermeta=self.Types[meta.supertype]||error("Failed to find supertype, "..tostring(meta.supertype))
meta.supertype=supermeta
 setmetatable(meta.Methods,{__index=supermeta.Methods})
end
 end

 local typesToCreate=self.Types
 while true do
 local numCreated=0
 local newTypesToCreate={}
for name,meta in pairs(typesToCreate)do
 if meta.supertype&&meta.supertype.Wrap==nil then
 newTypesToCreate[name]=meta
 else
 self:CreateWrapper(meta,SF.Types[name])
numCreated=numCreated+1
 end
 end
 if next(newTypesToCreate)==nil then break end
 if numCreated==0 then error("Failed to create types due to missing subclass: ".. next(newTypesToCreate))end
 typesToCreate=newTypesToCreate
 end

 for name,mod in pairs(SF.Modules)do
 for filename,data in pairs(mod)do
 if data.init then
 local ok,err=xpcall(function()data.init(self)end,debug.traceback)
if!ok then ErrorNoHalt(err)end
 end
 end
 end
 table.Inherit(self.env,self.Libraries)
self.env._G=self.env
 self:DoAliases()
end


function SF.Instance:DoAliases()
self.env.holograms=self.env.hologram
 self.env.sounds=self.env.sound

 local trace=self.env.trace
 if trace then
 trace.trace=trace.line
 trace.traceHull=trace.hull
 end

 local bass_methods=self.Types.Bass&&self.Types.Bass.Methods
 if bass_methods then
 bass_methods.destroy=bass_methods.stop
 end
 local ents_methods=self.Types.Entity&&self.Types.Entity.Methods
 if ents_methods then
 ents_methods.unparent=ents_methods.setParent
 end

 self.env.quotaUsed=self.env.cpuUsed
 self.env.quotaAverage=self.env.cpuAverage
 self.env.quotaTotalUsed=self.env.cpuTotalUsed
 self.env.quotaTotalAverage=self.env.cpuTotalAverage
 self.env.quotaMax=self.env.cpuMax
end


local CpuRamAverage
CpuRamAverage={
getHighestCpu=function(insts)
local maxinst,max=nil,0
 for instance,_ in pairs(insts)do
 if instance.perf.cpuAverage>=max then
 max=instance.perf.cpuAverage
 maxinst=instance
 end
 end
 return maxinst,max
 end,
getHighestPlayerCpu=function(insts)
local worst_ply,worst_time=nil,0
 for pl,insts in pairs(SF.playerInstances)do
 local cputotal=0
 for instance in pairs(insts)do
 cputotal=cputotal+instance.perf.cpuAverage
 end
 if cputotal>worst_time then
 worst_ply,worst_time=pl,cputotal
 end
 end
 return worst_ply,worst_time
 end,
checkTotalCpu=function()
local globaltotal=0
 for pl,insts in pairs(SF.playerInstances)do
 local plquota=math.huge
 local cputotal=0
 for instance in pairs(insts)do
 instance.perf:stop()
cputotal=cputotal+instance.perf.cpuAverage
 plquota=math.min(plquota,instance.perf.cpuLimit)
end

 while cputotal>plquota do

 local maxinst,max=CpuRamAverage.getHighestCpu(insts)
if maxinst then
 maxinst:Error(SF.MakeError("SF: Player cpu time limit reached!",1))
cputotal=cputotal - max
 insts[maxinst]=nil
 else
 break
 end
 end

 globaltotal=globaltotal+cputotal
 end

 while globalquota>0&&globaltotal>globalquota do

 local worst_ply=CpuRamAverage.getHighestPlayerCpu(SF.playerInstances)
if!worst_ply then break end


 local maxinst,max=CpuRamAverage.getHighestCpu(SF.playerInstances[worst_ply])
if maxinst then
 maxinst:Error(SF.MakeError("SF: Global cpu time limit reached!",1))
globaltotal=globaltotal - max
 SF.playerInstances[worst_ply][maxinst]=nil
 else
 break
 end
 end
 end,
__index={
start=function(self)
self.lastSampleTime=SysTime()
end,
stop=function(self)
self.cpuAverage=self:getAverageCpu()
self.ramAverage=self:getAverageRam()
self.cpuTotal=0
 end,
getAverageCpu=function(self)
return self.cpuAverage+(self.cpuTotal - self.cpuAverage)*self.cpuAverageRatio
 end,
getAverageRam=function(self)
return self.ramAverage+(gcinfo()- self.ramAverage)*0.001
 end,
getCpuReadableMetrics=function(self)
return math.Round(self.cpuAverage*1000000),self.cpuAverage/ self.cpuLimit*100
 end,
check=function(self,forceThrow,noThrow)

if debug.getinfo(1024,"")then
 return self:doError("sf stack overflow",true,noThrow,true)
end


 local ram=gcinfo()
if ram>self.ramLimit then
 collectgarbage("step",100)
ram=gcinfo()
end
 local ramAverage=self:getAverageRam()
if ramAverage>self.ramLimit||ram>self.ramHardlimit then
 return self:doError("RAM usage exceeded!",true,noThrow,forceThrow||ram>self.ramHardlimit)
end


 local t=SysTime()
self.cpuTotal=self.cpuTotal+t - self.lastSampleTime
 self.lastSampleTime=t

 local cpuAverage=self:getAverageCpu()
if cpuAverage>self.cpuSoftLimit then
 if cpuAverage>self.cpuLimit then
 return self:doError("CPU usage exceeded! "..string.format("(%dus, %d%%)",cpuAverage*1e6,cpuAverage/ self.cpuLimit*100),true,noThrow,forceThrow||cpuAverage>self.cpuHardLimit)
else
 return self:doError("CPU usage warning!",false,noThrow,false)
end
 end
 end,
doError=function(self,msg,nocatch,noThrow,forceThrow)
if noThrow then
 return SF.MakeError(msg,3,nocatch,true)
else
 local info=debug.getinfo(3,"S")
info=(info&&info.short_src||"[C]")
if forceThrow||string.find(info,"SF:",1,true)then








 SF.Throw(msg,3,nocatch)
end
 end
 end,
},
__call=function(t,instance,averageWeight,cpuLimit,ramLimit)
local ramHardlimit=jit.arch~="x64"&&1200000||16000000
 return setmetatable({
lastSampleTime=0,
cpuTotal=0,
cpuAverage=0,
ramAverage=0,
cpuAverageRatio=1/averageWeight,
instance=instance,
cpuLimit=cpuLimit,
cpuSoftLimit=cpuLimit,
cpuHardLimit=cpuLimit*1.5,
ramLimit=math.min(ramLimit,ramHardlimit*0.95),
ramHardlimit=ramHardlimit
},t)
end
}
setmetatable(CpuRamAverage,CpuRamAverage)




function SF.OnRunningOps(running)

end
SF.runningOps=false

function SF.Instance:setCheckCpu(runWithOps)
if runWithOps then
 self.run=SF.Instance.runWithOps
 self.perf=CpuRamAverage(
self,
SF.cpuBufferN:GetInt(),
(SERVER||LocalPlayer()~=self.player)&&SF.cpuQuota:GetFloat()||SF.cpuOwnerQuota:GetFloat(),
ramlimit
)
function self:checkCpu()
self.perf:check(true)
end
 function self.checkCpuHook()
self.perf:check()
end
 function self:pushCpuCheck(callback)
self.cpustatestack[#self.cpustatestack+1]=(dgethook()||false)
local enabled=callback~=nil
 if SF.runningOps~=enabled then
 SF.runningOps=enabled
 SF.OnRunningOps(enabled)
end
 dsethook(callback,"",2000)
end
 function self:popCpuCheck()
local callback=(table.remove(self.cpustatestack)||nil)
dsethook(callback,"",2000)
local enabled=callback~=nil
 if SF.runningOps~=enabled then
 SF.runningOps=enabled
 SF.OnRunningOps(enabled)
end
 end
 else
 self.run=SF.Instance.runWithoutOps
 self.perf=CpuRamAverage(
self,
math.huge,
math.huge,
math.huge
)
function self.checkCpu()end
 function self.checkCpuHook()end
 function self.pushCpuCheck()end
 function self.popCpuCheck()end
 end
end

function SF.Instance:runExternal(func,...)
self:pushCpuCheck()
local ok,err=xpcall(func,debug.traceback,...)
self:popCpuCheck()
return ok,err
end

local function makeError(err)
if dgetmeta(err)~=SF.Errormeta then err=SF.MakeError(err,1)end
 return err
end

function SF.Instance:runWithOps(func,...)
if self.stackn==0 then
 self.perf:start()
elseif self.stackn==128 then
 return{false,SF.MakeError("sf stack overflow",1,true,true)}
end

 self.stackn=self.stackn+1
 self:pushCpuCheck(self.checkCpuHook)
local tbl={xpcall(func,makeError,...)}
self:popCpuCheck()
self.stackn=self.stackn - 1

 if tbl[1]then
 local r=self.perf:check(true,true)
if r then tbl={false,r}end
 end

 return tbl
end

function SF.Instance:runWithoutOps(func,...)
return{xpcall(func,makeError,...)}
end

function SF.Instance:initialize()
SF.allInstances[self]=true
 local plyInsts=rawget(SF.playerInstances,self.player)
if plyInsts then plyInsts[self]=true else SF.playerInstances[self.player]={[self]=true}end

 self:RunHook("initialize")

local func=self.scripts[self.mainfile]
if func then
 local tbl=self:run(func)
if!tbl[1]then
 local err=makeError(tbl[2])
self:Error(err)
return false,err
 end
 end

 return true
end

function SF.Instance:runScriptHook(hook,...)
local hooks=self.hooks[hook]
if!hooks then return{}end
 local tbl
 for name,func in hooks:pairs()do
 tbl=self:run(func,...)
if!tbl[1]then
 local err=makeError(tbl[2])
err.message="Hook '".. hook .. "' errored with: ".. tostring(err.message)
self:Error(err)
return tbl
 end
 end
 return tbl
end

function SF.Instance:runScriptHookForResult(hook,...)
local hooks=self.hooks[hook]
if!hooks then return{}end
 local tbl
 for name,func in hooks:pairs()do
 tbl=self:run(func,...)
if tbl[1]then
 if tbl[2]~=nil then
 break
 end
 else
 local err=makeError(tbl[2])
err.message="Hook '".. hook .. "' errored with: ".. tostring(err.message)
self:Error(err)
return tbl
 end
 end
 return tbl
end

function SF.Instance:runFunction(func,...)
local tbl=self:run(func,...)
if!tbl[1]then
 local err=makeError(tbl[2])
err.message="Callback errored with: ".. tostring(err.message)
self:Error(err)
end

 return tbl
end

local requireSentinel={}
function SF.Instance:require(path,...)
local loaded=self.requires
 if loaded[path]==requireSentinel then
 SF.Throw("Cyclic require loop detected!",3)
elseif loaded[path]then
 return loaded[path]
else
 local func=self.scripts[path]||SF.Throw("Can't find file '".. path .. "' (did you forget to --@include it?)",3)
loaded[path]=requireSentinel
 local ret=func(...)
loaded[path]=ret||true
 return ret
 end
end

function SF.Instance:deinitialize()
self:RunHook("deinitialize")
SF.allInstances[self]=nil
 SF.playerInstances[self.player][self]=nil
 if table.IsEmpty(SF.playerInstances[self.player])then SF.playerInstances[self.player]=nil end

 self.error=true
 local noop=function()return{}end
 self.runScriptHook=noop
 self.runScriptHookForResult=noop
 self.runFunction=noop
 self.deinitialize=noop
 self.Error=noop
end

hook.Add("Think","SF_Think",function()


if SF.runningOps then
 debug.sethook()
SF.runningOps=false
 SF.OnRunningOps(false)
ErrorNoHalt("[Starfall] ERROR: This should not happen, bad addons?\n")
end

 for instance in pairs(SF.allInstances)do
 instance:runScriptHook("think")
end
 CpuRamAverage.checkTotalCpu()
end)

hook.Add("EntityRemoved","SF_EntityRemoved",function(ent,snapshot)
for instance in pairs(SF.allInstances)do
 if instance.hooks.entityremoved then
 instance:runScriptHook("entityremoved",instance.WrapObject(ent),snapshot)
end
 end

 if SF.WrappedEntities[ent]then



 do
 timer.Simple(0,function()
if!Ent_IsValid(ent)then
 for instance in pairs(SF.allInstances)do instance:CleanupWrappedEnt(ent)end
 SF.WrappedEntities[ent]=nil
 end
 end)
end
 end
end)

function SF.Instance:Error(err)
self:pushCpuCheck()
self.perf:stop()
if self.runOnError then
 self.runOnError(err)
else

 self:deinitialize()
end
 self:popCpuCheck()
end
