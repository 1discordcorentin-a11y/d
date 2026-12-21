-- oink.industries
-- lua source: addons/outfitter/lua/outfitter/ui.lua
local Tag='outfitter'
local NTag='OF'

module(Tag,package.seeall)

local GENERIC="ui/buttonclick.wav"

local NOUI=OUTFITTER_NO_UI


function Loc(key,...)
local s=language&&language.GetPhrase&&language.GetPhrase(key)||key
 if select('#',...)>0 then
 local ok,r=pcall(string.format,s,...)
if ok then return r end
 end
 return s
end

function SOUND(s,force)
if NOUI||(!force&&!CanPlaySounds())then return end
 surface.PlaySound(s)
end

local mounting
local _mounting
hook.Add('DrawOverlay',Tag,function()
if!_mounting&&!mounting then return end

 if _mounting==true||mounting then
 _mounting=RealTime()+.5
 return
 end
 if _mounting<RealTime()then _mounting=false end

 local sw,sh=ScrW(),ScrH()
surface.SetTextColor(255,255,255,255)
surface.SetFont "closecaption_normal"
surface.SetDrawColor(90,90,90,200)
local txt="#dupes.loading"
local tw,th=surface.GetTextSize(txt)
local bw,bh=tw+24*2,
th+8*2
 local bx,by=sw*.5 - bw*.5,
sh*.2 - bh*.9
 local tx,ty=bx+bw*.5 - tw*.5,
by+bh*.5 - th*.5

 surface.DrawRect(bx,by,bw,bh)
surface.SetDrawColor(255,120,120,200)
surface.DrawOutlinedRect(bx,by,bw,bh)
surface.SetDrawColor(255,0,0,200)
surface.DrawOutlinedRect(bx - 1,by - 1,bw+2,bh+2)
surface.DrawOutlinedRect(bx - 3,by - 3,bw+6,bh+6)
surface.SetTextPos(tx,ty)
surface.DrawText(txt)
end)


function UIMounting(yes)
dbg("UIMounting",yes)

if yes then
 _mounting=true
 if mounting then return end
 notification.AddProgress(Tag,
Loc("outfitter_n_mounting"))
SOUND(GENERIC)
else
 if!mounting then return end
 timer.Simple(1,function()
if mounting then return end

 notification.Kill(Tag)
end)
notification.AddProgress(Tag,Loc("outfitter_n_mounted"))
SOUND "garrysmod/content_downloaded.wav"
end
 mounting=yes
end

function UIFullupdate()
notification.AddLegacy(Loc("outfitter_n_refresh"),NOTIFY_ERROR,4)
SOUND 'items/cart_explode_trigger.wav'
end

function UIOnEnforce(pl)

if CanPlaySounds()then
 pl:EmitSound 'items/powerup_pickup_agility.wav'
end
end

local fstatus={}
function SetUIFetching(wsid,is,FR,force)
local ID=Tag .. wsid
 local canDlNotify=force||CanDownloadNotification()

if is then
 local title=fstatus[wsid]
if title then return end
 title=true
 fstatus[wsid]=title
 if canDlNotify then
 notification.AddProgress(ID,Loc("outfitter_n_downloading",wsid))
end
 SOUND('ui/hint.wav')

co(function()
local fileinfo=co_steamworks_FileInfo(wsid)

if!fileinfo then return end
 local name=fileinfo.title
 if!name then return end

 co.waittick()
co.waittick()
local title2=fstatus[wsid]

if!title2||title2~=title then return end
 fstatus[wsid]=name
 if canDlNotify then
 notification.AddProgress(ID,Loc("outfitter_n_downloading_name",name))
end

 end)
else
 local title=fstatus[wsid]
fstatus[wsid]=false
 if!title then return end
 local _title=title
 title=title~=true&&title||wsid
 if canDlNotify then
 notification.AddProgress(ID,title .. " ("..(FR&&tostring(FR)||Loc("outfitter_n_done")).. ")")
end
 co(function()
co.sleep(FR&&4||1.5)

local status=fstatus[wsid]

if status then return end

 notification.Kill(ID)
end)
end
end

local function Command(com,v1)
com=com:lower()

if NOUI then return end

 if com=="outfit"||com=="otufit"||com=="oufit"||com=="fouti"then
 local n=v1&&tonumber(v1:Trim())
