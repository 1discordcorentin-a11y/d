-- oink.industries
-- lua source: lua/entities/gtav_seashark.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_boat"
ENT.PrintName="Seashark"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/seashark/chassis.mdl"
ENT.CanSwitchHeadlights=false

function ENT:GetFirstPersonOffset(_,localEyePos)
localEyePos[3]=localEyePos[3]+5
 return localEyePos
end

 do
 ENT.CameraOffset=Vector(-220,0,70)
ENT.WaterParticlesScale=0.7

 ENT.PropellerPositions={
Vector(-75,0,-15)
}

ENT.EngineFireOffsets={
{offset=Vector(-48,0,10),angle=Angle(-40,0,0),scale=0.8}
}

ENT.EngineSmokeStrips={
{offset=Vector(-40,0,10),angle=Angle(0,180,0),width=10}
}

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("seashark")
end

 local SEAT_1_POSE={
["ValveBiped.Bip01_L_UpperArm"]=Angle(-10,5,0),
["ValveBiped.Bip01_R_UpperArm"]=Angle(10,8,-5),
["ValveBiped.Bip01_L_Thigh"]=Angle(-15,-5,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-25,40,0),
["ValveBiped.Bip01_R_Thigh"]=Angle(15,-5,0),
["ValveBiped.Bip01_R_Calf"]=Angle(25,40,0)
}

local SEAT_2_POSE={
["ValveBiped.Bip01_L_Thigh"]=Angle(-15,10,0),
["ValveBiped.Bip01_L_Calf"]=Angle(-15,10,0),
["ValveBiped.Bip01_R_Thigh"]=Angle(15,10,0),
["ValveBiped.Bip01_R_Calf"]=Angle(15,10,0)
}

function ENT:GetSeatBoneManipulations(seatIndex)
return seatIndex>1&&SEAT_2_POSE||SEAT_1_POSE
 end
end
