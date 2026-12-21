-- oink.industries
-- lua source: addons/outfitter/lua/outfitter/cl.lua
local Tag='outfitter'
local NTag='OF'
local NTagSkin='OFSkin'

module(Tag,package.seeall)




local function RESET(pl)
pl:EnforceModel(false)
pl.outfitter_mdl=nil
 pl.outfitter_download_info=nil

 hook.Run("OutfitApply",pl,"","")
end
local function SET(pl)
local mdl,download_info=pl:OutfitInfo()

if mdl&&!IsEnabled()then return false,"disabled"end
 if hook.Run("PreOutfitApply",pl,mdl,download_info)==false then return false,"hook"end

 if DidCrash('setmdl',mdl)then
 dbge("EnforceModel","CRASH",mdl,download_info)
return false,"crash"
end

 CRITICAL("setmdl",mdl)
local ret=pl:EnforceModel(mdl)
CRITICAL(false)

pl.outfitter_mdl=mdl
 pl.outfitter_download_info=download_info
 if!ret then
 dbge("SET FAIL?",ret,mdl,download_info)
end
 UIOnEnforce(pl)

hook.Run("OutfitApply",pl,mdl,download_info)

return ret
end

function DisableEverything()
dbg("DisableEverything")
for _,pl in player.Iterator()do
 if pl.outfitter_nvar then
 pl.outfitter_nvar=nil


 pl:SetWantOutfit(false)
end
 end
end

function RefreshPlayers()
for _,pl in player.Iterator()do
 OnPlayerVisible(pl)
end
end

function RefreshDependencies()
local players={}
for _,pl in player.Iterator()do
 local dependency_manifest=pl:OutfitDependencyManifest()
