-- oink.industries
-- lua source: lua/entities/glide_gtav_swift.lua
AddCSLuaFile()

if!Glide then return end

ENT.GlideCategory="GTAV_Helicopters"

ENT.Type="anim"
ENT.Base="base_glide_heli"
ENT.PrintName="Swift"

ENT.MainRotorOffset=Vector(13,0,100)
ENT.TailRotorOffset=Vector(-336,14,61)

do
 ENT.CameraOffset=Vector(-700,0,150)

ENT.ExhaustPositions={
Vector(-75,22,60),
Vector(-75,-22,60)
}

ENT.EngineFireOffsets={
{offset=Vector(15,0,90),angle=Angle(300,0,0)}
}

ENT.StrobeLights={
{offset=Vector(-350,0,132),blinkTime=0},
{offset=Vector(85,20,64),blinkTime=0.1},
{offset=Vector(85,-20,64),blinkTime=0.6}
}

ENT.StrobeLightColors={
Color(255,255,255),
Color(255,0,0),
Color(0,255,0)
}
end
