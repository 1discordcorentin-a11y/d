-- oink.industries
-- lua source: lua/entities/hl2_liaz.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Liaz"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/skoda_liaz/skoda_liaz_r.mdl"
ENT.MaxChassisHealth=2000

 do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-400,0,72)

ENT.ExhaustOffsets={}

ENT.EngineSmokeStrips={
{offset=Vector(-1.75,-0.56,51.17),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(-1.75,-0.56,51.17),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(118.879997,-32.150002,45.130001),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(121.349998,36.740002,45.430000),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

ENT.LightSprites={
{
type="brake",
offset=Vector(-133.970001,47.000000,28.139999),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-134.419998,-44.130001,27.340000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-134.110001,-32.330002,27.340000),
dir=Vector(-1,0,0)
},
{
type="reverse",
offset=Vector(-134.110001,-32.330002,27.340000),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(118.879997,-32.150002,45.130001),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(121.349998,36.740002,45.430000),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}


function ENT:OnCreateEngineStream(stream)

stream.volume=0.75

 stream:AddLayer("low","vehicles/crane/crane_startengine1.wav",{
{"rpmFraction",0.2,1,"volume",0.8,0},

})

stream:AddLayer("mid","simulated_vehicles/alfaromeo/alfaromeo_low.wav",{
{"rpmFraction",0.2,1,"volume",0,0.8},
{"rpmFraction",0,1,"pitch",0.2,0.65},
{"throttle",0,0.8,"volume",0.7,1},
})

end
end




































































function ENT:GetSpawnColor()
return Color(255,255,255)
end
