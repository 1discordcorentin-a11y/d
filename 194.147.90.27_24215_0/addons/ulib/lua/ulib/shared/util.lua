-- oink.industries
-- lua source: addons/ulib/lua/ulib/shared/util.lua






local dataFolder="data"



















function ULib.fileExists(f,noMount)
if noMount then return file.Exists(f,"MOD")end

 local isDataFolder=f:lower():sub(1,dataFolder:len())~=dataFolder
 fWoData=f:sub(dataFolder:len()+2)

return file.Exists(f,"GAME")||(isDataFolder&&file.Exists(fWoData,"DATA"))
end




















function ULib.fileRead(f,noMount)
local existsWoMount=ULib.fileExists(f,true)

if noMount then
 if!existsWoMount then
 return nil
 end

 return file.Read(f,"MOD")
end

 local isDataFolder=f:lower():sub(1,dataFolder:len())==dataFolder
 fWoData=f:sub(dataFolder:len()+2)

if!existsWoMount&&!ULib.fileExists(f)then
 return nil
 end

 if!isDataFolder then
 return file.Read(f,"GAME")
else

 if existsWoMount then
 return file.Read(fWoData,"DATA")
else
 return file.Read(f,"GAME")
end
 end
end















function ULib.fileWrite(f,content)
local isDataFolder=f:lower():sub(1,dataFolder:len())==dataFolder
 fWoData=f:sub(dataFolder:len()+2)

if!isDataFolder then return nil end

 file.Write(fWoData,content)
end
















function ULib.fileAppend(f,content)
local isDataFolder=f:lower():sub(1,dataFolder:len())==dataFolder
 fWoData=f:sub(dataFolder:len()+2)

if!isDataFolder then return nil end

 file.Append(fWoData,content)
end















function ULib.fileCreateDir(f)
local isDataFolder=f:lower():sub(1,dataFolder:len())==dataFolder
 fWoData=f:sub(dataFolder:len()+2)

if!isDataFolder then return nil end

 file.CreateDir(fWoData)
end















function ULib.fileDelete(f)
local isDataFolder=f:lower():sub(1,dataFolder:len())==dataFolder
 fWoData=f:sub(dataFolder:len()+2)

if!isDataFolder then return nil end

 file.Delete(fWoData)
end





















function ULib.fileIsDir(f,noMount)
if!noMount then
 return file.IsDir(f,"GAME")
else
 return file.IsDir(f,"MOD")
end
end




















function ULib.execFile(f,queueName,noMount)
if!ULib.fileExists(f,noMount)then
 ULib.error("Called execFile with invalid file! ".. f)
return
 end

 ULib.execString(ULib.fileRead(f,noMount),queueName)
end

















function ULib.execString(f,queueName)
local lines=string.Explode("\n",f)

local buffer=""
local buffer_lines=0
 local exec="exec "
for _,line in ipairs(lines)do
 line=string.Trim(line)
if line:lower():sub(1,exec:len())==exec then
 local dummy,dummy,cfg=line:lower():find("^exec%s+([%w%.]+)%s*/?/?.*$")
if!cfg:find(".cfg",1,true)then cfg=cfg .. ".cfg"end
 ULib.execFile("cfg/".. cfg,queueName)
elseif line~=""then
 buffer=buffer .. line .. "\n"
buffer_lines=buffer_lines+1

 if buffer_lines>=10 then
 ULib.namedQueueFunctionCall(queueName,ULib.consoleCommand,buffer)
buffer_lines=0
 buffer=""
end
 end
 end

 if buffer_lines>0 then
 ULib.namedQueueFunctionCall(queueName,ULib.consoleCommand,buffer)
end
end



















function ULib.execFileULib(f,safeMode,noMount)
if!ULib.fileExists(f,noMount)then
 ULib.error("Called execFileULib with invalid file! ".. f)
return
 end

 ULib.execStringULib(ULib.fileRead(f,noMount),safeMode)
end


















function ULib.execStringULib(f,safeMode)
local lines=string.Explode("\n",f)
local srvPly=Entity(-1)

for _,line in ipairs(lines)do
 line=string.Trim(line)
if line~=""then
 local argv=ULib.splitArgs(line)
local commandName=table.remove(argv,1)
local cmdTable,commandName,argv=ULib.cmds.getCommandTableAndArgv(commandName,argv)

