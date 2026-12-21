-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/light.lua

local checkluatype=SF.CheckLuaType
local checknumber=SF.CheckValidNumber
local registerprivilege=SF.Permissions.registerPrivilege


registerprivilege("light.create","Create dynamic lights.","Allows creation of dynamic lights.",{client={}})

local maxSize=CreateClientConVar("sf_light_maxsize","1024",true,false,"Max size lights can be")

local MAX_LIGHT_BRIGHTNESS=100
local MAX_PROJECTED_BRIGHTNESS=100
local MAX_PROJECTED_DISTANCE=16384
local MAX_PROJECTED_ATTENUATION=10000
local MAX_PROJECTED_FOV=180
local MAX_SHADOW_FILTER=100
local MAX_SHADOW_BIAS=10

SF.ResourceCounters.Lights={icon="icon16/lightbulb.png",count=function(ply)
local total=0
 for instance in pairs(SF.playerInstances[ply])do
 total=total+table.Count(instance.data.light.lights)
end
 return total
end}

local gSFLights={}
local gGmodLights={}
local gGmodWireLights={}

local function getFreeSlot()
for i=1,65536 do
 if!gSFLights[i]&&!gGmodLights[i]&&!gGmodWireLights[i]then
 return i
 end
 end
end

local lightTable={
gmod_light=gGmodLights,
gmod_wire_light=gGmodWireLights
}

hook.Add("NetworkEntityCreated","SF_TrackLights",function(e)
local index=e:EntIndex()
local ltable=lightTable[e:GetClass()]
if ltable&&!ltable[index]then
 local sfLight=gSFLights[index]
if sfLight then
 sfLight.slot=getFreeSlot()
if sfLight.slot then
 gSFLights[sfLight.slot]=sfLight
 end
 gSFLights[index]=nil
 end
 ltable[index]=e
 end
end)

local ENT_META=FindMetaTable("Entity")
local Ent_EntIndex=ENT_META.EntIndex
hook.Add("EntityRemoved","SF_TrackLights",function(e)
local index=Ent_EntIndex(e)
gGmodLights[index]=nil
 gGmodWireLights[index]=nil
end)

local lastProcess
local lightsUsed=0
local function processLights(curtime)
if lastProcess==curtime then return end
 lastProcess=curtime
 lightsUsed=0
 for k,v in pairs(gGmodLights)do
 if v:GetOn()then lightsUsed=lightsUsed+1 end
 end
 for k,v in pairs(gGmodWireLights)do
 if v:GetGlow()then lightsUsed=lightsUsed+1 end
 end
end

local projectedLights=SF.EntManager("projectedlights","projected lights",20,"The number of projected light objects allowed to spawn via Starfall",1,true)





SF.RegisterLibrary("light")





SF.RegisterType("Light",true,false)





SF.RegisterType("ProjectedTexture",true,false)



return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local light_library=instance.Libraries.light
local light_methods,light_meta,wrap,unwrap=instance.Types.Light.Methods,instance.Types.Light,instance.Types.Light.Wrap,instance.Types.Light.Unwrap
local projectedtexture_methods,projectedtexture_meta,ptwrap,ptunwrap=instance.Types.ProjectedTexture.Methods,instance.Types.ProjectedTexture,instance.Types.ProjectedTexture.Wrap,instance.Types.ProjectedTexture.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap

local numlights=0
local lights={}
local function registerLight(light)
lights[light]=true
 gSFLights[light.slot]=light
 numlights=numlights+1
end
local function destroyLight(light)
if lights[light]then
 lights[light]=nil
 gSFLights[light.slot]=nil
 numlights=numlights - 1
 end
end

local vunwrap1
instance:AddHook("initialize",function()
vunwrap1=vec_meta.QuickUnwrap1
end)

instance.data.light={lights=lights}
instance:AddHook("deinitialize",function()
for light in pairs(lights)do
 gSFLights[light.slot]=nil
 end
 projectedLights:deinitialize(instance,true)
end)







function light_library.create(pos,size,brightness,color)
if numlights>=256 then SF.Throw("Too many lights have already been allocated (max 256)",2)end
 if maxSize:GetFloat()==0 then SF.Throw("sf_light_maxsize is set to 0",2)end
 checkpermission(instance,nil,"light.create")
checknumber(size)
checknumber(brightness)
local slot=getFreeSlot()
if!slot then SF.Throw("Failed to allocate slot for the light",2)end

 local light={
data={pos=vunwrap(pos),size=math.Clamp(size,0,maxSize:GetFloat()),brightness=math.Clamp(brightness,0,MAX_LIGHT_BRIGHTNESS),r=tonumber(color[1]),g=tonumber(color[2]),b=tonumber(color[3]),decay=1000,dir=Vector()},
slot=slot,
dietime=1
}

registerLight(light)
return wrap(light)
end


function light_methods:draw()
local curtime=CurTime()
processLights(curtime)
if lightsUsed>=32 then SF.Throw("Max number of dynamiclights reached",2)end
 lightsUsed=lightsUsed+1

 local light=unwrap(self)
