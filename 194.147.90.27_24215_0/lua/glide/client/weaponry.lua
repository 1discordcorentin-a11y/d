-- oink.industries
-- lua source: lua/glide/client/weaponry.lua
killicon.Add("glide_missile","glide/killicons/glide_missile",color_white)
killicon.Add("glide_rotor","glide/killicons/glide_rotor",color_white)

local EXPLOSION_TYPE=Glide.EXPLOSION_TYPE

local EyePos=EyePos
local Effect=util.Effect
local EffectData=EffectData
local EmitSound=EmitSound

local GetVolume=Glide.Config.GetVolume
local PlaySoundSet=Glide.PlaySoundSet
local IsUnderWater=Glide.IsUnderWater

local MAX_DETAIL_DISTANCE=4000*4000

function Glide.CreateExplosion(pos,normal,explosionType)
local volume=GetVolume("explosionVolume")
local isTurret=explosionType==EXPLOSION_TYPE.TURRET
 local isFirework=explosionType==EXPLOSION_TYPE.FIREWORK
 local isUnderWater=IsUnderWater(pos)

if pos:DistToSqr(EyePos())<MAX_DETAIL_DISTANCE then
 if!isTurret then
 PlaySoundSet("Glide.Explosion.Impact",pos,volume)
end

 if explosionType==EXPLOSION_TYPE.VEHICLE then
 PlaySoundSet("Glide.Explosion.Metal",pos,volume)
end

 if isUnderWater then
 if!isTurret then
 EmitSound(")glide/collisions/land_on_water_1.wav",pos,0,6,volume,90)
end

 EmitSound("WaterExplosionEffect.Sound",pos,0,6,volume,100)

elseif!isFirework then
 if!isTurret then
 EmitSound("glide/explosions/impact_fire.wav",pos,0,6,volume*0.8,95)
end

 PlaySoundSet("Glide.Explosion.PreImpact",pos,isTurret&&volume*0.4||volume)
end
 end

 if isUnderWater then
 pos=Glide.FindWaterSurfaceAbove(pos,500)||pos

 local eff=EffectData()
eff:SetOrigin(pos)
eff:SetScale(100)
eff:SetFlags(2)
eff:SetNormal(normal)
Effect("WaterSplash",eff,true,true)

elseif isFirework then
 PlaySoundSet("Glide.Explosion.FireworkSparks",pos,volume)

else
 local eff=EffectData()
eff:SetOrigin(pos)
eff:SetNormal(normal)
eff:SetScale(explosionType==EXPLOSION_TYPE.MISSILE&&0.7||(isTurret&&0.4||1))
Effect("glide_explosion",eff)
end

 if!isTurret then
 PlaySoundSet("Glide.Explosion.Distant",pos,volume*(isFirework&&0.75||1.0),
isFirework&&math.Rand(80,90)||nil)
end
end
