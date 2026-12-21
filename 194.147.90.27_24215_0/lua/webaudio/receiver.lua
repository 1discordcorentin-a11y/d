-- oink.industries
-- lua source: lua/webaudio/receiver.lua


local Common=WebAudio.Common
local wa_warn,wa_notify=Common.warn,Common.notify

local math_min=math.min


local Enabled,FFTEnabled=Common.WAEnabled,Common.WAFFTEnabled
local MaxVolume,MaxRadius=Common.WAMaxVolume,Common.WAMaxRadius
local Verbosity=Common.WAVerbosity

local AwaitingChanges={}
local updateObject

net.Receive("wa_fft",function(len)
local stream=WebAudio.readStream()
if!stream then return end
 if!FFTEnabled:GetBool()then return end

 local bass=stream.bass
 if!bass then return end
 if bass:GetState()~=GMOD_CHANNEL_PLAYING then return end

 local t={}
local filled=math_min(bass:FFT(t,FFT_256),128)
local samp_len=WebAudio.FFTSAMP_LEN

 net.Start("wa_fft",true)
WebAudio.writeID(stream.id)
for k=2,filled,2 do



 local v=math_min(t[k]*1e4,255)
if v<1 then break end
 net.WriteUInt(v,samp_len)
end
 net.SendToServer()
end)

timer.Create("wa_think",100/ 1000,0,function()
local LocalPlayer=LocalPlayer()
if!IsValid(LocalPlayer)then return end

 local player_pos=LocalPlayer:GetPos()
for id,stream in pairs(WebAudio.getList())do
 local bass=stream.bass

 if bass then

 local parent,parent_pos=stream.parent,stream.parent_pos
 if IsValid(parent)then
 if parent_pos then

 local position=parent:LocalToWorld(parent_pos)
if stream.pos~=position then
 bass:SetPos(position)
stream.pos=position
 end
 else

 local position=parent:GetPos()+parent:GetVelocity()*0.05
 if stream.pos~=position then
 bass:SetPos(position)
stream.pos=position
 end
 end
 end


 if stream.pos then
 local dist_to_stream=player_pos:DistToSqr(stream.pos)


if dist_to_stream>stream.radius_sqr then

 bass:SetVolume(0)
elseif stream.mode==WebAudio.MODE_2D then
 bass:SetVolume(stream.volume)
elseif dist_to_stream>stream.radius_sqr*0.5 then

 bass:SetVolume(stream.volume -(dist_to_stream/ stream.radius_sqr)*stream.volume*1.5+stream.volume/ 2)
else

 bass:SetVolume(stream.volume -(dist_to_stream/ stream.radius_sqr)*stream.volume/ 2)
end
 end
 end
 end
end)




local function checkStreamContents(url,onSuccess,onError)
if hook.Run("WA_ShouldCheckStreamContent",url)==false then
 return onSuccess()
end

 http.Fetch(url,function(body,_,_)
if body:find("#EXTM3U",1,true)then
 return onError("Cannot create stream with unwhitelisted file format (m3u)")
end

 if body:find("[playlist]",1,true)then
 return onError("Cannot create stream with unwhitelisted file format (pls)")
end

 onSuccess()
end,function(err)
onError("HTTP error:".. err)
end)
end

net.Receive("wa_create",function(len)
local id,url,owner=WebAudio.readID(),net.ReadString(),net.ReadEntity()
local verbosity=Verbosity:GetInt()

if!IsValid(owner)then return end

 local warn,notify
 if verbosity>=2 then

 warn=wa_warn
 notify=wa_notify
 elseif verbosity>=1 then

 warn=wa_warn
 function notify(...)end
 else
 function warn(...)end
 function notify(...)end
 end

 if!Enabled:GetBool()then

 return notify(
"%s(%s) attempted to create a WebAudio object with url [%q], but you have WebAudio disabled!",
owner:Nick(),
owner:SteamID64()||"multirun",
url
)
end

 if!WebAudio.isWhitelistedURL(url)then
 return warn("User %s(%s) tried to create unwhitelisted WebAudio object with url [%q]",owner:Nick(),owner:SteamID64()||"multirun",url)
end

 local is_stream_owner=owner==LocalPlayer()



local function streamFailed()end

 if is_stream_owner then
 function streamFailed()
net.Start("wa_info",true)
WebAudio.writeID(id)
net.WriteBool(true)
net.SendToServer()
end
 end

 notify("User %s(%s) created WebAudio object with url [%q]",owner:Nick(),owner:SteamID64()||"multirun",url)

checkStreamContents(url,function()
sound.PlayURL(url,"3d noblock noplay",function(bass,errid,errname)
if errid then
 streamFailed()
return warn("Error when creating WebAudio receiver with id %d, Error [%s]",id,errname)
end

 if!bass:IsValid()then
 streamFailed()
return warn("WebAudio object with id [%d]'s IGModAudioChannel object was null!",id)
end

 local self=WebAudio.getFromID(id)
if!(self&&self:IsValid())then
 bass:Stop()
bass=nil
 streamFailed()

if is_stream_owner then


 warn("Invalid WebAudio with id [".. id .. "], did you destroy it before it even loaded?")
end
 return
 end

 if bass:IsBlockStreamed()then
 streamFailed()
bass:Stop()
bass=nil
 return warn("URL [%s] was incompatible for WebAudio; It is block-streamed!",url)
end

 self.bass=bass
 self.length=bass:GetLength()
self.filename=bass:GetFileName()

local changes_awaiting=AwaitingChanges[id]
if changes_awaiting then
 updateObject(id,changes_awaiting,true,false)
AwaitingChanges[id]=nil
 end

 if owner==LocalPlayer()then
 if!self:IsValid()then

 return
 end

 net.Start("wa_info",true)
WebAudio.writeID(id)
net.WriteBool(false)
local continuous=self.length<0
 net.WriteBool(continuous)
if!continuous then
 net.WriteUInt(self.length,16)
end
 net.WriteString(self.filename)
net.SendToServer()
end
 end)
end,function(err)
streamFailed()
return warn("Error when creating WebAudio object with id: %s, User %s(%s), Error: %s",id,owner:Nick(),owner:SteamID64()||"multirun",err)
end)

WebAudio.new(url,owner,nil,id)
end)