v1=v1&&v1:lower():Trim()

if!n&&v1 then
 n=UrlToWorkshopID(tostring(v1))
if n then
 n=tonumber(n)
end
 end

 dbg("outfitcmd",v1,n)
if n then
 UIChangeModelToID(n)
elseif v1=="apply"||v1=='aply'||v1=='a'||v1=="send"||v1=='snd'||v1=='s'then
 UIBroadcastMyOutfit()
elseif v1=="cancel"||v1=='c'||v1=='canecl'||v1=='d'||v1=='del'||v1=='delete'||v1=='remove'then
 UICancelAll()
elseif v1=="autowear"||v1=="save"then
 SetAutowear()
elseif v1=="fixanims"then
 FixLocalPlayerAnimations(true)
elseif v1=="fullupdate"then
 Fullupdate()
else
 GUIOpen()

end
 return true
 elseif com==Tag||com=='outfiter'||com=='oufiter'||com=='oufitr'||com=='utfitter'||com=='utfiter'then
 local n=v1&&tonumber(v1)
if!n&&v1 then
 n=UrlToWorkshopID(tostring(v1))
if n then
 n=tonumber(n)
end
 end
 if n then
 UIChoseWorkshop(n,false,true)
elseif v1=="fixanims"then
 FixLocalPlayerAnimations(true)
elseif v1=="fullupdate"then
 Fullupdate()
elseif v1&&v1:len()>0 then
 GUIWantChangeModel(v1)
else
 GUIOpen()
end
 return true
 end
end


concommand.Add(Tag .. '_cmd',function(_,_,args,line)
if!line then
 chat.AddText("[Outfitter] ".. Loc("outfitter_err_concommand"))
line=args[1]
end
 if line:find "https?:$"then
 MsgC(Color(255,155,111,255),Loc("outfitter_invalidusage").. ' ',Color(255,240,240,255),
Loc("outfitter_quoteurl").. ' outfitter "https://steamcommunity.com/sharedfiles/filedetails/?id=1234"\n')
return
 end
 if args&&args[1]then
 local n=UrlToWorkshopID(line)
if n then
 args={n}
end
 end
 Command('outfit',unpack(args))
end,nil,"Outfitter command: accepts workshop IDs, URLs, or subcommands (apply, cancel, autowear, etc.)")

concommand.Add(Tag .. '_cancel',function()
UICancelAll()
end,nil,"Cancel current outfit and reset to default")

concommand.Add(Tag .. '_reset',function()
UICancelAll()
end,nil,"Reset outfit to default player model")

concommand.Add(Tag,function(_,_,args,line)
if!line then
 chat.AddText("[Outfitter] ".. Loc("outfitter_err_concommand"))
line=args[1]
end
 if line:find "https?:$"then
 MsgC(Color(255,155,111,255),Loc("outfitter_invalidusage").. ' ',Color(255,240,240,255),
Loc("outfitter_quoteurl").. ' outfitter "https://steamcommunity.com/sharedfiles/filedetails/?id=1234"\n')
return
 end
 if args&&args[1]then
 local n=UrlToWorkshopID(line)
if n then
 args={n}
end
 end

 Command(Tag,unpack(args))
end,nil,"Open outfitter GUI or apply an outfit by ID/URL")

hook.Add("ChatCommand",Tag,function(com,v1)
return Command(com,v1)
end)

concommand.Add("outfitter_bodygroups_list",function(_,_,_,mdl)
if!mdl||mdl:Trim()==""then
 mdl=LocalPlayer():GetModel()
end

 MsgN("Listing bodygroups of ",mdl)
local ok,mdl=pcall(mdlinspect.Open,mdl)
if!ok then
 print(mdl)
return
 end

 local t=mdl:BodyParts()
MsgN "================"
local found
 for i,dat in next,t do
 found=true
 if dat.nummodels&&dat.nummodels>1 then
 Msg(' '.. tostring(dat.nummodels).. ' groups  |  ')
print(dat.name)
else
 Msg(' No groups |  ')
print(dat.name)
end
 end
 if!found then print "No bodygroups??"end
 MsgN "================"
end,nil,"List bodygroups of current or specified model")

concommand.Add("outfitter_skin_set",function(pl,cmd,args,line)
local n=tonumber(args[1]||1)||1
 RequestSkin(n)
LocalPlayer().outfitter_skin=n
end,nil,"Set skin number for current outfit")


