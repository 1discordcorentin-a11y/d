-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/builtins.lua

local checkluatype=SF.CheckLuaType
local dgetmeta=debug.getmetatable
local IsValid=FindMetaTable("Entity").IsValid

SF.Permissions.registerPrivilege("console.command","Console command","Allows the starfall to run console commands")

local userdataLimit,restartCooldown,printBurst,concmdBurst





do
 SF.Permissions.registerPrivilege("enablehud","Allow enabling hud","Allows the starfall to enable hud rendering",{client={default=1}})
restartCooldown=CreateConVar("sf_restart_cooldown_cl",5,FCVAR_ARCHIVE,"The cooldown for using restart() on the same chip.",0.1,60)
end






SF.RegisterLibrary("os")





SF.RegisterLibrary("debug")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local haspermission=instance.player~=SF.Superuser&&SF.Permissions.hasAccess||function()return true end

local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap

local builtins_library=instance.env

local vunwrap1,vunwrap2
local aunwrap1,aunwrap2
instance:AddHook("initialize",function()
vunwrap1,vunwrap2=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2
 aunwrap1,aunwrap2=ang_meta.QuickUnwrap1,ang_meta.QuickUnwrap2
end)









function builtins_library.chip()
return ewrap(instance.entity)
end



function builtins_library.superuser()
return instance.player==SF.Superuser
end



function builtins_library.owner()
return instance.Types.Player.Wrap(instance.player==SF.Superuser&&game.GetWorld()||instance.player)
end




function builtins_library.player(num)
if num~=nil then
 checkluatype(num,TYPE_NUMBER)
return instance.Types.Player.Wrap(Player(num))
end

 return SERVER&&builtins_library.owner()||instance.Types.Player.Wrap(LocalPlayer())
end





function builtins_library.entity(num)
checkluatype(num,TYPE_NUMBER)
return owrap(Entity(num))
end








builtins_library.select=select






builtins_library.tostring=tostring







builtins_library.tonumber=tonumber








builtins_library.ipairs=ipairs








builtins_library.pairs=pairs







function builtins_library.sortedPairs(tbl,predicate)
checkluatype(tbl,TYPE_TABLE)
if predicate~=nil then checkluatype(predicate,TYPE_FUNCTION)else predicate=function(a,b)return a[1]<b[1]end end

 local sortedTbl={}
