-- oink.industries
-- lua source: lua/entities/glide_gtav_polmav.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Maverick (Police)"

ENT.MainRotorOffset=Vector(0,0,65)
ENT.TailRotorOffset=Vector(-249,12,21)

do
 ENT.CameraOffset=Vector(-700,0,150)

ENT.ExhaustPositions={
Vector(-37,14,30),
Vector(-37,-14,30)
}

ENT.EngineFireOffsets={
{offset=Vector(0,0,50),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-290,0,70),blinkTime=0},
{offset=Vector(-195,55,6),blinkTime=0.1},
{offset=Vector(-195,-55,6),blinkTime=0.6}
}

ENT.RotorBeatInterval=0.09
end
