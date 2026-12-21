-- oink.industries
-- lua source: addons/outfitter/lua/outfitter/cows.lua


local Tag='outfitter'
module(Tag,package.seeall)

function IsUGCFilePath(path)
if path:find("^.:")||path:find("^[%\\%/]")then

 return true
 end
 if path:find("content[\\/]4000[\\/]")then

 return true
 end

 return false
end



local outfitter_disable_decompress_helper=CreateClientConVar("outfitter_disable_decompress_helper",'1',true,false,
"Disable external decompression helper")
if!outfitter_disable_decompress_helper:GetBool()then
 file.Write("decomp_in_steamworks.dat",'INIT')
end
local has_decompress_helper
function HasDecompressHelper()
if outfitter_disable_decompress_helper:GetBool()then return false end
 return os.time()-(file.Time("of_dchelper.dat",'DATA')||0)<120
end




local function dbge(...)
Msg("[Outfitter] ")
print(...)
end

local fetching={}

local res={}
local skip_maxsizes={}
local function SYNC(cbs,...)
for k,cb in next,cbs do
 cb(...)
co.waittick()
end
 return ...
end

local function SYNCWS(wsid,cbs,...)
skip_maxsizes[wsid]=nil
 return SYNC(cbs,...)
end



function ResetWS(wsid)
wsid=tostring(wsid)
if fetching[wsid]==false then
 fetching[wsid]=nil
 end
 res[wsid]=nil
 skip_maxsizes[wsid]=nil
 if _load_info_history then
 _load_info_history[wsid]=nil
 end
end

local function steamworks_Download_work(fileid)
local instant
 local path,fd
 local cb
 local done


 for i=0,4 do
 if path then break end

 instant,path,fd,cb=nil,nil,nil,nil

 if i~=0 then
 dbg("DownloadUGC","retry attempt ====",i)
co.sleep(math.random()*3+1)
end

 cb=co.newcb()
local function cb2(a,b)
SafeRunHook("OutfitterDownloadUGCResult",fileid,a,b)
if done then return end

 dbg("DownloadUGC",fileid,instant==false&&""||"instant?","result",a,b)
if instant==nil then
 path=a
 fd=b
 instant=true
 return
 end
 done=true
 cb(a,b)
end
 dbgn(2,"DownloadUGC",fileid,"START")
steamworks.DownloadUGC(fileid,cb2)
if instant==nil then
 timer.Simple(60*3,function()
if done then return end
 dbg("DownloadUGC",fileid,"TIMEOUT (WIP)")
UIWarnDownloadFailures(fileid)



end)
instant=false
 path,fd=co.waitcb(cb)
end
 end

 dbg("DownloadUGC",fileid,"returning",path,fd,instant&&"<CACHED>"||"")

return path,fd
end

DownloadUGC=co.worker(steamworks_Download_work)

local lme
local lwsid
function GetLastMountErr(wsid)
if lwsid&&lwsid~=wsid then return end
 return lme
end

local function cantmount(wsid,reason,...)
fetching[wsid]=false
 res[wsid]=reason||"failed?"
_load_info_history[wsid]={state="error",error=reason||"failed?",time=SysTime()}
if reason~='oversize'||outfitter_maxsize:GetInt()==60 then
 dbgn(3,"FetchWS","downloading",wsid,"failed for reason:",reason,...)

local err_msg=("FetchWS downloading %s failed for reason: %s"):format(tostring(wsid),reason)
Msg("[Outfitter] ")
print(err_msg)

notification.AddLegacy(err_msg,NOTIFY_ERROR,5)
end

 lme=reason||"?"
lwsid=wsid
 return false,reason
end

do
 local worker,cache=co.work_cacher_filter(
function(key,fileinfo)
return(!key)||fileinfo
 end,

co.work_cacher(
function(wsid)
local cb=co.newcb()
steamworks.FileInfo(wsid,cb)
local fileinfo=co.waitcb(cb)

return fileinfo
 end)
)
co_steamworks_FileInfo=co.worker(worker)
_M._ws_cache=cache
end