concommand.Add("outfitter_bodygroups_set",function(_,cmd,args,line)
if!line then
 chat.AddText("[Outfitter] ".. Loc("outfitter_err_concommand"))
line=args[1]
end
 if line:Trim()==""then
 print("Usage: outfitter_bodygroups_set HeadAttachment=0,Backpack=2,Shorts=1")
return
 end

 local t={}
for entry in line:gmatch '[^%,]+'do
 local k,v=entry:match '([^%="]+)%=(%d%d?)'
if k then
 t[k]=tonumber(v)
end
 end

 local pl=LocalPlayer()
local mdl=mdlinspect.Open(pl:GetModel())
local bodyparts=mdl:BodyParts()
local bp=mdlinspect.BodyPartBuilder(bodyparts,0)

print(table.ToString(t))

pl.outfitter_bodygroups={}

for k,v in next,t do
 local ok,a,b,c=bp:Set(k,v)

if ok then
 pl.outfitter_bodygroups[k]=v
 else
 Msg("[Set Bodygroup] Failed setting ",k,": ")
print(b)
end
 end

 pl:SetBodyGroupData(bp:GetValue())
end,nil,"Set bodygroups (e.g. HeadAttachment=0,Backpack=2)")


CWHITE=Color(255,255,255,255)
CBLACK=Color(0,0,0,0)
local ns=0
function UIError(...)
dbgn(2,...)
local t={Color(200,50,10),'[Outfitter ERROR] ',CWHITE,...}
local now=RealTime()
if ns<now then
 ns=now+1
 SOUND("common/warning.wav")
end
 local t2={}
for i=1,select('#',...)do
 local v=select(i,...)
v=tostring(v)||"no value"
t2[i]=v
 end
 local str=table.concat(t2,' ')

notification.AddLegacy(str,NOTIFY_ERROR,4)
chat.AddText(CWHITE,unpack(t))
end

local ns=0
function UIMsg(...)
local t={Color(50,200,10),'[Outfitter] ',CWHITE,...}
local now=RealTime()
if ns<now then
 ns=now+1
 SOUND("weapons/grenade/tick1.wav")
end
 chat.AddText(unpack(t))
end

local mdllist
local handslist
local chosen_download_info
local tried_mounting
local mount_path
local chosen_mdl
local mdllist_extra
local chosen_dependency_manifest
function UIGetMDLList()
return mdllist
end

function UIGetMDLListExtra()
return mdllist_extra
end

function UITriedMounting()
return tried_mounting
end

function UIGetChosenMDL()
return chosen_mdl
end

function UIGetWSID()
return tonumber(chosen_download_info)
end

function UIGetDownloadInfo()
return!tonumber(chosen_download_info)&&chosen_download_info
end

function UIGetDownloadInfoX()
return chosen_download_info
end

function UIGetDependencyManifest()
return chosen_dependency_manifest
end

function UISetDependencyManifest(dependency_manifest)
chosen_dependency_manifest=NormalizeDependencyManifest(dependency_manifest)
end

function UIApplyDependencyManifest(dependency_manifest)
UISetDependencyManifest(dependency_manifest)

local pl=LocalPlayer()
local mdl,download_info,skin,bodygroups=pl:OutfitInfo()
if mdl&&download_info==chosen_download_info then
 OnChangeOutfit(pl,mdl,download_info,skin,bodygroups,chosen_dependency_manifest)
end
end

function coUIReviewDependencies(wsid,dependency_manifest)
local graph,err=coResolveWSDependencies(wsid)
if!graph then return nil,err end
 if graph.count==0 then return MakeDependencyManifest()end
 if!GUIReviewDependencies then return nil,"no dependency review gui"end

 local cb=co.newcb()
GUIReviewDependencies(graph,dependency_manifest,cb)
return co.waitcb(cb)
end

function UICancelAll()
UIMsg(Loc("outfitter_msg_unset"))

mdllist=nil
 mdllist_extra=nil
 chosen_download_info=nil
 mount_path=nil
 tried_mounting=nil
 chosen_mdl=nil
 chosen_dependency_manifest=nil

 RemoveOutfit()
EnforceHands()
UIClearBodyGroupData()
UIClearSkin()
end

