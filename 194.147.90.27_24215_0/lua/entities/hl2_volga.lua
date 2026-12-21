-- oink.industries
-- lua source: lua/entities/hl2_volga.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Volga"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/volga/volga.mdl"

do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-270,0,6)

ENT.HornSound="simulated_vehicles/horn_5.wav"

ENT.EngineSmokeStrips={
{offset=Vector(90,0,33),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(65.39,0,44.84),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(91.330002,-30.440001,30.629999),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(91.330002,30.440001,30.629999),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

ENT.LightSprites={
{
type="brake",
offset=Vector(-102.230003,-30.000000,35.849998),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-102.230003,30.000000,35.849998),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-101.800003,-29.400000,30.700001),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-101.800003,29.400000,30.700001),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(91.330002,-30.440001,30.629999),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(91.330002,30.440001,30.629999),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","simulated_vehicles/generic2/generic2_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.4},
})

stream:AddLayer("low1","simulated_vehicles/generic2/generic2_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,1.4},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/generic2/generic2_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.4},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/generic2/generic2_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1.54},
})
end
end




























































function ENT:GetSpawnColor()
return Color(255,255,255)
end