do
 local worker,cache=co.work_cacher_filter(
function(key,fileinfo)
return(!key)||fileinfo
 end,

co.work_cacher(
function(wsid)
local cb=co.newcb()
steamworks.VoteInfo(wsid,cb)
local fileinfo=co.waitcb(cb)

return fileinfo
 end)
)
co_steamworks_VoteInfo=co.worker(worker)
end

local function RebuildNoLua(fd,id,yield)
local accu=0

 local function collect(sz)
if sz==true||sz==false then
 collectgarbage("step",1000)

if yield then
 co.waittick()
end

 return
 end

 accu=accu+(tonumber(sz)||0)

if accu>8388608 then
 accu=0
 collectgarbage("step",1000)

if yield then
 co.waittick()
end
 end
 end

 local ok,ret,err,err2=xpcall(gma.rebuild_nolua,debug.traceback,fd,id,false,collect)

if!ok then
 return nil,ret
 end

 return ret,err,err2
end

function coFetchWS(wsid,skip_maxsize)

local dat=fetching[wsid]

if dat then
 if dat==true then
 local fileinfo=co_steamworks_FileInfo(wsid)
if istable(fileinfo)&&IsAddonNSFWBlocked(fileinfo,wsid)then
 dbg("BLOCKED",wsid)
return SYNCWS(wsid,dat,cantmount(wsid,"blocked title"))
end
 local ret=res[wsid]||true

 dbgn(8,"FetchWS","wsid=",wsid,"fetching=",dat,"ret=",ret)
return ret
 elseif istable(dat)then


 dbgn(8,"FetchWS","wsid=",wsid,"fetching=",dat,"awaiting...")
if skip_maxsize then
 skip_maxsizes[wsid]=true
 end
 local cb=co.newcb()