function UIClearBodyGroupData()
LocalPlayer():SetBodyGroupData(0)
end

function UIClearSkin()
LocalPlayer().outfitter_skin=1
 RequestSkin(1)
end

function UIBroadcastMyOutfit()
local mdl,wsid=BroadcastMyOutfit()
if mdl then
 SOUND "ui/item_robot_arm_pickup.wav"
else
 SOUND "ui/item_robot_arm_drop.wav"
end
 return mdl,wsid
end

local relay_opengui
function UIChangeModelToID(n,opengui)
if co.make(n,opengui)then return end

 dbg("UIChangeModelToID",n)

UIClearBodyGroupData()
UIClearSkin()

chosen_mdl=nil

 if!chosen_download_info then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_choosefirst"))
end
 if!mdllist||#mdllist==0 then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_nomodels"))
end
 local mdl=mdllist[n]
if!mdl then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_badindex"))
end

 assert(mount_path,"mount_path missing for ".. tostring(chosen_download_info))
local ok,err=coMountWS(mount_path)

if!ok then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_mount",tostring(err)))
end

 assert(mdl.Name)

chosen_mdl=n
 relay_opengui=opengui


 OnChangeOutfit(LocalPlayer(),mdl.Name,chosen_download_info,nil,nil,chosen_dependency_manifest)
dbg("EnforceHands?",ShouldHands(),n,mdllist[2]==nil,handslist,handslist&&handslist[1])
if n==1&&nil==mdllist[2]&&handslist&&next(handslist)~=nil&&ShouldHands()then
 local _,entry=next(handslist)
EnforceHands(entry.Name)
else
 EnforceHands()
end
end

local silent_apply_mdl
function UISetSilentApplyModel(mdl)
silent_apply_mdl=mdl
end

hook.Add("OutfitApply",Tag,function(pl,mdl)
if pl==LocalPlayer()&&mdl then
 local opengui=relay_opengui
 relay_opengui=false

 if NOUI then return end

 notification.AddLegacy(Loc("outfitter_n_changed"),NOTIFY_UNDO,2)
SOUND(GENERIC)
if silent_apply_mdl~=mdl then
 UIMsg(Loc("outfitter_msg_sendhint"))
end
 silent_apply_mdl=nil
 if opengui then
 GUIOpen()
end
 end
end)

function UIChoseWorkshop(wsid,opengui,review_dependencies)
assert(tonumber(wsid))

if co.make(wsid,opengui,review_dependencies)then return end

 local previous_dependency_manifest
 if tostring(chosen_download_info)==tostring(wsid)then
 previous_dependency_manifest=chosen_dependency_manifest
 end
 if!previous_dependency_manifest then
 local pl=LocalPlayer()
if pl:IsValid()then
 local _,current_wsid=pl:OutfitInfo()
local current_dependency_manifest=pl:OutfitDependencyManifest()
if tostring(current_wsid)==tostring(wsid)then
 previous_dependency_manifest=current_dependency_manifest
 end
 end
 end

 mdllist=nil
 chosen_download_info=nil
 mount_path=nil
 tried_mounting=nil
 chosen_mdl=nil
 chosen_dependency_manifest=nil

 SetUIFetching(wsid,true)
co.sleep(.5)
local path,err,err2=coFetchWS(wsid)
co.sleep(.2)
SetUIFetching(wsid,false,!path&&(err&&tostring(err)||"FAILED?"))

if!path then
 dbg("UIChoseWorkshop",wsid,"FetchWS failed:",err,err2)
if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_download",wsid,tostring(err~=nil&&tostring(err)||GetLastMountErr&&GetLastMountErr())))
end
 co.sleep(.2)

local mdls,extramodelinfos,err=GMAPlayerModels(path)


if!mdls&&extramodelinfos=='notgma'then
 local header=file.Read(path,'GAME')
dbgn(2," TestLZMA(",path,") ==",("%q"):format(header&&header:sub(1,14)||"nil"),TestLZMA(path))
end
 if!mdls&&extramodelinfos=='notgma'&&TestLZMA(path)then
 local newpath,extramodelinfos=coDecompress(path)
if!newpath then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_download",wsid,tostring(extramodelinfos~=nil&&tostring(extramodelinfos)||GetLastMountErr&&GetLastMountErr())))
end
 path=newpath


 mdls,extramodelinfos,err=GMAPlayerModels(path)

