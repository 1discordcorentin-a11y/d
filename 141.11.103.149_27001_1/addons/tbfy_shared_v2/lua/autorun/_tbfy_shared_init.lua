-- oink.industries
-- lua source: addons/tbfy_shared_v2/lua/autorun/_tbfy_shared_init.lua

if SERVER then
	include("tbfy_shared/sh_config.lua")
	include("tbfy_shared/sh_init.lua")

	AddCSLuaFile("tbfy_shared/sh_config.lua")
	AddCSLuaFile("tbfy_shared/skins/falkos.lua")
	AddCSLuaFile("tbfy_shared/sh_init.lua")
elseif CLIENT then
	include("tbfy_shared/sh_config.lua")
	include("tbfy_shared/skins/falkos.lua")
	include("tbfy_shared/sh_init.lua")
end

