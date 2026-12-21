-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/sound.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege


registerprivilege("sound.create","Sound","Allows the user to create sounds",{client={}})
registerprivilege("sound.emitSound","Sound","Allows the user to emit detached sounds",{client={}})

local plyCount=SF.LimitObject("sounds","sounds",20,"The number of sounds allowed to be playing via Starfall client at once")
local plySoundBurst=SF.BurstObject("sounds","sounds",10,5,"The rate at which the burst regenerates per second.","The number of sounds allowed to be made in a short interval of time via Starfall scripts for a single instance ( burst )")

SF.ResourceCounters.Sounds={icon="icon16/sound.png",count=function(ply)return plyCount:get(ply)end}

local soundsByEntity=SF.EntityTable("soundsByEntity",function(e,t)
for snd,_ in pairs(t)do
 snd:Stop()
end
end,true)





SF.RegisterLibrary("sound")





SF.RegisterType("Sound",true,false)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local sound_library=instance.Libraries.sound
local sound_methods,sound_meta,wrap,unwrap=instance.Types.Sound.Methods,instance.Types.Sound,instance.Types.Sound.Wrap,instance.Types.Sound.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap

local sounds={}
local function registerSound(ent,sound)
local sndsByEnt=soundsByEntity[ent]
if!sndsByEnt then sndsByEnt={}soundsByEntity[ent]=sndsByEnt end
 sndsByEnt[sound]=true
 sounds[sound]=ent
end

local function destroySound(sound)
sound:Stop()
local ent=sounds[sound]
if ent then
 sounds[sound]=nil
 plyCount:free(instance.player,1)
if soundsByEntity[ent]then
 soundsByEntity[ent][sound]=nil
 end
 end
end

instance:AddHook("deinitialize",function()
for s in pairs(sounds)do
 destroySound(s)
end
end)






function sound_library.create(ent,path,nofilter)
checkluatype(path,TYPE_STRING)
if nofilter~=nil then checkluatype(nofilter,TYPE_BOOL)end
 SF.CheckSound(instance.player,path)

checkpermission(instance,{ent,path},"sound.create")

local e=eunwrap(ent)

plySoundBurst:use(instance.player,1)
plyCount:use(instance.player,1)

local filter





 local sound=CreateSound(e,path,filter)
registerSound(e,sound)
return wrap(sound)
end




function sound_library.canCreate()
return plyCount:check(instance.player)>0&&plySoundBurst:check(instance.player)>=1
end



function sound_library.soundsLeft()
return math.min(plyCount:check(instance.player),plySoundBurst:check(instance.player))
end




function sound_library.duration(path)
checkluatype(path,TYPE_STRING)
return SoundDuration(path)
end




function sound_library.exists(path)
checkluatype(path,TYPE_STRING)
return istable(sound.GetProperties(path))||file.Exists("sound/".. path,"GAME")
end




function sound_methods:play()
unwrap(self):Play()
end



function sound_methods:stop(fade)
if fade~=nil then
 checkluatype(fade,TYPE_NUMBER)
unwrap(self):FadeOut(math.max(fade,0))
else
 unwrap(self):Stop()
end
end


function sound_methods:destroy()
local snd=unwrap(self)
destroySound(snd)
sound_meta.sf2sensitive[self]=nil
 sound_meta.sensitive2sf[snd]=nil
end




function sound_methods:setVolume(vol,fade)
checkluatype(vol,TYPE_NUMBER)

if fade~=nil then
 checkluatype(fade,TYPE_NUMBER)
fade=math.abs(fade,0)
else
 fade=0
 end

 vol=math.Clamp(vol,0,1)
unwrap(self):ChangeVolume(vol,fade)
end




function sound_methods:setPitch(pitch,fade)
checkluatype(pitch,TYPE_NUMBER)

if fade~=nil then
 checkluatype(fade,TYPE_NUMBER)
fade=math.max(fade,0)
else
 fade=0
 end

 pitch=math.Clamp(pitch,0,255)
unwrap(self):ChangePitch(pitch,fade)
end



function sound_methods:isPlaying()
return unwrap(self):IsPlaying()
end



function sound_methods:setSoundLevel(level)
checkluatype(level,TYPE_NUMBER)
unwrap(self):SetSoundLevel(math.Clamp(level,0,511))
end



function sound_methods:getSoundLevel()
return unwrap(self):GetSoundLevel()
end



function sound_methods:setDSP(dsp)
checkluatype(dsp,TYPE_NUMBER)
unwrap(self):SetDSP(math.Clamp(dsp,0,133))
end



function sound_methods:getDSP()
return unwrap(self):GetDSP()
end

end