for k,v in pairs(tbl)do sortedTbl[#sortedTbl+1]={k,v}end
 table.sort(sortedTbl,predicate)

local i=0
 return function()i=i+1 return unpack(sortedTbl[i]||{})end
end





function builtins_library.type(obj)
local tp=getmetatable(obj)
return isstring(tp)&&tp||type(obj)
end








builtins_library.next=next








builtins_library.unpack=unpack







builtins_library.setmetatable=setmetatable






builtins_library.isnumber=isnumber






builtins_library.isstring=isstring






builtins_library.istable=istable






builtins_library.isbool=isbool






builtins_library.isfunction=isfunction






builtins_library.getmetatable=function(tbl)
if TypeID(tbl)~=TYPE_TABLE then return end
 return getmetatable(tbl)
end






builtins_library.crc=util.CRC




builtins_library.CLIENT=CLIENT




builtins_library.SERVER=SERVER




builtins_library.OWNER=CLIENT&&instance.player==LocalPlayer()





builtins_library.isFirstTimePredicted=IsFirstTimePredicted





function builtins_library.cpuUsed()
return instance.perf.cpuTotal
end



function builtins_library.cpuAverage()
return instance.perf:getAverageCpu()
end





builtins_library.ramUsed=gcinfo



function builtins_library.ramAverage()
return instance.perf:getAverageRam()
end



function builtins_library.ramMax()
return SF.RamCap:GetInt()
end



function builtins_library.version()


do
 return GetGlobal2String("SF.Version")
end
end



function builtins_library.cpuTotalUsed()
local total=0
 for instance,_ in pairs(SF.playerInstances[instance.player])do
 total=total+instance.perf.cpuTotal
 end
 return total
end



function builtins_library.cpuTotalAverage()
local total=0
 for instance,_ in pairs(SF.playerInstances[instance.player])do
 total=total+instance.perf:getAverageCpu()
end
 return total
end




function builtins_library.cpuMax()
return instance.perf.cpuLimit
end



function builtins_library.setSoftQuota(quota)
checkluatype(quota,TYPE_NUMBER)
instance.perf.cpuSoftLimit=instance.perf.cpuLimit*math.Clamp(quota,0,1)
end






function builtins_library.hasPermission(perm,obj)
checkluatype(perm,TYPE_STRING)
if!SF.Permissions.privileges[perm]then SF.Throw("Permission doesn't exist",2)end
 return haspermission(instance,ounwrap(obj),perm)
end

 do











 function builtins_library.setupPermissionRequest(perms,desc,showOnUse)
checkluatype(desc,TYPE_STRING)
checkluatype(perms,TYPE_TABLE)
local c=#perms
 if#desc>400 then
 SF.Throw("Description too long.")
end
 local privileges=SF.Permissions.privileges
 local overrides={}
for I=1,c do
 local v=perms[I]
if isstring(v)then
 if!privileges[v]then
 SF.Throw("Invalid permission name: "..v)
end
 if!privileges[v].overridable then
 SF.Throw("Only client controlled permissions are requestable: "..v)
end
 overrides[v]=true
 end
 end
 instance.permissionRequest={}
instance.permissionRequest.overrides=overrides
 instance.permissionRequest.description=string.gsub(desc,'%s+$','')
instance.permissionRequest.showOnUse=showOnUse==true

 end




 function builtins_library.permissionRequestSatisfied()
return SF.Permissions.permissionRequestSatisfied(instance)
end

 local sentPermRequest=false


 function builtins_library.sendPermissionRequest()
if!SF.IsHUDActive(instance.entity)then SF.Throw("Player isn't connected to HUD!",2)end
 if sentPermRequest then SF.Throw("Can only send the permission request once!",2)end
 if instance.permissionRequest&&!SF.Permissions.permissionRequestSatisfied(instance)&&!(SF.permPanel&&SF.permPanel:IsValid())then
 sentPermRequest=true
 local pnl=vgui.Create("SFChipPermissions")
if pnl then
 pnl:OpenForChip(instance.entity)
SF.permPanel=pnl
 end
 end
 end

end


local os_library=instance.Libraries.os





os_library.clock=os.clock







os_library.date=function(format,time)
if format~=nil then
 for v in string.gmatch(format,"%%(.?)")do if!string.match(v,"[%%aAbBcCdDSHeUmMjIpwxXzZyY]")then SF.Throw("Bad date format",2)end end
 end
 return os.date(format,time)
end






os_library.difftime=os.difftime






os_library.time=os.time




os_library.isWindows=system.IsWindows




os_library.isLinux=system.IsLinux




os_library.isOSX=system.IsOSX






function builtins_library.getLibraries()
return instance.Libraries
end





function builtins_library.rawset(tbl,key,value)
checkluatype(tbl,TYPE_TABLE)
rawset(tbl,key,value)
end





function builtins_library.rawget(table,key)
checkluatype(table,TYPE_TABLE)
return rawget(table,key)
end

local function printTableX(t,indent,alreadyprinted)
local meta=debug.getmetatable(t)
if meta&&meta.__printtable then
 t=meta.__printtable()
end
 if next(t)then
 for k,v in builtins_library.pairs(t)do
 if SF.GetType(v)=="table"&&!alreadyprinted[v]then
 alreadyprinted[v]=true
 builtins_library.print(string.rep("\t",indent).. tostring(k).. ":")
printTableX(v,indent+1,alreadyprinted)
else
 builtins_library.print(string.rep("\t",indent).. tostring(k).. "\t=\t".. tostring(v))
end
 end
 else
 builtins_library.print(string.rep("\t",indent).."{}")
end
end

local function argsToChat(...)
local n=select('#',...)
local input={...}
local defaultColor=true
 local length=0
 local size=0
 for i=1,n do
 local val=input[i]
local add
 if dgetmeta(val)==col_meta then
 defaultColor=false
 add=Color(val[1],val[2],val[3])
else
 add=tostring(val)
end
 input[i]=add
 end

 local processed={}
if defaultColor then processed[1]=SERVER&&Color(151,211,255)||Color(231,219,116)size=4 end
 local i=1
 while i<=n do
 if isstring(input[i])then
 local j=i+1
 while j<=n&&isstring(input[j])do
 j=j+1
 end
 if i==(j-1)then
 local result=input[i]
length=length+#result
 size=size+#result+2
 processed[#processed+1]=result
 else
 local result=table.concat(input,"\t",i,j-1)
length=length+#result
 size=size+#result+2
 processed[#processed+1]=result
 end
 i=j
 else
 processed[#processed+1]=input[i]
i=i+1
 size=size+4+2
 end
 end
 return processed,length,size
end






instance.argsToChat=argsToChat


SF.argsToChat=argsToChat





























































































































do



 function builtins_library.setName(name)
checkluatype(name,TYPE_STRING)
local e=instance.entity
 if IsValid(e)then
 e.name=string.sub(name,1,256)
end
 end




 function builtins_library.setAuthor(author)
checkluatype(author,TYPE_STRING)
local e=instance.entity
 if IsValid(e)then
 e.author=string.sub(author,1,256)
end
 end




 function builtins_library.setClipboardText(txt)
if instance.player~=LocalPlayer()then return end
 checkluatype(txt,TYPE_STRING)
SetClipboardText(txt)
end





 function builtins_library.printMessage(mtype,text)
checkluatype(text,TYPE_STRING)
if instance.player==LocalPlayer()then
 instance.player:PrintMessage(mtype,text)
elseif instance.player==SF.Superuser then
 LocalPlayer():PrintMessage(mtype,text)
end
 end

 function builtins_library.print(...)
if instance.player==LocalPlayer()then
 chat.AddText(unpack((argsToChat(...))))
elseif instance.player==SF.Superuser then
 chat.AddText(unpack((argsToChat(builtins_library.Color(5,125,222),"[SF] ",builtins_library.Color(255,255,255),...))))
end
 end

 function builtins_library.printConsole(...)
if instance.player==LocalPlayer()then
 local data=argsToChat(...)
table.insert(data,"\n")
MsgC(unpack(data))
end
 end

 function builtins_library.printHud(...)
if!SF.IsHUDActive(instance.entity)then SF.Throw("Player isn't connected to a HUD!",2)end
 local data,strlen,size=argsToChat(builtins_library.Color(5,125,222),"[SF] ",builtins_library.Color(255,255,255),...)
if strlen>52 then SF.Throw("The max printHud string size is 52 chars!",2)end
 for k,v in ipairs(data)do
 if isstring(v)then
 data[k]=string.gsub(v,"[\r\n%z\t]","")
end
 end
 chat.AddText(unpack(data))
end

 function builtins_library.printTable(tbl)
checkluatype(tbl,TYPE_TABLE)
if instance.player==LocalPlayer()||instance.player==SF.Superuser then
 printTableX(tbl,0,{tbl=true})
end
 end

 function builtins_library.concmd(cmd)
checkluatype(cmd,TYPE_STRING)
if instance.player~=LocalPlayer()then SF.Throw((instance.player==SF.Superuser)&&"Superuser can't run concmd!"||"Can't run concmd on other players!",2)end
 if IsConCommandBlocked(cmd)then SF.Throw("Console command is blocked!",2)end
 LocalPlayer():ConCommand(cmd)
end




 function builtins_library.eyeAngles()
return awrap(LocalPlayer():EyeAngles())
end




 function builtins_library.eyePos()
return vwrap(LocalPlayer():EyePos())
end




 function builtins_library.eyeVector()
return vwrap(LocalPlayer():GetAimVector())
end
end





function builtins_library.getScript(path)
checkluatype(path,TYPE_STRING)
local curdir=SF.GetExecutingPath()||""
path=instance.ppdata:ResolvePath(path,curdir)||path
 return instance.source[path],instance.scripts[path]
end





function builtins_library.getScripts(ent)
if ent~=nil then
 ent=eunwrap(ent)
local oinstance=ent.instance
 if!ent.Starfall||!oinstance then
 SF.Throw("Invalid starfall chip",2)
return
 elseif!oinstance.shareScripts&&oinstance.player~=instance.player then
 SF.Throw("Not allowed",2)
return
 end
 return instance.Sanitize(oinstance.source)
end
 local funcs={}
for path,func in pairs(instance.scripts)do
 funcs[path]=func
 end
 return instance.Sanitize(instance.source),funcs
end



function builtins_library.shareScripts(enable)
checkluatype(enable,TYPE_BOOL)
instance.shareScripts=enable
end






function builtins_library.require(path,...)
checkluatype(path,TYPE_STRING)

local curdir=SF.GetExecutingPath()||""
path=instance.ppdata:ResolvePath(path,curdir)||path

 return instance:require(path,...)
end






function builtins_library.requiredir(path,loadpriority)
checkluatype(path,TYPE_STRING)
if loadpriority~=nil then checkluatype(loadpriority,TYPE_TABLE)end

 path=SF.ChoosePath(path,string.GetPathFromFilename(SF.GetExecutingPath()||""),function(testpath)
testpath=testpath .. "/"
for file in pairs(instance.scripts)do
 if testpath==string.GetPathFromFilename(file)then
 return true
 end
 end
 return false
 end)||path

 local returns={}
local alreadyRequired={}

if loadpriority then
 for i=1,#loadpriority do
 local file=path .. "/".. loadpriority[i]
if instance.scripts[file]then
 returns[file]=instance:require(file)
alreadyRequired[file]=true
 end
 end
 end

 path=string.PatternSafe(path)
for file in pairs(instance.scripts)do
 if!alreadyRequired[file]&&(string.match(file,"^"..path.."/[^/]+%.txt$")||string.match(file,"^"..path.."/[^/]+%.lua$"))then
 returns[file]=instance:require(file)
end
 end

 return returns
end






function builtins_library.dofile(path,...)
checkluatype(path,TYPE_STRING)

local curdir=SF.GetExecutingPath()||""
path=instance.ppdata:ResolvePath(path,curdir)||path

 return(instance.scripts[path]||SF.Throw("Can't find file '".. path .. "' (did you forget to --@include it?)",2))(...)
end





function builtins_library.dodir(path,loadpriority)
checkluatype(path,TYPE_STRING)
if loadpriority~=nil then checkluatype(loadpriority,TYPE_TABLE)end

 path=SF.ChoosePath(path,string.GetPathFromFilename(SF.GetExecutingPath()||""),function(testpath)
testpath=testpath .. "/"
for file in pairs(instance.scripts)do
 if testpath==string.GetPathFromFilename(file)then
 return true
 end
 end
 return false
 end)||path

 local returns={}
local alreadyRequired={}

if loadpriority then
 for i=1,#loadpriority do
 local file=path .. "/".. loadpriority[i]
if instance.scripts[file]then
 returns[file]=instance.scripts[file]()
alreadyRequired[file]=true
 end
 end
 end

 path=string.PatternSafe(path)
for file in pairs(instance.scripts)do
 if!alreadyRequired[file]&&(string.match(file,"^"..path.."/[^/]+%.txt$")||string.match(file,"^"..path.."/[^/]+%.lua$"))then
 returns[file]=instance.scripts[file]()
end
 end

 return returns
end








function builtins_library.loadstring(code,identifier,env)
checkluatype(code,TYPE_STRING)
if identifier~=nil then checkluatype(identifier,TYPE_STRING)else identifier="=(load)"end
 if env~=nil then checkluatype(env,TYPE_TABLE)end
 local retval=SF.CompileString(code,"SF:".. identifier,false)
if isfunction(retval)then
 return setfenv(retval,env||instance.env)
end
 return nil,tostring(retval)
end
builtins_library.load=builtins_library.loadstring





































function builtins_library.getMethods(sfType)
checkluatype(sfType,TYPE_STRING)
local typemeta=instance.Types[sfType]
if typemeta then
 return typemeta.Methods
 end
end


local debug_library=instance.Libraries.debug







function debug_library.traceback(thread,message,stacklevel)
local ok,t=pcall(instance.Types.thread.Unwrap,thread)
if ok then
 thread=t.thread
 else
 stacklevel=message
 message=thread
 thread=nil
 end
 if message~=nil then checkluatype(message,TYPE_STRING)end
 if stacklevel~=nil then checkluatype(stacklevel,TYPE_NUMBER)end

 if thread then
 return debug.traceback(thread,message,stacklevel)
elseif message then
 return debug.traceback(message,stacklevel)
else
 return debug.traceback("",stacklevel)
end
end






function debug_library.getinfo(funcOrStackLevel,fields)
if!isfunction(funcOrStackLevel)&&!isnumber(funcOrStackLevel)then SF.ThrowTypeError("function or number",SF.GetType(TfuncOrStackLevel),2)end
 if fields~=nil then checkluatype(fields,TYPE_STRING)end

 local ret=debug.getinfo(funcOrStackLevel,fields)
if ret then
 ret.func=nil
 return ret
 end
end






function debug_library.getlocal(funcOrStackLevel,index)
if!isfunction(funcOrStackLevel)&&!isnumber(funcOrStackLevel)then SF.ThrowTypeError("function or number",SF.GetType(TfuncOrStackLevel),2)end
 checkluatype(index,TYPE_NUMBER)

local name=debug.getlocal(funcOrStackLevel,index)

return name
end

local uncatchable={
["not enough memory"]=true,
["stack overflow"]=true
}

local function get_retvals_vararg(...)
return{...},select('#',...)
end







function builtins_library.pcall(func,...)
local vret,j=get_retvals_vararg(pcall(func,...))

if vret[1]then return unpack(vret,1,j)end

 local err=vret[2]
if dgetmeta(err)==SF.Errormeta then
 if err.userdata~=nil then
 err=err.userdata
 elseif err.uncatchable||uncatchable[err.msg]then
 error(err)
end
 elseif uncatchable[err]then
 SF.Throw(err,2,true)
end

 return false,instance.Sanitize({err})[1]
end

local function xpcall_Callback(err)
return{err,debug.traceback(tostring(err),2)}
end









function builtins_library.xpcall(func,callback,...)
local vret,j=get_retvals_vararg(xpcall(func,xpcall_Callback,...))

if vret[1]then return unpack(vret,1,j)end

 local errData=vret[2]
local err,traceback=errData[1],errData[2]
if dgetmeta(err)==SF.Errormeta then
 if err.userdata~=nil then
 err=err.userdata
 elseif err.uncatchable||uncatchable[err.msg]then
 error(err)
end
 elseif uncatchable[err]then
 SF.Throw(err,2,true)
end

 return false,callback(instance.Sanitize({err})[1],traceback)
end





function builtins_library.try(func,catch)
local ok,err=pcall(func)
if ok then return end

 if dgetmeta(err)==SF.Errormeta then
 if err.userdata~=nil then
 err=err.userdata
 elseif err.uncatchable||uncatchable[err.msg]then
 error(err)
end
 elseif uncatchable[err]then
 SF.Throw(err,2,true)
end
 if catch then catch(instance.Sanitize({err})[1])end
end






function builtins_library.throw(msg,level,uncatchable)
SF.Throw(msg,1+(level||1),uncatchable)
end






function builtins_library.error(msg,level)
SF.Throw(msg,1+(level||1),false,msg)
end







builtins_library.assert=assert




function builtins_library.isValid(object)

if!object then return false end
 if!object.isValid then return false end

 return object:isValid()

end








function builtins_library.worldToLocal(pos,ang,newSystemOrigin,newSystemAngles)

local localPos,localAngles=WorldToLocal(
vunwrap1(pos),
aunwrap1(ang),
vunwrap2(newSystemOrigin),
aunwrap2(newSystemAngles)
)

return vwrap(localPos),awrap(localAngles)
end








function builtins_library.localToWorld(localPos,localAng,originPos,originAngle)

local worldPos,worldAngles=LocalToWorld(
vunwrap1(localPos),
aunwrap1(localAng),
vunwrap2(originPos),
aunwrap2(originAngle)
)

return vwrap(worldPos),awrap(worldAngles)
end





function builtins_library.enableHud(ply,active)
ply=SERVER&&eunwrap(ply)||LocalPlayer()
checkluatype(active,TYPE_BOOL)

if(SERVER&&(ply==instance.player||instance.player==SF.Superuser))||(CLIENT&&haspermission(instance,nil,"enablehud"))||(!active&&SF.IsHUDActive(instance.entity,ply))then
 SF.EnableHud(ply,instance.entity,nil,active)
else
 local vehicle=ply:GetVehicle()
if IsValid(vehicle)&&SF.Permissions.getOwner(vehicle)==instance.player then
 SF.EnableHud(ply,instance.entity,vehicle,active)
else
 SF.Throw("Player must be sitting in owner's vehicle or be owner of the chip!",2)
end
 end
end




function builtins_library.restart(chip)
if chip then
 chip=eunwrap(chip)
if!(chip.Starfall&&chip.sfdata)then SF.Throw("Entity has no starfall data",2)end
 if chip.owner~=instance.player then SF.Throw("You don't own that starfall",2)end
 else
 chip=instance.entity
 end

 local now=CurTime()
if(chip.nextRestartTime||0)>now then SF.Throw("That starfall is on restart() cooldown",2)end

 chip.nextRestartTime=now+restartCooldown:GetFloat()

timer.Simple(0,function()
if IsValid(chip)then
 chip:Compile()
end
 end)
end






builtins_library.class=SF.Class

end
