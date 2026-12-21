-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/bass.lua
local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege
local math_sqrt=math.sqrt


registerprivilege("bass.loadFile","Play local sound files with `bass`.","Allows users to create sound channels by file path.",{client={}})
registerprivilege("bass.loadURL","Play remote sound files with `bass`.","Allows users to create sound channels by URL.",{client={},urlwhitelist={}})
registerprivilege("bass.play2D","Play sounds in global game context with `bass`.","Allows users to create sound channels which play in global game context (without `3d` flag).",{client={default=5}})

local plyCount=SF.LimitObject("bass","bass sounds",20,"The number of sounds allowed to be playing via Starfall client at once")
SF.ResourceCounters.Bass={icon="icon16/sound_add.png",count=function(ply)return plyCount:get(ply)end}

local bassSounds={}
local bassSimpleFadeSounds={}


local bassSound={
__index={
calcFade=function(self)
local fadeMult
 local distSqr=self.sound:GetPos():DistToSqr(EyePos())
if distSqr<=self.fadeMin*self.fadeMin then
 fadeMult=1
 elseif distSqr>=self.fadeMax*self.fadeMax then
 fadeMult=0
 else

 fadeMult=((self.fadeMax - math_sqrt(distSqr))/(self.fadeMax - self.fadeMin))^2
 end

 if self.fadeMult~=fadeMult then
 self.fadeMult=fadeMult
 self.sound:SetVolume(self.targetVolume*fadeMult)
end
 end,

setFade=function(self,min,max,useSimpleFading)
if useSimpleFading then
 self.fadeMin=math.Clamp(min,50,1000)
self.fadeMax=math.Clamp(max,min,20000)

if self.simpleFade~=useSimpleFading then
 self.simpleFade=useSimpleFading
 local snd=self.sound
 snd:Set3DFadeDistance(200,200)
self.fadeMult=-1
 self:calcFade()
self:addSoundToSimpleFade()
end
 else
 self.fadeMin=math.Clamp(min,50,1000)
self.fadeMax=math.Clamp(max,5000,200000)

if self.simpleFade~=useSimpleFading then
 self.simpleFade=useSimpleFading
 local snd=self.sound
 snd:Set3DFadeDistance(self.fadeMin,self.fadeMax)
snd:SetVolume(self.targetVolume)
self:removeSoundFromSimpleFade()
end
 end
 end,

addSoundToSimpleFade=function(self)
if next(bassSimpleFadeSounds)==nil then
 hook.Add("Think","SF_Bass_SimpleFade",self.think)
end
 bassSimpleFadeSounds[self.sound]=self
 end,

removeSoundFromSimpleFade=function(self)
bassSimpleFadeSounds[self.sound]=nil
 if next(bassSimpleFadeSounds)==nil then
 hook.Remove("Think","SF_Bass_SimpleFade")
end
 end,

think=function()
for snd,sndData in pairs(bassSimpleFadeSounds)do
 if snd:IsValid()then
 if snd:GetState()==GMOD_CHANNEL_PLAYING then
 sndData:calcFade()
end
 else
 sndData:removeSoundFromSimpleFade()
end
 end
 end,
},

__call=function(p,sound,flags,is3D)
local newsound=setmetatable({
sound=sound,
flags=flags,
is3D=is3D,
simpleFade=false,
targetVolume=1,
fadeMult=1,
fadeMin=200,
fadeMax=5000,
},p)

if is3D then
 newsound:setFade(200,5000,true)
end

 return newsound
 end,
}
setmetatable(bassSound,bassSound)

local function deleteSound(ply,snd)
if snd:IsValid()then snd:Stop()end

 local sndData=bassSounds[snd]
if sndData then
 bassSounds[snd]=nil
 plyCount:free(ply,1)
end
end






SF.RegisterLibrary("bass")





SF.RegisterType("Bass",true,false)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local bass_library=instance.Libraries.bass
local bass_methods,bass_meta,wrap,unwrap=instance.Types.Bass.Methods,instance.Types.Bass,instance.Types.Bass.Wrap,instance.Types.Bass.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local instanceSounds={}

local vunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
end)
instance:AddHook("deinitialize",function()
for snd in pairs(instanceSounds)do
 deleteSound(instance.player,snd)
end
end)

local function getsnd(self)
local snd=unwrap(self)
if snd:IsValid()then
 return snd
 else
 SF.Throw("Sound is not valid.",3)
end
end

local function not3D(flags)
for flag in string.gmatch(string.lower(flags),"%S+")do if flag=="3d"then return false end end
 return true
end

local function loadSound(path,flags,callback,loadFunc)
local is2D=not3D(flags)

if is2D then
 checkpermission(instance,nil,"bass.play2D")
end

 plyCount:use(instance.player,1)

loadFunc(path,flags,function(snd,er,name)
if er then
 instance:runFunction(callback,nil,er,name)
plyCount:free(instance.player,1)
else
 if instance.error then
 snd:Stop()
plyCount:free(instance.player,1)
else
 instanceSounds[snd]=true
 bassSounds[snd]=bassSound(snd,flags,!is2D)
instance:runFunction(callback,wrap(snd),0,"")
end
 end
 end)
end







function bass_library.loadFile(path,flags,callback)
checkpermission(instance,nil,"bass.loadFile")

checkluatype(path,TYPE_STRING)
checkluatype(flags,TYPE_STRING)
checkluatype(callback,TYPE_FUNCTION)

if#path>260 then SF.Throw("Sound path too long!")end
 if string.match(path,"[\"?]")then SF.Throw("Sound path contains invalid characters!")end

 loadSound(path,flags,callback,sound.PlayFile)
end






function bass_library.loadURL(path,flags,callback)
checkpermission(instance,path,"bass.loadURL")

checkluatype(path,TYPE_STRING)
checkluatype(flags,TYPE_STRING)
checkluatype(callback,TYPE_FUNCTION)

if#path>2000 then SF.Throw("URL is too long!",2)end

 loadSound(path,flags,callback,sound.PlayURL)
SF.HTTPNotify(instance.player,path)
end



function bass_library.soundsLeft()
return plyCount:check(instance.player)
end




function bass_methods:play()
getsnd(self):Play()
end


function bass_methods:stop()
local snd=getsnd(self)
deleteSound(instance.player,snd)
instanceSounds[snd]=nil
end


function bass_methods:pause()
getsnd(self):Pause()
end



function bass_methods:setVolume(vol)
checkluatype(vol,TYPE_NUMBER)

local snd=getsnd(self)
local sndData=bassSounds[snd]

vol=math.Clamp(vol,0,10)
sndData.targetVolume=vol

 if sndData.simpleFade then
 snd:SetVolume(vol*sndData.fadeMult)
else
 snd:SetVolume(vol)
end
end




function bass_methods:getVolume()
return bassSounds[getsnd(self)].targetVolume
end







function bass_methods:getFadeMultiplier()
return bassSounds[getsnd(self)].fadeMult
end



function bass_methods:setPitch(pitch)
checkluatype(pitch,TYPE_NUMBER)
getsnd(self):SetPlaybackRate(math.Clamp(pitch,0,100))
end



function bass_methods:getPitch()
return getsnd(self):GetPlaybackRate()
end



function bass_methods:setPos(pos)
getsnd(self):SetPos(vunwrap1(pos))
end



function bass_methods:getPos()
return vwrap(getsnd(self):GetPos())
end








function bass_methods:setFade(min,max,useSimpleFading)
checkluatype(min,TYPE_NUMBER)
checkluatype(max,TYPE_NUMBER)
if useSimpleFading~=nil then checkluatype(useSimpleFading,TYPE_BOOL)else useSimpleFading=true end

 local soundData=bassSounds[getsnd(self)]
if!soundData.is3D then SF.Throw("Can't set the fade of 2D sounds",2)end

 soundData:setFade(min,max,useSimpleFading)
end





function bass_methods:getFade()
local sndData=bassSounds[getsnd(self)]

