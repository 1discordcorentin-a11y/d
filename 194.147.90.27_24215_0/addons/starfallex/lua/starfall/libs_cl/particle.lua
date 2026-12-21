-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/particle.lua

local checkluatype=SF.CheckLuaType



SF.Permissions.registerPrivilege("particle.create","Particle","Allows the user to create particles",{client={}})

local plyEmitterCount=SF.LimitObject("particleemitters","particle emitters",8,"The number of created particle emitters via Starfall per client at once")
local cv_particle_count=CreateConVar("sf_particles_max","100",{FCVAR_ARCHIVE},"The max number of created particles per emitter at once")

SF.ResourceCounters.ParticleEmitters={icon="icon16/asterisk_yellow.png",count=function(ply)return plyEmitterCount:get(ply)end}





SF.RegisterLibrary("particle")





SF.RegisterType("ParticleEmitter",true,false)





SF.RegisterType("Particle",true,false)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local particle_library=instance.Libraries.particle
local particleem_methods,pewrap,peunwrap=instance.Types.ParticleEmitter.Methods,instance.Types.ParticleEmitter.Wrap,instance.Types.ParticleEmitter.Unwrap
local particle_methods,pwrap,punwrap=instance.Types.Particle.Methods,instance.Types.Particle.Wrap,instance.Types.Particle.Unwrap
local mat_meta,mwrap,munwrap=instance.Types.LockedMaterial,instance.Types.LockedMaterial.Wrap,instance.Types.LockedMaterial.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local vunwrap1,vunwrap2
local aunwrap1
instance:AddHook("initialize",function()
vunwrap1,vunwrap2=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2
 aunwrap1=ang_meta.QuickUnwrap1
end)

local emitters={}

local function destroyEmitter(emitter)
local data=emitters[emitter]
if data then
 emitter:Finish()
emitters[emitter]=nil
 timer.Simple(data.dieTime,function()
plyEmitterCount:free(instance.player,1)
end)
end
end

instance:AddHook("deinitialize",function()
for emitter in pairs(emitters)do
 destroyEmitter(emitter)
end
end)





function particle_library.create(position,use3D)
checkluatype(use3D,TYPE_BOOL)
checkpermission(instance,nil,"particle.create")
plyEmitterCount:use(instance.player,1)
local emitter=ParticleEmitter(vunwrap1(position),use3D)
if emitter then
 emitters[emitter]={dieTime=0}
return pewrap(emitter)
else
 plyEmitterCount:free(instance.player,1)
end
end



function particle_library.particleEmittersLeft()
return plyEmitterCount:check(instance.player)
end












function particleem_methods:add(material,position,startSize,endSize,startLength,endLength,startAlpha,endAlpha,dieTime)
self=peunwrap(self)
local data=emitters[self]
if!data then SF.Throw("Tried to use invalid emitter!",2)end

 if self:GetNumActiveParticles()>cv_particle_count:GetInt()then
 SF.Throw("Exeeded the maximum number of particles for this emitter!",2)
end
 checkluatype(startSize,TYPE_NUMBER)
checkluatype(endSize,TYPE_NUMBER)
checkluatype(startLength,TYPE_NUMBER)
checkluatype(endLength,TYPE_NUMBER)
checkluatype(startAlpha,TYPE_NUMBER)
checkluatype(endAlpha,TYPE_NUMBER)
checkluatype(dieTime,TYPE_NUMBER)
if dieTime<0||dieTime>60 then SF.Throw("Die time must be between 0 and 60",2)end
 data.dieTime=math.max(data.dieTime,dieTime)

local particle=self:Add(munwrap(material),vunwrap1(position))

particle:SetStartSize(startSize)
particle:SetEndSize(endSize)
particle:SetStartLength(startLength)
particle:SetEndLength(endLength)
particle:SetStartAlpha(startAlpha)
particle:SetEndAlpha(endAlpha)
particle:SetDieTime(dieTime)

return pwrap(particle)
end


