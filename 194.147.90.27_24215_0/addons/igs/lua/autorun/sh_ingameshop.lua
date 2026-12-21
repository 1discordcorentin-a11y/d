-- oink.industries
-- lua source: addons/igs/lua/autorun/sh_ingameshop.lua





IGS=IGS||{}

local i={}
i.sv=SERVER&&include||function()end
i.cl=SERVER&&AddCSLuaFile||include
i.sh=function(f)return i.cl(f)||i.sv(f)end


local function include_mount(sRealm,sAbsolutePath)
if(sRealm=="sh")
||(sRealm=="sv"&&SERVER)
||(sRealm=="cl"&&CLIENT)then








 local content=IGS_MOUNT[sAbsolutePath]
RunString(content,sAbsolutePath)
end
end




local iam_inside

local function incl(sRealm,sPath)
local fIncluder=i[sRealm]
return fIncluder(isRelativePath&&iam_inside .. "/".. sPath||sPath)
end

function IGS.sh(sPath)return incl("sh",sPath)end
function IGS.sv(sPath)return incl("sv",sPath)end
function IGS.cl(sPath)return incl("cl",sPath)end

local function findKeys(arr,patt)
local found={}
for key,val in pairs(arr)do
 local match=key:match(patt)
if match then
 table.insert(found,match)
end
 end
 return found
end



local function unique(arr)
local ret={}
for _,v in ipairs(arr)do
 if!table.HasValue(ret,v)then
 table.insert(ret,v)
end
 end
 return ret
end

local function findInMount(patt)
return IGS_MOUNT&&findKeys(IGS_MOUNT,patt)||{}
end

function IGS.include_files(sPath,fIncluder)
local data_files=findInMount("^".. sPath:PatternSafe().. "/(.*%.lua)$")
local lua_files=file.Find(sPath .. "/*.lua","LUA")
table.Add(data_files,lua_files)

for _,fileName in ipairs(data_files)do
 fIncluder(sPath .. "/".. fileName)
end
end

function IGS.load_modules(sBasePath)
local data_modules=findInMount("^".. sBasePath .. "/([^/]*)/_main%.lua$")
data_modules=unique(data_modules)
local _,lua_modules=file.Find(sBasePath .. "/*","LUA")
table.Add(data_modules,lua_modules)

for _,mod in ipairs(data_modules)do
 local sModPath=sBasePath .. "/".. mod
 iam_inside=sModPath
 IGS.sh(sModPath .. "/_main.lua")
end
 iam_inside=nil
end

IGS.sh("igs/launcher.lua")