dat[#dat+1]=cb
 return co.waitcb(cb)
elseif dat==false then
 dbgn(2,"FetchWS","wsid=",wsid,"fetching=",dat)


local res=res[wsid]
local canskip=res=="oversize"&&skip_maxsize
 if!canskip then
 return false,res
 end
 end
 end

 local isdbg=isdbg()

if isdbg then dbg("FetchWS",wsid)end

 dat={}
fetching[wsid]=dat
 if skip_maxsize then
 skip_maxsizes[wsid]=true
 end

 local fileinfo=co_steamworks_FileInfo(wsid)

dbg("steamworks.FileInfo",wsid,"->",fileinfo&&"OK"||"fail?")
if istable(fileinfo)then
 dbg("","title",fileinfo.title)
if fileinfo.error then
 dbg("","error",fileinfo.error)
end
 dbg("","owner",fileinfo.owner)
dbg("","tags",fileinfo.tags)
dbg("","size",string.NiceSize(fileinfo.size||0))
dbg("","fileid",fileinfo.fileid)
local created=os.time()-(fileinfo.created||0)

dbg("","created ago",string.NiceTime(created))




local installed=fileinfo.installed
 local disabled=fileinfo.disabled

 if fileinfo.banned then
 dbge(wsid,"BANNED!?")
return SYNCWS(wsid,dat,cantmount(wsid,"banned"))
end

 if next(fileinfo.children||{})then
 dbg(wsid,"has dependencies")

end

 if created<60*60*24*7 then
 dbg(wsid,"WARNING: ONE WEEK OLD ADDON. NOT ENOUGH TIME FOR WORKSHOP MODERATORS.")
if IsParanoidMode(1)then
 return SYNCWS(wsid,dat,cantmount(wsid,"new_addon"))
end
 end
 if disabled then
 dbgn(3,"FileInfo",wsid,"Disabled?")
end
 if installed then
 dbgn(3,"FileInfo",wsid,"installed? We shouldn't get this far if not disabled")
end
 if fileinfo.content_descriptors then
 dbg("","content_descriptors",table.ToString(fileinfo.content_descriptors))
end
 end

 if!fileinfo||!fileinfo.title then
 return SYNCWS(wsid,dat,cantmount(wsid,"fileinfo"))
end
 if IsAddonNSFWBlocked(fileinfo,wsid)then
 return SYNCWS(wsid,dat,cantmount(wsid,"blocked title"))
end

 if fileinfo.error&&fileinfo.error~=""then
 return SYNCWS(wsid,dat,cantmount(wsid,"fileinfo: ".. tostring(fileinfo.error)))
end

 if tonumber(fileinfo.size||0)==0 then
 return SYNCWS(wsid,dat,cantmount(wsid,"undownloadable"))
end

 local maxsz=outfitter_maxsize:GetFloat()
maxsz=maxsz*1000*1000

 if maxsz>0.1&&((fileinfo.size||0)- 1024*1024)>maxsz then
 skip_maxsize=skip_maxsize||skip_maxsizes[wsid]

dbg("FetchWS","MAXSIZE",skip_maxsize&&"OVERRIDE"||"",wsid,string.NiceSize(fileinfo.size||0))

if!skip_maxsize then
 return SYNCWS(wsid,dat,cantmount(wsid,"oversize"))
end
 end

 co.wait(.3)

local decomp_in_steamworks=true

 local TIME=isdbg&&SysTime()
local path,fd=DownloadUGC(wsid)
if isdbg then dbg("Download",wsid,"to",path||"<ERROR>","took",SysTime()- TIME)end

 assert(path~=true)

if!path then
 return SYNCWS(wsid,dat,cantmount(wsid,"download"))
end

 if!IsUGCFilePath(path)&&file.Size(path,'MOD')<=512 then
 return SYNCWS(wsid,dat,cantmount(wsid,"file-corrupt"))
end


 if!decomp_in_steamworks then
 local err
 path,err=coDecompress(path)
if!path then
 return SYNCWS(wsid,dat,cantmount(wsid,'decompress'))
end

 if!IsUGCFilePath(path)&&!file.Exists(path,'MOD')then
 dbg(path,"IsUGCFilePath",IsUGCFilePath(path),"file.Exists",file.Exists(path,'MOD'))
return SYNCWS(wsid,dat,cantmount(wsid,"file-missing"))
end
 end



 if ShouldStripLuaFromDownloads()&&fd then
 local ret,err,err2=RebuildNoLua(fd,wsid,false)
dbg("gma.rebuild_nolua",ret,err,err2)
if isstring(ret)then
 path=ret
 elseif ret==true then
 dbg("coFetchWS","gma.rebuild_nolua","No rebuild necessary or possible")
else
 dbge("coFetchWS","gma.rebuild_nolua",wsid,err,err2)
return SYNCWS(wsid,dat,cantmount(wsid,"gmarebuild"))
end
 end

 local result=path


 fetching[wsid]=true
 res[wsid]=result
 _load_info_history[wsid]={state="ready",time=SysTime()}

return SYNCWS(wsid,dat,result)
end

function FetchWS(wsid,cb)
if co.make(wsid,cb)then return end
 cb(coFetchWS(wsid))
end

function MountWS(path)






assert(path,'no file given')
assert(DidCrash,"Outfitter has not initialized properly??? Contact Python1320")
local crashed=DidCrash("mountws",path)

dbg("MountWS",path,crashed&&"CRASHED, BAILING OUT")

if crashed then return nil,"crashed"end

 local TIME=SysTime()
CRITICAL("mountws",path)
local ok,files=MountGMA(path)
CRITICAL(false)
local took=SysTime()- TIME
 if isdbg()then dbg("MountGMA",path,"took",math.Round(took*1000).. ' ms')end

 local result=ok||false
 return result,files,took
end

local function _coMountWS(path)
UIMounting(true)
co.sleep(.3)
local res,files,took=MountWS(path)
UIMounting(false)
co.sleep(math.Clamp((took||0)*2.4,.2,2))

return res,files,took
end
local worker,cache=co.work_cacher_filter(
function(key,ok)
return(!key)||ok
 end,
co.work_cacher(_coMountWS)
)
coMountWS=co.worker(worker)

function _coDecompressExt(path)
if!HasDecompressHelper()then return nil,'no helper'end
 if!path then return nil,'invalid parameter'end
 dbgn(2,"coDecompressExt",path)

local ok,data,len,hdr,code=co.post('http://localhost:27099/decompress',{
file=path
})

if!ok||code~=200 then
 has_decompress_helper=false
 dbge("_coDecompressExt",data,code)
return nil,data
 end


 local resultpath=path .. '.decompressed'
local ex=file.Exists(resultpath,'GAME')
if!ex then
 dbge("coDecompress","File not found",path,'->',resultpath)
return nil,'missing decompress'
end
 return resultpath
end


function coDecompress(path)
if!path then return nil,'invalid parameter'end
 if IsUGCFilePath(path)then return nil,'new workshop file'end

 dbgn(2,"coDecompress",path)

local ok,ret=_coDecompressExt(path)
if ok then return ok,ret end

 local safepath=path:gsub("%.cache$",".dat")
if safepath==path then
 safepath=path .. '.d.dat'
end

 if!file.Exists(safepath,'DATA')then
 file.CreateDir("cache",'DATA')
file.CreateDir("cache/workshop",'DATA')

dbgn(2,'coDecompress','finished collecting 1',coMinimizeGarbage())

local data=file.Read(path,'GAME')
co.sleep(.3)
if!data then
 dbge("coDecompress","File Read",path)
return nil,'read'
end

 local decomp_in_steamworks,err=util.Decompress(data)
data=nil
 co.sleep(.3)
if!decomp_in_steamworks then
 dbge("coDecompress","LZMA Decompress",path,err||"failed :(")
return nil,'decompress'
end
 local sz=#decomp_in_steamworks

 file.Write(safepath,decomp_in_steamworks)
decomp_in_steamworks=nil
 co.sleep(.3)

dbgn(2,'coDecompress','finished collecting 2',coMinimizeGarbage())

if file.Size('data/'.. safepath,'GAME')~=sz then
 dbge("coDecompress","LZMA Decompress SZ",
file.Size('data/'.. safepath,'GAME')||"FILE NO EXIST?",
sz,path,safepath)
return nil,'decompress'
end

 co.sleep(.2)
end

 return 'data/'.. safepath
end

local function DependencyFileInfoError(fileinfo)
if!fileinfo||!fileinfo.title then return "fileinfo"end
 if fileinfo.error&&fileinfo.error~=""then return "fileinfo: ".. tostring(fileinfo.error)end
 if tonumber(fileinfo.size||0)==0 then return "undownloadable"end
end

local MAX_DEPENDENCY_DEPTH=16

function coResolveWSDependencies(wsid)
wsid=tostring(wsid)

local graph={
root=wsid,
nodes={},
order={},
count=0
}

local function resolve(id,depth)
id=tostring(id)

local node=graph.nodes[id]
if node then return true end

 if depth>MAX_DEPENDENCY_DEPTH then
 return nil,"dependency depth limit (".. MAX_DEPENDENCY_DEPTH .. ")"
end

 if depth>0&&graph.count>=MAX_DEPENDENCY_COUNT then
 return nil,"dependency count limit (".. MAX_DEPENDENCY_COUNT .. ")"
end

 local fileinfo=co_steamworks_FileInfo(id)
local fileinfo_error=DependencyFileInfoError(fileinfo)
node={
size=tonumber(fileinfo&&fileinfo.size||0)||0,
title=fileinfo&&fileinfo.title,
children={},
error=fileinfo_error
}
graph.nodes[id]=node

 if depth>0 then
 graph.count=graph.count+1
 end

 if fileinfo_error then
 if depth==0 then return nil,id .. ": ".. fileinfo_error end
 end

 for _,child in next,fileinfo&&fileinfo.children||{}do
 child=tostring(child)
node.children[#node.children+1]=child

 local ok,err=resolve(child,depth+1)
if!ok then return nil,err end
 end

 if depth>0 then
 graph.order[#graph.order+1]=id
 end

 return true
 end

 local ok,err=resolve(wsid,0)
if!ok then return nil,err end

 return graph
end

function coPlanWSDependencies(wsid,dependency_manifest)
local manifest,err=NormalizeDependencyManifest(dependency_manifest)
if!manifest then return nil,err||"dependency manifest"end

 local plan={
order={},
dependency_size=0,
total_size=0,
failures={}
}
if#manifest.dependencies==0 then return plan end

 local graph,err=coResolveWSDependencies(wsid)
if!graph then return nil,err end
 local root=graph.nodes[graph.root]
plan.total_size=root&&root.size||0

 local selected={}
for _,id in next,manifest.dependencies do
 local node=graph.nodes[id]
if id==graph.root then
 return nil,"invalid dependency"
elseif!node then
 plan.failures[#plan.failures+1]=id .. ": unavailable"
elseif node.error then
 plan.failures[#plan.failures+1]=id .. ": ".. node.error
 else
 selected[id]=true
 plan.dependency_size=plan.dependency_size+node.size
 plan.total_size=plan.total_size+node.size
 end
 end

 local maxsize=OutfitMaxSize()
if maxsize>0.1&&plan.total_size>maxsize then
 return nil,"oversize",plan.total_size
 end

 for _,id in next,graph.order do
 if selected[id]then
 plan.order[#plan.order+1]=id
 end
 end

 return plan
end

local function _coMountWSChildren(_,wsid,dependency_manifest)
local plan,err,err2=coPlanWSDependencies(wsid,dependency_manifest)
if!plan then return nil,err,err2 end

 local failures={}
for _,failure in next,plan.failures do
 failures[#failures+1]=failure
 end

 for _,id in next,plan.order do
 local path,err=coFetchWS(id,true)
if path then
 local ok,blacklist_err=GMABlacklist(path,id)
if ok then
 ok,err=coMountWS(path)
else
 err="blocked: ".. tostring(blacklist_err)
end
 if!ok then
 failures[#failures+1]=id .. ": ".. tostring(err)
end
 else
 failures[#failures+1]=id .. ": ".. tostring(err)
end
 end

 if failures[1]then return nil,"dependency failed",table.concat(failures,"; ")end
 return true
end

local worker,cache=co.work_cacher_filter(
function(key,ok)
return(!key)||ok
 end,
co.work_cacher(_coMountWSChildren)
)
local coMountWSDependencyManifest=co.worker(worker)

function coMountWSChildren(wsid,dependency_manifest)
if!dependency_manifest then return true end

 local key=tostring(wsid).. "|".. DependencyManifestID(dependency_manifest)
return coMountWSDependencyManifest(key,wsid,dependency_manifest)
end


function NeedWS(wsid,pl,mdl,dependency_manifest)
assert(tonumber(wsid),"NeedWS invalid wsid: ".. tostring(wsid))
if co.make(wsid,pl,mdl,dependency_manifest)then return end


 if steamworks.IsSubscribed(wsid)&&file.Exists(mdl,'GAME')then
 local fileinfo=co_steamworks_FileInfo(wsid)
if istable(fileinfo)&&IsAddonNSFWBlocked(fileinfo,wsid)then
 dbg("NeedWS",wsid,"NSFW blocked on re-mount")
return nil,"blocked title"
end
 return true
 end

 SetUIFetching(wsid,true)

co.sleep(.1)

local path,err,err2=coFetchWS(wsid)

co.sleep(1)

SetUIFetching(wsid,false,!path&&(err&&tostring(err)||"FAILED?"))

if!path then
 if err~='oversize'then
 dbge("NeedWS",wsid,"fail",err,err2)
end
 return nil,err||"fetchws",err2
 end

 local ok,err=GMABlacklist(path)
if!ok&&err=='notgma'&&TestLZMA(path)then
 local newpath,err=coDecompress(path)
if!newpath then
 dbge("NeedWS",wsid,"fail",err)
return nil,err||"decompress"
end
 path=newpath


 ok,err=GMABlacklist(path)

end

 if!ok then
 dbge("NeedWS","GMABlacklist",wsid,"->",err)
return nil,err||"gma-parse"
end

 local mdls,extra,errlist=GMAPlayerModels(path)

if!mdls then
 dbge("NeedWS","GMAPlayerModels",wsid,"fail",extra)
return false,"mdlparse",extra
 end

 if!mdls[1]then
 dbge("NeedWS","GMAPlayerModels",wsid,"has no models")
return false,"nomdls"
end

 local has=!mdl
 if!has then
 has=extra.playermodels[mdl]||extra.hands[mdl]
if!has then

 local bad=extra.potential[mdl]||extra.discards[mdl]
if bad then
 dbge("NeedWS",wsid,path,"requested mdl was discarded",mdl)

else
 dbge("NeedWS",wsid,path,"missing requested mdl",mdl)
end
 end
 end

 if ShouldMountChildren()then
 local children_ok,children_err,children_err2=coMountWSChildren(wsid,dependency_manifest)
if!children_ok then
 dbg("NeedWS",wsid,"child mount fail",children_err,children_err2)
coUIDependencyFailureMsg(pl,wsid,children_err,children_err2)
end
 end

 local ok,err=coMountWS(path)

if!ok then
 dbg("NeedWS",wsid,"mount fail",err)
return nil,err||"mount"
end

 return true
end

function GetQueryUGCChildren(workshopid)
local ok,ret,len,hdrs,retcode=co.fetch("http://steamcommunity.com/sharedfiles/filedetails/?id=".. workshopid)
if!ok then return nil,ret end
 if retcode==404 then return false end
 if retcode~=200 then return nil,retcode,ret end

 local _,posa=ret:find('id="RequiredItems">',1,true)
if!posa then
 if ret:find('publishedfileid',1,true)then
 return{}
end
 if ret:find("store.steampowered.com",1,true)then
 return false
 end
 return nil,"internal error: steam format changed"
end

 local posb
 for i=0,6 do
 local _,new_posb=ret:find('<div class="requiredItem">',posb||posa,true)
if!new_posb then break end
 posb=new_posb
 end
 if!posb then return nil,"internal error: format changed"end

 local t={}
for id in ret:sub(posa,posb):gmatch 'id%=(%d+)'do
 t[#t+1]=id
 end
 return t
end




local function http_wrap(ok,err,okerr,...)
if okerr==ok then
 return true,...
elseif okerr==err then
 return false,...
else
 error "Invalid fetch callback called"
end
end


function co_head(url,data,hdr)
hdr=hdr||{}


local ok,err=co.newcb(),co.newcb()
HTTP({
method="HEAD",
url=url,
headers=hdr,
success=function(code,data,headers,...)
ok(data,#data,headers,code,...)
end,
failed=function(...)
err(...)
end
})
return http_wrap(ok,err,co.waitone())
end





local function checkhttp(ok,ret,len,hdrs,retcode,skip_maxsize)
if retcode==404 then return nil,'not found'end
 if retcode~=200 then return nil,"http error",retcode end
 local size=hdrs["Content-Length"]&&tonumber(hdrs["Content-Length"])

local maxsz=outfitter_maxsize:GetFloat()
maxsz=maxsz*1000*1000

 if size&&maxsz>=1&&size>math.min(maxsz,1024*1024*1024)then
 dbg("NeedHTTPGMA","MAXSIZE",skip_maxsize&&"OVERRIDE"||"",string.NiceSize(size))

if!skip_maxsize then
 return nil,"oversize"
end
 end
 return true
end


function URLFilename(url)
return url:match("([^/]+)$")
end

local http_downloaded={}
function coFetchGMA(download_info,pl,mdl)
if http_downloaded[download_info]then
 return http_downloaded[download_info]
end


 local download_info_actual=MakeURLDownloadable(download_info)
local filename=URLFilename(download_info)||"noname".. util.CRC(download_info)
local skip_maxsize=false



 local ok,ret,len,hdrs,retcode=co_head(download_info_actual)
if ok then
 local size=hdrs["Content-Length"]&&tonumber(hdrs["Content-Length"])
local ETag=hdrs["ETag"]
local can_range=hdrs["Accept-Ranges"]&&hdrs["Accept-Ranges"]:find "bytes"&&true||false
 dbg("NeedHTTPGMA Header",download_info,"ETag=",ETag,"Size=",size,"can_range=",can_range,
table.ToString(hdrs))

local ok,err,err2=checkhttp(ok,ret,len,hdrs,retcode,skip_maxsize)
if!ok then
 return ok,err,err2
 end
 end


 co.sleep(.1)


SetUIFetching(filename,true,nil,true)

local ok,data,len,hdrs,retcode=co.fetch(download_info_actual)
SetUIFetching(filename,false,!ok&&data||retcode~=200&&"server returned an error"||nil,true)
if!ok then return nil,data||'download failed'end





 local ETag=hdrs["ETag"]
local LastModified=hdrs["Last-Modified"]
local can_range=hdrs["Accept-Ranges"]&&hdrs["Accept-Ranges"]:find "bytes"&&true||false
 dbg("NeedHTTPGMA Downloaded",download_info,"ETag=",ETag,"LastModified=",LastModified,"Size=",
string.NiceSize(len),"can_range=",can_range,table.ToString(hdrs))

local ok,err,err2=checkhttp(ok,data,len,hdrs,retcode,skip_maxsize)
if!ok then
 return ok,err,err2
 end
 file.CreateDir("cache",'DATA')
file.CreateDir("cache/httpgma",'DATA')

local sha1=util.SHA1(data)

local path_DATA=("cache/httpgma/%s.dat"):format(sha1)
file.Write(path_DATA,data)
data=nil
 dbgn(2,'NeedHTTPGMA','minimized garbage after data discard',coMinimizeGarbage())
local path="data/".. path_DATA

 local ok,err=GMABlacklist(path)
if!ok&&err=='notgma'&&TestLZMA(path)then
 local newpath,err=coDecompress(path)
if!newpath then
 dbge("NeedWS",download_info,"fail",err)
return nil,err||"decompress"
end
 path=newpath


 ok,err=GMABlacklist(path)

end

 if!ok then
 dbge("NeedHTTPGMA","GMABlacklist",download_info,"->",err)
return
 end

 local gma_f=file.Open(path,'rb','MOD')
local http_title
 if gma_f then
 local gma_parser,gma_err=gmaparse.Parser(gma_f)
if gma_parser then
 gma_parser:ParseHeader()
http_title=gma_parser.name
 if IsTitleNSFW(http_title||"")then
 gma_f:Close()
dbg("NeedHTTPGMA","NSFW title",download_info,"->",http_title)
return
 end
 end
 gma_f:Close()
end
 if http_title then
 _load_info_history[download_info]=_load_info_history[download_info]||{}
_load_info_history[download_info].title=http_title
 end

 local mdls,extra,errlist=GMAPlayerModels(path)

if!mdls then
 dbge("NeedHTTPGMA","GMAPlayerModels",download_info,"fail",extra)
return false,"mdlparse",extra
 end

 if!mdls[1]then
 dbge("NeedHTTPGMA","GMAPlayerModels",download_info,"has no models")
return false,"nomdls"
end

 local has=!mdl
 if!has then
 has=extra.playermodels[mdl]||extra.hands[mdl]
if!has then

 local bad=extra.potential[mdl]||extra.discards[mdl]
if bad then
 dbge("NeedHTTPGMA",download_info,path,"requested mdl was discarded",mdl)

else
 dbge("NeedHTTPGMA",download_info,path,"missing requested mdl",mdl)
end
 end
 end

 if ShouldStripLuaFromDownloads()then
 local target_id=sha1:sub(1,32)
local fd=file.Open(path_DATA,'rb','DATA')
if!fd then
 return false,"no file"
end
 local ret,err,err2=RebuildNoLua(fd,target_id,true)

fd:Close()

dbg("gma.rebuild_nolua",ret,err,err2)
if isstring(ret)then
 path=ret
 elseif ret==true then
 dbg("gma.rebuild_nolua","No rebuild necessary or possible")
else
 dbge("gma.rebuild_nolua",err,err2)
return
 end
 end

 if!path||path==true then return path end

 local ret={path=path,sha1=sha1}
http_downloaded[download_info]=ret
 return ret
end

function NeedHTTPGMA(download_info,pl,mdl)
if co.make(download_info,pl,mdl)then return end

 local data,err,err2,ok=coFetchGMA(download_info,pl,mdl)

if!data then return data,err,err2 end
 if!data.path then return nil,'nopath'end

 ok,err=coMountWS(data.path)

if!ok then
 dbg("NeedHTTPGMA",download_info,"mount fail",err)
return nil,err||"mount"
end

 return true
end
