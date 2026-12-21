-- oink.industries
-- lua source: lua/entities/hl2_avia.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"

ENT.PrintName="Avia"

ENT.GlideCategory="HL2"
ENT.ChassisModel="models/blu/avia/avia.mdl"
ENT.MaxChassisHealth=1200

 do
 ENT.CameraCenterOffset=Vector(0,0,64)
ENT.CameraOffset=Vector(-270,0,36)

ENT.EngineSmokeStrips={
{offset=Vector(110,-2.41,40.13),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(120,-2.41,40.13),angle=Angle()}
}

ENT.Headlights={
{
offset=Vector(118.800003,-35.000000,41.799999),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
offset=Vector(118.800003,30.500000,41.799999),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

ENT.LightSprites={
{
type="headlight",
offset=Vector(118.800003,-35.000000,41.799999),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
{
type="headlight",
offset=Vector(118.800003,30.500000,41.799999),
dir=Vector(1,0,0),
color=Glide.DEFAULT_HEADLIGHT_COLOR
},
}

function ENT:OnCreateEngineStream(stream)
stream:AddLayer("idle","simulated_vehicles/jeep/jeep_idle.wav",{
{"throttle",0.2,1,"volume",1,0},
{"rpmFraction",0,1,"pitch",1,1.04},
})

stream:AddLayer("low1","simulated_vehicles/jeep/jeep_low.wav",{
{"throttle",0,1,"volume",0,0.5},
{"rpmFraction",0,1,"pitch",0.2,0.94},
{"rpmFraction",0.4,0.5,"volume",1,0},
})

stream:AddLayer("low2","simulated_vehicles/jeep/jeep_idle.wav",{
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",1,1.04},
{"rpmFraction",0,1,"volume",0.7,1},
{"rpmFraction",0.3,0.6,"volume",1,0},
})

stream:AddLayer("mid","simulated_vehicles/jeep/jeep_mid.wav",{
{"rpmFraction",0.4,0.5,"volume",0,1},
{"throttle",0,1,"volume",0,1},
{"rpmFraction",0,1,"pitch",0.2,1},
})
end
end







































































function ENT:GetSpawnColor()
return Color(255,255,255)
end