function particleem_methods:draw()
if!instance.data.render.isRendering then SF.Throw("Not in rendering hook.",2)end
 peunwrap(self):Draw()
end


function particleem_methods:destroy()
destroyEmitter(peunwrap(self))
end



function particleem_methods:getNumActiveParticles()
return peunwrap(self):GetNumActiveParticles()
end



function particleem_methods:getParticlesLeft()
return cv_particle_count:GetInt()- peunwrap(self):GetNumActiveParticles()
end



function particleem_methods:getPos()
return vwrap(peunwrap(self):GetPos())
end



function particleem_methods:is3D()
return peunwrap(self):Is3D()
end



function particleem_methods:isValid()
return peunwrap(self):IsValid()
end




function particleem_methods:setBBox(mins,maxs)
peunwrap(self):SetBBox(vunwrap1(mins),vunwrap2(maxs))
end




function particleem_methods:setNearClip(distanceMin,distanceMax)
checkluatype(distanceMin,TYPE_NUMBER)
checkluatype(distanceMax,TYPE_NUMBER)
peunwrap(self):SetNearClip(distanceMin,distanceMax)
end



function particleem_methods:setNoDraw(noDraw)
checkluatype(noDraw,TYPE_BOOL)
peunwrap(self):SetNoDraw(noDraw)
end





function particleem_methods:setParticleCullRadius(radius)
checkluatype(radius,TYPE_NUMBER)
peunwrap(self):SetParticleCullRadius(radius)
end



function particleem_methods:setPos(position)
peunwrap(self):SetPos(vunwrap1(position))
end




function particle_methods:getAngles()
return awrap(punwrap(self):GetAngles())
end



function particle_methods:getAngleVelocity()
return awrap(punwrap(self):GetAngleVelocity())
end



function particle_methods:getColor()
return cwrap(Color(punwrap(self):GetColor()))
end



function particle_methods:getPos()
return vwrap(punwrap(self):GetPos())
end



function particle_methods:getRoll()
return punwrap(self):GetRoll()
end



function particle_methods:getVelocity()
return vwrap(punwrap(self):GetVelocity())
end



function particle_methods:setAngles(ang)
punwrap(self):SetAngles(aunwrap1(ang))
end



function particle_methods:setAngleVelocity(angVel)
punwrap(self):SetAngleVelocity(aunwrap1(angVel))
end



function particle_methods:setBounce(bounce)
checkluatype(bounce,TYPE_NUMBER)
punwrap(self):SetBounce(bounce)
end



function particle_methods:setCollide(shouldCollide)
checkluatype(shouldCollide,TYPE_BOOL)
punwrap(self):SetCollide(shouldCollide)
end



function particle_methods:setColor(col)
col=cunwrap(col)
punwrap(self):SetColor(col.r,col.g,col.b)
end



function particle_methods:setLighting(useLighting)
checkluatype(useLighting,TYPE_BOOL)
punwrap(self):SetLighting(useLighting)
end



function particle_methods:setMaterial(mat)
punwrap(self):SetMaterial(munwrap(mat))
end



function particle_methods:setPos(pos)
punwrap(self):SetPos(vunwrap1(pos))
end



function particle_methods:setRoll(roll)
checkluatype(roll,TYPE_NUMBER)
punwrap(self):SetRoll(roll)
end



function particle_methods:setRollDelta(rollDelta)
checkluatype(rollDelta,TYPE_NUMBER)
punwrap(self):SetRollDelta(rollDelta)
end



function particle_methods:setVelocity(vel)
punwrap(self):SetVelocity(vunwrap1(vel))
end



function particle_methods:setAirResistance(airResistance)
checkluatype(airResistance,TYPE_NUMBER)
punwrap(self):SetAirResistance(airResistance)
end



function particle_methods:setGravity(gravity)
punwrap(self):SetGravity(vunwrap1(gravity))
end



function particle_methods:setVelocityScale(doScale)
checkluatype(doScale,TYPE_BOOL)
punwrap(self):SetVelocityScale(doScale)
end



end
