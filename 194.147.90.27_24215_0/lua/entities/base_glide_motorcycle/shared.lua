-- oink.industries
-- lua source: lua/entities/base_glide_motorcycle/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Glide Motorcycle"
ENT.Author="StyledStrike"
ENT.AdminOnly=false


ENT.VehicleType=Glide.VEHICLE_TYPE.MOTORCYCLE

ENT.MaxChassisHealth=600

ENT.UneditableNWVars={
WheelRadius=true,
SuspensionLength=true,
PowerDistribution=true,
ForwardTractionBias=true
}


function ENT:GetPlayerSitSequence(seatIndex)
return seatIndex>1&&"sit"||"drive_airboat"
end

 do
 ENT.EngineSmokeMaxZVel=20
 ENT.WheelSkidmarkScale=0.3


 ENT.StartSound="Glide.Engine.BikeStart1"
ENT.HornSound="glide/horns/car_horn_light_1.wav"
ENT.ExternalGearSwitchSound=""
ENT.InternalGearSwitchSound=""
end
