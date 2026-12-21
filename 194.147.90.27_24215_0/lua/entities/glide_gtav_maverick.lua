-- oink.industries
-- lua source: lua/entities/glide_gtav_maverick.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Maverick"

ENT.MainRotorOffset=Vector(0,0,110)
ENT.TailRotorOffset=Vector(-298,12,57)

do
 ENT.CameraOffset=Vector(-700,0,150)

ENT.ExhaustPositions={
Vector(-30,14,85),
Vector(-30,-14,85)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,80),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-320,0,116),blinkTime=0},
{offset=Vector(-212,51,84),blinkTime=0.1},
{offset=Vector(-212,-51,84),blinkTime=0.6}
}

ENT.RotorBeatInterval=0.09
end
