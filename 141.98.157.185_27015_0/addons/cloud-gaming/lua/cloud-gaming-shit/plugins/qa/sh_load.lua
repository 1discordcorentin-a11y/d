-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/qa/sh_load.lua
if Cloud.TestMode then 
	Cloud.IncludeCL("cl_time.lua")
	Cloud.IncludeCL("cl_commands.lua")
	Cloud.IncludeSV("sv_time.lua")
	Cloud.IncludeSV("sv_commands.lua")
end
