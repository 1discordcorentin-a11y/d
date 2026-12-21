-- oink.industries
-- lua source: addons/precision-alignment/lua/includes/gloader.lua
AddCSLuaFile()

module("gloader",package.seeall)

























local session=SERVER&&"server"||"client"
local suffix="_([cs][lvh])[.lua]*$"
local realms={cl="client",sv="server",sh="shared",}
local loaders={
client=function(path)
do
 include(path)


end
 end,
server=function(path)
do return end


 end,
shared=function(path)
AddCSLuaFile(path)
include(path)
end,
}

local function canLoad(realm)

if!realm then return true end
 if realm=="shared"then return true end

 return realm==session
end

local function getRealm(path)
local realm=path:match(suffix)

return realm&&realms[realm]
end

local function getLibraryName(path)
local final=path:find(suffix)

if final then
 path=path:sub(1,final - 1)
end

 local words={}

for word in path:gmatch("%a+")do
 words[#words+1]=word:sub(1,1):upper().. word:sub(2)
end

 return table.concat(words)
end

local function prepareFiles(path,context,library,forced)
if!canLoad(library.realm)then return end

 local newFiles,newFolders=file.Find(path .. "/*","LUA")
local files=library.files
 local folders=library.folders
 local coreCount=0

 for _,filename in ipairs(newFiles)do
 local realm=forced||getRealm(filename)

if!canLoad(realm)then continue end

 files[#files+1]={
path=path .. "/".. filename,
load=loaders[realm||"shared"],
}
end

 for _,folder in ipairs(newFolders)do
 local realm=forced||getRealm(folder)

if!canLoad(realm)then continue end

 local name=getLibraryName(folder)
local isCore=name=="Core"
local newContext=isCore&&context||(context[name]||{})
local newLibrary={
name=name,
realm=realm,
context=newContext,
folders={},
files={},
}

if isCore then
 coreCount=coreCount+1

 table.insert(folders,coreCount,newLibrary)
else
 folders[#folders+1]=newLibrary

 context[name]=newContext
 end

 prepareFiles(path .. "/".. folder,newContext,newLibrary,realm)
end
end

local function shouldClear(context,name,current)
if name=="Core"then return false end
 if context[name]~=current then return false end
 if!istable(current)then return false end

 return next(current)==nil
end

local function loadFiles(library,context)
local fileCount=#library.files
 local folderCount=1

 for _,fileInfo in ipairs(library.files)do
 fileInfo.load(fileInfo.path)
end

 for _,folderInfo in ipairs(library.folders)do
 local current=folderInfo.context
 local name=folderInfo.name
 local files,folders=loadFiles(folderInfo,current)

fileCount=fileCount+files
 folderCount=folderCount+folders

 if shouldClear(context,name,current)then
 context[name]=nil
 end
 end

 return fileCount,folderCount
end

local function loadAddon(name,folder)
local context=_G[name]||{}
local library={folders={},files={},}

print("\nInitializing ".. name .. " loader.")
print("> Creating global ".. name .. " table...")
_G[name]=context

 print("> Preparing files....")
prepareFiles(folder,context,library)

print("> Loading files....")
local files,folders=loadFiles(library,context)

print("> Loaded ".. files .. " files and ".. folders .. " folders.")
print(name .. " has finished loading.\n")

hook.Run(name .. "_OnLoadAddon",context)
end

function Load(name,folder)
if!isstring(name)then return end
 if!isstring(folder)then return end

 loadAddon(name,folder)

concommand.Add(name:lower().. "_reload",function(Ply)
if IsValid(Ply)&&!Ply:IsSuperAdmin()then return end
 loadAddon(name,folder)
end)
end
