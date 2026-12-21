-- oink.industries
-- lua source: lua/entities/base_glide_heli/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_aircraft"

ENT.PrintName="Glide Helicopter"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true


ENT.VehicleType=Glide.VEHICLE_TYPE.HELICOPTER


ENT.MainRotorOffset=Vector()
ENT.MainRotorAngle=Angle()

ENT.TailRotorOffset=Vector()
ENT.TailRotorAngle=Angle()

DEFINE_BASECLASS("base_glide_aircraft")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Bool","OutOfControl")
self:NetworkVar("Bool","IsEngineDying")

self:SetOutOfControl(false)
self:SetIsEngineDying(false)

do

 self:NetworkVarNotify("OutOfControl",self.OnOutOfControlChange)
end
end

 do


 ENT.StartSound="glide/helicopters/start_1.wav"


ENT.TailSoundPath="glide/helicopters/tail_rotor_1.wav"
ENT.TailSoundLevel=60


 ENT.EngineSoundPath="glide/helicopters/howl_1.wav"
ENT.EngineSoundLevel=75
 ENT.EngineSoundVolume=0.9


 ENT.JetSoundPath="glide/helicopters/jet_2.wav"
ENT.JetSoundLevel=60
 ENT.JetSoundVolume=0.4


 ENT.DistantSoundPath="glide/helicopters/distant_loop_2.wav"


ENT.RotorBeatInterval=0.08


 ENT.BassSoundSet="Glide.GenericRotor.Bass"
ENT.MidSoundSet="Glide.GenericRotor.Mid"
ENT.HighSoundSet="Glide.GenericRotor.High"

ENT.BassSoundVol=1.0
 ENT.MidSoundVol=0.4
 ENT.HighSoundVol=0.8


 ENT.EngineFailSound="glide/ui/stall_beep.wav"
ENT.EngineFailVolume=1.0
end
