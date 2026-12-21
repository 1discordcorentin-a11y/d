-- oink.industries
-- lua source: lua/entities/hl2_zaz.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="ZAZ"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/zaz/zaz.mdl"

do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-270,0,6)

ENT.EngineSmokeStrips={
{offset=Vector(85,0,40),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(63.64,0,47.96),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(87.339996,-31.760000,35.520000),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(87.300003,29.590000,35.419998),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}


ENT.LightSprites={
{
type="brake",
offset=Vector(-95.500000,15.500000,34.799999),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-95.500000,-18.000000,34.799999),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-95.500000,18.250000,34.799999),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-95.500000,-20.750000,34.799999),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(87.339996,-31.760000,35.520000),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(87.300003,29.590000,35.419998),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.65},
})

stream:AddLayer("low1","simulated_vehicles/generic3/generic3_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,1.48},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.65},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/generic3/generic3_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1.48},
})
end
end



























































function ENT:GetSpawnColor()
return Color(255,255,255)
end
