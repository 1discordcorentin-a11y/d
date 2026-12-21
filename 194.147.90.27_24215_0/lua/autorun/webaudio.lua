-- oink.industries
-- lua source: lua/autorun/webaudio.lua






local function b(s)
return tonumber(s,2)
end




local Modify={
volume=b"000000000001",
time=b"000000000010",
pos=b"000000000100",
playing=b"000000001000",
playback_rate=b"000000010000",
direction=b"000000100000",
parented=b"000001000000",
radius=b"000010000000",
looping=b"000100000000",
mode=b"001000000000",
reserved=b"010000000000",

destroyed=b"100000000000",

all=b"111111111111"
}


local MODIFY_LEN=math.ceil(math.log(Modify.all,2))


local ID_LEN=math.ceil(math.log(1024,2))

local FFTSAMP_LEN=8

local function toBinary(n,bits)
bits=bits||32

 local t={}
for i=bits,1,-1 do


 t[bits - i]=bit.band(bit.rshift(n,i),1)
end

 return "0b".. table.concat(t)
end

local function hasModifyFlag(first,...)
return bit.band(first,...)~=0
end


local function getFlags(number)
local out={}
for enum_name,enum_val in pairs(Modify)do
 if hasModifyFlag(number,enum_val)then
 table.insert(out,enum_name)
end
 end
 return out
end


local WAAdminOnly=CreateConVar("wa_admin_only","0",FCVAR_REPLICATED,"Whether creation of WebAudio objects should be limited to admins. 0 for everyone, 1 for admins, 2 for superadmins. wa_enable_sv takes precedence over this",0,2)
local WASCCompat=CreateConVar("wa_sc_compat","0",FCVAR_ARCHIVE,"Whether streamcore-compatible functions should be generated for E2.",0,1)


local WAMaxStreamsPerUser=CreateConVar("wa_stream_max","5",FCVAR_REPLICATED,"Max number of streams a player can have at once.",1,30)


local WAEnabled=CreateConVar("wa_enable","1",FCVAR_ARCHIVE+FCVAR_USERINFO,"Whether webaudio should be enabled to play on your client/server or not.",0,1)
local WAMaxVolume=CreateConVar("wa_volume_max","300",FCVAR_ARCHIVE,"Highest volume a webaudio sound can be played at, in percentage. 200 is 200%. SHARED Convar",0,100000)
local WAMaxRadius=CreateConVar("wa_radius_max","3000",FCVAR_ARCHIVE,"Farthest distance a WebAudio stream can be heard from. Will clamp to this value. SHARED Convar",0,1000000)
local WAFFTEnabled=CreateConVar("wa_fft_enable","1",FCVAR_ARCHIVE,"Whether FFT data is enabled for the server / your client. You shouldn't need to disable it as it is very lightweight.",0,1)




local WAVerbosity
 do
 WAVerbosity=CreateConVar("wa_verbosity","1",FCVAR_ARCHIVE,"Verbosity of WebAudio information & warnings printed to your console. 2 is warnings & stream logging, 1 is only warnings (default), 0 is nothing (Not recommended).",0,2)
end

local Black=Color(0,0,0,255)
local Color_Warn=Color(243,71,41,255)
local Color_Notify=Color(65,172,235,255)
local White=Color(255,255,255,255)

local function warn(...)
local msg=string.format(...)
MsgC(Black,"[",Color_Warn,"WA",Black,"]",White,": ",msg,"\n")
end

local function notify(...)
local msg=string.format(...)
MsgC(Black,"[",Color_Notify,"WA",Black,"]",White,": ",msg,"\n")
end

if WebAudio&&WebAudio.disassemble then




 WebAudio.disassemble()
end


























_G.WebAudio={}
WebAudio.__index=WebAudio

WebAudio.MODIFY_LEN=MODIFY_LEN
WebAudio.ID_LEN=ID_LEN
WebAudio.FFTSAMP_LEN=FFTSAMP_LEN