local Modify=Common.Modify
local hasModifyFlag=Common.hasModifyFlag






function updateObject(id,modify_enum,handle_bass,inside_net)

local self=WebAudio.getFromID(id)
local bass=self.bass


 if hasModifyFlag(modify_enum,Modify.destroyed)then

 if handle_bass then
 self:Destroy(false)
self=nil
 end
 return
 end


 if hasModifyFlag(modify_enum,Modify.volume)then
 if inside_net then self.volume=math_min(net.ReadFloat(),MaxVolume:GetInt()/ 100)end
 if handle_bass then
 bass:SetVolume(self.volume)
end
 end


 if hasModifyFlag(modify_enum,Modify.time)then
 if inside_net then self.time=net.ReadUInt(16)end
 if handle_bass then
 bass:SetTime(self.time)
end
 end


 if hasModifyFlag(modify_enum,Modify.pos)then
 if inside_net then self.pos=net.ReadVector()end
 if handle_bass then
 bass:SetPos(self.pos,nil)
end
 end


 if hasModifyFlag(modify_enum,Modify.direction)then
 if inside_net then self.direction=net.ReadVector()end
 if handle_bass then
 bass:SetPos(self.pos,self.direction)
end
 end


 if hasModifyFlag(modify_enum,Modify.playback_rate)then
 if inside_net then self.playback_rate=net.ReadFloat()end
 if handle_bass then
 bass:SetPlaybackRate(self.playback_rate)
end
 end


 if hasModifyFlag(modify_enum,Modify.radius)then
 if inside_net then
 self.radius=math_min(net.ReadUInt(16),MaxRadius:GetInt())
self.radius_sqr=self.radius*self.radius
 end

 if handle_bass&&self.pos then
 local dist_to_stream=LocalPlayer():GetPos():Distance(self.pos)
bass:SetVolume(self.volume*(1 - math_min(dist_to_stream/ self.radius,1)))
end
 end

 if hasModifyFlag(modify_enum,Modify.looping)then
 if inside_net then self.looping=net.ReadBool()end
 if handle_bass then
 bass:EnableLooping(self.looping)
end
 end

 if hasModifyFlag(modify_enum,Modify.mode)then
 if inside_net then self.mode=net.ReadBit()end
 if handle_bass then
 bass:Set3DEnabled(self.mode==WebAudio.MODE_3D)
end
 end


 if hasModifyFlag(modify_enum,Modify.parented)then
 if inside_net then
 self.parented=net.ReadBool()
if self.parented then
 local ent=net.ReadEntity()
if!IsValid(ent)then

 return
 end

 self.parent=ent
 if self.pos~=nil then

 self.parent_pos=ent:WorldToLocal(self.pos)
else

 self.parent_pos=nil
 end
 else
 self.parent=nil
 end
 end

 if handle_bass&&self.parented then

 local parent=self.parent
 if IsValid(parent)then
 local parent_pos=self.parent_pos
 local position=parent_pos&&parent:LocalToWorld(parent_pos)||parent:GetPos()
bass:SetPos(position,nil)
self.pos=position
 end
 end
 end


 if hasModifyFlag(modify_enum,Modify.playing)then
 if inside_net then self.playing=net.ReadBool()end

 if handle_bass then
 if self.playing then

 bass:Play()
else
 bass:Pause()
end
 end
 end
end

net.Receive("wa_change",function(len)
local id,modify_enum=WebAudio.readID(),WebAudio.readModify()
local obj=WebAudio.getFromID(id)

if AwaitingChanges[id]==modify_enum then return end
 if!obj then return end

 if obj.bass then

 updateObject(id,modify_enum,true,true)
else

 AwaitingChanges[id]=modify_enum
 updateObject(id,modify_enum,false,true)
end
end)



local function stopStreams(write_ids)
for id,stream in WebAudio.getIterator()do
 if stream then
 stream:Destroy()
if write_ids then

 WebAudio.writeID(id)
end
 end
 end
end

concommand.Add("wa_purge",function()
local stream_count=WebAudio.getCountActive()
if stream_count==0 then return end

 net.Start("wa_ignore",true)
net.WriteUInt(stream_count,8)
stopStreams(true)
net.SendToServer()
end,nil,"Purges all of the currently playing WebAudio streams",0)

cvars.RemoveChangeCallback("wa_enable","wa_enable")


cvars.AddChangeCallback("wa_enable",function(convar,old,new)
local enabled=new~="0"
if!enabled then
 stopStreams(false)
end
 net.Start("wa_enable",true)
net.WriteBool(enabled)
net.SendToServer()
end,"wa_enable")