end


 if!mdls then
 dbge("UIChoseWorkshop",wsid,"GMAPlayerModels failed for:",extramodelinfos,err)
notification.AddLegacy(
'[Outfitter] '.. tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos),
NOTIFY_ERROR,2)
if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_parse",wsid,tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos)))
end

 local ok,err=GMABlacklist(path)
if!ok then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_blocked",tostring(err=="oversize vtf"&&Loc("outfitter_err_bigtex")||err)))
end

 if!mdls[1]then
 dbg("UIChoseWorkshop","GMAPlayerModels",wsid,"no valid models!?")

if opengui then GUIOpen()end

 UIError(Loc("outfitter_err_novalid",wsid))
if extramodelinfos&&istable(extramodelinfos)&&extramodelinfos.discards&&next(extramodelinfos.discards)then
 for mdl,dat in next,extramodelinfos.discards||{}do
 mdl=MDLToUI(mdl)
if dat.error_vvd then
 UIError(mdl,":",tostring(TranslateError(dat.error_vvd)))
elseif dat.error_player then
 UIError(mdl,":",tostring(TranslateError(dat.error_player)))
end
 end
 end
 end

 if review_dependencies&&ShouldMountChildren()then
 local dependency_manifest,err=coUIReviewDependencies(wsid,previous_dependency_manifest)
if dependency_manifest==false then
 GUIOpen()
return
 elseif dependency_manifest then
 chosen_dependency_manifest=dependency_manifest
 elseif err then
 UIError(Loc("outfitter_err_depreview",tostring(err)))
end
 end

 co.sleep(.2)

if mdls[2]then
 UIMsg(Loc("outfitter_msg_models"))
for k,mdl in next,mdls do
 UIMsg(" ".. k .. ". ".. tostring(mdl&&MDLToUI(mdl.Name)))
end
 elseif mdls[1]then
 UIMsg(Loc("outfitter_msg_gotmodel",tostring(MDLToUI(mdls[1].Name))))
end

 chosen_download_info=wsid
 mdllist=mdls
 mdllist_extra=extramodelinfos
 handslist=extramodelinfos.hands
 mount_path=path

 if mdls[2]then
 UIMsg(Loc("outfitter_msg_choosehint"))
if opengui then GUIOpen()end
 else
 UIChangeModelToID(1,opengui)
end
end

function UIChoseHTTPGMA(download_info,opengui)
if co.make(download_info,opengui)then return end
 assert(!tonumber(download_info))

mdllist=nil
 chosen_download_info=nil
 mount_path=nil
 tried_mounting=nil
 chosen_mdl=nil
 chosen_dependency_manifest=nil

 local id=URLFilename(download_info)||"httpgma:".. util.CRC(download_info)

SetUIFetching(id,true)
co.sleep(.1)
local data,err,err2=coFetchGMA(download_info)
co.sleep(.1)
SetUIFetching(id,false,!data&&(err&&tostring(err)||"FAILED?"))
if!data then
 dbg("UIChoseHTTPGMA",id,"FetchWS failed:",err,err2)
if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_download",id,tostring(err~=nil&&tostring(err)||GetLastMountErr&&GetLastMountErr())))
end
 co.sleep(.2)

local path=data.path
 local mdls,extramodelinfos,err=GMAPlayerModels(path)


if!mdls&&extramodelinfos=='notgma'then
 local header=file.Read(path,'GAME')
dbgn(2," TestLZMA(",path,") ==",("%q"):format(header&&header:sub(1,14)||"nil"),TestLZMA(path))
end
 if!mdls&&extramodelinfos=='notgma'&&TestLZMA(path)then
 local newpath,extramodelinfos=coDecompress(path)
if!newpath then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_download",id,tostring(extramodelinfos~=nil&&tostring(extramodelinfos)||
GetLastMountErr&&GetLastMountErr())))
end
 path=newpath


 mdls,extramodelinfos,err=GMAPlayerModels(path)

end


 if!mdls then
 dbge("UIChoseHTTPGMA",id,"GMAPlayerModels failed for:",extramodelinfos,err)
notification.AddLegacy(
'[Outfitter] '.. tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos),
NOTIFY_ERROR,2)
if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_parse",id,tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos)))
end

 local ok,err=GMABlacklist(path)
