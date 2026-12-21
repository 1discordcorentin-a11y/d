-- oink.industries
-- lua source: lua/entities/hl2_golf.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Golf"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/hatchback/pw_hatchback.mdl"

do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-270,0,6)

ENT.EngineSmokeStrips={
{offset=Vector(70,0,30),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(54.27,0,37.26),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(71.070000,-23.150000,27.950001),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(71.150002,23.260000,27.920000),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}


ENT.LightSprites={
{
type="brake",
offset=Vector(-72.000000,22.000000,29.000000),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-72.000000,-22.000000,29.000000),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(71.070000,-23.150000,27.950001),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(71.150002,23.260000,27.920000),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

function ENT:OnCreateEngineStream(stream)
stream.volume=0.7

 stream:AddLayer("idle","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.44},
})

stream:AddLayer("low1","simulated_vehicles/generic3/generic3_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,1.29},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.44},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/generic3/generic3_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1.15},
})
end
end



























































function ENT:GetSpawnColor()
return Color(255,255,255)
end