WebAudio.MODE_2D=0

WebAudio.MODE_3D=1

local WebAudioCounter=0
local WebAudios={}

local MaxID=1023
local TopID=-1
local IsSequential=true

local function register(id)

WebAudioCounter=WebAudioCounter+1
 TopID=id
 return id
end




local function allocID()
if WebAudioCounter>MaxID then return end

 if IsSequential then
 return register(TopID+1)
end

 local left_until_loop=MaxID - TopID



 for i=1,left_until_loop do
 local i2=TopID+i
 if!WebAudios[i2]then
 return register(i2)
end
 end

 for i=0,TopID do
 if!WebAudios[i]then
 return register(i)
end
 end
end

debug.getregistry()["WebAudio"]=WebAudio



function WebAudio:IsValid()
return!self.destroyed
end



function WebAudio:IsDestroyed()
return self.destroyed
end



function WebAudio:OnDestroy(fun)
self.hook_destroy[fun]=true
end



function WebAudio:Destroy(transmit)
if self:IsDestroyed()then return end
 if transmit==nil then transmit=true end

 for callback in pairs(self.hook_destroy)do
 callback(self)
end

 if CLIENT&&self.bass then
 self.bass:Stop()
elseif transmit then
 if self.AddModify then





 self:AddModify(Modify.destroyed)
self:Transmit(true)
end
 end

 local id=self.id
 if WebAudios[id]then

 WebAudioCounter=WebAudioCounter - 1
 IsSequential=false

 WebAudios[id]=nil
 end

 for k in next,self do
 self[k]=nil
 end
 self.destroyed=true

 return true
end





function WebAudio:GetTimeElapsed()
if self:IsDestroyed()then return -1 end
 return self.stopwatch:GetTime()
end



function WebAudio:GetVolume()
return self.volume
end



function WebAudio:GetPos()
return self.pos
end



function WebAudio:GetRadius()
return self.radius
end



function WebAudio:GetLength()
return self.length
end



function WebAudio:GetFileName()
return self.filename
end



function WebAudio:GetState()
if self:IsDestroyed()then return STOPWATCH_STOPPED end
 return self.stopwatch:GetState()
end



function WebAudio:GetLooping()
return self.looping
end



function WebAudio:Get3DEnabled()
return self.mode==WebAudio.MODE_3D
end



function WebAudio:IsParented()
return self.parented
end



local WebAudioStatic={}




function WebAudioStatic.getNULL()
return setmetatable({destroyed=true},WebAudio)
end



function WebAudioStatic.readID()
return net.ReadUInt(ID_LEN)
end



function WebAudioStatic.readStream()
return WebAudios[ net.ReadUInt(ID_LEN)]
end



function WebAudioStatic.writeID(id)
net.WriteUInt(id,ID_LEN)
end



function WebAudioStatic.writeStream(stream)
net.WriteUInt(stream.id,ID_LEN)
end



function WebAudioStatic.readModify()
return net.ReadUInt(MODIFY_LEN)
end



function WebAudioStatic.writeModify(modify)
net.WriteUInt(modify,MODIFY_LEN)
end


function WebAudioStatic.getFromID(id)
return WebAudios[id]
end

function WebAudioStatic.getList()
return WebAudios
end

local next=next





function WebAudioStatic.getIterator()
return next,WebAudios,nil
end




function WebAudioStatic.getCountActive()
return WebAudioCounter
end



local function isWebAudio(v)
if!istable(v)then return end
 return debug.getmetatable(v)==WebAudio
end

WebAudioStatic.instanceOf=isWebAudio



function WebAudioStatic.getStatics()
return WebAudioStatic
end



function WebAudioStatic.disassemble()
for _,stream in WebAudio.getIterator()do
 stream:Destroy(false)
end
end

local function createWebAudio(_,url,owner,bassobj,id)
assert(WebAudio.isWhitelistedURL(url),"'url' argument must be given a whitelisted url string.")



