-- oink.industries
-- lua source: lua/entities/glide_gtav_blimp.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Blimp (Atomic)"

ENT.MainRotorOffset=Vector(-65,74,-84)
ENT.TailRotorOffset=Vector(-65,-74,-84)

DEFINE_BASECLASS("base_glide_heli")

do
 ENT.CameraOffset=Vector(-2500,0,500)

ENT.ExhaustPositions={
Vector(-60,72,-80),
Vector(-60,-72,-80)
}

ENT.EngineFireOffsets={
{offset=Vector(-60,72,-80),angle=Angle(270,0,0)},
{offset=Vector(-60,-72,-80),angle=Angle(270,0,0)}
}

ENT.StartSound="gtav/blimp/start.wav"
ENT.RotorBeatInterval=-1

 function ENT:OnActivateSounds()
self:CreateLoopingSound("high","gtav/blimp/loop_high.wav",90)
self:CreateLoopingSound("low","gtav/blimp/loop_low.wav",90)
end

 local Clamp=math.Clamp

 function ENT:OnUpdateSounds()
local sounds=self.sounds

 for _,snd in pairs(sounds)do
 if!snd:IsPlaying()then
 snd:PlayEx(0,1)
end
 end

 local power=self:GetPower()
local pitch=10+Clamp(power,0,1.2)*90

 sounds.low:ChangePitch(pitch)
sounds.low:ChangeVolume(Clamp(power - 0.2,0,1.0))

sounds.high:ChangeVolume(Clamp(power - 0.9,0,0.2)*3)
sounds.high:ChangePitch(pitch)
end
end