if!cmdTable then
 Msg("Error executing ".. tostring(commandName).. "\n")
elseif cmdTable.__unsafe then
 Msg("Not executing unsafe command ".. commandName .. "\n")
else
 ULib.cmds.execute(cmdTable,srvPly,commandName,argv)
end
 end
 end
end



















function ULib.serialize(v)
local t=type(v)
local str
 if t=="string"then
 str=string.format("%q",v)
elseif t=="boolean"||t=="number"then
 str=tostring(v)
elseif t=="table"then
 str=table.ToString(v)
elseif t=="Vector"then
 str="Vector(".. v.x .. ",".. v.y .. ",".. v.z .. ")"
elseif t=="Angle"then
 str="Angle(".. v.pitch .. ",".. v.yaw .. ",".. v.roll .. ")"
elseif t=="Player"then
 str=tostring(v)
elseif t=="Entity"then
 str=tostring(v)
elseif t=="nil"then
 str="nil"
else
 ULib.error("Passed an invalid parameter to serialize! (type: ".. t .. ")")
return
 end
 return str
end







function ULib.isSandbox()
return GAMEMODE.IsSandboxDerived
end


local function insertResult(files,result,relDir)
if!relDir then
 table.insert(files,result)
else
 table.insert(files,relDir .. "/".. result)
end
end





















function ULib.filesInDir(dir,recurse,noMount,root)
if!ULib.fileIsDir(dir)then
 return nil
 end

 local files={}
local relDir
 if root then
 relDir=dir:gsub(root .. "[\\/]","")
end
 root=root||dir

 local resultFiles,resultFolders=file.Find(dir .. "/*",!noMount&&"GAME"||"MOD")

for i=1,#resultFiles do
 insertResult(files,resultFiles[ i],relDir)
end

 for i=1,#resultFolders do
 if recurse then
 files=table.Add(files,ULib.filesInDir(dir .. "/".. resultFolders[ i],recurse,noMount,root))
else
 insertResult(files,resultFolders[ i],relDir)
end
 end

 return files
end



local stacks={}
local function onThink()
local remove=true
 for queueName,stack in pairs(stacks)do
 local num=#stack
 if num>0 then
 remove=false
 local b,e=pcall(stack[ 1].fn,unpack(stack[ 1],1,stack[ 1].n))
if!b then
 ErrorNoHalt("ULib queue error: ".. tostring(e).. "\n")
end
 table.remove(stack,1)
end
 end

 if remove then
 hook.Remove("Think","ULibQueueThink")
end
end

















function ULib.queueFunctionCall(fn,...)
if type(fn)~="function"then
 error("queueFunctionCall received a bad function",2)
return
 end

 ULib.namedQueueFunctionCall("defaultQueueName",fn,...)
end
















function ULib.namedQueueFunctionCall(queueName,fn,...)
queueName=queueName||"defaultQueueName"
if type(fn)~="function"then
 error("queueFunctionCall received a bad function",2)
return
 end

 stacks[ queueName]=stacks[ queueName]||{}
table.insert(stacks[ queueName],{fn=fn,n=select("#",...),...})
hook.Add("Think","ULibQueueThink",onThink,HOOK_MONITOR_HIGH)
end



















function ULib.backupFile(f)
local contents=ULib.fileRead(f)
local filename=f:GetFileFromFilename():sub(1,-5)
local folder=f:GetPathFromFilename()

local num=1
 local targetPath=folder .. filename .. "_backup.txt"
while ULib.fileExists(targetPath)do
 num=num+1
 targetPath=folder .. filename .. "_backup".. num .. ".txt"
end


 ULib.fileWrite(targetPath,contents)

return targetPath
end










function ULib.nameCheck(data)
hook.Call(ULib.HOOK_PLAYER_NAME_CHANGED,nil,Player(data.userid),data.oldname,data.newname)
end
gameevent.Listen("player_changename")
hook.Add("player_changename","ULibNameCheck",ULib.nameCheck)
















function ULib.getPlyByUID(uid)
local players=player.GetAll()
for _,ply in ipairs(players)do
 if ply:UniqueID()==uid then
 return ply
 end
 end

 return nil
end




















function ULib.pcallError(...)
local returns={pcall(...)}

if!returns[ 1]then
 ErrorNoHalt(returns[ 2])
end

 return unpack(returns)
end
