-- oink.industries
-- lua source: lua/entities/hl2_van.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Van"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/van/pw_van.mdl"

do
 ENT.CameraCenterOffset=Vector(0,0,80)
ENT.CameraOffset=Vector(-330,0,6)

ENT.EngineSmokeStrips={
{offset=Vector(95,0,40),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(89.98,0,51.3),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(97.230003,-36.189999,37.029999),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(97.449997,36.169998,37.080002),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}


ENT.LightSprites={
{
type="brake",
offset=Vector(-117.000000,-32.500000,41.000000),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-117.000000,32.500000,41.000000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-117.000000,-32.500000,45.000000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-117.000000,32.500000,45.000000),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(97.230003,-36.189999,37.029999),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(97.449997,36.169998,37.080002),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}




function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.2},
})

stream:AddLayer("low1","simulated_vehicles/generic3/generic3_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,0.9},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/generic3/generic3_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.08},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/generic3/generic3_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1.2},
})
end
end



































































function ENT:GetSpawnColor()
return Color(255,255,255)
end