if dependency_manifest&&#dependency_manifest.dependencies>0 then
 players[#players+1]=pl
 end
 end

 return co(function()
for _,pl in next,players do
 if pl:IsValid()then
 if pl==LocalPlayer()then
 local mdl,download_info,skin,bodygroups=pl:OutfitInfo()
if mdl then
 OnChangeOutfit(pl,mdl,download_info,skin,bodygroups,pl:OutfitDependencyManifest())
end
 else
 pl.outfitter_nvar=nil
 OnPlayerVisible(pl)
end
 end
 co.sleep(.25)
end
 end)
end

function EnableEverything()
dbg("EnableEverything")
RefreshPlayers()
end

local Player=FindMetaTable "Player"



function Player.SetWantOutfit(pl,mdl,download_info,skin,bodygroups,dependency_manifest)
dbg("SetWantOutfit",pl,!mdl&&"unset"||('%q'):format(tostring(mdl)),
!download_info&&"-"||('%q'):format(tostring(download_info)),DependencyManifestID(dependency_manifest))

assert(pl&&pl:IsValid())
pl:GetModel()
assert((mdl&&download_info~=nil)||(!mdl&&download_info==nil))
assert(mdl~="")
assert(tonumber(download_info)~=0)

mdl=mdl||false

 pl:OutfitSetInfo(mdl,download_info,skin,bodygroups,dependency_manifest)

local thread=pl.outfitter_co_thread

 assert(thread~=true)

local status=thread&&coroutine.status(thread)

if status&&status~="dead"then
 return
 end

 local status=pl.outfitter_changing
 if status then
 dbge("ChangeOutfitThread","was already changing?",pl)
end

 pl.outfitter_co_thread=true
 pl.outfitter_co_thread=co(ChangeOutfitThread,pl)
end

function OnChangeOutfit(pl,...)
pl:SetWantOutfit(...)
end

function ChangeOutfitThread(pl)
pl.outfitter_changing=true
 pl.outfitter_last_error=nil

 local _,download_info=pl:OutfitInfo()
if download_info then
 _load_info_history[download_info]={state="loading",time=SysTime()}
end

 co.waittick()

for i=1,8192 do
 assert(i<8000,"loop fuckup")

if i>1 then
 co.sleep(.5)
end

 local ok,err=co.wait_player(pl)
if!ok then
 dbg("ChangeOutfitThread","ABORT",pl,"VANISH",err)
return
 end

 local hash=pl:OutfitHash()
local ret,err=ChangeOutfitThreadWorker(pl,hash)

local ok,err2=co.wait_player(pl)
if!ok then
 dbg("ChangeOutfitThread","ABORT",pl,"VANISH",err2)
return
 end

 if!ret then
 dbg("ChangeOutfit",pl,"ChangeOutfitThreadWorker ERROR:",err||"???")
end

 local newhash=pl:OutfitHash()
if pl:OutfitCheckHash(hash)then
 if i>1 then
 dbgn(3,"ChangeOutfitThread","finished changing after",i,"iterations",pl)
end
 break
 end
 end
 pl.outfitter_changing=false
end

local function HBAD(pl,hash)
local ok=pl:OutfitCheckHash(hash)
return!ok
end



function ChangeOutfitThreadWorker(pl,hash)
assert(pl:OutfitCheckHash(hash))
assert(!HBAD(pl,hash))

local mdl,download_info,skin,bodygroups=pl:OutfitInfo()
local dependency_manifest=pl:OutfitDependencyManifest()
mdl=mdl||false

 dbg("ChangeOutfit","BEGIN",pl,mdl||"unset",download_info)


if!mdl then
 RESET(pl)
return true
 end


 local exists=HasMDL(mdl)
if exists then
 if tonumber(download_info)then
 local fileinfo=co_steamworks_FileInfo(download_info)
if istable(fileinfo)&&IsAddonNSFWBlocked(fileinfo,download_info)then
 dbg("ChangeOutfit",download_info,"NSFW blocked on re-mount")
_load_info_history[download_info]={state="error",error="blocked title",mdl=mdl,time=SysTime()}
pl.outfitter_last_error={error="blocked title",download_path=download_info,mdl=mdl,time=SysTime()}
return false,"blocked title"
end

 if ShouldMountChildren()then
 local ok,err,err2=coMountWSChildren(download_info,dependency_manifest)
if!ok then
 dbg("ChangeOutfit",download_info,"child mount fail",err,err2)
coUIDependencyFailureMsg(pl,download_info,err,err2)
end
 end

 local ok,err=co.wait_player(pl)
if!ok then
 dbg("ChangeOutfit","ABORT",pl,"VANISH",err)
return false,"noplayer"
end

 if HBAD(pl,hash)then return false,"outdated"end
 end

 local ret=hook.Run("CanOutfit",pl,pl:OutfitInfo())
if ret==false then
 return false,"canoutfit"
end

 if HBAD(pl,hash)then return false,"outdated"end

 local ok,err=SET(pl,mdl,download_info,skin,bodygroups)
if!ok&&IsEnabled()then
 dbge("DoChangeOutfit","Setting model failed, but file.Existed",err,mdl)
end
 if ok&&download_info then
 _load_info_history[download_info]={state="ready",mdl=mdl,time=SysTime()}
end
 if ok then
 pl.outfitter_last_error=nil
 end

 return true
 end


 local ok,err=AcquireAssets(download_info,pl,mdl,dependency_manifest)
if!ok then
 dbg("DoChangeOutfit","NeedWS failed",err,"continuing...",pl,mdl,download_info)
if err=='oversize'then
 coUIOversizeMsg(pl,download_info)
end
 if download_info then
 _load_info_history[download_info]={state="error",error=err||"unknown",mdl=mdl,time=SysTime()}
end
 pl.outfitter_last_error={error=err||"unknown",download_path=download_info,mdl=mdl,time=SysTime()}
end

 local ok,err=co.wait_player(pl)
if!ok then
 dbg("ChangeOutfit","ABORT",pl,"VANISH",err)
return false,"noplayer"
end



 if HBAD(pl,hash)then return false,"outdated"end


 if!HasMDL(mdl)then
 dbg("DoChangeOutfit","HasMDL()=false",pl,mdl,download_info)
RESET(pl)
return false,"mdl"
end


 local ret=hook.Run("CanOutfit",pl,pl:OutfitInfo())
if ret==false then
 return false,"canoutfit"
end


 if HBAD(pl,hash)then return false,"outdated"end


 SET(pl,mdl,download_info,skin,bodygroups)
pl.outfitter_last_error=nil
 if download_info then
 _load_info_history[download_info]={state="ready",mdl=mdl,time=SysTime()}
end

 dbg("ChangeOutfit","FINISHED",pl,mdl||"unset",download_info)

return true
end

function AcquireAssets(download_info,pl,mdl,dependency_manifest)
if download_info&&tonumber(download_info)then
 return NeedWS(download_info,pl,mdl,dependency_manifest)
end
 if IsHTTPURL(download_info)then
 if AllowedHTTPURL(download_info)then
 return NeedHTTPGMA(download_info,pl,mdl)
else
 return nil,'URL not allowed: '.. tostring(download_info)
end
 end
 return nil,'invalid download_info'
end

function RemoveOutfit()
NetworkOutfit()
OnChangeOutfit(LocalPlayer())
end

function BroadcastMyOutfit(a)
assert(!a)
local mdl,download_info,s,bg=LocalPlayer():OutfitInfo()
local dependency_manifest=LocalPlayer():OutfitDependencyManifest()
if!ShouldMountChildren()then dependency_manifest=nil end
 dbg("BroadcastMyOutfit",mdl,download_info,s,bg,DependencyManifestID(dependency_manifest))

NetworkOutfit(mdl,download_info,dependency_manifest)

return mdl,download_info
end

hook.Add("PlayerSlowThink",Tag,function(pl)
if pl:InPVS()then
 OnPlayerVisible(pl)
end
end)

net.Receive(NTagSkin,function()
notification.AddLegacy("You must have submitted an outfit before changing skin",NOTIFY_ERROR,4)
surface.PlaySound("common/wpn_denyselect.wav")
end)
