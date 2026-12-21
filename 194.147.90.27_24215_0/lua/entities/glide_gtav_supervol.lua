-- oink.industries
-- lua source: lua/entities/glide_gtav_supervol.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Super Volito"

ENT.MainRotorOffset=Vector(-31,0,65)
ENT.TailRotorOffset=Vector(-287,6,49)

do
 ENT.CameraOffset=Vector(-700,0,150)

ENT.ExhaustPositions={
Vector(-110,13,35),
Vector(-110,-13,35)
}

ENT.EngineFireOffsets={
{offset=Vector(-35,0,53),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-287,0,54),blinkTime=0},
{offset=Vector(20,21,25),blinkTime=0.1},
{offset=Vector(20,-21,25),blinkTime=0.6}
}

ENT.RotorBeatInterval=0.09
end
