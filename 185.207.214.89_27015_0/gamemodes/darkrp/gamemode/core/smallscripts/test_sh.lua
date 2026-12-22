-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/test_sh.lua
local test = {}

local cmdlist = {
	gmod_mcore_test		 	         = { 1 , GetConVarNumber },
	studio_queue_mode		 	     = { 1, GetConVarNumber }, 
	cl_threaded_bone_setup   	     = { 1, GetConVarNumber },
	cl_timeout 						 = { 600, GetConVarNumber },
	cl_detailfade					 = { 1, GetConVarNumber },
	cl_detaildist					 = { 2, GetConVarNumber },
	r_3dsky 						 = { 0, GetConVarNumber },
	mat_queue_mode					 = { -1, GetConVarNumber },
	mat_disable_bloom				 = { 1, GetConVarNumber },
	mat_bloom_scalefactor_scalar 	 = { 1, GetConVarNumber },
	r_drawmodeldecals 				 = { 0, GetConVarNumber },
	r_WaterDrawReflection			 = { 0, GetConVarNumber },
	r_WaterDrawRefraction			 = { 0, GetConVarNumber },
	r_queued_ropes 					 = { 1, GetConVarNumber },
	r_shadowmaxrendered				 = { 0, GetConVarNumber },
	r_shadows						 = { 0, GetConVarNumber },
	r_eyemove						 = { 0, GetConVarNumber },
	cl_drawmonitors 				 = { 0, GetConVarNumber },
	cl_updaterate					 = { 32, GetConVarNumber },
	cl_cmdrate						 = { 32, GetConVarNumber },
	cl_interp				 		 = { 0, GetConVarNumber },
	cl_interp_ratio					 = { 2, GetConVarNumber },
	M9KGasEffect					 = { 0, GetConVarNumber },
	mat_specular					 = { 0, GetConVarNumber }
}

for k,v in pairs(cmdlist) do
	test[k] = v[2](k)
	RunConsoleCommand(k, v[1])
end

hook.Add('ShutDown', 'rbackconvars', function()
	if CLIENT then return end
	for k,v in pairs(test) do RunConsoleCommand(k, v) end
end)
-- 
if (SERVER) then
	RunConsoleCommand('mp_show_voice_icons', '0')
	RunConsoleCommand('sv_allowupload', '0')
	RunConsoleCommand('sv_allowcslua', '0')
	RunConsoleCommand('sv_stats', '0')
	RunConsoleCommand('sv_allowdownload', '0')
	RunConsoleCommand('sv_logbans', '1')
	RunConsoleCommand('sv_logecho', '1')
	RunConsoleCommand('sv_logfile', '1')
	RunConsoleCommand('net_maxfilesize', '500')
	RunConsoleCommand('sv_lan', '0')
	RunConsoleCommand('decalfrequency', '10')
	RunConsoleCommand('sv_alltalk', '0')
	RunConsoleCommand('sv_voiceenable', '1')
end