return sndData.fadeMin,sndData.fadeMax,sndData.simpleFade
end



function bass_methods:setLooping(loop)
getsnd(self):EnableLooping(loop)
end



function bass_methods:isLooping()
return getsnd(self):IsLooping()
end



function bass_methods:getLength()
return getsnd(self):GetLength()
end




function bass_methods:setTime(time,dontDecode)
checkluatype(time,TYPE_NUMBER)
getsnd(self):SetTime(time,dontDecode~=false)
end



function bass_methods:getTime()
return getsnd(self):GetTime()
end



function bass_methods:getFileName()
return getsnd(self):GetFileName()
end





function bass_methods:getFFT(n,outArray)
outArray=outArray||{}
getsnd(self):FFT(outArray,n)
return outArray
end



function bass_methods:isBlockStreamed()
local uw=getsnd(self)
if!uw:IsOnline()then SF.Throw("The Bass Object isn't playing an online audio stream!",2)end
 return uw:IsBlockStreamed()
end



function bass_methods:isOnline()
return getsnd(self):IsOnline()
end



function bass_methods:isValid()
return unwrap(self):IsValid()
end




function bass_methods:getLevels()
return getsnd(self):GetLevel()
end



function bass_methods:getPan()
return getsnd(self):GetPan()
end



function bass_methods:setPan(pan)
checkluatype(pan,TYPE_NUMBER)

local uw=getsnd(self)
if uw:Is3D()then SF.Throw("You cannot set the pan of a 3D Bass Object!",2)end
 uw:SetPan(pan)
end




function bass_methods:getBitsPerSample()
return getsnd(self):GetBitsPerSample()
end



function bass_methods:getAverageBitRate()
return getsnd(self):GetAverageBitRate()
end



function bass_methods:getBufferedTime()
local uw=getsnd(self)
if uw:IsOnline()then
 return uw:GetBufferedTime()
else return uw:GetLength()end
end



function bass_methods:getSamplingRate()
return getsnd(self):GetSamplingRate()
end





function bass_methods:getTagsHTTP()
return getsnd(self):GetTagsHTTP()
end





function bass_methods:getTagsID3()
return getsnd(self):GetTagsID3()
end




function bass_methods:getTagsMeta()
return getsnd(self):GetTagsMeta()
end




function bass_methods:getTagsMP4()
return getsnd(self):GetTagsMP4()
end




function bass_methods:getTagsOGG()
return getsnd(self):GetTagsOGG()
end




function bass_methods:getTagsVendor()
return getsnd(self):GetTagsVendor()
end




function bass_methods:getTagsWMA()
return getsnd(self):GetTagsWMA()
end



function bass_methods:getFlags()
return bassSounds[getsnd(self)].flags
end



function bass_methods:is2D()
return!getsnd(self):Is3D()
end



function bass_methods:is3D()
return getsnd(self):Is3D()
end









function bass_methods:get3DEnabled()
return getsnd(self):Get3DEnabled()
end



function bass_methods:getState()
return getsnd(self):GetState()
end




function bass_methods:isStopped()
return getsnd(self):GetState()==GMOD_CHANNEL_STOPPED
end



function bass_methods:isPlaying()
return getsnd(self):GetState()==GMOD_CHANNEL_PLAYING
end



function bass_methods:isPaused()
return getsnd(self):GetState()==GMOD_CHANNEL_PAUSED
end



function bass_methods:isStalled()
return getsnd(self):GetState()==GMOD_CHANNEL_STALLED
end





function bass_methods:set3DCone(innerAngle,outerAngle,outerVolume)
checkluatype(innerAngle,TYPE_NUMBER)
checkluatype(outerAngle,TYPE_NUMBER)
checkluatype(outerVolume,TYPE_NUMBER)

local uw=getsnd(self)
if!uw:Is3D()then SF.Throw("You cannot set the cone of a Bass Object that isn't 3D!",2)end
 uw:Set3DCone(innerAngle,outerAngle,outerVolume)
end





function bass_methods:get3DCone()
return getsnd(self):Get3DCone()
end

end
