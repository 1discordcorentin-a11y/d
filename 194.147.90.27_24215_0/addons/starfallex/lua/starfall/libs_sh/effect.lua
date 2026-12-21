-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/effect.lua

local clamp=math.Clamp
local floor=math.floor
local checkluatype=SF.CheckLuaType
local checknumber=SF.CheckNumber
local checkvector=SF.CheckVector


SF.Permissions.registerPrivilege("effect.create","Effect","Allows the user to create effects",{client={}})

local plyEffectBurst=SF.BurstObject("effects","effects",60,5,"The rate at which effects can be spawned per second.","Number of effects that can be spawned in a short time.")
SF.ResourceCounters.Effects={icon="icon16/bullet_star.png",count=function(ply)return plyEffectBurst.max - plyEffectBurst:check(ply)end}


local EFFECT_BLACKLIST={
dof_node=true,
smoke=true,
}


local function checkNumberRange(min,max)
return function(val)
if val~=val||val<min||val>max then
 error("Value is out of bounds! (min = "..min..", max = "..max..", val = "..val..")")
end
 end
end

local EFFECT_LIMITS={
teslahitboxes={
magnitude=checkNumberRange(0,32),
radius=checkNumberRange(0,512),
scale=checkNumberRange(0,16),
}
}


SF.effect_blacklist=EFFECT_BLACKLIST
SF.effect_limits=EFFECT_LIMITS

local EffectMember={
__index={
setDefault=function(self,eff)
eff[self.setfunc](eff,self.default)
end,

setLimited=function(self,eff,limitfunc,val)
val=self.unwrapfunc(val)
limitfunc(val)
eff[self.setfunc](eff,val)
end,

set=function(self,eff,val)
eff[self.setfunc](eff,self.unwrapfunc(val))
end,
},
__call=function(t,default,setfunc,unwrapfunc)
return setmetatable({
default=default,
setfunc=setfunc,
unwrapfunc=unwrapfunc||function(v)return v end,
},t)
end
}
setmetatable(EffectMember,EffectMember)







SF.RegisterLibrary("effect")


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local effect_library=instance.Libraries.effect
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local vunwrap1,aunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
 aunwrap1=ang_meta.QuickUnwrap1
end)





local EFFECT_MEMBERS={
angles=EffectMember(angle_origin,"SetAngles",function(v)v=aunwrap1(v)checkvector(v)return v end),
attachment=EffectMember(0,"SetAttachment"),
color=EffectMember(0,"SetColor"),
damagetype=EffectMember(0,"SetDamageType"),
entindex=SERVER&&EffectMember(0,"SetEntIndex")||nil,
entity=EffectMember(NULL,"SetEntity",eunwrap),
flags=EffectMember(0,"SetFlags"),
hitbox=EffectMember(0,"SetHitBox"),
magnitude=EffectMember(0,"SetMagnitude"),
materialindex=EffectMember(0,"SetMaterialIndex"),
normal=EffectMember(Vector(1,0,0),"SetNormal",function(v)v=vunwrap1(v)checkvector(v)return v end),
origin=EffectMember(vector_origin,"SetOrigin",function(v)v=vunwrap1(v)checkvector(v)return v end),
radius=EffectMember(0,"SetRadius"),
scale=EffectMember(0,"SetScale"),
start=EffectMember(vector_origin,"SetStart",function(v)v=vunwrap1(v)checkvector(v)return v end),
surfaceprop=EffectMember(0,"SetSurfaceProp"),
}





















function effect_library.create(name,data,nofilter)
checkluatype(name,TYPE_STRING)
checkluatype(data,TYPE_TABLE)
if nofilter~=nil then checkluatype(nofilter,TYPE_BOOL)end
 checkpermission(instance,nil,"effect.create")

name=string.gsub(string.lower(name),"\x00.*","")
if EFFECT_BLACKLIST[name]then
 SF.Throw("Effect (".. name .. ") is blacklisted",2)
end

 if hook.Run("Starfall_CanEffect",name,instance)==false then
 SF.Throw("Effect (".. name .. ") has been blocked from running",2)
end

 local settingMember
 local ok,ret=pcall(function()
local eff=EffectData()
local limit=EFFECT_LIMITS[name]
if limit then
 for k,limitfunc in pairs(limit)do
 settingMember=k
 local member=EFFECT_MEMBERS[k]||error("Invalid data key")
local v=data[k]
if v then
 member:setLimited(eff,limitfunc,v)
else
 member:setDefault(eff)
end
 end
 for k,v in pairs(data)do
 if limit[k]then continue end
 settingMember=k
 local member=EFFECT_MEMBERS[k]||error("Invalid data key")
member:set(eff,v)
end
 else
 for k,v in pairs(data)do
 settingMember=k
 local member=EFFECT_MEMBERS[k]||error("Invalid data key")
member:set(eff,v)
end
 end
 return eff
 end)
if!ok then SF.Throw("Error setting member '"..settingMember.."': "..tostring(ret),2)end

 plyEffectBurst:use(instance.player,1)
util.Effect(name,ret,true,nofilter)
end



function effect_library.effectsLeft()
return plyEffectBurst:check(instance.player)
end



function effect_library.canCreate()
return plyEffectBurst:check(instance.player)>=1
end













function effect_library.beamRingPoint(pos,lifetime,startRad,endRad,width,amplitude,color,speed,flags,framerate,material)
pos=vunwrap1(pos)
checkvector(pos)
checkpermission(instance,nil,"effect.create")

plyEffectBurst:use(instance.player,1)

lifetime=clamp(lifetime,0,25.6)
startRad=clamp(startRad,-4096,4096)
endRad=clamp(endRad,-4096,4096)
width=clamp(width,0,128)
amplitude=clamp(amplitude,0,64)

effects.BeamRingPoint(pos,lifetime,startRad,endRad,width,amplitude,cunwrap(color),{
speed=speed&&clamp(speed,0,255),
flags=flags,
framerate=framerate&&clamp(framerate,0,255),
material=material,
})
end

end