if!light.slot then
 light.slot=getFreeSlot()
if!light.slot then SF.Throw("Failed to allocate slot for the light",2)end
 end

 local dynlight=DynamicLight(light.slot)
if dynlight then
 for k,v in pairs(light.data)do dynlight[k]=v end
 dynlight.dietime=curtime+light.dietime
 end
end



function light_methods:setBrightness(brightness)
checknumber(brightness)
unwrap(self).data.brightness=math.Clamp(brightness,0,MAX_LIGHT_BRIGHTNESS)
end



function light_methods:setDecay(decay)
checknumber(decay)
unwrap(self).data.decay=math.Clamp(decay,0,1e6)
end



function light_methods:setDieTime(dietime)
checknumber(dietime)
unwrap(self).dietime=math.max(dietime,0)
end



function light_methods:setDirection(dir)
unwrap(self).data.dir:SetUnpacked(dir[1],dir[2],dir[3])
end



function light_methods:setInnerAngle(ang)
checknumber(ang)
unwrap(self).data.innerangle=math.Clamp(ang,0,180)
end



function light_methods:setOuterAngle(ang)
checknumber(ang)
unwrap(self).data.outerangle=math.Clamp(ang,0,180)
end



function light_methods:setMinLight(min)
checknumber(min)
unwrap(self).data.minlight=math.Clamp(min,0,1)
end



function light_methods:setNoWorld(on)
checkluatype(on,TYPE_BOOL)
unwrap(self).data.noworld=on
end



function light_methods:setNoModel(on)
checkluatype(on,TYPE_BOOL)
unwrap(self).data.nomodel=on
end



function light_methods:setPos(pos)
unwrap(self).data.pos:SetUnpacked(pos[1],pos[2],pos[3])
end



function light_methods:setSize(size)
checknumber(size)
unwrap(self).data.size=math.Clamp(size,0,maxSize:GetFloat())
end



function light_methods:setStyle(style)
checknumber(style)
unwrap(self).data.style=math.Clamp(math.floor(style),0,63)
end



function light_methods:setColor(col)
local data=unwrap(self).data
 data.r=tonumber(col[1])
data.g=tonumber(col[2])
data.b=tonumber(col[3])
end


function light_methods:destroy()
local light=unwrap(self)
destroyLight(light)
light_meta.sf2sensitive[self]=nil
 light_meta.sensitive2sf[light]=nil
end




function light_library.createProjected()
projectedLights:checkuse(instance.player,1)

local light=ProjectedTexture()
projectedLights:register(instance,light)

return ptwrap(light)
end



function projectedtexture_methods:getAngles()
return awrap(ptunwrap(self):GetAngles())
end



function projectedtexture_methods:getBrightness()
return ptunwrap(self):GetBrightness()
end



function projectedtexture_methods:getColor()
return cwrap(ptunwrap(self):GetColor())
end



function projectedtexture_methods:getConstantAttenuation()
return ptunwrap(self):GetConstantAttenuation()
end



function projectedtexture_methods:getEnableShadows()
return ptunwrap(self):GetEnableShadows()
end



function projectedtexture_methods:getFarZ()
return ptunwrap(self):GetFarZ()
end



function projectedtexture_methods:getHorizontalFOV()
return ptunwrap(self):GetHorizontalFOV()
end



function projectedtexture_methods:getLightWorld()
return ptunwrap(self):GetLightWorld()
end



function projectedtexture_methods:getLinearAttentuation()
return ptunwrap(self):GetLinearAttentuation()
end



function projectedtexture_methods:getLinearAttentuation()
return ptunwrap(self):GetLinearAttentuation()
end



function projectedtexture_methods:getNearZ()
return ptunwrap(self):GetNearZ()
end



function projectedtexture_methods:getNoCull()
return ptunwrap(self):GetNoCull()
end







function projectedtexture_methods:getOrthographic()
return ptunwrap(self):GetOrthographic()
end



function projectedtexture_methods:getPos()
return vwrap(ptunwrap(self):GetPos())
end



function projectedtexture_methods:getQuadraticAttentuation()
return ptunwrap(self):GetQuadraticAttentuation()
end



function projectedtexture_methods:getShadowDepthBias()
return ptunwrap(self):GetShadowDepthBias()
end



function projectedtexture_methods:getShadowFilter()
return ptunwrap(self):GetShadowFilter()
end



function projectedtexture_methods:getShadowSlopeScaleDepthBias()
return ptunwrap(self):GetShadowSlopeScaleDepthBias()
end



function projectedtexture_methods:getTargetEntity()
return ewrap(ptunwrap(self):GetTargetEntity())
end



function projectedtexture_methods:getTextureFrame()
return ptunwrap(self):GetTextureFrame()
end



function projectedtexture_methods:getVerticalFOV()
return ptunwrap(self):GetVerticalFOV()
end



function projectedtexture_methods:isValid()
return ptunwrap(self):IsValid()
end


