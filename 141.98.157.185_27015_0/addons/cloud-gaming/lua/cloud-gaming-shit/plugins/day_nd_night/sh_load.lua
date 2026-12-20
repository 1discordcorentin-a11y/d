-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/day_nd_night/sh_load.lua
daynight_version = 2.0;

-- usergroup support
local meta = FindMetaTable( "Player" )

function meta:DaynightAdmin()
	return self:IsSeniorAdmin();
end

Cloud.IncludeCL("cl_dnn.lua")
Cloud.IncludeCL("cl_sky.lua")
Cloud.IncludeSV("sv_dnn.lua")
