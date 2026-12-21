-- oink.industries
-- lua source: addons/outfitter/lua/outfitter/sh.lua
local Tag='outfitter'
module(Tag,package.seeall)
local outfitter_sv_distance=CreateConVar("outfitter_sv_distance","1",{FCVAR_REPLICATED,FCVAR_ARCHIVE,FCVAR_NOTIFY})

function ServerSuggestDistance()
return outfitter_sv_distance:GetBool()
end


function UrlToWorkshopID(url,numok)
if!url||!isstring(url)then return end


 local ret=url:match '://steamcommunity.com/sharedfiles/filedetails/.*[%?%&]id=(%d+)'||
url:match '://steamcommunity.com/workshop/filedetails/.*[%?%&]id=(%d+)'
if ret then return ret end
 if numok&&tonumber(url:Trim())then
 local num=tonumber(url:Trim())
if num&&num>1337 then return num end
 end
end

function HasMDL(mdl)
mdl=mdl:gsub("%.mdl$","")

return file.Exists(mdl .. '.mdl','GAME')
end

local DEPENDENCY_MANIFEST_VERSION=1
MAX_DEPENDENCY_COUNT=64

function NormalizeDependencyManifest(manifest)
if manifest==nil then return nil end
 if!istable(manifest)||tonumber(manifest.version)~=DEPENDENCY_MANIFEST_VERSION||!istable(manifest.dependencies)then
 return nil,"invalid dependency manifest"
end

 local dependencies={}
local seen={}
for k,id in next,manifest.dependencies do
 if!isnumber(k)||k<1||k%1~=0 then
 return nil,"invalid dependency manifest"
end

 id=tostring(id)
