-- oink.industries
-- lua source: lua/entities/hl2_gaz52.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="GAZ52"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/gaz52/gaz52_r.mdl"
ENT.MaxChassisHealth=1500

 do
 ENT.CameraCenterOffset=Vector(0,0,96)
ENT.CameraOffset=Vector(-350,0,36)

ENT.EngineSmokeStrips={
{offset=Vector(85,0,43),angle=Angle(),width=36}
}

ENT.EngineFireOffsets={
{offset=Vector(61.23,0,76.81),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(87.269989,36.329990,46.669994),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(87.859993,-36.870003,47.319996),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

ENT.LightSprites={
{
type="brake",
offset=Vector(-193.999985,43.040012,21.049997),
dir=Vector(-1,0,0)
},
{
type="brake",
offset=Vector(-193.999985,-43.039982,21.049997),
dir=Vector(-1,0,0)
},
{
type="headlight",
offset=Vector(87.269989,36.329990,46.669994),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(87.859993,-36.870003,47.319996),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","vehicles/crane/crane_startengine1.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.2},
})

stream:AddLayer("low1","simulated_vehicles/generic2/generic2_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,0.42},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","vehicles/crane/crane_startengine1.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.2},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/alfaromeo/alfaromeo_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,0.6},
})
end
end












































































function ENT:GetSpawnColor()
return Color(255,255,255)
end