if!ok then
 if opengui then GUIOpen()end
 return UIError(Loc("outfitter_err_blocked",tostring(err=="oversize vtf"&&Loc("outfitter_err_bigtex")||err)))
end

 if!mdls[1]then
 dbg("UIChoseHTTPGMA","GMAPlayerModels",id,"no valid models!?")

if opengui then GUIOpen()end

 UIError(Loc("outfitter_err_novalid",id))
if extramodelinfos&&istable(extramodelinfos)&&extramodelinfos.discards&&next(extramodelinfos.discards)then
 for mdl,dat in next,extramodelinfos.discards||{}do
 mdl=MDLToUI(mdl)
if dat.error_vvd then
 UIError(mdl,":",tostring(TranslateError(dat.error_vvd)))
elseif dat.error_player then
 UIError(mdl,":",tostring(TranslateError(dat.error_player)))
end
 end
 end
 end

 co.sleep(.2)

if mdls[2]then
 UIMsg(Loc("outfitter_msg_models"))
for k,mdl in next,mdls do
 UIMsg(" ".. k .. ". ".. tostring(mdl&&MDLToUI(mdl.Name)))
end
 elseif mdls[1]then
 UIMsg(Loc("outfitter_msg_gotmodel",tostring(MDLToUI(mdls[1].Name))))
end

 chosen_download_info=download_info
 mdllist=mdls
 mdllist_extra=extramodelinfos
 handslist=extramodelinfos.hands
 mount_path=path

 if mdls[2]then
 UIMsg(Loc("outfitter_msg_choosehint"))
if opengui then GUIOpen()end
 else
 UIChangeModelToID(1,opengui)
end
end





function SetAutowear()
local pl=LocalPlayer()

local current=api.get_current()

if current then
 local t={
mdl=current.mdl,
wsid=current.download_path,
skin=current.skin,
bodygroup=current.bodygroups,
setbodygroupdata=pl:GetBodyGroupData(),
hands=pl.outfitter_hands,
dependency_manifest=current.dependency_manifest
}

util.SetPData("0",Tag .. '_autowear',util.TableToJSON(t))
UIMsg(Loc("outfitter_msg_autowear_on"))
else
 util.RemovePData("0",Tag .. '_autowear')
UIMsg(Loc("outfitter_msg_autowear_off"))
end
end

local oversized={}
function coUIOversizeMsg(pl,wsid)
if oversized[wsid]then return end
 oversized[wsid]=true

 local fileinfo=co_steamworks_FileInfo(wsid)

local maxsz=outfitter_maxsize:GetFloat()
maxsz=maxsz*1000*1000
 maxsz=string.NiceSize(maxsz)
local szstr=""
if fileinfo&&istable(fileinfo)&&fileinfo.size then
 szstr=("(%s) "):format(string.NiceSize(fileinfo.size||0))
end

 local post=(fileinfo&&istable(fileinfo)&&fileinfo.size)
&&Loc("outfitter_msg_oversize_sz_post",string.NiceSize(fileinfo.size||0),maxsz)
||Loc("outfitter_msg_oversize_post",maxsz)
UIMsg(Loc("outfitter_msg_oversize_pre").. " ",pl," ".. post)
end

local dependency_failures={}
function coUIDependencyFailureMsg(pl,wsid,err,err2)
local key=table.concat({tostring(pl),tostring(wsid),tostring(err),tostring(err2)},"|")
if dependency_failures[key]then return end
 dependency_failures[key]=true

 local detail=err2&&" ("..(err=="oversize"&&string.NiceSize(err2)||tostring(err2)).. ")"||""
local msg=Loc("outfitter_msg_depfail",tostring(pl),tostring(err),detail)

Msg("[Outfitter] ")
print(msg)
UIMsg(msg)
notification.AddLegacy("[Outfitter] ".. msg,NOTIFY_ERROR,4)
end



function coDoAutowear()
local dat=util.GetPData("0",Tag .. '_autowear')
if!dat||dat==""||dat=="nil"then return end
 local t=util.JSONToTable(dat)
if!t then return end
 if!t.mdl then return end
 if t.mdl==""then return end

 local mdl,wsid,skin,bodygroup,setbodygroupdata=t.mdl,t.wsid,t.skin,t.bodygroup,t.setbodygroupdata
 local hands=t.hands
 local dependency_manifest=NormalizeDependencyManifest(t.dependency_manifest)