local self=setmetatable({

id=assert(id||allocID(),"Reached maximum amount of concurrent WebAudio streams!"),
url=url,
owner=owner,
mode=WebAudio.MODE_3D,


playing=false,
destroyed=false,

parented=false,
parent=nil,

modified=0,
playback_rate=1,
volume=1,
time=0,

radius=math.min(200,WAMaxRadius:GetInt()),
radius_sqr=math.min(200,WAMaxRadius:GetInt())^2,

pos=nil,
direction=Vector(0,0,0),
looping=false,



needs_info=SERVER,
length=-1,
filename="",
fft={},

hook_destroy={}

},WebAudio)


do
 self.bass=bassobj
 self.parent_pos=Vector(0,0,0)















end

 WebAudios[self.id]=self

 return self
end

setmetatable(WebAudio,{
__index=WebAudioStatic,
__call=createWebAudio
})







function WebAudio.new(url,owner,bassobj,id)
return createWebAudio(WebAudio,url,owner,bassobj,id)
end






local function pattern(str)return{str,true}end
local function simple(str)return{string.PatternSafe(str),false}end
local registers={["pattern"]=pattern,["simple"]=simple}



















local Whitelist={

pattern [[[%w-_]+%.sndcdn%.com/.+]],


pattern [[[%w-_]+%.bcbits%.com/.+]],


pattern [[[%w-_]+%.googlevideo%.com/.+]],


simple [[translate.google.com]],





simple [[i.redditmedia.com]],
simple [[i.redd.it]],
simple [[preview.redd.it]],


simple [[yp.shoutcast.com]],


simple [[dl.dropboxusercontent.com]],
pattern [[%w+%.dl%.dropboxusercontent%.com/(.+)]],
simple [[dropbox.com]],
simple [[dl.dropbox.com]],


simple [[raw.githubusercontent.com]],
simple [[gist.githubusercontent.com]],
simple [[raw.github.com]],
simple [[cloud.githubusercontent.com]],


simple [[steamuserimages-a.akamaihd.net]],
simple [[steamcdn-a.akamaihd.net]],


simple [[gitlab.com]],


simple [[onedrive.live.com/redir]],
simple [[api.onedrive.com]],


simple [[youtubedl.mattjeanes.com]],


simple [[myinstants.com]],


simple [[tts.cyzon.us]],


simple [[liveatc.net]],


simple [[trekcore.com/audio]],


pattern [[broadcastify%.cdnstream1%.com/%d+]],


simple [[docs.google.com/uc]],
simple [[drive.google.com/uc]]
}

local OriginalWhitelist=table.Copy(Whitelist)
local CustomWhitelist=false
local LocalWhitelist={}






















do
 net.Receive("wa_sendcwhitelist",function(len)
if len==0 then
 Whitelist=OriginalWhitelist
 WebAudio.Common.Whitelist=OriginalWhitelist
 else
 Whitelist=net.ReadTable()
WebAudio.Common.Whitelist=Whitelist
 end
 end)
end


local function loadWhitelist(reloading)
if file.Exists("webaudio_whitelist.txt","DATA")then
 CustomWhitelist=true

 local dat=file.Read("webaudio_whitelist.txt","DATA")
local new_list,ind={},0

 for line in dat:gmatch("[^\r\n]+")do
 local type,match=line:match("(%w+)%s+(.*)")
local reg=registers[type]
if reg then
 ind=ind+1
 new_list[ind]=reg(match)
elseif type~=nil then

 warn("Invalid entry type found [\"",type,"\"] in webaudio_whitelist\n")
end
 end

 notify("Whitelist from webaudio_whitelist.txt found and parsed with %d entries!",ind)




do
 LocalWhitelist=new_list
 end
 WebAudio.Common.CustomWhitelist=true
 return true
 elseif reloading then
 notify("Couldn't find your whitelist file! %s",CLIENT&&"Make sure to run this on the server if you want to reload the server's whitelist!"||"")