if!seen[id]then
 seen[id]=true
 dependencies[#dependencies+1]=id
 if#dependencies>MAX_DEPENDENCY_COUNT then
 return nil,"dependency count"
end
 end
 end

 table.sort(dependencies,function(a,b)
if#a~=#b then return#a<#b end
 return a<b
 end)

return{
version=DEPENDENCY_MANIFEST_VERSION,
dependencies=dependencies
}
end

function MakeDependencyManifest(dependencies)
return NormalizeDependencyManifest({
version=DEPENDENCY_MANIFEST_VERSION,
dependencies=dependencies||{}
})
end

function DependencyManifestID(manifest)
if!manifest then return ""end

 local normalized=NormalizeDependencyManifest(manifest)
if!normalized then return "invalid"end

 local parts={tostring(normalized.version),":"}
for _,id in next,normalized.dependencies do
 parts[#parts+1]=tostring(#id)
parts[#parts+1]=":"
parts[#parts+1]=id
 end

 return table.concat(parts)
end

function SanityCheckNData(mdl,download_path,dependency_manifest)
if!mdl then return false end
 if!download_path then return false end
 if mdl==""||#mdl>2048*2 then return false end
 if mdl:find("  ",1,true)||mdl:find("..",1,true)||mdl:find("\t",1,true)||mdl:find("\n",1,true)then return false end

 if tonumber(download_path)then
 if tonumber(download_path)<=0 then return false end
 else
 if!IsHTTPURL(download_path)then return false end
 end

 if dependency_manifest then
 if!tonumber(download_path)then return false end
 end

 return nil
end


function findpl(uid)
for _,pl in next,player.GetAll()do
 if pl:UserID()==uid then return pl end
 end
end



function EncodeOutfitterPayload(model_path,download_path,dependency_manifest)
local normalized,err=NormalizeDependencyManifest(dependency_manifest)
if dependency_manifest&&!normalized then return nil,err end

 local payload=model_path&&download_path&&{
assert(model_path:find(".mdl",2,true)&&model_path,'invalid path: '.. tostring(model_path)),
tostring(download_path)||false
}||nil

 if payload&&normalized then
 payload[3]=normalized
 end

 local encoded=payload&&util.TableToJSON(payload)||nil

 return encoded&&#encoded<32000&&encoded
end

function IsHTTPURL(str)
return tostring(str||""):find "^https?://.*/"&&true||false
end


function DecodeOutfitterPayload(encoded)
if!encoded||#encoded==0 then return nil,'empty'end
 local decoded=util.JSONToTable(encoded)
if!decoded then return nil,'json parsing failed'end
 local model_path=decoded[1]
local download_path=decoded[2]
local dependency_manifest,err=NormalizeDependencyManifest(decoded[3])
if decoded[3]&&!dependency_manifest then return nil,err end
 if!model_path then return nil,'empty'end
 model_path=tostring(model_path)
if!model_path:find("%.mdl$")&&!model_path:lower():find("%.mdl$")then return nil,'not a .mdl'end


 if download_path==nil then return nil,'empty'end
 if!tonumber(download_path)&&!download_path:find "^https?://.*/"&&download_path~=false then return nil,
'invalid'end

 return model_path,download_path,dependency_manifest
end


EncodeOW=EncodeOutfitterPayload
DecodeOW=DecodeOutfitterPayload

net.Receive(Tag,function(...)
if this.OnReceive then
 OnReceive(...)
end
end)


function MDLIsPlayermodel(f,sz)
local mdl,err,err2=mdlinspect.Open(f)
if!mdl then return nil,err,err2 end
 if mdl.version<44||mdl.version>49 then return false,"bad model version"end
 local ok,err=mdl:ParseHeader()
if!ok then return false,err||"hdr"end
 if!mdl.bone_count||mdl.bone_count<=2 then return false,"nobones"end

 if sz then
 local valid,err=mdl:Validate(sz)

if!valid then
 dbg("MDLIsPlayermodel",f,"validate error",err)

return false,"valid"
end
 end


 local imdls=mdl:IncludedModels()

if mdl.bonecontroller_count~=mdl.bone_count then

 end

 local found
 local found_anm
 for k,v in next,imdls do
 v=v[2]

if v&&v:find("_arms_",1,true)then
 return false,"arms"
end

 if v&&!v:find "%.mdl$"then
 return false,"badinclude",v
 end
 if v=="models/m_anm.mdl"||v=="models/f_anm.mdl"||v=="models/z_anm.mdl"then
 found_anm=true
 end











 end

 local attachments=mdl:Attachments()
if!attachments||!next(attachments)then
 if!found_anm then

 if!IsUnsafe()then
 return false,"noattachments"
end
 else
 dbg("MDLIsPlayermodel",mdl.name,"no attachments but included")
end
 else

 local found
 for k,v in next,attachments do
 local name=v[1]

if name=="eyes"||name=="anim_attachment_head"||name=="mouth"||name=="anim_attachment_RH"||name=="anim_attachment_LH"then
 found=true
 break
 end
 end
 if!found then
 if!found_anm then

 if!IsUnsafe()then
 return false,"attachments"
end
 else
 dbg("MDLIsPlayermodel",mdl.name,"no attachments but included")
end
 end
 end















 return true,found_anm
end

local badbones={
["valvebiped.bip01_r_foot"]=true,
["valvebiped.bip01_head1"]=true,
["valvebiped.bip01_head"]=true
}

local spines={
["valvebiped.bip01_spine4"]=true,
["valvebiped.bip01_spine3"]=true,
["valvebiped.bip01_spine2"]=true,
["valvebiped.bip01_spine1"]=true
}

local findone={
["valvebiped.bip01_r_clavicle"]=true,
["valvebiped.bip01_r_upperarm"]=true,
["valvebiped.bip01_r_forearm"]=true,
["valvebiped.bip01_r_hand"]=true,
["valvebiped.bip01_l_hand"]=true
}


function MDLIsHands(f,sz)
local mdl,err,err2=mdlinspect.Open(f)
if!mdl then return nil,err,err2 end
 if mdl.version<44||mdl.version>49 then return false,"version"end
 local ok,err=mdl:ParseHeader()
if!ok then return false,err||"hdr"end
 if!mdl.bone_count||mdl.bone_count<=2 then return false,"nobones"end

 if sz then
 local valid,err=mdl:Validate(sz)

if!valid then
 dbg("MDLIsHands",f,"validate error",err)

return false,"valid"
end
 end


 local found=false
 local imdls=mdl:IncludedModels()

local found_anm

 for k,v in next,imdls do
 v=v[2]
if v=="models/m_anm.mdl"then return false,"player"end

 if v&&!v:find "%.mdl$"then return false,"badinclude",v end

 if v:find("/c_arms_",1,true)then
 found_anm=true
 end
 end

 local bonenames=mdl:BoneNames()
local hadspine
 local gotone

 for _,name in next,bonenames do
 name=name:lower()

local isspine=spines[name]

if isspine then
 if hadspine then

 end
 hadspine=true
 end


 gotone=gotone||findone[name]
if badbones[name]then return false,'bones',name end
 end

 if!gotone||!hadspine then return false,'bones'end
 local attachments=mdl:Attachments()

if attachments&&next(attachments)then
 for k,v in next,attachments do
 local name=v[1]

if name=="eyes"||name=="anim_attachment_head"||name=="mouth"then return false,"player"end
 end
 end

 return true
end














local t={"","","","",""}

local function GenID(_1,_2,_3,_4,_5)
if!_1 then return end
 t[1]=_1
 t[2]=tostring(_2)
t[3]=tostring(_3)
t[4]=tostring(_4)
t[5]=DependencyManifestID(_5)

return table.concat(t,"|")
end

local Player=FindMetaTable "Player"

function Player.OutfitDependencyManifest(pl)
return pl.outfitter_dependency_manifest
end

function Player.OutfitHash(pl)
return pl.outfitter_latest
end

function Player.OutfitUpdateHash(pl)

local mdl,download_path,skin,bodygroups,_=pl:OutfitInfo()
local hash=GenID(mdl,download_path,skin,bodygroups,pl:OutfitDependencyManifest())
pl.outfitter_latest=hash

 return hash
end

function Player.OutfitCheckHash(pl,nhash)
local cur=pl:OutfitHash()
cur=cur||false
 nhash=nhash||false

 return cur==nhash
end

function Player.OutfitInfo(pl)
return pl.outfitter_mdl,pl.outfitter_download_path,pl.outfitter_skin,pl.outfitter_bodygroups,pl.outfitter_dependency_manifest
end

function Player.OutfitSetInfo(pl,mdl,download_path,skin,bodygroups,dependency_manifest)
pl.outfitter_mdl=mdl
 pl.outfitter_download_path=download_path
 pl.outfitter_skin=skin
 pl.outfitter_bodygroups=bodygroups
 pl.outfitter_dependency_manifest=NormalizeDependencyManifest(dependency_manifest)
pl:OutfitUpdateHash()
end

SuppressNWVar='outfitter_suppress'

function Player.GetOutfitSuppress(pl)
local token=pl:GetNW2String(SuppressNWVar,"")
if token~=""then
 return true,token
 end
 return false
end

local function filt(ok,err,...)
if!ok then
 ErrorNoHalt(err .. '\n')

return nil
 end

 return err,...
end

function SafeRunHook(...)
return filt(xpcall(hook.Run,debug.traceback,...))
end



function InitCrashSys()
local Tag=Tag .. '_blacklist'
local CrashingTagk=Tag .. 'ing2k'
local CrashingTagv=Tag .. 'ing2v'

local function SAVE(t)
local s=util.TableToJSON(t)
util.SetPData("0",Tag,s)
end

 local function LOAD()
local s=util.GetPData("0",Tag,false)
if!s||s==""||s=="nil"then return{}end
 local ok,t=pcall(util.JSONToTable,s)
if!ok||!t then return{}end

 return t
 end

 local crashlist=LOAD()||{}

function GetCrashList()
return crashlist
 end

 local function SaveList()
SAVE(crashlist)
end

 do
 concommand.Add(Tag .. "_clear",function()
local n=table.Count(crashlist)
table.Empty(crashlist)
SAVE({})
chat.AddText("Cleared blacklist (had ".. n .. ")")
end,nil,"Clear the crash blacklist")

concommand.Add(Tag .. "_dump",function()
PrintTable(crashlist)
end,nil,"Dump the crash blacklist")
end

 function DidCrash(key,val)
if IsUnsafe()||!AutoblacklistEnabled()then return false end
 local t=crashlist[key]

return t&&t[val]
end

 function CRITICAL(a,b)
util.SetPData("0",CrashingTagk,a||"")
if!a||a==""then return end
 util.SetPData("0",CrashingTagv,b)
end


 local key=util.GetPData("0",CrashingTagk,false)
if!key||key==""then return end
 local val=util.GetPData("0",CrashingTagv,"")
local err=("[%s] CRASH: %s on %q\n"):format(Tag,tostring(key),tostring(val))
local t=crashlist[key]

if!t then
 t={}
crashlist[key]=t
 end

 local curval=t[val]
t[val]=(t[val]&&tonumber(t[val])||0)+1
 SaveList()
SetFailsafe()

util.OnInitialize(function()
ErrorNoHalt(err)
end)
end

 do
 InitCrashSys()
end

function MakeURLDownloadable(url)
url=url:Trim()

if _G.gurl&&_G.gurl.make_downloadable then
 local result=_G.gurl.make_downloadable(url)
if result then
 return result
 end
 end

 if url:find("dropbox",4,true)then
 url=url:gsub([[^http%://dl%.dropboxusercontent%.com/]],[[https://dl.dropboxusercontent.com/]])
url=url:gsub([[^https?://dl.dropbox.com/]],[[https://www.dropbox.com/]])
url=url:gsub([[^https?://www.dropbox.com/s/(.+)%?dl%=[01]$]],[[https://dl.dropboxusercontent.com/s/%1]])
url=url:gsub([[^https?://www.dropbox.com/s/(.+)$]],[[https://dl.dropboxusercontent.com/s/%1]])
end

 if url:find("drive.google.com",4,true)&&!url:find("export=download",4,true)then
 local id=url:match("https://drive.google.com/file/d/(.-)/")||
url:match("https://drive.google.com/file/d/(.-)$")||url:match("https://drive.google.com/open%?id=(.-)$")
if id then return "https://drive.google.com/uc?export=download&id=".. id end
 end

 if url:find("gitlab.com",1,true)then
 url=url:gsub("^(https?://.-/.-/.-/)blob","%1raw")
end

 url=url:gsub([[^http%://onedrive%.live%.com/redir?]],[[https://onedrive.live.com/download?]])
url=url:gsub("pastebin%.com/([a-zA-Z0-9]*)$","pastebin.com/raw.php?i=%1")
url=url:gsub("github%.com/([a-zA-Z0-9_]+)/([a-zA-Z0-9_]+)/blob/","github.com/%1/%2/raw/")

return url
end
