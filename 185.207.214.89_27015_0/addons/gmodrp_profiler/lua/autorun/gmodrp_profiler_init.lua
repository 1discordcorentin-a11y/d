-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/autorun/gmodrp_profiler_init.lua
if SERVER then
	AddCSLuaFile 'gmodrp_profiler/sh_profiler.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_core.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_instrument.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_counters.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_sampler.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_census.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_report.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_menu.lua'
	AddCSLuaFile 'gmodrp_profiler/cl_overlay.lua'
end

include 'gmodrp_profiler/sh_profiler.lua'

if not CLIENT then return end

include 'gmodrp_profiler/cl_core.lua'
include 'gmodrp_profiler/cl_counters.lua'
include 'gmodrp_profiler/cl_instrument.lua'
include 'gmodrp_profiler/cl_sampler.lua'
include 'gmodrp_profiler/cl_census.lua'
include 'gmodrp_profiler/cl_report.lua'
include 'gmodrp_profiler/cl_menu.lua'
include 'gmodrp_profiler/cl_overlay.lua'