return false
 end
 return false
end

local function checkWhitelist(wl,relative)
for _,data in ipairs(wl)do
 local match,is_pattern=data[1],data[2]

local haystack=is_pattern&&relative||(relative:match("(.-)/.*")||relative)
if haystack:find("^".. match ..(is_pattern&&""||"$"))then
 return true
 end
 end

 return false
end

local function isWhitelistedURL(url)
if!isstring(url)then return false end
 url=url:Trim()

local isWhitelisted=hook.Run("WA_IsWhitelistedURL",url)
if isWhitelisted~=nil then return isWhitelisted end

 local relative=url:match("^https?://www%.(.*)")||url:match("^https?://(.*)")
if!relative then return false end

 if CLIENT&&CustomWhitelist then
 return checkWhitelist(LocalWhitelist,relative)
end

 return checkWhitelist(Whitelist,relative)
end

concommand.Add("wa_reload_whitelist",function()
if!loadWhitelist()then
 Whitelist=OriginalWhitelist
 CustomWhitelist=false
 WebAudio.Common.CustomWhitelist=false
 WebAudio.sendCustomWhitelist()
end
end,nil,"Reload the whitelist",0)

concommand.Add("wa_list",function()
local stream_list,n={},0
 for id,stream in WebAudio.getIterator()do
 local owner=stream.owner
 if IsValid(owner)&&owner:IsPlayer()then
 n=n+1

 stream_list[n]=string.format("[%d] %s(%s): '%s'",stream.id,owner:GetName(),owner:SteamID64()||"multirun",stream.url)
end
 end
 MsgC(White,"---------> WebAudio List <---------\n")
if n==0 then
 MsgC(White,"None!\n")
else
 MsgC(White,table.concat(stream_list,'\n'),"\n")
end
end,nil,"List all currently playing WebAudio streams",0)

concommand.Add("wa_help",function()
MsgC(White,"You can get help & report issues on the Github: ",Color_Notify,"https://github.com/Vurv78/WebAudio",White,"\n")
end,nil,"Get help & report issues on the Github",0)

do
 local Color_Aqua=Color(60,240,220,255)

local function DrawOwners()
for id,stream in WebAudio.getIterator()do
 local owner=stream.owner
 if owner&&owner:IsValid()&&stream.pos then
 local pos=stream.pos:ToScreen()

local txt=string.format("[%u] %s (%s)",id,owner:GetName(),owner:SteamID64()||"multirun")
draw.DrawText(txt,"DermaDefault",pos.x,pos.y,Color_Aqua,TEXT_ALIGN_CENTER)
end
 end
 end

 local Display=false
 concommand.Add("wa_display",function()
Display=!Display

 if Display then
 hook.Add("HUDPaint","wa_draw_owners",DrawOwners)
else
 hook.Remove("HUDPaint","wa_draw_owners")
end
 end,nil,"Draw owners of the currently playing WebAudio streams",0)
end

WebAudioStatic.isWhitelistedURL=isWhitelistedURL

WebAudio.Common={

WebAudio=WebAudio,


warn=warn,
notify=notify,

Modify=Modify,
hasModifyFlag=hasModifyFlag,
toBinary=toBinary,
getFlags=getFlags,




WAAdminOnly=WAAdminOnly,
WAMaxStreamsPerUser=WAMaxStreamsPerUser,
WASCCompat=WASCCompat,


WAEnabled=WAEnabled,
WAMaxVolume=WAMaxVolume,
WAMaxRadius=WAMaxRadius,
WAFFTEnabled=WAFFTEnabled,


WAVerbosity=WAVerbosity,


loadWhitelist=loadWhitelist,
CustomWhitelist=CustomWhitelist,
Whitelist=Whitelist,
OriginalWhitelist=OriginalWhitelist
}

loadWhitelist()

AddCSLuaFile("webaudio/receiver.lua")

do
 include("webaudio/receiver.lua")


end

return WebAudio.Common
