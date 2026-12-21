-- oink.industries
-- lua source: lua/entities/hl2_moskvich.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Moskvich"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/moskvich/moskvich.mdl"

do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-270,0,6)

ENT.HornSound="simulated_vehicles/horn_5.wav"

ENT.EngineSmokeStrips={
{offset=Vector(77,0,33),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(55.76,0,44.4),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(75.699997,-28.090000,31.280001),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(75.699997,28.090000,31.280001),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

ENT.LightSprites={
{
type="brake",
offset=Vector(-99.800003,21.570000,29.930000),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-99.800003,-21.570000,29.930000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-99.980003,27.410000,30.760000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-99.980003,-27.410000,30.760000),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(75.699997,-28.090000,31.280001),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(75.699997,28.090000,31.280001),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}




function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","simulated_vehicles/generic1/generic1_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.4},
})

stream:AddLayer("low1","simulated_vehicles/generic1/generic1_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,1.12},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/generic1/generic1_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.4},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/generic1/generic1_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1.54},
})
end
end


























































function ENT:GetSpawnColor()
return Color(255,255,255)
end