function projectedtexture_methods:remove()
local light=ptunwrap(self)
projectedLights:remove(light)
projectedtexture_meta.sf2sensitive[self]=nil
 projectedtexture_meta.sensitive2sf[light]=nil
end




function projectedtexture_methods:setAngles(ang)
ptunwrap(self):SetAngles(aunwrap(ang))
end




function projectedtexture_methods:setBrightness(brightness)
checknumber(brightness)
ptunwrap(self):SetBrightness(math.Clamp(brightness,0,MAX_PROJECTED_BRIGHTNESS))
end




function projectedtexture_methods:setColor(col)
ptunwrap(self):SetColor(cunwrap(col))
end




function projectedtexture_methods:setConstantAttenuation(attenuation)
checknumber(attenuation)
ptunwrap(self):SetConstantAttenuation(math.Clamp(attenuation,0,MAX_PROJECTED_ATTENUATION))
end





function projectedtexture_methods:setEnableShadows(enabled)
ptunwrap(self):SetEnableShadows(enabled)
end




function projectedtexture_methods:setFarZ(farZ)
checknumber(farZ)
ptunwrap(self):SetFarZ(math.Clamp(farZ,0,MAX_PROJECTED_DISTANCE))
end





function projectedtexture_methods:setFOV(fov)
checknumber(fov)
ptunwrap(self):SetFOV(math.Clamp(fov,0,MAX_PROJECTED_FOV))
end





function projectedtexture_methods:setHorizontalFOV(fov)
checknumber(fov)
ptunwrap(self):SetHorizontalFOV(math.Clamp(fov,0,MAX_PROJECTED_FOV))
end




function projectedtexture_methods:setLightWorld(enable)
ptunwrap(self):SetLightWorld(enable)
end




function projectedtexture_methods:setLinearAttenuation(attenuation)
checknumber(attenuation)
ptunwrap(self):SetLinearAttenuation(math.Clamp(attenuation,0,MAX_PROJECTED_ATTENUATION))
end





function projectedtexture_methods:setNearZ(nearZ)
checknumber(nearZ)
ptunwrap(self):SetNearZ(math.Clamp(nearZ,0,MAX_PROJECTED_DISTANCE))
end




function projectedtexture_methods:setNoCull(enable)
ptunwrap(self):SetNoCull(enable)
end









function projectedtexture_methods:setOrthographic(orthographic,left,top,right,bottom)
if orthographic then
 checknumber(left)
checknumber(top)
checknumber(right)
checknumber(bottom)
left=math.Clamp(left,-MAX_PROJECTED_DISTANCE,MAX_PROJECTED_DISTANCE)
top=math.Clamp(top,-MAX_PROJECTED_DISTANCE,MAX_PROJECTED_DISTANCE)
right=math.Clamp(right,-MAX_PROJECTED_DISTANCE,MAX_PROJECTED_DISTANCE)
bottom=math.Clamp(bottom,-MAX_PROJECTED_DISTANCE,MAX_PROJECTED_DISTANCE)
end
 ptunwrap(self):SetOrthographic(orthographic,left,top,right,bottom)
end




function projectedtexture_methods:setPos(pos)
ptunwrap(self):SetPos(SF.clampPos(vunwrap1(pos)))
end




function projectedtexture_methods:setQuadraticAttenuation(attenuation)
checknumber(attenuation)
ptunwrap(self):SetQuadraticAttenuation(math.Clamp(attenuation,0,MAX_PROJECTED_ATTENUATION))
end




function projectedtexture_methods:setShadowDepthBias(bias)
checknumber(bias)
ptunwrap(self):SetShadowDepthBias(math.Clamp(bias,-1,1))
end





function projectedtexture_methods:setShadowFilter(filter)
checknumber(filter)
ptunwrap(self):SetShadowFilter(math.Clamp(filter,0,MAX_SHADOW_FILTER))
end




function projectedtexture_methods:setShadowSlopeScaleDepthBias(bias)
checknumber(bias)
ptunwrap(self):SetShadowSlopeScaleDepthBias(math.Clamp(bias,-MAX_SHADOW_BIAS,MAX_SHADOW_BIAS))
end





function projectedtexture_methods:setTargetEntity(ent)
ptunwrap(self):SetTargetEntity(eunwrap(ent))
end




function projectedtexture_methods:setTexture(texture)
ptunwrap(self):SetTexture(texture)
end




function projectedtexture_methods:setTextureRenderTarget(name)
checkluatype(name,TYPE_STRING)

local rt=instance.data.render.rendertargets[name]
if!rt then SF.Throw("Invalid rendertarget: "..name,2)end

 ptunwrap(self):SetTexture(rt)
end




function projectedtexture_methods:setTextureFrame(frame)
ptunwrap(self):SetTextureFrame(frame)
end





function projectedtexture_methods:setVerticalFOV(fov)
checknumber(fov)
ptunwrap(self):SetVerticalFOV(math.Clamp(fov,0,MAX_PROJECTED_FOV))
end


function projectedtexture_methods:update()
ptunwrap(self):Update()
end

end
