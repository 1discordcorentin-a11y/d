-- oink.industries
-- lua source: lua/entities/base_g-wave_radio.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"

ENT.WantsTranslucency=true
ENT.IsGWAVERadio=true

ENT.Queue={}
ENT.QueueCooldown=0.1
ENT._AudioChannel=nil
ENT.Radius=1500
ENT.PlaybackRate=1
ENT._CurrentBassVolume=0
ENT.Time=0
ENT.BarHeights={}
ENT.AverageVol=0
ENT.MaxQueueSize=32

local function extractHost(url)
if!isstring(url)then return nil end

 local scheme,rest=string.match(url,"^(%a[%w+%.%-]*)://(.+)$")
if!scheme then return nil end

 scheme=string.lower(scheme)
if scheme~="http"&&scheme~="https"then return nil end

 rest=string.match(rest,"^[^/?#]*@(.+)$")||rest

 local host=string.match(rest,"^[^/:?#]+")
if!host then return nil end

 host=string.gsub(host,"%.+$","")

return string.lower(host)
end

local function hostMatchesDomain(host,domain)
domain=string.lower(domain)
if string.sub(domain,1,1)=="."then
 return string.sub(host,-#domain)==domain
 end
 return host==domain||string.sub(host,-(#domain+1))==".".. domain
end

local function checkWhitelist(url)
if!GWAVE.Whitelist then return true end

 local host=extractHost(url)
if!host then return false end

 for _,domain in ipairs(GWAVE.Whitelist)do
 if hostMatchesDomain(host,domain)then
 return true
 end
 end
 return false
end

 do
 language.Add("g-wave_radio","G-Wave Radio")
language.Add("sboxlimit_g-wave_radios","You have hit the GWave Radio limit!")
end

function ENT:Initialize()
self:SetModel(self.Model)












































end

function ENT:SetupWiremodPorts(inputs,outputs)
table.insert(inputs,{"Playing","NORMAL","Play/Pause the radio"})
table.insert(inputs,{"Volume","NORMAL","Set the volume of the radio"})
table.insert(inputs,{"URL","STRING","Set the URL of the radio"})
table.insert(inputs,{"Queue","ARRAY","Set the queue of the radio"})

table.insert(outputs,{"Playing","NORMAL","Is the radio playing?"})
table.insert(outputs,{"Volume","NORMAL","The volume of the radio"})
table.insert(outputs,{"URL","STRING","The URL of the radio"})
table.insert(outputs,{"Queue","ARRAY","The queue of the radio"})
end

function ENT:TriggerInput(inputName,value)
if inputName=="Playing"then
 self:SetPlaying(value~=0)
elseif inputName=="Volume"then
 self:SetRadioVolume(value)
elseif inputName=="URL"then
 if self.QueueCooldown>0 then return end
 self.QueueCooldown=0.1

 if!isstring(value)||!checkWhitelist(value)then return end
 self:SetURL(value)
elseif inputName=="Queue"then
 if self.QueueCooldown>0 then return end
 self.QueueCooldown=0.1
 self.Queue={}
local n=0
 for i=1,math.min(#value,self.MaxQueueSize)do
 local v=value[i]
if isstring(v)&&checkWhitelist(v)then
 n=n+1
 self.Queue[n]={url=v,duration=0}
end
 end
 net.Start("gwave_syncqueue")
net.WriteEntity(self)
self:WriteQueue()
net.Broadcast()
end
end

function ENT:SetupDataTables()
self:NetworkVar("String","RadioCreator")
self:NetworkVar("String","URL")
self:NetworkVar("Float","Duration")
self:NetworkVar("Bool","Playing")
self:NetworkVar("String","State")
self:NetworkVar("Float","RadioVolume")
self:NetworkVar("Bool","Looping")

self:NetworkVar("Float","PlayStartTime")
self:NetworkVar("Float","PlayStartOffset")
self:NetworkVar("Float","Radius")

do
 self:NetworkVarNotify("URL",function(_,_,old,new)
if!IsValid(self)then return end
 timer.Simple(0,function()
if!IsValid(self)then return end
 local url=string.gsub(new,"%|.*$","")
if url==""then
 self:StopAudio()
return
 end

 self:StopAudio()
if self:GetPlaying()then
 self:LoadUrl(url)
end
 end)
end)

self:NetworkVarNotify("Playing",function()
if!IsValid(self)then return end
 timer.Simple(0,function()
if!IsValid(self)then return end

 if!self:GetPlaying()then
 if IsValid(self._AudioChannel)then
 self._AudioChannel:Pause()
end
 return
 end

 local url=self:GetURL()
url=string.gsub(url,"%|.*$","")
if url&&url~=""then
 self:LoadUrl(url)
end
 end)
end)
end
end

















































































































































































































































 do
 function ENT:Mute(muted)
self.Muted=muted

 if IsValid(self._AudioChannel)then
 self._AudioChannel:SetVolume(muted&&0||1)
end

 if!muted then
 self:ManipulateBoneScale(0,Vector(1,1,1))
end
 end

 function ENT:GetAudioChannel()
return IsValid(self._AudioChannel)&&self._AudioChannel||nil
 end

 function ENT:StopAudio()
self._AudioChannel_URL=nil
 if IsValid(self._AudioChannel)then
 self._AudioChannel:Stop()
self._AudioChannel=nil
 GWAVE.ActiveChannels[self:EntIndex()]=nil
 end
 end

 function ENT:GetCurrentPlayingURL()
if IsValid(self._AudioChannel)then
 return self._AudioChannel_URL
 end
 return nil
 end

 function ENT:GetElapsedTime()
local startTime=self:GetPlayStartTime()
local offset=self:GetPlayStartOffset()
local elapsed
 if startTime>0 then
 elapsed=(CurTime()- startTime)+offset
 else
 elapsed=offset
 end
 elapsed=math.max(0,elapsed)
return elapsed
 end

 ENT._IsLoading=false

 do
 local function playStation(radio,url,filepath)
if!IsValid(radio)then return end
 if IsValid(radio._AudioChannel)then
 radio._AudioChannel:Stop()
radio._AudioChannel=nil
 end
 sound.PlayFile("data/".. filepath,"noplay 3d noblock",function(station)
if!IsValid(radio)then return end
 radio._IsLoading=false
 if!IsValid(station)then
 radio:StopAudio()

return
 end

 if!IsValid(radio)then
 station:Stop()

return
 end

 radio._AudioChannel=station
 radio._AudioChannel_URL=url


 GWAVE.ActiveChannels[radio:EntIndex()]={ent=radio,station=station}

station:SetPos(radio:GetPos())
station:Set3DFadeDistance(1000,1000)


station:SetVolume(0)

if radio:GetElapsedTime()>0 then
 timer.Create("gwave_bufferload_".. radio:EntIndex(),0,0,function()
if!IsValid(radio)||!IsValid(station)then
 timer.Remove("gwave_bufferload_".. radio:EntIndex())

return
 end

 local elapsed=radio:GetElapsedTime()
if station:GetBufferedTime()>=elapsed then
 station:SetTime(elapsed)
station:Play()


timer.Simple(0.1,function()
if radio.Muted then return end
 if IsValid(station)then station:SetVolume(1)end
 end)

timer.Remove("gwave_bufferload_".. radio:EntIndex())
end
 end)
else
 station:Play()

if!radio.Muted then
 station:SetVolume(1)
end
 end
 end)
end

 function ENT:LoadUrl(url)
if self:GetCurrentPlayingURL()==url then return end
 if self._IsLoading then return end

 local filepath="g-wave_cache/".. util.SHA256(url).. ".dat"
self._IsLoading=true

 if file.Exists(filepath,"DATA")then
 playStation(self,url,filepath)

return
 end

 http.Fetch(url,function(body)
file.CreateDir("g-wave_cache")
file.Write(filepath,body)

if IsValid(self)then
 playStation(self,url,filepath)
end
 end)
end
 end

 net.Receive("gwave_operation",function()
local opcode=net.ReadUInt(GWAVE.OPCODECOUNT)
local radio=net.ReadEntity()
if!IsValid(radio)then return end
 if!radio.IsGWAVERadio then return end

 if opcode==GWAVE.OPCODES.TIME then
 local time=net.ReadFloat()
if IsValid(radio._AudioChannel)then
 radio._AudioChannel:SetTime(time)
if radio:GetPlaying()&&radio._AudioChannel:GetState()==GMOD_CHANNEL_STOPPED then
 radio._AudioChannel:Play()
end
 else
 local url=radio:GetURL()
url=string.gsub(url,"%|.*$","")
if url&&url~=""then
 radio:LoadUrl(url)
end
 end
 end
 end)

function ENT:OnRemove()
self:StopAudio()
end

 function ENT:Think()
local audioValid=IsValid(self._AudioChannel)
local isPlaying=self:GetPlaying()

if audioValid then
 local audioState=self._AudioChannel:GetState()
if isPlaying&&audioState==GMOD_CHANNEL_PAUSED then
 self._AudioChannel:Play()
elseif!isPlaying&&audioState==GMOD_CHANNEL_PLAYING then
 self._AudioChannel:Pause()
end
 end

 if!self.Muted&&audioValid&&isPlaying then
 self._AudioChannel:SetPos(self:GetPos())
local eyeOffset=self:GetPos()- EyePos()
local eyeDist2=eyeOffset:LengthSqr()
local radius=self:GetRadius()||1500

 if eyeDist2>radius^2 then
 self._AudioChannel:SetVolume(0)
else
 local radioVol=self:GetRadioVolume()||1
 local realVolume=1/(1+eyeDist2)
realVolume=realVolume*radius^1.38
 realVolume=math.min(realVolume*radioVol,radioVol)

local dot=eyeOffset:GetNormalized():Dot(EyeAngles():Forward())
realVolume=realVolume*math.max(0.5,math.min(dot,0)+1)
realVolume=realVolume*GWAVE.VolumeMultiplier:GetFloat()

self._AudioChannel:SetVolume(realVolume*4)
end

 self._AudioChannel:SetPlaybackRate(self.PlaybackRate)
elseif self:GetManipulateBoneScale(0)~=Vector(1,1,1)then
 self:ManipulateBoneScale(0,Vector(1,1,1))
end


 if audioValid&&self:GetPlaying()&&self._AudioChannel:GetState()==GMOD_CHANNEL_STOPPED&&self._AudioChannel:GetTime()<self._AudioChannel:GetLength()*0.90 then
 self._AudioChannel:Play()
end

 self:SetNextClientThink(CurTime())
return true
 end

 local defaultScale=Vector(1,1,1)
local radioOverlayConvar=GetConVar("g-wave_radio_overlay")

function ENT:DrawTranslucent(flags)
self:DrawModel(flags)

if WireLib then
 Wire_Render(self)
end

 local pos=self:GetPos()
local eyePos=EyePos()
if pos:DistToSqr(eyePos)>512^2 then return end

 local ch=self._AudioChannel
 local playing=self:GetPlaying()


if IsValid(ch)&&playing then
 local fft={}
self._AudioChannel:FFT(fft,FFT_1024)

local maxVal=0
 local samples=#fft

 for i=1,samples do
 if!fft[i]then continue end
 maxVal=math.max(maxVal,fft[i])
end

 local lerpFactor=1 - math.pow(1 - 0.1,FrameTime()*66.666)
self._CurrentBassVolume=self._CurrentBassVolume+(maxVal - self._CurrentBassVolume)*lerpFactor

 local squish=self._CurrentBassVolume*0.5
 squish=math.min(squish,0.5)

self:ManipulateBoneScale(0,Vector(1+squish,1 - squish,1+squish))
elseif self:GetManipulateBoneScale(0)~=defaultScale then
 self:ManipulateBoneScale(0,defaultScale)
end


 if!radioOverlayConvar:GetBool()then return end

 local url=self:GetURL()||""
url=string.gsub(url,"%|.*$","")

local text=url
 if text~=""then
 local pathExt=string.match(text,"([^/]+)$")
if pathExt then
 local name=string.match(pathExt,"^(.+)%.[^.]+$")
text=name||pathExt
 end

 text=string.Replace(text,"_"," ")
text=string.Trim(text)
text=string.gsub(text,"%%20"," ")
text=string.sub(text,1,64)
end

 local state=self:GetState()||"stopped"

if state=="stopped"||text==""then
 text=self.PrintName||"G-Wave Radio"
elseif!playing then
 text="[Paused] ".. text
 end

 local prog=0
 local dur=self:GetDuration()
if IsValid(ch)then
 if dur&&dur>0 then
 prog=math.Clamp(ch:GetTime()/ dur,0,1)
end
 end

 local zOffset=self:OBBMaxs().z+12
 local drawPos=pos+Vector(0,0,zOffset)

local ang=(eyePos - drawPos):Angle()
ang.p=0
 ang.r=0
 ang:RotateAroundAxis(ang:Up(),90)
ang:RotateAroundAxis(ang:Forward(),90)

cam.Start3D2D(drawPos,ang,0.1)
surface.SetFont("Trebuchet24")
local tw,th=surface.GetTextSize(text)

local paddingX=48
 local paddingY=24
 local barH=6
 local barGap=12

 local w=math.max(tw,250)+paddingX
 local h=th+barGap+barH+paddingY

 local x=-w/ 2
 local y=-h/ 2

 draw.RoundedBox(12,x,y,w,h,Color(14,14,14,240))

if!self.Muted&&ch&&playing then

 local fft={}
ch:FFT(fft,FFT_256)

local barWidth=math.floor(w/#fft/ 2)
local barHeights=self.BarHeights






 for i=1,#fft do
 barHeights[i]=barHeights[i]||0
 end

 local dt=FrameTime()
local iterCount=math.max(1,math.Round(dt*120))
local stepTime=dt/ iterCount
 local relativeStep=stepTime*120

 local decay=math.pow(0.99,relativeStep)
local ripple=1 - math.pow(0.5,relativeStep)

for iter=1,iterCount do
 local unRippledHeights=table.Copy(barHeights)
for i=1,#fft do
 local db=fft[i]^2*10
 db=db^0.5
 barHeights[i]=barHeights[i]*decay
 barHeights[i]=math.max(barHeights[i],db)

if i>1 then

 barHeights[i]=Lerp(ripple,barHeights[i],unRippledHeights[i - 1])
end

 if i<#fft then

 barHeights[i+1]=Lerp(ripple,barHeights[i+1],unRippledHeights[i])
end
 end
 end

 for i=1,#fft do
 local nx=(i - 1+0.5)*barWidth
 surface.SetDrawColor(157,80,187,100+barHeights[i]*155)
surface.DrawRect(nx,y*3+h - math.floor(barHeights[i]*h),barWidth,math.floor(barHeights[i]*h))
surface.DrawRect(-nx,y*3+h - math.floor(barHeights[i]*h),barWidth,math.floor(barHeights[i]*h))
end
 end

 surface.SetTextColor(255,255,255,255)
surface.SetTextPos(x+(w - tw)/ 2,y+paddingY/ 2)
surface.DrawText(text)

local barX=x+paddingX/ 2
 local barY=y+paddingY/ 2+th+barGap
 local barW=w - paddingX
 surface.SetDrawColor(79,26,104)
surface.DrawRect(barX - 1,barY - 1,barW+2,barH+2)

surface.SetDrawColor(43,4,48)
surface.DrawRect(barX,barY,barW,barH)

if prog>0 then
 surface.SetDrawColor(157,80,187,255)
surface.DrawRect(barX,barY,barW*prog,barH)
end
 cam.End3D2D()
end
end
