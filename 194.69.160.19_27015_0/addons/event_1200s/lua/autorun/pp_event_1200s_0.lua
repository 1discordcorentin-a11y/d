-- oink.industries
-- lua source: addons/event_1200s/lua/autorun/pp_event_1200s.lua
if PPEvent1200 and PPEvent1200.Close then PPEvent1200.Close() end

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("event_1200s/sh_timeline.lua")
	AddCSLuaFile("event_1200s/cl_sound.lua")
	AddCSLuaFile("event_1200s/cl_rift.lua")
	AddCSLuaFile("event_1200s/cl_sky.lua")
	AddCSLuaFile("event_1200s/cl_effects.lua")
	AddCSLuaFile("event_1200s/cl_overlay.lua")
	AddCSLuaFile("event_1200s/cl_event.lua")
end

PPEvent1200 = include("event_1200s/sh_timeline.lua")

if SERVER then
	include("event_1200s/sv_event.lua")
else
	include("event_1200s/cl_sound.lua")
	include("event_1200s/cl_rift.lua")
	include("event_1200s/cl_sky.lua")
	include("event_1200s/cl_effects.lua")
	include("event_1200s/cl_overlay.lua")
	include("event_1200s/cl_event.lua")
end

