-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_addonloader.lua
local old_include=nil

local function NormalizePath(path)
local parts={}

for part in string.gmatch(path,"[^/]+")do
 if part==".."then
 table.remove(parts)
elseif part~="."then
 table.insert(parts,part)
end
 end

 return table.concat(parts,"/")
end

local function ReportLoadError(message)
print(message)

timer.Create("ClassicBox_AddonLoader_Error",0,1,function()
notification.AddLegacy("Возникли ошибки при загрузке аддона, проверьте консоль!",NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
end)
end

local function HandleChunkResult(ok,err,...)
include=old_include

 if!ok then
 ReportLoadError("Runtime error:\n".. err)
return
 end

 return err,...
end

local function RunAddonFile(id,path,code)
if!code then
 ReportLoadError("Failed to read: ".. "lua/".. path)
return
 end

 local chunk=CompileString(code,"ClassicBox_AddonLoader_".. id .. "/lua/".. path,false)

if!isfunction(chunk)then
 ReportLoadError("Failed to compile ".. "lua/".. path .. ": ".. chunk)
return
 end

 local directory=string.match(path,"^.*/")||""
old_include=include

 function include(filename)
filename=string.gsub(filename,"\\","/")

local resolved
 local included

 if!string.StartsWith(filename,"./")&&!string.StartsWith(filename,"../")then
 resolved=NormalizePath(filename)
included=file.Read("lua/".. resolved,"WORKSHOP")
end

 if!included then
 resolved=NormalizePath(directory .. filename)
included=file.Read("lua/".. resolved,"WORKSHOP")
end

 return RunAddonFile(id,resolved,included)
end

 return HandleChunkResult(xpcall(chunk,debug.traceback))
end

local function ValidFile(filename)
if!string.StartsWith(filename,"lua/autorun/")then
 return false
 end

 local paths=string.Split(filename,"/")
return paths[3]~="client"&&!paths[4]||paths[3]=="client"&&!paths[5]
end

local function DownloadAddon(id)
steamworks.DownloadUGC(id,function(name)
if!name then
 notification.AddLegacy("Не удалось загрузить аддон!",NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
return
 end

 local success,files=game.MountGMA(name)

if!success then
 notification.AddLegacy("Не удалось вмонтировать аддон!",NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
return
 end

 for _,filename in ipairs(files)do
 if ValidFile(filename)then
 RunAddonFile(id,string.sub(filename,5),file.Read(filename,"WORKSHOP"))
end
 end
 end)
end

local function DownloadCollection(id)
HTTP({
method="POST",
url="https://api.steampowered.com/ISteamRemoteStorage/GetCollectionDetails/v1/",
parameters={
["collectioncount"]="1",
["publishedfileids[0]"]=id
},
success=function(code,body,headers)
local decoded_body=util.JSONToTable(body)

if!decoded_body||!decoded_body.response||!decoded_body.response.collectiondetails[1].children then
 DownloadAddon(id)
return
 end

 for _,addon in ipairs(decoded_body.response.collectiondetails[1].children)do
 DownloadAddon(addon.publishedfileid)
end
 end,
failed=function(reason)
DownloadAddon(id)
end
})
end

concommand.Add("classicbox_loadaddon",function(ply,cmd,args,argstr)
if!args[1]then
 return
 end

 if!cookie.GetString("classicbox_addonloader_warning")then
 classicbox.Query(
"Внимание!\n\nНи в коем случае не загружайте непроверенные аддоны или коллекции!\nЭто может привести к краже данных или их потере!\n\nЭто предупреждение будет показано только один раз",
"Загрузчик аддонов",
"Продолжить",function()
DownloadCollection(string.match(args[1],"id=(%d+)")||args[1])
end,
"Отмена",function()end,
{1}
)

cookie.Set("classicbox_addonloader_warning","1")
else
 DownloadCollection(string.match(args[1],"id=(%d+)")||args[1])
end
end)

local autoload_collection=CreateClientConVar("classicbox_autoload_collection","")

if!cookie.GetString("classicbox_addonloader_warning")then
 cvars.AddChangeCallback("classicbox_autoload_collection",function(convar,old,new)
if new~=""then
 classicbox.Query(
"Внимание!\n\nНи в коем случае не загружайте непроверенные аддоны или коллекции!\nЭто может привести к краже данных или их потере!\n\nЭто предупреждение будет показано только один раз",
"Загрузчик аддонов",
"Продолжить",function()end,
"Отмена",function()
autoload_collection:SetString("")
end,
{1}
)

cookie.Set("classicbox_addonloader_warning","1")
cvars.RemoveChangeCallback("classicbox_autoload_collection")
end
 end)
end

if autoload_collection:GetString()~=""then
 hook.Add("InitPostEntity","Classicbox_AutoloadAddons",function()
classicbox.Query("Загрузить аддоны установленные в указанной коллекции?","Загрузчик аддонов",
"Да",function()
RunConsoleCommand("classicbox_loadaddon",autoload_collection:GetString())
end,
"Нет",function()

end,
"Нет, сбросить",function()
autoload_collection:Revert()
end)
end)
end
