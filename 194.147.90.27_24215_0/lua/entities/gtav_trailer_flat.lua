-- oink.industries
-- lua source: lua/entities/gtav_trailer_flat.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_glide_trailer"
ENT.PrintName="Flat Trailer"

ENT.GlideCategory="Default"
ENT.ChassisModel="models/gta5/vehicles/trailer_flat/chassis.mdl"

do
 ENT.LightSprites={
{type="taillight",offset=Vector(-280,33,4.5),dir=Vector(-1,0,0)},
{type="taillight",offset=Vector(-280,-33,4.5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-280,41,4.5),dir=Vector(-1,0,0)},
{type="brake",offset=Vector(-280,-41,4.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-280,12,4.5),dir=Vector(-1,0,0)},
{type="reverse",offset=Vector(-280,-12,4.5),dir=Vector(-1,0,0)},
{type="signal_left",offset=Vector(-280,50,4.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
{type="signal_right",offset=Vector(-280,-50,4.5),dir=Vector(-1,0,0),color=Glide.DEFAULT_TURN_SIGNAL_COLOR},
}
end
