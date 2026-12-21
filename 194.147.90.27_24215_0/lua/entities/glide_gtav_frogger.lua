-- oink.industries
-- lua source: lua/entities/glide_gtav_frogger.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Frogger"

ENT.MainRotorOffset=Vector(-5,0,92)
ENT.TailRotorOffset=Vector(-237,0,48.5)

do
 ENT.CameraOffset=Vector(-650,0,150)

ENT.ExhaustPositions={
Vector(-60,20,67),
Vector(-60,-20,67)
}

ENT.EngineFireOffsets={
{offset=Vector(-10,0,75),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(132,0,-1),blinkTime=0},
{offset=Vector(-185,55,64),blinkTime=0.1},
{offset=Vector(-185,-55,64),blinkTime=0.6}
}
end
