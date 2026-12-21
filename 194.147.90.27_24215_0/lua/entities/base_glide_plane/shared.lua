-- oink.industries
-- lua source: lua/entities/base_glide_plane/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_aircraft"

ENT.PrintName="Glide Plane"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true


ENT.VehicleType=Glide.VEHICLE_TYPE.PLANE


ENT.PropOffset=Vector()

DEFINE_BASECLASS("base_glide_aircraft")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","Throttle")
self:NetworkVar("Float","ExtraPitch")

self:NetworkVar("Float","Elevator")
self:NetworkVar("Float","Rudder")
self:NetworkVar("Float","Aileron")

self:NetworkVar("Bool","IsStalling")
end

 do

 ENT.StartSound="glide/aircraft/start_3.wav"


ENT.DistantSoundPath="glide/aircraft/distant_stunt.wav"
ENT.DistantSoundLevel=120


 ENT.PropSoundPath="glide/aircraft/prop_stunt.wav"
ENT.PropSoundLevel=80
 ENT.PropSoundVolume=0.7
 ENT.PropSoundMinPitch=62
 ENT.PropSoundMaxPitch=105


 ENT.EngineSoundPath="glide/aircraft/engine_velum.wav"
ENT.EngineSoundLevel=80
 ENT.EngineSoundVolume=0.6
 ENT.EngineSoundMinPitch=165
 ENT.EngineSoundMaxPitch=190

 ENT.ExhaustSoundPath="glide/aircraft/exhaust_stunt.wav"
ENT.ExhaustSoundLevel=80
 ENT.ExhaustSoundVolume=0.7
 ENT.ExhaustSoundMinPitch=100
 ENT.ExhaustSoundMaxPitch=115

 ENT.ThrustSound=""
ENT.ThrustSoundLevel=90
 ENT.ThrustSoundLowVolume=0.4
 ENT.ThrustSoundHighVolume=0.7
 ENT.ThrustSoundMinPitch=80
 ENT.ThrustSoundMaxPitch=90


 ENT.EngineRattleSound="glide/aircraft/rattle.wav"


ENT.StallHornSound="glide/ui/stall_beep.wav"
ENT.StallHornVolume=1.0
end
