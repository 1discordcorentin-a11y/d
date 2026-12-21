-- oink.industries
-- lua source: lua/entities/gtav_dukes.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_car"
ENT.PrintName="Dukes"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/dukes/chassis.mdl"

do
 ENT.CameraOffset=Vector(-270,0,50)

ENT.ExhaustOffsets={
{pos=Vector(-128,22,-7),angle=Angle(0,-10,0)},
{pos=Vector(-128,-22,-7),angle=Angle(0,10,0)}
}

ENT.EngineSmokeStrips={
{offset=Vector(108,0,-2),angle=Angle(),width=40}
}

ENT.EngineFireOffsets={
{offset=Vector(75,0,5),angle=Angle()}
}

ENT.Headlights={
{offset=Vector(102,25,2)},
{offset=Vector(102,-25,2)}
}

ENT.LightSprites={
{type="taillight",offset=Vector(-125,13,5),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-125,-13,5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-125,21,5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-125,-21,5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-125,27,5),dir=Vector(-1,0,0),signal="left"},
{type="brake",offset=Vector(-125,-27,5),dir=Vector(-1,0,0),signal="right"},

{type="headlight",offset=Vector(106,29,-1),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(106,22,-1),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(106,-29,-1),dir=Vector(1,0,0)},
{type="headlight",offset=Vector(106,-22,-1),dir=Vector(1,0,0)},
}

function ENT:OnCreateEngineStream(stream)
stream:LoadPreset("dukes")
end
end