if!mdl then return end

 dbg("Autowearing",mdl,"from",wsid,"setbodygroupdata=",setbodygroupdata)

SetUIFetching(wsid,true)
co.sleep(.5)
local path,err,err2=coFetchWS(wsid)
co.sleep(.2)
SetUIFetching(wsid,false,!path&&(err&&tostring(err)||"FAILED?"))

if!path then
 dbg("coDoAutowear",wsid,"FetchWS failed:",err,err2)
return UIError(Loc("outfitter_err_download",wsid,tostring(err~=nil&&tostring(err)||GetLastMountErr&&GetLastMountErr())))
end
 co.sleep(.2)

local mdl_exists=file.Exists(mdl,'GAME')
local skip_additional_checks=mdl_exists
 if!IsUGCFilePath(path)then
 skip_additional_checks=false
 end

 local mdls,extramodelinfos,err

 if!skip_additional_checks then
 mdls,extramodelinfos,err=GMAPlayerModels(path)

if!mdls&&extramodelinfos=='notgma'then
 local header=file.Read(path,'GAME')
dbgn(2," TestLZMA(",path,") ==",("%q"):format(header&&header:sub(1,14)||"nil"),TestLZMA(path))
end
 if!mdls&&extramodelinfos=='notgma'&&TestLZMA(path)then
 local newpath,extramodelinfos=coDecompress(path)
if!newpath then
 return UIError(Loc("outfitter_err_download",wsid,tostring(extramodelinfos~=nil&&tostring(extramodelinfos)||GetLastMountErr&&GetLastMountErr())))
end
 path=newpath


 mdls,extramodelinfos,err=GMAPlayerModels(path)

end


 if!mdls then
 dbge("coDoAutowear",wsid,"GMAPlayerModels failed for:",extramodelinfos,err)
notification.AddLegacy(
'[Outfitter] '.. tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos),
NOTIFY_ERROR,2)
return UIError(Loc("outfitter_err_parse",wsid,tostring(extramodelinfos=="nomdls"&&Loc("outfitter_err_nomdlsfound")||extramodelinfos)))
end

 local ok,err=GMABlacklist(path)
if!ok then
 return UIError(Loc("outfitter_err_blocked",tostring(err=="oversize vtf"&&Loc("outfitter_err_bigtex")||err)))
end

 if!mdls[1]then
 dbge("coDoAutowear","GMAPlayerModels",wsid,"no models!?")
return UIError(Loc("outfitter_err_novalid",wsid))
end
 end

 co.sleep(.2)

local chosen_download_info=wsid
 local handslist=extramodelinfos&&extramodelinfos.hands
 local mount_path=path

 if!skip_additional_checks then
 assert(mount_path,"mount_path missing for ".. tostring(chosen_download_info))
local ok,err=coMountWS(mount_path)

if!ok then
 return UIError(Loc("outfitter_err_mount",tostring(err)))
end
 end

 assert(mdl)

UISetSilentApplyModel(mdl)


OnChangeOutfit(LocalPlayer(),mdl,chosen_download_info,nil,nil,dependency_manifest)


dbg("coDoAutowear","EnforceHands",ShouldHands(),next(handslist||{}))
if next(handslist||{})~=nil&&ShouldHands()then
 local _,entry=next(handslist)
EnforceHands(entry.Name)
else
 EnforceHands()
end



 if setbodygroupdata&&setbodygroupdata~=0 then
 dbg("SetBodyGroupData",setbodygroupdata)
LocalPlayer():SetBodyGroupData(setbodygroupdata)
end
 if skin then
 skin=tonumber(skin||1)||1
 LocalPlayer().outfitter_skin=skin
 RequestSkin(skin)
end
 BroadcastMyOutfit()

return true
end

local warned
function UIWarnDownloadFailures(wsid)
wsid=tostring(wsid||"0")
SetUIFetching(wsid,false,Loc("outfitter_n_timeout"))
SOUND("common/warning.wav")
if!warned then
 warned=true
 chat.AddText(Color(255,100,100,255),Loc("outfitter_alert_title").. " ",Color(255,144,144,255),
Loc("outfitter_alert_timeout"))
end
end
