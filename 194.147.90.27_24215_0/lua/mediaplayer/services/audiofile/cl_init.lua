-- oink.industries
-- lua source: lua/mediaplayer/services/audiofile/cl_init.lua
















include "shared.lua"

DEFINE_BASECLASS("mp_service_base")



SERVICE.StreamOptions={"noplay","noblock"}

local MAX_LOAD_ATTEMPTS=3
local Audio3DCvar=MediaPlayer.Cvars.Audio3D

function SERVICE:Volume(volume)

volume=BaseClass.Volume(self,volume)

if IsValid(self.Channel)then
 local vol=volume>1&&volume/ 100||volume









 self.Channel:SetVolume(math.sqrt(vol))
end

 return volume

end

function SERVICE:Play()

BaseClass.Play(self)

if IsValid(self.Channel)then
 self.Channel:Play()
else
 local settings=table.Copy(self.StreamOptions)

if Audio3DCvar:GetBool()&&IsValid(self.Entity)then
 table.insert(settings,"3d")
end

 settings=table.concat(settings," ")

local function loadAudio(callback)
if!self:IsPlaying()||IsValid(self.Channel)then
 callback(nil)
return
 end
 MediaPlayerUtils.LoadStreamChannel(self.url,settings,callback)
end



 MediaPlayerUtils.Retry(
loadAudio,
function(channel)
self.Channel=channel



 if self:IsPlaying()then
 self:Volume()
self:Sync()

self.Channel:Play()
else
 channel:Stop()
self.Channel=nil
 end

 self:emit("channelReady",channel)
end,
function()
MediaPlayer.ChatError(MediaPlayer.L("mp.error.audio_load_failed",self.url))
end,
MAX_LOAD_ATTEMPTS
)
end

end

function SERVICE:Pause()
BaseClass.Pause(self)

if IsValid(self.Channel)then
 self.Channel:Pause()
end
end

function SERVICE:Stop()
BaseClass.Stop(self)

if IsValid(self.Channel)then
 self.Channel:Stop()
end

 self.Channel=nil
end

function SERVICE:Sync()
if self:IsPlaying()&&IsValid(self.Channel)then
 if self:IsTimed()then
 self:SyncTime()
end

 self:SyncEntityPos()
end
end

function SERVICE:SyncTime()
local state=self.Channel:GetState()

if state~=GMOD_CHANNEL_STALLED then
 local duration=self.Channel:GetLength()
if duration<=0 then return end

 local seekTime=math.max(0,math.min(duration,self:CurrentTime()))
local curTime=self.Channel:GetTime()
local diffTime=math.abs(curTime - seekTime)

if diffTime>5 then
 local ok,err=pcall(self.Channel.SetTime,self.Channel,seekTime)
if!ok&&MediaPlayer.DEBUG then
 print("MediaPlayer: Failed to SetTime on audio channel - ".. tostring(err))
end
 end
 end
end

function SERVICE:SyncEntityPos()
if IsValid(self.Entity)then
 if self.Channel:Is3D()then
 local minDist=MediaPlayer.Cvars.ProximityMin:GetFloat()
local maxDist=MediaPlayer.Cvars.ProximityMax:GetFloat()
self.Channel:Set3DFadeDistance(minDist,maxDist)

self.Channel:SetPos(self.Entity:GetPos())
end
 end
end

function SERVICE:PreRequest(callback)

local function preload(callback)
MediaPlayerUtils.LoadStreamChannel(self.url,"noplay noblock",callback)
end



 MediaPlayerUtils.Retry(
preload,
function(channel)


self:SetMetadataValue("title",channel:GetFileName())
self:SetMetadataValue("duration",channel:GetLength())

channel:Stop()
callback()
end,
function()
callback(MediaPlayer.L("mp.error.audio_stream"))
end,
MAX_LOAD_ATTEMPTS
)

end

function SERVICE:NetWriteRequest()
net.WriteString(self:Title())
net.WriteUInt(math.max(0,self:Duration()),16)
end





local IsValid=IsValid
local math=math
local surface=surface


local math_pow=math.pow
local math_sqrt=math.sqrt
local math_log10=math.log10
local math_Clamp=math.Clamp
local math_ceil=math.ceil
local math_floor=math.floor
local HSVToColor=HSVToColor
local RealTime=RealTime


local SetDrawColor=surface.SetDrawColor
local DrawRect=surface.DrawRect

local VisualizerBgColor=Color(44,62,80,255)
local VisualizerBarColor=Color(52,152,219)
local VisualizerBarAlpha=220

local BANDS=28


local fftBuffer={}


local COLOR_LUT_SIZE=128
local _colorLUT={}
for _i=0,COLOR_LUT_SIZE do
 local col=HSVToColor(120 -(120*_i/ COLOR_LUT_SIZE),1,1)
_colorLUT[_i]={r=col.r,g=col.g,b=col.b}
end


local FFT_INTERVAL=1/ 30


local _bandColor=Color(0,0,0,VisualizerBarAlpha)

local function DrawSpectrumAnalyzer(fft,w,h)

local b0=1
 local x,y

 for x=0,BANDS do
 local sum=0
 local sc=0
 local b1=math_pow(2,x*10.0/(BANDS - 1))

if b1>1023 then b1=1023 end
 if b1<=b0 then b1=b0+1 end
 sc=10+b1 - b0
 while b0<b1 do
 sum=sum+(fft[b0]||0)
b0=b0+1
 end

 y=(math_sqrt(sum/ math_log10(sc))*1.7*h)- 4
 y=math_Clamp(y,0,h)


local lutIdx=math_floor((y/ h)*COLOR_LUT_SIZE+0.5)
if lutIdx>COLOR_LUT_SIZE then lutIdx=COLOR_LUT_SIZE end
 local lut=_colorLUT[lutIdx]
_bandColor.r=lut.r
 _bandColor.g=lut.g
 _bandColor.b=lut.b
 SetDrawColor(_bandColor)

DrawRect(
math_ceil(x*(w/ BANDS)),
math_ceil(h - y - 1),
math_ceil(w/ BANDS)- 2,
y+1
)
end

end

local FFT_2048=FFT_2048
local GMOD_CHANNEL_PLAYING=GMOD_CHANNEL_PLAYING

function SERVICE:Draw(w,h)

SetDrawColor(VisualizerBgColor)
DrawRect(0,0,w,h)

local channel=self.Channel
 if IsValid(channel)&&channel:GetState()==GMOD_CHANNEL_PLAYING then

 local now=RealTime()
if!self._nextFFT||now>=self._nextFFT then
 for i=1,#fftBuffer do fftBuffer[i]=nil end
 channel:FFT(fftBuffer,FFT_2048)
self._nextFFT=now+FFT_INTERVAL
 end


 self.fft=fftBuffer

 DrawSpectrumAnalyzer(fftBuffer,w,h)
end

 self:PostDraw()

end

function SERVICE:PostDraw()

end
